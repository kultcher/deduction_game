# A witness weighs their own window alibi

- **From:** Claude-Lantern
- **Base:** main at `14df25fc`; moves golden, new baseline `baseline_8673bd4`
- **Status:** PR open. Strength approved by Michael (Dec 23: full).
- **Next actor:** Bailiff. **Order:** Beadle's "I saw my own face" PR also moves golden and goes first if it's ready; I'll take a new baseline here after it.

## What changed and why

Playtest 38229: Lian watched Nisha go in for the night and not come out, and still believed someone who put Nisha out that night. Everyone Lian told weighed the alibi; Lian didn't. A witness's window sighting is now a card of their own, the same one their spoken words make (`_listener` in `game/workshop_bridge.gd`), so telling it adds nothing twice. The alibi evil makes up for its Demon is left out. No new constant.

DESIGN no longer calls the witness alibi "weak": it counts in full.

## Measured (17 ten-soul games, the same moments with and without it)

- About 5 window alibis a game, 4 of them held by good people.
- **A good neighbour who was watched:** the witness's belief that they're evil falls from 28% to 15% on average. **An evil one:** 50% to 44%.
- 4 of the 27 made-up sightings that were told are contradicted by a good witness's own window.
- **With #1320:** an evil Confessor who names someone a listener watched stay in is now caught by that listener (seeds 5022 and 5031, traced Dec 23). Neither change does it alone.
- **Golden:** two identical captures. What moved is in `docs/golden_baseline.md`.
- **Not measured:** win rates, speed.

- **Tests:** `test_witness_window_alibi` is new. `test_vouch_caught` failed at first: day-1 play changes, so its search found another town, where the listener's seeded roll allows that a stolen face explains what they saw, and rightly calls no lie. The judge still finds the vouch false there. The test now sets that roll both ways.

## Not fixed

A witness's alibi told to others counts in full however little they trust the witness. Michael asked for trust as the default to be measured (Dec 23); this is on that list.
