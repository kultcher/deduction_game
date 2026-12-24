"""Repairs three torn smudges in the mill, from its own pixels.  mill.py <picture> <out.png>

Michael, Dec 24: "Go ahead with the other buildings as well." <picture> is the unrepaired mill-papercraft-v1.png: once
the repair is committed, take it from Git history. The mill's roof joints are sound, so only the smudges change:
  1  the pale tear on the big gear's top right tooth: the beam and rafter behind it carry on
  2  the pale tear behind the left brace: plaster, in the shadow of the timbers around it
  3  the orange smear on that brace's edge: the edge it has further down
"""

import sys
import numpy as np, cv2

I = cv2.imread(sys.argv[1]).astype(np.float32)
H, W = I.shape[:2]
X, Y = np.meshgrid(np.arange(W, dtype=np.float32), np.arange(H, dtype=np.float32))
O = I.copy()
blur = lambda a, s: cv2.GaussianBlur(a, (0, 0), s)


def ras(p, soft=0):
    m = np.zeros((H * 4, W * 4), np.uint8)
    cv2.fillPoly(m, [np.round((np.array(p, float) + 0.5) * 64).astype(np.int32)], 255, lineType=cv2.LINE_AA, shift=4)
    m = cv2.resize(m, (W, H), interpolation=cv2.INTER_AREA).astype(np.float32) / 255
    return blur(m, soft) if soft else m


def at(dx, dy):
    return cv2.remap(I, (X + dx).astype(np.float32), (Y + dy).astype(np.float32), cv2.INTER_CUBIC)


def lay(px, m):
    global O
    O = O * (1 - m[..., None]) + px * m[..., None]


# 1. the gear's tooth stays in front, as traced
tooth = ras([(690, 251), (714, 269.5), (738.5, 249.5), (761, 276.5), (740.5, 297), (700, 330), (660, 300)])
hole = ras([(712, 226), (782, 226), (790, 262), (770, 292), (738, 300), (716, 262)], 1.2) * (1 - tooth)
rafter = ras([(762, 190), (721, 249), (716, 262), (690, 262), (690, 190)])
t = np.clip((Y - 264) / 4, 0, 1)[..., None]
lay(at(64, 3.2) * (1 - t) + at(34, 6) * t, hole * (1 - rafter))  # the beam behind, and the dark below it
lay(at(17, -31), hole * rafter)
lay(O * 0.72, blur(np.roll(tooth, (3, 2), (0, 1)), 3) * hole)

# 2. plaster behind the brace
tri = ras([(159.5, 166), (164.5, 161), (221, 161), (159.5, 223)])
px = np.median(I[230:330, 220:330], (0, 1)) * (I / np.maximum(blur(I, 6), 1)).mean(2)[..., None]
px = cv2.remap(px, (X + 45).astype(np.float32), (Y + 108).astype(np.float32), cv2.INTER_LINEAR)
sh = lambda d, k, s: 1 - k * np.exp(-np.maximum(d, 0) / s)
px = px * (sh(Y - 161, 0.62, 16) * sh(X - 159, 0.3, 5) * sh((222.5 - (X - 159) * 1.0 - Y) * 0.7, 0.35, 5) * 0.86)[..., None] * np.array([0.82, 0.92, 1.03], np.float32)  # shadow here is warm
lay(px, tri)
# and the stud's edge no longer shows through the brace
lay(at(14, -14), ras([(153, 236), (165, 224), (165, 291), (153, 302)], 0.8))

# 3. the brace's lower edge
band = ras([(196, 258), (196, 224), (262, 160), (300, 160), (300, 168), (206, 259)], 1.0)
lip = 160.8 + (X - 200) * 0.053  # the beam's underside stays in front
band = band * np.clip(Y - lip, 0, 1)
s = 1.035
t = np.clip((X - 232) / 10, 0, 1)[..., None]
px = at(-38, 38 * s) * (1 - t) + at(-76, 76 * s) * t
t = np.clip((X - 262) / 8, 0, 1)[..., None]
px = px * (1 - t) + at(-104, 104 * s) * t
lay(px * sh(Y - lip, 0.55, 7)[..., None], band)

cv2.imwrite(sys.argv[2], np.clip(np.round(O), 0, 255).astype(np.uint8))
