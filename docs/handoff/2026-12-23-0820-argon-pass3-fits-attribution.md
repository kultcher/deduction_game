# Handoff: Pass 3 — RoleConstraints packing/cache cap, lazy ReasonAttribution, drop_card_posterior reuse

- **Agent:** Argon
- **Base:** `172f84b8` (`origin/main`, branch `argon/pass3-fits-attribution`)
- **Status:** PR open (zero gameplay/belief drift)
- **Next actor:** CI, Lantern (optional sanity check on `_drop_card_fixed_core` unchanged `proved`/`seed` reuse), then Bailiff

## What changed and why

Targeted the three clean exact-reuse opportunities identified in the Pass 3 diagnostic on `seed 54875` and `seed 692`:

1. **`workshop/role_constraints.gd`**
   - Raised `RoleConstraints.cache` cap from `512` to `2048` in `_get_cache_entry` so 10-NPC dawns stop wiping `RoleConstraintMemos` mid-game (`rc.cache` ended at `304 -> 1,387` on `54875`, `163 -> 870` on `692`).
   - Passed precomputed `entry.marked_mask` and `entry.mediums` from `_fits_weights_dispatch` through `_eval_cs_weights` to `_pack_eval_inputs` (skips redundant scans of `cards`).
   - Switched `omen_mask` checks in `_pack_eval_inputs` to `id_idx` lookups guarded by `has("omen_claimants")` instead of calling `ids.find()` twice per card.
2. **`workshop/reason_attribution.gd` & `workshop/reason_attribution_loo.gd`**
   - Made full-LOO baselines (`errs`, `fits_full`, `like_full`, `move_full`, `test_full`) lazy inside `_loo_post`, and made `single_report_pre` lazy (memoised on demand only for reports actually referenced by an active suspect in `suspect_ids`, reading the matching card from `attended_map[cid]`).
   - Diagnostic note: `_loo_post` actually fired `0.0 ms` on both `54875` and `692`; `loo_conn` (`Connections.drop_card_posterior`) dominates `reason_attribution` (`9.9 s` / `5.1 s`).
3. **`workshop/connections.gd`**
   - Inside `_drop_card_fixed_core`, when `not verify_fresh` and `first_wo == core_res.get("firsthand", [])`, copy `core_res.proved` instead of recomputing `lean(run, first_wo)`.
   - When `not verify_fresh`, `seeds_wo == core_res.get("seed", [])`, and every seed item matches via `same_item`, skip recomputing `set_value(run, seed_set_wo.ids, seed_set_wo.ctx)` (known non-impossible since `full_result.core.impossible == false` was checked at entry).

## Measured

- **Uncontested Pass 3 diagnostic (`10 NPCs`, passive, day limit `4`, Windows, before `172f84b8` -> after):**

| Metric | `seed 54875` before -> after | `seed 692` before -> after |
|---|---|---|
| Total wall | `60,407 -> 59,555 ms` (`-1.4%`) | `60,983 -> 60,283 ms` (`-1.1%`) |
| `RoleConstraints.fits_weights` pack | `1,971.0 -> 1,671.6 ms` (`-15.2%`; `8,512 -> 8,060` calls) | `858.3 -> 700.6 ms` (`-18.4%`; `6,107 -> 5,790` calls) |
| `reason_attribution` incl | `13,071.5 -> 12,430.8 ms` (`-4.9%`) | `8,156.6 -> 7,736.6 ms` (`-5.1%`) |
| `reason_attribution` self | `2,012.0 -> 1,780.1 ms` (`-11.5%`) | `1,487.5 -> 1,333.0 ms` (`-10.4%`) |
| `world_domain` self | `12,016.8 -> 11,652.2 ms` (`-3.0%`) | `5,197.4 -> 4,942.4 ms` (`-4.9%`) |
| `pack_inputs` self | `6,315.5 -> 6,018.5 ms` (`-4.7%`) | `5,781.2 -> 5,611.1 ms` (`-2.9%`) |

- **`reason_attribution` sub-breakdown (measured on `54875` / `692` with temp instrumentation, removed before commit):**
  - `54875` (`12,531.0 ms` incl): `compile=933.2 ms`, `single=1,368.3 ms`, `loo_mov=30.3 ms`, **`loo_conn=9,897.8 ms` (`79.0%`)**, `loo_post=0.0 ms`.
  - `692` (`7,650.4 ms` incl): `compile=1,313.4 ms`, `single=1,001.8 ms`, `loo_mov=18.4 ms`, **`loo_conn=5,124.1 ms` (`67.0%`)**, `loo_post=0.0 ms`.
- **Golden captures (dual parallel, Windows, vs `tools/golden/baseline_abe687d`):**
  - Capture 1 vs Capture 2 at `--tol 0 --ignore engine`: identical on all 5 seeds (`184`, `222`, `305`, `150`, `254` records).
  - Capture 1 vs `baseline_abe687d` at `--tol 1e-12 --ignore engine`: matches on all 5 seeds (`seed_42_7`: 70 values, `seed_54875_10`: 787 values, `seed_692_10`: **identical**, `seed_900_7`: 55 values, `seed_98933_10`: 281 values — Windows-vs-Linux last-digit float rounding only). `BASELINE` untouched.
  - Refresh sum: `196.9 s` / `196.5 s`.
- **Test suites (7/8 passed; 1 pre-existing failure on `origin/main`):**
  - `test_connections_cache`: PASS (`198.6 s`, `cache_verify = true` — cross-checks `drop_card_posterior` to `1e-12`)
  - `test_connections_core`: PASS (`108.7 s`)
  - `test_movement_cache_order`: PASS (`4.7 s`)
  - `test_sighter_contest`: PASS (`4.3 s`)
  - `test_lamplighter_count_mix`: PASS (`15.7 s`)
  - `test_sexton_silence`: PASS (`4.4 s`)
  - `test_beliefs`: PASS (`8.6 s`)
  - `test_value_tally`: FAIL (`11 checks, 1 failures`: `FAIL: two living good souls to work with`). Confirmed identical failure on clean `origin/main` (`172f84b8`) in `argon-credibility-reuse` (`rapport -0.4920, credibility +0.0708, NPC trust -2.6908`, `11 checks, 1 failures`).

## Proposed for the backlog

- **Fix pre-existing `test_value_tally` fixture failure (`FAIL: two living good souls to work with`):** reproduces identically on `origin/main` `172f84b8` (`11 checks, 1 failures`; all tally checks pass). Tag: `tests`, suggested owner: Beadle / Steward.

## Takeaways for next pass

Exact GDScript caching/reuse is hitting diminishing returns (~1–2% per pass). The remaining large exact wins are structural: **M2 burden marginalization** (burdens more than double total solver cost; see PR `#1317`) and **C# batching of `_sighting_contests`**.
