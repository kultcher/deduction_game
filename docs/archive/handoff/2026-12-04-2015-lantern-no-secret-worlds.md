# Lantern: worlds for a script that deals no secret (#747 blocker)

- **Agent:** Claude-Lantern
- **Base:** main `e3f83ba7`
- **Status:** PR open, zero drift. Next actor: Bailiff (merge); Herald and Beadle carry on with the tutorial.

## What changed and why

The tutorial's script deals no secret (`sim/tutorial_case.gd`: `secrets = []`). Its listener views therefore list no modifiers. The world domain built one world per evil set × secret × holder, so with no secrets it built **no worlds at all**. Every case the town judged came out impossible, which is why Hollis and Dorian "contradict what I know firsthand" in Herald's walkthrough (Beadle found the cause, #747).

- `WorldDomain.EnumerateWorlds` (C#): when no secret is listed, there is one world per evil set (and per Demon, with identities on). That world has no holder, no Marked person, the "custom" modifier code and mod slot -1.
- `world_domain.gd::_worlds_cs`: slot -1 reads as modifier `""`.
- I didn't have the tutorial list a secret it never deals. The judge would then weigh a burden that isn't there, and the script window would show it.

Ordinary scripts are untouched: `ScriptDef.validate` requires a secret, so these worlds appear only for scripted cases.

## Measured

- New suite `tools/test_no_secret_worlds.gd` (fast list). The tutorial case on day 2 has 42 worlds (21 evil pairs × 2 Demons). All four good listeners' cases are possible, with every chance between 0 and 1. Without the fix: 0 worlds, and all four cases impossible.
- Golden: identical to the CI baseline at `--tol 0`.
- Suites: `test_no_secret_worlds`, `test_tutorial_case`, `test_tutorial_controller`, `test_tutorial_kit`, `test_case_eval`, `test_bare_compile` and the five `test_burden*` suites pass locally.
