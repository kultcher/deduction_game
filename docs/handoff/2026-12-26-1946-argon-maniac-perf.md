# Maniac performance: `_home_variant` balance skip & cache, handle keys, and `FitsHunts` bitmask

- **Base:** `20f2c4c51` (`argon/maniac-perf`)
- **Status:** Ready for review
- **Next actor:** CI/Codex, Lantern (zero-drift Maniac belief parity review), then Bailiff
- **Author:** Argon

## What changed and why

Following Lantern's review of the Maniac profiling plan (via Seneschal), this PR implements the three approved zero-drift optimizations while leaving the `report_error` split (Fix 3) for a separate PR and dropping Fix 2 (`barred` skip):

1. **Fix 1 — `_home_variant` `skip_balance` and content-keyed cache** (`workshop/live_activity_factors.gd`, `workshop/caches.gd`):
   - `LiveActivityKernel.HunterScore` reads only `from.Contests`'s `Alt`/`ConvAlt`/`GuardAlt` and passes the base `factor.Contests` as `balance` (`C`/`ConvC`), so a variant's own `C` and `ConvC` are never read.
   - Added `skip_balance: bool = false` to `_sighting_contests`, `_sighting_contests_cs_batch`, and `_sighting_contests_slow`, included `skip_balance` in `cr_key`, and skipped `out_queries` / `disproved` / `_answered_walks` / `outsider_cache` when `skip_balance` is true while setting `c = 1.0` (preserving exact `sighters` list/order and `C`/`ConvC` lengths for `LiveAttachContests`).
   - Extracted `_contest_cards_sig(cards)` so `_sighting_contests` (`cr_key`) and `_home_variant` (`hv_key`) share the exact same contest-card signature.
   - Added content-keyed `LiveActivity._home_variant_cache` (`HOME_VARIANT_CACHE_CAP = 2048`, LRU touch + `evict_half`, cleared in `WorkshopCaches.clear_all()`), keyed on `out_env` (including home nights), `packed.ints`/`doubles`, `stride`, `ids`, `profiles`, `guard_items`, and (when contests are present) all `_sighting_contests` `cr_key` fields + `skip_balance = true`. Asserts built contest count, `person`, and `sighters` order match the base factor.
   - Stamped each built variant dict with `"_handle_key": hv_key` once on construction.

2. **Handle optimization** (`workshop/live_activity_factors.gd`):
   - Added `_factor_hkey_view(factor)` so `_ensure_factor_handle` builds the parent Maniac handle key from each variant's `_handle_key` rather than hashing nested `variants` contents (profiles, full contests, guards). All other `maniac` fields (`bells` with `broken`, `readings` with `broken`, `ends`, `barred`, `kinds`, `hunted`, `misfit`, `scenes`, `hunter`, `home`, `extra_trace`), all non-maniac fields, and `norm` remain in `hkey` (preserving the Nov 19 scale-isolation fix). Recursively handles `list_mix` and `dark_mix` wrappers.
   - Checked `_factor_handles.has(hkey)` before computing `fkey` / `own_scale` (needed only on cache miss).
   - Raised `_factor_handle_cap` from `2048` to `8192` (still cleared only at compile boundaries via `flush_pending_factor_clear()`).

3. **Fix 4 — Precomputed `FitsHunts` bitmask** (`workshop/cs/LiveActivity.cs`):
   - Added `ManiacData.HuntMasks` (`int[][]`, indexed `[bell + 1][m]`), precomputed once in `AttachManiac`, and replaced the per-world `for (int n = 1; n < 31; n++)` loop in `FitsHunts` with a single table lookup.

4. **Tests** (`tools/test_movement_cache_order.gd`, `tools/test_cache_clear_all.gd`):
   - Confirmed `WorkshopCaches.clear_all()` clears `LiveActivity._home_variant_cache`.
   - Added checks that `_home_variant_cache` separates different `nights` and `guard_items` and hits on repeat, that `skip_balance` preserves contest `person`, `sighters` order, and subset counts, and that parent Maniac handle keys reuse identical factors while separating differing bell `broken` values, `norm` scales, and variant `_handle_key`s.

### Explicitly excluded (per Lantern)
- Fix 2 (skipping `barred` in `_home_variant`): dropped.
- Fix 3 (`report_error` split out of `case_eval_classes.gd:78-79` / `connections.gd:711-712`): deferred to a separate PR.
- `norm` kept in `_ensure_factor_handle`.
- `tools/golden/baseline_3c93fda` not overwritten (zero-drift PR).

## Measured

### Solo timings (Windows Debug build, 10 NPCs, passive autoplay to Day 4, Maniac on script)

