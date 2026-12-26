# Cache `_list_mix` leaves and `_log_good_of` with movement-filtered keys

- **Agent:** Argon
- **Base:** `29bbef39` (`origin/main`, `BASELINE = tools/golden/baseline_e9eb905`) on branch `argon/list-mix-cache`
- **Status:** Ready for re-review after merging `origin/main` (including `#1405`, `#1406`, `#1408`, `#1411`) and applying Lantern's two findings; 11/11 targeted suites passed; zero drift at `--tol 1e-12` on Windows against `tools/golden/baseline_cae4b23` (`--tol 0` self-diff identical across dual runs)
- **Next actor:** CI / Codex → **Lantern** (re-check `#1388` fixes) → **Bailiff** (merge when green on Linux CI at `--tol 0`)

## Update (post-merge with `origin/main`, Lantern's review on `#1388`)

- Merged `origin/main` (`#1405` `faces_after`, `#1406` `passers_of` / `packed_passers`, `#1408` `wakeman`, `#1411` Vindictus `_dark_mix` / `_dark_tellers` / `_plain_profiles` / `demon_pool`) and rebuilt C# cleanly.
- **Finding 1 (`scion_splits` night key):** in `_build_mix_ctx`, when `timeline.executions` is non-empty and `"scion"` is possible (`script_minions` empty or includes `"scion"`), appended `int(c.get("night", -1))` to `core_sigs`'s `["r", ...]` and `["hw", ...]` tokens (`lg_sigs` unchanged — Lantern verified 0 `_log_good_cache` mismatches across 11 games).
- **Finding 2 (`faces_after` + `demon_pool`):** added `float(view.get("faces_after", 0.0))` beside `faces_end` and `view.get("demon_pool", [])` beside `script_demons` in `core_env_key`.
- **`_dark_mix` integration:** `_dark_mix` leaves pass `use_core_cache = true` so `_dark_mix` trees reuse `_core_cache` while pure non-Vindictus `k == 0` calls still bypass it. Kept `_plain_profiles` from `#1411` and wrapped `_log_good_of` around it with `_log_good_cache`.
- **`tools/test_movement_cache_order.gd`:** added check #7 (Seer reading nights on either side of a Scion hanging miss `_core_cache`) and check #8 (`view.faces_after` change with `faces_end` set misses `_core_cache`).
- **Verification after merge:**
  - **11/11 targeted suites passed (`1m35s`):** `test_movement_cache_order` (`5.0s`), `test_cache_clear_all` (`4.9s`), `test_contest_batch_parity` (`5.1s`), `test_doubted_batch_parity` (`5.1s`), `test_beliefs` (`10.1s`), `test_workshop_factor_cache` (`5.0s`), `test_own_face_judge` (`5.6s`), `test_vindictus_judge` (`14.5s`), `test_wakeman_judge` (`13.1s`), `test_face_switch_cache` (`5.1s`), `test_second_hand_readings` (`19.7s`).
  - **Golden dual parallel captures (Windows vs `tools/golden/baseline_cae4b23`):** `--tol 0 --ignore engine` self-diff **identical** on all 5 seeds (`42`: 173, `54875`: 307, `692`: 389, `900`: 178, `98933`: 232); `--tol 1e-12 --ignore engine` vs `baseline_cae4b23` **matches within tolerance** on all 5 seeds (`BASELINE` untouched).
  - **Not re-measured:** hit-rate delta from adding `night` to `core_sigs` `r`/`hw` tokens when a Scion hanging is possible.

## What changed and why

In games with Night Watch lists or Lamplighter counts (`k >= 1` in `LiveActivity._list_mix`), `_factors_cs` rebuilds full `_factors_core` leaves (`2^k` per call) and `_log_good_of` normalizers across calls that frequently differ only in non-movement cards (`context`, `report:seer`, `report:dowser`, `location`, `evening`, etc.).

