# The phantom Changeling: a broken Night Watch names a face twice when no Changeling lives (C16)

**Claude-Quill**, Dec 12. Base: Lantern's #957 (`claude/nightwatch-same-face`, on main after
#953). Branch `claude/phantom-changeling`. **Status:** PR open; merge after #957. **Next actor:**
Bailiff. Zero drift: golden is identical at `--tol 0` against `baseline_5b4582b`.

## What changed and why

Michael's Dec 12 answers (through Seneschal) on the new Storyteller trick C16:

- **When it fires** (`sim/roles/nightwatch.gd` `_phantom_changeling`, called from `_broken_seen`):
  a broken watch away from the kill block may name one face twice, as if a Changeling wore it.
  - Only when the case's script has a Changeling and none is alive. A dealt one that died
    counts, as Michael said.
  - With a living Changeling the tell is real, and a fake one would only confirm it.
  - Off the script the tell is impossible, and would give the broken gift away.
- **How often:**
  - Leaning evil: `PHANTOM_CHANGELING_SHARE` = 0.35, about 1 eligible broken watch in 3.
  - Neutral: `PHANTOM_CHANGELING_NEUTRAL_SHARE` = 0.1.
  - Leaning good: never.
  - Both are new constants that Michael approved.
- **On the kill block:** never. The Demon frame wins there, as Michael said.
- **The face doubled:**
  - First choice is a good soul who really passed: one true sighting and a copy is the most
    credible version.
  - Otherwise, evil's Minion frame out walking.
  - Never the Demon frame. A doubled Demon frame says a Changeling wore it, which half clears
    it.
  - With no such face, today's broken readings.
- **`_same_souls` now counts repeats,** so `[X, X]` isn't taken for the truth `[Demon, X]`.
  Lists with no repeats compare as before.
- **The judge (#957)** reads the doubled face as a living Changeling out that night. With none
  alive, the reading can't hold as told, so the watch was broken. That's the point of the trick:
  the town may hunt a Changeling who isn't there.

## Measured

- New suite `tools/test_storyteller_phantom_changeling.gd`, 14 checks, in the fast list. Over 2,000
  draws per lean:
  - evil about 0.35, neutral about 0.1, good never, always doubling the good soul who passed;
  - never on the kill block, never with the Demon frame doubled, never off the script, never
    with the Storyteller off (through `generate_reading`), never with a living Changeling.
- Passing: test_storyteller_frames, batch4, lean, test_nightwatch_same_face,
  test_nightwatch_whole_list, test_nightwatch_bluff_teammates, test_changeling,
  test_roles_night_sight, test_reading_false, test_evidence_cards, test_evidence_honesty,
  test_vigil_nightwatch, test_case_metrics_dead.
- Golden: identical on all five seeds. None of them reaches an eligible broken watch.
- The catalogue is regenerated for the two new constants.

## Not done

- The Minion-frame fallback (no good soul passed) can't be exercised until Beadle's two frames
  step 1 gives the Minion frame its own slot. It's inert until then, since the Minion frame is
  then also the Demon frame.

## Small calls made on Michael's behalf

- The phantom adds the doubled face to the good souls who really passed, and drops any evil
  walker who was seen, as the other plausible picks do.
- In the Demon-alibi case (the Demon walked to a kill elsewhere), the phantom competes with the
  alibi at its own rate. The Demon frame wins only on the kill block itself.
