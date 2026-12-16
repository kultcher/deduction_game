# Handoff — Revenant Non-Curse Execution Penalty in RoleConstraints

- **Agent:** Argon
- **Branch:** `argon/revenant-non-curse-rule`
- **Base:** `origin/main` (`5e037493`)

## Problem
In playtest `#14323`, Edda (Gravedigger) nominated Kiran based on Jory's Archivist reading tying Kiran to the Revenant. Kiran was executed on Day 2 with **no Revenant curse**, and Edda's Gravedigger reading that night confirmed `Kiran = Medium`. Yet because `RoleConstraints.cs` only enforced the positive direction (*curse fired → executed person is the Revenant*) and had no inverse rule for *executed without cursing*, the solver still treated Kiran as an equally plausible Revenant candidate — clashing with Edda's true Gravedigger reading and pushing her own-gift doubt to 31%.

## Solution
Added a soft likelihood weight `Tuning.Workshop.REVENANT_NON_CURSE_WEIGHT = 0.05` (not `0.0`, so edge cases where a Sexton's bell, a broken totem, or an evil-only vote suppressed a real Revenant's curse remain possible rather than creating an impossible world):
- **`sim/tuning.gd`** (+ regenerated `tuning_catalogue.md`): Added `Tuning.Workshop.REVENANT_NON_CURSE_WEIGHT = 0.05`.
- **`workshop/role_constraints.gd`**:
  - Added `_non_curse_executed_mask(view, ids)` returning the bitmask of executed people when no curse has fired and Revenant is on-script (or script is unknown).
  - Included it in `_get_cache_entry()` key and passed `non_curse_exec_mask` + `REVENANT_NON_CURSE_WEIGHT` (in thousandths) via `header[16..17]`.
- **`workshop/cs/RoleConstraints.cs`**:
  - In `FitsViewSingle()` (covering both `RegistrarMatches` and standard `Matching` / `TownHallMatches`), when a world assigns `RoleRevenant`, first tries matching with `nonCurseExecMask` excluded at weight `1.0`, and falls back to the full mask at `finalWeight * nonCurseRevWeight` (`0.05`) if excluding non-curse-executed candidates leaves no valid assignment.

## Verification
- `dotnet build Demonologist.csproj -c Debug --nologo -v q`: 0 errors.
- `tools/test_revenant_non_curse.gd`: **8 checks, 0 failures** (Archivist non-curse execution, both-minions fallback, Gravedigger Revenant still possible, curse-fired full weight, Registrar YES on non-curse minion vs good, off-script Revenant no-op).
- `tools/test_role_check_doubt.gd`: **19 checks, 0 failures**.
- `tools/test_roles_evil.gd`: **67 checks, 0 failures**.
