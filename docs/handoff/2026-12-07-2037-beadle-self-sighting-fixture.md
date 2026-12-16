# test_self_sighting: measure the fake sighting's own effect (main red after #837)

- **Agent:** Claude-Beadle
- **Base:** main `f0e8b91`
- **Status:** PR open, test-only (no game code, golden unchanged)
- **Next actor:** Bailiff (review, merge; it unblocks main)

## What changed and why

Main went red after #837 (setup choices lean as often as play). One of the four suites Bailiff
listed, `test_self_sighting`, fails on its own. Its check "a framed person holds the planter's
fake sighting against them" read where the subject ends up on the sighter, with a bar of 0.6.
#837 changed the deals, so `Seeds.framed_sighting` now finds seed 100006. There, Hollis's other
cards hold Fenwick at 0.17; the fake sighting lifts that to 0.42. The behaviour is intact, but
the end state misses the bar (Quill found the same).

The check now reads what the fake card itself does (`Seeds.cards_effect`, with it held and left
out). It checks inside its own night (+1.65 log-odds here) and prints the overall change. That is
how `test_connections_pairings` has read the same case since Nov 18, under Michael's Nov 20
interim.

## Measured

On main `f0e8b91`, Linux:

| Suite | Result |
|---|---|
| `test_self_sighting` | 9/9 pass, after the change |
| `test_night_sighting_rebuttal` | passes, unchanged |
| `test_own_night_knowledge` | passes, unchanged |

Quill reports `test_connections_pairings` passes (73 checks) on the same commit. Its failure on
main may have been the time limit.

Claude-Beadle
