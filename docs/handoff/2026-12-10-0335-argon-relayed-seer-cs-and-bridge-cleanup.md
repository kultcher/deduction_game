# Dec 10, 2026 — Argon: vectorize relayed Seer weights in C# and retire dead SolverBridge modes

**Signed:** Argon  
**Base:** `origin/main` at `0045e479` (`Merge pull request #895 from kultcher/claude/vagabond-wiki-revamp`)  
**Status:** PR open (belief lane).  
**Next actor:** CI / Codex, **Lantern** (zero-drift review of `CaseEval._fits_over` / `RoleConstraintsKernel`), then **Bailiff** to merge once green.  

## What changed and why

Two zero-drift C# solver polish items (`BACKLOG_POLISH.md` Audit Item 7 `[decided]`, plus `BACKLOG.md` Release readiness #11 bullet 1):

1. **Vectorized relayed Seer (`testimony_only`) Red Herring weights in C# (Audit Item 7):**
   - Added `RoleConstraintsKernel.RelayedSeerWeights(long[] packedWorlds, int[] cardSpecs, int allMask, double defaultErr)` in `workshop/cs/RoleConstraints.cs`, plus `SolverBridge.RoleRelayedSeerWeightsByHandle` in `workshop/cs/SolverBridge.cs`.
   - Replaced the per-class GDScript loop inside `CaseEval._fits_over()` (`workshop/case_eval_classes.gd`) with a single batch call `_relayed_seer_weights_cs(...)` using the existing `cc_reps_handle` / `sub_idx` handle path (or `SolverBackend.pack_worlds` fallback when `u_handle < 0`), preserving `Solver.source_valid` (curse-window conversion at statement time), `SeerRhWeight`, and `DEFAULT_ERR` fallback semantics.
   - Added `_test_relayed_seer_weights_cs_parity()` in `tools/test_anonymous_relay_model.gd` verifying exact 0.0 diff against the reference GDScript calculation across all worlds (including Revenant curse conversion, `1.0`, partial Red Herring weights, and `DEFAULT_ERR`, across handle-full, handle-subset, and fallback paths).

2. **Retired dead `ModeGdscript` / `ModeVerify` scaffolding (`workshop/cs/SolverBridge.cs`, `workshop/solver_backend.gd`):**
   - Removed unused `ModeGdscript`, `ModeCsharp`, `ModeVerify`, `_mode`, `_verifyCalls`, `_verifyMismatches`, `GetMode()`, `SetMode()`, `GetModeName()`, `GetVerifyCalls()`, `GetVerifyMismatches()`, the `_cs_bridge.SetMode(1)` call in `SolverBackend._bridge()`, and the six unused `Verify*` scalar/int/byte comparator helpers (`C# is the only solver`).
   - Kept `VerifyFloat64Buffer` as a stateless 0-ULP comparator for `tools/test_csharp_slice_c0.gd`.

## Measured
- `dotnet build Demonologist.csproj -c Debug --nologo -v q`: **0 errors**.
- **7/7 workshop suites passed** via `python tools/run_gd_tests.py`: `test_anonymous_relay_model` (including the new 0-diff parity test), `test_mechanics_relays`, `test_beliefs`, `test_case_eval`, `test_connections_cache`, `test_roles_dead`, `test_confessor_rework`.
- *(Note: `test_csharp_slice_c0` hit the pre-existing Windows `.NET Math.Exp(2.1)` vs MSVC 1-ULP difference at `EvalMathBatch_Tol0[152]`; `C0b` self-test and `EvalLerpfBatch_Tol0` passed.)*
- **Golden determinism (two parallel captures):** `--tol 0 --ignore engine` **identical** across all 5 seeds (`seed_42_7`, `seed_54875_10`, `seed_692_10`, `seed_900_7`, `seed_98933_10`).
- **Golden drift vs `tools/golden/baseline_746342d`:** `--tol 1e-12 --ignore engine` **matches within tolerance** across all 5 seeds (`BASELINE` left untouched for Linux CI `--tol 0`).

## Proposed for the backlog
None (Audit Item 7 and Architecture cleanup bullet 1 completed).
