# Performance Batch 1: Compile Key Gating, Route Short-Circuit, Confessor `own_forgot` C#, and Scion Script Gate

Argon, Dec 1 2026, 07:30 UTC.

- **Base:** `main` at `6ef6d244` (branch `argon/perf-batch1-cache-routes-confessor-scion`).
- **Status:** Zero-drift patch drafted (Items 1, 2, 4, and 5 from `docs/performance_audit_2026_12_01.md`, incorporating Claude-Lantern's review conditions). Pending local Godot verification (`Connections.cache_verify`, CI fast + slow suites, Linux `--tol 0` golden check, and `94534` profile).
- **Next actor:** Local build/test verification -> CI & Codex -> Lantern (model/cache-key review) -> Bailiff (merge).

## What changed and why

1. **Item 1 (`workshop/case_eval_classes.gd`, `_compile_impl`):**
   - Gated `view.own_home` in `CaseEval.compile`'s cache key on `has_rel_move or not is_live_view` (matching `LiveActivity._factors_dispatch`, which only appends `own_home_cards(view)` when `LiveActivity.relevant(cards)` is non-empty).
   - Gated `view.regular_haunts` in `CaseEval.compile`'s cache key on `has_move_factor or reads_watch or has_silenced or has_confessor or not is_live_view`.
2. **Item 2 (`workshop/live_activity_pack.gd`, `_has_route_night` + `_routes_dispatch`):**
   - Added `_has_route_night(cards)` mirroring `LiveActivityKernel.EvaluateRoutes`'s `nightsOrder` collection; returns `{"okay": true, "nights": {}, "forced_lamp": []}` immediately when no card contributes a night.
   - Trimmed `route_cache`'s key to the exact checked list of fields read by `_routes_cs` / `LiveEvaluateRoutes`: `people` `(id, home)`, `timeline.deaths`, `chronology.curse`, `movement_inputs[0..1]`, `answers`, `[knowledge.self, knowledge.own_role, knowledge.own_outings]`, and `strict_reports`. Noted future `knowledge.evil` check for lie-about-me work.
3. **Item 4 (`workshop/case_eval_classes.gd`, `_class_fits`):**
   - Routed `own_forgot` Confessor readings through the existing vectorized C# `_confessor_forgot_weights_cs` pass instead of the uncached per-class GDScript `_confessor_weight` loop, keeping the `fits.duplicate()` guard.
4. **Item 5 (`workshop/live_activity_factors.gd`, `_scion_succession_splits_cs` + `workshop/live_activity.gd`, `_factors_dispatch`):**
   - Gated `_scion_succession_splits_cs` on `minions.is_empty() or ("scion" in minions)` (matching `Solver._scion_on_script` / `RoleConstraints`) and keyed `scion_possible` into `LiveActivity._factors_dispatch` when executions are present.

## Verification checklist (to run locally)

- `python tools/run_gd_tests.py --godot $GODOT test_connections_cache test_connections test_connections_core test_beliefs test_confessor test_codex_fixes`
- Confirm `Connections.cache_verify` clean (0 wrong).
- Double golden capture (`--tol 0` determinism) and confirm zero drift against `BASELINE` (Linux CI `--tol 0`).
- Re-profile `94534` passive autoplay to record before/after timings for `CaseEval.compile`, `LiveActivity.routes`, and `RoleConstraints.fits_weights`.
