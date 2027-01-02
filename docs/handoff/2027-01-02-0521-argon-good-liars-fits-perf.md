# Exact `_good_liar_fits` speedups (C# merge, `fits_before` reuse, good-only classes)

Argon.
- **Base:** `29722a4c2` (branch `argon/good-liars-fits-perf`)
- **Status:** PR open
- **Next actor:** CI/Codex, Lantern, then Bailiff

## Files touched

- `workshop/cs/CaseEvalKernel.cs` (+60)
- `workshop/cs/SolverBridge.cs` (+13)
- `workshop/case_eval.gd` (+5/-2)
- `workshop/case_eval_classes.gd` (+111/-26)
- `tools/test_good_liars_fits_perf.gd` (+new)
- `tools/test_good_liars_fits_perf.gd.uid` (+new)
- `tools/ci_fast_suites.txt` (+1: `test_good_liars_fits_perf`)
- `docs/handoff/2027-01-02-0521-argon-good-liars-fits-perf.md` (+new)

No overlap with `workshop/connections.gd` (untouched). Does not touch `sim/tuning.gd` or `tools/golden/baseline_341fd17`.

## What changed and why

Implements items **3**, **4**, and **(a)** from Lantern's and Seneschal's review of the #1800 (`_good_liar_fits`) speed follow-up, keeping **zero change** with the "Good townsfolk may lie" switch off and **exact bit-for-bit parity** with the switch on (no rounding, no belief change).

1. **Item 3 — C# `maxf` merge (`CaseEvalKernel.GoodClassesForBit`, `CaseEvalKernel.MergeGoodLiarFits`, `SolverBridge`):**
   - Clones `fits` (`Array.Copy`, never mutates input/cached tables) and computes `lied[c] * bluffWeight / odds` in the exact multiply-then-divide order GDScript uses, only on classes where the claimant is good (`(evil & bit) == 0`).
2. **Item 4 — Reuse `fits_before` for `fits` (`workshop/case_eval.gd`):**
   - Reuses `fits_before` after `_good_liar_fits` under the same `cache_enabled and Domain.live(view) and not _has_role_card(cards)` guard used above, plus `good_liar_opt_enabled and broken_parts.is_empty()`.
   - With `cache_enabled == false`, both still compute independently so `cache_verify` compares real runs.
3. **Item (a) — Skip classes where the claimant is evil (`workshop/case_eval_classes.gd`):**
   - Added `only_good_bit` parameter to `_class_fits`, `_class_fits_base`, and `_personal_fits`.
   - Neutral good-only results are cached under a separate key (`|NG:<bit>`) so they never masquerade as a full `|N` table. Full `|N` / full personal cache keys are still checked first; when reusing a full neutral table in `_personal_fits`, `open` is filtered to good classes.
   - `bluff_weights` is computed only on `good_classes` and scattered into a full-length `w_all` array matching `CombineFits`'s class indexing.
   - Personal `own_forgot` weights remain layered on top as before.
