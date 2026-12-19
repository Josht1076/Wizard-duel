-- Capped re-bidding: preserve power-v2 games and record new games as a separate rules cohort.
-- Install after migration 005. Existing row versions and stored game histories are retained.
begin;
alter table public.matches alter column ruleset_version set default 'power-v2-capped';
alter table public.match_state add column opening_tiebreak boolean not null default false;
create or replace function public.wd_submit_bid_internal(
  p_match_id uuid,
  p_token text,
  p_power int
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_player public.match_players;
  v_state public.match_state;
  v_bid_a int;
  v_bid_b int;
  v_attacker text;
  v_disc_a int[];
  v_disc_b int[];
  v_capped boolean;
  v_tiebreak boolean := false;
begin
  if p_power is null or p_power < 1 or p_power > 5 then
    raise exception 'invalid_power' using errcode = 'P0001';
  end if;

  v_player := public.wd_player_by_token(p_match_id, p_token);

  select * into v_state from public.match_state where match_id = p_match_id for update;
  if v_state.phase <> 'bid' then
    raise exception 'wrong_phase' using errcode = 'P0001';
  end if;

  -- Power must still be available (discarded empty at start; after ties may have discards)
  if p_power = any (v_player.discarded_power) then
    raise exception 'power_unavailable' using errcode = 'P0001';
  end if;

  if v_player.seat = 'A' then
    if v_state.pending_bid_a is not null then
      raise exception 'already_bid' using errcode = 'P0001';
    end if;
    update public.match_state set pending_bid_a = p_power, updated_at = now()
    where match_id = p_match_id;
  else
    if v_state.pending_bid_b is not null then
      raise exception 'already_bid' using errcode = 'P0001';
    end if;
    update public.match_state set pending_bid_b = p_power, updated_at = now()
    where match_id = p_match_id;
  end if;

  insert into public.events (match_id, seat, event_type, payload)
  values (p_match_id, v_player.seat, 'bid_submitted', jsonb_build_object('power', p_power));

  select pending_bid_a, pending_bid_b into v_bid_a, v_bid_b
  from public.match_state where match_id = p_match_id;

  if v_bid_a is null or v_bid_b is null then
    return jsonb_build_object('status', 'waiting', 'seat', v_player.seat);
  end if;

  -- Both bids in: compare, discard both powers, start first exchange or re-bid
  select discarded_power into v_disc_a from public.match_players
    where match_id = p_match_id and seat = 'A';
  select discarded_power into v_disc_b from public.match_players
    where match_id = p_match_id and seat = 'B';

  select ruleset_version = 'power-v2-capped' into v_capped from matches where id=p_match_id;
  v_disc_a := array_append(v_disc_a, v_bid_a);
  v_disc_b := array_append(v_disc_b, v_bid_b);

  if v_bid_a = v_bid_b and (not v_capped or cardinality(v_disc_a)<2) then
    update public.match_players set discarded_power = v_disc_a
      where match_id = p_match_id and seat = 'A';
    update public.match_players set discarded_power = v_disc_b
      where match_id = p_match_id and seat = 'B';

    -- If both hands empty (all five tied over time), recover all and continue bidding
    if (
      select cardinality(discarded_power) from public.match_players
      where match_id = p_match_id and seat = 'A'
    ) >= 5 then
      update public.match_players set discarded_power = '{}'
        where match_id = p_match_id;
    end if;

    update public.match_state
    set pending_bid_a = null,
        pending_bid_b = null,
        updated_at = now()
    where match_id = p_match_id;

    insert into public.events (match_id, event_type, payload)
    values (p_match_id, 'bid_tie', jsonb_build_object('power', v_bid_a));

    return jsonb_build_object('status', 'tie', 'phase', 'bid');
  end if;

  if v_bid_a = v_bid_b then
    v_tiebreak := true;
    v_attacker := case when random() < 0.5 then 'A' else 'B' end;
  elsif v_bid_a > v_bid_b then
    v_attacker := 'A';
  else
    v_attacker := 'B';
  end if;

  update public.match_players set discarded_power = v_disc_a
    where match_id = p_match_id and seat = 'A';
  update public.match_players set discarded_power = v_disc_b
    where match_id = p_match_id and seat = 'B';

  update public.match_state
  set phase = 'attack_commit',
      attacker_seat = v_attacker,
      advantage_seat = null,
      exchange_number = 1,
      opening_tiebreak = v_tiebreak,
      pending_bid_a = null,
      pending_bid_b = null,
      declared_school = null,
      last_result = null,
      updated_at = now()
  where match_id = p_match_id;

  if v_tiebreak then
    insert into public.events (match_id, event_type, payload)
    values (p_match_id, 'bid_tie', jsonb_build_object('power', v_bid_a));
  end if;
  insert into public.events (match_id, event_type, payload)
  values (
    p_match_id,
    'bid_resolved',
    jsonb_build_object('bid_a', v_bid_a, 'bid_b', v_bid_b, 'attacker_seat', v_attacker)
      || case when v_capped then jsonb_build_object('tiebreak', case when v_tiebreak then 'coin' else null end) else '{}'::jsonb end
  );

  perform public.wd_begin_exchange(p_match_id);
  perform public.wd_touch_match(p_match_id);

  return jsonb_build_object(
    'status', 'resolved',
    'phase', 'attack_commit',
    'attacker_seat', v_attacker,
    'bid_a', v_bid_a,
    'bid_b', v_bid_b,
    'opening_tiebreak', v_tiebreak
  );
end;
$$;

create or replace function public.wd_fetch_resolve_bundle(
  p_match_id uuid,
  p_token text
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_player public.match_players;
  v_state public.match_state;
  v_attack public.commits;
  v_defend public.commits;
  v_attacker public.match_players;
  v_defender public.match_players;
  v_adv_start text;
  v_def_seat text;
begin
  v_player := public.wd_player_by_token(p_match_id, p_token);
  if (select ruleset_version from matches where id=p_match_id) not in ('power-v2','power-v2-capped') then raise exception 'legacy_match_start_new_game'; end if;
  select * into v_state from public.match_state where match_id = p_match_id;
  if v_state.phase <> 'resolve' then
    raise exception 'wrong_phase' using errcode = 'P0001';
  end if;

  select * into v_attack from public.commits
  where match_id = p_match_id
    and exchange_number = v_state.exchange_number
    and role = 'attack';
  select * into v_defend from public.commits
  where match_id = p_match_id
    and exchange_number = v_state.exchange_number
    and role = 'defend';

  if v_attack.id is null or v_defend.id is null then
    raise exception 'commits_incomplete' using errcode = 'P0001';
  end if;

  v_def_seat := case when v_state.attacker_seat = 'A' then 'B' else 'A' end;
  select * into v_attacker from public.match_players
    where match_id = p_match_id and seat = v_state.attacker_seat;
  select * into v_defender from public.match_players
    where match_id = p_match_id and seat = v_def_seat;

  -- Advantage at exchange start = current token, unless someone already spent
  -- (spend already moved the token). Reconstruct start holder:
  if v_attack.advantage_spend is not null then
    v_adv_start := v_attack.seat;
  elsif v_defend.advantage_spend is not null then
    v_adv_start := v_defend.seat;
  else
    v_adv_start := v_state.advantage_seat;
  end if;

  return jsonb_build_object(
    'match_id', p_match_id,
    'exchange_number', v_state.exchange_number,
    'attacker_seat', v_state.attacker_seat,
    'defender_seat', v_def_seat,
    'advantage_at_start', v_state.advantage_at_start,
    'refresh_spend_seat', v_state.refresh_spend_seat,
    'attack', jsonb_build_object(
      'spell', v_attack.spell,
      'power', v_attack.power,
      'advantage_spend', v_attack.advantage_spend,
      'seat', v_attack.seat
    ),
    'defend', jsonb_build_object(
      'spell', v_defend.spell,
      'power', v_defend.power,
      'advantage_spend', v_defend.advantage_spend,
      'seat', v_defend.seat
    ),
    'attacker', jsonb_build_object(
      'seat', v_attacker.seat,
      'health', v_attacker.health,
      'discarded_power', to_jsonb(v_attacker.discarded_power),
      'stored_damage', v_attacker.stored_damage,
      'preparations', v_attacker.preparations
    ),
    'defender', jsonb_build_object(
      'seat', v_defender.seat,
      'health', v_defender.health,
      'discarded_power', to_jsonb(v_defender.discarded_power),
      'stored_damage', v_defender.stored_damage,
      'preparations', v_defender.preparations
    ),
    'caller_seat', v_player.seat
  );
end;
$$;

create or replace function public.wd_get_match_public(p_room_code text)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_match public.matches;
  v_state public.match_state;
  v_players jsonb;
  v_commits jsonb;
begin
  select * into v_match from public.matches where room_code = upper(trim(p_room_code));
  if not found then
    raise exception 'room_not_found' using errcode = 'P0001';
  end if;
  select * into v_state from public.match_state where match_id = v_match.id;

  select coalesce(jsonb_agg(jsonb_build_object(
    'seat', p.seat,
    'display_name', p.display_name,
    'health', p.health,
    'discarded_power', to_jsonb(p.discarded_power),
    'stored_damage', p.stored_damage,
    'preparations', p.preparations
  ) order by p.seat), '[]'::jsonb)
  into v_players
  from public.match_players p
  where p.match_id = v_match.id;

  select coalesce(jsonb_agg(jsonb_build_object(
    'exchange_number', c.exchange_number,
    'seat', c.seat,
    'role', c.role,
    'spell', c.spell,
    'power', c.power,
    'advantage_spend', c.advantage_spend,
    'revealed', c.revealed
  ) order by c.created_at), '[]'::jsonb)
  into v_commits
  from public.commits c
  where c.match_id = v_match.id and c.revealed = true;

  return jsonb_build_object(
    'match', jsonb_build_object(
      'id', v_match.id,
      'room_code', v_match.room_code,
      'status', v_match.status,
      'ruleset_version', v_match.ruleset_version,
      'engine_version', v_match.engine_version,
      'winner_seat', v_match.winner_seat
    ),
    'state', jsonb_build_object(
      'phase', v_state.phase,
      'phase_started_at', v_state.phase_started_at,
      'refresh_spend_seat', v_state.refresh_spend_seat,
      'advantage_at_start', v_state.advantage_at_start,
      'advantage_seat', v_state.advantage_seat,
      'attacker_seat', v_state.attacker_seat,
      'exchange_number', v_state.exchange_number,
      'opening_tiebreak', v_state.opening_tiebreak,
      'declared_school', v_state.declared_school,
      'pending_bid_a', case when v_state.pending_bid_a is null then null else true end,
      'pending_bid_b', case when v_state.pending_bid_b is null then null else true end,
      'last_result', v_state.last_result,
      'updated_at', v_state.updated_at
    ),
    'players', v_players,
    'revealed_commits', v_commits
  );
end;
$$;

create or replace function public.wd_command(p_request_id uuid,p_token text,p_command text,p_args jsonb) returns jsonb
language plpgsql security definer set search_path=public as $$
declare req wd_requests; result jsonb; mid uuid; r match_players;
begin
 if p_request_id is null or p_token is null or length(p_token)<16 or p_args is null then raise exception 'invalid_command'; end if;
 insert into wd_requests(request_id,token_hash,command,arguments) values(p_request_id,wd_hash_token(p_token),p_command,p_args)
 on conflict do nothing;
 select * into req from wd_requests where request_id=p_request_id for update;
 if req.token_hash<>wd_hash_token(p_token) or req.command<>p_command or req.arguments<>p_args then raise exception 'request_conflict'; end if;
 if req.response is not null then return req.response; end if;
 if p_command in ('create','join') then
 if p_args->>'tester_id' is null then raise exception 'tester_required'; end if;
 if p_command='create' then result:=wd_create_match_internal(p_args->>'display_name',p_token);
 else result:=wd_join_match_internal(p_args->>'room_code',p_args->>'display_name',p_token); end if;
 mid:=(result->>'match_id')::uuid;
 update match_players set tester_id=(p_args->>'tester_id')::uuid where match_id=mid and reconnect_token_hash=wd_hash_token(p_token);
 insert into events(match_id,seat,event_type,payload) values(mid,result->>'seat','tester_assigned','{}');
 elsif p_command='reconnect' then
 result:=wd_reconnect_internal(p_args->>'room_code',p_token);
 mid:=(result->>'match_id')::uuid;
 insert into events(match_id,seat,event_type,payload) values(mid,result->>'seat','reconnected','{}');
 else
 mid:=(p_args->>'match_id')::uuid;
 perform 1 from match_state where match_id=mid for update;
 r:=wd_player_by_token(mid,p_token);
 if (select ruleset_version from matches where id=mid) not in ('power-v2','power-v2-capped') then raise exception 'legacy_match_start_new_game'; end if;
 case p_command
 when 'bid' then result:=wd_submit_bid_internal(mid,p_token,(p_args->>'power')::int);
 when 'commit' then result:=wd_submit_commit_internal(mid,p_token,p_args->>'spell',(p_args->>'power')::int,p_args->>'advantage_spend',null);
 when 'refresh' then result:=wd_choose_refresh(mid,p_token,coalesce((p_args->>'spend')::boolean,false));
 else raise exception 'unknown_command';
 end case;
 end if;
 if p_command in ('bid','commit','refresh') then perform wd_touch_match(mid); end if;
 update wd_requests set response=result where request_id=p_request_id;
 return result;
end $$;

create or replace function public.wd_save_solo(p_match_id uuid,p_token text,p_data jsonb) returns jsonb
language plpgsql security definer set search_path=public as $$
declare existing matches; r jsonb; won text; final_players jsonb;
 ruleset text := coalesce(p_data->>'ruleset_version','power-v2');
begin
 if p_token is null or length(p_token)<32 or p_data->>'bot_version'<>'power-ai-1' or p_data->>'bot_policy' not in ('random','tactical','planner') then raise exception 'invalid_solo_upload'; end if;
 if ruleset not in ('power-v2','power-v2-capped') then raise exception 'invalid_solo_ruleset'; end if;
 won:=p_data->>'winner';
 if won is null or won not in ('A','B','draw') then raise exception 'incomplete_game'; end if;
 insert into matches(id,room_code,status,winner_seat,ruleset_version,engine_version,event_schema_version,created_at,started_at,finished_at,updated_at,match_mode,bot_policy,bot_version,bot_seed,data_source,solo_payload_hash)
 values(p_match_id,wd_new_room_code(),'finished',won,ruleset,'power-engine-2',1,(p_data->>'created_at')::timestamptz,(p_data->>'created_at')::timestamptz,(p_data->>'finished_at')::timestamptz,(p_data->>'finished_at')::timestamptz,
 'human_ai',p_data->>'bot_policy',p_data->>'bot_version',(p_data->>'seed')::bigint,'client_solo_replayed',wd_hash_token(p_data::text)) on conflict(id) do nothing;
 -- The row lock serializes concurrent retries. An existing unrelated game cannot be overwritten.
 select * into existing from matches where id=p_match_id for update;
 if existing.match_mode<>'human_ai' or existing.solo_payload_hash is distinct from wd_hash_token(p_data::text) then raise exception 'solo_id_conflict'; end if;
 if exists(select 1 from match_players where match_id=p_match_id) then
   if existing.match_mode<>'human_ai' or not exists(select 1 from match_players where match_id=p_match_id and seat='A' and reconnect_token_hash=wd_hash_token(p_token)) then raise exception 'solo_id_conflict'; end if;
   return jsonb_build_object('status','already_saved');
 end if;
 final_players:=p_data->'players';
 for r in select value from jsonb_array_elements(final_players) loop
   insert into match_players(match_id,seat,display_name,reconnect_token_hash,tester_id,health,discarded_power,stored_damage,preparations)
   values(p_match_id,r->>'seat',case when r->>'seat'='A' then 'Solo tester' else 'AI' end,
   wd_hash_token(case when r->>'seat'='A' then p_token else gen_random_uuid()::text end),case when r->>'seat'='A' then (p_data->>'tester_id')::uuid else null end,
   (r->>'health')::int,array(select value::int from jsonb_array_elements_text(r->'discarded_power')),(r->>'stored_damage')::int,r->'preparations');
 end loop;
 insert into match_state(match_id,phase,exchange_number,attacker_seat,advantage_seat,last_result)
 values(p_match_id,'finished',(p_data->>'exchanges')::int,p_data->>'attacker',p_data->'last_result'->>'advantage_after',p_data->'last_result');
 for r in select value from jsonb_array_elements(p_data->'records') loop
   insert into wd_records(match_id,exchange_number,seat,kind,payload,state,created_at)
   values(p_match_id,(r->>'exchange_number')::int,r->>'seat',r->>'kind',r->'payload',r->'state',(r->>'created_at')::timestamptz);
 end loop;
 return jsonb_build_object('status','saved');
end $$;

commit;
