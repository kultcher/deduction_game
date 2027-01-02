# Perf: exact `_list_mix` leaf reuse and `dark=1` contest balance skip

**Author:** Argon
**Base:** `396e32cb9` (`origin/main`), branch `argon/list-mix-leaf-reuse`
**Status:** PR open, ready for CI/Codex and Lantern review (pushed once)
**Next actor:** CI/Codex, Lantern (belief-model / `workshop/live_activity_factors.gd` review), then Bailiff (merge)

## Files touched

- `workshop/live_activity_factors.gd`
- `workshop/cs/LiveActivity.cs`
- `workshop/cs/SolverBridge.cs`
- `tools/test_list_mix_leaf_reuse.gd`
- `tools/test_list_mix_leaf_reuse.gd.uid`
- `docs/handoff/2027-01-02-0004-argon-list-mix-leaf-reuse.md`

Lantern confirmed no file overlap with Lantern's current good-townsfolk-lying work (does not touch `live_activity_factors.gd`, `live_activity_pack.gd`, or `LiveActivity.cs`).

## What changed and why

This is **PR 1** of the approved 4-PR series of exact (zero-drift) speedups for repeated Lamplighter `_list_mix` work:

1. **Exact `_list_mix` count-broken leaf reuse (`count_delta`):**
   - Copies `base_packed.ints` via `PackedInt32Array(base_ints)` before flipping `FlagDutyOnly` (`64`) and zeroing `count` (`[off + 17] = 0`) on newly broken Lamplighter reports, leaving cached/shared base arrays untouched.
   - Reuses `guards`.
   - Reuses `scene_tables` when no 2+-trace scene hits a flipped night (and `-1` is not in `flipped_nights`).
   - Reuses `monitor_tables` when no Monitor report hits a flipped night.
   - Runs a 1-person C# delta (`LiveProfilesForMask`, `LiveUnrequitedProfilesForMask`, `LiveScionSplitProfilesForMask`) when `forced_out` matches and (for `scion_splits`) no split scene hits a flipped night.
   - The new C# masked helpers hit the full `SolverContext` profile cache when present and never store partial masked arrays.
   - Preserves captured `packed_checked` on `_core_cache` hits when a sound leaf serves as `count_delta.base`.
2. **Guarded `dark=1` contest balance skip (Lantern's review guard):**
   - Skips balance `C` on `dark=1` contests only when `_all_leaves_have_contests(next)` is true (if the hidden-Demon branch has contests and the ordinary branch does not, `C` is still computed).
   - Separates `_core_cache` keys with an `"nb|"` prefix so `skip_balance=true` entries never leak to callers that need `C`.
3. **Maniac `_home_variants_batch` preservation (Lantern's review note):**
   - Always populates `shared_fm["_contest_plan"]` in `_sighting_contests_cs_batch` even when `skip_balance == true`, so Maniac home variants do not have to rebuild the plan.
4. **New test suite `tools/test_list_mix_leaf_reuse.gd` (53.6 s):**
   - Not added to `tools/ci_fast_suites.txt` (over ~15 s); CI runs added/changed test suites automatically.
   - Covers `_all_leaves_have_contests` guard, immutability of copied/reused `base_packed.ints`/`doubles`/`profiles`/`guards`/`scene_tables`/`monitor_tables`/`scion_splits`, exact bit-for-bit `_factors_cs` and belief parity (`leaf_reuse_enabled = true` vs `false`) on `seed 200002` (real Lamplighter + Vindictus + Scion + Monitor), same-night searched crime scene fallback, `seed 1002` (Night Watch list + Lamplighter), and `Connections.cache_verify` (`wrong == 0`).

*(Note: `leaf_reuse_enabled = true` is exposed on `live_activity_factors.gd` for parity testing.)*

## Measured

### Tests

12/12 covering test suites passed (`failures: none`):
- `test_list_mix_leaf_reuse` (53.6 s)
- `test_lamplighter_count_mix` (20.6 s)
- `test_liars_watch_list` (7.3 s)
- `test_nightwatch_judge` (18.7 s)
- `test_vindictus_judge` (24.3 s)
- `test_live_activity_night_slice_cache` (11.0 s)
- `test_live_activity_per_night_cache` (10.8 s)
- `test_connections_cache` (206.9 s)
- `test_workshop_factor_cache` (5.1 s)
- `test_movement_cache_order` (8.8 s)
- `test_beliefs` (10.8 s)
- `test_maniac_judge` (8.9 s)

### Golden

- Two parallel local Windows captures (`golden_pr1_a` vs `golden_pr1_b`) are identical at `--tol 0` across all 5 seeds (166, 232, 281, 183, 247 records).
- `golden_pr1_a` matches `tools/golden/baseline_0574e1b` (`BASELINE` in `.github/workflows/ci.yml` on `396e32cb9`) within `--tol 1e-12` (expected Windows float rounding). `baseline_0574e1b` was not overwritten so Linux CI verifies `--tol 0`.

### Before vs after solo benchmarks (base `396e32cb9`)

All 4 towns produced 100% identical outcomes, step counts, day digests, and final full-precision belief digests:

| Town | Digest | Total (before -> after) | `pack_inputs` | `live_activity` | Notes |
|---|---|---:|---:|---:|---|
| `200088` New Sinners (Vindictus + evil Lamplighter bluff, day 6, 81 steps, evil) | `0cfeff774ac7ce16` | `73.14s -> 73.91s` (+0.77s) | `7.91s -> 7.21s` (-8.8%) | `10.74s -> 10.25s` (-4.6%) | `scion_splits` calls `1,893 -> 815` (-56.9%); slowest step `7.52s -> 7.23s`; untouched stages +1.69s drift |
| `200002` New Sinners (real good Lamplighter + Vindictus + Scion, day 6, 83 steps, evil) | `a3e0bb6b000cb0b5` | `75.79s -> 79.42s` (+3.63s) | `6.85s -> 7.14s` | `5.63s -> 5.72s` | `scion_splits` `981 -> 981` (few count mixes triggered); untouched stages +3.63s drift |
| `1002` default (real Lamplighter + real Night Watch + Scion, day 7, 103 steps, evil) | `61af2d79fcc4659a` | `85.61s -> 86.30s` (+0.69s) | `8.20s -> 7.85s` (-4.3%) | `8.64s -> 8.52s` | `scion_splits` calls `653 -> 483` (-26.0%); untouched stages +0.69s drift |
| `200088` New Sinners Maniac (real Maniac + real good Lamplighter + Vindictus, day 6, 70 steps, evil) | `7592265ad6167e36` | `200.81s -> 187.30s` (**-13.51s / -6.7%**) | `29.88s -> 18.61s` (**-11.27s / -37.7%**) | `91.16s -> 86.42s` (**-4.74s / -5.2%**) | slowest step `22.32s -> 20.33s` (-1.99s); ~-15.8s (-7.9%) normalized for +2.24s untouched-stage drift |

Notes on benchmark conditions:
- `origin/main` at `396e32cb9` plays `200088` New Sinners as a much shorter game (73 s, 81 steps) than it did on `fa7caad17` (234 s, 74 steps).
- Between-run thermal/clock drift on untouched stages (`channel_sum_product`, `case_eval_compile`, `outer_prep`, `world_domain`) was ~2-3% (+0.69s to +3.63s).
- Not measured: Linux CI wall-clock timing (CI will confirm `--tol 0` golden).

## Next

Holding on PR 2 until PR 1 merges (one PR open at a time).
