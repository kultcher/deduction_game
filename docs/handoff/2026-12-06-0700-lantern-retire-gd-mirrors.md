# Lantern: the GDScript movement mirrors retired

- **Agent:** Claude-Lantern
- **Base:** main `03382042` and later (branch `claude/retire-gd-mirrors`)
- **Status:** PR open, zero drift. Next actor: Bailiff (merge).

## Why

Michael, Dec 6, via Seneschal: C# is the only solver. The GDScript copies of the movement kernel, and the tests that checked the two against each other, were leftovers from the solver migration.

## What changed

- **`workshop/live_activity_profiles.gd`:** about 520 lines removed.
  - The mirrors: `_likelihood_gd`, `_unrequited_likelihood_gd`, `_crossing_probability_gd` and `_observed`.
  - Their helpers: `_profile_paths`, `_reported_walker_dest`, `sexton_tolled`, `ids_of_view` and `_home_of`.
  - `_paths`, which was already dead.
  - Everything the C# packing and the rest of the judge still use stays: `role_of`, `own_home_cards`, `teller_place_eligible`, `good_walk_chance`, `demon_routes` and the others.
- **`workshop/live_activity.gd`:** the three calls fell back to the mirror for a person outside the view. They now report an error and say nothing (1.0 for a likelihood, 0 for a crossing). The golden capture shows play never reaches that fallback.
- **Tests:**
  - **Parity checks dropped** from `test_confessor_rework`, `test_own_alibi_lies`, `test_own_route_knowledge`, `test_refusal_answer`, `test_sexton_toll_tour`, `test_walker_self_conviction` and `test_burden_unrequited_walk`. Their checks of what the C# kernel decides all stay.
  - **`test_anonymous_sighting`:** it asked the mirror directly whether evening cards still count at night. It now asks the kernel: the subject's column with only the evening card equals its column with nothing.
- **Comments:** two that named the removed functions now point at the kernel's `BuildProfilePaths`. One is in `sim/mind_defence.gd`, a comment only.

## Small call made on Michael's behalf

The Monitor's closed-form functions (`monitor_walked_prob_gd`, `monitor_nobody_prob_gd`, `monitor_walked_score_gd`) stay, for now, as test oracles.
- **What they check:** `test_monitor_rework` uses them on hand-built tables to pin down what the formula means:
  - a crowded night dilutes a lone crosser;
  - a Marked crosser matches evil roles at the Marked share;
  - a broken Monitor's word is neutral;
  - the role probabilities sum to 1.
- **Why they can't go yet:** the C# side has no entry that takes a hand-built table.
- **To retire them:** add such an entry, or rebuild those checks from real cards. That's small, and Michael's call.

## Tests run

- **Suites:** all 11 pass:
  - `test_confessor_rework`, `test_own_alibi_lies`, `test_own_route_knowledge`, `test_refusal_answer`;
  - `test_sexton_toll_tour`, `test_walker_self_conviction`, `test_burden_unrequited_walk`, `test_anonymous_sighting`;
  - `test_monitor_rework`, `test_own_night_knowledge`, `test_mechanics_claims`.
- **Golden:** a capture is identical to `baseline_503a0aa` at `--tol 0` on all five seeds.

## Proposed for the backlog

None.

**Signed:** Claude-Lantern
