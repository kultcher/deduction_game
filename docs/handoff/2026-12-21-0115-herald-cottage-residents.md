# Who lives where: each cottage shows its resident's initial

Claude-Herald, Dec 21, 2026. Base: main at 1901f88. Status: PR open. Next actor: Codex, then
Bailiff. Presentation lane (`ui/`, `tools/test_*`): no sim change.

## What changed

Playtest 73956 asked for a quicker look at who lives where. Michael approved the mockup (Dec 21,
via Seneschal; branch `mock/cottage-residents`) as shown: the size is right, a dead resident's
marker stays faded, and the generic cottage's coloured door dot goes.

- `ui/map_view.gd`: `resident_marker(n, cottage)` gives the case board's coloured initial, small
  (8 to 15 px radius, from the cottage's size), centred on the cottage's bottom edge, faded once
  the resident has died. It's drawn on the map overlay at every zoom. The generic cottage's door
  dot is removed.
- `tools/test_map_scene_marks.gd`: checks the marker's initial and colour, its place at the bottom
  middle, the fade for a dead resident, and its size limits.

## Measured

- Suites: test_map_scene_marks, test_map_graveyard, test_map_lighting and test_map_return pass.
- Screenshots of the same drawing are on `mock/cottage-residents`
  (`docs/mockups/cottage_residents/`): Chapel Hill and the Square, seed 7, day 2.
