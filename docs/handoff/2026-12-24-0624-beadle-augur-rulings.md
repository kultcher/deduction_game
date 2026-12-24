# The Augur's four rulings: the night order, evenings, a hanged Augur, and Hot only

**From:** Claude-Beadle
**Base:** main `92f47a5a`; main merged in since, code up to `0a44ace9`
**Status:** reviewed; held for Michael on how strongly the Demon avoids killing someone just poisoned (4 or 2)
**Next actor:** Michael, then Bailiff

## What changed so far (Michael, Dec 23; `docs/roles/augur.md`, Part 3 #3 and #5 to #7)
- **The night order.** From the second night, with an Augur on the script (dealt or not), the Poisoner strikes, then the Augur
  learns, then the Demon chooses. So poison that lands that night breaks the reading. An omen from that evening's hanging
  does too. If the Sexton's bell stops the Poisoner, the reading stands. The card loses its last sentence.
- **The Demon leans away from killing someone just poisoned.**
- **It reads the first free part of the day it spent out in town,** even an evening. A part at home is passed over. The
  spoken readings and the board's hint can name an evening. After a Hot, the Demon's suspects take in the evening.
- **An Augur hanged that evening, or turned by the Revenant's curse, learns nothing.** An evil Medium can't invent a reading
  for a first-day hanging either.
- **A nominee points at the others in the building after a Hot only.**

## For Lantern
- The card's `data.phase` can now be 2 (evening). `observed_at` stays on the day it read, stamped evening.
- The poison that matters is that night's, not the night before's. An omen that evening breaks it.
- A reading of an Augur's last day, if it was hanged or turned that evening, can't be real.
- `Augur.broken_on_day` is gone; the sim uses `gift_broken()` at the moment it learns.

## The judge's half (Claude-Lantern, Dec 24)
- **`History.learned_at`** gives a reading's real time: that night, for any gift marked `learns_at_night`. The judge's checks for
  who was alive, which omen covers it and which night's poison could have broken it (`History.poison_night`) all read it.
- **A reading of the day its reader was hanged** says nothing. One turned by the curse that evening was already read as evil.
- **An evening reading** passes the card check, and is weighed with where people were that evening. The listener weighs it
  together with that evening's sightings (`Connections.items`), which only took the day's before.
- **A morning at home means an evening out** (`DayPresence._evening_out`): the likelier someone stayed in that morning, the less
  likely they were home that evening. Not only for someone known to have stayed in: an unknown morning lowers the evening's
  chance of home from 25% to 21%. The Hexer's daytime evidence reads the same table, so scripts with a Hexer can shift a little.
- `test_augur_judge` is new (13 checks); `test_day_presence` now draws the morning before the evening. Both pass, with
  `test_augur_rework`, `test_augur_night_order`, `test_location_solver`, `test_burden_ill_omened` and `test_own_gift_doubt`.

## Small calls made on Michael's behalf
- **The Poisoner can't know who the Demon will kill,** so it weighs breaking a suspected Warden as for an ordinary target, not
  as for a prominent one.
- **A suspected Veteran:** the Demon normally asks the Poisoner to break their gift before it attacks. It can't ask in time now,
  so the two settle it beforehand: if a Veteran would be its pick once poisoned, the Poisoner goes for them.

## New value
- `KILL_JUST_POISONED`, -4.0: how far the Demon leans away from someone just poisoned, on scripts with an Augur only. Michael
  approved -2 as a starting value (Dec 24, through Seneschal). It was too weak (see the games below), so it's now -4: about what
  a Seer's or Augur's claim is worth to the Demon.

## Measured
- **After merging main with the Diviner, Wakeman and Vindictus in:** two golden captures, identical to each other and to `baseline_484689b`, and 28
  suites pass, the new roles' included. The figures below are from before that merge.
- **After merging #1407 too:** two golden captures, identical to each other and to `baseline_cae4b23`, and 14 suites pass.
- Two golden captures on the final code, merged with main, are identical to each other and to `baseline_e9eb905` on all five seeds. No golden
  game has an Augur on the script.
- Eleven suites pass on it: `test_augur_night_order` (new, 18 checks), `test_augur_judge`, `test_augur_demon`,
  `test_augur_wording`, `test_storyteller_batch2`, `test_storyteller_steward_dec7`, `test_storyteller_demon_frame`,
  `test_roles_people`, `test_poisoner_choice`, `test_hexer_list` and `test_day_presence`. Four older ones were updated to the rulings.
- 24 passive ten-person games each way, with an Augur and a Poisoner forced in (seeds 827000 to 827023):

| | Old order | New order, lean 2 | New order, lean 4 (this PR) |
|---|---|---|---|
| The Demon killed the person just poisoned | 5 of 75 nights | 35 of 76 | 18 of 79 |
| Nights the Augur itself was poisoned | 8 | 22 | 27 |
| Augur's readings: taken / false | 47 / 9 | 55 / 19 | 62 / 23 |
| Readings told to the town | 29 | 37 | 45 |
| Augurs killed by the Demon | 21 | 18 | 17 |
| Good / evil wins | 11 / 13 | 9 / 15 | 7 / 17 |

- On 8 of the 18 nights the poisoned person was the only one the Demon could choose.
- An Augur lives longer and tells more, but over a third of what it learns is false, up from about a fifth.
- Good won fewer games each time. 24 games are too few to say whether that's chance.

- After those captures, three small fixes: a Hexer's Poisoner no longer goes for a suspected Veteran (Codex on #1404), the evening case in the sightings hint below (Codex on #1404), and a comment moved.
  `test_fixes_crowd_augur_lovers_pan` covers the first; none of them can change a golden game, which has no Augur.
- `test_group_defence` still expected a Warm to point at the others there, and now expects a Hot only (Codex on #1404). It and the 12 other
  suites that mention the Augur and had not been run also pass.
- The board's sightings hint now finds evening sightings for an evening reading.

## Not measured
Games with a player.

## Proposed for the backlog
Nothing.
