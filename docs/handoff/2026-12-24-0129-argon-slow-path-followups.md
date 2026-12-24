# 2026-12-24-0129 — Argon — Restore slow-path decision comments & time seed 692 (PR #1338/#1344 follow-ups)

- **Base:** `c4da6c94dc6fd9307cdb925a113f73ac0b2a21b8` (`origin/main`, `BASELINE = tools/golden/baseline_f801a3c`), branch `argon/slow-path-followups`
- **Status:** Ready for CI/Codex, Lantern, and Bailiff.
- **Next actor:** CI/Codex -> Lantern -> Bailiff.

## What changed and why

Follow-ups from Lantern's review comments on PRs `#1338` and `#1344` (both merged into `main`):

1. **Restored inline decision comments in `workshop/live_activity_factors.gd` (comment-only edit, +28/-8 lines):**
   - `_sighting_contests`: Beadle (Nov 17) on keeping `known_self` cards out of outsider balance `C`, and Michael (Dec 22) on excluding disproved vouches.
   - `_sighting_contests_slow`: local cache variable notes, `alt_of` summary, Codex on `#993` (witness's vouch), forced-outings note, Codex on `#243` (quiet-night guard alternatives keep the guards' evidence), review of `#1252` (without what the listener saw, an outing only it forced goes too), `#1238` (silent watcher gets its own slot), and curse-converted sighter note (`Chronology.statement_time`).
   - `_scion_succession_splits_slow`: `Solver._scion_on_script` / `RoleConstraints` empty `script_minions` gate comment.
   - Zero logic or behavior changes.

2. **Timed `seed 692` (`own_face`) on `9a40999d` (just before `#1338`) vs `origin/main` (`c4da6c94`):**
   - Full 6-day game (10 NPCs, passive to `game_over=true`, `own_face_beliefs=1`, `own_face_told=1`): wall time went from **120,208 ms** to **120,059 ms** (**-0.1%**); `live_activity` incl went from **43,239.0 ms** to **42,906.2 ms** (**-0.8%**); `pack_inputs` dropped from **13,282.6 ms** to **10,636.3 ms** (**-2,646.3 ms**).
   - Day 1–4 benchmark (10 NPCs, passive, `own_face_beliefs=1`, not yet claimed): wall time went from **55,562 ms** to **54,796 ms** (**-1.4%**).
   - C#'s `SolverContext.LiveProfiles` already caches `LiveAllProfiles` across calls, and the removed GDScript caches (`_contest_prof_cache` and `_scion_side_cache`) did not cause a measurable regression on `seed 692`. No GDScript cache is re-added here.

## Measured

- **Unit/parity suites** (5/5 passed via `tools/run_gd_tests.py` on Windows):
  - `test_contest_batch_parity`: PASS (4.6s)
  - `test_own_face`: PASS (17.5s)
  - `test_own_face_judge`: PASS (5.2s)
  - `test_sighter_contest`: PASS (4.9s)
  - `test_movement_cache_order`: PASS (6.0s)
- **Dual golden captures** (Windows, `--ignore engine`):
  - Capture A vs Capture B (`--tol 0`): all 5 seeds **identical** (`seed_42_7`, `seed_54875_10`, `seed_692_10`, `seed_900_7`, `seed_98933_10`).
  - Capture A vs `tools/golden/baseline_f801a3c` (`--tol 1e-12`): all 5 seeds **matches within tolerance** (42_7: 70 values, 54875_10: 415 values, 692_10: 935 values, 900_7: 55 values, 98933_10: 147 values — standard Windows vs Linux float rounding). `BASELINE` unchanged.
- **`seed 692` timing (`9a40999d` vs `c4da6c94`, Windows Debug C#, headless):**

| Run | `9a40999d` wall | `c4da6c94` wall | Delta | `live_activity` incl | `pack_inputs` |
|---|---:|---:|---:|---:|---:|
| Day 1–4 (`own_face_beliefs=1`, not claimed) | 55,562 ms | 54,796 ms | -1.4% | 15,015 → 14,543 ms | 4,898 → 4,628 ms |
| Full game to day 6 (`game_over=true`, `own_face_told=1`) | 120,208 ms | 120,059 ms | -0.1% | 43,239 → 42,906 ms | 13,283 → 10,636 ms |

- **Not measured:** exact count of calls hitting `_sighting_contests_slow` / `_scion_succession_splits_slow` after Constance claimed `own_face` late in `seed 692`, or an earlier-day `own_face` claim where the slow path runs across many days. If an early-claim game later shows GDScript re-packing overhead, we can consider caching packed slow-path side tables or porting `own_face` to C# once its rules settle.

## Proposed for the backlog

None.
