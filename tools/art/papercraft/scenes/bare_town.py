"""The town map in late autumn: the same picture with bare trees and dull grass.  bare_town.py <town_open.png> <out.png> <mask.png>

Works from the existing map. Each crown is cut out (a watershed from the seed points below), what lies behind it is
painted in, and branches grow from the ends of the limbs that are already there. Trunks, paths, walls and water keep
their own pixels. The mask gives each tree one grey value, rising from back to front: turned in that order, a tree never
loses its leaves before the ones behind it.
"""

import sys
from cut import *

# name, kind, seed points in the crown, then for trees the foot of the trunk when another crown hides it.
# Listed back to front. "far" trees are the dark ones in the forest beyond the green.
PLANTS = [
    ("far1", "far", [(160, 10), (135, 25), (190, 25), (150, 60), (165, 85), (150, 98), (203, 38)], (161, 103)),
    ("far2", "far", [(222, 45), (225, 60)], None),
    ("t1", "tree", [(85, 15), (45, 60), (125, 60), (125, 90), (100, 108), (62, 95), (110, 40), (98, 125)], None),
    ("t2", "tree", [(30, 90), (15, 110), (55, 120), (15, 150), (60, 138), (42, 100), (20, 160)], (35, 176)),
    ("t6", "tree", [(200, 55), (170, 90), (230, 85), (190, 107), (185, 117), (213, 117), (215, 65)], None),
    ("t7", "tree", [(275, 10), (250, 60), (305, 60), (265, 78), (255, 35), (300, 30), (250, 90), (285, 90)], None),
    ("b8", "bush", [(335, 50), (365, 30), (385, 38), (350, 45)], None),
    ("b9", "bush", [(415, 18), (440, 28), (395, 30)], None),
    ("b10", "bush", [(100, 205), (110, 215), (120, 217), (100, 198), (105, 202), (113, 208)], None),
    ("t3", "tree", [(50, 175), (15, 215), (85, 195), (90, 235), (38, 258), (70, 255), (30, 190), (30, 275), (62, 272)], None),
    ("b11", "bush", [(280, 220), (262, 230), (300, 235)], None),
    ("b12", "bush", [(362, 255), (342, 280), (380, 280), (362, 285)], None),
]
# behind the leaves: grass, then path, over the dark forest
GRASS = [
    [(80, 154), (92, 143), (104, 119), (118, 108), (140, 106), (165, 106), (200, 105), (235, 103), (262, 98), (284, 95), (294, 81), (311, 62), (322, 58), (360, 47), (400, 37), (450, 34), (480, 34),
     (480, 330), (300, 235), (200, 200), (120, 180), (96, 166)],
    [(52, 300), (58, 291), (72, 264), (76, 240), (74, 215), (72, 176), (90, 186), (118, 200), (180, 202), (250, 204), (310, 214), (372, 238), (404, 264), (446, 308)],
]  # fmt: skip
PATH = [(70, 148), (62, 150), (60, 160), (68, 175), (80, 187), (95, 200), (118, 208), (160, 211), (200, 210), (250, 212), (300, 220), (345, 235), (375, 249), (405, 275), (450, 312),
        (480, 300), (400, 232), (345, 205), (290, 192), (235, 187), (170, 188), (125, 182), (105, 173), (95, 165), (84, 148)]  # fmt: skip
SEEDS = {"navy": [(8, 20), (8, 70), (125, 8), (225, 15), (330, 15), (400, 4), (5, 180), (150, 45)], "grass": [(250, 150), (150, 130), (200, 250), (110, 150), (90, 270), (330, 80), (420, 60), (320, 260), (420, 290)], "path": [(150, 200), (75, 160), (280, 205), (400, 250)]}
REGION = (0, 0, 470, 330)

NAVY_BGR = (49, 34, 7)
RUST = [(38, 92, 176), (44, 112, 186), (40, 70, 140)]

