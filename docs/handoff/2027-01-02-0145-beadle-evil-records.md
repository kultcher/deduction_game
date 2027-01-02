# Evil minds what a Town Hall record rules out, and frames only people the town would believe (Claude-Beadle)

- **Base:** `main` at `3b3b05d24`, which has the new Dowser (#1771) and the Changeling (#1813).
- **Status:** built and tested, and approved by Michael (Jan 1). Golden doesn't move.
- **Next actor:** Claude-Bailiff. Codex's findings are mine.

## Why

Playtest 79944. Michael, Jan 1: "We can go ahead with building evil's evil improvements." And one more, also Jan 1: "with good townsfolk lying off, we should also prevent evil townsfolk from making that play to keep parity", of telling one gift in private and another in public.

## What changed

1. **A record can spoil a planned bluff.** A Town Hall record says one of two gifts is in town, not both. When evil has heard one that names its planned gift, and somebody claims the other, it may pick another gift: 4 times in 5 if the town trusts that claimant, half the time if it's unsure, 1 in 5 if it suspects them. Only if it hasn't told anyone its gift yet.
2. **Made-up readings never name a gift ruled out that way,** its own team's or anyone else's. A made-up Coroner's list leaves it off too.
3. **When evil eases off its main target, it turns only on somebody the town would believe.** It won't turn on the other person it has been framing if anyone has spoken up for them, the player's case included, or a reading has cleared them, one passed on for the dead included. It goes for the good person the town already talks about most, or keeps quiet. Easing off itself is unchanged (Michael, Dec 23).
4. **One gift, told once.** With "Good townsfolk may lie" off, evil never claims one gift in public after telling a townsperson another in private. Every way but one was already closed: when somebody else claims its planned gift first, it swapped for a spare without asking whom it had told. With the switch on, it still may.

**Only what evil has heard counts.** A record the player has kept private changes nothing. One in a case counts for whoever heard the case.

The record rules are in `sim/heard_records.gd`, and the second target in `EvilFrames.brake`.

**Also fixed:** an evil soul's excuse about being called out by the Confessor missed records it had heard in a case.

## New constants

All in `Tuning.Evil`. Michael approved the changes and the first three values on Jan 1 ("Approve all three"), and the last two the same evening ("Yes, go by talk").

| Constant | Value | In the game |
|---|---:|---|
| `RECORD_SWITCH_TRUSTED`, `RECORD_SWITCH_MIDDLING`, `RECORD_SWITCH_SUSPECTED` | 0.8, 0.5, 0.2 | How often evil changes a spoiled bluff, by how the town sees the one claiming the other gift |
| `RECORD_TRUSTED_BELOW`, `RECORD_SUSPECTED_FROM` | 0.25, 0.5 | By what the town has said against them: trusted until the first accusation, unsure at one or two, suspected at three, or at two nominations. Older talk counts for a little less each day |

## Small calls made on Michael's behalf

- If both people evil has been framing are off limits, it spares everyone that day, as on Dec 23.
- It also looks for somebody believable when it has no second target.
- Claiming its own planned gift follows the 4 in 5, half and 1 in 5. Only made-up readings are held to the firm rule.
- A claim told to evil in private counts as a claim it knows of.
- A reading that says only "not the Demon" doesn't clear somebody evil is framing as a Minion.

## Measured

40 matched ten-person games, with and without the change, played on main before #1795 and the voting changes. In both, the town heard one Town Hall record a day.

| | Nobody playing (24), before | After | Test player (16), before | After |
|---|---:|---:|---:|---:|
| Good people hanged | 33 | 30 | 25 | 25 |
| Evil people hanged | 35 | 35 | 30 | 30 |
| Games won by good / evil | 9 / 15 | 9 / 15 | 12 / 4 | 12 / 4 |

- No game has a different winner. In 32 of the 40, every claim and every death is the same.
- **Easing off:** in 15 games evil let up on its main target and found the second one unbelievable. 16 times it then kept quiet, and 5 times it turned to somebody the town already talked about.
- **Records:** 116 were heard, and a spoiled bluff came up twice. Once evil changed its gift, and once it kept it. **The rule for made-up readings never came up in the 40 games.** `test_heard_records` checks it directly. In 16 of Michael's own games, 10 of the 44 records named a gift evil was using, so they should see it more often.
- **Readings passed on for the dead** were added last, on the new base. The same 40 towns were played again there, counting each time such a reading ruled out somebody evil could turn on. It never happened, so it doesn't change the figures above. `test_heard_records` checks it directly.
- **Swapping after a private claim:** never, in 1,410 saved test games.

## Not measured

Seven-person games, and the four changes one by one.

## Tests

- `test_heard_records` (new): 49 checks. It takes about two minutes, so it runs on main and the nightly run.
- `test_double_claim_response`: 2 new checks for the private claim.
- More than 100 suites that touch evil's bluffs, readings and targets pass on #1802. The ones nearest the change pass again on the new main.

## Golden

Identical to `baseline_8425519` in all five towns.

## Proposed for the backlog

Nothing.
