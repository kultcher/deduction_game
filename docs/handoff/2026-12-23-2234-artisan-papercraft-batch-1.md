# Cutting settings for Jory, Merrin and Lian

**Claude-Artisan** · base `main` at `d7861dd8`, branch `claude/papercraft-batch-1` · status: PR open
· next: CI and Codex, then Limner (review), then Bailiff (merge)

The settings that cut the first batch of the cast, so their art can be made again from `main`. Michael
approved the three from Limner's clip (Dec 23). Their images, scenes and tests are in Limner's PR, #1341.
The two PRs don't depend on each other and can merge in either order.

## What changed

- **`tools/art/papercraft/characters/jory.py`, `merrin.py`, `lian.py`:** each one's outlines, stacking order,
  eyelids, mouths and rig numbers.
- **`tools/art/papercraft/lids.py`** (new): suggests a character's eyelid numbers from the traced lash and eye,
  so the closed lash lands on the lower rim. They used to be worked out by hand.
- **`cut.py`:** `GRAIN` takes an optional patch size, for a face with less clear cheek to sample.
- **`docs/art/papercraft_cutter.md`:** the three, the new step, and what they taught.

No game code changes, and nothing in the game reads this folder.

## Measured

- Rebuilt from this branch: all 77 files for the three match the art in #1341 exactly.
- Edda's and Nisha's output is identical before and after the script changes.
- `lids.py` runs on all six characters. Codex found it failed on Nisha, whose eyes are set up differently; fixed.
- At rest, the restacked layers differ from the portraits by about 0.15 to 0.2 out of 255 on average.
- Six still test poses each, looked at close up. Limner ran them in the game's rig and asked for one fix, a torn
  edge at Lian's jaw, which is in: the curl there now stays still with her front hair.
- No suites or golden run locally: no game logic changed. CI runs them.

## Limits

- A couple of pale pixels show where Lian's left hair tip meets her collar. I could only see them enlarged.

## Proposed for the backlog

- None.
