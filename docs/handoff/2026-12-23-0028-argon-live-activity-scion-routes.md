# Handoff: Cache LiveActivity sighting contests, Scion splits, and single-pass route roles

- **Agent:** Argon
- **Base:** `74809f80` (branch `argon/live-activity-scion-routes`, includes merged PR #1264 `73399ce7`)
- **Status:** PR open
- **Next actor:** CI / Codex, then Bailiff (zero gameplay/belief drift — `--tol 0` deterministic and identical value-diff counts to #1264 vs `baseline_fb68b30` on Windows; includes Lantern's two follow-ups from #1264)

## What changed and why

Based on the `case_32927.jsonl` Day 4 dawn (`seq 1316`) diagnostic showing `_sighting_contests` was **78.8% (`25.71 s`)** of `_factors_core` (`_contest_prof_cache` `cap = 512` had a 73% miss rate with 14,239 misses in one dawn), `route_cache` (`cap = 1024`) evicted 4x per dawn with `route_key_us` (`3.02 s`) nearly 2x `route_cs_us` (`1.71 s`), and `_scion_succession_splits_cs` (`2.43 s`) had 77–83% duplicate `pre`/`post` sides:

1. **`workshop/live_activity_factors.gd`**
   - Raised `_contest_prof_cache` cap from `512` to `8192`, precomputed `env_key` and per-card digests once per `_sighting_contests` call (with ambiguity guard if two cards share an id with different contents), and kept `alt_raw` cached even when `guard_items` is non-empty.
   - Preserved all of #1252's `disproved_vouches` logic (`private`, `disproved`, `outsider_profiles`, `minus_cache`, `told_cache`, `_with_forced`) and #1255's `_spare_counts` logic.
   - Added bounded `_scion_side_cache` (`cap = 2048`) in `_scion_succession_splits_cs` caching `{profiles, scenes, guard_alt}` per side keyed on `[sc_env_key, side_sigs, ta_key, haunts_key, guard_items]`.
   - Moved `_log_good_of`'s doc comment back above `_log_good_of` (Lantern follow-up #2 on #1264).
2. **`workshop/caches.gd`**
   - Clears `LiveActivity._scion_side_cache` in `WorkshopCaches.clear_all()`.
3. **`workshop/live_activity_pack.gd`**
   - Added single-pass `_all_move_role_codes` (1 scan of `cards` instead of `n`), removed redundant `.map` allocations in `_routes_dispatch`, and raised `route_cache` cap from `1024` to `4096`.
   - Preserved `FlagRoleIsNightWalk` (bit 9) on the compacted `MoveRoleOther` card (Lantern follow-up #1 on #1264).
4. **`workshop/live_activity.gd`**
   - Raised `LiveActivity.cache` cap from `512` to `1024` (keeps `cards.map(id)` key intact).

## Measured

- **Build:** `dotnet build Demonologist.csproj -c Debug --nologo -v q` — `0` errors (`28` pre-existing warnings).
- **Test suites (8/8 passed on `74809f80`):**
  - `test_movement_cache_order`: `6.0 s`
  - `test_lamplighter_count_mix`: `17.1 s`
  - `test_sighter_contest`: `4.6 s`
  - `test_connections_cache`: `198.3 s`
  - `test_connections_core`: `119.9 s`
  - `test_value_tally`: `20.0 s`
  - `test_beliefs`: `9.5 s`
  - `test_player_sightings`: `12.7 s`
- **Golden captures (dual parallel, Windows, vs `tools/golden/baseline_fb68b30`):**
  - `s1` vs `s2` at `--tol 0`: identical on all 5 seeds.
  - `s1` vs `baseline_fb68b30` at `--tol 1e-12`: matches on all 5 seeds (`seed_42_7`: 94 values, `seed_54875_10`: 787 values, `seed_692_10`: 371 values, `seed_900_7`: 24 values, `seed_98933_10`: 320 values — exact same counts as #1264). `BASELINE` untouched.
- **Uncontested `case_32927.jsonl` benchmark (Windows, measured on `385abbbe` base before rebasing onto #1252/#1264):**
  - Total `SolverBackend` self time: `313.1 s -> 278.4 s` (`-34.7 s`, `-11.1%`).
  - Total command time (188 cmds): `323.8 s -> 291.2 s` (`-32.6 s`, `-10.1%`).
  - `live_activity` self: `133.1 s -> 99.2 s` (`-33.9 s`, `-25.5%`).
  - `pack_inputs` self: `33.2 s -> 27.4 s` (`-5.8 s`, `-17.4%`).
  - `LiveActivity.scion_split_profiles` pack: `8.90 s -> 4.46 s` (`-49.9%`).
  - `LiveActivity.routes` pack: `9.47 s -> 7.59 s` (`-19.8%`, `18,844 -> 15,148` calls).
  - `reason_attribution` incl: `48.6 s -> 41.7 s` (`-14.2%`).
  - `static_peak_mb`: `1,229.8 MB -> 1,299.5 MB` (`+69.7 MB`).
  - Worst commands: D4 `lookout market` `44.4 -> 38.2 s` (`-14.0%`), D5 `lookout market` `42.3 -> 36.8 s` (`-13.0%`), D3 `ward agnes` `28.7 -> 26.2 s` (`-8.7%`), D4 `vote yes` `11.0 -> 8.5 s` (`-22.2%`), D5 `testimony` (Isolde lie) `6.3 -> 5.0 s` (`-20.0%`).
