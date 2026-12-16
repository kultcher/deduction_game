# Bound workshop memo caches and C# movement arena (zero drift)

- **Author:** Argon
- **Base:** `3498960d` on `main` (branch `argon/workshop-memory-bounds`)
- **Status:** PR open
- **Next actor:** CI / Codex, then Bailiff (zero-drift performance change; does not alter NPC beliefs)

## What changed and why

Long 10-NPC dynamic games grew to ~4.7 GB peak live heap on Windows (`4,107.7 MB` Godot static + `699.3 MB` C# GC on `9e5d02d9`) and ~7.1 GB on Linux because:

1. **Full `.duplicate(true)` reference payloads stored inside GDScript memo caches:** `CaseEval` (`_fits_cache`, `_compiled`, `_doubted_fits_cache`, `_own_cache`), `LiveActivity.cache`, `LiveActivityPack.route_cache`, `RoleConstraints.cache`, and `ReasonAttribution._fits_cache` keyed by 32-bit `hash()` and stored deep-copied `view.people`, `timeline`, `role_cards`, `cc.rep`, etc. alongside each cached output (~110–220 KB per entry on Day 3+ night).
2. **Unbounded C# arena growth:** `SolverContext.MovementFactors` (`PresenceWeights`) never cleared mid-game and `CompiledCases` grew up to `4,096` entries per clear without `TrimExcess()`.

Changes (all zero-drift):

- Added `SolverBackend.cache_key(val) -> String` (SHA-256 of `var_to_bytes(val)` base64, ~1 us/call) and `SolverBackend.lru_touch(cache, key, value)` for lightweight collision-resistant cache keying and LRU eviction without duplicating full input structures.
- Keyed and tightened caps across:
  - `workshop/case_eval_classes.gd`: `_compiled` (`4096 -> 768` + `_cc_movement_epoch` invalidation), `_own_cache` (`1024 clear -> 256 evict_half`), `_doubted_fits_cache` (`4096 -> 1024 evict_half`), `_bare_fits_cache` (`1024 -> 512 evict_half`), `_fits_cache` (`8192 -> 2048 evict_half`).
  - `workshop/live_activity.gd`: `cache` (`2048 -> 512 evict_half`), dropped `input.duplicate(true)`.
  - `workshop/live_activity_pack.gd`: `route_cache` (`4096 -> 1024 evict_half`), dropped `input.duplicate(true)`.
  - `workshop/live_activity_factors.gd`: keyed `_factor_handles` by `cache_key([factor, norm])`, dropped `"factor": factor` retention, and flush `_factor_handles` + C# `ClearMovementFactors()` at `1024` entries (`depth == 0`).
  - `workshop/role_constraints.gd`: lowered `cache` cap (`2048 -> 512`), dropped `input.duplicate(true)`, keyed `_bluff_weights_cache` by `cache_key` (`4096 -> 1024 evict_half`).
  - `workshop/reason_attribution_base.gd`: keyed `_fits_cache` by `cache_key`, dropped `.duplicate(true)` (`2048 -> 512 evict_half`).
- `workshop/cs/SolverContext.cs` & `workshop/cs/SolverBridge.cs`: added `ClearMovementFactors()` (clears + `TrimExcess()` on `MovementFactors`, `PresenceWeights`, and `CompiledCases`) and `_movementEpoch` / `GetMovementEpoch()` so `CaseEval` drops stale `CompiledCases` handles in lockstep when `MovementFactors` resets mid-case; `workshop/caches.gd` resets `CaseEval._cc_movement_epoch = -1` in `clear_all()`.

## Measured

### Memory & timing (`tools/autoplay.gd --seed 100007 --games 1 --npcs 10 --dynamic`, bot)

- **Baseline reference (`9e5d02d9`, 5 days, good wins):** `GD_STATIC` peak `4,107.7 MB`, `CS_GC` peak `699.3 MB`, Day 3 night `GD_STATIC = 2,377.9 MB` / `CS_GC = 408.0 MB` / `OS_WS = 2,471.7 MB` at `198.9s` (total `610.7s`).
- **Post-fix (`3498960d` + PR, 6 days, `good wins on day 6`, `730.4s`):**
  - `GD_STATIC` peak: **`1,377.0 MB`** (Day 3 night: `606.0 MB` at `156.3s`; ~3.0x lower peak).
  - `CS_GC` peak: **`189.0 MB`** (Day 3 night: `113.6 MB`; ~3.7x lower peak).
  - `OS_WS` peak: **`2,020.6 MB`** (`1.97 GiB` at Day 6 end; down from ~`7.1 GB` reported on Linux).
- Note for future passes if targeting `< 1 GB`: `GD_STATIC` still rises ~`200–300 MB/day` into `Connections._kept` (`KEPT_MAX = 6000` per listener) and `Solver._universe_cache` (`274` universe arrays by Day 6).

### Tests & Golden

- **C# build (`dotnet build Demonologist.csproj -c Debug`):** 0 errors.
- **Targeted suites (10/10 pass, 0 failures):** `test_connections_cache` (55/55 checks pass including `cache_verify` & `drop_card_posterior` max diff `0.000000000000`), `test_case_eval`, `test_factor_norm_handles` (3/3), `test_beliefs`, `test_anonymous_relay_model`, `test_changeling`, `test_mechanics_relays`, `test_roles_dead`, `test_confessor_rework`, `test_monitor_rework`.
- **Golden verification (Windows, `tools/golden_capture.gd`):**
  - Two parallel captures (`g_mem_a` vs `g_mem_b`) identical at `--tol 0 --ignore engine` across all 5 seeds.
  - Matches CI `tools/golden/baseline_c1ff768` within `--tol 1e-12 --ignore engine` across all 5 seeds (`seed_42_7` and `seed_900_7` identical; `8`, `71`, `15` Windows vs Linux float rounding diffs `< 1e-12` on `seed_54875_10`, `seed_692_10`, `seed_98933_10`). Existing CI baseline untouched.

## Follow-up (Bailiff on #1047)

- **Deferred mid-case clear to compile entry:** moved `ClearMovementFactors()` out of `LiveActivity._ensure_factor_handle` (`workshop/live_activity_factors.gd`). When `_factor_handles.size() >= _factor_handle_cap` (`1024`) at `depth == 0`, `_ensure_factor_handle` now sets `_factor_clear_pending = true` instead of clearing `MovementFactors`, `PresenceWeights`, and `CompiledCases` mid-compile. `CaseEval._compile_impl` (`workshop/case_eval_classes.gd`) calls `Movement.Live.flush_pending_factor_clear()` right before `_ensure_cc_epoch()`, before any compiled-case or factor handles are acquired or looked up. `WorkshopCaches.clear_all()` (`workshop/caches.gd`) and epoch resets clear `_factor_clear_pending = false`.
- **Regression test (`tools/test_factor_norm_handles.gd`):** added `_check_mid_compile_cap()` compiling 3 `joint_live` factors with `_factor_handle_cap = 1`; verified the arenas are not cleared mid-compile, all 3 movement factors and the compiled case match the uncapped baseline, and the next `CaseEval.compile(...)` flushes cleanly at compile entry (6 checks, 0 failures).
- **Re-verified after fix:**
  - 7/7 suites passed (`test_factor_norm_handles`, `test_case_eval`, `test_cache_clear_all`, `test_movement_cache_order`, `test_workshop_factor_cache`, `test_workshop_live_activity`, `test_connections_cache` in `224.0s`).
  - Dual Windows golden captures identical at `--tol 0 --ignore engine`, matching `tools/golden/baseline_c1ff768` within `--tol 1e-12 --ignore engine` across all 5 seeds (`seed_42_7` and `seed_900_7` identical; 8/71/15 float diffs `< 1e-12`).
