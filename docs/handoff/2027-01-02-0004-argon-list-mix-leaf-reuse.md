# Perf: exact `_list_mix` leaf reuse and `dark=1` contest balance skip

**Author:** Argon
**Base:** `396e32cb9` (`origin/main`), branch `argon/list-mix-leaf-reuse`
**Status:** Review follow-up pushed once (Codex + Lantern items resolved; keeping both Part A and Part B)
**Next actor:** CI/Codex, Lantern, then Bailiff (merge)

## Files touched

- `workshop/live_activity_factors.gd`
- `workshop/cs/LiveActivity.cs`
- `workshop/cs/SolverBridge.cs`
- `tools/test_list_mix_leaf_reuse.gd`
- `tools/test_list_mix_leaf_reuse.gd.uid`
- `docs/handoff/2027-01-02-0004-argon-list-mix-leaf-reuse.md`

Lantern confirmed no file overlap with Lantern's current good-townsfolk-lying work.

## What changed and why

This is **PR 1** of the exact (zero-drift) speedups for repeated Lamplighter `_list_mix` work:

1. **Exact `_list_mix` count-broken leaf reuse (`count_delta` — Part A):**
   - Copies `base_packed.ints` via `PackedInt32Array(base_ints)` before flipping `FlagDutyOnly` (`64`) and zeroing `count` (`[off + 17] = 0`) on newly broken Lamplighter reports, leaving cached/shared base arrays untouched.
   - Reuses `guards`, `scene_tables` (when no 2+-trace scene hits a flipped night and `-1` is not in `flipped_nights`), and `monitor_tables` (when no Monitor report hits a flipped night).
   - Runs a 1-person C# delta (`LiveProfilesForMask`, `LiveUnrequitedProfilesForMask`, `LiveScionSplitProfilesForMask`) when `forced_out` matches and (for `scion_splits`) no split scene hits a flipped night.
   - Preserves captured `packed_checked` on `_core_cache` hits when a sound leaf serves as `count_delta.base`.
2. **Guarded `dark=1` contest balance skip (Part B):**
   - Skips balance `C` on `dark=1` contests only when `_all_leaves_have_contests(next)` is true.
   - Separates `_core_cache` keys with an `"nb|"` prefix so `skip_balance=true` entries never leak to callers that need `C`.
   - Always populates `shared_fm["_contest_plan"]` in `_sighting_contests_cs_batch` even when `skip_balance == true`, so Maniac `_home_variants_batch` reuses it.
3. **Review follow-up fixes (one push):**
   - **Codex (`tools/test_list_mix_leaf_reuse.gd`):** replaced hard-coded seeds `200002` and `1002` with bounded setup-only `FixtureSeeds.search_deal(...)` searches (`count = 120`) and loud failing assertions if any required cast is missing.
   - **Lantern #1 (`workshop/cs/LiveActivity.cs`):** extracted `HasDynamicOutRate` and `BuildScionSideBuf` helpers shared by both `ComputeScionSplitsBatch` and `ComputeScionSplitProfilesForMask` (no duplicated side-card selection logic).
   - **Lantern #2 (`tools/test_list_mix_leaf_reuse.gd`):** added a Maniac + Vindictus + real good Lamplighter town (found via `FixtureSeeds.search_deal`) with 3 Lamplighter counts and two dark nights, checking `Connections.cache_verify`, belief parity, and bit-for-bit `_factors_cs` parity.
   - **Lantern #3 (`workshop/live_activity_factors.gd`):** documented in `_but_the_demon` that with two possible dark nights and a Maniac, an earlier `dark=1` `skip_balance` pass can leave `c = 1.0` in old `alt.maniac.variants` entries that `mz.hunter` no longer points to after being overwritten from `usual`; nothing scores them.

## Measured

### Tests (after review follow-up commit)

12/12 covering test suites passed (`failures: none`):
- `test_list_mix_leaf_reuse` (71.0 s)
- `test_lamplighter_count_mix` (21.3 s)
- `test_liars_watch_list` (7.5 s)
- `test_nightwatch_judge` (17.7 s)
- `test_vindictus_judge` (23.5 s)
- `test_maniac_judge` (8.5 s)
- `test_maniac_handover` (9.0 s)
- `test_live_activity_night_slice_cache` (11.3 s)
- `test_live_activity_per_night_cache` (11.3 s)
- `test_workshop_factor_cache` (4.9 s)
- `test_movement_cache_order` (8.6 s)
- `test_beliefs` (10.3 s)

### Golden (after review follow-up commit)

