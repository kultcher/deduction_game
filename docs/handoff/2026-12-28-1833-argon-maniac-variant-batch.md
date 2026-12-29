# Handoff: batch Maniac `_home_variant` evaluations in C#

**Author:** Argon
**Base:** `bca873b91` (`origin/main`), branch `argon/maniac-variant-batch`
**Status:** Ready for review (C# Debug build green, targeted suites green, parity 0.0 diff, `Connections.cache_verify` 0 wrong, Windows golden identical at `--tol 0` and within `1e-12` of `baseline_110c5c9`).
**Next actor:** CI/Codex, Lantern (belief/contest-batch review), then Bailiff.

## What changed and why

`LiveActivityFactors._home_variant` previously called `LiveAllProfiles` and `_sighting_contests(..., skip_balance=true)` (plus `_guard_alt`) separately for each distinct Maniac home-night mask `nights > 0` on every `list_mix` / `dark_mix` leaf. That repeated card filtering, `WithForcedOutings`, and full `good`/`minion`/`converted` profile evaluation for every variant mask even though `homeNights` (`-5`) in `LiveActivityKernel.BuildProfilePaths` (`workshop/cs/LiveActivity.cs:1145`) is only ever read when `profKind == ProfDemon` (`AlignDemon`).

- **`workshop/cs/LiveActivity.cs`:**
  - Added `PreparedCards`, `PrepareCardsForProfiles`, and `ComputeDemonProfilesInto` (Demon column only, calling the exact same `ComputePersonLikelihoodCore(..., AlignDemon, ...)` loop as `ComputeAllProfiles`).
  - Extracted `BuildAltMinusBuf` shared between `ComputeContestBatch` and `ComputeManiacVariantsBatch` so both paths apply identical filtering, face/out-rate recomputation, and forced-outing rules.
  - Added `ComputeManiacVariantsBatch`: filters and re-infers forced outings once per contest `altQuery` across all `M` variant masks, then computes only `AlignDemon` for each variant's base profile, guard subsets, contest alternatives, and contest guard subsets.
- **`workshop/cs/SolverBridge.cs`:** exposed `LiveComputeManiacVariantsBatch`.
- **`workshop/live_activity_factors.gd`:**
  - Replaced `_home_variant` with `_home_variants_batch` (removing the old per-variant GDScript loop).
  - Extracted `_gather_contest_inputs` and `_build_contest_plan`, and guarded `_ensure_card_face_meta` with `not shared_fm.has("face_cfg")`.
  - Reuses `alt[0]`, `alt[1]`, `alt[3]` and `c = 1.0` bit-identically from the base factor's contests; always packs `g_pack` from `_home_variants_batch`'s own `guard_items` (never from `shared_fm["_contest_plan"]`); packs `guards.alt` columns as `Array` to match `_guard_alt`.
- **`tools/test_movement_cache_order.gd`:** updated test 9 from `_home_variant` to `_home_variants_batch`.
- **`tools/test_contest_batch_parity.gd`:** added `_check_maniac_variants_parity` covering curse window, converted sighter, Warden guard, fallback plan (no `_contest_plan`), warm/cold cache order, no-guard case, and stale guard-pack isolation.

Two bugs caught by our tests during development and fixed before commit:
1. `g_pack` was initially reused from `shared_fm["_contest_plan"]` even when `guard_items` differed (caught by `test_movement_cache_order`).
2. `guards.alt` columns were initially `PackedFloat64Array` instead of `Array` like `_guard_alt` (caught by `_check_maniac_variants_parity`).

## Measured

- **C# Debug build:** `0` errors, `42` pre-existing warnings.
- **Test suites:**
  - `test_contest_batch_parity`: PASS (`9.2s`, 72 checks, `0.000000000000` max diff)
  - `test_movement_cache_order`: PASS (`8.7s`)
  - `test_maniac_judge`: PASS (`7.4s`)
  - `test_maniac_handover`: PASS (`9.1s`)
  - `test_vindictus_judge`: PASS (`11.0s`)
  - Pre-fix run (before the two small GDScript fixes): `test_cs_tuning_parity` PASS (`4.5s`), `test_beliefs` PASS (`9.3s`), `test_codex_fixes` PASS (`6.2s`).
- **`Connections.cache_verify`** on 3 real 10-NPC Maniac + Lamplighter + Vindictus games (seeds `1001`, `1002`, `1003`; D4 with 1–2 hangings on `1001`/`1003`, game-over D2 on `1002`): **`wrong = 0`** across `14,084` hits and `17,465` misses (`5,051`/`7,678`, `2,322`/`3,025`, `6,711`/`6,762`).
- **Golden captures (dual parallel Windows runs vs `tools/golden/baseline_110c5c9`):**
  - `a` vs `b` at `--tol 0`: identical across all 5 seeds (`seed_42_7`, `seed_54875_10`, `seed_692_10`, `seed_900_7`, `seed_98933_10`).
  - `a` vs `baseline_110c5c9` at `--tol 1e-12`: pass on all 5 seeds (`seed_98933_10` identical; others within `1e-12`, standard Windows vs Linux last-digit float rounding). `BASELINE` unchanged.
- **Solo benchmark (`case_76676.jsonl`, `origin/main` `bca873b91` vs `argon/maniac-variant-batch`):**
  - Total (136 cmds, D1–D2): `12,899 ms` -> `12,446 ms` (`-3.5%`, `-453 ms`)
  - `live_activity` self: `1,196.1 ms` -> `1,062.0 ms` (`-11.2%`, `-134.1 ms`)
  - `LiveActivity.contest_batch` calls: `413` (`78.2 ms` pack) -> `210` (`53.7 ms` pack) (`-49.2%` calls)
  - `LiveActivity.maniac_variants_batch`: `283` calls (`14.6 ms` pack)
  - `_contests_result_cache` entries (`cr`): `436` -> `233` (`-46.6%`)
  - `final_digest` identical, `max_susp_diff = 0.0`.
  - *Caveat:* `case_76676.jsonl` was played on `b5f0e8068`, so against `bca873b91` it diverged at `seq 50` and stopped at Day 2 (`ex=0`, 1 mask per leaf). Day 3–4 before/after with hangings and bells (3–6 masks per leaf) was not timed here because the main checkout was dirty on `a49702df8`.

## Exactness notes for Lantern

- `homeNights` (`(-5, nights)`) is only read at `LiveActivity.cs:1145` inside `profKind == ProfDemon`.
- `AltMinusBuf` is shared verbatim between `ComputeContestBatch` and `ComputeManiacVariantsBatch`.
- Every `v_contests` entry asserts `reqs.size() == contests.size()`, `pi == base_c.person`, and `req.sighters == base_c.sighters`, and preserves `alt[0]`, `alt[1]`, `alt[3]` and `c = 1.0`.
- Existing `_home_variant_cache` key covers every field of the old `hv_key` plus `|hv:<nights>`.
- `workshop/live_activity_factors.gd` is in the **belief** CI lane, so CI will run fast + slow suites + Linux golden at `--tol 0`.

## Proposed for the backlog

None.
