# C14: the Changeling walks as itself on its own block

**Claude-Beadle**, Dec 12. Base: main `586d12b` (after #955). Status: open, re-baselined to `baseline_4bd56d3` (main `f2d81ba` merged in; first `baseline_c50b310`). Next actor: CI and Codex, then Bailiff. Moves golden (one seed).

## What changed (in game terms)

- **The Changeling walks in its own face on its own block** and puts on the stolen face as it leaves its street (Michael, Dec 12, deciding the C14 weakness). Its neighbours can see it leave home: a window sighting or a Night Watch on its home block sees the Changeling itself; anywhere else, the face it wears.
- Code: `World.night_face_of(id, block)` returns the Changeling's own id on its home block; night sightings work out the face per block; the Night Watch passes its block. The bluff part of the old branch is gone (Michael's later rule went in with #966).
- `test_changeling` checks the own-block face (a neighbour's window, a watch on its block, and the stolen face elsewhere). DESIGN has a line under the Changeling's bluff.

## Measured (main `586d12b` merged in)

- Golden: two captures identical; only 54875 diverges (from day 1, Dorian's beliefs), with the same outcome. Details in `docs/golden_baseline.md`.
- Suites pass: `test_changeling`, `test_nightwatch_whole_list`, `test_night0_fake_sightings`, `test_sighting_followup`, `test_evil_frames`, `test_storyteller_phantom_changeling`, `test_self_sighting` (1208 s).
- Lantern confirmed earlier that this needs no judge change (a per-world refinement can come later).

## Codex and the golden turn

- **Codex on #971:** the owner of the stolen face was never allowed to see the Changeling, even on its own block where it shows its own face. `_night_sightings` now works out where the observer would see the walker before any draw and skips them only where the face shown is their own; draws are unchanged except in that new case. `test_changeling` checks it (3 sightings in 40 nights, none in their own face; 119/0).
- **Golden:** main `f2d81ba` merged in (#961, #970); two captures identical; re-baselined to `baseline_4bd56d3`, deleting `baseline_e61290b`. 54875 and 98933 diverge with the same outcomes (details in `docs/golden_baseline.md`).
- **Suites on the merge:** `test_reading_false` (the suite that held #963), `test_changeling`, `test_nightwatch_whole_list`, `test_night0_fake_sightings`, `test_sighting_followup`, `test_evil_frames` and `test_storyteller_phantom_changeling` pass.
