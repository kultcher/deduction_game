# 2026-12-02 23:22 UTC — Argon — Unrequited counted in night-walker deal band

- **Base:** `a3aa0af3` (`argon/unrequited-walker-band`, branched from `main`)
- **Status:** PR open (`11/11` targeted suites green, zero-drift against `baseline_9d29353` at `--tol 1e-12`)
- **Next actor:** CI / Codex, then Michael / Bailiff (zero-drift; can merge independently of the golden queue)

## What changed and why

In sweep `#46827664616`, Unrequited showed a `+7.7` pt (`10_bot`) / `+5.7` pt (`10_passive`) win-rate lift. Because `UNREQUITED_VISIT_CHANCE = 1.0`, its holder walks every night, yet `ScriptDef.deal_ok` did not count Unrequited toward `night_walkers_in_play` (effectively adding an extra walker outside `[2, 4]` at 7 NPCs / `[3, 5]` at 10 NPCs).

- `sim/script_def.gd`: Added `WALKING_SECRETS = ["unrequited"]` and updated `ScriptDef.deal_ok(roles, count, secret = "")` to add `+1` toward `night_walkers_in_play` when the dealt secret is in `WALKING_SECRETS`.
- `sim/world.gd`: Keep the original `_assign_roles()` -> `_assign_relationships()` -> `_assign_secret_mod()` order and `world.rng` burden draw intact so existing deals stay identical unless `k in ScriptDef.WALKING_SECRETS` overflows `ScriptDef.deal_ok(dealt_roles, n_npcs, k)`; only then reset role fields and redraw `_assign_roles(k)` within the tighter band (and reshuffle good candidates for placement).
- `tools/sweep_record.gd`: Count `secret in ScriptDef.WALKING_SECRETS` in `night_walkers_dealt` and pass `secret` to `ScriptDef.deal_ok` for `deal_fallback`.
- `tools/test_case_script.gd`: Include `WALKING_SECRETS` in the dealt night-walker band check and add explicit unit + forced-Unrequited deal checks across 7- and 10-NPC towns.

## Measured

- **Suites passed (`11/11`):** `test_case_script` (17.0 s), `test_beliefs` (5.1 s), `test_burden_unrequited` (4.8 s), `test_burden_unrequited_walk` (3.7 s), `test_tutorial_controller` (8.1 s), `test_connections_core` (49.5 s), `test_public_view_hangings` (6.4 s), `test_workshop_tuning_probe` (6.2 s), `test_defence_repeats` (5.8 s), `test_playtest_23973` (4.6 s), `test_workshop_regressions` (7.8 s).
- **Golden (`baseline_9d29353` vs Windows capture, `--tol 1e-12 --ignore engine`):** Zero-drift on all 5 golden seeds (`42`: 124 records, `54875`: 350, `692`: 200, `900`: 189, `98933`: 355). Do **not** overwrite `BASELINE` on Linux.

**Signed:** Argon
