# Art the game never shows no longer ships

**Claude-Limner** · base `main` at `5035e3dcb`, branch `claude/shrink-assets` · status: PR open · next: CI and Codex, then
Bailiff.

"Shrinking the assets" in the backlog, off hold (Michael, Dec 29, through Seneschal). This is the part that can't change how
anything looks. **The exported game goes from 317 MB to 185 MB.**

## What changed

| Art | In the export before | Now | Why it's safe |
|---|---|---|---|
| The old expression portraits (`cast_expressions/`, `portrait_expression_poc/`) | 97 MB | Left out of the export, kept in the repository | `EXPRESSION_SWITCHING_ENABLED` has been off since Dec 8 (Michael), so every request gets the neutral face. The puppets make their own expressions. |
| Sources for the trace icons (`trace_items_poc/`) | 28 MB | Kept, but Godot ignores the folder | Only `tools/make_trace_icons.py` reads them. The game loads the finished icons. |
| The first map's buildings, blocks, trees and flowers (22 files) | 6 MB with the next row | Deleted | They were drawn only when `BESPOKE` was false, and it was a constant `true`. That code is gone too. |
| Loose pieces off the art sheets: roads, walls, water, fields, corners, curtains, arrows, four frames, two plaques, a tab, a ring (42 files) | | Deleted | No code, scene or data names them, whole or as part of a built-up path. |

- **Three source sheets** (5.5 MB, never exported) are deleted, because none of their pieces are used any more.
- **`tools/slice_sheets.py`** has an `UNUSED` list, so running it again doesn't bring the deleted pieces back. The other pieces
  can be recut by taking their names off it.
- **`ui/map_view.gd`** loses the first map's drawing code and the `BESPOKE` switch.
- **Switching the expression portraits back on** means taking their two folders off `exclude_filter` in `export_presets.cfg`.
  `test_no_art` fails if the switch and the presets disagree.

## How I looked for unused art

Every picture and sound was searched for by its full path, then by name alone, in all code, scenes, shaders and data. I then
read each place that builds a path from pieces (people, roles, trace icons, cards, cottages, crows, clouds, rooms and so on) and
kept everything those can reach. The no-art version leaves out all of `assets/art` and `assets/ui` anyway. The Steam images were
made from the portraits and puppets, which stay.

## Measured

- **Size:** `--export-pack "Windows Desktop"` before and after: 317.2 MB and 185.5 MB as a zip, without the program and .NET files.
- **Nothing else moved:** every picture and sound still in the pack has the same checksum as before, and none was added.
- **The map:** ten views (seed 7 with 10 people and seed 900 with 7; the whole town and each block) are pixel-identical to main.
- **Suites:** 20 pass, including the map, meeting, conversation, puppet, no-art and release ones.
- **Stronger lossless compression isn't worth it.** Godot's strongest setting saved about 3% on eight sample pictures. Importing
  the art with it was still running after ten minutes, so it would slow every checkout and CI run.

## Limits

- Golden wasn't captured here. Nothing in the simulation changed, and CI captures it.
- A fresh clone isn't smaller, because Git keeps the deleted files in its history.
- The exported game wasn't played, only packed and listed.

## Proposed for the backlog

Nothing.
