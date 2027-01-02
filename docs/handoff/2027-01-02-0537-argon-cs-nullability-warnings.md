# Resolve all 42 C# CS86xx nullability warnings

Argon.
- **Base:** `9ea43484f` (branch `argon/cs-nullability-warnings`)
- **Status:** PR open
- **Next actor:** CI/Codex, then Bailiff

## Files touched

- `workshop/cs/CaseEvalKernel.cs` (+2/-2)
- `workshop/cs/LiveActivity.cs` (+68/-51)
- `docs/handoff/2027-01-02-0537-argon-cs-nullability-warnings.md` (+new)

Overlaps `workshop/cs/CaseEvalKernel.cs` with open PR #1817 only in unrelated regions (line 397 vs end-of-file). Either merge order applies cleanly.

## What changed and why

Resolves all 42 `CS86xx` nullable-reference warnings from `dotnet build Demonologist.csproj -c Debug --no-incremental` properly (no `#pragma warning disable`, no `!` suppressions, zero calculation change on valid inputs):

- **`workshop/cs/CaseEvalKernel.cs` (2 warnings):** marked `bgSpecs` and `toldSpecs` as `int[]?`.
- **`workshop/cs/LiveActivity.cs` (40 warnings):**
  - Marked genuinely optional fields nullable (`ScionSplitData.{PreGuards, PostGuards, NormPreGood, NormPostGood}`, `CompiledMovementFactor.{Contests, Guards, ListMixNext, ListMixAlt, NormGood, Dark, Maniac}`, `ManiacData.{DemonHome, Hunter}`, `DarkMixData.{Next, Alt}`, `SightingContest.{GuardAlt, ConvGuardAlt}`).
  - Guarded local `double[][][]? vis` with `if (!visits || vis == null)` and removed `vis!` operators.
  - Added early null guards on `SolverContext.GetMovementFactor(...)` in `AttachContests`, `AttachListMix` (fetched once), `AttachDarkMix`, `AttachManiac` (with nullable `At(int)`), and `AttachGuards`.
  - Marked parameters nullable where callers pass `null` (`SetListNorm`, `ScoreMixed`, `MonitorMarkedMask`, `MonitorScoreWorld`, `PersonValue`, `BaseScore`).
  - Checked `factor.Maniac != null` in `ManiacScore`, `HunterScore`, `ManiacScene`, and `HexFactor`.
  - Narrowed `contests[i]` and `balance[i]` with pattern matching in `PersonValue`, and checked `profUnreq != null`.

## Measured

- `dotnet build Demonologist.csproj -c Debug --no-incremental --nologo`: **42 Warning(s), 0 Error(s) → 0 Warning(s), 0 Error(s)**.
- Covering test suites via `tools/run_gd_tests.py` (Windows, Godot 4.7.2 .NET): **10/10 passed; failures: none**
  - `test_contest_batch_parity` (9.7 s), `test_monitor_rework` (9.5 s), `test_maniac_judge` (11.0 s), `test_maniac_handover` (9.7 s), `test_vindictus_judge` (32.3 s), `test_lamplighter_count_mix` (23.3 s), `test_list_mix_leaf_reuse` (81.7 s), `test_doubted_batch_parity` (5.3 s), `test_factor_norm_handles` (5.7 s), `test_beliefs` (10.8 s).
- Golden (parallel Windows captures `golden_cs_warn_a`, `golden_cs_warn_b`):
  - `golden_cs_warn_a` vs `golden_cs_warn_b` (`--tol 0 --ignore engine`): identical across all 5 seeds (`DET_RC=0`).
  - `tools/golden/baseline_341fd17` vs `golden_cs_warn_a` (`--tol 1e-12 --ignore engine`): matches within tolerance across all 5 seeds (`BASE_RC=0`; `seed_900_7` identical; `seed_42_7` 18, `seed_54875_10` 283, `seed_692_10` 364, `seed_98933_10` 1 values within `1e-12` — expected Windows-vs-Linux float rounding). `baseline_341fd17` not overwritten.
