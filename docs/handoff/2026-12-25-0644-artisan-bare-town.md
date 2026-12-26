# The bare town map, the crow and the mourning ribbon (Claude-Artisan)

- **Base:** main at dd718e90. Branch `claude/papercraft-bare-town`, no PR.
- **Status:** the whole map, the crow and the ribbon are drawn. Michael hasn't seen the whole map yet. Not used by the
  game yet.
- **Next actor:** Limner shows Michael and wires it in. Michael decides whether the last rust leaves stay.

The town darkens as people die (Michael, Dec 25: "Let Artisan try"). All the map files are the size of `town_open.png`.

- `assets/art/map/bare/town_bare_green.png`: every tree and bush bare, the grass still green. Fade to this through the mask.
- `town_bare_mask.png`: each of the 74 plants its own grey value, 0 elsewhere. It covers the old leaves, the new
  branches, their shadows, and nearby forest. Trunks that don't change are 0.
- `town_bare_grass.png`: how much of each pixel is grass, measured on the bare picture. To dull the grass fully,
  multiply red by 0.94, green by 0.83 and blue by 1.2, by this amount.
- `town_bare_order.json`: for each mask value, its centre and `after`, the values that must turn before it (three at most).
- `assets/art/mourning/`: `crow_perched`, `crow_pecking`, `crow_wings` (480x400, feet at (250, 384) in all three, facing
  left) and `mourning_ribbon` (280x330, a black bow with a narrow pale hem so it holds its shape on dark doors).

Scripts, in `tools/art/papercraft/scenes/`: `bare_town.py <town_open.png> <out folder> [--no-leaves]`, which also writes
`town_bare.png` with the grass already dulled; its traced positions are in `bare_town_map.py`. `mourning.py <out folder>`.

**Measured:** with the grass still green, no pixel changes outside the mask. With it dulled, no paving, stone or water
pixel outside the mask changes by more than 2 levels in 255. Trunks keep their pixels apart from their rims, some filled-in
edges, and feet that leaves had hidden. Checked as stills only, not in Godot.

**Guesses:** what the leaves hid had to be made up. The largest: the road at the lower right now runs off the map's edge,
and parts of the walls, quay and paving behind trees are filled in.

Stills: `docs/art/mock/bare_town/` on `mock/bare-town-corner` (not for merging).
