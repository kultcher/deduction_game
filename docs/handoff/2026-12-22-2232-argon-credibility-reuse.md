# Handoff: Scope Connections judge keys and cache/compact LiveActivity packing

- **Agent:** Argon
- **Base:** `3b3072d51b934ca3536bad53809bf37cd173372c` (branch `argon/credibility-reuse`)
- **Status:** PR open (updated after merging `origin/main` `a8bf2917` and fixing Codex review finding #2)
- **Next actor:** CI / Codex, Lantern (review), then Bailiff (zero gameplay/belief drift vs `baseline_fb68b30`; regression test added for compacted claims + Medium relays)

## What changed and why

1. **`workshop/connections.gd`** (`+35/-3`)
   - Erased `withheld` and `spared` from the judge cache key (never read by `CaseEval`) and scoped `reading_route` / `reading_source_doubt` to judged cards in `judge_key`, `_prepare_key_ctx`, and `_judge_key_fast`.
   - Eliminates spurious judge cache misses whenever refusals, spared kill nights, or unrelated cards' route/source doubts change.
2. **`workshop/live_activity_pack.gd`** (`+122/-31`)
   - `_routes_dispatch` keys `person_roles` on `_move_role_code(role_of(...))` ints instead of role name strings.
   - `_pack_activity_cards` compacts away `kind_code == 0` cards without relay and deduplicates/canonicalizes `MoveRoleOther` (`move_rc == 6`) claims/reports while preserving `RoleOf`, `RoleHearing`, and `hasSourceHw` parity (via `src_emitted_hw` marker slots).
   - Preserves role-token parity between compacted and relayed `MoveRoleOther` cards (both use `"_other"` when matching the speaker's first `MoveRoleOther` role, and relayed `MoveRoleOther` cards record `other_slot_by_src` so later compacted claims merge into them; Codex on #1264).
   - Preserves `LiveActivity.cache` contract (`input.append(cards.map(id))` kept intact per Lantern, Dec 20; `test_movement_cache_order.gd`).
3. **`workshop/live_activity_factors.gd`** (`+14/-6`)
   - Per-call `log_memo` inside `_list_mix` for `_log_good_of` to avoid recomputing identical card subsets across mixed Night Watch / Lamplighter branches.
4. **`workshop/cs/SolverContext.cs` (`+114/-0`) & `workshop/cs/SolverBridge.cs` (`+15/-4`)**
   - Added bounded `LiveAllProfiles` cache (`cap = 4096`) in `SolverContext` with cloned input keys, cleared in `SolverContext.Clear()`.

## Measured

- **Update after merging `origin/main` (`a8bf2917`, includes #1255) & Codex review fix:**
  - Conflict resolved in `workshop/live_activity_factors.gd` (kept #1255's `_spare_counts` / `broken_cards` logic and passed `log_memo` through `_list_mix`).
  - Fixed Codex #2 (`5024915645`) in `workshop/live_activity_pack.gd`; confirmed Codex #1 (`5024915632`) is a false positive (default `1.0` weight is already merged outside `if has_hw:`).
  - Added regression tests in `tools/test_movement_cache_order.gd` covering weak claim → stronger relay (`0.4` / `0.8`), relay → public claim (`0.4` / `1.0`), and weighted report → unweighted public claim (`0.4` / `1.0`), including with the Seer dead before the relay.
  - `dotnet build Demonologist.csproj -c Debug --nologo -v q`: `0` errors (`28` pre-existing warnings).
  - Test suites (7/7 passed): `test_movement_cache_order` (`6.7 s`), `test_lamplighter_count_mix` (`16.2 s`), `test_connections_cache` (`196.6 s`), `test_connections_core` (`133.5 s`), `test_value_tally` (`22.2 s`), `test_beliefs` (`9.3 s`), `test_player_sightings` (`13.0 s`).
  - Dual parallel Windows golden captures vs new baseline `tools/golden/baseline_fb68b30`: `s1` vs `s2` identical at `--tol 0` on all 5 seeds; `s1` matches `baseline_fb68b30` within `1e-12` on all 5 seeds (`BASELINE` untouched; `seed_42_7`: 94 values, `seed_54875_10`: 787 values, `seed_692_10`: 371 values, `seed_900_7`: 24 values, `seed_98933_10`: 320 values).
- **Initial measurements (pre-merge, `3b3072d5` base):**
- **Build:** `dotnet build Demonologist.csproj -c Debug --nologo -v q` — `0` errors (`27` pre-existing warnings).
- **Test suites (6/6 passed):**
  - `test_movement_cache_order`: `5.0 s`
  - `test_connections_cache`: `182.1 s` (down from `203.4 s`)
  - `test_connections_core`: `123.4 s` (down from `144.8 s`)
  - `test_value_tally`: `34.3 s` (down from `39.1 s`)
  - `test_beliefs`: `8.6 s`
  - `test_player_sightings`: `11.1 s`
- **Golden captures (dual parallel, Windows):**
  - `--tol 0` identical to each other and `--tol 0` identical to pre-`LiveActivity` Windows capture (`0` ULP drift).
  - All 5 seeds match `tools/golden/baseline_c320107` within `1e-12` (CI baseline untouched).
  - Total capture sum: `221.0 s -> 185.9 s` (`-15.9%`; `seed 54875` `-20.7%`).
- **Uncontested benchmarks (`3b3072d5` base):**
  - `seed 54875` active: `total_cmd_ms` `150,563.1 -> 131,458.7 ms` (`-19.1 s`, `-12.7%`), `max_cmd_ms` `20.8 -> 19.0 s`, `over_5s` `11 -> 9`, wall `5m10s -> 4m36s`, `rng = 6108400208568231292` bit-for-bit identical, `static_peak_mb = 1,434.5 MB`.
  - `seed 1005` active Day 2->3 dawn: `connections_kept` `0 -> 378 / 1,430`, `live_activity` excl `6,635.9 -> 5,227.4 ms` (`-21.2%`), `pack_inputs` `1,760.1 -> 1,554.2 ms` (`-11.7%`), `case_eval_compile` incl `10,278.3 -> 8,633.8 ms` (`-16.0%`).

## Overlapping files / follow-up

- Next pass (`argon/live-activity-scion-routes`) will branch on top of this PR to address `LiveActivity.scion_split_profiles` and `route_cache` packing/caching observed on `case_32927`.
- Not changed: `tools/golden/baseline_c320107` (zero-drift PR).