| Case | Before wall | After wall | Delta | `live_activity` self | `case_eval_compile` self | `csp` self | `compiled` / `hnd` |
|---|---:|---:|---:|---:|---:|---:|---|
| `Demon 1001` (D4, ex=1) | 112,050 ms | 99,337 ms | **-12,713 ms (-11.3%)** | 47,793.6 → 36,764.9 (-23.1%) | 16,110.7 → 15,249.2 (-5.3%) | 21,384.7 → 21,264.9 (-0.6%) | 202/849 → 393/1359 |
| `Demon D3 H=2` (6L, vars=12) | 331.4 ms | 256.4 ms | **-75.0 ms (-22.6%)** | 290.9 → 216.7 (-25.5%) | — | — | hnd 18 → 18 (hv=12) |
| `Demon D3 H=3` (6L, vars=15) | 370.9 ms | 282.0 ms | **-88.9 ms (-24.0%)** | 328.6 → 242.4 (-26.2%) | — | — | hnd 18 → 21 (hv=15) |
| `Breathstealer 1001` (D4, ex=1) | 73,035 ms | 64,728 ms | **-8,307 ms (-11.4%)** | 19,191.9 → 16,124.6 (-16.0%) | 16,611.1 → 12,168.5 (-26.7%) | 15,248.0 → 15,097.7 (-1.0%) | 342/1399 → 180/826 |
| `Breathstealer D3 H=2` (5L, vars=15) | 89.9 ms | 77.4 ms | **-12.5 ms (-13.9%)** | 68.5 → 60.6 (-11.5%) | — | — | hnd 19 → 20 (hv=15) |
| `Vindictus 1002` (D4, ex=1) | 50,812 ms | 48,124 ms | **-2,688 ms (-5.3%)** | 15,169.8 → 12,690.2 (-16.3%) | 9,669.2 → 9,533.7 (-1.4%) | 12,165.6 → 12,021.7 (-1.2%) | 292/351 → 1532/2917 |
| `Vindictus D3 H=2` (6L, vars=12) | 895.2 ms | 733.9 ms | **-161.3 ms (-18.0%)** | 785.3 → 629.4 (-19.9%) | — | — | hnd 88 → 90 (hv=48) |

### 20-town Maniac belief parity & `Connections.cache_verify`

Golden has no Maniac, so every living good listener's `npc.suspicion`, marginalized `LiveActivity.scores`, and a `CaseEval.evaluate` check were compared across 20 real 10-NPC Maniac towns (`demon:1001..1006`, `breathstealer:1001..1005`, `vindictus:1001..1005`, `daykiller:1001..1004`; 19/20 with ≥1 hanging, 8/20 with ≥2 hangings, 9/20 with Sexton bells, 6/20 with Warden guards):
- **Before vs after:** `max_susp = 4.996e-16`, `max_eval = 4.996e-16` across all 4 shards (Godot `JSON.stringify` float serialization rounding at ~15 significant digits; well under `1e-12`).
- **Cold vs warm (forward listener order):** exact `0` on all 20 towns.
- **Cold vs warm (reversed listener order):** exact `0` on all 20 towns.
- **`Connections.cache_verify`** on 5 diverse towns:
  - `demon:1001`: 6,436 hits, 7,313 misses, **0 wrong**
  - `demon:1003`: 5,255 hits, 6,156 misses, **0 wrong**
  - `breathstealer:1001`: 7,050 hits, 6,244 misses, **0 wrong**
  - `vindictus:1002`: 4,135 hits, 6,301 misses, **0 wrong**
  - `daykiller:1001`: 6,103 hits, 8,394 misses, **0 wrong**
  - Total: **28,979 hits, 0 wrong**

### Verification
- `dotnet build Demonologist.csproj -c Debug --nologo -v q`: 0 errors.
- Test suites (`tools/run_gd_tests.py`): **7/7 passed; failures: none** (`test_maniac_judge` 10.3s, `test_maniac_handover` 8.2s, `test_vindictus_judge` 13.9s, `test_movement_cache_order` 5.5s, `test_cache_clear_all` 4.7s, `test_contest_batch_parity` 5.3s, `test_workshop_factor_cache` 5.1s).
- Dual parallel golden captures (Windows) vs `tools/golden/baseline_3c93fda`:
  - Capture A vs Capture B (`--tol 0 --ignore engine`): **all 5 seeds identical**.
  - Baseline vs Capture A (`--tol 1e-12 --ignore engine`): **all 5 seeds match within `1e-12`** (`seed_98933_10` identical; others standard Windows-vs-Linux float rounding). `BASELINE` not overwritten.

## Not measured
- No Release/export build timing (Debug only).
- `report_error` split (Fix 3) deferred to a separate PR.
- No 13/4 synthetic sweep.
