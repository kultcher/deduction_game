"""Step 5: gather the layers and the new parts, and describe the rig.  pack.py <character> <work dir>

Writes puppet/<layer>.png and puppet/manifest.json, back to front. Positions are portrait pixels:
  x, y, w, h   where the cropped layer sits (x and y can be below 0)
  group        "head" or "body"
  pivot        the point it turns or bends from, or its middle
  bend         root, reach (how far from the root, in px, the bend is in full), and degrees at the tip
               in a light breeze
  lid          for a lid and its lash: mask (the eye opening), corners (the x of each still end),
               skew, and drop (px at the deepest point). At x, with u = 0..1 between the corners
               and t = 0 (open) to 1 (shut), it slides down t * drop * sin(pi * u**skew) ** 0.8
  sway         for a rigid piece that hangs from its pivot: degrees each way, and period in seconds
  gaze         the furthest an iris slides, in x and y
"""

import sys, os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from outline import character

K, b = character(sys.argv[1]), sys.argv[2]
import json, math, shutil, cv2

R = K.RIG
out = b + "/puppet"
shutil.rmtree(out, ignore_errors=True)
os.makedirs(out)
parts = json.load(open(b + "/parts/parts.json"))
lash = {k["lash"]: n for n, k in K.LIDS.items()}
layers = []


def add(name, x, y, w, h, src=None, img=None):
    if src:
        shutil.copy(src, f"{out}/{name}.png")
    else:
        cv2.imwrite(f"{out}/{name}.png", img)
    p = R["pivots"].get(name, (x + w / 2, y + h / 2))
    e = dict(name=name, x=x, y=y, w=w, h=h, group="body" if name in R["body"] else "head")
    e["pivot"] = list(p)
    if name in R["bend"]:
        far = max(math.dist(p, (x + i * w, y + j * h)) for i in (0, 1) for j in (0, 1))
        e["bend"] = dict(root=list(p), reach=round(far * 0.8, 1), degrees=R["bend"][name])
    if name in R.get("sway", {}):
        e["sway"] = dict(zip(("degrees", "period"), R["sway"][name]))
    if name in R["gaze"]:
        e["gaze"] = list(R["gaze"][name])
    n = lash.get(name, name)
    if n in K.LIDS:
        k = K.LIDS[n]
        e["lid"] = dict(corners=list(k["corners"]), skew=k["skew"], drop=k["drop"])
        if n == name:
            e["lid"]["mask"] = n + "_mask.png"
    layers.append(e)


def part(name, key):
    q = parts[key]
    add(name, q["x"], q["y"], q["w"], q["h"], f"{b}/parts/{name}.png")


for l in json.load(open(b + "/cutout/layers.json")):
    n, f = l["name"], f"{b}/cutout/{l['name']}.png"
    if n in lash:
        part(n, lash[n])
    elif n in R.get("split", {}):
        im, x = cv2.imread(f, -1), l["x"]
        for name, end in R["split"][n]:
            end = min(end, l["x"] + l["w"])
            add(name, x, l["y"], end - x, l["h"], img=im[:, x - l["x"] : end - l["x"]])
            x = end
    else:
        add(n, l["x"], l["y"], l["w"], l["h"], f)
    for name in K.LIDS:
        if n == R["lids_above"][name]:
            part(name, name)
            shutil.copy(f"{b}/parts/{name}_mask.png", out)
    if n == "mouth_0":
        for i in range(len(K.MOUTH["shapes"])):
            part(f"mouth_{i + 1}", "mouths")
json.dump(
    dict(
        character=sys.argv[1], canvas=[1024, 1536], head_pivot=list(R["head_pivot"]), layers=layers
    ),
    open(out + "/manifest.json", "w"),
    indent=1,
)
print(len(layers), "layers ->", out)
