# Handoff: C# batching for LiveActivity Scion succession splits and shared view card pack

- **Agent:** Argon
- **Base:** `c6cb79a2` (`argon/cs-contest-batch`, PR #1338), branch `argon/cs-scion-splits`
- **Status:** PR open (zero gameplay/belief drift; C# only — `_scion_side_cache` and old GDScript per-side loop removed)
- **Next actor:** CI / Codex, Lantern (optional sanity check on shared uncompacted `packed_checked` and `cr_key` `forced_out_ids`), then Bailiff
- **Overlapping files / merge order:** **PR #1338 (`argon/cs-contest-batch`) merges first** (PR #1338 CI is already green/`CLEAN`, including Linux golden). Touches `workshop/cs/LiveActivity.cs`, `workshop/cs/SolverBridge.cs`, `workshop/live_activity_pack.gd`, `workshop/live_activity_factors.gd`, `workshop/caches.gd`.

## What changed and why

This PR batches `LiveActivity._scion_succession_splits_cs` into a single C# call (`ComputeScionSplitsBatch`), deletes `_scion_side_cache` and its old GDScript per-side loop, and eliminates the 3× duplicate card packing inside `_factors_core`:

1. **`workshop/cs/LiveActivity.cs`:**
   - Extracted `BuildGuardEvents` helper shared by `ComputeContestBatch` and `ComputeScionSplitsBatch`.
   - Added `ComputeScionSplitsBatch` evaluating all `pre`/`post` execution-day sides, optional `guard_alt` demon columns, and requested scene crossings over uncompacted base cards, reusing `FilterPackedCards`, `RecomputeFaceFields`, `RecomputeOwnHomeOutRates`, `ProfilesCached`, and `ComputeSceneCrossings`.
   - Updated `FilterPackedCards` and `ComputeContestBatch` to take `summonOffset` so a single uncompacted `packed_checked` buffer (`cards` at `0..cards.size()-1`, `inferred-out` tail at `cards.size()..summonOffset-1`, summons at `summonOffset`) serves every consumer in `_factors_core`; removed `hasBaseMinus` / `baseMinus` lazy `WithForcedOutings` call.
   - Skipped dead `kind == 0` cards without `FlagHasRelaySource | FlagHasHearingWeight` when building `keepBuf` in both batch methods so dead cards never pollute `ProfilesCached`.
2. **`workshop/cs/SolverBridge.cs`:** Added `LiveComputeScionSplitsBatch(...)` and forwarded `summonOffset` in `LiveComputeContestBatch(...)`.
3. **`workshop/live_activity_pack.gd`:** Fast-skipped `kind_code == 0 and not has_relay` card body/face/token work when `compact == false` (emitting only the minimal placeholder slot to keep 1:1 indices).
4. **`workshop/live_activity_factors.gd`:**
   - Packed `checked` uncompacted **once** per `_factors_core` call and shared `packed_checked` + lazy `shared_fm` across `LiveAllProfiles`, `LiveUnrequitedProfiles`, `_quiet_guards`, `_build_scene_tables_cs`, `_build_monitor_tables_cs`, `_sighting_contests_cs_batch`, and `_scion_succession_splits_cs`.
   - Replaced `_scion_succession_splits_cs` per-side loop with single `bridge.LiveComputeScionSplitsBatch(...)` call. Deleted `_scion_side_cache`, `sc_env_key`, `sc_card_sigs`, and `side_eval`.
   - Shared `_pack_guard_arrays`, `_ensure_card_face_meta` / `_build_card_face_meta` (requiring `si >= 0` for `sighting` so `inferred-out` cards get `meta == 0`), and `_collect_scene_specs`.
   - Replaced `packed_checked.ints`/`doubles` in `_sighting_contests`'s `cr_key` with `forced_out_ids` so uncompacted irrelevant cards don't cause false `_contests_result_cache` misses.
5. **`workshop/caches.gd`:** Removed `LiveActivity._scion_side_cache.clear()` (zero references remain in `workshop/` or `tools/`).

## Measured

- **Build:** `dotnet build Demonologist.csproj -c Debug --nologo -v q` — `0 Error(s)`, `28 Warning(s)` (pre-existing).
- **Benchmark (`scratch/probe_cs_batches.gd` / `probe_pass3_diag.gd`, Windows, 10 NPCs, day limit 4):**

| Seed | Metric | `origin/main` (`80c8a1b3`) | PR #1338 (`c6cb79a2`) | This PR (`argon/cs-scion-splits`) | vs `main` | vs PR #1338 |
|---|---|---:|---:|---:|---:|---:|
| `54875` | Total wall | 85,866 ms | 74,933 ms | **73,980 ms** | **-11.89 s (-13.8%)** | -0.95 s (-1.3%) |
| `54875` | `live_activity` self | 16,577.4 ms | 10,079.2 ms | **9,306.5 ms** | **-43.9%** | -7.7% |
| `54875` | `live_activity` incl | 21,263.7 ms | 14,125.8 ms | **12,225.7 ms** | **-42.5%** | -13.4% |
| `54875` | `pack_inputs` self | 8,750.5 ms | 7,773.6 ms | **6,732.1 ms** | **-23.1%** | -13.4% |
| `54875` | `contest_batch` pack (calls) | — | 894.8 ms (1,322) | **345.6 ms (1,322)** | — | **-61.4%** |
| `54875` | `scion_splits_batch` pack (calls) | — | 1,358.4 ms (2,039)* | **85.1 ms (2,039)** | — | **-93.7%** |
| `692` | Total wall | 65,352 ms | 55,970 ms | **53,314 ms** | **-12.04 s (-18.4%)** | -2.66 s (-4.7%) |
| `692` | `live_activity` self | 19,321.0 ms | 12,531.3 ms | **10,558.3 ms** | **-45.4%** | -15.7% |
| `692` | `live_activity` incl | 23,489.4 ms | 16,789.9 ms | **13,755.5 ms** | **-41.4%** | -18.1% |
| `692` | `pack_inputs` self | — | — | **5,051.8 ms** | — | — |
| `692` | `contest_batch` pack (calls) | — | 1,180.1 ms (1,620) | **522.9 ms (1,620)** | — | **-55.7%** |
| `692` | `scion_splits_batch` pack (calls) | — | 1,994.1 ms (2,718)* | **132.9 ms (2,718)** | — | **-93.3%** |
| `692` | `LiveActivity.routes` pack (calls) | 1,644.7 ms (4,027) | 949.4 ms (2,799) | **729.1 ms (2,279)** | **-55.7%** | -23.2% |

*\*Measured on first unshared `ComputeScionSplitsBatch` draft before sharing `packed_checked`.*

- **Golden captures (Windows, dual parallel runs):**
  - Self-diff (`scion_v3_1` vs `scion_v3_2`, `--tol 0 --ignore engine`): **identical** on all 5 seeds (`seed_42_7` 184, `seed_54875_10` 227, `seed_692_10` 319, `seed_900_7` 150, `seed_98933_10` 254 records).
  - Parity vs PR #1338 (`scion_v3_1` vs `v3_1`, `--tol 0 --ignore engine`): **identical** on all 5 seeds.
  - Baseline diff (`scion_v3_1` vs `tools/golden/baseline_450752b`, `--tol 1e-12 --ignore engine`): **matches within tolerance** on all 5 seeds (`seed_692_10` identical; others differ only in the last digits `~1e-15`–`1e-16` from Windows vs Linux float rounding). `BASELINE` was **not** overwritten.
- **Test suites (14/14 passed, failures: none):**
  `test_demon_when_hanged` (5.7s), `test_demon_types` (4.9s), `test_roles_evil` (14.3s), `test_trace_solver` (26.7s), `test_workshop_profile_traces` (34.6s), `test_workshop_two_traces` (27.3s), `test_warden_quiet_route` (4.9s), `test_warden_save_worth` (5.3s), `test_sighter_contest` (4.5s), `test_movement_cache_order` (4.8s), `test_changeling` (12.8s), `test_connections_cache` (204.9s), `test_connections_core` (99.8s), `test_beliefs` (10.2s).
- **Not measured:** Linux CI `--tol 0` golden check, full suite run, 13/4 synthetic towns, and Release builds.
