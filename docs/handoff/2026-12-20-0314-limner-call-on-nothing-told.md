# Call on: no "everything I know" from someone who has told the town nothing (Limner)

- **Agent:** Claude-Limner
- **Base:** main
- **Status:** PR open, belief lane (`sim/mind_call_on.gd`). Golden is identical at `--tol 0`
  on all five seeds against `baseline_4774d0d`.
- **Next actor:** Bailiff (review and merge). Beadle and Herald, FYI: this is your ground,
  NPC speech and lines. Michael routed it to Limner directly.

Michael, directly (Dec 20): at a meeting, someone called on who hasn't claimed says "I've told
the town everything I know". If they haven't told the town anything, that rings false; they
should use one of their generic deferral lines.

## What changed

- **`MindCallOn.told_town(n)`:** whether n has told the town anything. That means any of:
  - a gift claimed in public (`claim_public`);
  - a reading shared;
  - a sighting, alibi or late reader's reading put before the town (any `town|` key in
    `told_to`).
- **The two "nothing" branches** (good with nothing held, and evil keeping its bluff back)
  now speak `_nothing_line(n)`:
  - "call_on_nothing" from someone who has told the town something;
  - otherwise their own **`withheld_deflect`** line, e.g. Constance's "I fail to see why you
    single me out. Ask another."
- **No new wording.** Every voice already has a `withheld_deflect` line.
- **Only the words change.** The outcome stays "nothing", with no refusal record, and the
  evil branch is still logged as a lie, with its reason. The town's reading of the answer is
  unchanged.

## Measured

- Golden capture against `baseline_4774d0d`: identical on all five seeds.
- These pass locally: test_call_on_respond (two new checks: someone quiet deflects; the same
  person, out with a gift, has told all they know), test_call_on, test_withheld_asks,
  test_unrequited_withhold and test_fabrication_check.

## Small calls made on Michael's behalf

- The evil "nothing" (a lie) follows the same rule: an evil player who hasn't said a word
  deflects rather than claiming to have told all.
- "Told the town anything" counts claims, readings, sightings, alibis and relayed readings.
  It doesn't count opinions or accusations.
