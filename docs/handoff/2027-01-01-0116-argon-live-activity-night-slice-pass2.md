# LiveActivity C# per-night haunt-sum slice cache (Pass 2)

- **Agent:** Argon
- **Base:** `4e81dbbfe` (`origin/main`) merged into `argon/live-activity-night-slice-pass2`
- **Status:** PR open (ready for CI/Codex, Lantern, Bailiff)
- **Next actor:** CI / Codex, Lantern (zero belief drift / cache key completeness check), then Bailiff
- **Overlapping files:** No overlap with Pass 1 PR `#1740` (still open; GDScript only in `workshop/live_activity_pack.gd`, `workshop/live_activity_factors.gd`, `workshop/caches.gd` vs C# only here). Only `tools/ci_fast_suites.txt` adds different alphabetically sorted entries.

## What changed and why

Adds an exact, bit-for-bit (`--tol 0`) two-level per-night `hauntSum[0..4]` slice cache inside C# `LiveActivityKernel.ComputePersonLikelihoodCore`, benefiting `ComputeAllProfiles`, `ComputeContestBatch`, `ComputeScionSplitsBatch`, `ComputeManiacVariantsBatch`, `_dark_mix`, `_list_mix`, and `_connections_drop` with zero change to beliefs, votes, nominations, or outcomes.

- **`workshop/cs/SolverContext.cs`:**
  - `NightSliceVal` (5 inline doubles `H0..H4`).
  - `PersonSliceKey` (`readonly struct`, two `long` fields packing `alignCode`, `currentAlign`, `effProfKind`, `roleCode`, `giftRepDest`, `sexBit`, `medMask`, and `extraRateBits` — zero arrays, zero `SequenceEqual`).
  - `NightEnvKey` (`readonly struct`) covering `night`, `personHomes`, `personDeathBeforeNight`, the 5-int demon night slice, and exact night card ints/doubles (`DoubleToInt64Bits`, zeroing unused slots 8 & 15). Clones owned arrays only on miss.
  - `NightEnvBucket` holding `Dictionary<PersonSliceKey, NightSliceVal>[] ByPerson` (pre-allocated per person before `Parallel.For`).
  - Plain single-threaded `NightEnvCache` (`Dictionary<NightEnvKey, NightEnvBucket>`, cap 8,192, cleared on `SolverContext.Clear()`).
  - Plain hit/miss counters updated once per `ComputeAllProfiles` after `Parallel.For` completes (zero `Interlocked` on the hot path).
- **`workshop/cs/LiveActivity.cs`:**
  - Single-pass `BuildNightPrepared` using reusable scratch buffers (`_nightPrepScratch`, cleared on `SolverContext.Clear()`), collecting summons, `SextonTolledMasks`, `GiftRepDests` (first-report-wins), and `ClaimWalkRateBits` (max-rate-wins) in one scan of `cardInts`.
  - `ComputePersonLikelihoodCore` uses `stackalloc NightSliceVal[nNights]` (for `nNights <= 16`) and looks up `nightPrep.Buckets[n].ByPerson[personIdx]` lock-free per person inside `Parallel.For`, preserving exact IEEE-754 `e -> pi` and `haunt -> night` summation/multiplication order.
  - Cache-line-padded per-person stat slots (`_sliceStatBuf`, summed after `Parallel.For`).
- **`workshop/cs/SolverBridge.cs`:** Exposes `LiveSetNightSliceCacheEnabled(bool)` and `LiveGetNightSliceCacheStats()`.
- **`tools/test_live_activity_night_slice_cache.gd` (+ `.uid`) & `tools/ci_fast_suites.txt`:** Exact bit-for-bit parity check across real deals (standard 7-NPC + Vindictus 10-NPC single-card drops), hit recording, and `Caches.clear_all()` clearing.

## Why two-level instead of flat `ConcurrentDictionary`

An initial flat `ConcurrentDictionary<NightSliceKey, NightSliceVal>` (with `Interlocked` stats and per-hit array comparisons) cut Day 5 `live_activity` by 12.5–22.2% on `case_97629`, but regressed Days 1–4 (+2.9% to +8.7%, +1.6% full game) due to key/lookup overhead on 1–4 night calls (`nights=5+` won -29.3%, `nights=1–4` lost 1.21x–2.36x). Moving to the lock-free two-level cache eliminated the Day 2–4 overhead completely without needing a `nights >= 5` gate.

## Measured

- **Build:** `dotnet build Demonologist.csproj -c Debug --nologo -v q` — 0 errors, 0 new warnings (42 pre-existing).
- **Test suites (after merging `origin/main` `4e81dbbfe`):** 9/9 passed (`test_live_activity_night_slice_cache` 18.1s, `test_contest_batch_parity` 12.3s, `test_doubted_batch_parity` 6.1s, `test_vindictus_judge` 39.5s, `test_maniac_judge` 10.4s, `test_maniac_handover` 13.8s, `test_reason_attribution_per_target` 17.0s, `test_beliefs` 11.9s, `test_codex_fixes` 7.9s).
- **Golden (Windows, 2 parallel runs vs `tools/golden/baseline_9ee504b`):**
  - Run 1 vs Run 2 at `--tol 0 --ignore engine`: identical across all 5 seeds (`DETERMINISM_RC=0`).
  - Run 1 vs `baseline_9ee504b` at `--tol 1e-12 --ignore engine`: `BASELINE_1E12_RC=0` (`seed_42_7`: 18 values, `seed_54875_10`: 18 values, `seed_692_10`: 170 values, `seed_900_7`: identical, `seed_98933_10`: 382 values — unchanged Windows 1-ULP counts). `BASELINE` not overwritten.
- **`case_97629` solo replay (apples-to-apples over `#1704` `ccfb62e41`, `DIGEST MATCH: True`, `VotesMatch: true`):**
  - Note: Pass 1 PR `#1740` was not stacked into this timing run, and `case_97629.jsonl` diverges on current `origin/main` due to unrelated gameplay changes since `#1704`.

| Metric | `#1704` baseline | Pass 2 v2 (2-level) | Delta (raw / norm*) |
|---|---:|---:|---:|
| Full game wall | 205.2 s | 198.1 s | -7.1 s (-3.4% / -10.2%) |
| `live_activity` self | 70.5 s | 53.1 s | -17.4 s (-24.6% / -29.9%) |
| D2 wall | 23.9 s | 25.5 s | +6.8% / -0.7% |
| D3 wall | 57.8 s | 56.6 s | -2.1% / -9.0% |
| D4 wall | 58.9 s | 56.5 s | -4.1% / -10.9% |
| D5 wall | 61.4 s | 55.9 s | -5.5 s (-9.0% / -15.4%) |
| `seq 729` (`ward greta`, D2) `la` | 1,694 ms | 1,535 ms | -9.4% / -15.8% |
| `seq 1130` (`lookout square`, D3) `la` | 9,436 ms | 7,445 ms | -21.1% / -26.7% |
| `seq 1530` (`lookout docks`, D4) `la` | 10,940 ms | 8,189 ms | -25.1% / -30.4% |
| `seq 1612` (`bye`, D5) wall / `la` | 4.55 s / 2,447 ms | 4.01 s / 1,732 ms | -11.8% / -29.2% (-34.2% norm) |
| `seq 1668` (`testimony`, D5) wall / `la` | 3.50 s / 1,876 ms | 3.07 s / 1,362 ms | -12.3% / -27.4% (-32.5% norm) |
| `seq 1705` (`nominate constance #210`) wall / `la` | 18.61 s / 9,348 ms | 16.70 s / 6,666 ms | -10.3% / -28.7% (-33.7% norm) |
| `seq 1720` (`hear`, D5) wall / `la` | 11.00 s / 6,502 ms | 9.35 s / 4,568 ms | -15.0% / -29.8% (-34.7% norm) |
| `seq 1739` (`vote yes`, D5) wall / `la` | 7.05 s / 3,230 ms | 6.54 s / 2,426 ms | -7.3% / -24.9% (-30.2% norm) |

*\*Normalized divides v2 times by `1.0758` (ratio of the 6 untouched stages between the two solo runs).*

## Side findings (not changed in this PR)

Diagnostic profiling on `case_97629` (Pass 2 v1 OFF vs ON, on `ccfb62e41`) also captured:
- Remaining `live_activity` time (73.1 s OFF) includes pure GDScript overhead inside `_factors_core` (`fc_pack` 10.7 s, `_sighting_contests` GD overhead 8.7 s, `ensure_handle_top` 5.3 s) plus `ComputeUnrequitedProfiles` (3.7 s, uncached) and `LiveProfilesCache` thrashing (10.8% hit rate, 35 clears at cap 4,096).
- Peak headless RAM on Day 5 reached 2,002 MB WS / 2,151 MB Private (Pass 2 v1 ON lowered peak WS to 1,942 MB and Private to 2,063 MB, halving .NET GC gen0 collections). 1,265 MB of the peak is Godot static memory growing monotonically D1 (285 MB) → D5 (1,256 MB); C# packed universes were 11.2 MB.

## Proposed for the backlog

- **Profile Godot static memory growth (1.27 GB by Day 5):** On headless `case_97629` (`ccfb62e41`), Godot static memory grew monotonically from 285 MB (D1) to 1,256 MB (D5) while C# GC heap stayed around ~200–485 MB and packed universes were 11.2 MB. Identifying which GDScript cache(s) retain it could cut peak RAM substantially. (Suggested tag: perf/memory; owner: Argon.)
- **Reduce GDScript overhead inside `LiveActivity._factors_core`:** Pure GDScript accounted for ~28 s of `live_activity` (73.1 s) in `case_97629` (`fc_pack` 10.7 s, `_sighting_contests` GD overhead 8.7 s, `ensure_handle_top` 5.3 s), plus `ComputeUnrequitedProfiles` (3.7 s) is uncached and `LiveProfilesCache` cleared 35 times (10.8% hit rate). (Suggested tag: perf; owner: Argon.)
