"""The gallows for the town meeting, seen from the front, and an unlit standing torch.  meeting_gallows.py <gallows.png> <torch.png>

Both are transparent cut-outs with no ground shadow. The noose hangs at the exact middle of the gallows picture, over the
middle of the platform. The rope is short: the loop ends within the top third, clear of a portrait over the middle.
"""

import sys
from cut import *

# colours from decor/gallows.png
POST, SIDE, BLOCK, BLOCK_SIDE = (60, 81, 144), (48, 63, 104), (68, 103, 175), (54, 74, 129)
BEAM, DECK, EDGE, TRAP = (58, 71, 119), (66, 82, 134), (69, 100, 169), (62, 72, 113)
TREAD, RISER, LEG, ROPE, BRACE, DARK = (117, 144, 187), (62, 75, 117), (61, 84, 151), (120, 160, 210), (80, 120, 184), (44, 56, 92)

W, H, X = 1240, 1120, 620
P = Paper(W, H, clear=True)
q = np.random.default_rng(5)


def cutline(pts, amp=1.1, step=46):
    """straight sides, cut by hand: they wander a pixel or so"""
    out = []
    for a, b in zip(np.array(pts, float), np.roll(np.array(pts, float), -1, 0)):
        n = max(int(np.hypot(*(b - a)) // step), 1)
        for i in range(n):
            out.append(a + (b - a) * i / n + (q.uniform(-amp, amp, 2) if i else 0))
    return np.array(out)


def box(x0, y0, x1, y1, col, **k):
    P.piece(cutline([(x0, y0), (x1, y0), (x1, y1), (x0, y1)]), col, **k)


def timber(x0, y0, x1, y1, col, side, d=18, **k):
    """an upright, with a narrow darker face on its left"""
    P.piece(cutline([(x0 - d, y0 - d * 0.35), (x0 + 2, y0), (x0 + 2, y1), (x0 - d, y1 - d * 0.35)]), side, rim=0.15, **k)
    box(x0, y0, x1, y1, col, shadow=None, **k)


def block(x0, y0, x1, y1, d=20):
    """a paler block, showing its left face and its top"""
    P.piece(cutline([(x0 - d, y0 - d * 0.5), (x1 - d * 0.7, y0 - d * 0.5), (x1, y0 + 1), (x1, y1), (x0, y1), (x0 - d, y1 - d * 0.5)]), BLOCK_SIDE, rim=0.2)
    P.piece(cutline([(x0 - d, y0 - d * 0.5), (x1 - d * 0.7, y0 - d * 0.5), (x1, y0 + 1), (x0, y0 + 1)]), tuple(c * 1.1 for c in BLOCK), shadow=None, rim=0.2)
    box(x0, y0, x1, y1, BLOCK, shadow=None)


# --- under the platform, back to front
box(236, 830, 1004, 905, DARK, shadow=None)
box(236, 925, 1004, 985, tuple(c * 0.92 for c in DARK))
for a, b in ((330, 1), (910, -1)):
    P.piece(cutline([(a, 975), (a, 925), (a + 150 * b, 800), (a + 205 * b, 800)]), BRACE)
for x in (270, 620, 970):
    timber(x - 38, 800, x + 38, 1050, LEG, SIDE)
    block(x - 52, 1030, x + 52, 1092)

# --- the steps, on the left
for i in range(4):
    x, y = 184 - 42 * i, 838 + 62 * i
    P.piece(cutline([(x - 6, y), (228, y), (228, 1092), (x - 6, 1092)]), RISER, rim=0.12)
    P.piece(cutline([(x + 10, y - 20), (230, y - 20), (230, y + 5), (x - 14, y + 5)]), TREAD)

# --- the platform: its top, the trapdoor, its front edge
P.piece(cutline([(256, 668), (984, 668), (1042, 772), (198, 772)]), DECK, shadow=(0, 10, 10, 0.5))
P.piece(cutline([(514, 692), (726, 692), (746, 750), (494, 750)]), TRAP, shadow=None, rim=0.05, low=0.3, w=2)
box(196, 766, 1044, 826, EDGE, shadow=(0, 12, 10, 0.55))

# --- the uprights, braces and beam
for x, b in ((330, 1), (910, -1)):
    P.piece(cutline([(x, 330), (x, 268), (x + 128 * b, 130), (x + 190 * b, 130)]), BRACE)
for x in (330, 910):
    timber(x - 40, 110, x + 40, 690, POST, SIDE)
    block(x - 58, 650, x + 58, 728)
P.piece(cutline([(232, 66), (250, 76), (250, 158), (232, 146)]), SIDE, shadow=None)
P.piece(cutline([(232, 66), (978, 66), (990, 76), (250, 76)]), tuple(c * 1.18 for c in BEAM), shadow=None)
box(250, 74, 990, 158, BEAM, shadow=(3, 9, 9, 0.5))
for x in (330, 910):
    box(x - 28, 120, x + 28, 206, BLOCK)
    block(x - 54, 38, x + 54, 128)

# --- the noose
loop = np.stack([X + 40 * np.sin(np.linspace(0, 2 * np.pi, 90)) * (0.62 + 0.38 * np.sin(np.linspace(0, np.pi, 90))), 299 - 54 * np.cos(np.linspace(0, 2 * np.pi, 90))], 1)


def cord(pts, w):
    """a strip of paper along a line"""
    d = np.gradient(pts, axis=0)
    n = np.stack([-d[:, 1], d[:, 0]], 1) / np.maximum(np.hypot(*d.T), 1e-6)[:, None]
    return np.concatenate([pts + n * w / 2, (pts - n * w / 2)[::-1]])


P.piece(cord(loop, 19), ROPE, shadow=(3, 5, 5, 0.4))
box(X - 9, 150, X + 9, 262, ROPE, shadow=(3, 5, 5, 0.4))
for i in range(3):
    P.piece(circle(X, 210 + 17 * i, 25, 10.5), ROPE, shadow=(1, 4, 4, 0.5))
for dx in (-23, 0, 23):
    P.piece(smooth([(X + dx - 12, 66), (X + dx, 57), (X + dx + 12, 66), (X + dx + 13, 112), (X + dx + 11, 160), (X + dx, 170), (X + dx - 11, 160), (X + dx - 13, 112)]), ROPE, shadow=(3, 4, 5, 0.5))
P.save(sys.argv[1])

# --- the torch: a pole in a block foot, an iron basket, a wrapped head
P = Paper(180, 520, clear=True, seed=8)
IRON, CLOTH = (70, 62, 62), (104, 138, 170)
timber(82, 120, 104, 486, POST, SIDE, d=8)
block(58, 462, 130, 508, 14)
P.piece(smooth([(62, 62), (70, 26), (93, 12), (116, 26), (124, 62), (112, 112), (74, 112)]), CLOTH)
for y in (40, 62, 84):
    P.piece(smooth([(62, y), (93, y + 9), (125, y - 4), (125, y + 10), (93, y + 23), (62, y + 14)]), tuple(c * 0.9 for c in CLOTH), shadow=(1, 3, 3, 0.4))
for a, b in ((50, 72), (136, 114)):
    P.piece(cutline([(a - 6, 58), (a + 6, 58), (b + 6, 134), (b - 6, 134)]), IRON)
box(87, 66, 99, 134, IRON)
P.piece(cutline([(46, 78), (140, 78), (137, 92), (49, 92)]), IRON)
P.piece(cutline([(64, 122), (122, 122), (112, 150), (74, 150)]), IRON)
box(74, 236, 111, 252, IRON)
P.save(sys.argv[2])
