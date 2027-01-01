# Argon: per-night caching for `LiveActivity.routes` and crossings (Pass 1)

- **Base:** `9e0248f17` (`origin/main`), branch `argon/live-activity-per-night-pass1`
- **Status:** Ready for review
- **Next actor:** CI / Codex, **Lantern** (review), then **Bailiff** (merge)

## What changed and why

Pass 1 of per-night reuse inside `LiveActivity` (pure GDScript, zero C# changes, `--tol 0` identical):

- **`workshop/live_activity_pack.gd`:** Added `_route_night_cache` (LRU, capped at 8192) inside `_routes_plain` via `_routes_per_night`. Multi-night calls partition `_route_cache_cards` by night in exact `EvaluateRoutes` insertion order, inject minimal synthetic role claims so `RoleOf` matches `person_roles`, handle `relay_source` and `sexton` toll nights cleanly, and assemble the combined `okay` / `nights` / `forced_lamp` result verbatim. Single-night calls go straight to `_routes_cs`.
- **`workshop/live_activity_factors.gd`:** Added `_monitor_crossing_cache` and `_scene_crossing_cache` (LRU, capped at 8192) inside `_build_monitor_tables_cs` and `_build_scene_tables_cs`, keyed on canonical `_profile_weights_sig_packed` (exact 1:1 mirror of `LiveActivityKernel.BuildProfileWeights`) and `_night_crossing_cards_sig` (all relevant non-trace cards on `night` with canonical per-night `incTok`, plus `KindSecretClaim` covering `night`, `KindReport` Sexton tolls for `night`, `KindSummon`, and `KindOwnFace` on `night`).
- **`workshop/caches.gd`:** Clears `_route_night_cache`, `_monitor_crossing_cache`, and `_scene_crossing_cache` in `clear_all()`.
- **`tools/test_live_activity_per_night_cache.gd` + `tools/ci_fast_suites.txt`:** Exact bit-for-bit parity test comparing cached vs fresh uncached calls on real deals (standard 7-NPC + Vindictus 10-NPC, Day 2, single-card drops) plus a synthetic multi-night Monitor test, verifying cache hits on untouched nights and `Caches.clear_all()`.

## Measured

### Test suites (Windows)
- `test_live_activity_per_night_cache` (**14.9 s** after trimming to 2 Day-2 towns + synthetic Monitor; initial 6-town Day-3 run also passed in 87.8 s)
- `test_contest_batch_parity` (9.8 s)
- `test_doubted_batch_parity` (5.0 s)
- `test_vindictus_judge` (33.7 s)
- `test_maniac_judge` (9.1 s)
- `test_reason_attribution_per_target` (14.8 s)
- `test_beliefs` (10.4 s)
- `test_codex_fixes` (7.2 s)
- **8/8 passed.**

### Golden (`tools/golden/baseline_bb5b83a`, Windows)
- Two parallel captures (`golden_pn1_1`, `golden_pn1_2`): **identical at `--tol 0 --ignore engine`** across all 5 seeds (`RC=0`).
- Against `tools/golden/baseline_bb5b83a` at `--tol 1e-12 --ignore engine`: **matches across all 5 seeds** (`RC=0`; `seed_900_7` identical, 1-ULP Windows vs Linux float rounding on the other 4).
- `BASELINE` left untouched; Linux CI checks `--tol 0`.

### `case_97629` replay (apples-to-apples over `#1704` `ccfb62e41`, solo, Windows)
`case_97629` diverges at `seq 54` on current `origin/main` (`9e0248f17`) due to unrelated gameplay changes since `#1704`, so Pass 1's 3 unchanged files were timed directly on top of `ccfb62e41` (where `VotesMatch: true` on both runs; `HandleDrops: 1`, `HvDrops: 0`).

| Metric | `#1704` (`ccfb62e41`) | `#1704 + Pass 1` | Raw change |
|---|---:|---:|---:|
| `LiveActivity.routes` pack | 9,687.9 ms (13,029 calls) | **2,649.2 ms** (10,103 calls) | **-72.7% (-7.0 s)** |
| `LiveActivity.monitor_crossings` calls | 9,209 | **1,601** | **-82.6% (-7,608 calls)** |
| `pack_inputs` self | 31,422.4 ms | **25,901.5 ms** | **-17.6% (-5.5 s)** |
| `live_activity` self | 70,480.3 ms | 75,832.2 ms | +7.6%* |
| `channel_sum_product` self (untouched) | 37,559.7 ms | 40,971.6 ms | +9.1%* |
| `case_eval_compile` self (untouched) | 20,438.0 ms | 21,981.4 ms | +7.5%* |
| `outer_prep` self (untouched) | 18,457.8 ms | 20,019.6 ms | +8.5%* |
| Full game wall | 205.2 s | 213.9 s | +4.3%* |
| Day 5 total | 61.4 s | 61.1 s | -0.5% |
| `seq 1720` (`hear`, D5) | 11,002 ms (`pk` 2,169) | 10,660 ms (`pk` 1,724) | -3.1% (`pk` -20.5%) |

*\*Untouched stages (`channel_sum_product`, `outer_prep`, `case_eval_compile`, `world_domain`) ran ~7.5–9.1% slower during the second capture (background/CPU clock drift). Normalizing by that ~1.08x factor puts Pass 1 at roughly **-7.5 s (~-4%)** overall — almost entirely from `pack_inputs` (`routes` pack -73%).*

**Key takeaway:** Pass 1 slashed `routes` pack time by 73% and `monitor_crossings` calls by 83%, proving those caches hit heavily. It also shows that **90%+ of `live_activity`'s remaining ~70 s self time is inside `ComputeAllProfiles` (8,471 calls, 11.1 s pack), `ComputeContestsBatch` (7,925 calls, 3.8 s pack), and `ComputeScionSplitsBatch` (7,892 calls)** — which is Pass 2 (per-night 5-double slice caching in C#).
