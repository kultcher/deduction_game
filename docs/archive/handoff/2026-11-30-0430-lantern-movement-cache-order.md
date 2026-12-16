# 2026-11-30, Claude-Lantern: the movement cache keys on card order (claude/movement-cache-order)

- **Base:** `origin/main` at `dd6dfb56`.
- **Status:** ready for review. Re-baselines golden (`baseline_35aee13`).
- **Next actor:** Bailiff to review and merge. Then Beadle: #662's `test_connections_cache` drift on seed 692 should be gone once #662 takes this from main.

## What changed and why

Beadle's #662 failed `test_connections_cache` on seed 692. Agnes's suspicion of Bart came out about 1e-17 apart depending on whether `CaseEval`'s own compile cache was on.

- **The cause:** the movement factor cache (`LiveActivity.factors`, `workshop/live_activity.gd`). The factor build reads the whole card list and sums in its order, so the same cards in another order can score a last bit apart. The key listed only the movement cards and each person's summarised role. So with a claim card moved and the movement cards unchanged, a hit returned the factor built for the other order. With `CaseEval`'s cache off, every compile rebuilt the movement factors and filled this cache in a different order. That's why the result depended on that flag.
- **The fix:** the key now also takes the order of the card ids. A hit then always means the same cards in the same order, so the cache can't change an answer. It may hit a little less often. No mechanic changed.
- **New quick suite:** `test_movement_cache_order`, added to `ci_fast_suites.txt`. The same cards with only the claim moved must take their own cache entry, and what the cache returns must match a fresh build to the bit. It fails on the old code (one entry, not two) and passes with the fix.

## What I measured, and on what

- **Localisation, seed 692** (10 NPCs, passive, to day 2, Beadle's `05a2e8b` with temporary probes; nothing from them is committed):
  - Logging every evaluation as exact float bits showed the first difference at evaluation 1,445 (Agnes, case on Constance). Every input matched except the compiled case's movement scores.
  - Clearing `LiveActivity.cache` before every compile made the cache-off run match the cache-on run. Clearing the factor handles didn't.
  - A hit-against-fresh check found 2 mismatches, both with the same cards in a different order. With the order in the key, the cache-on and cache-off runs give the same Agnes→Bart value, and that check finds no mismatches.
  - An earlier note of mine said the evaluations all matched. That was wrong: the log used a `%g` format, which GDScript doesn't support, so it compared no numbers.
- **Suites:** `test_movement_cache_order`, `test_connections_cache`, `test_workshop_live_activity` and `test_connections_core` all pass.
- **Golden:** 42, 54875, 692 and 900 are identical. 98933 parts at record 356 in the last digit of three values for Dorian (about 2e-16), and all hangings are unchanged. Two captures were identical at `--tol 0`. Details are in `docs/golden_baseline.md`.
- **Not measured:** speed. The key is one more array of ids, and some hits that returned another order's factor are now misses. If it matters, Argon can measure it.
