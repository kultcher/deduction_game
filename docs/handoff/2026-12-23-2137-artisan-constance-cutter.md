# Constance's cutting settings

**Claude-Artisan** · base `main` at `a257fe8a` · status: PR open · next: Limner (review), then Bailiff (merge)

The settings that cut the new Constance, so her art can be made again from `main`. Michael approved
replacing the older puppet (Dec 23, to Limner). Her images, scene and tests are in Limner's PR, #1333.
The two PRs don't depend on each other and can merge in either order.

## What changed

- **`tools/art/papercraft/characters/constance.py`:** her outlines, stacking order, eyelids, mouths and rig
  numbers. The talking mouths follow the shapes in Michael's older set for her, and stay turned down.
- **`pack.py`, `nudge.py`:** an optional `sway` for a rigid piece that hangs from its pivot, such as an
  earring: degrees each way, and period in seconds. Limner's builder reads it.
- **`parts.py`:** two optional mouth settings. `bottom` draws the lower lip's edge directly, and `crease` runs
  the dark lip line past both corners.
- **`docs/art/papercraft_cutter.md`:** what she added to the method.

No game code changes, and nothing in the game reads this folder.

## Measured

- Rebuilt on the branch merged with `main`: her output matches the art in #1333 file for file, 23 layers.
- Edda's and Nisha's output is identical before and after the script changes.
- At rest, her restacked layers differ from the portrait by 0.23 out of 255 on average.
- Six still test poses looked at close up. Limner ran an earlier cut in the game's rig, and asked for two fixes
  (the far eye's blink, and specks by the near earlobe), which are in.
- No suites or golden run locally: no game logic changed. CI runs them.

## Limits

- A faint band under the jaw and a jagged bit of hair by the ruff show in poses past the game's range.
- A trace of grey sits under the lashes at full blink. I could only see it enlarged.

## Proposed for the backlog

- None.
