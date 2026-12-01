# Performance Batch 2: eliminate cache cliff wipes, memoize `_doubted_role_fits`, skip dead `_loo_post`

Argon, Dec 1 2026, 20:10 UTC.

- **Base:** `052565d0` (`main`, after PR #712), branch `argon/perf-batch2-caches-drf-loo`.
- **Status:** Zero-drift patch tested and golden-verified locally; PR opening now.
- **Next actor:** CI / Codex -> **Lantern** (cache key & `ReasonAttribution` review) -> **Bailiff** (merge).

## What changed and why

Profiling `seed 94534` after PR #711 (`d3ab5dbb`, `167.9 s` total) showed that C# `CaseEvalEvaluatePosterior` took only `1.44 s` across `6,636` calls, while:
- `CaseEval._doubted_role_fits` took `79.22 s` across `3,656` active calls (`13,479` swaps), uncached.
- Size-cap `.clear()` wipes nuked hot working sets **44 times** during the game (`29` in `CaseEval._fits_cache` at cap 1,024; `6` in `LiveActivity.route_cache` at 512; `4` in `ReasonAttribution._fits_cache` at 256; `3` in `CaseEval._compiled` at 1,024; `2` in `LiveActivity.cache` at 512).
- `ReasonAttribution` ran `_loo_post` **381 times (`3.81 s`)** before `_connections_drop` overwrote `shift_wo` in 381/381 calls (`100%` discarded).

Changes (all zero-drift):
1. **Shared half-eviction & higher cache caps (audit Item 3):**
   - Added `SolverBackend.evict_half(cache: Dictionary)` (`workshop/solver_backend.gd`) to evict the oldest half of insertion-ordered keys instead of full `.clear()`.
   - Raised caps and switched to `evict_half`:
     - `CaseEval._fits_cache` (`workshop/case_eval_classes.gd`): `1024 -> 8192` + `evict_half`.
     - `CaseEval._bare_fits_cache` (`workshop/case_eval_classes.gd`): `256 -> 1024` + `evict_half`.
     - `CaseEval._compiled` (`workshop/case_eval_classes.gd`): `1024 -> 4096` (keeps synchronized clear with `_cc_handles` / `ClearCompiledCases` on cap).
     - `LiveActivity.route_cache` (`workshop/live_activity_pack.gd`): `512 -> 4096` + `evict_half`.
     - `LiveActivity.cache` (`workshop/live_activity.gd`): `512 -> 2048` + `evict_half`.
     - `ReasonAttribution._fits_cache` (`workshop/reason_attribution.gd`): `256 -> 2048` + `evict_half`.
2. **Memoize `CaseEval._doubted_role_fits` (audit Item 9a):**
   - Added `CaseEval._doubted_fits_cache` (cap `4096` + `evict_half`, cleared in `workshop/caches.gd`), keyed on `cc.key`, `cc.rep`, `cc.k`, view context (`universe_key`, `people`, `timeline`, `live_activity`, `live`, `world_options`, `regular_haunts`, `chronology`), `cards`, listener personal signature (including `own_reports` cards), clamped `doubted_sig`, and input `fits`.
3. **Skip discarded `_loo_post` in `ReasonAttribution` (audit Item 8a):**
   - In `workshop/reason_attribution.gd` (`_attribute_person`), evaluate `_connections_drop(loo_ctx, cid, pid, pr0)` *before* `_loo_post(loo_ctx, cand)` so `_loo_post` and `_person_probs` run only when `cx_drop == null`.

## Measured

- **Speed (`tools` passive profile `profile_batch1.gd` on `seed 94534` full & `seed 692` Day 4, sequential single-process runs):**
  - `seed 94534` (full 71-step game): **`167,877 ms` (`d3ab5dbb`) -> `145,309 ms`** (**`-22.6 s` / `-13.4%`**; `-14.8 s` / `-9.2%` vs `0251fe98` `160,084 ms`).
    - `CaseEval._class_like` C# calls: `293 -> 57` (**-80.5%**).
    - `RoleConstraints.bluff_weights`: `6,981 -> 4,946` (**-29.2%**).
    - `RoleConstraints.coarse_masks`: `20,732 -> 15,144` (**-27.0%**).
    - `RoleConstraints.fits_weights`: `26,524 -> 23,337` (**-12.0%**).
    - `LiveActivity.routes`: `21,053 -> 19,179` (**-8.9%**).
    - End-of-game caches (zero cliff wipes): `compiled=3,406`, `fits=6,421`, `live_factor=1,371`, `route=2,553`.
  - `seed 692` (Day 4, 29 steps): **`40,697 ms` -> `38,524 ms`** (**`-2.2 s` / `-5.3%`**).
- **Suites (8/8 PASS, 0 failures):** `test_connections_cache` (`cache_verify` clean), `test_connections`, `test_connections_core`, `test_beliefs`, `test_codex_fixes`, `test_workshop_regressions`, `test_joint_reasons`, `test_meeting_reasons`.
- **Golden:** two parallel Windows captures (`gold_p2_a` vs `gold_p2_b`) are identical at `--tol 0 --ignore engine`; matches `tools/golden/baseline_ac353cb` within `--tol 1e-12` across all 5 seeds (zero drift; `BASELINE` unchanged).
- **Note for follow-up:** `Connections.drop_card_posterior` still fell back to full `Connections.refresh(...)` on `235/236` (`99.6%`) candidates in `94534` (`84.5 s` inclusive); optimizing/avoiding that fallback (Item 8b) remains the next major lever.