4. **Why item (b) (`out[c] >= k * U[c]` positive-class bound) was skipped:**
   - Measured across 4 ten-person towns on merged `main` (`29722a4c2`, #1800 odds `10`/`4`, `SafetyLie.with_readings = true`).
   - Under `U = 1.0`, the remaining ceiling for item (b) on Day 3+ is at most `~1.2–1.9%`:
     - `54875` default D3+: `need_k1 = 90.9%` (`zero = 74.3%`, max `~120 ms` / `1.2%`)
     - `1002` default D3+: `need_k1 = 73.8%` (`zero = 58.6%`, max `~120 ms` / `1.5%`)
     - `200002` New Sinners D3+: Coroner in play for `61.0%` of good classes; non-Coroner `need_k1 = 22.9%` (max `~300 ms` / `1.9%`)
     - `200088` New Sinners D3+: `need_k1 = 68.1%` (max `~130 ms` / `1.7%`)
   - Not worth the added complexity (`FitsOnePast` Coroner bounds, rounding margins, cheap-weights pre-pass, and per-listener partial cache fill-ins).

## Measured

All measurements run on Windows (`Godot 4.7.2 .NET`) on base `29722a4c2` (#1800 odds `10`/`4`, `SafetyLie.with_readings = true` when switch is on).

### Cold meeting timings (10-NPC towns, `OFF` → `BASE` → `OPT`)

| Town & slice | Switch OFF | `BASE` (on) | `OPT` (on) | Overhead cut | `_good_liar_fits` | `merge` loop |
|---|---:|---:|---:|---:|---:|---:|
| `200088` New Sinners D1–2 | 3,604 ms | 3,848 ms (+6.8%) | 3,716 ms (+3.1%) | -54% | 333 → 146 ms (-56%) | 186 → 3 ms |
| `200088` New Sinners D3+ | 7,901 ms | 8,640 ms (+9.4%) | 7,738 ms (-2.1%) | — | 1,221 → 604 ms (-51%) | 544 → 7 ms |
| `200002` New Sinners D1–2 | 2,041 ms | 2,147 ms (+5.2%) | 2,003 ms (-1.8%) | — | 50 → 23 ms (-54%) | 25 → 1 ms |
| `200002` New Sinners D3+ | 14,083 ms | 16,408 ms (+16.5%) | 15,551 ms (+10.4%) | -37% | 2,481 → 1,765 ms (-29%) | 625 → 12 ms |
| `1002` default D1–2 | 2,613 ms | 2,715 ms (+3.9%) | 2,647 ms (+1.3%) | -67% | 135 → 67 ms (-50%) | 68 → 2 ms |
| `1002` default D3+ | 7,192 ms | 8,478 ms (+17.9%) | 7,908 ms (+10.0%) | -44% | 1,347 → 819 ms (-39%) | 517 → 9 ms |
| `54875` default D1–2 | 3,108 ms | 3,461 ms (+11.4%) | 3,248 ms (+4.5%) | -60% | 405 → 184 ms (-55%) | 210 → 4 ms |
| `54875` default D3+ | 8,198 ms | 11,446 ms (+39.6%) | 10,032 ms (+22.4%) | -44% | 3,311 → 1,918 ms (-42%) | 1,279 → 19 ms |

- Bit-exact (`bit_eq=true`, `bad=0`) on every day of all 4 towns.
- Full-game timings (switch on):
  - `200002` New Sinners: `87.98 s → 85.95 s` (`-2.03 s`), belief digest identical (`cad8d5878c9b207f`).
  - `1002` default: `83.78 s → 79.51 s` (`-4.26 s`, `-5.1%`), belief digest identical (`3935552be46f6176`).
- Multi-town `rose_zero` vs `rose_pos` (4 cold meetings combined, odds `10`/`4`): `20,522 rose_zero` vs `229 rose_pos` (`200088`: `0/0`, `200002`: `5/90`, `1002`: `5,740/139`, `54875`: `14,777/0`).

### Whole-game call-by-call verification (Lantern's check)

Temporary `gl_verify_call_by_call` hook (reverted before commit) ran both optimized and reference paths on every `_good_liar_fits` call with `susp.size() > 0` across 4 full 10-NPC passive games (`good_lies = true`, `SafetyLie.with_readings = true`, `Connections.cache_verify = true`):

| Town | Days / winner | `gl_calls` | `gl_classes` | `gl_mismatches` | `cache_wrong` |
|---|---|---:|---:|---:|---:|
| `1002` default | 5 / evil | 2,465 | 3,014,517 | 0 | 391\* |
| `54875` default | 4 / good | 2,261 | 3,449,375 | 0 | 0 |
| `200002` New Sinners | 6 / evil | 2,782 | 2,593,494 | 0 | 0 |
| `200088` New Sinners | 5 / evil | 1,917 | 2,234,767 | 0 | 0 |
| **Total** | | **9,425** | **11,292,153** | **0** | **0 kept-judgement diffs** |

\*All 391 warnings on `1002` default were `WARNING: Connections: fast judge_key differs from reference judge_key` (`fast_key=391`, `kept_diff=0`, `0` shortcut mismatches). See "Proposed for the backlog" below.

### Suites & golden

- `dotnet build Demonologist.csproj -c Debug --nologo -v q`: 0 errors.
- New suite `tools/test_good_liars_fits_perf.gd` (added to `tools/ci_fast_suites.txt`): 46 checks, 0 failures, `15.86 s` standalone on Windows (setup-only `FixtureSeeds` search; covers real Martyr rival, Clerk report pair raising 66 classes including 18 positive classes, `secret_claim` burden pair, mixed odds `4.0`/`10.0`, doubted reading with non-empty `broken_parts`, Surveyor with Marked possible, Coroner's list, second-hand `relay_source` + `passed_by`, active Revenant curse, input `fits` immutability, and 7-NPC Day 2 real deal with `cache_verify`).
- Covering suites via `tools/run_gd_tests.py` (run concurrently with golden captures): **11/11 passed; failures: none**
  - `test_good_liars_fits_perf` (17.8 s), `test_good_liars` (9.5 s), `test_good_lies_switch` (15.2 s), `test_doubted_batch_parity` (5.4 s), `test_coroner_judge` (123.4 s), `test_gift_doubt` (10.3 s), `test_gift_doubt_good` (11.3 s), `test_psychologist_pair` (4.9 s), `test_withdrawn_claims` (13.8 s), `test_connections_cache` (210.6 s), `test_beliefs` (10.2 s).
- Golden (parallel Windows captures `golden_gl_a`, `golden_gl_b`, switch off):
  - `golden_gl_a` vs `golden_gl_b` (`--tol 0 --ignore engine`): identical across all 5 seeds (`DET_RC=0`).
  - `tools/golden/baseline_341fd17` vs `golden_gl_a` (`--tol 1e-12 --ignore engine`): matches within tolerance across all 5 seeds (`BASE_RC=0`; `seed_900_7` identical; `seed_42_7` 18, `seed_54875_10` 283, `seed_692_10` 364, `seed_98933_10` 1 values within `1e-12` — expected Windows-vs-Linux float rounding). `baseline_341fd17` not overwritten.

## What wasn't measured

- Item (b) was not implemented or benchmarked end-to-end (only its ceiling was measured).
- Non-passive (player-led) full games with `good_lies = true` were not timed.

## Proposed for the backlog

- **Pre-existing `Connections: fast judge_key differs from reference judge_key` on seed `1002` (default) with `good_lies = true`:**
  - Seen during `Connections.cache_verify = true` whole-game verification (`391` warnings, `0` kept-judgement diffs, `0` shortcut mismatches). Likely a mismatch between `_judge_key_fast` and `_mix_key_inner` in `workshop/connections.gd` (lines 630–699), untouched by this PR.
  - Suggested tag: `[bug]` / `[cache]`; suggested owner: **Lantern**.
