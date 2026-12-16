# Presentation Refresh Coalescing (Audit Item 6) & Late-Game CaseEval / Route Cache Hotspots (Argon)

- **Base:** `60cdde38` (`main`), branch `argon/perf-item6-and-doubted-fits`.
- **Status:** PR open. Zero drift verified locally against `tools/golden/baseline_5b73813` (within Windows `1e-12` float rounding) and deterministic at `--tol 0`.
- **Next actor:** CI / Codex review, **Lantern** (workshop `CaseEval` / `LiveActivity` / `RoleConstraints` cache and C# offload review), **Beadle** (Audit Item 6 presentation refresh coalescing in `game/workshop_presentation.gd`), then **Bailiff** (merge when green, retire Audit Item 6 to `BACKLOG_COMPLETED.md`).

## What changed and why

1. **Audit Item 6 — Coalesce stacked `Mind.refresh_beliefs()` during presentations (`game/workshop_presentation.gd`):**
   - Multi-target `Mind.ledger_hear` loops defer refreshes across targets and flush once afterward.
   - Shared lazy `narrow_cache` between `_reward_agreement` and `_challenge_backfired` avoids calling narrow `Shared.response(..., true)` twice on the same presentation.
   - Post-initial trust adjustments (`self_support`, `PRESENTATION_REWARD` / `PRESENTATION_WRONG_COST`, `_challenge_backfired`) and `circumstantial` smear backlash defer intermediate `Mind.refresh_beliefs` / `reconsider` refreshes and execute one combined refresh while preserving exact `Mind.set_trust` ordering (before `Circumstantial.evaluate_smear_backlash`).

2. **Offload `_said_nothing_at_chance` and `_doubted_role_fits` blending to C# (`workshop/cs/CaseEvalKernel.cs`, `workshop/cs/SolverBridge.cs`, `workshop/case_eval.gd`, `workshop/case_eval_classes.gd`):**
   - Extended `CaseEvalKernel.EvaluatePosterior` with `brokenPartIndices`, `brokenPartShares`, and `postFitsMult` so `eff_q` is computed once in C# and `_said_nothing_at_chance` rescaling + `delusion_odds_fits` / `chronology.curse` adjustments apply before base/post accumulation — skipping GDScript's redundant `_state_like` + `_test_like` + `_listener_q_gd` + `_said_nothing_at_chance` pass when a C# compiled-case handle is active (`_evaluate_posterior_gd` fallback kept intact).
   - Added `CaseEvalKernel.BlendDoubtedFits` to vectorize the per-class blend/normalization loop inside `_doubted_role_fits`, and stripped unused `SOFT_EVENTS`, unused `regular_haunts`, and non-forgot `own_reports` from `drf_ref`.
   - Cached `w_all` (`bluff_weights`) alongside `neutral` in `_fits_cache[neutral_key]`, filtered `SOFT_EVENTS` in `_class_fits_base` unless `magistrate` cards are present, and replaced `Domain.gift_time` C# string-marshaling calls in `_confessor_forgot_weights_cs` and `_marked_count_weights_cs` with guarded `Domain._gift_time_gd` (`workshop/world_domain.gd`).

3. **Eliminate cross-listener cache misses in `RoleConstraints` and `LiveActivity` (`workshop/role_constraints.gd`, `workshop/live_activity_pack.gd`, `workshop/live_activity_factors.gd`, `workshop/caches.gd`):**
   - Normalized listener-only doubt/weighting card keys in `RoleConstraints._get_cache_entry` (`_role_cache_cards`, keeping sighting `< 1.0` `hearing_weight` threshold, refusal `answer_weight` presence, `script_minions.size()`, and `Activity.changeling_share(view) > 0.0`).
   - Added handle-keyed `RoleConstraints._bluff_weights_cache` (cleared on epoch rollover and in `Caches.clear_all()`).
   - Tightened `LiveActivity._routes_dispatch` (`route_cache`) and `_pack_view_env` (`_env_cache`) to key only on fields actually read (`including has_changeling` and `face_eligible(c, ids)` for Changeling's `FlagMayBeFace`), and routed the 4 read-only `_routes_cs` call sites in `workshop/live_activity_factors.gd` through `_routes_dispatch`.

## Measured

All baseline and post-change benchmarks were measured sequentially on `main` (`60cdde38`):

### Benchmarks (`60cdde38` before vs after)
- **`seed 94534` (10 NPCs, full passive, 41 steps, Day 3 good win):**
  - Total: `101,419 ms -> 87,411 ms` (`-13.8%`), peak `D2 P2 sleep`: `28,775 ms -> 25,818 ms`
  - `channel_sum_product` self: `32,701.79 ms -> 23,861.85 ms` (`-27.0%`)
  - `pack_inputs`: `9,287.27 ms (74,294 calls) -> 6,098.13 ms (45,121 calls)` (`-34.3%`)
  - `LiveActivity.routes`: `23,055 (3,697.03 ms pack) -> 5,436 (928.43 ms pack)` (`-76.4%` calls)
  - `RoleConstraints.bluff_weights` / `bluff_weights_temporal`: `1,044 -> 76` (`-92.7%`) / `6,250 -> 3,814` (`-39.0%`)
  - `WorldDomain.gift_time`: `5,855 -> 0`
- **`seed 692` (10 NPCs, Day 4 passive, 47 steps):**
  - Total: `63,135 ms -> 52,007 ms` (`-17.6%`), peak sleep: `12,106 ms -> 10,052 ms`
  - `channel_sum_product` self: `21,931.37 ms -> 14,690.08 ms` (`-33.0%`)
  - `pack_inputs`: `5,287.65 ms (45,942 calls) -> 2,844.05 ms (26,652 calls)` (`-46.2%`)
  - `LiveActivity.routes`: `15,799 (2,731.22 ms pack) -> 3,355 (555.36 ms pack)` (`-78.8%` calls)
  - `RoleConstraints.bluff_weights` / `bluff_weights_temporal`: `1,445 -> 122` (`-91.6%`) / `2,984 -> 254` (`-91.5%`)
  - `WorldDomain.gift_time`: `1,995 -> 0`
- **`tools/profile_live_presentation.gd` (9/9 listeners shared):**
  - `seed 692`: `956 -> 859 ms` (`-10.1%`)
  - `seed 4242`: `1,361 -> 1,243 ms` (`-8.7%`)
  - `seed 1234`: `1,433 -> 1,414 ms` (`-1.3%`)
  - `seed 77`: `803 -> 752 ms` (`-6.4%`)

### Verification & Golden
- `dotnet build Demonologist.csproj -c Debug --nologo -v q`: `0 Error(s)`.
- Post-final-edit test batch (`5/5` passed): `test_changeling` (`5.8s`, 45 checks / 0 failures), `test_cache_clear_all` (`3.7s`), `test_movement_cache_order` (`4.1s`), `test_workshop_live_activity` (`4.1s`), `test_connections_cache` (`180.2s`, `Connections.cache_verify` clean).
- Pre-Plan-3 test batches (`19/19` real suites passed): `test_connections`, `test_connections_core`, `test_beliefs`, `test_role_check_doubt`, `test_codex_fixes`, `test_workshop_regressions`, `test_premise_step1`, `test_workshop_action`, `test_workshop_reading_challenges`, `test_reading_lie`, `test_reading_false`, `test_workshop_presentation`, `test_presentation_contracts`, `test_workshop_circumstantial_hub`, `test_case_eval`, `test_premise_step2`, `test_premise_step3`, `test_lamplighter_count_mix`, `test_nightwatch_whole_list`.
- Golden (post-final-edit, two parallel Windows captures `g3` & `g4`):
  - `g3` vs `g4` at `--tol 0 --ignore engine`: identical across all 5 seeds (`seed_42_7`, `seed_54875_10`, `seed_692_10`, `seed_900_7`, `seed_98933_10`).
  - `g3` vs `tools/golden/baseline_5b73813` at `--tol 1e-12 --ignore engine`: `0` diffs across all 5 seeds (`baseline_5b73813` left untouched).

## Remaining / Proposed for the backlog
- Still open from the Dec 1 audit: Item 7 (relayed Seer C# vectorization) and Item 10 (decouple 1-trace murder scenes with Lantern).
- Observed in `94534` profile after this PR: `RoleConstraints.bluff_weights_temporal` (`3,814` calls) still misses across `_doubted_role_fits`'s `swapped` cards when a role report with `hearing_weight` is swapped to a `claim` (`_class_fits` key includes `role_cards`, though `_bluff_weights_cache` hits when declaration set matches), and `RoleConstraints.fits_weights` (`13,883` calls) still crosses GDScript -> C# repeatedly when `fits` is misses per listener/swapped card.

Signed: Argon
