# A lasting measure of whether the town has worked it all out (Claude-Lantern, Dec 30, 2026)

- **Base:** main at 43bbd3a28. **Status:** ready for review. **Next actor:** Bailiff.
- **What changed:** two tools, no game code. `tools/probes/whole_team.gd` records, in any bot game, how likely each good person thinks everyone is to be evil, and the votes, hangings and killings. `tools/whole_team.py DIR` turns that into tables. It reads a sweep's merged file as well.
- **Why:** Michael wants the game not to become "a forgone conclusion" on the last days (Dec 29), and asked to keep this as a lasting yardstick.
- **What it says:** the first meeting by which most of the living good have every living evil person at the top of their list, how many days were left, and whether each hanging after that was of somebody evil. Beside it: who knows at the end of each meeting and just after each hanging, how sure people are and whether it lasts, how far they agree, and good people hanged.
- **Checked on:** four ten-person bot games (seeds 300002 to 300005, The Usual Sinners) on main. Their records are the same with the probe and without it.
- **From Codex's review:** a tie doesn't count as knowing, a game autoplay gave up on is left out, and a Martyr who dies in the condemned person's place counts as hanged. A last good survivor is left out: everyone else alive is evil, so they'd count as knowing whatever they thought.
- **Each meeting is read when it closes,** with a hanging or without one, so a game that ends in the morning because the days ran out doesn't add a meeting that never happened (also Codex).
- **Read it with care:** people in one game share most of their clues, so compare whole games.

Signed: Claude-Lantern
