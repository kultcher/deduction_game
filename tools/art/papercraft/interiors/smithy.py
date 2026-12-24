"""Repairs the smithy's roof, from its own pixels.  smithy.py <picture> <out.png>

Michael, Dec 24: "Go ahead with the other buildings as well." The bakery is the model. <picture> is the unrepaired
smithy-papercraft-v1.png: once the repair is committed, take it from Git history.
  1  the left rafter's foot goes behind the wall beam, not to a loose point on top of it
  2  the short rafter that ran into the chimney is gone, and the chimney is as wide above the beam as below
  3  the big diagonal, upper right, is gone, with the two loose braces that only met it
  4  the tie beam and wall beam run on to the right-hand post, which goes up to the roof
  5  the right-hand rafter is on one line above and below the tie beam
"""

import sys
from paper import *

P = Picture(sys.argv[1])
I, X, Y = P.I, P.X, P.Y
top = P.trace((880, 72), (1340, 57), 660, 1330)
bot = P.trace((560, 142), (1400, 120), 560, 1390)
LIP = 6.5
wtop = P.trace((1240, 214), (1370, 212), 1240, 1370, 1, 3)
wbot = P.trace((1240, 263), (1400, 261), 1260, 1400, 1, 3)
SH = under(Y - bot(X) - LIP)
POST = 1497

# --- 1. the wall beam over the rafter's foot
wl = line((450, 226), (980, 217.6))
m = P.ras([(500, wl(500) - 1), (650, wl(650) - 1), (650, 268), (500, 268)])
P.lay(P.at(140, -2.2), m * np.clip(np.minimum(X - 504, 646 - X) / 16, 0, 1) * np.clip((262 - Y) / 14, 0, 1))

# --- 2. roof and chimney where the short rafter was
above = Y < top(X) + 1.5  # the beam goes back on top at the end
m = P.ras([(945, -8), (997, -8), (997, 80), (945, 80)]) * above
chim = P.ras([(996.5, -8), (1096, -8), (1096, 80), (996.5, 80)]) * above
grain = P.flat(320, 30, 90, 60)
P.lay(P.tone(905, 10, 50, 40) * grain, m * np.clip((X - 945) / 18, 0, 1))
P.shade(P.fall(chim, -2, 1, 6, 0.4), m)
P.shade(1 - 0.3 * np.exp(-np.maximum(top(X) - Y, 0) / 8), m * np.clip((X - 945) / 18, 0, 1))
mx = 2 * 1096 - X
P.lay(P.src(mx, Y - top(X) + top(mx)), chim * np.clip((1096 - X) / 4, 0, 1))

# --- 3, 5. upper right: roof, and the rafter carried up
UP = P.ras([(1195.5, -8), (POST, -8), (POST, 80), (1195.5, 80)]) * above
roof = P.tone(905, 10, 50, 40) * 0.92 * grain
P.lay(roof, UP)
E = [lambda y: 1290 + (y - 128) / 0.965, lambda y: 1360 + (y - 127) / 0.97, lambda y: 1390 + (y - 127) / 0.985]
strip = lambda a, b, y0, y1: P.ras([(a(y0), y0), (b(y0), y0), (b(y1), y1), (a(y1), y1)])


def rafter(yy):
    return P.src(along(X, Y, yy, E), yy)


r = strip(E[0], E[2], -8, 80)
P.shade(P.fall(r, 2, 3, 9, 0.5), UP * (1 - r))
P.lay(rafter(142 + fold(Y, 36)), r * UP)
P.shade(P.fall(P.ras([(1100, -8), (1195.5, -8), (1195.5, 80), (1100, 80)]), 3, 1, 6, 0.45), UP)
P.shade(1 - 0.3 * np.exp(-np.maximum(top(X) - Y, 0) / 8), UP)

# --- below the beam, right
LOW = P.ras([(E[2](120), 120), (POST, 120), (POST, 216), (E[2](216), 216)])
P.lay(P.tone(1220, 150, 60, 45) * grain, LOW)
low_r = strip(E[1], E[2], 120, 216)
P.shade(P.fall(low_r, 2, 2, 8, 0.45), LOW)
P.shade(SH, LOW)
P.lay(rafter(np.where(Y > 172, 344 - Y, Y)), low_r * (Y > 172))
P.lay(rafter(np.where(Y > 190, 380 - Y, Y)), strip(E[0], E[1], 186, 216) * (Y > 188))
# plaster, stud, then the wall beam in front of the rafter's foot
P.lay(P.at(0, 82), P.ras([(1424, 255), (POST + 2, 255), (POST + 2, 374), (1424, 374)]) * np.clip((372 - Y) / 14, 0, 1))
P.lay(P.at(0, 74), P.ras([(1396, 255), (1433, 255), (1433, 334), (1396, 334)]) * np.clip((332 - Y) / 14, 0, 1) * np.clip((X - 1396) / 8, 0, 1))
P.shade(under(Y - wbot(X) - 4, 0.6, 9), P.ras([(1396, 255), (POST, 255), (POST, 340), (1396, 340)]) * np.clip((X - 1396) / 8, 0, 1))
wb = P.ras([(1330, wtop(1330) - 1), (POST, wtop(POST) - 1), (POST, wbot(POST) + 4.5), (1330, wbot(1330) + 4.5)])
mx = 1338 - fold(X - 1338, 80)
P.lay(P.src(mx, Y - wtop(X) + wtop(mx)), wb * (X >= 1338))

# --- 4. the tie beam runs on, mirrored
v = (Y - top(X)) / (bot(X) - top(X))
mx = 2 * 1326 - X
t = np.clip((X - 1312) / 14, 0, 1)[..., None]
px = P.src(mx, np.where(v < 1, top(mx) + v * (bot(mx) - top(mx)), bot(mx) + np.minimum(Y - bot(X), 4.5)))
bm = P.ras([(930, top(930)), (POST, top(POST)), (POST, bot(POST) + LIP), (930, bot(930) + LIP)])
P.lay(I * (1 - t) + px * t, bm * np.where(X < 1312, Y < top(X) + 20, 1))
P.edge((930, top(930)), (POST, top(POST)), (62, 108, 192), 1.6, 0.75)
# the post, full height; its grain is the clean stretch below, mirrored
post = P.ras([(POST + 0.5, -8), (1545, -8), (1545, 350), (POST + 0.5, 350)])
P.shade(P.fall(post, -1, 0, 5, 0.45), P.ras([(1470, -8), (POST, -8), (POST + 1, 345), (1470, 345)]) * np.clip((340 - Y) / 60, 0, 1))
g = np.where(X < 1520, 0.80, 0.93)
dim = 1 - (1 - g) * np.clip((300 - Y) / 260, 0, 1)
P.lay(P.src(X, 352 + fold(350 - Y, 70)) * dim[..., None], post * np.clip((350 - Y) / 24, 0, 1))
P.save(sys.argv[2])