- Two parallel local Windows captures (`golden_pr1r_a` vs `golden_pr1r_b`) are identical at `--tol 0` across all 5 seeds (166, 232, 281, 183, 247 records).
- `golden_pr1r_a` matches `tools/golden/baseline_0574e1b` (`BASELINE` in `.github/workflows/ci.yml` on `396e32cb9`) within `--tol 1e-12` (expected Windows float rounding). `baseline_0574e1b` was not overwritten so Linux CI verifies `--tol 0`.

### 3x alternating Before (`396e32cb9`) vs After (`a79c6ebfa`) medians

24 sequential runs (1 Godot process at a time, alternating B/A). Belief digests matched 100% across every run of every town:

| Town (digest) | Total med (B -> A) | `pack_inputs` med | `live_activity` med | Untouched drift | Target (`pack+LA`) |
|---|---|---:|---:|---:|---:|
| `200088` New Sinners (`0cfeff774ac7ce16`) | `75.74s -> 74.66s` (-1.4%) | `8.12s -> 7.22s` (-11.1%) | `10.96s -> 10.30s` (-6.0%) | +0.83s | -1.56s (-2.1%) |
| `200002` New Sinners (`a3e0bb6b000cb0b5`) | `80.03s -> 78.82s` (-1.5%) | `7.22s -> 7.10s` (-1.7%) | `5.86s -> 5.70s` (-2.7%) | -0.56s | -0.28s (-0.3%) |
| `1002` default (`61af2d79fcc4659a`) | `89.97s -> 84.66s` (-5.9%) | `8.62s -> 7.64s` (-11.4%) | `9.00s -> 8.38s` (-6.9%) | -3.09s | -1.60s (-1.8%) |
| `200088` Maniac (`7592265ad6167e36`) | **`206.58s -> 185.73s` (-10.1%)** | **`30.76s -> 18.49s` (-39.9%)** | **`94.28s -> 85.79s` (-9.0%)** | -0.16s | **-20.76s (-10.0%)** |

- `200088` Maniac slowest step median: `23.53s -> 20.50s` (**-3.03s / -12.9%**).
- `LiveActivity.factors_profiles` pack median: `15.22s -> 3.53s` (-76.8%) on `200088` Maniac, `1.56s -> 0.63s` (-59.6%) on `200088` New Sinners, `1.33s -> 0.79s` (-40.6%) on `1002`.

### Part A (leaf reuse) vs Part B (balance skip) ablation (`200088` Maniac, 2 passes, digest `7592265ad6167e36`)

| Config | Pass 1 / Pass 2 (s) | Mean (s) | Raw delta | Untouched delta | Normalized delta | Share |
|---|---|---:|---:|---:|---:|---:|
| `NONE (0/0)` | `215.53 / 213.54` | `214.54` | — | — | — | — |
| **Part A (`count_delta` leaf reuse)** | `196.25 / 201.88` | `199.07` | `-15.47s` | `+1.23s` | **`-16.7s (-7.8%)`** | **~75%** |
| **Part B (`dark=1` `skip_balance`)** | `205.01 / 211.25` | `208.13` | `-6.41s` | `-1.25s` | **`-5.2s (-2.4%)`** | **~25%** |
| `FULL (1/1)` | `190.69 / 194.46` | `192.58` | `-21.96s` | `+0.30s` | **`-22.3s (-10.4%)`** | 100% |

Both parts stay: leaf reuse produces ~75% of the Maniac gain (`factors_profiles` pack `15.55s -> 3.69s` = `-11.86s`, plus `-4.67s` inside `live_activity`), and the `dark=1` balance skip produces the remaining ~25% (`-5.2s` normalized) with minimal code.

## Test fix (Claude-Lantern, asked by Michael through Seneschal)

- **Codex's finding:** the Monitor's reading now goes to a real Monitor, found by the setup search.
- **Neither town had weighed a dark night.** The test read the player's board, which doesn't carry the script, so no Demon was ever taken to hide one, and no Maniac was thought of. The board now
  gets the script, each town gets a sighting told by someone evil, and the test checks that the dark nights, a contest and a count are really there: one dark night in the first town, two in the Maniac's.
- **With that, reuse on and off still agree** in everything that's scored. The comparison leaves out cache keys and the old Maniac variants nothing points to.
- **Comments only, in `LiveActivity.cs`:** the summary of `ComputeScionSplitsBatch` is back on it. No game code changed.
- `test_list_mix_leaf_reuse`: 27 checks pass. Nothing else was rerun for this.

## Follow-up notes (not in this PR)

- Holding PRs 2+ until #1803 merges.
- Lantern's lead on dropping unreachable old `alt.maniac.variants` in `_but_the_demon` (plus the earlier `_home_variants_batch` reuse across `count_delta` leaves and PR 2's `_log_good_of` + wrapper `_handle_key`) are noted for the next PR.
