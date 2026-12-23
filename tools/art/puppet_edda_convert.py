"""Edda's layers from the papercraft cutter, renamed and tidied for the game's rig (Limner, Dec 23).

Claude-Artisan's scripts (tools/art/papercraft/, guide in docs/art/papercraft_cutter.md) cut her
portrait into layers. This takes their output and writes the rig's art and a manifest:
    python3 tools/art/puppet_edda_convert.py <work folder> assets/art/puppets/edda
The layers stay cropped to their art, with offsets in manifest.json: about a tenth of the memory of
full-canvas layers. It also smooths the cut edges of the small face pieces, which came out ragged.
Needs numpy and Pillow.
"""
import json
import os
import sys

import numpy as np
from PIL import Image, ImageFilter

SRC, OUT = sys.argv[1], sys.argv[2]
os.makedirs(OUT, exist_ok=True)
# Sides are the viewer's, like every rig.
NAMES = {"eye_whites": "eyes", "eye_l": "left_iris", "eye_r": "right_iris", "face": "face_base",
         "eyelid_l": "left_crease", "eyelid_r": "right_crease", "lash_l": "left_lash", "lash_r": "right_lash",
         "brow_l": "left_brow", "brow_r": "right_brow", "mouth": "mouth_0"}
BODY = {"coat", "neck", "shirt", "bib", "coat_2", "hand", "coat_3"}
SMOOTH = {"left_iris", "right_iris", "left_brow", "right_brow", "left_lash", "right_lash", "mouth_0"}
parts = json.load(open(os.path.join(SRC, "puppet", "parts.json")))
layers = json.load(open(os.path.join(SRC, "cutout", "layers.json")))
manifest = []


def smooth_edge(im):
    """Rounds off a jagged cut: the edge follows the blurred outline, still about a pixel soft."""
    a = im.getchannel("A")
    soft = np.array(a.filter(ImageFilter.GaussianBlur(1.6)), float) / 255
    out = im.copy()
    out.putalpha(Image.fromarray((np.clip((soft - 0.5) * 2.2 + 0.5, 0, 1) * 255).round().astype(np.uint8)))
    return out


def add(name, im, x, y, **extra):
    if name in SMOOTH:
        im = smooth_edge(im)
    im.save(os.path.join(OUT, name + ".png"), optimize=True)
    manifest.append(dict(name=name, x=x, y=y, w=im.width, h=im.height, **extra))


for l in layers:
    old, name = l["name"], NAMES.get(l["name"], l["name"])
    group = "body" if old in BODY else "head"
    x, y = l["x"], l["y"]
    if old in ("lash_l", "lash_r"):          # on the same canvas as its lid: one shader moves both
        k = parts["lid_" + old[-1]]
        im, x, y = Image.open(os.path.join(SRC, "puppet", old + ".png")), k["x"], k["y"]
    else:
        im = Image.open(os.path.join(SRC, "cutout", old + ".png"))
    if old == "mouth":                       # on the talking mouths' canvas, so one sprite shows them all
        k = parts["mouths"]
        page = Image.new("RGBA", (k["w"], k["h"]))
        a = np.array(page)
        a[..., :3] = np.array(im.convert("RGB")).reshape(-1, 3).mean(0)
        page = Image.fromarray(a)
        assert x >= k["x"] and y >= k["y"] and x + im.width <= k["x"] + k["w"] and y + im.height <= k["y"] + k["h"], (x, y, im.size, k)
        page.paste(im, (x - k["x"], y - k["y"]))
        im, x, y = page, k["x"], k["y"]
    add(name, im, x, y, group=group)
    if old == "eye_r":                       # the lids sit over the irises, behind the face
        for side, s in (("left", "l"), ("right", "r")):
            k = parts["lid_" + s]
            add(side + "_lid", Image.open(os.path.join(SRC, "puppet", "lid_%s.png" % s)), k["x"], k["y"], group="head")
            Image.open(os.path.join(SRC, "puppet", "lid_%s_mask.png" % s)).save(os.path.join(OUT, side + "_lid_mask.png"), optimize=True)
for i, n in enumerate(("small", "open", "wide", "oh"), 1):
    Image.open(os.path.join(SRC, "puppet", "mouth_%s.png" % n)).save(os.path.join(OUT, "mouth_%d.png" % i), optimize=True)
json.dump(manifest, open(os.path.join(OUT, "manifest.json"), "w"), indent=1)
mb = sum(np.prod(Image.open(os.path.join(OUT, f)).size) * 4 for f in os.listdir(OUT) if f.endswith(".png")) / 1e6
print(len(manifest), "layers;", round(mb, 1), "MB unpacked")
