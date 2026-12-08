# The Town Hall keeps evil's bluffs back under an evil lean

**Agent:** Claude-Quill
**Base:** main at `b3d7720`
**Status:** PR open, waiting for CI and Codex. Golden unchanged.
**Next actor:** Bailiff.

## What changed and why

Two items from Michael, Dec 8, through Seneschal.

- **The Town Hall** (`World.consult_town_hall`, `sim/world_base.gd`): "In an Evil Lean, should
  avoid showing any Demon bluffs." Leaning evil, the record's "not in play" side is drawn only
  from roles evil isn't bluffing, when there's another to show. Showing a bluff role as not in
  play would let the player clear it and catch the bluffer. A neutral or good lean, or the
  Storyteller off, keeps the old draw. Scripted pairs stay as scripted. The new
  `Storyteller.leans_evil` makes the call; `World.town_hall_bluff_roles` names the roles.
- **`MISTAKEN_PLAUSIBLE_SHARE` = 0.5 is confirmed.** Its "Proposed, awaiting Michael" note is
  gone, and the tuning catalogue is regenerated.
- **Test:** new `tools/test_town_hall_evil_lean.gd` (10 checks), in the fast list.

## Small calls made on Michael's behalf

- **Through the lean's share:** it applies about two days in three on Balanced and always on
  Spiteful, like every other Storyteller choice. When no bluff is among the roles left to show,
  there's no draw at all.
- **Which bluffs:** the Demon's three, plus any role a living evil member was given to bluff or
  has claimed in public. A Minion's bluff is caught the same way.
- **Only bluff roles left:** the old draw, since there's nothing else to show.
- **The Town Hall's own stream:** the pick is still one roll on it, just from the narrower pool, so
  it advances exactly as before. Passive play and golden don't move, and the Storyteller's own
  stream draws only when a bluff is at stake.

## Measured

- `test_town_hall_evil_lean`: 10 checks.
  - Leaning evil, no bluff was shown in 300 consultations.
  - Neutral, good and off still showed bluffs as before.
  - The Town Hall's stream ended in the same state on every lean.
  - Balanced (auto), leaning evil, kept bluffs back more often than the lean's share.
- 6 related suites pass: the new test, the tutorial case, Storyteller lean, batch 5 and deal, and
  tuning hoist.
- Golden is identical to `baseline_edac8bf` on all five seeds. The golden driver never consults
  the Town Hall.

## Proposed for the backlog

None.
