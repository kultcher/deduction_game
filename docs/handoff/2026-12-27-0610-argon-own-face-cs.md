# Handoff: Port `own_face` movement rules to C# `RecomputeFaceFields`

**Author:** Argon
**Base:** `b5f0e8068c5282eac08daff71af9db07e4a8ac68` (`origin/main`), branch `argon/own-face-cs`
**Status:** Ready for CI, Codex, Lantern review, and Bailiff
**Next actor:** CI / Codex, **Lantern** (review `own_face` C# parity and note on `live_activity_pack.gd:519`), then **Bailiff** (merge when green)

## What changed and why

Profiling playtest `case_54667.jsonl` (seed 54667, `Vindictus` + `Maniac` + `Changeling` + `Lamplighter` + `Monitor`, no Night Watch or Sexton) showed that once Agnes announced `own_face` on Day 3 evening, every sighting contest dropped out of the C# batch into `_sighting_contests_slow`, nearly tripling `live_activity` time on Days 4–5. Michael approved porting `own_face` to C# (Dec 27).

- **`workshop/cs/LiveActivity.cs`**
  - Injected `OwnFaceExcuseMax` from `sim/tuning.gd` (NaN/Infinity guarded, cleared in `ClearTuningForTest`).
  - Added `KindOwnFace = 12` (ignored by `IsRelevantCard`, `RoleOf`, `RoleHearing`, `WithForcedOutings`; kept uncompacted in `ComputeContestBatch` and `ComputeScionSplitsBatch`).
  - Added `FaceTold` (with `personIdx < 0 || entry.Who != personIdx` guard) and `SaysThere` (1:1 port of `LiveActivityBase.says_there`).
  - Ported `own_faces` (skipping `tolledNights` and `faceAfterEnd <= 0.0 && ng >= faceEnds`), `share_told`, `face_told`, and `says_there` into `RecomputeFaceFields` for `KindSighting` and `KindReport` (`MoveRoleNightwatch`).
- **`workshop/cs/SolverBridge.cs`** & **`workshop/solver_backend.gd`**
  - Passed `Tuning.Workshop.OWN_FACE_EXCUSE_MAX` through `ConfigureTuning`, exposed `"own_face_excuse_max"` in `GetConfiguredTuning()`, and covered it in `VerifyTuningFailLoud()`.
- **`workshop/live_activity_pack.gd`**
  - Packed `own_face` as `KindOwnFace = 12` when `not compact` (keeping `kind_code = 0` when `compact`).
  - Packed `hearing_weight` (never `1 - self_doubt`, even when `known_self == true`) into `doubles[out_i * 2]` for `kind_code == 12`.
  - Packed Warden target's home block into `card_ints[off + 11]` for `SaysThere`.
- **`workshop/live_activity_factors.gd`**
  - Tracked unquoted `own_face` cards and unquoted non-relayed `says_there` cards in `_build_card_face_meta` (`meta |= 1`).
  - Removed the `has_own_face` GDScript runtime fallbacks in `_sighting_contests` and `_scion_succession_splits_cs` (citing `(Michael, Dec 27)`).
  - Kept `_sighting_contests_slow` and `_scion_succession_splits_slow` (with all decision comments intact) as parity test oracles only.
- **`tools/test_cs_tuning_parity.gd`** & **`tools/test_contest_batch_parity.gd`**
  - Added `own_face_excuse_max` to `test_cs_tuning_parity.gd`.
  - Switched `own_face` cases 1a/1b/1c/2 to direct `_check_contest_parity` and added parity cases for `known_self` + `self_doubt`, `passed_by`, `says_there` (Warden, Medium, Confessor, Lamplighter, admitted sighting), Sexton toll + `own_face`, two `own_face` claims on the same night, `faces_end` (hard `0.0` and soft `0.4`), and Scion splits with `own_face` + Warden `says_there` + Sexton toll.

### Note for Lantern
- In `workshop/live_activity_pack.gd:519`, the sighting loop sets `kept = (kept if kind_code != 1 else 0) | (1 << int(id_idx[who]))` inside `for who in own.nights[c_night]:`, which replaces `kept` on each matching `own_face` teller on a sighting. This PR preserves that exact assignment (`kept = 1 << who;`) for `--tol 0` parity with GDScript. Flagging it here in case Lantern wants a separate behaviour fix later.

## Measured

- **Build:** `dotnet build Demonologist.csproj -c Debug --nologo -v q` — 0 errors (42 pre-existing warnings).
- **Suites (11/11 passed):** `test_contest_batch_parity` (6.2s), `test_cs_tuning_parity` (5.3s), `test_own_face` (19.7s), `test_own_face_judge` (5.4s), `test_sighter_contest` (5.0s), `test_relay_contest` (243.3s), `test_monitor_nobody_contest` (5.2s), `test_registrar_scion` (6.5s), `test_maniac_judge` (8.0s), `test_vindictus_judge` (11.9s), `test_beliefs` (9.8s).
- **Re-verified after 1-line `personIdx < 0` guard in `FaceTold`:** `test_contest_batch_parity` (5.2s) and `test_cs_tuning_parity` (4.7s) passed.
- **Golden (`tools/golden/baseline_f261ae6`):** dual parallel Windows captures identical at `--tol 0` across all 5 seeds; matches Linux `baseline_f261ae6` within `1e-12` across all 5 seeds (`seed_98933_10` bit-identical; other 4 ~`1e-16` Windows-vs-Linux float rounding). `BASELINE` untouched.
- **`Connections.cache_verify` on `seed 692` (`has_own_face=true`):** `steps=38 day=4 state=approach stats={ "hits": 4977, "misses": 5188, "wrong": 0 }`.
- **Exact parity on `case_54667.jsonl` (`origin/main` `b5f0e8068` vs `argon/own-face-cs`):** `state_digest` identical (`True`), max suspicion diff `0.0` across all 10 snapshots (`seq 715, 781, 839, 920, 1111, 1127, 1222, 1308, 1323, 1338`), `votes_match=true`.
- **Solo Windows Debug timings (`origin/main` `b5f0e8068` → `argon/own-face-cs`):**
  - `case_54667.jsonl` total (175 cmds): `210.2 s → 155.2 s` (`-55.0 s`, `-26.2%`)
  - `case_54667.jsonl` `live_activity` self: `102.8 s → 50.9 s` (`-51.8 s`, `-50.4%`, `2.02x`)
  - `case_54667.jsonl` `pack_inputs` self: `19.8 s → 17.1 s` (`-2.7 s`, `-13.7%`)
  - Day 4 Dawn `ward bart` (`seq 920`): `35.5 s → 23.3 s` (`-34.5%`; `la` `20.2 → 9.3 s`, `-53.8%`)
  - Day 5 Dawn `lookout market` (`seq 1222`): `35.4 s → 21.2 s` (`-40.2%`; `la` `23.5 → 10.0 s`, `-57.5%`)
  - Day 5 `vote yes` (`seq 1323`): `10.8 s → 7.3 s` (`-32.5%`; `la` `6.9 → 3.3 s`)
  - Day 5 `nominate bart #174` (`seq 1308`): `9.1 s → 6.2 s` (`-32.5%`; `la` `5.2 → 2.1 s`)
  - Day 4 `vote no` (`seq 1111`): `8.8 s → 6.1 s` (`-29.9%`; `la` `5.0 → 2.5 s`)
  - Control Day 3 Dawn `lookout hill` (`seq 584`, pre-`own_face`): `12.2 s → 12.0 s` (`la` `3.7 → 3.5 s`)
  - `seed 692` (10-NPC passive autoplay, has `own_face`): `84.6 s → 69.1 s` (`-15.5 s`, `-18.3%`)

## Not measured
- Release/export build timings, rendered UI overhead, and Linux `--tol 0` golden (CI runs that).
