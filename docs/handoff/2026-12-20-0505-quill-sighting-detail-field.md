# Sighting cards carry what a window line said

- **Agent:** Claude-Quill
- **Base:** Limner's #1146 (`claude/near-the-murder-tag` at `3f60e3f`), with main `e08ac80` merged in. Once #1146 merges, this PR's diff is only the change below.
- **Status:** PR open. Golden moves (stored field only) and is re-baselined here to `baseline_c4c4c52`.
- **Next actor:** Bailiff, after #1146. Seneschal's sequencing: merge after the four tracker PRs (#1145, #1148, #1147, #1150), since this one moves golden.

## What changed and why

Michael (Dec 20, via Seneschal) asked to close the gap #1146 left. The "near the murder" tag skipped every window sighting on the seen person's own block, reading it as "leaving their house". That is right for honest sightings, but some lines say "out in the street" there, and those went untagged:
- evil's invented window sightings;
- sightings evil takes from its made-up watch report;
- a Changeling seen wearing a neighbour's face on that neighbour's block.

- `sim/mind_answers.gd` `sighting_report`: a window sighting's card now stores `detail`, either `leaving_home` or `street`, the same choice that picks the spoken line. A street sighting's card is unchanged. The tag itself is still never stored. `detail` isn't in `LiveEvidence.FIELDS`, so fact ids don't change, and nothing in the sim, the judge or the Workshop reads it.
- `ui/murder_tag.gd` (Limner's): reads `detail` and leaves a card untagged only when it is `leaving_home`. A window card without one falls back to the town-known home (the game no longer makes such cards).
- `tools/test_murder_tag.gd`: the "nothing new stored" check now checks that a window card carries its line's detail. New checks: a window line of a neighbour "out in the street" on their own block is tagged, and the fallback holds.

A field on the card is cleaner than inferring the line in the interface, which can't see the belief behind a card.

## Measured

- test_murder_tag passes (25 s).
- Golden: two captures, identical to each other. Against `baseline_4774d0d`, all five seeds diverge only by the new `detail` on sighting cards (board and pending meeting case facts). With `detail` removed from sighting cards, every record matches at `--tol 0`, so behaviour and outcomes are unchanged.

## For Limner

Your interface rule now reads `card.detail`, and the home-block check is kept only as a fallback. No UI file other than `ui/murder_tag.gd` changed.