src = cv2.imread(sys.argv[1])[:, :, :3]
H, W = src.shape[:2]
P = Paper(W, H, seed=4)
f = src.astype(np.float32)
B, G, R = [f[..., i] for i in range(3)]
rng = np.random.default_rng(7)


def ramp(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


gr, bg = G / np.maximum(R, 1), B / np.maximum(G, 1)
grassy = ramp(gr, 0.83, 0.93) * ramp(gr, 1.3, 1.12) * ramp(bg, 0.68, 0.56)
trunk = (R > 1.3 * G) & (bg < 0.62) & (R > 60) & (R < 190)
loose = (R > 1.08 * G) & (R > 1.15 * B) & (R > 48) & (R < 190) & (gr < 0.9)
road = cv2.distanceTransform((~((R > 200) & (gr < 0.9))).astype(np.uint8), cv2.DIST_L2, 5)  # distance to a path
brown = ((trunk | loose) & (road > 3)).astype(np.uint8)  # but not the dark cut edge beside a path
brown = cv2.morphologyEx(brown, cv2.MORPH_OPEN, np.ones((3, 3)))
_, c = cv2.connectedComponents(brown, connectivity=4)
size = np.bincount(c[brown > 0], minlength=c.max() + 1)
trunk = (size[c] > 110) & (c > 0)

# --- cut out the crowns
inside = np.zeros((H, W), bool)
x0, y0, x1, y1 = REGION
inside[y0:y1, x0:x1] = True
seeds = np.zeros((H, W), np.int32)
for x, y in [p for q in SEEDS.values() for p in q]:
    cv2.circle(seeds, (x, y), 3, 1, -1)
sure = cv2.erode(((grassy > 0.9) | ((R > 170) & (gr < 0.9))).astype(np.uint8), np.ones((3, 3))) > 0
seeds[sure] = 1
seeds[(np.max(f, 2) < 50) & (cv2.boxFilter(np.max(f, 2), -1, (7, 7)) < 52)] = 1
for i, (_, _, pts, _) in enumerate(PLANTS):
    for x, y in pts:
        cv2.circle(seeds, (x, y), 3, i + 2, -1)
seeds[~inside] = 1
flat = src.copy()
t8 = cv2.dilate(trunk.astype(np.uint8), np.ones((3, 3)))
flat = cv2.inpaint(flat, t8 * inside.astype(np.uint8), 5, cv2.INPAINT_TELEA)
lab = cv2.watershed(cv2.bilateralFilter(flat, 7, 24, 4), seeds.copy())
lab[lab < 0] = 0
near = cv2.dilate(lab.astype(np.float32), np.ones((3, 3))).astype(np.int32)
lab = np.where(lab == 0, near, lab) - 1  # 0 is not a plant
leaves = lab > 0
far = cv2.distanceTransform((~leaves).astype(np.uint8), cv2.DIST_L2, 5)


# --- what lies behind them
def spread(img, ok, s):
    w = blur(ok.astype(np.float32), s)
    return blur(img * ok[..., None], s) / np.maximum(w, 1e-4)[..., None]


def poly(ps):
    s, m = P.mask([smooth(p, 10) for p in ps])
    o = np.zeros((H, W), np.float32)
    o[s] = m
    return o


detail = 1 + P.grain[..., None] * 1.3
clean_g = (grassy > 0.95) & (far > 26)
tone_g = spread(f, clean_g, 26)
clean_p = (R > 225) & (far > 5)
tone_p = spread(f, clean_p, 12)
g_m, p_m = poly(GRASS), poly([PATH])
back = np.array(NAVY_BGR, np.float32) * (1 + 0.8 * P.grain[..., None])
rim = np.clip(g_m - Paper.shift(g_m, 0, 2), 0, 1)[..., None]
back = back * (1 - 0.35 * blur(g_m, 4)[..., None])
back = back * (1 - g_m[..., None]) + tone_g * detail * (1 + 0.12 * rim) * g_m[..., None]
fade = ramp(np.arange(W, dtype=np.float32), 50, 68)[None, :, None] * 0.6 + 0.4
back = back * (1 - p_m[..., None]) + tone_p * (1 + 0.5 * P.grain[..., None]) * fade * p_m[..., None]

# near a crown, grass and forest lose its shadow; path and trunk pixels away from the leaves are kept
hidden = blur((far < 3.2).astype(np.float32), 0.9)
light = tone_g / np.maximum(spread(f, (grassy > 0.8) & (far > 2), 5), 1)
unshade = np.clip(light, 1, 2.6)
# the cut edge beside a path stays
k = (grassy * ramp(far, 46, 26) * ramp(road, 6, 12) * inside)[..., None]
out = f * (1 - k) + f * unshade * k
# leftovers of undergrowth and deep shadow, wherever grass or open forest should now show
odd = (grassy < 0.5) & (R < 190) | (light[..., 1] > 1.55)
hidden = np.maximum(hidden, blur((odd & (g_m > 0.5) & (p_m < 0.02) & (far < 46) & ((road > 9) | (far < 5))).astype(np.float32), 1.3) * 1.6)
hidden = np.maximum(hidden, (1 - g_m) * (1 - p_m) * ramp(far, 40, 14))
hidden = np.clip(hidden, 0, 1)
hidden[~inside] = 0
hidden[(~trunk) & (R > 200) & (far > 1.5)] = 0
P.rgb = out * (1 - hidden[..., None]) + back * hidden[..., None]


# --- bare branches
def strip(a, b, w0, w1):
    a, b = np.array(a, float), np.array(b, float)
    d = (b - a) / max(np.hypot(*(b - a)), 1e-6)
    n = np.array([-d[1], d[0]])
    return np.array([a + n * w0 / 2, b + n * w1 / 2, b - n * w1 / 2, a - n * w0 / 2])


def grow(x, y, ang, length, w, depth, out, q):
    """a tapering branch in straight cuts, forking as it goes"""
    x1, y1 = x + length * np.cos(ang), y + length * np.sin(ang)
    out.append(strip((x, y), (x1, y1), w, w * 0.62))
    if depth == 0:
        return
    s = q.choice([-1, 1])
    grow(x1 - 0.6 * np.cos(ang), y1 - 0.6 * np.sin(ang), ang + s * q.uniform(0.12, 0.3), length * q.uniform(0.66, 0.8), w * 0.62, depth - 1, out, q)
    m = q.uniform(0.45, 0.7)
    grow(x + (x1 - x) * m, y + (y1 - y) * m, ang - s * q.uniform(0.55, 0.85), length * q.uniform(0.5, 0.64), w * 0.52, depth - 1, out, q)


def limbs(comp):
    """the ends of the trunk's three limbs, from its own pixels: (x, y, angle, width)"""
    ys, xs = np.nonzero(comp)
    top, h = ys.min(), ys.max() - ys.min()
    row = xs[ys <= top + 2]
    foot = xs[ys >= ys.max() - 3].mean()
    out = [(row.mean(), top + 1.5, np.arctan2(-h, (row.mean() - foot) * 1.0), np.ptp(row) + 1.0)]
    upper = ys < top + h * 0.6
    for side in (-1, 1):
        e = (xs * side)[upper].max()
        pick = upper & (xs * side >= e - 3)
        ex, ey = xs[pick].mean(), ys[pick].mean()
        out.append((ex, ey, np.arctan2(-0.95, side * 0.62), max(np.ptp(ys[pick]) * 0.62, 2.5)))
    return out, h


n, comps = cv2.connectedComponents((trunk & inside).astype(np.uint8), connectivity=8)
near_trunk = np.zeros((H, W), np.float32)
for i, (name, kind, pts, foot) in enumerate(PLANTS):
    m = lab == i + 1
    ys, xs = np.nonzero(m)
    bx0, bx1, by0, by1 = xs.min(), xs.max(), ys.min(), ys.max()
    q = np.random.default_rng(100 + i)
    if kind == "tree":
        ids = np.bincount(comps[cv2.dilate(m.astype(np.uint8), np.ones((5, 5))) > 0], minlength=n)
        ids[0] = 0
        for c_ in np.nonzero(ids)[0]:  # its own trunk stands under the middle of the crown
            if abs(np.nonzero(comps == c_)[1].mean() - (bx0 + bx1) / 2) > 14:
                ids[c_] = 0
        assert ids.max() > 0, name + ": no trunk found"
        own = comps == ids.argmax()
        ends, h = limbs(own)
        cw = bx1 - bx0
        parts = []
        for j, (x, y, a, w) in enumerate(ends):
            reach = (y - by0) * 0.5 if j == 0 else cw * 0.2
            grow(x, y, a, max(reach, 8), w, 4 if cw > 95 else 3, parts, q)
        for t in (0.3, 0.55):  # two side shoots, so the crown isn't only three plumes
            x, y, a, w = ends[0]
            grow(x, y + h * 0.16 * (1 + t), a + (0.75 if t < 0.5 else -0.75), cw * 0.13, 2.8, 2, parts, q)
        tips = own.copy()
        tips[ends[0][1].astype(int) + int(h * 0.45) :] = False
        twig = np.median(f[tips], 0) * 1.04
        P.piece(parts, twig, (1.5, 2.5, 2.2, 0.32), rim=0.2, w=0.8, low=0.12, grain=0.8)
        soft = blur(own.astype(np.float32), 0.7)
        if foot:
            ys2, xs2 = np.nonzero(own)
            low = xs2[ys2 >= ys2.max() - 3]
            P.piece(strip((low.mean(), ys2.max() - 4), foot, np.ptp(low) + 1, np.ptp(low) + 3), (40, 76, 126), None, rim=0.1, w=0.8)
        near_px = cv2.distanceTransformWithLabels((~cv2.erode(own.astype(np.uint8), np.ones((3, 3))).astype(bool)).astype(np.uint8), cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL)[1]
        core = cv2.erode(own.astype(np.uint8), np.ones((3, 3))) > 0
        table = np.zeros((near_px.max() + 1, 3), np.float32)
        table[near_px[core]] = f[core]
        colour = np.where(core[..., None], f, table[near_px])
        a = np.clip(soft * 2, 0, 1)[..., None]
        ys2, xs2 = np.nonzero(own)
        if not foot:
            fx, fy = xs2[ys2 >= ys2.max() - 2].mean(), ys2.max()
            s, mm = P.mask(circle(fx + 3, fy - 0.5, cw * 0.16, 2.6))
            P.shadow(s, mm, 0, 0, 2.2, 0.45)
        P.rgb = P.rgb * (1 - a) + colour * a
    elif kind == "bush":
        parts = []
        cx, bw, bh = (bx0 + bx1) / 2, bx1 - bx0, by1 - by0
        base = lambda x: ys[np.abs(xs - x) < 3].max() - 1
        for t in np.linspace(-0.62, 0.62, 7):
            x = cx + t * bw * 0.42 + q.uniform(-1.5, 1.5)
            grow(x, base(x), -np.pi / 2 + t * 0.95 + q.uniform(-0.12, 0.12), bh * q.uniform(0.34, 0.46) * (1 - 0.3 * abs(t)), 3.3, 2, parts, q)
        fy = np.median([base(x) for x in np.linspace(bx0 + 8, bx1 - 8, 7)])
        s, mm = P.mask(circle(cx + 2, fy + 0.5, bw * 0.36, 2.6))
        P.shadow(s, mm, 0, 0, 2.4, 0.4)
        P.piece(parts, (44, 70, 106), (1.2, 2, 2, 0.35), rim=0.2, w=0.7, low=0.1, grain=0.8)
    else:
        parts = []
        cx = foot[0] if foot else (bx0 + bx1) / 2
        by = foot[1] if foot else by1
        parts.append(strip((cx, by), (cx, by0 + (by - by0) * 0.55), 6, 3.6))
        for a, t in ((-0.05, 0.55), (0.55, 0.62), (-0.6, 0.68), (0.3, 0.45), (-0.3, 0.42)):
            grow(cx, by0 + (by - by0) * t, -np.pi / 2 + a, (by - by0) * 0.24, 3.2, 3, parts, q)
        P.piece(parts, (66, 56, 30), (1, 2, 2, 0.3), rim=0.12, w=0.7, low=0.05, grain=0.8)

    if kind != "far":  # the last few leaves: some still hanging, some on the grass below
        ends_ = [p[1:3].mean(0) for p in parts[len(parts) // 3 :]]
        fall = []
        for _ in range(60):
            x, y = q.uniform(bx0 - 6, bx1 + 10), by1 + q.uniform(-14, 16)
            if len(fall) < 5 and 0 <= y < H and 0 <= x < W and g_m[int(y), int(x)] > 0.9 and p_m[int(y), int(x)] == 0 and grassy[min(int(y) + 3, H - 1), int(x)] > 0.5:
                fall.append((x, y))
        hang = [ends_[j] for j in q.choice(len(ends_), min(len(ends_), 5 if kind == "tree" else 2), replace=False)]
        for x, y in hang + fall:
            a, z = q.uniform(0, 3.14), q.uniform(1.7, 2.4)
            t = np.array([(-1.5, 0), (-0.3, 0.7), (1.2, 0), (-0.3, -0.7)]) * z
            leaf = np.stack([x + t[:, 0] * np.cos(a) - t[:, 1] * np.sin(a), y + t[:, 0] * np.sin(a) + t[:, 1] * np.cos(a)], 1)
            P.piece(leaf, RUST[q.integers(3)], (0.7, 1.1, 0.9, 0.35), rim=0.15, w=0.5, grain=0.4)

# --- the mask: every pixel that a tree changes belongs to the nearest tree
moved = (np.abs(np.round(P.rgb) - f).max(2) > 2.5).astype(np.uint8)
moved = cv2.morphologyEx(cv2.morphologyEx(moved, cv2.MORPH_CLOSE, np.ones((5, 5))), cv2.MORPH_OPEN, np.ones((3, 3))) > 0
where = cv2.distanceTransformWithLabels((~leaves).astype(np.uint8), cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL)[1]
table = np.zeros(where.max() + 1, np.int32)
table[where[leaves]] = lab[leaves]
owner = np.where(leaves, lab, np.where(moved & inside, table[where], 0))
cv2.imwrite(sys.argv[3], (owner * (250 // len(PLANTS))).astype(np.uint8))
green = np.clip(np.round(np.where((owner > 0)[..., None], P.rgb, f)), 0, 255)
cv2.imwrite(sys.argv[2].replace(".png", "_green.png"), green.astype(np.uint8), [cv2.IMWRITE_PNG_COMPRESSION, 9])
P.rgb = green.astype(np.float32)

# --- late autumn grass: duller and browner, by the same rule at every pixel
b2, g2, r2 = [P.rgb[..., i] for i in range(3)]
gr2, bg2 = g2 / np.maximum(r2, 1), b2 / np.maximum(g2, 1)
w = (ramp(gr2, 0.83, 0.93) * ramp(gr2, 1.3, 1.12) * ramp(bg2, 0.68, 0.56))[..., None] * inside[..., None]
P.rgb = P.rgb * (1 - w + w * np.array([1.2, 0.83, 0.94], np.float32))
done = np.clip(np.round(P.rgb), 0, 255).astype(np.uint8)
done[~inside] = src[~inside]
cv2.imwrite(sys.argv[2], done, [cv2.IMWRITE_PNG_COMPRESSION, 9])
