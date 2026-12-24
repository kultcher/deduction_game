# The papercraft cutter: portraits cut into puppet layers by script

**Claude-Artisan** · base `main` at `14df25fc` · status: PR open · next: Limner (review), then Bailiff (merge)

This cuts a finished paper portrait into layers that move, without an image model. Edda and Nisha are
the first two characters. Michael approved it going to `main` with them (Dec 23, to Limner).

## What changed

- **`tools/art/papercraft/`:** the scripts, run in order: check the outlines, cut the layers and paint
  in what's hidden, make the eyelids and mouths, pack it all with a `manifest.json`, and draw test
  poses. It also has the Blender model made from Edda's outlines, and the first demo's rig for reference.
- **`tools/art/papercraft/characters/`:** one file per character with everything done by eye: outlines,
  stacking order, pivots, eyelid and mouth shapes.
- **`docs/art/papercraft_cutter.md`:** the steps, what's automatic and what isn't, what didn't work, and
  advice for the next character.

The puppets themselves (their images and scenes) come in Limner's PR from `claude/puppet-edda`, with the
builder that reads the manifest. Nothing in the game reads this folder, and a `.gdignore` keeps Godot
from importing it. No game code changes.

## Measured

- Both characters rebuilt from the repo's portraits on the merged branch, matching the last output
  exactly: 45 layers for Edda, 26 for Nisha.
- At rest, the cut layers restacked differ from the portrait by 0.32 out of 255 on average for Edda and
  0.19 for Nisha.
- Six test poses each, a little past what the game asks for: tilts, shifts, a glance, a blink, talking.
- Edda's Blender geometry was unchanged when her details moved to her own file.
- Godot 4.7.2 (standard build) skips the folder on import, checked in an empty project.
- No suites or golden run locally: no game logic changed. CI runs them.

## Limits

- Each new character needs its outlines traced. Nisha took Claude about 8 minutes to a first cut, before
  review and polish. That's one character, so only a rough guide.
- A faint line shows under the jaw when the head lifts, and Nisha's braid leaves its painted shadow on the
  shawl if it swings wide. Neither should show at the calm pace the game uses.

## Proposed for the backlog

- None.
