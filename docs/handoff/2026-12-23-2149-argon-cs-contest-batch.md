# Handoff: C# batching for LiveActivity sighting contests and forced outings

- **Agent:** Argon
- **Base:** `80c8a1b3fef86e33be037fa83a16d5168f8ad310` (`origin/main`), branch `argon/cs-contest-batch`
- **Status:** PR open (zero gameplay/belief drift; pure C# batching)
- **Next actor:** CI / Codex, Lantern (optional sanity check on `RecomputeFaceFields` and fallback guards), then Bailiff
- **Overlapping files:** Touches `workshop/cs/LiveActivity.cs`, `workshop/cs/SolverBridge.cs`, `workshop/live_activity_pack.gd`, `workshop/live_activity_factors.gd`. Does not overlap with PR #1319 (`argon/pass3-fits-attribution`) or PR #1317 (`argon/role-movement-ablation-docs`).

## What changed and why

Sighting contests (`_sighting_contests` in `workshop/live_activity_factors.gd`) previously accounted for 54–70% of `live_activity` time by repeatedly filtering card arrays, repacking cards, and invoking C# profile/route computation per subset and forced-outing query in GDScript. This PR batches the full contest evaluation for a view into a single C# call while preserving exact behavior:

1. **`workshop/live_activity_pack.gd`:** Added `compact: bool = true` to `_pack_activity_cards`. When `compact == false`, skips compacting away `kind_code == 0` and non-movement `report`/`claim` cards and keeps true `role_str` tokens so original card indices `0..c_count-1` remain 1:1. Returns `base_cards`, `summon_count`, and `next_inc_tok`.
2. **`workshop/cs/LiveActivity.cs`:** Added `ComputeContestBatch`, `FilterPackedCards`, `WithForcedOutings`, `ProfilesCached`, and `RecomputeFaceFields`. `RecomputeFaceFields` is an exact C# port of `tolled_nights`, `face_used`, `glimpsedMask`, and the `[18]` / `[19]` / `doubles[c*2+1]` (`FlagMayBeFace`) updates when a removed card affects a proven innocent (previously blocked 97–99% of calls when `changeling` was on the script).
3. **`workshop/cs/SolverBridge.cs`:** Added `LiveComputeContestBatch(...)` forwarding to `LiveActivityKernel.ComputeContestBatch(...)`.
4. **`workshop/live_activity_factors.gd`:** Added `_try_sighting_contests_cs_batch(...)` fast path inside `_sighting_contests` and removed unused `person_sighters` local variable. Packs cards once uncompacted and dispatches all unique `altQueries` and `outQueries` in one C# call, returning the exact same `contests` structure. Falls back cleanly to the existing GDScript loop when:
   - `n > 30`
   - `priv_bits_used >= 30`
   - a removable non-quoted `sexton` report is present with `face_share > 0.0`
   - a removable report is for a subject who has an `alibi` or night refusal without explicit `out_rate`

## Measured

- **Build:** `dotnet build Demonologist.csproj -c Debug --nologo -v q` — `0 Error(s)`, `28 Warning(s)` (pre-existing).
- **Benchmark (`scratch/probe_pass3_diag.gd`, Windows, 10 NPCs, day limit 4, vs `origin/main` `80c8a1b3`):**

| Seed | Metric | Before (`80c8a1b3`) | After (`argon/cs-contest-batch`) | Delta |
|---|---|---:|---:|---:|
| `54875` | Total wall | 85,866 ms | 74,933 ms | **-10.93 s (-12.7%)** |
| `54875` | `live_activity` self | 16,577.4 ms | 10,079.2 ms | **-6.50 s (-39.2%)** |
| `54875` | `live_activity` incl | 21,263.7 ms | 14,125.8 ms | **-7.14 s (-33.6%)** |
| `54875` | `LiveActivity.routes` pack | 2,573.5 ms (6,320 calls) | 1,127.3 ms (3,497 calls) | **-56.2%** |
| `54875` | `pack_inputs` self | 8,750.5 ms | 7,773.6 ms | -11.2% |
| `54875` | `la.c_prof` (GDScript) | 7,584 | 0 | **-100%** |
| `692` | Total wall | 65,352 ms | 55,970 ms | **-9.38 s (-14.4%)** |
| `692` | `live_activity` self | 19,321.0 ms | 12,531.3 ms | **-6.79 s (-35.1%)** |
| `692` | `live_activity` incl | 23,489.4 ms | 16,789.9 ms | **-6.70 s (-28.5%)** |
| `692` | `LiveActivity.routes` pack | 1,644.7 ms (4,027 calls) | 949.4 ms (2,799 calls) | **-42.3%** |
| `692` | `la.c_prof` (GDScript) | 7,541 | 1,968 | **-73.9%** |

- **Golden captures (Windows, dual parallel runs):**
  - Self-diff (`v2_1` vs `v2_2`, `--tol 0 --ignore engine`): **identical** on all 5 seeds (`seed_42_7` 184, `seed_54875_10` 227, `seed_692_10` 319, `seed_900_7` 150, `seed_98933_10` 254 records).
  - Baseline diff (`v2_1` vs `tools/golden/baseline_450752b`, `--tol 1e-12 --ignore engine`): **matches within tolerance** on all 5 seeds (`seed_692_10` identical; `seed_42_7`, `seed_54875_10`, `seed_900_7`, `seed_98933_10` differ only in the last digits `~1e-15`–`1e-16` from Windows vs Linux float rounding). `BASELINE` was **not** overwritten.
- **Test suites (21/21 passed, failures: none):**
  `test_sighter_contest` (4.8s), `test_movement_cache_order` (4.8s), `test_warden_quiet_route` (4.7s), `test_warden_save_worth` (5.0s), `test_confessor_rework` (4.7s), `test_monitor_nobody_contest` (4.6s), `test_sighting_false_share` (11.1s), `test_lamplighter_count_mix` (16.7s), `test_connections_cache` (208.7s), `test_connections_core` (106.0s), `test_beliefs` (9.5s), `test_blame_changeling` (22.1s), `test_changeling` (12.6s), `test_changeling_walk_rate` (4.3s), `test_lie_face_confidence` (5.9s), `test_nightwatch_bluff_teammates` (126.3s), `test_nightwatch_same_face` (4.8s), `test_nightwatch_whole_list` (6.1s), `test_relay_contest` (204.2s), `test_storyteller_phantom_changeling` (7.0s), `test_vigil_nightwatch` (55.0s).
- **Not measured:** Linux CI `--tol 0` golden check, full suite run, 13/4 synthetic towns, and non-Windows Release builds.
