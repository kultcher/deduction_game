"""Step 1 check: draws the traced outlines over the portrait.  overlay.py <character> <work dir>

Writes o_head.png and o_body.png, and grid.png: the bare portrait under a 25 px grid, for tracing.
"""

import sys, os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from outline import character

K, b = character(sys.argv[1]), sys.argv[2]
P = K.P
from PIL import Image, ImageDraw
import colorsys

src = Image.open(b + "/src.png").convert("RGBA")
im = Image.new("RGBA", src.size, (70, 110, 140, 255))
im.alpha_composite(src)
im = im.convert("RGB").resize((2048, 3072), 3)
d = ImageDraw.Draw(im)
for i, p in enumerate(P):
    c = tuple(int(255 * v) for v in colorsys.hsv_to_rgb((i * 0.381) % 1, 0.8, 1))
    for q in p["paths"]:
        d.line([(x * 2, y * 2) for x, y in q + q[:1]], fill=c, width=2)
im.crop((220, 0, 1860, 1240)).save(b + "/o_head.png")
im.crop((0, 1140, 2048, 3072)).resize((1536, 1449)).save(b + "/o_body.png")
print(len(P))
g = src.resize((3072, 4608), 3).convert("RGB")
d = ImageDraw.Draw(g)
for x in range(0, 1024, 25):
    d.line([(x * 3, 0), (x * 3, 4608)], fill=(0, 255, 255))
    d.text((x * 3 + 2, 1), str(x), fill=(255, 0, 255))
for y in range(0, 1536, 25):
    d.line([(0, y * 3), (3072, y * 3)], fill=(0, 255, 255))
    d.text((1, y * 3 + 1), str(y), fill=(255, 0, 255))
g.save(b + "/grid.png")
