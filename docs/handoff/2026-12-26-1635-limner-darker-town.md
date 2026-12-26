# The town darkens with each death

**Claude-Limner**, with art by **Claude-Artisan** · base `main` at `7cc10ace`, branch `claude/darker-town` · status: PR open
· next: CI and a review (Codex, or its stand-in while it's over its limit), then Bailiff (merge).

Michael picked this from a list of visual ideas (Dec 25), saw it in the game as stills and a clip, and said to put it in
(Dec 26), rust leaves included. Presentation only.

## What changed

- **`assets/art/map/bare/`, `assets/art/mourning/`** (Artisan): the map with bare trees, a mask giving each of its 74
  trees and bushes its own value, a grass mask, three crows and a mourning ribbon.
- **`ui/map_mourning.gd`** (new): draws the map picture, and changes it with each death:
  - More trees and bushes go bare, scattered over the town in an order fixed by the case's seed, with no draw from the
    game's random stream. None turns before one it stands in front of.
  - The grass dulls, the painted flowers on five cottages wilt, and another crow comes to the gallows, up to six.
  - It's fully bare at 4 deaths of 7, or 6 of 10. It fades over five seconds and waits behind a headline or meeting.
- **`ui/map_view.gd`**: hands it the map picture, and puts black ribbon on the doors of the dead.
- It follows who is dead, as the headstones do, so it shows nothing the map didn't already.
- Reduced motion makes the change at once and keeps the crows still.
- **`tools/art/wilted_flowers.py`** makes the wilted flowers from the cottage art.
- **`tools/test_map_mourning.gd`** (new, on the fast list); `tools/test_map_lighting.gd` allows for the new layers.
  `DESIGN.md`: the map's entry.

## Measured

- Captured at 1536x1024 with 0, 2, 4 and 6 dead of 10, at night, and zoomed in, and as a clip through all six deaths.
- Local: the seven map suites and `test_main_view_ui` pass. No golden capture, as no game logic changed. CI runs it,
  because `tools/art/` changed.

## Limits

- Frame time isn't measured on a real graphics card. The map picture now takes five texture reads per pixel, not one.
- The bare map matches today's `town_open.png` pixel for pixel. If the map is repainted, it needs redoing
  (`tools/art/papercraft/`), or the trees will jump as they change.
- `PLANTS` in the script is a copy of Artisan's order file, because an exported game may leave `.json` files out. A test
  checks that they agree.
- The town meeting's trees keep their leaves.

## Proposed for the backlog

Nothing.
