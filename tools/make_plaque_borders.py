#!/usr/bin/env python3
"""The townsfolk panel's plaques with their gold border in blue or red: your good or evil mark (Michael, Jan 1; playtest 79944).
The dead's keep that border round a colourless plaque (`_dead`; Michael, Jan 2; playtest 11604).
Recolours the gold band of assets/ui/plaque_{cream,gold}.png, from the dark outline in to the dark inner line. Run from the
repo's root."""
import colorsys
from PIL import Image

MARKS = {"good": (0.605, 0.62, 0.78), "evil": (0.995, 0.74, 0.82)}   # hue, saturation, how bright beside the gold
REACH = 8     # no further in than this, should the inner line have a gap
DARK = 0.60   # the lines are darker than this, the gold and the paper lighter

for name in ["cream", "gold"]:
    src = Image.open(f"assets/ui/plaque_{name}.png").convert("RGBA")
    w, h = src.size
    px = src.load()
    light = lambda x, y: px[x, y][3] >= 128 and max(px[x, y][:3]) / 255.0 >= DARK
    near = lambda x, y, r: any(not (0 <= i < w and 0 <= j < h) or px[i, j][3] < 128 for i in range(x - r, x + r + 1) for j in range(y - r, y + r + 1) if (i - x) ** 2 + (j - y) ** 2 <= r * r)
    # The gold is what's light within a few pixels of the edge, and all the light that joins on to it.
    todo = [(x, y) for x in range(w) for y in range(h) if light(x, y) and near(x, y, 5)]
    band = set(todo)
    while todo:
        x, y = todo.pop()
        for at in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if at not in band and 0 <= at[0] < w and 0 <= at[1] < h and light(*at) and near(*at, REACH):
                band.add(at)
                todo.append(at)
    # And the gold's own shaded specks by the outline.
    band |= {(x, y) for x in range(w) for y in range(h) if px[x, y][3] > 0 and max(px[x, y][:3]) > 80 and near(x, y, 6)}
    for mark, (hue, sat, dim) in MARKS.items():
        out = src.copy()
        o = out.load()
        for x, y in band:
            r, g, b, a = px[x, y]
            o[x, y] = (*[round(c * 255) for c in colorsys.hsv_to_rgb(hue, sat, max(r, g, b) / 255.0 * dim)], a)
        out.save(f"assets/ui/plaque_{name}_{mark}.png")
        for x in range(w):
            for y in range(h):
                if (x, y) not in band:
                    r, g, b, a = px[x, y]
                    o[x, y] = (*[round(0.299 * r + 0.587 * g + 0.114 * b)] * 3, a)
        out.save(f"assets/ui/plaque_{name}_{mark}_dead.png")
