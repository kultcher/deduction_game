"""The town map in late autumn: the same picture with bare trees and dull grass.

bare_town.py <town_open.png> <out folder> [--no-leaves]    writes, all the size of the map:
  town_bare.png        bare trees, dull grass
  town_bare_green.png  bare trees, the grass still green: fade to this one tree at a time
  town_bare_mask.png   each plant its own grey value, 0 elsewhere
  town_bare_grass.png  how much of each pixel is grass: for dulling the grass by itself
  town_bare_order.json for each mask value, its centre and the values that must turn before it

Works from the existing map. Each plant's leaves are cut out (a watershed from the points in bare_town_map.py), what lies
behind is painted in, and branches grow from the ends of the limbs already there. Trunks, paths, walls and water keep
their own pixels. A plant should turn only after the ones it stands in front of, or a bite shows in the leaves behind.
"""

import json
import sys
from cut import *
from bare_town_map import *

args = [a for a in sys.argv[1:] if not a.startswith("--")]
RUST_LEAVES = "--no-leaves" not in sys.argv
DULL = (1.2, 0.83, 0.94)  # the grass's blue, green and red are multiplied by these
RUST = [(38, 92, 176), (44, 112, 186), (40, 70, 140)]
FAR = (66, 56, 30)

src = cv2.imread(args[0])[:, :, :3]
H, W = src.shape[:2]
P = Paper(W, H, seed=4)
f = src.astype(np.float32)
B, G, R = [f[..., i] for i in range(3)]
K3, K5 = np.ones((3, 3), np.uint8), np.ones((5, 5), np.uint8)
grain = P.grain[..., None]


