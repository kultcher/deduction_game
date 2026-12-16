# Argon: Judge & solver fixes from Steward A10/A11/A12/Section D (`argon/pr695-lantern-judge-fixes`)

- **Base:** `origin/main` (`ae12cd76`), branch `argon/pr695-lantern-judge-fixes`
- **Status:** PR open (golden-moving via A12; Windows dual captures deterministic at `--tol 0`; needs Linux `--tol 0` re-baseline by Bailiff).
- **Next actor:** CI / Codex review → **Lantern** (belief/judge review) → **Bailiff** (Linux golden re-baseline + merge).
- **Overlapping open PRs:** touches `workshop/cs/LiveActivity.cs`, `workshop/live_activity_pack.gd`, and `workshop/live_activity_profiles.gd` (also touched by PR #804 / #734). Golden-moving PRs merge one at a time.

## What changed and why

Carries out the remaining judge/solver findings from PR #695 (`docs/maintenance/2026-11-30.md`):

1. **A10 — Single-source `MONITOR_BROKEN_WALKED_CHANCE = 0.6`:**
   - Added `Tuning.Roles.MONITOR_BROKEN_WALKED_CHANCE = 0.6` in `sim/tuning.gd` (regenerated `tuning_catalogue.md`).
   - Updated `sim/roles/monitor.gd:87` to `1.0 - Tuning.Roles.MONITOR_BROKEN_WALKED_CHANCE` (`0.4`, zero numeric change).
   - Wired `MonitorBrokenWalkedChance` through `workshop/solver_backend.gd`, `workshop/cs/SolverBridge.cs`, and `workshop/cs/LiveActivity.cs` (`MonitorScoreWorld`), updated `workshop/live_activity_profiles.gd:537` (`monitor_walked_score_gd` oracle), and added `monitor_broken_walked_chance` to `tools/test_cs_tuning_parity.gd`.
   - *(Note: A10's evil refusal `0.7 → 1.0` was already handled on Dec 4, and the remaining GDScript `monitor_*_gd` functions were retained by Lantern on Dec 6 only as hand-built-table test oracles.)*

2. **A11 — `KindSummon` no-haunt (`-2`) vs unknown-haunt (`-1`):**
   - Added `"haunt_count": n.haunts.size()` to person entries in `game/workshop_bridge.gd` and `workshop/reason_attribution.gd:public_view_from_world`.
   - `workshop/live_activity_pack.gd` now packs `-2` for absent haunt slots (`slot >= haunt_count`, defaulting `haunt_count` to `2` when absent) and `-1` for unknown haunts.
   - `workshop/cs/LiveActivity.cs` (`KindSummon`) and `workshop/live_activity_base.gd` (`summon_blocks`) now count active haunt slots: `0` haunts + workplace puts 100% weight on the workplace; `0` haunts + no workplace summons on the character's own home block (matching `sim/roles/confessor.gd:summons_place`); partial haunts split `1 - p_work` across active slots only.
   - Added unit checks in `tools/test_confessor_rework.gd` covering both `Base.summon_blocks` and C# `KindSummon`.

3. **A12 — `public_view_from_world` populates script role lists:**
   - `workshop/reason_attribution.gd:public_view_from_world` now sets `script_town`, `script_minions`, and `script_demons` from `w.case_script` (matching `game/workshop_bridge.gd`), with checks in `tools/test_public_view_hangings.gd`.

4. **Section D — `ROLE_CONTENT_FIXED` comment:**
   - Updated the header comment in `workshop/case_eval_content.gd` above `ROLE_CONTENT_FIXED` to explain why Monitor sits outside it (`q = 1.0` with alignment-contested `"nobody walked"` movement and `MonitorScoreWorld` for `"walked"`).

5. **Held back intentionally:**
   - **A8** (honest uncontradicted Monitor `"nobody walked"` positive credit) was left for Lantern/Michael; Lantern already fixed the evil false `"nobody walked"` contest half on Dec 5.

## Measured

- **Build:** `dotnet build Demonologist.csproj -c Debug` succeeded (0 errors).
- **Suites (9/9 passed):** `test_cs_tuning_parity`, `test_monitor_rework`, `test_monitor_nobody_contest`, `test_confessor_rework`, `test_workshop_live_activity`, `test_public_view_hangings`, `test_workshop_regressions`, `test_workshop_public_evidence`, `test_workshop_live_cognition`.
- **Golden (Windows dual parallel captures):**
  - Parallel A vs B at `--tol 0`: **identical** on all 5 seeds (`42`, `54875`, `692`, `900`, `98933`).
  - Diff vs `tools/golden/baseline_fb9179f`: `seed_42_7` is **identical** (203 records, 159 refreshes); seeds `54875`, `692`, `900`, `98933` diverge from record `18`–`23` (`public_log/.../data/weights`, e.g. `0.5120092807267007 → 0.511497756375645`) due to **A12** (`public_view_from_world` now filtering by the case's script roles instead of the full roster). All 5 seeds kept identical record (`203/300/343/185/271`) and refresh (`159/258/293/143/235`) counts. Recorded in `docs/golden_baseline.md`; Bailiff to capture the Linux `--tol 0` baseline on merge.

## Proposed for the backlog

None.

**Signed:** Argon
