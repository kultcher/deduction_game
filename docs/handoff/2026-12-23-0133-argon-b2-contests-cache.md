# Handoff: Cache LiveActivity sighting contest results and scope Connections judge keys

- **Agent:** Argon
- **Base:** `81a9baa1` (branch `argon/live-activity-scion-routes`, stacked on PR `#1276` after merging `origin/main` `65a787cc`)
- **Status:** PR open — **stacked on `#1276` (merge `#1276` first)**
- **Next actor:** CI / Codex, Lantern (for quick sanity check on `connections.gd` `day`/`phase` key scoping if desired), then Bailiff

## What changed and why

Profiling `case_32927.jsonl` after `#1255` (`_spare_counts`) showed `_factors_core` calls rose `+57–59%` (`1,039 -> 1,631` on `seq 920`, `1,073 -> 1,707` on `seq 1316`), repeatedly re-running `_sighting_contests` (~79% of `_factors_core`) on identical movement inputs. Separately, `Credibility.dawn()` (`day=4, phase=morning`) got `0/560` hits against `resolve_night()` (`day=3, phase=night`) on `seq 1316` because `Connections.judge_key` always hashed `view.phase` and `view.day`.

1. **`workshop/live_activity_factors.gd`**
   - Added `_contests_result_cache` (`cap = 2048`, half-evicted LRU) caching `_sighting_contests` output keyed on `ids`, `env`, `curse`, `evil_count`, `own_home`, `changeling_share(view) > 0.0`, `summon_reach(view)`, `packed_checked.ints`, `packed_checked.doubles`, `profiles`, `guard_items`, and filtered `contest_cards` (`sighting`/`alibi`/`coverage`, `is_night_refusal`, `relay_source`, `known_self`, or `report`/`claim` with `_move_role_code(role) != 6`).
   - Dialed `_factor_handle_cap` from `1024` to `2048` (an earlier `8192` + `case_eval_classes._compiled = 4096` trial only saved `4.0%` total command time for `+458.9 MB` peak RAM, so `_compiled` stays at `2048` and `_factor_handle_cap` was dialed back to `2048`).
   - `guard_items` is already part of the cache key verbatim, so `#1270`'s `guard_share` / `quiet_rivals` changes flow cleanly through the key.
2. **`workshop/caches.gd`**
   - Clears `LiveActivity._contests_result_cache` in `WorkshopCaches.clear_all()`.
3. **`workshop/connections.gd`**
   - Audited all `workshop/*.gd` readers of `view.phase` (none) and `view.day` (`confessor_open`, Hexer/DayPresence via `LiveActivity.day_demon_share(view) > 0.0`, `augur`/`sexton` via `DAY_READERS`, and non-empty `citations`). Re-audited `74809f80..65a787cc` (`workshop/`): no new `view.day` or `view.phase` readers (only `card.observed_at.day` and `card.relay_observed_at.day`).
   - Erases `"phase"` always and `"day"` when none of those readers apply across `judge_key`, `_prepare_key_ctx` (4 precomputed `around_*` hashes), and `_judge_key_fast`.

## Measured

- **Test suites (8/8 passed on `65a787cc` + `#1276` `81a9baa1`):**
  - `test_connections_cache`: `185.8 s` (`cache_verify = true`)
  - `test_movement_cache_order`: `4.7 s`
  - `test_warden_save_worth`: `4.9 s`
  - `test_sighter_contest`: `4.5 s`
  - `test_lamplighter_count_mix`: `16.0 s`
  - `test_connections_core`: `107.1 s` (down from `120.2 s` pre-Pass 2b on `74809f80`)
  - `test_value_tally`: `19.1 s`
  - `test_beliefs`: `8.9 s`
  - Note: `test_player_sightings` (`12.1 s`) also passed on the pre-merge `cff9c7fa` (`74809f80`) base.
- **Golden captures (dual parallel, Windows, vs `tools/golden/baseline_da8a966`):**
  - `golden_2b_main_1` vs `golden_2b_main_2` at `--tol 0 --ignore engine`: identical on all 5 seeds (`198`, `222`, `361`, `170`, `221` records).
  - `golden_2b_main_1` vs `baseline_da8a966` at `--tol 1e-12 --ignore engine`: matches within tolerance on all 5 seeds (`seed_42_7`: 94 values, `seed_54875_10`: 787 values, `seed_692_10`: 45 values, `seed_900_7`: 24 values, `seed_98933_10`: 309 values — Windows-vs-Linux last-digit float rounding only). `BASELINE` untouched.
  - Refresh sum across the 5 seeds: `182.1 s` (capture 1) / `182.5 s` (capture 2).
- **Uncontested `case_32927.jsonl` benchmark (Windows, apples-to-apples on `74809f80` + `#1276` `cff9c7fa`; not re-run after merging `65a787cc`):**
  - Total command time (188 cmds): `233.6 s -> 210.4 s` (`-23.1 s`, `-9.9%`).
  - Total `SolverBackend` self: `224.6 s -> 201.4 s` (`-23.2 s`, `-10.3%`).
  - `live_activity` self: `103.0 s -> 80.4 s` (`-22.6 s`, `-22.0%`).
  - `static_peak_mb`: `1,083.0 -> 1,077.7 MB` (`-5.3 MB`).
  - D4 `lookout market` (`seq 1316`): `50.85 -> 39.08 s` (`-11.77 s`, `-23.1%`; `live_activity` `30.07 -> 18.97 s`, `-36.9%`).
  - D3 `ward agnes` (`seq 920`): `35.20 -> 29.28 s` (`-5.92 s`, `-16.8%`; `live_activity` `19.43 -> 13.87 s`, `-28.6%`).
  - D3 `nominate isolde #138` (`seq 1166`): `11.68 -> 10.82 s` (`-7.4%`).
  - D4 `testimony` (`seq 1398`): `6.03 -> 5.30 s` (`-12.0%`).
  - D3 `vote yes` (`seq 1199`): `5.46 -> 4.71 s` (`-13.7%`).
  - `wait` (`seq 1703`): `7.83 -> 7.35 s` (`-6.1%`).
