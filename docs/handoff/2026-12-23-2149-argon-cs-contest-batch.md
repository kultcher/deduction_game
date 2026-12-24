# Handoff: C# batching for LiveActivity sighting contests and forced outings

- **Agent:** Argon
- **Base:** merged `origin/main` `97d666b7` (post-`#1340`, `BASELINE = tools/golden/baseline_da997f5`), branch `argon/cs-contest-batch`
- **Status:** PR #1338 updated (zero gameplay/belief drift; both Codex P2s fixed; `faceEnds` + `faceAfterEnd` added; `own_face` falls back to GDScript per Lantern; parity test added)
- **Next actor:** CI / Codex, Lantern (re-review), then Bailiff
- **Overlapping files:** Touches `workshop/cs/LiveActivity.cs`, `workshop/cs/SolverBridge.cs`, `workshop/live_activity_pack.gd`, `workshop/live_activity_factors.gd`, `workshop/caches.gd`, `tools/test_movement_cache_order.gd`, `tools/test_contest_batch_parity.gd`, `tools/ci_fast_suites.txt`. **Merge order: `#1338` merges before `#1344`.**

## What changed and why

1. **C# batching (`ComputeContestBatch`):** Batches `_sighting_contests`, `_with_forced`, `RecomputeFaceFields`, and `RecomputeOwnHomeOutRates` into one C# call per view (unbounded `outPrivCards`, stride-4 `outQueries`, removable unquoted `sexton` toll reports handled even when `innocentsMask == 0`).
2. **Merged `origin/main` (`97d666b7`, PR `#1340`):** Preserved `#1340`'s `own_faces`, `ends`, `share_told`, `face_told`, `says_there`, and `contest_cards` `"own_face"` key.
3. **Lantern review items:**
   - **`own_face` GDScript slow path:** Added standalone `_sighting_contests_slow(...)` (per-call caches only; no static `_contest_prof_cache`). When `face.share > 0` and any unquoted `own_face` card is present, `_sighting_contests` dispatches to `_sighting_contests_slow` to keep one copy of the `own_face` rules in GDScript.
   - **`faceEnds` + `faceAfterEnd`:** Passed `int(face.ends)` and `float(face.get("after_end", 0.0))` into `ComputeContestBatch` and `RecomputeFaceFields`. `tolledNights` tracks real unquoted Sexton reports only; nights `>= faceEnds` use `effShare = faceShare * faceAfterEnd` and clear face fields identically to a tolled night when `effShare <= 0.0`.
4. **Both Codex P2 findings fixed:**
   - `workshop/cs/LiveActivity.cs` (`5039074140`): changed `bool hasRole = ri.RoleToken > 0;` to `!= 0` in `RecomputeFaceFields` so implicit Mediums inferred from unquoted relays (`-5`) count as claimed.
   - `workshop/live_activity_factors.gd` (`5039074149`): marked unquoted cards whose `relay_source` is a proven innocent with `meta |= 1` before the `if/elif` chain.
5. **Parity suite (`tools/test_contest_batch_parity.gd`, added to `tools/ci_fast_suites.txt`):** Tests `own_face` with/without a proven innocent, Night Watch telling of their own face as a contested teller, known-dead Changeling (`faces_end = 2`) with `after_end = 0.0` and `after_end = 0.4`, proven-innocent implicit Medium kept and removed by relay contest, and Sexton's toll on a contested night.

## Measured

- **Build:** `dotnet build Demonologist.csproj -c Debug --nologo -v q` — `0 Error(s)`, `28 Warning(s)` (pre-existing).
- **Benchmark (`scratch/probe_cs_batches.gd`, Windows, 10 NPCs, day limit 4, post-`#1340`):**
  - `seed 54875` (Changeling, no `own_face`): wall `78,528 ms`, `live_activity` self `10,416.2 ms` / incl `14,960.1 ms`, `contest_batch` `1,322` calls (`981.2 ms` pack).
  - `seed 692` (Changeling, has `own_face` on `#1340`): wall `66,272 ms`, `live_activity` self `21,228.3 ms` / incl `26,271.7 ms`, `contest_batch` `328` calls (`176.9 ms` pack); remaining calls use `_sighting_contests_slow`.
- **Golden captures (Windows, dual parallel runs, vs `tools/golden/baseline_da997f5`):**
  - Self-diff (`1338_post1340_1` vs `_2`, `--tol 0 --ignore engine`): **identical** on all 5 seeds (`seed_42_7` 184, `seed_54875_10` 227, `seed_692_10` 308, `seed_900_7` 150, `seed_98933_10` 254 records).
  - Baseline diff (`--tol 1e-12 --ignore engine`): **matches within tolerance** on all 5 seeds (`BASELINE` not overwritten).
- **Suites (10/10 passed):**
  - `test_contest_batch_parity`: **17/17 checks passed, max diff `0.000000000000`** (fixed fixture to use `demon_death` in `timeline.events` so `face_innocents(view)` actually contains `"a"`).
  - `test_own_face`, `test_own_face_judge`, `test_sighter_contest`, `test_movement_cache_order`, `test_changeling`, `test_blame_changeling`, `test_lie_face_confidence`, `test_connections_cache`, `test_beliefs` — all passed.
- **Not measured:** Linux CI `--tol 0` golden check on the updated commit and full suite run.
