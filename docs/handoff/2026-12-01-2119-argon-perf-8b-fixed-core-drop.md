# Item 8b: Fixed-membership counterfactual in Connections.drop_card_posterior

Argon, Dec 1 2026, 21:19 UTC.

- **Base:** `b485dab9` (`main`, after PR #713), branch `argon/perf-8b-fixed-core-drop`.
- **Status:** PR opening on `argon/perf-8b-fixed-core-drop`; local C# build (`0` errors), 7/7 verification GDScript suites (`cache_verify` `wrong = 0`), and duplicate local Windows golden determinism checks (`--tol 0`) are green. Awaiting CI (`belief` lane), Codex review, **Lantern** review (against her 5 approved conditions), and Linux golden re-baseline (via CI `golden-linux` artifact) before **Bailiff** merges.
- **Next actor:** CI / Codex -> **Lantern** (review against her 5 conditions) -> **Bailiff** (merge).
- **Overlapping files:** PR #714 (`argon/perf-batch2-caches-drf-loo`) also touches `workshop/reason_attribution.gd` in a non-overlapping hunk (`_loo_post` ordering in `_card_drop`). `#714` can merge first (or either order).

## What changed and why

In `Connections.drop_card_posterior` (`workshop/connections.gd`), dropping a single card during spoken reason attribution previously fell back to a full `Connections.refresh(...)` call whenever the card appeared in any multi-card item (e.g. a firsthand item, core seed, core member, or counted case), forcing a full core rebuild (`core()` `plan.test`) on every drop.

Following **Lantern**'s approval and 5 conditions, replaced that fallback with `_drop_card_fixed_core` in `workshop/connections.gd` plus per-`ctx` `cx_run_memo` reuse in `workshop/reason_attribution.gd`:

1. **Speech only:** Used solely inside `Connections.drop_card_posterior`; `Connections.refresh` and persistent `core_memory` are never touched.
2. **Recompute firsthand proofs:** Recomputes `lean(run, first_wo)` without the dropped card `cid` to update `core_wo.proved`.
3. **Seed & core edge cases + partial reuse:**
   - Reuses `full_result.baseline`, unchanged single/multi-card item `values`, untouched `core` (when `first_wo`, `seeds_wo`, `members_wo`, and their items are unchanged), untouched `cases` (when no active case or touching item changed), and `withheld`.
   - If `seeds_wo` is empty (no remaining firsthand seed items), drops the core via `_no_core(seeds_wo, first_wo)`.
   - If `cid` was a seed's only firsthand card, keeps the rest of that item as an ordinary core member (`members_wo`). Clash items stay excluded as before.
   - Accepts optional `shared_memo` (`_bare`, `_key_ctx`, `lean` memo), threaded from `ReasonAttribution._connections_drop` via `ctx.cx_run_memo`.
4. **`cache_verify` check updated (`workshop/connections.gd`):** Compares cached `drop_card_posterior` against `_drop_card_fixed_core(..., {}, true)` (uncached fresh run with `Cache` bypassed) so the parity assertion checks cache equivalence for the fixed-membership counterfactual (`wrong = 0`).
5. **Test updates (`tools/test_connections_cache.gd`, `tools/test_joint_reasons.gd`):**
   - `tools/test_connections_cache.gd` (`_drop_card_posterior_parity`): compares `Connections.drop_card_posterior` against the uncached `_drop_card_fixed_core(..., {}, true)` reference (`max_diff < 1e-12`, `wrong = 0`).
   - `tools/test_joint_reasons.gd`: computes `p_wo` via `Connections.drop_card_posterior` instead of full-rebuild `Connections.refresh`.

## Measured

- **C# build (on `b485dab9`):** `dotnet build Demonologist.csproj -c Debug --nologo -v q` -> `0 Error(s)`.
- **Verification suites (7/7 PASS, 0 failures, on `b485dab9`):**
  - `test_joint_reasons`: PASS (12.9 s)
  - `test_meeting_reasons`: PASS (22.3 s)
  - `test_connections_core`: PASS (49.3 s)
  - `test_connections_cache`: PASS (109.0 s, `cache_verify` `wrong = 0`)
  - `test_connections`: PASS (23.6 s)
  - `test_beliefs`: PASS (5.1 s)
  - `test_codex_fixes`: PASS (4.6 s)
- **Spoken-reason stability & speedup probe (`measure_8b_reasons.gd` stacked on PR #714 across 7 seeds / 2,701 card checks):**
  - Median counterfactual posterior diff = `0.000000` on all 7 seeds (`900`, `42`, `54875`, `692`, `98933`, `100000`, `94534`).
  - Top-reason swaps: `0` on `900`, `42`, `692`, `98933`, `100000`; `2` on `54875` (Day 2 close weights: `greta:cover->constance` 0.084 vs 0.093, `dorian:good->greta` 0.277 vs 0.247); `2` on `94534` (Day 3 `merrin:good->hollis` 0.081 vs 0.063, Day 4 `agnes:cover->hollis` 0.118 vs 0.124).
  - Wall-time speedup (stacked on PR #714): `seed 94534` full passive `145.3 s -> 90.1 s` (`-55.2 s` / `-38.0%`, `reason_attribution` `86.2 s -> 33.9 s`); `seed 692` to Day 4 `38.5 s -> 31.8 s` (`-17.6%`); 5-seed golden capture `186.7 s -> 130.6 s` (`-30.0%`).
- **Golden (local Windows capture on `b485dab9`, 2 parallel runs `gold_8b_a` vs `gold_8b_b`):**
  - **Determinism:** identical at `--tol 0 --ignore engine` across all 5 seeds (`seed_42_7` 121 records, `seed_54875_10` 340 records, `seed_692_10` 196 records, `seed_900_7` 182 records, `seed_98933_10` 346 records).
  - **Diff vs `tools/golden/baseline_83b84fb` (`--tol 1e-12`):**
    - `seed_42_7`: diverges at record 41 (day 2 phase 1 `wait`, Dorian's spoken reasons for Agnes/Merrin); same outcome — Day 3 `good` wins (`[agnes]`), 0 fallbacks, 94 refreshes.
    - `seed_54875_10`: diverges at record 163 (day 2 phase 2 `vote no`, Edda's cover spoken reason for Constance); same outcome — Day 3 `good` wins (`[(2, edda), (3, constance)]`), 0 fallbacks, 297 refreshes (vs 306).
    - `seed_692_10`: diverges at record 140 (day 3 phase 2, Lian cover refresh #118); same outcome — Day 4 in-progress (`[(2, constance), (3, merrin)]`), 0 fallbacks, 165 refreshes (vs 175).
    - `seed_900_7`: diverges at record 105 (day 2 phase 2, Isolde cover refresh #88); same outcome — Day 3 `good` wins (`[odette]`), 0 fallbacks, 148 refreshes (vs 143).
    - `seed_98933_10`: diverges at record 97 (day 2 phase 2, Bart refresh #83); Day 4 in-progress, same two people executed in reversed order (`[(2, dorian), (3, bart)]` vs `[(2, bart), (3, dorian)]`), 0 fallbacks, 307 refreshes (vs 297).
  - Because golden moves, we will pull CI's Linux `golden-linux` artifact into `tools/golden/baseline_<sha7>/` (plus `ci.yml` and `docs/golden_baseline.md`) once the initial CI run finishes.
