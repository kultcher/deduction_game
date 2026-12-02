# 2026-12-02 23:22 UTC — Argon — Unrequited counted in night-walker deal band

- **Base:** `a3aa0af3` (`argon/unrequited-walker-band`, branched from `main`)
- **Status:** PR open (needs Linux golden re-baseline from CI after CI completes)
- **Next actor:** CI / Codex, then Bailiff (or Argon pulling `golden-linux` once CI finishes)

## What changed and why

In sweep `#46827664616`, Unrequited showed a `+7.7` pt (`10_bot`) / `+5.7` pt (`10_passive`) win-rate lift. Because `UNREQUITED_VISIT_CHANCE = 1.0`, its holder walks every night, yet `ScriptDef.deal_ok` did not count Unrequited toward `night_walkers_in_play` (effectively adding an extra walker outside `[2, 4]` at 7 NPCs / `[3, 5]` at 10 NPCs).

- `sim/script_def.gd`: Added `WALKING_SECRETS = ["unrequited"]` and updated `ScriptDef.deal_ok(roles, count, secret = "")` to add `+1` toward `night_walkers_in_play` when the dealt secret is in `WALKING_SECRETS`.
- `sim/world.gd`: Pick the dealt burden in `_pick_secret_mod()` before `_assign_roles()` using an independent seeded `RandomNumberGenerator` (`hash([seed_value, "secret_mod"])`, matching `sim/burdens.gd` so `_assign_roles()`'s RNG stream is undisturbed for non-Unrequited deals), pass `dealt_secret` into `_assign_roles(dealt_secret)` -> `ScriptDef.deal_ok`, and pass the chosen burden into `_assign_secret_mod(chosen)`.
- `tools/sweep_record.gd`: Count `secret in ScriptDef.WALKING_SECRETS` in `night_walkers_dealt` and pass `secret` to `ScriptDef.deal_ok` for `deal_fallback`.
- `tools/test_case_script.gd`: Include `WALKING_SECRETS` in the dealt night-walker band check and add explicit unit + forced-Unrequited deal checks across 7- and 10-NPC towns.

## Measured

- **Suites passed (`4/4`):** `test_case_script` (16.9 s), `test_beliefs` (4.9 s), `test_burden_unrequited` (4.9 s), `test_burden_unrequited_walk` (3.6 s); earlier full burden/script batch (`test_case_script`, `test_burden_unrequited`, `test_burden_unrequited_walk`, `test_unrequited_counterclaim`, `test_unrequited_no_accuse`, `test_unrequited_withhold`, `test_own_burden_knowledge`, `test_burden_corroboration`, `test_burden_ill_omened`, `test_connections`, `test_roles_secrets`) also passed.
- **Golden (`baseline_9d29353` -> Windows capture):** Diverges at `record 0` (meta `rng`) on all 5 seeds because removing `pick(case_script.secrets)` from `world.rng` into `_pick_secret_mod()`'s seeded draw shifts post-secret `world.rng` state (`fallbacks: []` on all 5 seeds; `42`: Day 2 good win, `692`: Day 3 good win, `54875`/`900`/`98933`: Day 4 in-progress). Needs Linux `golden-linux` baseline committed from CI (`--tol 0`).

**Signed:** Argon
