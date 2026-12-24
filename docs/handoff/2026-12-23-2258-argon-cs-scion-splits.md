# Handoff: C# batching for LiveActivity Scion succession splits and shared view card pack

- **Agent:** Argon
- **Base:** merged `argon/cs-contest-batch` (`8b85f754`, includes `origin/main` `97d666b7` / PR `#1340`, `BASELINE = tools/golden/baseline_da997f5`), branch `argon/cs-scion-splits`
- **Status:** PR #1344 updated (zero gameplay/belief drift; `own_face` slow path added; `faceEnds`/`faceAfterEnd` wired; Codex P2 fixed; 29/29 parity checks passing)
- **Next actor:** CI / Codex, Lantern (re-review), then Bailiff
- **Merge order:** **`#1340` (merged), then `#1338`, then `#1344`.** Touches `workshop/cs/LiveActivity.cs`, `workshop/cs/SolverBridge.cs`, `workshop/live_activity_pack.gd`, `workshop/live_activity_factors.gd`, `workshop/caches.gd`, `tools/test_contest_batch_parity.gd`, `tools/ci_fast_suites.txt`.

## What changed and why

1. **Merged `argon/cs-contest-batch` (`8b85f754`, post-`#1340`):** Resolved conflicts in `workshop/cs/SolverBridge.cs` and `workshop/live_activity_factors.gd`, preserving both `#1344`'s shared uncompacted `packed_checked` / `summonOffset` / `BuildGuardEvents` / `ComputeScionSplitsBatch` / `forced_out_ids` in `cr_key` and `#1338`'s `own_face` slow path, `faceEnds` + `faceAfterEnd`, Codex fixes, and `tools/test_contest_batch_parity.gd`.
2. **Lantern review items on `#1344`:**
   - **`own_face` GDScript slow path:** Added standalone `_scion_succession_splits_slow(...)` (per-call side filter + `_pack_activity_cards` + `LiveAllProfiles` + `_build_scene_tables_cs` + `_guard_alt`, no `_scion_side_cache`). Decided from the **full** `cards` list before splitting by night whenever `face.share > 0` and any unquoted `own_face` card is present, so a split losing the claim reverts cleanly to ordinary stolen-face odds.
   - **`faceEnds` + `faceAfterEnd`:** Wired into `ComputeScionSplitsBatch`, `LiveComputeScionSplitsBatch`, `_build_card_face_meta`, and `_scion_succession_splits_cs`, forwarding to `RecomputeFaceFields`.
3. **Codex P2 (`5039685026`) + relay dependency:**
   - `RecomputeFaceFields` uses `ri.RoleToken != 0` (from `#1338` merge) so implicit Mediums inferred from unquoted relays (`-5`) count as claimed.
   - `_build_card_face_meta` marks unquoted cards whose `relay_source` is a proven innocent with `meta |= 1` before the `if/elif` chain (keeping `si >= 0` for `sighting` so `inferred-out` cards keep `meta == 0`).
4. **Bug caught by parity test and fixed:** When `_sighting_contests_cs_batch` was called directly with `packed_checked = {}`, it packed `cards` instead of `checked`, missing `inferred-out` cards in Step B `isFullPriv` (0.050 diff on `sexton toll on contested night`). Fixed to pack `checked` and always call `_ensure_card_face_meta(..., checked, nw_err)`.
5. **Scion split parity cases added to `tools/test_contest_batch_parity.gd`:** `own_face` before hanging, `own_face` after hanging, teller's Night Watch report on the other side from `own_face`, Sexton's toll on one side and sighting on the other, proven-innocent implicit Medium across split with `faces_end = 3`, and soft `faces_end` (`after_end = 0.4`) on post side.

## Measured

- **Build:** `dotnet build Demonologist.csproj -c Debug --nologo -v q` — `0 Error(s)`, `28 Warning(s)` (pre-existing).
- **Benchmark (`scratch/probe_cs_batches.gd`, Windows, 10 NPCs, day limit 4, post-`#1340`):**

| Seed | Note | Metric | PR `#1338` (`8b85f754`) | PR `#1344` | Delta |
|---|---|---|---:|---:|---:|
| `54875` | Changeling, no `own_face` | Total wall | 78,528 ms | **73,678 ms** | **-4.85 s (-6.2%)** |
| `54875` | Changeling, no `own_face` | `live_activity` self / incl | 10,416.2 / 14,960.1 ms | **9,335.1 / 12,452.0 ms** | **-16.8% incl** |
| `54875` | Changeling, no `own_face` | `pack_inputs` self | 8,461.8 ms | **6,917.7 ms** | **-18.2%** |
| `54875` | Changeling, no `own_face` | `contest_batch` (pack) | 1,322 (981.2 ms) | **1,322 (355.0 ms)** | **-63.8%** |
| `54875` | Changeling, no `own_face` | `scion_splits_batch` (pack) | — | **2,039 (96.7 ms)** | — |
| `692` | Changeling, has `own_face` | Total wall | 66,272 ms | 67,725 ms | +1.45 s (+2.2%, slow path has no side cache) |
| `692` | Changeling, has `own_face` | `live_activity` self / incl | 21,228.3 / 26,271.7 ms | 23,332.7 / 27,235.6 ms | +3.7% incl |
| `692` | Changeling, has `own_face` | `pack_inputs` self | 6,922.6 ms | **5,778.6 ms** | **-16.5%** |
| `692` | Changeling, has `own_face` | `contest_batch` (pack) | 328 (176.9 ms) | **328 (88.0 ms)** | **-50.3%** |
| `692` | Changeling, has `own_face` | `scion_splits_batch` (pack) | — | **229 (4.5 ms)** | rest use slow path |

- **Golden captures (Windows, dual parallel runs, `--ignore engine`):**
  - Self-diff (`1344_post1340_1` vs `_2`, `--tol 0`): **identical** on all 5 seeds (`seed_42_7` 184, `seed_54875_10` 227, `seed_692_10` 308, `seed_900_7` 150, `seed_98933_10` 254 records).
  - Parity vs PR `#1338` (`1344_post1340_1` vs `1338_post1340_1`, `--tol 0`): **identical** on all 5 seeds.
  - Baseline diff vs `tools/golden/baseline_da997f5` (`--tol 1e-12`): **matches within tolerance** on all 5 seeds. `BASELINE` untouched.
- **Test suites (12/12 passing):**
  - `test_contest_batch_parity`: **29/29 checks passed, max diff `0.000000000000`** (after fixing the `packed_checked = {}` direct-call bug; initial batch run hit a 1-arg signature mismatch before fix).
  - `test_own_face`, `test_own_face_judge`, `test_demon_when_hanged`, `test_demon_types`, `test_roles_evil`, `test_trace_solver`, `test_sighter_contest`, `test_movement_cache_order`, `test_changeling`, `test_connections_cache`, `test_beliefs` — **11/11 passed**.
- **Not measured:** Linux CI `--tol 0` golden check on this updated commit, full suite run, 13/4 towns.
