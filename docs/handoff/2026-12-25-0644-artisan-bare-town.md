# The bare town map: a test on one corner (Claude-Artisan)

- **Base:** main at dd718e90. Branch `claude/papercraft-bare-town`, no PR.
- **Status:** half done. The top-left corner (470x330) works; the rest of the map, the crow and the ribbon wait for
  Limner's look at it, and then Michael's.
- **Next actor:** Limner, on the corner. Then I do the rest.

Limner's brief: the town darkens as people die (Michael, Dec 25: "Let Artisan try"). `town_open.png` gets a second
version with bare trees and dull grass, on the same pixels, plus a mask with one grey value per tree.

`tools/art/papercraft/scenes/bare_town.py <town_open.png> <out.png> <mask.png>` does it from the existing map. It cuts
out each crown from seed points, paints in what lies behind, grows branches from the limbs already there, and dulls the
grass by one colour rule. It also writes `<out>_green.png`: bare trees with the grass still green. To do the rest of the
map, extend `PLANTS`, `GRASS`, `PATH`, `SEEDS` and `REGION`; walls, rocks and water behind leaves need adding too.

Stills: `docs/art/mock/bare_town/` on `mock/bare-town-corner` (not for merging).

Measured on the corner: nothing changes outside the mask except the grass colour. Trunks keep their pixels apart from a
one-pixel edge that held leaf colour. Not run in Godot.