- **`workshop/live_activity_factors.gd`:**
  - Added `_core_cache` (cap `2048`, LRU eviction via `SolverBackend.evict_half`) and `_log_good_cache` (cap `4096`, LRU eviction).
  - Precomputes a per-`_factors_cs` `mix_ctx` (`_build_mix_ctx`) when `k >= 1` (`all_lists` non-empty); `k == 0` bypasses `_core_cache` directly since `LiveActivity.cache` already covers it.
  - `_build_mix_ctx` hashes the environment keys, `priv_mask` (listener-private `known_self` and `known_false` sightings), and per-card signatures once per `_factors_cs` call, and memoizes `duty_only` flipped card signatures across sibling branches.
  - Keys keep exact order of included cards and strip `_list_mix`-only fields (`broken_chance`, `count_mix`, `count_rest`, `omen_claimants`) via `_strip_mix_card`, keeping Monitor mix fields in `_core_cache` (`monitor_tables` reads `broken_chance`).
  - Filters out non-movement cards that `_factors_core` and `_log_good_of` do not consume, while preserving:
    - All movement-relevant kinds (`sighting`, `alibi`, `coverage`, `secret_claim`, `trace`, `own_face`, `is_night_refusal`, `relay_source`, `known_self`, and `report`/`claim` where `_move_role_code(role) != 6` or `C.ROLES[role].night_walk`).
    - Structured-trace context cards (`location`, `evening`, and `context` with `context_kind` in `home`/`work`/`haunt`/`bond`) whenever any card is a `trace` with `data.family`.
    - Hexer presence cards (`context`, `location`, `evening`, `watch_log`) whenever `day_demon_share(view) > 0.0 and hex_factor_enabled`.
    - Compact non-movement role-claim `["r", source, role, quoted, testimony_only, has_hw, hw]` and `["hw", source]` tokens (deduplicated identically to `_sighting_contests`'s `cr_key`, guarding Codex on `#1287`).
    - Sorted extra `night >= face.ends` nights (`core_tn_keys` / `lg_tn_keys`) when `face.share > 0.0` and `face.ends` is finite.
    - `_factors_core` overwrites `result[0]["cards"]` from `observations` on a shallow duplicate of cache hits.
- **`workshop/caches.gd`:** clears `LiveActivity._log_good_cache` and `LiveActivity._core_cache` in `clear_all()`.
- **`tools/test_movement_cache_order.gd`:** clears `_core_cache` / `_log_good_cache` around existing `#1287` checks, and adds 6 checks covering:
  1. Night Watch `broken_chance` reuse across `_core_cache` and `_log_good_cache`.
  2. Monitor `broken_chance` miss in `_core_cache` (via `_factors_cs`).
  3. Card-order miss in `_core_cache` and `_log_good_cache`.
  4. Irrelevant `context` (`work`) card reuse when no Hexer and no structured trace.
  5. Non-movement `claim` (`seer`) `hearing_weight` miss behind a relayed Night Watch report (`#1287` guard).
  6. `context` (`bond`) card miss alongside a structured `trace` (`data.family = "connection"`, `#1175` guard).

`LiveActivity.cache` itself is untouched and still includes every card in order.

## Measured

### Solo benchmark (Windows Debug C#, 10 NPCs, day limit 4, passive)

Comparing unfiltered `mix_ctx` vs movement-filtered `mix_ctx` (both solo runs, same script):

| Seed | Unfiltered `mix_ctx` | Filtered `mix_ctx` | Delta | `la` incl (unfiltered → filtered) | `_core_cache` hits | `_log_good_cache` hits |
|---|---:|---:|---:|---|---:|---:|
| `54875` | `63,026 ms` | `61,324 ms` | **`-1,702 ms` (`-2.7%`)** | `12,837.8 → 11,140.7 ms` (`-13.2%`) | `4 → 837 / 2,876` (`29.1%`, `0` ev) | `603 → 1,385 / 2,876` (`48.2%`, `0` ev) |
| `692` | `53,817 ms` | `50,560 ms` | **`-3,257 ms` (`-6.1%`)** | `16,151.6 → 13,178.7 ms` (`-18.4%`) | `0 → 1,233 / 2,989` (`41.3%`, `0` ev) | `134 → 1,373 / 2,989` (`45.9%`, `0` ev) |
| `98933` (`k = 0` control) | `31,486 ms` | `31,646 ms` | `+160 ms` (noise) | `2,064.1 → 2,052.3 ms` | `0 / 0` | `0 / 0` |

Note: an earlier unfiltered prototype without `mix_ctx` saw `0.0–0.1%` `_core_cache` hits because `75.3–78.6%` of consecutive same-env cross-call differences were non-movement-only cards (`context`, `report:seer`, `report:dowser`, `location`, `evening`). On `seed 54875`, an upper-bound `(id, duty_only)` probe without `#1287` compact `r`/`hw` tokens hit `74.1%` (`67.7%` on `692`), so keeping exact `#1287` tokens accounts for most of the remaining misses.

### Tests

7/7 targeted suites passed (`45s`):
- `test_movement_cache_order` (`5.6s`)
- `test_cache_clear_all` (`4.7s`)
- `test_contest_batch_parity` (`5.0s`)
- `test_doubted_batch_parity` (`4.7s`)
- `test_beliefs` (`9.7s`)
- `test_workshop_factor_cache` (`4.9s`)
- `test_own_face_judge` (`5.5s`)

### Golden captures (Windows vs `tools/golden/baseline_e9eb905`)

- Dual parallel captures (`--tol 0 --ignore engine`): **identical** across all 5 seeds (`seed_42_7`: 200, `seed_54875_10`: 307, `seed_692_10`: 389, `seed_900_7`: 178, `seed_98933_10`: 232 records).
- Vs `tools/golden/baseline_e9eb905` (`--tol 1e-12 --ignore engine`): **matches within tolerance** on all 5 seeds (Windows vs Linux float rounding only, `~1e-16` max spot-checked; `BASELINE` not modified).
  - Capture timings (parallel, 2 processes): `900`: `9,121 ms`, `42`: `15,320 ms`, `54875`: `66,761 ms`, `692`: `57,482 ms`, `98933`: `35,994 ms`.

### Not measured / for Lantern's review

- Linux CI `--tol 0` against `baseline_e9eb905` (this capture is Windows).
- Full CI fast + slow suites (run by PR CI on the `belief` lane).
- Please double-check `_build_mix_ctx`'s card-inclusion predicate for any subtle interaction across `hex_kills`, `relationships`, `_pack_activity_cards`, `_sighting_contests`, `_build_scene_tables_cs`, `_build_monitor_tables_cs`, and `_scion_succession_splits_cs` (especially deduplication of `r`/`hw` tokens in `core_sigs` vs `lg_sigs`).
