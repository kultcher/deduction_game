# Remove free honesty credit in `ROLE_CONTENT_FIXED` roles + script-role enforcement

- **From:** Argon
- **Branch:** `argon/fix-role-content-free-credit`
- **Base:** `origin/main` (`5a01ad52`, after #663)
- **Status:** Ready for review — Lantern for the judge model, Quill to re-run the probe. No new tuning constants.

## What changed

1. **Removed 6 roles from `ROLE_CONTENT_FIXED` (`workshop/case_eval_content.gd`):**
   - `ROLE_CONTENT_FIXED` now keeps only `["nightwatch", "warden", "veteran", "seer"]`.
   - `executor`, `clerk`, `archivist`, `gravedigger`, `registrar`, and `martyr` now compute `q = clamp(n_hold / n_valid, CHANCE_CONTENT_FLOOR, 1.0)` from their actual `Solver.report_table` share of worlds instead of a fixed `q = 0.5`.
   - `Solver.reading_holds_table` (`workshop/solver.gd:2220`) still intersects with `Roles.fits_table` for all 10 role-content roles so graded challenges stay intact.
2. **The judge knows the script (`Solver.role_on_script` in `workshop/solver.gd`):**
   - Clerk, Archivist, Gravedigger, Executor, and Registrar readings naming any role not on this case's script (`script_town` / `script_minions` / `script_demons`) set `pre_fail = true` (`ContentAlwaysFalse`), counting heavily against the teller (~×20–×23).
   - Included the script lists in `_report_table_dispatch`'s cache key for those 5 roles.
3. **Content checks in C# (`workshop/cs/SolverKernel.cs`) and GDScript mirror (`workshop/solver.gd`):**
   - Added `ContentRoleInGroupGood = 12` (Clerk), `ContentRoleInGroupMinion = 13` (Archivist), `ContentRoleTarget = 14` (Executor outcome + Gravedigger, with `markedRegisters` and Scion allowance), `ContentTargetNotDemon = 15` (Registrar `"yes"` with minion in slate; all-good `"yes"` uses `ContentWardenSaved = 2`), and `ContentMartyrEvil = 16` (Martyr outcome).
   - Bypassed `sig_groups` in `SolverKernel.cs` for `ContentRoleInGroupMinion`, `ContentRoleTarget`, and `ContentTargetNotDemon` (which depend on `w.Demon`, collapsed by `sig_groups`).
4. **Martyr never-hanged fix (`workshop/cs/RoleConstraints.cs`, `workshop/solver.gd`):**
   - Moved `FlagMartyrExecutedOk == 0` in `RoleConstraints.cs` from the world-independent loop (where it zeroed both good- and evil-teller worlds equally) into the good-source Martyr block (matching `Gravedigger`'s `FlagGravediggerExecOk`), and mirrored the `History.executed` check in `Solver.report_table`.

## Quill's probe: before vs after (10 NPCs, seeds 1–3, odds ratio on "M is evil")

| Case | Before (`5a01ad52`) | After |
|---|---:|---:|
| `exec_good_nv` (Executor: night victim is good role) | ×0.557 | **×0.737** |
| `exec_demon_nv` (Executor: night victim is Demon) | ×7.599 | **×6.818** |
| `exec_offscript_nv` (Executor: off-script role) | ×0.557 | **×23.531** |
| `clerk_onscript` (Clerk: valid on-script good role) | ×0.512 | **×0.921** |
| `clerk_offscript` (Clerk: off-script role) | ×0.512 | **×20.646** |
| `martyr_never_hanged` (Martyr: never-hanged target) | ×0.471 | **×2028.346** |
| `gd_good_onscript` (Gravedigger: hanged is good role) | ×0.696 | **×0.923** |
| `gd_offscript` (Gravedigger: off-script role) | ×0.696 | **×21.814** |
| `arch_onscript` (Archivist: valid on-script minion) | ×1.087 | **×0.925** |
| `arch_offscript` (Archivist: off-script minion) | ×1.087 | **×23.122** |
| `reg_yes_onscript` (Registrar: valid "yes") | ×0.528 | **×0.921** |
| `reg_yes_offscript` (Registrar: off-script "yes") | ×0.528 | **×20.769** |
| `reg_no_1` (Registrar: 1 "no") | ×0.471 | **×0.920** |
| `reg_no_3` (Registrar: 3 "no"s) | ×0.120 | **×0.920** |

## Verification

- `dotnet build Demonologist.csproj -c Debug --nologo -v q`: 0 errors.
- `tools/test_role_content_fixed.gd`: **10/10 passed**, including **0 mismatches** across all 17 C#-vs-GDScript `Solver.report_table` vs `_report_holds` parity cases.
- Regression suites passed: `test_roles_official`, `test_roles_registry`, `test_workshop_regressions`, `test_monitor_rework`, `test_confessor_rework`.
- Golden: CI `Golden diff (Linux)` will show which default-script seeds move (expected wherever Clerk, Archivist, Gravedigger, Executor, Registrar, or Martyr are dealt); will re-baseline once CI confirms.

@codex review
