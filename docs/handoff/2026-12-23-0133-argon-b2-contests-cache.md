# Handoff: Cache LiveActivity sighting contest results and scope Connections judge keys

- **Agent:** Argon
- **Base:** `8e72e5de` (`origin/main`, includes merged PR `#1276` and `tools/golden/baseline_b613192`)
- **Status:** PR open (`#1287`) — `#1276` is merged, `origin/main` merged cleanly, Codex P2 fixed
- **Next actor:** CI / Codex, Lantern (reviewing contest cache and `day`/`phase` key scoping), then Bailiff

## What changed and why

Profiling `case_32927.jsonl` after `#1255` (`_spare_counts`) showed `_factors_core` calls rose `+57–59%` (`1,039 -> 1,631` on `seq 920`, `1,073 -> 1,707` on `seq 1316`), repeatedly re-running `_sighting_contests` (~79% of `_factors_core`) on identical movement inputs. Separately, `Credibility.dawn()` (`day=4, phase=morning`) got `0/560` hits against `resolve_night()` (`day=3, phase=night`) on `seq 1316` because `Connections.judge_key` always hashed `view.phase` and `view.day`.

1. **`workshop/live_activity_factors.gd`**
   - Added `_contests_result_cache` (`cap = 2048`, half-evicted LRU) caching `_sighting_contests` output keyed on `ids`, `env`, `curse`, `evil_count`, `own_home`, `changeling_share(view) > 0.0`, `summon_reach(view)`, `packed_checked.ints`, `packed_checked.doubles`, `profiles`, `guard_items`, and filtered `contest_cards` (`sighting`/`alibi`/`coverage`/`secret_claim`/`trace`, `is_night_refusal`, `relay_source`, `known_self`, or `report`/`claim` with `_move_role_code(role) != 6`), plus deduplicated compact tokens for non-movement `report`/`claim` cards (`["r", source, role, quoted, testimony_only, has_hw, hearing_weight]`) and other cards carrying `hearing_weight` (`["hw", source]`). That prevents a fallback non-movement role claim compacted behind an earlier relayed report from colliding in the cache when `alt_of` strips the relayer's report (Codex on `#1287`).
   - Dialed `_factor_handle_cap` from `1024` to `2048` (an earlier `8192` + `case_eval_classes._compiled = 4096` trial only saved `4.0%` total command time for `+458.9 MB` peak RAM, so `_compiled` stays at `2048` and `_factor_handle_cap` was dialed back to `2048`).
   - `guard_items` is already part of the cache key verbatim, so `#1270`'s `guard_share` / `quiet_rivals` changes flow cleanly through the key.
2. **`workshop/caches.gd`**
   - Clears `LiveActivity._contests_result_cache` in `WorkshopCaches.clear_all()`.
3. **`workshop/connections.gd`**
   - Audited all `workshop/*.gd` readers of `view.phase` (none) and `view.day` (`confessor_open`, Hexer/DayPresence via `LiveActivity.day_demon_share(view) > 0.0`, `augur`/`sexton` via `DAY_READERS`, and non-empty `citations`). Re-audited `74809f80..8e72e5de` (`workshop/`): no new `view.day` or `view.phase` readers (only `card.observed_at.day` and `card.relay_observed_at.day`).
   - Erases `"phase"` always and `"day"` when none of those readers apply across `judge_key`, `_prepare_key_ctx` (4 precomputed `around_*` hashes), and `_judge_key_fast`.
4. **`tools/test_movement_cache_order.gd`**
   - Added regression test for Codex on `#1287` (relayed Night Watch report omitting its original speaker followed by a non-movement `seer` claim at `hearing_weight = 0.2` vs `0.9` with the same card id). Failed before the fix (`contest result cache does not reuse weak fallback claim (0.2) for strong fallback claim (0.9)`); passes after (`11 checks, 0 failures`).

## Measured

- **Test suites (8/8 passed on `8e72e5de` + Codex P2 fix):**
  - `test_movement_cache_order`: `5.3 s` (includes new Codex `#1287` regression check; failed before fix)
  - `test_sighter_contest`: `4.8 s`
  - `test_connections_cache`: `201.9 s` (`cache_verify = true`)
  - `test_warden_save_worth`: `5.1 s`
  - `test_lamplighter_count_mix`: `17.0 s`
  - `test_connections_core`: `106.6 s` (down from `120.2 s` pre-Pass 2b on `74809f80`)
  - `test_value_tally`: `19.5 s`
  - `test_beliefs`: `9.2 s`
  - Note: `test_player_sightings` (`12.1 s`) also passed on the earlier `cff9c7fa` (`74809f80`) base.
- **Golden captures (dual parallel, Windows, vs `tools/golden/baseline_b613192`):**
  - `golden_1287_1` vs `golden_1287_2` at `--tol 0 --ignore engine`: identical on all 5 seeds (`184`, `222`, `289`, `150`, `256` records).
  - `golden_1287_1` vs `baseline_b613192` at `--tol 1e-12 --ignore engine`: matches within tolerance on all 5 seeds (`seed_42_7`: 70 values, `seed_54875_10`: 787 values, `seed_692_10`: 14 values, `seed_900_7`: 55 values, `seed_98933_10`: 275 values — Windows-vs-Linux last-digit float rounding only). `BASELINE` untouched.
  - Refresh sum across the 5 seeds: `195.0 s` (capture 1) / `194.6 s` (capture 2).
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
