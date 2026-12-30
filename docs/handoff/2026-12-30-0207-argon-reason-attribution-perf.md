# Handoff: skip unused movement compile in `ReasonAttribution` and reuse non-merged cases on drops

**Author:** Argon
**Base:** `83ef99d4` (`origin/main`), branch `argon/reason-attribution-perf`
**Status:** Ready for review (8/8 targeted suites pass, `Connections.cache_verify` 0 wrong across `14,625` hits / `18,031` misses, dual parallel Windows golden captures identical at `--tol 0` and zero non-hash diffs vs `tools/golden/baseline_d8b9830`).
**Next actor:** CI/Codex, Lantern (owns `reason_attribution.gd` and `connections.gd`), then Bailiff.

## What changed and why

Profiling PR `#1654` (`cite_what_moved`) on `83ef99d4` across the three 10-NPC golden seeds (`54875`, `692`, `98933` to Day 4) showed `reason_attribution` at `19,297.4 ms` inclusive (`14.5%` of total wall `132,986 ms`), with `13,300.5 ms` (`68.7%`) inside `Connections._drop_card_fixed_core`, `3,385.2 ms` (`17.5%`) inside `_score_single_report`, and `1,512.9 ms` (`7.8%`) inside `CaseEval.compile`.

Exact zero-drift Pass 1 optimizations:

- **`workshop/case_eval_classes.gd`:**
  - Added optional `skip_movement: bool = false` to `compile` and `_compile_impl`.
  - Only appends `["no_move"]` to `key_input` when `skip_movement` is true (default cache keys are unchanged).
  - Skips `Movement.factors`, `PublicEvidence.factors`, `SpeechEvidence.factors`, `Withdrawn.factors`, `_augur_factors`, `_psych_factors`, `_save_factors`, and `_movement_ok` when `skip_movement` is true, and tags `out["no_move"] = true`.
- **`workshop/reason_attribution.gd` and `workshop/reason_attribution_loo.gd`:**
  - Passes `skip_movement = has_cx` when `cx` holds a belief posterior (so `_connections_drop` handles LOO and `cc.move` is never read).
  - Stores `cc_cards`, `scoped_case`, and `reps` on `loo_ctx` so `_loo_post` defensively recompiles with `skip_movement = false` and rebuilds `reps` if a fallback path ever reads `cc.move`.
- **`workshop/connections.gd`:**
  - Added `lean_only: bool = false` to `cases(...)` and passed `true` from `_drop_card_fixed_core` (skips `points()` on suspicious cases and entry/floor list building when only `lean` is read).
  - Reuses `cases_lean` in `_drop_card_fixed_core` even when `core` rebuilt, provided no stored case had `merged == true` in `full_result.cases.entries`, the core key list (`[] if impossible else seed + members`) is unchanged, and no case's cards/challenges/items changed.
  - Caches `by_id` in `shared_memo["_by_id"]` per refresh and returns early if the dropped card isn't held.

## Measured (`54875`, `692`, `98933` to Day 4, solo)

Baseline breakdown on `83ef99d4` (`cite_what_moved = true`, `19,366.8 ms` `ra_incl` across `123` calls):
- `_that_moved_them` (`_heaviest_drop`): `6,953.0 ms` (`35.9%`, `245` calls / `340` drops)
- `_augment_joint_leave_one_out`: `6,478.7 ms` (`33.5%`, `198` calls)
- `_score_single_report` (`single_report_pre`): `3,385.2 ms` (`17.5%`, `678` calls)
- `CaseEval.compile`: `1,512.9 ms` (`7.8%`, `123` calls)
- Everything else: `391.3 ms` (`2.0%`)

Inside `Connections._drop_card_fixed_core` (`13,300.5 ms`, `339` calls):
- `core_us`: `6,497.2 ms` (`48.8%`, `149` rebuilt / `128` reused)
- `cases_us`: `3,631.5 ms` (`27.3%`, `240` rebuilt / `54` reused)
- `items_loop_us` (`changed_value_us`): `2,893.9 ms` (`2,807.3 ms`, `193` `value()` calls)
- `items_us`: `195.6 ms` (`1.5%`)

Pass 1 before/after:
- `reason_attribution` self: `4,671.8 ms` -> `3,843.6 ms` (**`-17.7%`**, `-828.2 ms`)
- `reason_attribution` incl: `19,297.4 ms` -> `18,077.1 ms` (`-6.3%` raw; ~**`-10%`** normalized against ~4% host drift — `channel_sum_product` moved `43.2 -> 45.0 s` with identical call counts `18,843`)
- `LiveActivity.routes`: `6,944` -> `6,769` (`-175`); `register_factor`: `3,581` -> `3,411` (`-170`); `factors_profiles`: `3,086` -> `2,961` (`-125`); `contest_batch`: `2,342` -> `2,238` (`-104`)
- `max_ra_step`: `2,548.6 ms` -> `2,498.8 ms`

Verification:
- **8/8 suites pass:** `test_cite_what_moved` (`32.7s`), `test_joint_reasons` (`24.0s`), `test_meeting_reasons` (`31.0s`), `test_defence_repeats` (`13.3s`), `test_connections_cache` (`201.4s`), `test_beliefs` (`11.1s`), `test_codex_fixes` (`7.1s`), `test_movement_cache_order` (`9.7s`).
- **`Connections.cache_verify`:** **`wrong = 0`** across `14,625` hits and `18,031` misses on `54875`, `692`, `98933`.
- **Golden captures (dual parallel Windows runs vs `tools/golden/baseline_d8b9830`):**
  - `a` vs `b` at `--tol 0`: identical across all 5 seeds.
  - `a` vs `baseline_d8b9830` at `--tol 1e-12`: pass on `42`, `54875`, `692`, `98933`. On `seed_900_7`, the only difference across all 195 records is a single `rebuild_known` card-print integer hash (`2834188996` vs `2713677086`, Windows vs Linux last-digit float rounding inside a hashed float; `bad_count: 0` when excluding `rebuild_known`). `BASELINE` unchanged.

## Follow-ups for Lantern (not in this PR)

1. **`_score_single_report` (`3.39 s`, `17.5%` of `ra_incl`):** computes `w_one` / `_subset_fits` for every report even though `_that_moved_them` immediately overwrites `r["contrib"]` with `0.45 * _heaviest_drop(...) * belief_scale`. Skipping it when `cite_what_moved = true` could touch which reasons survive `MIN_ITEM_CONTRIB` before `_that_moved_them` (and `strength` / `d_ratio`), so Lantern decides how/whether to change it.
2. **`_drop_card_fixed_core`'s `core_us` (`6.50 s`) + `changed_value_us` (`2.81 s`):** ~`48%` of all `reason_attribution` time (`149` fixed-core rebuilds and `193` changed-item `value()` calls when dropping one card at a time).

## Proposed for the backlog

None.
