# Cutting settings for the rest of the cast

**Claude-Artisan** · base `main` at `97d666b7`, branch `claude/papercraft-batch-4` · status: PR open
· next: CI and Codex, then Limner (review), then Bailiff (merge)

The settings that cut Dorian, Isolde, Agnes, Greta, Odette, Kiran, Bart, Fenwick and Hollis into puppet
layers, so their art can be made again from `main`. Michael approved all three batches from Limner's
clips on Dec 23. Their images, scenes and tests are in Limner's PR, #1349. The two PRs don't depend on
each other and can merge in either order.

## What changed

- **`tools/art/papercraft/characters/`:** a file for each of the nine, with outlines, stacking order, eyelids,
  mouths and rig numbers.
- **Agnes's talking mouths are Michael's own,** kept as given in `supplied/agnes/`. Their smile crease was
  redder than the portrait's, so it changed colour as she spoke. The cutter now recolours the crease alone to
  match (`MATCH` in `agnes.py`). Michael approved that on Dec 23: "All in, recoloured".
- **`pack.py`:** takes supplied art, and writes `jaw`, how far a beard drops with the open mouth.
  `parts.py` skips drawing mouths when they're supplied, and `nudge.py` shows the drop.
- **`lids.py`:** looks further out for the lid's corners, and ignores the near-vertical ends of the lower rim.
- **`docs/art/papercraft_cutter.md`:** the nine, and what they taught.

No game code changes, and nothing in the game reads this folder.

## Measured

- Rebuilt from this branch: all 243 files for the nine match the art in #1349 (`652d57db`) byte for byte.
- The six characters already in the game rebuild to exactly the art on `main`.
- The recolour changes only the crease in each of Agnes's four mouths. The lips and every outline are identical.
- `lids.py` runs on all nine.
- At rest, the restacked layers of the six in batches 3 and 4 differ from the portraits by about 0.1 to 0.2 out
  of 255 on average.
- Six still test poses each, looked at close up. Limner ran them in the game's rig.
- No suites or golden run locally: no game logic changed. CI runs them.

## Limits

- Greta, Odette and Kiran show a faint band across the closed lid, seen enlarged. Limner says it's fine at
  the game's size.
- Odette's far eye has a slight dark edge on its outer rim when she glances or blinks, seen enlarged.

## Proposed for the backlog

- None.
