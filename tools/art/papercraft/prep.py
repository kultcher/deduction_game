"""Step 2: colours, stacking heights and paper textures.  prep.py <work dir>

Reads src.png (the portrait, transparent background); writes pieces.json, lab.npy (which piece owns
each pixel) and the paper_*.png and face_paint.png textures. Uses corr.json from calibrate.py if there.
"""

import sys, os

b = sys.argv[1]
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import json
import numpy as np, cv2
from edda_shapes import P, FRECK

src = cv2.imread(b + "/src.png", -1)
rgb = src[..., 2::-1].astype(np.float32)
H, W = src.shape[:2]


def ras(p):
    m = np.zeros((H, W), np.uint8)
    cv2.fillPoly(m, [np.round(np.array(q) * 16).astype(np.int32) for q in p["paths"]], 1, shift=4)
    return m


M = [ras(p) for p in P]
lab = np.full((H, W), -1)
for i, m in enumerate(M):
    lab[m > 0] = i
np.save(b + "/lab.npy", lab)
Z = np.zeros((H, W), np.float32)
bycol = {}


def lum(c):
    return c @ np.array([0.3, 0.59, 0.11])


for i, p in enumerate(P):
    vis = cv2.erode(((lab == i) & (src[..., 3] > 250)).astype(np.uint8), np.ones((5, 5))) > 0
    if vis.sum() < 15:
        vis = (lab == i) & (src[..., 3] > 250)
    if vis.sum() > 8:
        c = rgb[vis]
        l = lum(c)
        c = c[l >= np.percentile(l, 60)]
        p["rgb"] = np.median(c, 0)
        p["vis"] = int(vis.sum())
        bycol.setdefault(p["col"], []).append((p["vis"], p["rgb"]))
for i, p in enumerate(P):
    g = bycol[p["col"]] if p["col"] in bycol else [(1, np.array([90, 30, 10]))]
    avg = sum(n * c for n, c in g) / sum(n for n, c in g)
    c = p.get("rgb", avg)
    w = min(1, p.get("vis", 0) / 1500) if len(g) > 1 else 1
    p["rgb"] = [float(v) for v in w * c + (1 - w) * avg]
    m = M[i] > 0
    v = lab == i
    if not v.any():
        v = m
    n0 = p["name"]
    if n0 == "face_eyes":
        continue
    top = float(Z[v].max()) + p["h"] * 0.8
    if n0.startswith("iris"):
        continue
    p["h"] += 2
    p["z"] = top - p["h"]
    Z[m] = np.maximum(Z[m], top)
    if n0 == "face":
        for q in P:
            if q["name"] == "face_eyes":
                q["z"] = top - 3 - q["h"]
            if q["name"].startswith("iris"):
                q["z"] = top - 3 - 0.3
        for k, q in enumerate(P):
            if q["name"] in ("face_eyes", "iris_l", "iris_r"):
                Z[(lab == k)] = top - 3
print(
    "max z",
    Z.max(),
    [
        (p["name"], round(p["z"]))
        for p in P
        if p["name"]
        in ("face", "ear", "r3", "r4", "l4", "r5", "nose", "pocket", "lap_lu", "r12", "l5")
    ],
)
for p in P:
    p["src"] = list(p["rgb"])
if os.path.exists(b + "/corr.json"):
    C = json.load(open(b + "/corr.json"))
    for p in P:
        p["rgb"] = [min(255, c * k) for c, k in zip(p["rgb"], C["all"])]
json.dump(
    [{k: p[k] for k in ("name", "h", "z", "group", "rgb", "src", "paths", "col")} for p in P],
    open(b + "/pieces.json", "w"),
)
rng = np.random.default_rng(3)
N = 512


def n(s):
    k = np.fft.fft2(rng.standard_normal((N, N)))
    f = np.hypot(np.fft.fftfreq(N)[:, None], np.fft.fftfreq(N)[None])
    x = np.fft.ifft2(k * np.exp(-2 * (np.pi * f * s) ** 2)).real
    return x / x.std()


h = 0.55 * n(0.8) + 0.6 * n(1.8) + 0.3 * n(5)
cv2.imwrite(b + "/paper_height.png", np.clip(128 + 38 * h, 0, 255).astype(np.uint8))
cv2.imwrite(
    b + "/paper_grain.png",
    np.clip(236 + 11 * (0.6 * n(0.8) + 0.7 * n(1.6) + 0.12 * n(20)), 0, 255).astype(np.uint8),
)
gx = np.roll(h, -1, 1) - np.roll(h, 1, 1)
gy = np.roll(h, -1, 0) - np.roll(h, 1, 0)
k = 0.22
v = np.dstack([-gx * k, gy * k, np.ones_like(gx)])
v /= np.linalg.norm(v, axis=2, keepdims=True)
cv2.imwrite(b + "/paper_normal.png", ((v * 0.5 + 0.5) * 255).astype(np.uint8)[..., ::-1])
# face paint: multiplicative soft shading seen in the source (socket plane, nose blush)
f = np.ones((H, W, 3), np.float32)


def soft(poly, sig, col, edge=None):
    global f
    m = np.zeros((H, W), np.float32)
    cv2.fillPoly(m, [np.array(poly, np.int32)], 1.0)
    m = cv2.GaussianBlur(m, (0, 0), sig)
    if edge is not None:
        e = np.zeros((H, W), np.float32)
        cv2.fillPoly(e, [np.array(edge, np.int32)], 1.0)
        m = m * cv2.GaussianBlur(e, (0, 0), 0.8)
    f *= 1 - m[..., None] * (1 - np.array(col, np.float32))


ridge = [
    (357, 308),
    (368, 317),
    (378, 330),
    (387, 346),
    (392, 362),
    (392, 380),
    (386, 402),
    (378, 424),
]
sock = ridge + [(330, 430), (300, 330), (330, 300)]
strip = [(x + 2, y) for x, y in ridge] + [(x - 9, y + 3) for x, y in ridge[::-1]]
soft(strip, 5, (0.80, 0.72, 0.64), sock)
soft([(425, 372), (560, 360), (560, 405), (470, 412)], 22, (0.99, 0.93, 0.87))
soft([(340, 410), (372, 410), (372, 440), (342, 440)], 12, (0.99, 0.93, 0.87))
cv2.imwrite(b + "/face_paint.png", (f * 255).astype(np.uint8)[..., ::-1])
