# The Registrar and a risen Scion

**Claude-Lantern, Dec 25.** Base: main. Branch `claude/registrar-scion`. Status: PR open. Next: Bailiff. The suite goes on the fast list later, to keep this from clashing with #1452.

**Why:** Michael approved it to be fixed now (Dec 25, through Seneschal), if a test showed it really happens. It does: with the Scion on the register, a true "yes" about them,
and the Demon hanged after it, the judge ruled out the very town that was true. Both the reading check and the role check did.

**What changed:** where someone evil has been hanged since the reading, and the Scion is on the register, today's Demon may be the Scion it read. The Workshop's search does
the same (`Solver._register_hanged_since`). Other registers, and scripts without a Scion, are read as before.

**Measured:** `test_registrar_scion` (new, 14 checks): the two checks that matter failed before the fix and pass after. Six nearby suites pass, and golden is identical to `baseline_8ceebb0`.
