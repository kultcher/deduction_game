"""Repairs the tavern's roof, from its own pixels.  tavern.py <picture> <out.png>

Michael, Dec 24: "Go ahead with the other buildings as well." The bakery is the model. <picture> is the unrepaired
tavern-papercraft-v1.png: once the repair is committed, take it from Git history.
  1  the big diagonal in front, upper right, is gone, and what it hid continues
  2  the tie beam is one straight timber, end to end
  3  the rafter behind the beam comes out above it, in line, and so does the gable timber beside it
  4  the right-hand post runs up to the tie beam
"""

import sys
from paper import *

P = Picture(sys.argv[1])
I, X, Y = P.I, P.X, P.Y

# --- as traced
old_top = P.trace((420, 128), (1210, 57), 430, 1200, 2)
old_bot = P.trace((340, 196), (1280, 125), 350, 1270, 2)
top, bot, LIP = line((413, 129.5), (1536, 39)), line((335, 195.5), (1536, 112)), 7.5
near = P.ras([(560, -8), (548, 0), (430, 111), (324, 215), (290, 215), (470, -8)])
hanger = P.ras([(655, -8), (663, 0), (764, 97.5), (900, 97.5), (788, -8)])
xx = np.linspace(330, 1545, 40)
beam = P.ras([(x, top(x) - 1) for x in xx] + [(x, bot(x) + LIP) for x in xx[::-1]])
SH = under(Y - bot(X) - LIP)

# --- 3. above the beam, left: the rafter and the gable timber, each edge on the line it has below
slopes = [(448, 245, 0.97), (465, 252, 1.0), (509, 265, 0.933), (530, 270, 0.92), (564, 291, 0.92)]
E = [lambda y, x0=x0, y0=y0, s=s: x0 + (y0 - y) / s for x0, y0, s in slopes]
bay = P.ras([(628, -8), (655, -8), (764, 97.5), (764, 108), (628, 116)])
soft = np.clip((X - 628) / 26, 0, 1)
P.lay(P.tone(520, 30, 120, 50) * P.flat(540, 25, 90, 60), bay * soft)
yy = 206 + fold(Y, 34)
px = P.src(along(X, Y, yy, E), yy)
strip = lambda a, b: P.ras([(a(-8), -8), (b(-8), -8), (b(120), 120), (a(120), 120)])
clip = P.ras([(560, -8), (655, -8), (764, 97.5), (764, 110), (560, 120)])
raft, gable = strip(E[0], E[2]), strip(E[3], E[4])
P.shade(P.fall(np.maximum(raft, gable), 2, 3, 9, 0.5), clip * (1 - raft))
P.lay(px, np.maximum(raft, gable) * clip)
P.shade(P.fall(hanger, -3, 3, 7, 0.45), clip)
# and its foot no longer smears over the wall plate
P.lay(P.at(-45, -13), P.ras([(484, 259), (513, 267), (500, 285), (484, 285)], soft=1.2) * (Y > 255 + (X - 473) * 0.285))

# --- right of the hanging rafter, timbers slide down their own length to meet the straightened beam
d = np.maximum(top(X) - old_top(np.minimum(X, 1200)), 0) * np.clip((Y - 12) / 25, 0, 1)
s = np.where(X < 880, 1.02, 0.7)
P.lay(P.at(-s * d, -d), P.ras([(664, -8), (1120, -8), (1120, 90), (774, 110), (774, 104)]))

# --- 1. what the diagonal hid: roof
rafter_r = P.ras([(1425, -8), (1432, 0), (1476, 52), (1545, 52), (1545, -8)])
roof = P.ras([(1070, -8), (1545, -8), (1545, 60), (1070, 100)]) * (1 - rafter_r)
P.lay(P.tone(1060, 10, 70, 35) * 0.94 * P.flat(540, 25, 90, 60), roof * np.clip((X - 1070) / 40, 0, 1))
P.shade(P.fall(rafter_r, -3, 3, 10, 0.55), roof)
P.shade(1 - 0.35 * np.exp(-np.maximum(top(X) - Y, 0) / 9), roof * np.clip((X - 1070) / 40, 0, 1))
t = np.clip((Y - 18) / 10, 0, 1)[..., None]
P.lay(I * (1 - t) + P.at(-0.85 * 16, -16) * t, rafter_r)

# --- the chimney's corner, the plaster, the wall beam
m = P.ras([(1195, 90), (1280, 90), (1280, 195), (1262, 183)], soft=5) * (X < 1280)
P.lay(P.at(0, 68) * under(Y - bot(X) - LIP, 0.32, 8)[..., None], np.clip(m * 2, 0, 1))
P.lay(P.src(X, 226 + (Y - 105) * 0.4) * SH[..., None], P.ras([(1279.5, 90), (1318, 90), (1320, 236), (1280.5, 236)]) * np.clip((232 - Y) / 18, 0, 1))
wtop = line((1322, 235.6), (1376, 230.6))
wall = P.ras([(1318, 90), (1424, 90), (1424, wtop(1424) + 1), (1320, wtop(1320) + 1)])
side = (1 - 0.42 * np.exp(-np.maximum(X - 1318, 0) / 9)) * (1 - 0.42 * np.exp(-np.maximum(1421 - X, 0) / 7))
P.lay(P.tone(1065, 170, 50, 70) * 0.95 * P.flat(108, 390, 42, 120) * side[..., None] * SH[..., None] ** np.array([1.2, 1.0, 0.75]), wall)  # shadow on plaster is warm
mx = np.where(X < 1368, X, 1368 - fold(X - 1368, 26))
P.lay(P.src(mx, Y - wtop(X) + wtop(mx)), P.ras([(1320, wtop(1320)), (1424, wtop(1424)), (1424, 297), (1360, 301), (1360, 280), (1320, 280)]))

# --- 2. the tie beam: the left's own pixels, straightened, then mirrored where the diagonal began
v = (Y - top(X)) / (bot(X) - top(X))


def straight(x):
    return P.src(x, np.where(v < 1, old_top(x) + v * (old_bot(x) - old_top(x)), old_bot(x) + Y - bot(X)))


t = np.clip((X - 1150) / 14, 0, 1)[..., None]
b = straight(X) * (1 - t) + straight(2 * 1164 - X) * t
P.lay(b, beam)
keep = P.ras([(684, 191), (712, 191), (712, 238), (684, 238)])  # the sign's bracket hangs in front
P.lay(I, np.maximum(near, keep))

# --- 4. the post, up to the beam; its grain is the clean stretch below, mirrored
Pl, Pr = 1422.5, 1476.5
post = P.ras([(Pl, bot(Pl) + LIP), (Pr, bot(Pr) + LIP), (Pr, 330), (Pl, 330)])
side = P.ras([(1476, 118), (1545, 105), (1545, 315), (1476, 315)])
P.shade(P.fall(post, 0, 0, 3.5, 0.5), side)
P.lay(P.src(X, 334 + fold(330 - Y, 50)), post * np.clip((330 - Y) / 24, 0, 1))
P.shade(SH, post)
P.save(sys.argv[2])
