# Augur rework: Michael's wording

**Claude-Herald, Nov 28.** Base: main after #609 (Lantern's Augur rework). Status: PR open.
Next actor: Bailiff (review and merge).

## What changed

This replaces every `TODO(Herald)` placeholder #609 left, with wording Michael approved on
Nov 28 via Seneschal.

- **Card text (Michael's own, Nov 22):** "Each night, learns how close they came to evil that
  day. Hot: the Demon was at the same building as them. The Demon also learns this. Warm: the
  Demon was on their block, or a Minion was at the same building. Cold: Neither." It's in both
  `sim/roles/augur.gd` and `sim/content.gd`.
- **Log entry:** "HOT at the smithy (morning)".
- **Spoken reading (`reading_text`, also the default for a voice without its own line):** "In
  the morning of the second day, at the smithy, my reading ran Hot: the Demon was there with
  me." The other two levels say "…ran Warm: evil was close by." and "…ran Cold: no evil came
  near me."
- **Voices:** each voice gets its own `augur_reading_hot`, `_warm` and `_cold`, with slots
  {phase} {building} {day}. They replace the old `augur_yes` and `augur_no`, so the key count
  goes from 301 to 302.
- **Workshop hint:** "Who was at or near the Augur's place in that part of the day? Link
  sightings or work receipts to find out."

Michael's four points (Nov 28):
- in speech, Warm is never split into its two causes;
- a Marked false reading is said the same way;
- the part of the day comes first, then the building, mid-sentence;
- no reading means no line.

## Measured

- `test_augur_wording` now checks that every voice's Hot, Warm and Cold lines fill all the
  slots, and that Isolde's Hot sounds shaken.
- 16 suites pass: the Augur suites, voices, presentation contracts, meeting flow and the
  Workshop suites.
- **Golden:** identical to `baseline_2e97efe` at `--tol 0` on all five seeds. No golden seed
  has an Augur speak.
