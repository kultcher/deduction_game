"""The hanging green, where the town meets: the backdrop alone, with no gallows and no people.  meeting_green.py <out.png>

Lit evenly, so the game can add dusk and torchlight. It is cropped to fill the screen: nothing that matters is within
150 px of an edge. The middle is plain, for the gallows. The town along the top is the map's own paper buildings.
"""

import sys
from cut import *

W, H = 2400, 1600
CX, CY = 1200, 940  # the middle of the ring
P = Paper(W, H)
rng = np.random.default_rng(11)

GRASS, GRASS_LO, GRASS_HI = (58, 121, 129), (54, 112, 116), (63, 130, 141)
DIRT, DIRT_HI = (99, 142, 193), (108, 152, 203)
LEAF, LEAF_MID, LEAF_LO, LEAF_FAR = (100, 110, 62), (90, 95, 44), (84, 76, 24), (92, 72, 30)
TRUNK = (43, 77, 129)


def wavy(y, amp, step, seed, bottom=H + 80):
    """a sheet of paper with a gently curved top edge"""
    r = np.random.default_rng(seed)
    top = [(x, y + r.uniform(-amp, amp)) for x in range(-160, W + 161 + step, step)]
    return np.concatenate([smooth(top, closed=False), [(W + 200, bottom), (-200, bottom)]])


def lobes(x, y, r, seed, n=9, flat=0.8):
    """a round, scalloped crown, or a bush when it's cut off flat"""
    q = np.random.default_rng(seed)
    out = [circle(x, y, r * 0.78, r * 0.78 * flat)]
    for i in range(n):
        t = 2 * np.pi * (i + q.uniform(-0.18, 0.18)) / n
        out.append(circle(x + r * 0.62 * np.cos(t), y + r * 0.62 * flat * np.sin(t), r * q.uniform(0.36, 0.46)))
    return out


def bush(x, y, w, col, seed, shadow=(3, 4, 7, 0.4)):
    q = np.random.default_rng(seed)
    n = 4
    parts = [circle(x + w * (i / (n - 1) - 0.5) * 0.72, y - w * h, w * q.uniform(0.19, 0.23)) for i, h in enumerate((0.1, 0.24, 0.2, 0.08))]
    full = np.zeros((H, W), np.float32)
    full[: int(y), :] = 1
    P.piece(parts + [np.array([(x - w * 0.42, y - w * 0.12), (x + w * 0.42, y - w * 0.12), (x + w * 0.5, y), (x - w * 0.5, y)])], col, shadow, clip=full)


def tree(x, y, r, col, back, seed, lean=0):
    """trunk and three branches in front of the crown, as in the graveyard; (x, y) is the trunk's foot"""
    top = y - r * 1.75
    P.shadow(*P.mask(circle(x + r * 0.15, y - 2, r * 0.75, r * 0.13)), 0, 0, 12, 0.42)
    if back:
        P.piece(lobes(x + r * 0.42 * (1 if lean >= 0 else -1), top + r * 0.12, r * 0.9, seed + 1), back, (5, 8, 12, 0.42))
    P.piece(lobes(x, top, r, seed), col, (5, 9, 13, 0.5))
    t, b = r * 0.1, r * 0.17
    limb = lambda x0, y0, x1, y1, a, c: np.array([(x0 - a, y0), (x1 - c, y1), (x1 + c, y1 + c * 0.35), (x0 + a, y0 + a * 0.6)])
    trunk = np.array([(x - b, y), (x - t, y - r * 0.95), (x - t * 0.75, top - r * 0.12), (x + t * 0.75, top - r * 0.12), (x + t, y - r * 0.95), (x + b, y)])
    P.piece([trunk, limb(x - t * 0.2, y - r * 0.98, x - r * 0.42, top + r * 0.2, t * 0.95, t * 0.62), limb(x + t * 0.2, y - r * 0.9, x + r * 0.42, top + r * 0.13, t * 0.95, t * 0.62)], TRUNK, (4, 6, 8, 0.5))


# --- the dusk sky, in sheets
P.paint(np.s_[0:H, 0:W], np.ones((H, W), np.float32), (120, 86, 60))
for y, amp, step, col, seed in ((112, 22, 330, (126, 92, 78), 1), (190, 24, 290, (134, 104, 104), 2), (262, 22, 340, (142, 122, 140), 3), (326, 18, 300, (150, 146, 180), 4)):
    P.piece(wavy(y, amp, step, seed), col, (0, -3, 9, 0.16), rim=0.1, low=0)

# --- far trees, the hill, the town
P.piece([wavy(425, 8, 300, 5)] + [circle(x, 420 + rng.uniform(-14, 10), rng.uniform(46, 78)) for x in range(-40, W + 60, 74)], LEAF_FAR, (0, -2, 10, 0.25), rim=0.16)
P.piece([wavy(440, 8, 300, 6)] + [circle(x, 446 + rng.uniform(-12, 10), rng.uniform(34, 60)) for x in range(-20, W + 60, 66)], LEAF_LO, (0, -2, 9, 0.35), rim=0.18)
P.piece(wavy(458, 7, 420, 7), GRASS_LO, (0, -2, 8, 0.4), rim=0.2)

