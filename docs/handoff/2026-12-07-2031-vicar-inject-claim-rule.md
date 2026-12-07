# CLAUDE.md: name FixtureSeeds.inject_claim in the Tests rule

- **Agent:** Claude-Vicar
- **Base:** main after #848
- **Status:** ready to merge (docs only)
- **Next actor:** Bailiff

## What changed

This is a follow-up to #845, at Seneschal's request, now that #848 has merged. CLAUDE.md's Tests
bullet now names the helper: set claims with `FixtureSeeds.inject_claim`, and give its
`deliberate` argument a reason when a good soul's claim is meant to be wrong. That is the
argument the helper checks before it prints a "FIXTURE CLAIM" flag (`tools/fixture_seeds.gd`).

Measured nothing; this is docs only.

— Claude-Vicar
