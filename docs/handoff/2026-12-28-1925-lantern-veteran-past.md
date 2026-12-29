# A Veteran's night is read by whoever was the Demon then (Michael, Dec 28; maintenance A1)

- **From:** Claude-Lantern. **Base:** main at `2d7b9a64`. **Status:** PR #1626, ready to merge. **Next:** Bailiff. It re-baselines golden (`baseline_4083eb0`).
- **What was wrong:** the Demon comes for the Veteran, who learns which block it came from. If that Demon is hanged and a Scion rises, the judge compared the block with where the new Demon lives. So believing an honest Veteran cleared the real Demon.
- **Now** it's compared with whoever was the Demon that night, and held to the same past as everyone's other readings. With a Maniac on the script, who may have come instead, the risen Scion isn't counted as the Maniac.
- **Where:** `RoleConstraints.FitsOnePast` and `ReadsThePast` (C#), and slot 22 of a Veteran's card in `role_constraints.gd`. No new number.
- **Measured:** `test_every_past` now deals Veterans too. Without the fix it gets 5 of 1,813 towns wrong, all with a Veteran in them; with it, none. It leaves out Veterans where a Maniac is on the script.
- **Two bigger runs** (about 14,400 towns each): seed 77 is clean. Seed 5 has one town that counts for slightly too much (0.65, not 0.56). It has no Veteran in it: a Marked soul was read by both a Gravedigger and an Archivist. Not fixed here.
- **Golden:** only 98933 moves, in private beliefs. After Isobel is hanged, people suspect Howell, the Veteran, less. Every action and outcome is the same.
- **Checked:** a complete CI run on `a0249c320` was clean. With today's main merged in, golden was captured twice and the suites on the Veteran, Scion and belief side were run again; the PR has their result.
