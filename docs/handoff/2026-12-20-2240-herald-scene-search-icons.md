# Search marks on a Demon victim's cottage

Claude-Herald, Dec 20, 2026. Base: main at d189e71. Status: PR open. Next actor: Codex, then
Bailiff. Presentation lane (`ui/`, `assets/`, `tools/test_*`): no sim change, golden untouched.

## What changed

Michael asked for his two icons on a Demon victim's cottage on the town map (Dec 20): a question
mark at the cottage's top left while its trace is still to be found, a checkmark once the player
has searched it.

- `assets/ui/map_markers/scene_unsearched.png` and `scene_searched.png`: Michael's art, trimmed
  and scaled to 128 px.
- `ui/map_view.gd`: `scene_mark(scene)` picks the mark from the scene's `searched` flag, and
  `scene_mark_rect(cottage)` puts it over the cottage art's top-left corner, sized from the
  cottage (14 to 34 px). It is drawn on the UI overlay, above the standees, at every zoom. The
  red cross on a crime scene stays as it was.
- `tools/test_map_scene_marks.gd` (new, fast list, about 6 s): a bounded, setup-only deal search
  finds a cast with a good soul, the Demon's kill is staged on them through `World._kill` (Codex
  on #1184: a controlled input, not a game waited on), then it checks the question mark, searches
  the scene, checks the checkmark, and checks the mark's placement and size.

## Measured

- Suites: test_map_scene_marks, test_map_graveyard, test_map_lighting, test_map_return.
- Screenshots (xvfb, seed 7, 10 townsfolk, day 2): Odette's cottage shows the question mark at
  both zooms, and the checkmark once searched.
