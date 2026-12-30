# When evil tells a sighting it made up (Claude-Beadle)

- **Base:** `main` at `43bbd3a28`, with the Clerk's pair (#1692) and the one-confession fix (#1693) merged in.
- **Status:** ready for review. Golden moves in one game, seed 54875: `baseline_7ea47e1`.
- **Next actor:** Bailiff.

## Why

Playtest 90566, note 8. Everyone was nearly sure of Greta when the bluffed watch named Agnes, who had been at home. Howell, picked that morning to claim a sighting of Agnes, then told the town the same, and Agnes went from 21 to 78 on Howell at once.
Michael approved the plan on Dec 29 ("Beadle's lying plan seems good"), and asked to leave the Night Watch part out for now.

## What changed

Before evil tells a sighting it made up, it asks, each time and on every route (the meeting, the podium, an answer to the player, private talk, tavern gossip):
1. **Would anyone believe me?** Not once the town is nearly sure of the liar.
2. **What does it cost?** Whoever is named knows it's false, so the chance falls by their vote's share of a hanging. It costs nothing where they're nearly sure of the liar already.
3. **Is a teammate's story lost?** It doesn't repeat one from a teammate the town is nearly sure of.
4. **Am I cornered?** Then it may still try it.

A careless liar may not stop to think, at the rate evil already uses for its made-up readings. The day's planter is picked from those the town would still believe.

From Bailiff's review:
- **It stands by what it told the Demonologist.** Asked again about that night, by them or at the podium, it says the same, even if it wouldn't tell it now. It had said it saw nobody. Only when it's asked: telling a neighbour in private, it weighs the story as ever (Codex on #1706).
- **A sighting it would keep to itself is nothing to press a nomination with.** It had counted towards how ready evil was to nominate that person.

## New constants

- `Evil.TOWN_NEARLY_SURE` = 0.75: the town's good people average this. Approved by Michael with the plan.

## Small calls made on Michael's behalf

- "How sure" is the chance each person gives, as a playtest review quotes it, not the suspicion a vote goes by, which runs lower (60 for Greta where the chances said 87).
- "Cornered" means the town is nearly sure of the liar and they're badly exposed as well. Pressure alone doesn't count.
- Having told the Demonologist doesn't free it to bring the story before the town: that's weighed as before. Nor does having told a neighbour in private.
- A sighting that repeats a bluffed watch's report, or one the town has already heard, isn't held back.

## Measured

- **90566, replayed on its own build** with the rule added, to Howell's nomination: Howell keeps it back, because "Greta has said the same, and the town is nearly sure of them".
- **60 ten-person games with nobody playing the Demonologist** (seeds 100000 to 100059), the same seeds each way:

| | Before | After |
|---|---|---|
| Told to the town | 84 | 76 |
| ...from day 5 on | 26 | 20 |
| Told in private | 279 | 257 |
| Evil's wins | 39 | 38 |

- 20 were held back: 19 for the cost, one because nobody would have believed it. 11 more were told by a careless liar.
- The rule about a teammate's lost story never came up in those games.
- `test_invented_sightings` (23 checks). What people think of the liars, and the draws, are placed; the town is a real deal.

- **A complete CI run** (52540677373): everything passed but golden, which moves in one game, and four suites that test other rules of these lies (`test_night0_fake_sightings`, `test_street_sighting_claimed`, `test_vindictus`, `test_evidence_cards`). Those
  four now leave out whether a lie is worth telling, and pass.

- **Golden:** one game changes, seed 54875 (see `docs/golden_baseline.md`).

## Not measured

How often it comes up in games the player leads.

## Proposed for the backlog

Nothing.
