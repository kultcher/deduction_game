# 2026-12-24-0236 — Argon — Batch counting cards and Lamplighter swaps in RoleFitsWeightsBatch

- **Base:** `6b23fbc4` (`origin/main`, `BASELINE = tools/golden/baseline_ce5379d`), branch `argon/batch-counting-swaps`
- **Status:** Ready for CI/Codex, Lantern, and Bailiff.
- **Next actor:** CI/Codex -> Lantern -> Bailiff.

## What changed and why

Inside profiling of `CaseEval._doubted_role_fits` on `seed 54875` (10 NPCs, day limit 4, passive) showed that **96.0% (`21.05 s` of `21.94 s`)** of unbatched doubted swaps came from three counting-card guards (`r1_not_bv:own_counting`: `9.62 s`, `1,582` swaps; `r2_excl:lamplighter`: `6.21 s`, `1,384` swaps; `r2_excl:marked_counts`: `5.22 s`, `1,223` swaps). Cache-key hashing was only `~1.6 s` total.

This PR extends `RoleConstraintsKernel.FitsWeightsBatch` so counting cards (Dowser/Surveyor, listener's own counting cards) and Lamplighter swaps run inside the single C# batch:

- `workshop/cs/RoleConstraints.cs`: added `MarkedCountWeightsFiltered` (existing 4-arg `MarkedCountWeights` delegates to it with `-1` defaults) supporting per-swap `skipSwapCardIdx` via `mcCardIndices` and per-listener `skipSelfIdx` (clearing Delusional skip only when bit 8 marks `testimony_only` or non-live cards, matching GDScript `_marked_count_weights_cs`). Updated `FitsWeightsBatch` to compute neutral/personal `MarkedCountWeights` and recompute only for swaps that touch a counting card.
- `workshop/cs/SolverBridge.cs`: updated `RoleFitsWeightsBatch` to forward `mcCardSpecs`, `mcCardIndices`, `mcBlockMasks`, `mcMarkedEvilChance`, and `mcSelfIdx`.
- `workshop/case_eval_classes.gd`: factored `_pack_marked_count_specs(view, counting, self_id, live)` out of `_marked_count_weights_cs` (setting bit 8 for `not (live and not testimony_only)`), removed `own_counting` from `batch_view_ok`, and removed `lamplighter` and `Solver.marked_counts(card)` from `indiv_excl`.
- `workshop/role_constraints.gd`: updated `fits_weights_batch` to accept `mc_pack` and map `mc_pack.card_ids` to `card_idx_by_id` plus `mc_self_idx`.
- `tools/test_doubted_batch_parity.gd` (added to `tools/ci_fast_suites.txt`): verifies bit-exact parity (`CaseEval.verify_shortcuts = true`) for Dowser+Surveyor+Seer neutral, `own_counting` (live and `testimony_only` under Delusional), and Lamplighter+Dowser+Seer personal swaps.

No gameplay behavior or tuning changed; `docs/workshop_reasoning_status.md` is unchanged.

## Measured

### Before / after (`10 NPCs`, day limit 4, passive, Windows Debug C#)

| Seed | Metric | Before (`c4da6c94`) | After (`argon/batch-counting-swaps`) | Delta |
|---|---|---:|---:|---:|
| `54875` | wall | 82,067–83,134 ms | **68,997 ms** | **-17.0%** |
| `54875` | `world_domain` incl | 20,203.3 ms | **7,568.7 ms** | **-62.5%** |
| `54875` | `channel_sum_product` incl / self | 64,016.7 / 24,438.7 ms | **49,449.6 / 20,539.4 ms** | **-22.8% / -16.0%** |
| `54875` | `reason_attribution` incl | 21,551.4 ms | **14,414.6 ms** | **-33.1%** |
| `54875` | `RoleConstraints.fits_weights` calls | 12,311 | **7,046** | **-42.8%** |
| `54875` | `batch_swaps.batched` | 1,352 | **5,510** (`routed_out=32`) | **+4,158** |
| `692` | wall | 54,796 ms | **50,519 ms** | **-7.8%** |
| `692` | `world_domain` incl | 6,643.0 ms | **4,377.3 ms** | **-34.1%** |
| `692` | `channel_sum_product` incl / self | 40,706.8 / 13,879.0 ms | **36,881.0 / 12,690.3 ms** | **-9.4% / -8.6%** |
| `692` | `RoleConstraints.fits_weights` calls | 6,548 | **5,414** | **-17.3%** |
| `692` | `batch_swaps.batched` | — | **2,250** (`routed_out=476`) | — |

### Golden capture wall time (all 5 seeds, Windows Debug C#)
`900`: `8,335 → 7,488 ms` (`-10.2%`) | `42`: `14,405 → 10,805 ms` (`-25.0%`) | `54875`: `88,596 → 67,316 ms` (`-24.0%`) | `692`: `61,150 → 52,158 ms` (`-14.7%`) | `98933`: `50,401 → 36,669 ms` (`-27.2%`) — total `222.9 → 174.4 s` (**-21.8%**).

*(Note: `54875`/`692` "Before" runs were captured on `c4da6c94`; `golden` diff below was checked against `origin/main`'s `baseline_ce5379d` from `6b23fbc4`.)*

### Verification
- **C# build:** `dotnet build Demonologist.csproj -c Debug --nologo -v q` — 0 errors (28 pre-existing warnings).
- **`CaseEval.verify_shortcuts = true`:**
  - `seed 692`: **0 mismatches** across `2,250` batched swaps.
  - `seed 54875`: `5,508` exact matches; 2 flags on `self=odette` (`own_role=surveyor`, `caught_lying_about_other`, class `vi=2856`, world `__i=7056`, `surveyor` and `rumormonger`). Traced both: `batch[2856] = 0.0`, fresh uncached `_class_fits` (`cache_enabled=false`, `RoleConstraints.reuse=false`) = `0.0`, `no_ce` (`cache_enabled=false`, `reuse=true`) = `0.0`, `no_rr` (`cache_enabled=true`, `reuse=false`) = `0.96`, cached `b_check[2856] = 0.96` (`batch_vs_fresh_cf_diffs = 0` across all classes). That is a pre-existing stale-cache bug in `CaseEval._fits_cache` (previously masked because `odette`'s `own_counting` bypassed the batch). Proposed below for Lantern.
- **Suites (5/5 passed on Windows):** `test_doubted_batch_parity` (4.4s), `test_beliefs` (8.5s), `test_marked_role_weight` (4.0s), `test_workshop_factor_cache` (4.2s), `test_contest_batch_parity` (4.7s).
- **Dual golden captures (Windows, `--ignore engine`):**
  - Capture A vs Capture B (`--tol 0`): all 5 seeds **identical** (`seed_42_7`, `seed_54875_10`, `seed_692_10`, `seed_900_7`, `seed_98933_10`).
  - Capture A vs `tools/golden/baseline_ce5379d` (`--tol 1e-12`): all 5 seeds **matches within tolerance** (`42_7`: 70 values, `54875_10`: 415, `692_10`: 935, `900_7`: 55, `98933_10`: 13 — standard Windows vs Linux float rounding). `BASELINE` unchanged.

## Proposed for the backlog

- **Stale entry in `CaseEval._fits_cache` on `seed 54875` (`vi=2856`, `self=odette`, `own_role=surveyor`):** during `caught_lying_about_other` (`surveyor` + `rumormonger` swaps), `_class_fits` with `cache_enabled=true` and `RoleConstraints.reuse=false` returned `0.96`, while `cache_enabled=false` (with `reuse=true` or `false`) and `FitsWeightsBatch` both returned `0.0` (`batch_vs_fresh_cf_diffs = 0`). Likely missing key field in `CaseEval._class_fits_base`'s `base_fit_ref` (e.g. `view.get("chronology", {})` and `view.get("own_home", {})` are not included in `base_fit_ref`, though `drf_ref` includes `chronology`). Tag: bug / belief cache. Owner: **Lantern** (and Argon can assist once traced).
