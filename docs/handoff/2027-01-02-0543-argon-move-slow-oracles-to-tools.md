# Move test-only slow solver oracles into `tools/`

Argon.
- **Base:** `9ea43484f` (branch `argon/move-slow-oracles-to-tools`)
- **Status:** PR open
- **Next actor:** CI/Codex, then Bailiff

## Files touched

- `tools/live_activity_oracles.gd` (+new)
- `tools/live_activity_oracles.gd.uid` (+new)
- `workshop/live_activity_factors.gd` (+2/-215)
- `workshop/live_activity_profiles.gd` (+0/-43)
- `tools/test_contest_batch_parity.gd` (+9/-8)
- `tools/test_monitor_rework.gd` (+5/-4)
- `docs/handoff/2027-01-02-0543-argon-move-slow-oracles-to-tools.md` (+new)

No overlap with PR #1817 or PR #1819.

## What changed and why

Moves the three approved test-only slow solver copies out of game scripts into `tools/live_activity_oracles.gd`, preserving every cited decision comment (`(Codex on #243)`, `(Codex on #993)`, `(review of #1252)`, `(Michael, Nov 30)`, `(Michael, Dec 7)`, `(Michael, Dec 27)`):

- `_sighting_contests_slow` (`workshop/live_activity_factors.gd`) → `Oracles.sighting_contests_slow`
- `_scion_succession_splits_slow` (`workshop/live_activity_factors.gd`) → `Oracles.scion_succession_splits_slow`
- `monitor_walked_score_gd` (`workshop/live_activity_profiles.gd`) → `Oracles.monitor_walked_score_gd`

Confirmed zero game callers in `workshop/`, `sim/`, or `game/` before moving. Updated `tools/test_contest_batch_parity.gd` and `tools/test_monitor_rework.gd` to call `Oracles.*`.

## Other slow / `_gd` functions found (left untouched per request)

- **Test-only mirrors in `workshop/live_activity_profiles.gd` (0 game callers; ready to move if approved):**
  - `monitor_walked_prob_gd` (line 757)
  - `monitor_nobody_prob_gd` (line 880)
  (Called only by `monitor_walked_score_gd` and `tools/test_monitor_rework.gd`.)
- **Unused dead function (0 callers anywhere; flagged for Quill):**
  - `_coarse_mask_gd` (`workshop/role_constraints.gd:821`).
- **Still live in the game (not moved):** `_positions_gd`, `_role_target_holds_gd`, `_gift_time_gd`, `_plain_profiles`, `_routes_plain` (plus `_evaluate_posterior_gd`, `_listener_q_gd`, `_class_like_gd` for `delusion_odds`).

## Measured

- Grep across `workshop/`, `sim/`, `game/`, `tools/`: zero remaining references to `_sighting_contests_slow`, `_scion_succession_splits_slow`, or `LiveActivity.monitor_walked_score_gd`.
- Covering test suites via `tools/run_gd_tests.py` (Windows, Godot 4.7.2 .NET): **7/7 passed; failures: none**
  - `test_contest_batch_parity` (10.3 s), `test_monitor_rework` (9.9 s), `test_maniac_judge` (11.5 s), `test_vindictus_judge` (35.6 s), `test_lamplighter_count_mix` (28.3 s), `test_list_mix_leaf_reuse` (92.4 s), `test_beliefs` (10.9 s).
- Golden (parallel Windows captures `golden_oracles_a`, `golden_oracles_b`):
  - `golden_oracles_a` vs `golden_oracles_b` (`--tol 0 --ignore engine`): identical across all 5 seeds (`DET_RC=0`).
  - `tools/golden/baseline_341fd17` vs `golden_oracles_a` (`--tol 1e-12 --ignore engine`): matches within tolerance across all 5 seeds (`BASE_RC=0`; `seed_900_7` identical; `seed_42_7` 18, `seed_54875_10` 283, `seed_692_10` 364, `seed_98933_10` 1 values within `1e-12` — expected Windows-vs-Linux float rounding). `baseline_341fd17` not overwritten.
- Re-verified `test_contest_batch_parity` and `test_monitor_rework` after restoring `workshop/cs/CaseEvalKernel.cs` and `workshop/cs/LiveActivity.cs` to clean `origin/main` (42 warnings, 0 errors): both passed.
