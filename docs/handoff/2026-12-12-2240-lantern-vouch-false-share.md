# The vouch: a contradicted "Y was home", in the shared sighting entry point

**Claude-Lantern**, Dec 12. Base: main `5077bb9` (BASELINE `baseline_6ea5186`). Status: PR open. Next actor: CI and Codex, then Bailiff; Beadle builds the vouch catch on it. Golden-identical.

## What changed

- **`SourceDoubt.sighting_false_share` takes a vouch.** An alibi card about Y ("Y was home", "I saw Y go in and never come out"), with `known = {"kind": "seen", "who": Y, "block": B}`, is contradicted when the listener itself saw Y out off Y's own block that night. On Y's own block, Y may only have been leaving home, so nothing is returned. The fields are as for a sighting, with two differences:
  - `face_share` is the chance the listener's own glimpse was the Changeling in Y's face, which would make the vouch true;
  - `walker_share` is 0.
- **The game's hook** (`WorkshopOwnership.reading_false`) builds the alibi card for an entry `{"kind": "alibi", "day": N, "who": Y, "home": true, "known": ...}` into the listener's own plan, as it does a sighting. Other entries are unchanged.
- Nothing in play asks for a vouch yet (Beadle's vouch catch, approved by Michael on Dec 12, will).

## Measured

- `test_sighting_false_share`: the vouch checks pass, with 16 checks in all. Seed 100001: Isolde saw Edda at the market on night 1, and Constance says Edda was home on the docks. Honest share 0.021, of which 0.017 is the stolen face. Seen on Edda's own block, the vouch isn't contradicted. Through the hook: honest 0.024, face 0.019.
- `test_lied_about_me`, `test_lied_about_other` and `test_reading_false` pass.
- Golden: two captures, identical to each other and to `baseline_6ea5186` at `--tol 0`.
