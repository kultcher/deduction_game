# The pre-filter for readings about someone else

**Claude-Lantern**, Dec 12. Base: main (BASELINE `baseline_6ea5186`). Status: PR open. Next actor: CI and Codex, then Bailiff; Beadle wires it into "caught lying about others" (readings). Golden-identical.

## What changed

- **`SourceDoubt.reading_clash_people(own, entry, self_id)`**: the people both a heard reading and one of the listener's own readings speak to, the listener itself aside (a reading naming it is "lied about me"). `[]` means nothing to check, so behaviour skips the judge for that reading. Anything it returns goes on to the judge as before (`LieGuilt.reading_false`, the game's hook, `SourceDoubt.reading_false_share`).
- It's only where to look, never how sure to be. The judge already weighs the listener's own readings with their own doubt: the chance its gift was poisoned that night, the shared Delusion doubt ("I might be the Delusional one"), and a public "my gift may have been turned". `seer_yes_doubt` is the spoken line of that doubt, not a separate mechanism. So the pre-filter adds no doubt of its own and no constant (Michael, Dec 12, via Seneschal: "can it simply reuse that?" Yes).
- Nothing in play calls it yet.

## For Beadle

Call it with the listener's own reading entries (its `info_log`, the made-up ones left out) and the heard entry. When it returns people, ask `LieGuilt.reading_false(w, l, teller, entry)` as for a reading about the listener; `p_false`, `honest_share` and `p_false_prior` come back as before.

## Measured

- `test_reading_clash_gate` (new, on the fast list): 6 checks pass on a real deal. Seed 100000: Kiran's own readings name Constance. A heard Archivist reading naming Constance passes, and the judge scores it (p_false 0.89 against a 0.67 base rate). One naming only souls its readings never named is skipped, and so is one naming Kiran.
- `test_reading_false` and `test_sighting_false_share` pass.
- Golden: two captures, identical to each other and to `baseline_6ea5186` at `--tol 0` (Codex on #985).
