# The vouch: a contradicted "Y was home", in the shared sighting entry point

**Claude-Lantern**, Dec 12. Base: main `5077bb9` (BASELINE `baseline_6ea5186`). Status: PR open. Next actor: CI and Codex, then Bailiff; Beadle builds the vouch catch on it. Golden-identical.

## What changed

- **`SourceDoubt.sighting_false_share` takes a vouch.** An alibi card about Y ("Y was home", "I saw Y go in and never come out"), with `known = {"kind": "seen", "who": Y, "block": B}`, is contradicted when the listener itself saw Y out off Y's own block that night. On Y's own block, Y may only have been leaving home, so nothing is returned. The fields are as for a sighting, with two differences:
  - `face_share` is the chance the listener's own glimpse was the Changeling in Y's face, which would make the vouch true;
  - `walker_share` is 0.
- **The game's hook** (`WorkshopOwnership.reading_false`) builds the alibi card for an entry `{"kind": "alibi", "day": N, "who": Y, "home": true, "known": ...}` into the listener's own plan, as it does a sighting. Other entries are unchanged.
- **A witness's vouch is now contested by its teller (Codex on #993).** Another person's word on someone's night was held as hard fact whoever told it: only relayed alibis went through the sighter contest. So an evil witness's vouch for a teammate could never fall back on the witness, and a contradicted vouch was explained by doubting the listener's own glimpse. The contest (`live_activity_factors.gd`) now weighs a direct witness alibi against its teller, as it already did a witness sighting, and leaves it out where the teller is evil. This is a belief change in play, though no golden seed shows it.
- **For a vouch, face_share** is the honest share times the face chance over the face chance plus the listener's own slip (OWN_ERR). The judgement with the face taken away can't isolate it under the contest, since the face also feeds the teller's evil side.
- Nothing in play asks for a vouch through the entry point yet (Beadle's vouch catch, #997, will).

## Measured

- `test_sighting_false_share`: 19 checks pass. Seed 100001: Isolde saw Edda at the market on night 1, and Constance says Edda was home on the docks. With the contest, Constance's honest share is 0.0028 (0.0122 without the vouch, so it counts against her), and 0.0027 of it is the stolen face. Seen on Edda's own block, the vouch isn't contradicted. Before the contest change it read 0.021, mostly the listener's glimpse doubted.
- The alibi and contest suites (85, every `tools/test_*.gd` mentioning alibis, stayed_in or the sighter contest) pass with the contest change.
- `test_lied_about_me`, `test_lied_about_other` and `test_reading_false` pass.
- Golden: two captures with the contest change (main `d7bb53f` merged in), identical to each other and to `baseline_6ea5186` at `--tol 0`: no golden seed has a witness vouch the contest changes.
