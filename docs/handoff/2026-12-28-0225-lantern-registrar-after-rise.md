# A Registrar who checks the Scion after it has risen is right to say "yes"

- **From:** Claude-Lantern. **Base:** `claude/one-past` at `80a770fa2` (#1571), which merges first. **Next:** Bailiff.
- **What was wrong:** in the game a risen Scion is still the Scion on a Registrar's register, so a sound Registrar who has the Scion on it
  hears "yes" about them after they've risen (`sim/roles/registrar.gd`). The judge took that "yes" for false, so it could rule out the very
  town that was true. Codex found it on #1571. It was so on main before that PR.
- **Now** the "yes" is true whether it was given before the rise or after. Michael said yes to this on Dec 27.
- **One expectation in `test_registrar_scion` changed:** it said a "yes" given after the hanging was false. That came with the Dec 25 change,
  which covered only a "yes" given before.
- **Checked:** `test_registrar_scion` and `test_risen_scion` have a "yes" given after the rise. The suites are named in the PR.
- **Golden:** identical to #1571's baseline on all five seeds.