house = lambda n: cv2.imread(os.path.join(ART, "buildings_paper", n + ".png"), -1)
cottage = lambda n: cv2.imread(os.path.join(ART, "cottages_poc", n + "-cottage-papercraft-v1.png"), -1)
TOWN = [("mill", 60, 238, 1), ("dorian", 246, 172, 0), ("bakery", 446, 232, 1), ("nisha", 640, 156, 0), ("chapel", 802, 326, 1),
        ("edda", 962, 168, 0), ("greta", 1400, 176, 0), ("bartholomew", 1566, 160, 0), ("town_hall", 1752, 300, 1),
        ("agnes", 1948, 172, 0), ("tavern", 2152, 246, 1), ("lian", 2348, 160, 0)]  # fmt: skip
for n, x, h, big in TOWN:
    P.picture(house(n) if big else cottage(n), x, 492 + rng.uniform(-6, 6), h)
for i, (x, w, c) in enumerate(((150, 120, LEAF_MID), (345, 110, LEAF), (548, 120, LEAF_LO), (722, 96, LEAF), (884, 104, LEAF_MID), (1062, 130, LEAF),
                               (1306, 124, LEAF_MID), (1484, 100, LEAF), (1650, 96, LEAF_MID), (1856, 110, LEAF), (2036, 116, LEAF_LO), (2262, 110, LEAF))):  # fmt: skip
    bush(x, 500, w, c, 40 + i)

# --- the green: dirt first, then the grass laid over it with the ring cut out
P.piece(wavy(494, 5, 500, 8), DIRT, None, rim=0, low=0)


def ring(rx, ry, seed, amp):
    q = np.random.default_rng(seed)
    t = np.linspace(0, 2 * np.pi, 360, endpoint=False)
    k = sum(q.uniform(0.4, 1) * np.sin(f * t + q.uniform(0, 6.28)) / f**0.5 for f in (3, 5, 7, 11, 16))
    k = 1 + amp * k / np.abs(k).max()
    return np.stack([CX + rx * k * np.cos(t), CY + ry * k * np.sin(t)], 1)


s, m = P.piece(ring(808, 374, 21, 0.028), DIRT_HI, (0, 0, 5, 0.12), rim=0.1, low=0.08)
for x, y, r in ((560, 760, 46), (1890, 1050, 54), (700, 1215, 40), (1700, 700, 36), (1330, 1335, 44)):
    P.piece(smooth([(x + r * a * k, y + r * 0.36 * b * k) for a, b, k in zip(np.cos(np.arange(8) * 0.785), np.sin(np.arange(8) * 0.785), np.random.default_rng(x).uniform(0.75, 1.2, 8))]), (94, 136, 186), (0, 0, 3, 0.1), rim=0.1, low=0.08)

outer = ring(945, 418, 23, 0.028)
lane = smooth([(960, 560), (1090, 532), (1124, 500), (1120, 430), (1290, 430), (1288, 500), (1326, 532), (1450, 560), (1300, 640), (1100, 640)])
s, hole = P.mask([outer, lane])
full = np.zeros((H, W), np.float32)
full[s] = hole
s, g = P.mask(wavy(494, 5, 500, 8))
sheet = np.zeros((H, W), np.float32)
sheet[s] = g
lay = sheet * (1 - full)
P.piece(np.array([(-100, 380), (W + 100, 380), (W + 100, H + 100), (-100, H + 100)]), GRASS, (3, 7, 10, 0.5), thick=7, clip=lay)
P.piece(ring(676, 290, 24, 0.03), GRASS, (3, 8, 10, 0.5), thick=7)

# --- a few low rises of grass, well outside the ring
P.piece(smooth([(-200, 1180), (60, 1230), (250, 1330), (420, 1450), (760, 1530), (1000, 1700), (-200, 1700)]), GRASS_HI, (3, -2, 12, 0.3), thick=0)
P.piece(smooth([(2600, 1200), (2350, 1235), (2160, 1330), (1960, 1455), (1650, 1535), (1420, 1700), (2600, 1700)]), GRASS_HI, (-3, -2, 12, 0.3), thick=0)
P.piece(smooth([(-200, 1400), (100, 1430), (420, 1545), (620, 1700), (-200, 1700)]), GRASS, (3, -2, 12, 0.3))
P.piece(smooth([(2600, 1410), (2290, 1440), (1990, 1550), (1800, 1700), (2600, 1700)]), GRASS, (-3, -2, 12, 0.3))


def tuft(x, y, h, seed):
    q = np.random.default_rng(seed)
    P.piece([np.array([(x + dx - h * 0.11, y), (x + dx * 2.1 + q.uniform(-3, 3), y - h * k), (x + dx + h * 0.11, y)]) for dx, k in ((-h * 0.24, 0.7), (0, 1), (h * 0.24, 0.75))], (56, 104, 96), (2, 2, 4, 0.35), rim=0.22, w=1.1)


for i, (x, y) in enumerate(((330, 640), (2080, 620), (420, 1330), (2010, 1345), (250, 1010), (2180, 980), (900, 1500), (1540, 1510), (660, 560), (1790, 556))):
    tuft(x, y, 26, 60 + i)
    tuft(x + 34, y + 7, 19, 80 + i)

# --- trees at the sides, far to near
tree(236, 640, 92, LEAF_MID, LEAF_LO, 100)
tree(2176, 636, 96, LEAF_MID, LEAF_LO, 110, -1)
tree(70, 850, 170, LEAF, LEAF_LO, 120)
tree(2336, 840, 176, LEAF, LEAF_LO, 130, -1)
tree(70, 1310, 222, LEAF_MID, LEAF_FAR, 150, -1)
tree(2340, 1318, 218, LEAF, LEAF_LO, 160)
bush(300, 1330, 190, LEAF, 170)
bush(2106, 1338, 180, LEAF_MID, 171)
P.save(sys.argv[1])
