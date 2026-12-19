# Wizard Duel — Playtest Rules

Reduce the other wizard to **0 health**. Both players start at **12 health**. Take turns attacking; the other player defends. One attack and its defense form an **exchange**.

## Components and setup

Each player has the same **six attack spells**, **four defense spells**, and **five power cards numbered 1–5**. Track health, discarded power, stored damage, and preparation bonuses. Share one Advantage token.

Spells are always available and return after use. Only power cards are spent. Keep discarded power face up; both players may inspect it.

**Choose the first attacker (capped re-bidding):** secretly choose one available power card each, then reveal and discard both. The higher bid attacks first. If both bids tie, each player secretly bids once more with a remaining power card. Reveal and discard both of those cards too. The higher second bid attacks first. If the second bid also ties, flip a fair coin to choose the first attacker and start combat immediately. Neither player starts with Advantage.

**Example:** Both players bid Power 1, then both bid Power 3. All four bid cards remain discarded. Each player starts combat with Power 2, 4, and 5 available. The coin flip chooses who attacks first.

After a single decisive bid, each player starts with four power cards. After a re-bid, each starts with three. This creates an opening choice between buying initiative and saving strong power cards for combat.

## Card list

### Reading the cards

| Symbol | Meaning |
|---|---|
| **⚔** | Damage |
| **🛡** | Prevention |
| **◆** | Gain Advantage |
| **↩** | Recover a power card from your discard |

**Power** is the number on your committed power card. Add it to the card's printed **⚔** or **🛡** value, then add any bonuses. For example, **1 ⚔** at Power 4 deals 5 damage; **2 🛡** at Power 4 prevents 6.

**Gather and Delayed replace the normal attack calculation.** Their text tells you what to do instead. Prevention reduces incoming damage to a minimum of 0. “Damage gets through” means damage remaining **after prevention**. “Next attack” and “next defense” mean your next turn in that role.

On physical cards, use black sword and shield symbols, and a solid black diamond. Keep the same symbols throughout.

### Attack spells

| Spell | School | Rule text |
|---|---|---|
| **Full** | Fire | **3 ⚔** |
| **Feint** | Fire | **1 ⚔**<br>◆ vs. **Full Defense**<br>◆ vs. **Reversal**, if damage gets through |
| **Partial** | Ice | **2 ⚔**<br>Next defense: **+1 🛡** |
| **Gather** | Ice | **No new damage.**<br>Discard played power. ↩ **Power + 1**.<br>If unavailable, ↩ played power instead.<br>No Advantage award. |
| **Hex** | Illusion | **1 ⚔**<br>Defender discards their **highest power** instead of played power. |
| **Delayed** | Illusion | **Store Power as damage**, plus attack bonuses.<br>Add it to your **next attack**.<br>No new damage now. |

### Defense spells

| Spell | Rule text |
|---|---|
| **Full** | **3 🛡** |
| **Partial** | **2 🛡**<br>Next attack: **+1 ⚔** |
| **Counter** | **1 🛡**<br>◆ if damage taken **≤ half incoming damage** (round half down). |
| **Reversal** | **0 🛡**<br>If your Power is higher, deal the **difference** to the attacker. |

Partial Defense prepares its bonus even if you take damage. For quick scanning, read each card from top to bottom: **value → next-turn bonus → special effect**. Attack cards also show their declared school. Gather and Delayed use effect text in place of a damage value.

## How to play an exchange

1. **Refresh.** If your power hand is empty, recover all your discarded power cards. The player who began this exchange with Advantage may spend it to recover all their discarded power now instead.
2. **Commit the attack.** The attacker may publicly spend Advantage for **+2 damage**, then announces their spell's **school**. They commit one spell and one available power card face down.
3. **Commit the defense.** The defender chooses one defense and one available power card face down. Before revealing, they may publicly spend Advantage for **+2 prevention**.
4. **Reveal and resolve.** Reveal both spells and power cards. Add damage and prevention bonuses. Subtract prevention from incoming damage; the defender loses the remainder as health. Apply Reversal damage at the same time.
5. **Finish.** Apply spell effects, determine Advantage, and discard committed power cards unless a spell says otherwise. Return spells to availability. If both wizards survive, swap attacker and defender.

**Example:** Full attack at power 5 deals 8 damage. Full defense at power 3 prevents 6. The defender loses 2 health. Since 2 is positive and no more than half of 8, Advantage stays where it is.

## Advantage

Use **incoming damage before prevention**, including arriving Delayed damage, to find the halfway point. Round half down.

| Damage taken by defender | Who gains Advantage? |
|---|---|
| **0** | Defender |
| **1 through half** | No change |
| **More than half** | Attacker |

**Spell exceptions:**

- **Feint:** against Full defense, the attacker always gains Advantage. Against Reversal, the attacker gains it if any damage gets through.
- **Counter:** the defender gains Advantage at 0 through half damage.
- **Gather:** awards no Advantage, even when stored damage arrives.
- **Delayed with no arriving damage:** Partial defense or Counter gains Advantage; Full defense or Reversal leaves it unchanged.

