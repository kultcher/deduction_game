"""A crow in three poses, and a black mourning ribbon.  mourning.py <out folder>

Transparent cut-outs, evenly lit, no ground shadow. The three crows share one size of picture, one scale, and the same
spot for the feet: (250, 384).
"""

import sys
from cut import *

BLACK, WING, FEATHER = (58, 47, 43), (70, 57, 51), (50, 40, 37)
BEAK, LEG = (62, 60, 62), (56, 54, 58)
FOOT = 384
soft = dict(shadow=(3, 5, 5, 0.45), rim=0.55, w=1.8, low=0.1, grain=1.0)


def strip(a, b, w0, w1):
    a, b = np.array(a, float), np.array(b, float)
    d = (b - a) / np.hypot(*(b - a))
    n = np.array([-d[1], d[0]])
    return np.array([a + n * w0 / 2, b + n * w1 / 2, b - n * w1 / 2, a - n * w0 / 2])


def feather(x, y, ang, length, w):
    """a long feather with a rounded end"""
    c, s = np.cos(ang), np.sin(ang)
    p = np.array([(0, -w * 0.3), (length * 0.5, -w * 0.5), (length * 0.9, -w * 0.42), (length, 0), (length * 0.9, w * 0.42), (length * 0.5, w * 0.5), (0, w * 0.3)])
    return smooth(np.stack([x + p[:, 0] * c - p[:, 1] * s, y + p[:, 0] * s + p[:, 1] * c], 1), 8)


def legs(P, a, b):
    for (x, y), fx in ((a, 236), (b, 266)):
        P.piece([strip((x, y), (fx, FOOT - 8), 9, 7)] + [strip((fx, FOOT - 9), (fx + dx, FOOT - 1), 7, 4) for dx in (-26, -12, 16)], LEG, **soft)


def eye(P, x, y):
    P.piece(circle(x, y, 8.5), (150, 190, 205), shadow=None, rim=0.1, w=1)
    P.piece(circle(x - 1, y, 4.6), (28, 22, 20), shadow=None, rim=0, w=1)


def crow(pose):
    P = Paper(480, 400, clear=True, seed=6)
    if pose == "perched":
        legs(P, (238, 312), (272, 312))
        for a, l in ((0.86, 150), (0.76, 158), (0.66, 150)):
            P.piece(feather(290, 245, a, l, 34), FEATHER, **soft)
        P.piece(np.array([(146, 116), (84, 143), (90, 151), (148, 150)]), BEAK, **soft)
        P.piece(smooth([(174, 86), (214, 106), (246, 148), (300, 202), (334, 262), (308, 306), (254, 324), (204, 300), (172, 246), (156, 194), (138, 152), (142, 108)]), BLACK, **soft)
        for i, (a, l) in enumerate(((0.98, 178), (0.9, 162), (0.8, 142))):
            P.piece(feather(236 + 6 * i, 190 - 4 * i, a, l, 40), FEATHER, **soft)
        P.piece(smooth([(212, 168), (262, 176), (304, 222), (318, 268), (272, 264), (226, 234), (206, 200)]), WING, **soft)
        eye(P, 164, 124)
    elif pose == "pecking":
        legs(P, (240, 300), (276, 300))
        for a, l in ((-0.02, 128), (-0.13, 136), (-0.24, 128)):
            P.piece(feather(306, 226, a, l, 34), FEATHER, **soft)
        P.piece(np.array([(102, 326), (70, 380), (80, 383), (134, 352)]), BEAK, **soft)
        P.piece(smooth([(352, 222), (296, 184), (226, 190), (168, 230), (126, 278), (98, 312), (108, 346), (146, 350), (178, 322), (226, 318), (290, 316), (340, 276)]), BLACK, **soft)
        for i, (a, l) in enumerate(((0.2, 178), (0.1, 166), (0.0, 148))):
            P.piece(feather(232 + 4 * i, 224 - 6 * i, a, l, 40), FEATHER, **soft)
        P.piece(smooth([(214, 206), (266, 194), (316, 214), (340, 246), (292, 262), (236, 262), (206, 238)]), WING, **soft)
        eye(P, 126, 318)
    else:
        for i in range(4):  # the far wing, raised behind
            P.piece(feather(216, 190, -1.42 + 0.13 * i, 172 - 12 * i, 36), (44, 35, 32), **soft)
        legs(P, (238, 308), (270, 308))
        for a, l in ((0.62, 142), (0.5, 150), (0.38, 142)):
            P.piece(feather(292, 246, a, l, 34), FEATHER, **soft)
        P.piece(np.array([(124, 136), (62, 156), (67, 165), (126, 170)]), BEAK, **soft)
        P.piece(smooth([(150, 106), (192, 122), (238, 158), (300, 202), (336, 256), (306, 302), (252, 318), (202, 296), (166, 248), (142, 206), (118, 172), (120, 128)]), BLACK, **soft)
        for i in range(6):  # the near wing, half open and swept back
            P.piece(feather(236 + 5 * i, 196 + 7 * i, -0.86 + 0.15 * i, 226 - 17 * i, 40), FEATHER if i % 2 else (56, 45, 41), **soft)
        for i in range(4):
            P.piece(feather(226 + 8 * i, 200 + 10 * i, -0.78 + 0.2 * i, 132 - 9 * i, 40), WING, **soft)
        P.piece(smooth([(202, 206), (222, 172), (262, 144), (292, 138), (300, 164), (288, 204), (262, 238), (226, 240)]), WING, **soft)
        eye(P, 142, 142)
    return P


def ribbon():
    """a bow of black cloth with a narrow pale hem, so its shape holds at the size of a cottage door"""
    P = Paper(280, 330, clear=True, seed=9)
    cloth, fold, hem = (50, 42, 40), (32, 27, 26), (176, 184, 192)

    def cut(pts, col=cloth):
        pts = np.array(pts, float)
        P.piece(pts, hem, shadow=(3, 5, 5, 0.45), rim=0.1)
        s, m = P.mask(pts)
        inner = np.zeros((P.h, P.w), np.float32)
        inner[s] = cv2.erode(m, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (15, 15)))
        P.piece(pts, col, shadow=None, rim=0.35, clip=inner)

    for k in (-1, 1):
        X = lambda *p: [(140 + k * x, y) for x, y in p]
        cut(X((4, 98), (44, 104), (84, 300), (56, 282), (28, 314)))
    for k in (-1, 1):
        X = lambda *p: [(140 + k * x, y) for x, y in p]
        cut(smooth(X((8, 92), (52, 34), (104, 22), (126, 62), (122, 122), (88, 146), (44, 126)), 14))
        P.piece(smooth(X((30, 92), (66, 66), (98, 62), (102, 92), (92, 114), (62, 110)), 12), fold, shadow=None, rim=0.3)
    cut(smooth([(116, 70), (140, 62), (164, 70), (168, 96), (162, 122), (140, 128), (118, 122), (112, 96)], 12))
    return P


for n in ("perched", "pecking", "wings"):
    crow(n).save(os.path.join(sys.argv[1], "crow_%s.png" % n))
ribbon().save(os.path.join(sys.argv[1], "mourning_ribbon.png"))
