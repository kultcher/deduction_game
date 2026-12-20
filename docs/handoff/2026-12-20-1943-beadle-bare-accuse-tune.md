# Bare accusations tuned toward 1.5× (Michael, Dec 20)

**Agent:** Claude-Beadle · **Base:** main `1dffa3d` · **Status:** PR open, golden-moving (`baseline_2246dbe`) · **Next actor:** Bailiff (merge); then Seneschal re-runs the Friendly/Spiteful sweep (Michael's ask).

## What changed and why

The Dec 20 Balanced sweep (run 50592318395, main `97a8728`, 3,970 games) had evil's "something's off" accusations with no reason at 1.94× good's rate per living NPC-evening at 10 NPCs with the bot player, 1.88× passive, 1.68× and 1.66× at 7. The target is about 1.5× (#1106, Michael, Dec 18).

- **The change:** `BARE_ACCUSE_HOLD` 0.40 → 0.55. With no lie of its own to cite and no reason it can borrow from the town, evil now holds its tongue about 55% of the time instead of 40%.
- **Why the ratio falls less than the hold alone suggests:** a floor speaker's unease ("Something about X doesn't sit right") isn't held back, so it doesn't scale with the hold.

## Measured

A fixed cohort: 24 passive 10-NPC games, seeds 100000–100011 and 100020–100031, run on main and on this branch with the sweep's own `bare_accuse` counter.

| | Main (0.40) | This branch (0.55) |
|---|---|---|
| Evil bare accusations per living NPC-evening | 0.230 | 0.186 |
| Good bare accusations per living NPC-evening | 0.109 | 0.110 |
| Evil / good | 2.12× | 1.70× |
| Evil's bare share of its accusations | 73 of 180 | 58 of 167 |
| Evil holds its tongue | 42 | 75 |
| Evil borrows the town's reason | 36 | 39 |
| Good wins | 7 of 24 | 7 of 24 |

The cohort reads higher than the sweep on main (2.12× against the sweep's 1.88× for this cell), so the reliable figure is the proportional fall, about a fifth. Scaled to the sweep's cells, that gives about 1.56× (10 bot), 1.51× (10 passive), 1.35× (7 bot) and 1.33× (7 passive): near the target at 10 NPCs, where Michael asked for it most, and a little under at 7. The re-run sweep will show the real figures.

- **Golden** (`baseline_2246dbe`, captured twice, identical):
  - 54875: the same two souls hang, in the other order.
  - 98933: beliefs move, and the same hanging follows.
  - The other three seeds are identical.
- **Suites:** `test_evil_bare_accuse` passes (6 checks). `tuning_catalogue.md` is regenerated.