**Spending Advantage:** Only its owner at the **start of the exchange** may spend it, once that exchange. Choose either refresh or the combat bonus. Spending immediately passes the token to the opponent. Resolve Advantage normally afterward: you can win it back. If resolution says “no change,” it stays with its current owner. Gaining the token during an exchange does not let you spend it that exchange.

## Timing reminders

- **Preparations:** Each +1 applies only to your next turn in the matching role, then expires. Repeated preparations of the same kind do not stack.
- **Gather:** Uses up your next-attack preparation without adding damage. An attacking Advantage boost adds +2 only if stored damage is arriving. The defender still plays and spends power normally; Reversal can still hurt the attacker.
- **Delayed:** On your next attacking turn, add stored damage to the new spell's damage and prevent the combined total **once**. Stored damage also arrives if you play Gather or another Delayed. A new Delayed stores a new packet while the old one arrives. There is no second power cost to release stored damage.
- **Delayed bonuses:** A next-attack preparation or attacking Advantage boost used when casting Delayed increases the stored damage. It does not increase an older packet arriving that turn.
- **Reversal:** Compare the two **power-card numbers**, without bonuses. Retaliation does not affect Advantage. It also works against Gather and Delayed.
- **Hex:** The selected defensive power remains in hand unless it was also the highest available card. Discard exactly one defensive power card.
- **Victory:** Finish the whole exchange. A wizard at 0 or less health loses; if both reach 0 or less, the game is a draw.

## Strategy for your first games

- **Think about the cost of initiative.** A high opening bid increases your chance of attacking first but spends a strong card. A low bid lets you retain stronger cards to defend or counterattack.
- **Read the school and count the cards.** On defense, use the declared school to narrow down the two possible attack spells. Look at the attacker's available powers, stored damage, preparation, and any announced boost. Estimate what the strongest immediate attack could do and whether you can afford the risk of a weaker defense.
- **Plan through your next turn.** Full handles immediate damage or prevention; Partial prepares the other role. Feint can earn Advantage even when Full defense stops all its damage. Counter can earn Advantage if you take no more than half the incoming damage. Use Hex to deny a high power when the opponent is relying on it.
- **Watch your last power card.** An empty hand automatically recovers before the next exchange. Spending your last card can set up a strong next turn, but a low final power may expose you to Reversal. Reversal uses the raw committed power difference and can hurt an attacker playing Delayed or Gather, even with no immediate incoming damage.
- **Make a plan for stored damage.** When casting Delayed, think about which power will remain for your next attack and your intervening defense. When your opponent stores damage, consider saving high defense power, refreshing before the hit, or putting enough pressure on them to win before it arrives.
- **Choose between an Advantage boost and refresh.** Boosting adds +2 now. Refreshing can recover several strong power cards at once. Either passes Advantage to your opponent, so account for what they may do with it on the following exchange.

In a best-of-three, watch how your opponent changes their bids and spell choices after seeing your previous plays. Try to anticipate those changes.

## Post-game questions

Record both revealed bids in each opening round, whether the opening required a coin flip, who attacked first, the winner or draw, final health, and approximate play time. For a best-of-three, record each game's result as well as the series result.

1. **Opening bid:** What were you willing to spend to attack first? Did that change after playing a rematch?
2. **Capped opening:** After two tied bids, did starting with three cards make the opening more interesting or too restrictive? Which cards did you miss, and how did you plan your first recovery?
3. **Clarity:** Which card or timing rule made you stop to check the rules?
4. **Reads:** Describe one choice you predicted correctly. What information helped?
5. **Misdirection:** Did you fool your opponent, or did they fool you? Did knowing the school help?
6. **Choices:** Did any spell feel like the automatic best choice? Which spells felt hard to justify?
7. **Power:** Did tracking spent power change a decision? Did Gather or refreshing create a meaningful tradeoff?
8. **Advantage:** Did earning, holding, or spending it change your plan? Was its movement easy to understand?
9. **Delayed and preparation:** Could you track these effects easily? Did they create interesting openings or feel unavoidable?
10. **Pace and agency:** Did the game feel tense, repetitive, too short, or too long? Could you recover after falling behind?
11. **Next game:** What would you change about your strategy? What one rule would you most want to test differently?

If a pair never ties twice, run a separate opening trial after the best-of-three: both bid 1, then both bid 3, flip the coin, and play four exchanges or until a duel ends. Answer question 2 based on that experience. Keep this trial out of the competitive series score.

---

Version: capped re-bidding playtest candidate; power-card combat with bank-power Delayed and automatic Partial defense. The capped opening is for the next playtest build or tabletop testing; check that an online build uses this rule before playing with this guide. The combat rules use the same power-v2 engine tested in the agent duels.
