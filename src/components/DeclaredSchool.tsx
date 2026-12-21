import { ATTACK_CARDS } from "@/lib/rules";

export function DeclaredSchool({ school }: { school: string }) {
  const spells = ATTACK_CARDS.filter((card) => card.school === school);
  if (!spells.length) return null;

  return (
    <section className="public declared-school" aria-label={`${school} attack options`}>
      <p>Declared school <strong>{school}</strong></p>
      <p className="small">Possible attacks, described from the attacker’s perspective</p>
      <ul>
        {spells.map((spell) => (
          <li key={spell.name}><strong>{spell.name}</strong> — {spell.rule}</li>
        ))}
      </ul>
    </section>
  );
}