def ramp(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def away(m):
    """distance from a set of pixels"""
    return cv2.distanceTransform((~m).astype(np.uint8), cv2.DIST_L2, 5)


def how_grassy(a):
    b, g, r = [a[..., i] for i in range(3)]
    gr, bg = g / np.maximum(r, 1), b / np.maximum(g, 1)
    return ramp(gr, 0.83, 0.93) * ramp(gr, 1.3, 1.12) * ramp(bg, 0.68, 0.56)


# --- what each visible pixel is
gr, bg = G / np.maximum(R, 1), B / np.maximum(G, 1)
grassy = how_grassy(f)
path = (R > 200) & (gr < 0.9)
_, c = cv2.connectedComponents(path.astype(np.uint8))
path &= np.bincount(c.ravel())[c] > 400
pave = path & (bg > 0.62)  # the pale stones, not the orange clearings
road = away(path)
stone = cv2.morphologyEx(((R > 38) & (gr < 1.15) & (gr > 0.8) & (bg > 0.78)).astype(np.uint8), cv2.MORPH_OPEN, K3) > 0
rock = away(stone)
brown = ((((R > 1.3 * G) & (bg < 0.62) & (R > 60)) | ((R > 1.08 * G) & (R > 1.15 * B) & (R > 48) & (gr < 0.9) & (bg < 0.77))) & (R < 190) & (road > 3)).astype(np.uint8)
brown = cv2.morphologyEx(brown, cv2.MORPH_OPEN, K3)  # drops the thin dark cut edges
_, c = cv2.connectedComponents(brown, connectivity=4)
trunk = (np.bincount(c[brown > 0], minlength=c.max() + 1)[c] > 110) & (c > 0)
dark = (B > 1.35 * G) & (B < 84) & (G < 54)
rocks = (cv2.morphologyEx(stone.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((15, 15), np.uint8)) > 0) & (grassy < 0.3)
_, c = cv2.connectedComponents(cv2.morphologyEx(dark.astype(np.uint8), cv2.MORPH_OPEN, K5))
open_dark = cv2.morphologyEx(((np.bincount(c.ravel())[c] > 2500) & (c > 0)).astype(np.uint8), cv2.MORPH_CLOSE, np.ones((45, 45), np.uint8)) > 0  # the river and the open forest

# --- cut out the leaves
seeds = np.zeros((H, W), np.int32)
seeds[cv2.erode(((grassy > 0.9) | path | dark).astype(np.uint8), K3) > 0] = 1
seeds[cv2.erode((stone & (rock == 0)).astype(np.uint8), K3) > 0] = 1
for i, (_, _, pts, _) in enumerate(PLANTS):
    for p in pts:
        cv2.circle(seeds, p, 3, i + 2, -1)
flat = cv2.inpaint(src, cv2.dilate(trunk.astype(np.uint8), K3), 5, cv2.INPAINT_TELEA)
lab = cv2.watershed(cv2.bilateralFilter(flat, 7, 24, 4), seeds)
lab = np.where(lab < 0, cv2.dilate(np.maximum(lab, 0).astype(np.float32), K3).astype(np.int32), lab) - 1
lab = np.maximum(lab, 0)
leaves = lab > 0
far = away(leaves)


# --- paint what lies behind them
def strip(a, b, w0, w1):
    a, b = np.array(a, float), np.array(b, float)
    d = (b - a) / max(np.hypot(*(b - a)), 1e-6)
    n = np.array([-d[1], d[0]])
    return np.array([a + n * w0 / 2, b + n * w1 / 2, b - n * w1 / 2, a - n * w0 / 2])


def spread(img, ok, s, base):
    """the colour of the good pixels, carried into the gaps between them"""
    out = np.broadcast_to(np.array(base, np.float32), img.shape)
    for k in (s * 4, s):
        w = blur(ok.astype(np.float32), k)[..., None]
        out = out * (1 - np.clip(w * 12, 0, 1)) + blur(img * ok[..., None], k) / np.maximum(w, 1e-4) * np.clip(w * 12, 0, 1)
    return out


def shape(polys):
    o = np.zeros((H, W), np.float32)
    s, m = P.mask([smooth(p, 10) for p in polys])
    o[s] = m
    return o


def lay(back, m, px):
    return back * (1 - m[..., None]) + px * m[..., None]


tone_g = spread(f, (grassy > 0.95) & (far > 26), 26, (59, 135, 142))
tone_p = spread(f, (R > 225) & pave & (far > 14), 12, (145, 200, 250))
tone_n = spread(f, dark & (far > 8) & (R < 14), 20, (49, 34, 7))
forest, path_m, water, quay = shape(FOREST), shape(PATH), shape(WATER), shape(QUAY)
back = tone_g * (1 + 1.3 * grain) * (1 + 0.12 * np.clip(Paper.shift(forest, 0, 2) - forest, 0, 1)[..., None])
back = lay(back, forest, tone_n * (1 + 0.8 * grain) * (1 - 0.35 * blur(1 - forest, 4)[..., None]))
ends = np.arange(W, dtype=np.float32)
fade = np.broadcast_to(0.4 + 0.6 * ramp(ends, 50, 68), (H, W))
cut_edge = np.clip(path_m - Paper.shift(path_m, 0, 2.2), 0, 1)
back = lay(back, path_m, tone_p * (1 + 0.5 * grain) * fade[..., None] * (1 - 0.6 * cut_edge[..., None]))
back = lay(back, water, tone_n * (1 + 0.8 * grain))
back = lay(back, quay, np.array((136, 138, 150), np.float32) * (1 + 0.8 * grain) * (1 + 0.15 * np.clip(quay - Paper.shift(quay, 0, 2), 0, 1) - 0.4 * np.clip(quay - Paper.shift(quay, 0, -2), 0, 1))[..., None])
for line in JOINTS:
    s, m = P.mask(strip(*line, 1.3, 1.3))
    back[s] *= 1 - (m * path_m[s])[..., None] * np.array((0.26, 0.19, 0.12), np.float32)
for p, at in COPY:
    s, m = P.mask(np.array(p, float))
    o = np.zeros((H, W), np.float32)
    o[s] = m
    if at[0] == "plain":
        x, y = at[1:]
        back = lay(back, o, np.median(f[y - 3 : y + 4, x - 3 : x + 4], (0, 1)) * (1 + 0.8 * grain))
        continue
    dx, dy = at
    back = lay(back, o, cv2.warpAffine(f, np.float32([[1, 0, -dx], [0, 1, -dy]]), (W, H), borderMode=cv2.BORDER_REPLICATE))

# near a plant, the ground also loses the plant's shadow; paths and stone keep their own cut edges
hidden = blur((far < 3.2).astype(np.float32), 0.9)
near = spread(f, (grassy > 0.8) & (far > 2), 5, (59, 135, 142))
light = np.clip(tone_g / np.maximum(near, 1), 1, 2.6)
k = (grassy * ramp(far, 46, 26) * ramp(road, 6, 12) * ramp(rock, 5, 11))[..., None]
ground = f * (1 - k) + f * light * k
paved = (ramp(gr, 0.72, 0.76) * ramp(gr, 0.88, 0.84) * ramp(bg, 0.6, 0.66) * ramp(bg, 0.84, 0.78) * (R > 95) * (rock > 0) * ramp(far, 40, 22) * np.clip(blur(path_m, 12) * 3, 0, 1))[..., None]
ground = ground * (1 - paved * (1 - np.clip(tone_p / np.maximum(spread(f, (paved[..., 0] > 0.5) & (far > 2), 4, (145, 200, 250)), 1), 1, 1.9)))
odd = ((grassy < 0.5) & (R < 62)) | (light[..., 1] > 1.55)
odd &= ~(open_dark & (far > 5)) & ~(rocks & (far > 3)) & (forest < 0.5) & (path_m < 0.02) & (water < 0.02) & (far < 40) & (((road > 9) & (rock > 6)) | (far < 5)) & (R < 190)
hidden = np.maximum(hidden, blur(odd.astype(np.float32), 1.3) * 1.6)
hidden = np.maximum(hidden, forest * (1 - path_m) * ramp(far, 40, 14) * ramp(rock, 1, 4))
hidden = np.clip(hidden, 0, 1)
hidden *= 1 - blur(((~trunk) & (path | stone) & (far > 1.5)).astype(np.float32), 0.6)
P.rgb = lay(ground, hidden, back)


# --- bare branches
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


def whole(cx, foot, h, q, w=None):
    """a bare tree from the ground up"""
    w = w or max(h * 0.07, 2)
    parts = [strip((cx, foot), (cx, foot - h * 0.45), w, w * 0.6)]
    for a, t in ((-0.05, 0.45), (0.55, 0.38), (-0.6, 0.32), (0.3, 0.55), (-0.3, 0.58)):
        grow(cx, foot - h * t, -np.pi / 2 + a, h * 0.24, w * 0.53, 3, parts, q)
    return parts


def limbs(own):
    """the ends of a trunk's three limbs, from its own pixels: (x, y, angle, width)"""
    ys, xs = np.nonzero(own)
    top, h = ys.min(), np.ptp(ys)
    row, foot = xs[ys <= top + 2], xs[ys >= ys.max() - 3].mean()
    out = [(row.mean(), top + 1.5, np.arctan2(-h, row.mean() - foot), np.ptp(row) + 1.0)]
    upper = ys < top + h * 0.6
    for side in (-1, 1):
        pick = upper & (xs * side >= (xs * side)[upper].max() - 3)
        out.append((xs[pick].mean(), ys[pick].mean(), np.arctan2(-0.95, side * 0.62), max(np.ptp(ys[pick]) * 0.62, 2.5)))
    return out, h


for i, (x, foot, h) in enumerate(EXTRA):
    P.piece(whole(x, foot, h, np.random.default_rng(500 + i)), np.array(FAR) * (0.78 + 0.16 * (i % 3) / 2), (1, 2, 2, 0.25), rim=0.1, w=0.7, low=0.05, grain=0.8, clip=forest * ramp(rock, 1, 3))

n, comps = cv2.connectedComponents(trunk.astype(np.uint8), connectivity=8)
for i, (name, kind, pts, foot) in enumerate(PLANTS):
    m = lab == i + 1
    ys, xs = np.nonzero(m)
    bx0, bx1, by0, by1 = xs.min(), xs.max(), ys.min(), ys.max()
    bw, bh, cx = bx1 - bx0, by1 - by0, (bx0 + bx1) / 2
    q = np.random.default_rng(100 + i)
    P.rng = np.random.default_rng(700 + i)
    before = P.rgb.copy()
    parts = []
    if kind == "tree":
        ids = np.bincount(comps[cv2.dilate(m.astype(np.uint8), K5) > 0], minlength=n)
        ids = [k_ if c_ and k_ > 25 and abs(np.nonzero(comps == c_)[1].mean() - cx) < 24 else 0 for c_, k_ in enumerate(ids)]
        assert max(ids) > 0, name + ": no trunk found"
        raw = comps == np.argmax(ids)
        own = blur(cv2.morphologyEx(raw.astype(np.uint8), cv2.MORPH_CLOSE, K5).astype(np.float32), 1.6) > 0.46
        tips, h = limbs(own)
        ys2, xs2 = np.nonzero(own)
        rows = np.arange(int(ys2.min() + h * 0.7), ys2.max() - 1)  # below the fork: straight sides, whatever the leaves hid
        lo, hi = np.array([(xs2[ys2 == y].min(), xs2[ys2 == y].max()) for y in rows]).T
        good = hi - lo > 0.85 * np.median(hi - lo)
        sole_y = rows[good].max()
        left, right = np.polyfit(rows[good], lo[good], 1), np.polyfit(rows[good], hi[good], 1)
        for y in range(rows[0], (sole_y if foot else ys2.max()) + 1):
            own[y, max(int(round(np.polyval(left, y))), 0) : int(round(np.polyval(right, y))) + 1] = True
        for j, (x, y, a, w) in enumerate(tips):
            grow(x, y, a, max((y - by0) * 0.5 if j == 0 else bw * 0.2, 8), w, 4 if bw > 95 else 3, parts, q)
        x, y, a, w = tips[0]
        for t in (0.3, 0.55):  # two side shoots, so the crown isn't only three plumes
            grow(x, y + h * 0.16 * (1 + t), a + (0.75 if t < 0.5 else -0.75), bw * 0.13, 2.8, 2, parts, q)
        yy, xx = np.mgrid[:H, :W]
        end = own & np.any([np.hypot(xx - x, yy - y) < 7 for x, y, _, _ in tips], 0)
        P.piece(parts, np.median(f[end], 0) * 1.02, (1.5, 2.5, 2.2, 0.32), rim=0.2, w=0.8, low=0.12, grain=0.8)
        ys2, xs2 = np.nonzero(own)
        low = xs2[ys2 == min(sole_y, ys2.max() - 2)]
        if foot:  # the crown in front hid the bottom of this trunk
            sole = np.median(f[sole_y - 8 : sole_y - 1, low.min() + 2 : low.max() - 1].reshape(-1, 3), 0)
            P.piece(strip((low.mean(), sole_y - 2), (low.mean() * 0.7 + foot[0] * 0.3, foot[1]), np.ptp(low) + 1, np.ptp(low) + 3), sole, None, rim=0, w=0.8, low=0, grain=0.8)
        elif name not in BEHIND_WALL and ys2.max() < H - 4:
            P.shadow(*P.mask(circle(low.mean() + 3, ys2.max() - 0.5, bw * 0.16, 2.6)), 0, 0, 2.2, 0.45)
        # the trunk's own pixels; its rim held some leaf colour, so that comes from just inside
        core = (cv2.erode(raw.astype(np.uint8), K3) > 0) & (gr < 0.8)
        at = cv2.distanceTransformWithLabels((~core).astype(np.uint8), cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL)[1]
        table = np.zeros((at.max() + 1, 3), np.float32)
        table[at[core]] = f[core]
        P.rgb = lay(P.rgb, np.clip(blur(own.astype(np.float32), 0.7) * 2, 0, 1), np.where(core[..., None], f, table[at]))
    elif kind == "bush":
        base = lambda x: ys[np.abs(xs - x) < 3].max(initial=by0) - 1
        for t in np.linspace(-0.62, 0.62, 7 if bw < 85 else 10):
            x = np.clip(cx + t * bw * 0.42 + q.uniform(-1.5, 1.5), bx0 + 2, bx1 - 2)
            grow(x, base(x), -np.pi / 2 + t * 0.95 + q.uniform(-0.12, 0.12), min(bh * q.uniform(0.34, 0.46), 30) * (1 - 0.3 * abs(t)), 3.3, 2, parts, q)
        if name not in BEHIND_WALL:
            P.shadow(*P.mask(circle(cx + 2, np.median([base(x) for x in np.linspace(bx0 + 8, bx1 - 8, 7)]) + 0.5, bw * 0.36, 2.6)), 0, 0, 2.4, 0.4)
        P.piece(parts, (44, 70, 106), (1.2, 2, 2, 0.35), rim=0.2, w=0.7, low=0.1, grain=0.8)
    else:
        x, y = foot or (cx, by1)
        parts = whole(x, y, (y - by0) * 0.98, q)
        P.piece(parts, FAR if kind == "far" else (42, 68, 104), (1, 2, 2, 0.3), rim=0.12, w=0.7, low=0.05, grain=0.8)
    P.rng = np.random.default_rng(900 + i)  # so the rest is the same with or without leaves
    if kind != "far" and RUST_LEAVES:  # the last few leaves: some still hanging, some on the grass below
        fall, tip = [], [p[1:3].mean(0) for p in parts[len(parts) // 3 :]]
        for _ in range(80):
            x, y = q.uniform(bx0 - 6, bx1 + 10), by1 + q.uniform(-14, 16)
            a, b = min(max(int(y), 0), H - 1), min(max(int(x), 0), W - 1)
            open_grass = grassy[a, b] > 0.8 and far[a, b] > 2
            if len(fall) < 5 and forest[a, b] < 0.1 and min(road[a, b], rock[a, b]) > 4 and open_grass:
                fall.append((x, y))
        hang = [tip[j] for j in q.choice(len(tip), min(len(tip), 5 if kind == "tree" else 2), replace=False)]
        for x, y in hang + fall:
            a, z = q.uniform(0, 3.14), q.uniform(1.7, 2.4)
            t = np.array([(-1.5, 0), (-0.3, 0.7), (1.2, 0), (-0.3, -0.7)]) * z
            P.piece(np.stack([x + t[:, 0] * np.cos(a) - t[:, 1] * np.sin(a), y + t[:, 0] * np.sin(a) + t[:, 1] * np.cos(a)], 1), RUST[q.integers(3)], (0.7, 1.1, 0.9, 0.35), rim=0.15, w=0.5, grain=0.4)
    if name in BEHIND_WALL:
        P.rgb = lay(P.rgb, blur((stone | ((cv2.morphologyEx(stone.astype(np.uint8), cv2.MORPH_CLOSE, K5) > 0) & ((gr < 1.2) | (B < 60)) & ~leaves)).astype(np.float32), 0.5), before)

# --- the mask: every pixel a plant changes belongs to the nearest plant
moved = (np.abs(np.round(P.rgb) - f).max(2) > 2.5).astype(np.uint8)
moved = cv2.morphologyEx(cv2.morphologyEx(moved, cv2.MORPH_CLOSE, K5), cv2.MORPH_OPEN, K3) > 0
at = cv2.distanceTransformWithLabels((~leaves).astype(np.uint8), cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL)[1]
table = np.zeros(at.max() + 1, np.int32)
table[at[leaves]] = lab[leaves]
owner = np.where(leaves, lab, np.where(moved, table[at], 0))
STEP = 250 // len(PLANTS)
order = []
for i, (name, kind, _, _) in enumerate(PLANTS):
    m = lab == i + 1
    ys, xs = np.nonzero(m)
    touch = np.unique(lab[cv2.dilate(m.astype(np.uint8), K5) > 0])
    order.append(dict(value=(i + 1) * STEP, name=name, kind=kind, centre=[int(xs.mean()), int(ys.mean())], after=[int(t) * STEP for t in touch if 0 < t <= i]))

green = np.clip(np.round(np.where((owner > 0)[..., None], P.rgb, f)), 0, 255).astype(np.uint8)
w = how_grassy(green.astype(np.float32))
w = np.round(w * 255) / 255
bare = green * (1 - w[..., None] + w[..., None] * np.array(DULL, np.float32))
save = lambda n, a: cv2.imwrite(os.path.join(args[1], n), np.clip(np.round(a), 0, 255).astype(np.uint8), [cv2.IMWRITE_PNG_COMPRESSION, 9])
save("town_bare.png", bare)
save("town_bare_green.png", green)
save("town_bare_mask.png", owner * STEP)
save("town_bare_grass.png", w * 255)
with open(os.path.join(args[1], "town_bare_order.json"), "w") as fh:
    fh.write("[\n" + ",\n".join("  " + json.dumps(o) for o in order) + "\n]\n")
