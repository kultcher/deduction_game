"""The lit windows on the town map at night (Limner; Michael, Dec 24). Finds the amber panes painted in each
building and cottage, and writes them, brightened, with a soft glow round them, to
assets/art/window_glow/<same path and name>.png. The map draws one over its building once the night's grade is on
(ui/map_view.gd). Run it again if a building's art changes:
    python3 tools/art/window_glow.py            (needs numpy and opencv)
"""
import glob
import os

import cv2
import numpy as np

SRC, OUT, SIDE = "assets/art/", "assets/art/window_glow/", 400
# Where the panes are (left, top, right, bottom, as shares of the picture), for art with other amber parts:
# bread, yellow roofs, sunny plaster.
ONLY = {
    "bakery": [(0.29, 0.24, 0.39, 0.35), (0.71, 0.60, 0.85, 0.79)],
    "agnes": [(0.25, 0.34, 0.38, 0.48), (0.22, 0.62, 0.39, 0.80)],
    "edda": [(0.265, 0.365, 0.365, 0.47), (0.21, 0.60, 0.39, 0.78)],
    "hollis": [(0.24, 0.62, 0.40, 0.81), (0.60, 0.28, 0.77, 0.52)],
    "kiran": [(0.26, 0.64, 0.40, 0.80)],
}
FIRE = {"smithy": (0.47, 0.66, 0.70, 0.83)}  # the forge's coals


def panes(im, key):
    h = cv2.cvtColor(im[..., :3], cv2.COLOR_BGR2HSV)
    H, W = h.shape[:2]
    solid = im[..., 3] > 200
    m = (h[..., 0] >= 17) & (h[..., 0] <= 31) & (h[..., 1] > 125) & (h[..., 2] > 175) & solid
    if key in ONLY:
        keep = np.zeros((H, W), bool)
        for a, b, c, d in ONLY[key]:
            keep[int(b * H) : int(d * H), int(a * W) : int(c * W)] = True
        m &= keep
    n, cc, st, _ = cv2.connectedComponentsWithStats(m.astype(np.uint8))
    m = np.isin(cc, [i for i in range(1, n) if st[i, 4] > 0.00035 * H * W])  # not door rings and studs
    if key in FIRE:
        a, b, c, d = FIRE[key]
        box = np.zeros((H, W), bool)
        box[int(b * H) : int(d * H), int(a * W) : int(c * W)] = True
        m |= box & (h[..., 0] >= 8) & (h[..., 0] <= 25) & (h[..., 1] > 170) & (h[..., 2] > 200) & solid
    return m


def glow(path):
    im = cv2.imread(path, cv2.IMREAD_UNCHANGED)
    key = os.path.basename(path)[:-4].split("-")[0]
    m = panes(im, key).astype(np.float32)
    if m.sum() == 0:
        return
    k = SIDE / max(im.shape[:2])
    size = (round(im.shape[1] * k), round(im.shape[0] * k))
    m = np.clip(cv2.resize(m, size, interpolation=cv2.INTER_AREA), 0, 1)
    c = cv2.resize(im[..., :3].astype(np.float32), size, interpolation=cv2.INTER_AREA)
    lit = np.clip(c * 1.06 + (6, 14, 16), 0, 255)
    near, far = cv2.GaussianBlur(m, (0, 0), 6), cv2.GaussianBlur(m, (0, 0), 20)
    halo = np.clip(near * 0.42 + far * 0.75, 0, 0.6)
    a = m + halo * (1 - m)
    amber = np.array((62, 158, 255), np.float32)
    rgb = (lit * m[..., None] + amber * (halo * (1 - m))[..., None]) / np.maximum(a, 1e-4)[..., None]
    out = OUT + os.path.relpath(path, SRC)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    cv2.imwrite(out, np.dstack([rgb, a * 255]).round().clip(0, 255).astype(np.uint8), [cv2.IMWRITE_PNG_COMPRESSION, 9])


if __name__ == "__main__":
    for f in sorted(glob.glob(SRC + "buildings_paper/*.png") + glob.glob(SRC + "cottages_poc/*.png")):
        glow(f)
