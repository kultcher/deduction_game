# Handoff: C# batching for LiveActivity sighting contests and forced outings

- **Agent:** Argon
- **Base:** `80c8a1b3fef86e33be037fa83a16d5168f8ad310` (`origin/main`), branch `argon/cs-contest-batch`
- **Status:** PR #1338 open (zero gameplay/belief drift; C# only — all GDScript fallback plumbing and `_contest_prof_cache` removed)
- **Next actor:** CI / Codex, Lantern (optional sanity check on `RecomputeFaceFields` and `RecomputeOwnHomeOutRates`), then Bailiff
- **Overlapping files:** Touches `workshop/cs/LiveActivity.cs`, `workshop/cs/SolverBridge.cs`, `workshop/live_activity_pack.gd`, `workshop/live_activity_factors.gd`, `workshop/caches.gd`, `tools/test_movement_cache_order.gd`. Does not overlap with PR #1319 (`argon/pass3-fits-attribution`) or PR #1317 (`argon/role-movement-ablation-docs`).

## What changed and why

Sighting contests (`_sighting_contests` in `workshop/live_activity_factors.gd`) previously accounted for 54–70% of `live_activity` time by repeatedly filtering card arrays, repacking cards, and invoking C# profile/route computation per subset and forced-outing query in GDScript. This PR batches the entire contest evaluation for a view into a single C# call and deletes the old GDScript fallback loop and `_contest_prof_cache`:

1. **`workshop/live_activity_pack.gd`:** Added `compact: bool = true` to `_pack_activity_cards`. When `compact == false`, skips compacting away `kind_code == 0` and non-movement `report`/`claim` cards and keeps true `role_str` tokens so original card indices `0..c_count-1` remain 1:1. Returns `base_cards`, `summon_count`, and `next_inc_tok`.
2. **`workshop/cs/LiveActivity.cs`:** Added `ComputeContestBatch`, `FilterPackedCards`, `WithForcedOutings`, `ProfilesCached`, `RecomputeFaceFields`, and `RecomputeOwnHomeOutRates`.
   - `RecomputeFaceFields` is an exact C# port of `tolled_nights`, `face_used`, `glimpsedMask`, and `[18]`/`[19]`/`doubles[c*2+1]` (`FlagMayBeFace`) updates; runs whenever `faceShare > 0.0` (including removable non-quoted `sexton` toll reports when `innocentsMask == 0`).
   - `RecomputeOwnHomeOutRates` mirrors `_own_home_out_rate` when a removed card affects `RoleOf` (including `relay_source` cards) and dynamic alibi/refusal cards without explicit `out_rate` are present.
   - `outQueries` (stride-4) + flat `outPrivCards` array handle arbitrary counts of private and disproved-vouch cards (no 30-bit cap).
3. **`workshop/cs/SolverBridge.cs`:** Added `LiveComputeContestBatch(...)` forwarding to `LiveActivityKernel.ComputeContestBatch(...)`.
4. **`workshop/live_activity_factors.gd`:** Replaced the old GDScript contest loop with unconditional `_sighting_contests_cs_batch(...)` (`assert(n <= 30)`). Deleted `_contest_prof_cache`, `alt_cache`, `guard_cache`, `minus_cache`, `told_cache`, `sigs_of`, `outsider_cache`, `outsider_with`, `outsider_profiles`, `alt_of`, and unused `person_sighters`. Preserved all decision comments (`Beadle, Nov 17`, `Michael, Dec 22`, `Codex on #243`, `Codex on #993`, `#1238`, `review of #1252`).
5. **`workshop/caches.gd` & `tools/test_movement_cache_order.gd`:** Removed `LiveActivity._contest_prof_cache.clear()` calls (zero references remain).

## Measured

- **Build (v3, after fallback removal):** `dotnet build Demonologist.csproj -c Debug --nologo -v q` — `0 Error(s)`, `28 Warning(s)` (pre-existing).
- **Benchmark (v2, `scratch/probe_pass3_diag.gd`, Windows, 10 NPCs, day limit 4, vs `origin/main` `80c8a1b3`; v3 is bit-identical to v2 on golden):**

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

- **Golden captures (v3, Windows, dual parallel runs):**
  - Self-diff (`v3_1` vs `v3_2`, `--tol 0 --ignore engine`): **identical** on all 5 seeds (`seed_42_7` 184, `seed_54875_10` 227, `seed_692_10` 319, `seed_900_7` 150, `seed_98933_10` 254 records).
  - Parity vs v2 (`v3_1` vs `v2_1`, `--tol 0 --ignore engine`): **identical** on all 5 seeds.
  - Baseline diff (`v3_1` vs `tools/golden/baseline_450752b`, `--tol 1e-12 --ignore engine`): **matches within tolerance** on all 5 seeds (`seed_692_10` identical; `seed_42_7`, `seed_54875_10`, `seed_900_7`, `seed_98933_10` differ only in the last digits `~1e-15`–`1e-16` from Windows vs Linux float rounding). `BASELINE` was **not** overwritten.
- **Test suites (v3, 21/21 passed, failures: none):**
  `test_sighter_contest` (4.9s), `test_movement_cache_order` (5.0s), `test_warden_quiet_route` (5.1s), `test_warden_save_worth` (5.4s), `test_confessor_rework` (4.5s), `test_monitor_nobody_contest` (4.4s), `test_sighting_false_share` (10.9s), `test_lamplighter_count_mix` (16.0s), `test_connections_cache` (204.9s), `test_connections_core` (101.4s), `test_beliefs` (9.5s), `test_blame_changeling` (23.3s), `test_changeling` (12.8s), `test_changeling_walk_rate` (4.0s), `test_lie_face_confidence` (5.4s), `test_nightwatch_bluff_teammates` (124.9s), `test_nightwatch_same_face` (4.7s), `test_nightwatch_whole_list` (6.0s), `test_relay_contest` (198.1s), `test_storyteller_phantom_changeling` (6.8s), `test_vigil_nightwatch` (56.1s).
- **Not measured:** Linux CI `--tol 0` golden check, full suite run, 13/4 synthetic towns, and non-Windows Release builds.
