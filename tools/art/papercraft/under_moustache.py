"""Clean skin under a moustache, and the moustache's own shadow on the moustache.

    python under_moustache.py <puppet folder>

A cut face still has the moustache's outline and shadow painted on it. They show as soon as a mood bends the moustache away
(Finnegan's sad mouth; Michael, playtest 90566). This fills the skin in from what's round it, moves the shadow to the moustache
piece so that it bends too, and clears the strip of shadow from the resting mouth. Run it once, after pack.py: it's for a folder
whose moustache.png has no margin yet, and it stops if there is one. The moustache node's offset moves up by PAD (it prints it).
"""
import json, sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

PAD = 12        # clear rows added above and below the moustache, for its shadow
REACH = 11      # how far below its edge the shadow is painted
SHADE = np.array([66.0, 28.0, 14.0])

d = sys.argv[1].rstrip("/") + "/"
manifest = json.load(open(d + "manifest.json"))
at = {l["name"]: l for l in manifest["layers"]}
read = lambda n: np.asarray(Image.open(d + n + ".png").convert("RGBA")).astype(float)
write = lambda n, a: Image.fromarray(np.clip(a, 0, 255).round().astype("uint8")).save(d + n + ".png", optimize=True)
W, H = manifest["canvas"]
if at["moustache"].get("shadow"):
    sys.exit("this moustache already carries its shadow")

def on_canvas(n):
    a, l = read(n), at[n]
    c = np.zeros((H, W, 4)); c[l["y"]:l["y"] + a.shape[0], l["x"]:l["x"] + a.shape[1]] = a
    return c

face, tache = on_canvas("face_base"), on_canvas("moustache")
solid = tache[..., 3] > 100
near = nd.distance_transform_edt(~solid)
yy, xx = np.mgrid[0:H, 0:W]
# Above its top edge there's only a pale outline; below its lower edge, the shadow.
column = np.where(solid.any(0), solid.shape[0] - 1 - solid[::-1].argmax(0), -1)
below = yy > column[None, :] - 4
ghost = solid | (near <= 3) | ((near <= REACH + 4) & below)
nose = np.zeros((H, W), bool)      # it hangs over the moustache and doesn't move, so it keeps its own shadow
top = np.where(solid.any(0), solid.argmax(0), H)
x0 = at["moustache"]["pivot"][0]
nose |= (yy < top[None, :] + 15) & (xx > x0 - 64) & (xx < x0 + 74)
skin = face[..., 3] > 250
hole = ghost & skin & ~nose
known = skin & ~nd.binary_dilation(hole, iterations=1) & ~nose
lum = face[..., :3].mean(-1)
known &= lum > np.median(lum[known & (near < 60)]) - 34   # not lines, nostrils or other shadows

fill = np.zeros((H, W, 3)); done = np.zeros((H, W))
for s in (6, 11, 20, 36, 60):      # the nearest skin first, then further out where there's none near
    w = nd.gaussian_filter(known.astype(float), s)
    v = np.stack([nd.gaussian_filter(face[..., c] * known, s) for c in range(3)], -1) / np.maximum(w, 1e-6)[..., None]
    a = np.clip(w / 0.16, 0, 1) * (1 - done); fill += v * a[..., None]; done += a
fill = np.stack([nd.gaussian_filter(fill[..., c], 5) for c in range(3)], -1)
rough = face[..., :3] - np.stack([nd.gaussian_filter(face[..., c], 2.5) for c in range(3)], -1)   # the paper's grain, from the forehead
fy, fx = at["face_base"]["y"] + 40, int(at["face_base"]["pivot"][0]) - 90
patch = rough[fy:fy + 60, fx:fx + 180]
grain = np.tile(np.concatenate([np.concatenate([patch, patch[::-1]]), np.concatenate([patch, patch[::-1]])[:, ::-1]], 1), (H // 120 + 1, W // 360 + 1, 1))[:H, :W]
soft = np.clip(nd.gaussian_filter(nd.binary_dilation(hole, iterations=2).astype(float), 1.4), 0, 1) * skin * (1 - np.clip(nd.gaussian_filter(nose.astype(float), 3), 0, 1))
clean = face.copy(); clean[..., :3] = face[..., :3] * (1 - soft[..., None]) + (fill + grain) * soft[..., None]

# What the old skin was darker by, just outside the moustache, is its shadow.
dark = np.clip((clean[..., :3] - face[..., :3]) / np.maximum(clean[..., :3] - SHADE, 30), 0, 1).mean(-1)
dark = nd.gaussian_filter(dark, 0.7) * (~solid) * below * (near <= REACH) * np.clip((REACH + 1 - near) / 5, 0, 1) * skin
under = nd.gaussian_filter(np.roll(solid.astype(float), 4, 0), 3.5) * 0.45 * solid   # and it goes on behind the hair's soft edge
shade = np.maximum(dark, under * (tache[..., 3] < 255))
a = tache[..., 3] / 255; out_a = a + shade * (1 - a)
piece = np.zeros((H, W, 4)); piece[..., :3] = (tache[..., :3] * a[..., None] + SHADE * (shade * (1 - a))[..., None]) / np.maximum(out_a, 1e-6)[..., None]; piece[..., 3] = out_a * 255

l = at["moustache"]; y0, y1 = l["y"] - PAD, l["y"] + l["h"] + PAD
write("moustache", piece[y0:y1, l["x"]:l["x"] + l["w"]]); l["y"] = y0; l["h"] = y1 - y0; l["shadow"] = True
f = at["face_base"]; write("face_base", clean[f["y"]:f["y"] + f["h"], f["x"]:f["x"] + f["w"]])

# The resting mouth: keep what shows below the moustache, and a little behind it.
m = at["mouth_0"]; mouth = on_canvas("mouth_0"); behind = nd.distance_transform_edt(solid)
keep = np.clip(1 - (behind - 2.0) / 3.0, 0, 1); mouth[..., 3] *= keep
write("mouth_0", mouth[m["y"]:m["y"] + m["h"], m["x"]:m["x"] + m["w"]])
json.dump(manifest, open(d + "manifest.json", "w"), indent=1)
print("moustache node: move its offset up by %d" % PAD)
