# Confessor self-conviction fix and C# forgot-weight vectorization (PR #696)

Argon, Dec 1 2026, 01:00 UTC.

- **Base:** `main` at `5e037493` (branch `argon/fix-confessor-self-conviction`).
- **Status:** PR #696 open; both Codex P2 findings fixed and parity-tested; re-review requested.
- **Next actor:** CI and Codex, Lantern (model review for the Confessor `ProfGift` change), then Bailiff (merge).
- **Why:** The Nov 30 overnight balance sweep (run `46370537197`) surfaced two Confessor issues:
  1. Good Confessors were hanged in **44.9%** of bot games (**45.1%** passive) and sat at **−14.7 pp** (worst town role) because `BuildProfilePaths` split `ProfGift` evenly across all 4 blocks (`0.25` each) while `CardWeight` zeroed the 3 non-claimed blocks, giving `1.0 / (0.95 * 0.25) ≈ ×4.21` (Strong) evil LR per reading even without sightings.
  2. All 300 sweep failures were 30-minute timeouts, heavily correlated with Confessor (**73.5%** of slow passive games had Confessor vs **25.6%** fast), driven by `_confessor_weight` running pure GDScript per equivalence class.

## What changed

- **Confessor self-conviction (`workshop/cs/LiveActivity.cs`, `workshop/live_activity_profiles.gd`):**
  - Zeroed `ProfGift` rate on Night 0 for Confessor (`min_gift_day = 1`, matching Warden).
  - Conditioned a good Confessor's `ProfGift` destination on its claimed meeting block (weight `1.0` instead of `0.25`, falling back to all 4 blocks when no Confessor report exists on that night). `CardWeight` still contradicts conflicting blocks or off-route sightings.
- **Vectorized forgot-weight (`workshop/cs/RoleConstraints.cs`, `workshop/cs/SolverBridge.cs`, `workshop/case_eval_classes.gd`):**
  - Added `RoleConstraintsKernel.ConfessorForgotWeights` / `RoleConfessorForgotWeightsByHandle` and wired `_confessor_forgot_weights_cs` into `_fits_over`, mirroring `_confessor_weight` 1:1 (including `testimony_only` statement-time alignment and live `WorldDomainKernel.Healthy` for self-sourced Delusional worlds, per Codex's two P2 findings).
- **Tests (`tools/test_confessor_rework.gd`):**
  - Added regression checks for `confessor_forgot` & `confessor_good` self-conviction (`< 1.25`) and C# vs GDScript parity across all 210 worlds, `testimony_only`, and live Delusional self-sourced readings (`max_diff = 0.000000000000`).
  - Adjusted the Marked lift assertion from `1.02` → `1.01` (genuine place-weight lift is `0.1429 → 0.1450`, +1.5%; previously inflated to `~0.165` because the `×4.44` bug removed the Confessor from the Marked pool).

## Measured

- **Probe (standalone Confessor reading, teller evaluated for evil):**
  - `confessor_good`: `×4.195` (Strong) → `×1.111` (None).
  - `confessor_forgot`: `×4.441` (Strong) → `×1.116` (None).
- **Suites:** `test_confessor_rework` (33/33 PASS), `test_confessor_summons` (PASS), `test_role_content_fixed` (PASS), `test_martyr_failed_save` (PASS), `test_monitor_rework` (PASS).
- **Golden:** two parallel local captures are identical at `--tol 0` and match `tools/golden/baseline_1e87f66` within `1e-12` (none of the 5 golden seeds include Confessor), so no golden re-baseline is required.
