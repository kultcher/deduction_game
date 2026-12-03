# 2026-12-03 21:59 UTC — Argon: Archivist Marked registration & Registrar Night 0 slate guarantee

- **Base:** `0929f63f` (`origin/main`), branch `argon/archivist-marked-registrar-slate`
- **Status:** PR open (golden-moving; Windows `--tol 0` determinism verified, needs Lantern review and Bailiff Linux golden re-baseline against `tools/golden/baseline_86fb658`)
- **Next actor:** CI / Codex, **Lantern** (belief/solver review for Archivist Marked registration and Registrar Night 0 Delusion immunity), then **Bailiff** (Linux golden re-baseline against `tools/golden/baseline_86fb658` and merge)

## What changed and why

Following Michael's review to align Archivist and Registrar with the rest of the Minion-detecting / setup roles before Storyteller Phase 2:

1. **Archivist Marked registration (`marked_registers = true`):**
   - `sim/roles/archivist.gd`: Set `marked_registers = true`. When healthy and another non-evil NPC carries `"marked"` and `w.registers_evil(marked_npc)` triggers, `generate_reading()` adds `marked_npc.id` to `w.minion_ids` for the pick; if picked, names a random script Minion with `true: false` and `why: "a Marked soul reads as a Minion"`. Preserves identical RNG draws when no other NPC is Marked.
   - `workshop/role_constraints.gd`: Added `"archivist"` to `seer_flag()` so `world.marked` stays tracked when Archivist cards appear.
   - `workshop/cs/RoleConstraints.cs`: Preserved single-target (`groupMode != 0`, Gravedigger/Executor) Marked skipping at `0.30`; for pair mode (`groupMode == 0`, Archivist) when `!contentOnly` and a pair member is `world.Marked`, attempts non-mutating `AssignRole(readRoleId, groupMask & poolMask)` (saving/restoring slot state on failure) and falls back cleanly to Marked explanation (`markedRoleWeight *= 0.50`).
   - `workshop/cs/SolverKernel.cs` & `workshop/solver.gd`: Threaded `contentOnly` into `EvalReportContentWorld` / `_report_content` / `_report_content_impl` and gated Marked registration for `ContentRoleInGroupMinion` / `archivist` on `!contentOnly`, plus enabled `marked_reg` on `TestimRoleInGroupMinion` (`testim_shape == 2`). Graded `reading_holds_table` (`content_only = true`, `#142`) continues to require an actual Minion in the pair while live solving/beliefs accept Marked.

2. **Registrar Night 0 slate guarantee (remove Delusional all-out-of-play exception):**
   - `sim/roles/registrar.gd`: Removed the `if broken:` branch from `draw_slate()` and removed `slate_broken = (n.secret_mod == "delusional")` on Day 0 so even a Delusional Registrar always receives a legal Night 0 slate with `>= 1` in-play role (only Night 1+ checks can be mistaken).
   - `workshop/reading_challenges.gd`: Updated `cause_reaches("delusion", ...)` to delegate to `poison_reaches(...)` so neither Poison nor Delusion reaches an unrelayed Registrar Night 0 register (Night 1+ checks and Medium transmissions remain reachable).

3. **Tests updated & added:**
   - `tools/test_honest_mistake.gd`: Updated Night 0 Registrar Delusion check (`not RC.cause_reaches("delusion", reg0)` and `RC.cause_reaches("delusion", reg1)`).
   - `tools/test_roles_official.gd`: Updated Archivist fixture (`["d", "e"]` now fits via Marked `e`, `["b", "d"]` does not), added `Solver.solve` check for Archivist Marked pair, added sim loop confirming healthy Archivist registers Marked as Minion, and added multi-seed Delusional Registrar `draw_slate` `>= 1` in-play assertion.

## Measured

- **C# build:** `dotnet build Demonologist.csproj -c Debug --nologo -v q` -> `0 Error(s)`.
- **Targeted suites (`11/11` passed via `tools/run_gd_tests.py`):**
  - `PASS test_roles_official` (`8.9s`)
  - `PASS test_honest_mistake` (`5.5s`)
  - `PASS test_role_content_fixed` (`9.8s`)
  - `PASS test_player_failed_gift` (`5.9s`)
  - `PASS test_poison_self_doubt` (`64.6s`)
  - `PASS test_connections_core` (`55.4s`)
  - `PASS test_workshop_reading_challenges` (`7.1s`)
  - `PASS test_beliefs` (`4.7s`)
  - `PASS test_roles_registry` (`10.5s`)
  - `PASS test_case_script` (`15.5s`)
  - `PASS test_delusional_reading` (`4.3s`)
- **Golden verification (Windows captures; `tools/golden/baseline_86fb658` NOT overwritten):**
  - Parallel determinism: `golden_arch_1` vs `golden_arch_2` identical at `--tol 0 --ignore engine` across all 5 seeds (`seed_42_7`: 171 records, `seed_54875_10`: 358 records, `seed_692_10`: 200 records, `seed_900_7`: 189 records, `seed_98933_10`: 355 records).
  - Diff vs `tools/golden/baseline_86fb658` (`--tol 1e-12 --ignore engine`):
    - `seed_42_7`, `seed_692_10`, `seed_900_7`: match within tolerance.
    - `seed_54875_10`: diverges at record 1 (`dorian`, Day 1 phase 0; `dorian` is Archivist and initial suspicion on `greta`/`edda` shifts slightly because Marked in pair can now explain it), moving Greta's hanging from Day 2 to Day 3 (Day 4 phase 0 `over=false`, 358 records, 307 refreshes).
    - `seed_98933_10`: diverges at record 1 (`odette`, Day 1 phase 0; Demon `odette` bluffs Archivist so `vet/lift` moves `-0.016 -> -0.008`), same 355 records, 307 refreshes, Day 4 in-progress, and same executions (`dorian`, `bart`).

Signed: Argon
