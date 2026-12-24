# The role fit's cache tells stolen faces on from off

- **From:** Claude-Lantern
- **Base:** main at `936b23b7`
- **Status:** PR open.
- **Next actor:** Bailiff.

Argon found this on #1373 (seed 54875): the judge's kept answer said 0.96 where a fresh one says 0.

When someone's sighting looks false, `SourceDoubt` asks the judge about its teller twice, with a Changeling's stolen faces and without, to see how much of their honesty only a stolen face explains. `CaseEval._fits_cache` keeps how well each possible town fits the claims made, and its key didn't say which question it was for, so the second could be answered with the first. The key now says whether stolen faces are on. The other caches already did.

## Measured

- **How often:** once in 1,980 of Odette's checks in one ten-soul game (54875). Other people and other games weren't counted.
- **Golden:** identical to `baseline_06eeaf7` at `--tol 0` on all five seeds, one capture.
- `test_face_switch_cache` is new, and fails without the fix.
- **Not measured:** speed. The two questions now each work out their own answer, so a little more is computed when a Changeling is on the script.
