"""Repairs the bakery interior's roof and back wall, from its own pixels.  bakery.py <picture> <out.png>

<picture> is the unrepaired bakery-papercraft-v1.png: once the repair is committed, take it from Git history.

Michael, Dec 23: "a bunch of oddly aligned beams", and an awning that belongs on an outdoor stall. The tavern, nearly
the same room, is the guide to how the timbers meet. Works back to front, like paper: each timber is moved or slid
along its own length, or drawn from another timber's grain, then given its cut edge and its shadow.

  1  the awning becomes plaster, with a stud and a brace
  2  the tie beam is one straight timber, end to end
  3  its left end lands where the rafter meets the wall plate
  4  the rafter behind it is on one line above and below
  5  the right-hand post runs up to the tie beam
  6  the big diagonal in front, upper right, is gone (Michael, Dec 24: "just remove this part ... entirely")
"""

import sys
import numpy as np, cv2

I = cv2.imread(sys.argv[1]).astype(np.float32)
H, W = I.shape[:2]
X, Y = np.meshgrid(np.arange(W, dtype=np.float32), np.arange(H, dtype=np.float32))
O = I.copy()
blur = lambda a, s: cv2.GaussianBlur(a, (0, 0), s)


def ras(*polys):
    m = np.zeros((H * 4, W * 4), np.uint8)
    for p in polys:
        q = np.round((np.array(p, float) + 0.5) * 4 * 16).astype(np.int32)
        cv2.fillPoly(m, [q], 255, lineType=cv2.LINE_AA, shift=4)
    return cv2.resize(m, (W, H), interpolation=cv2.INTER_AREA).astype(np.float32) / 255


def at(dx, dy, img=I):
    """the picture sampled at (x + dx, y + dy)"""
    return cv2.remap(
        img, (X + dx).astype(np.float32), (Y + dy).astype(np.float32), cv2.INTER_CUBIC, borderMode=cv2.BORDER_REFLECT
    )


def lay(img, m):
    global O
    O = O * (1 - m[..., None]) + img * m[..., None]


def shade(f, m=1.0):
    """multiply by f where m"""
    global O
    O = O * (1 - m + m * f)[..., None]


def line(p, q):
    s = (q[1] - p[1]) / (q[0] - p[0])
    return lambda x: p[1] + s * (x - p[0])


def edge(p, q, rgb, w=1.5, a=0.85):
    """a thin bright cut edge"""
    d = np.array(q, float) - p
    n = np.array([-d[1], d[0]]) / np.hypot(*d) * w / 2
    lay(np.full_like(I, rgb[::-1]), ras([p + n, q + n, q - n, p - n]) * a)


def fall(m, dx, dy, s, k):
    """the soft shadow a piece throws: 1 - k at its foot"""
    return 1 - k * blur(cv2.warpAffine(m, np.float32([[1, 0, dx], [0, 1, dy]]), (W, H)), s)


# --- the pieces that stay in front, as traced
SIGN = ras([(774.5 + 107.8 * np.cos(t), 261 + 60.6 * np.sin(t)) for t in np.linspace(0, 6.283, 90)])
NEAR_RAFTER = [(558, -8), (550, 0), (500, 50), (452, 98), (391, 161), (340, 214), (280, 196), (360, 110), (470, -8)]
CHIMNEY = [(1165, 80), (1160, 114), (1149.5, 175), (1140.5, 230), (1135, 268), (1133, 300), (1330, 300), (1330, 80)]
DIAG = [(1124, -8), (1132, 0), (1160, 27), (1180, 45), (1200, 64), (1240, 101), (1280, 141), (1300, 161), (1340, 205),
        (1360, 226), (1380, 248), (1400, 271), (1418, 291), (1471, 291), (1471, 222), (1484, 211), (1469, 194),
        (1420, 141), (1385, 105), (1326, 44), (1300, 17), (1280, -3), (1272, -8)]  # fmt: skip
front = ras([(1545, 123), (1536, 134), (1481, 208), (1471, 222), (1471, 330), (1545, 330)], [(1418, 291), (1471, 291), (1471, 330), (1418, 330)])
near = ras(NEAR_RAFTER)
chimney = ras(CHIMNEY)

# --- the tie beam: old edges (slightly bowed) and new (straight)
xs = np.arange(480, 1160, 20)
g = I.mean(2)


def trace(f, xs, r=5):
    y = []
    for x in xs:
        y0 = int(round(f(x)))
        y.append(y0 - r + int(g[y0 - r : y0 + r + 1, x - 3 : x + 4].mean(1).argmax()))
    return np.poly1d(np.polyfit(xs, y, 2))


old_top = trace(lambda x: 135 - 0.0834 * x, xs)
old_bot = trace(lambda x: 184.7 - 0.0716 * x, np.arange(420, 1220, 20))
r_top = trace(lambda x: 83.5 - 0.0282 * x, np.arange(1345, 1530, 15), 3)
r_bot = trace(lambda x: 146.7 - 0.0297 * x, np.arange(1400, 1530, 10), 3)
top = line((418.5, 132), (1536, 41))
bot = line((357.5, 194), (1536, 101))
LIP = 7.5  # the dark underside
right = X > 1330
# the diagonal hid the old beam from about x 1165 to 1345, so from there on it is grain from further left, mirrored
xs_ = np.where(right, X, X + 34 * (1 - (X - 360) / 860))
slide = np.clip((X - 1130) / 14, 0, 1)
ot = np.where(right, r_top(xs_), old_top(xs_))
ob = np.where(right, r_bot(xs_), old_bot(xs_))
v = (Y - top(X)) / (bot(X) - top(X))
sy = np.where(v < 1, ot + v * (ob - ot), ob + (Y - bot(X)))
beam_px = cv2.remap(I, xs_.astype(np.float32), sy.astype(np.float32), cv2.INTER_CUBIC)
x2 = 2 * 1143 - (X + 34 * (1 - (X - 360) / 860))
y2 = np.where(v < 1, old_top(x2) + v * (old_bot(x2) - old_top(x2)), old_bot(x2) + (Y - bot(X)))
slid = cv2.remap(I, x2.astype(np.float32), y2.astype(np.float32), cv2.INTER_CUBIC)
mean = lambda a, x0, x1: np.median(a[(X >= x0) & (X < x1) & (v > 0.15) & (v < 0.85)], 0)
gain = mean(beam_px, 1420, 1530) / mean(slid, 1420, 1530)  # its light still follows the old right-hand end
slid = slid * (1 + (gain - 1) * np.clip((X - 1130) / 340, 0, 1)[..., None])
beam_px = beam_px * (1 - slide[..., None]) + slid * slide[..., None]
xx = np.linspace(330, 1545, 40)
beam = ras([(x, top(x) - 1) for x in xx] + [(x, bot(x) + LIP) for x in xx[::-1]])
under = Y - bot(X) - LIP  # how far below the beam's new underside
was = Y - np.where(right, r_bot(X), old_bot(X)) - LIP
SH = lambda d: 1 - 0.68 * np.exp(-((np.maximum(d, 0) / 17) ** 1.15))  # the beam's shadow, as measured on the wall

# --- 1. plaster where the awning was
rake = lambda y: 503 + (277 - y) * 1.058  # the edge of the gable timber
GABLE = [(rake(278), 279.5), (rake(120), 120), (1163, 100), (1160, 114), (1149.5, 175), (1140.5, 230), (1135, 267),
         (882, 272.5), (667, 279), (512, 281.8)]  # fmt: skip
gable = ras(GABLE)
ratio_src = I / np.maximum(blur(I, 6), 1)
red = (I[..., 2] / np.maximum(I[..., 1], 1) > 1.75).astype(np.float32)
ok = (cv2.dilate(red, np.ones((15, 15))) == 0) | (cv2.erode(red, np.ones((15, 15))) == 1)
ok &= (cv2.erode(gable, np.ones((11, 11))) > 0.9) & (cv2.dilate(SIGN, np.ones((23, 23))) < 0.1) & (was > 12)
grain = ratio_src.mean(2) - 1
for k in (red > 0.5, red <= 0.5):  # the red paper's grain is a little stronger than the cream's
    grain[k & ok] *= 0.022 / grain[k & ok].std()
hole = ~ok
for dx, dy in ((0, 26), (0, -26), (52, 0), (-52, 0), (75, 20), (-75, 20), (110, 30), (-110, 30), (160, 25), (-160, 25),
               (230, 0), (-230, 0), (330, 10), (-330, 10), (60, 70), (-60, 70), (0, 75), (140, 80), (-140, 80)):  # fmt: skip
    if not (hole & (gable > 0)).any():
        break
    M = np.float32([[1, 0, dx], [0, 1, dy]])
    o2 = cv2.warpAffine((~hole).astype(np.uint8), M, (W, H)) > 0
    t = hole & o2
    grain[t] = cv2.warpAffine(grain, M, (W, H))[t]
    hole &= ~t
grain[hole] = 0

# --- 6. what the diagonal hid, put into the picture as if it had never been there
diag = cv2.dilate(ras(DIAG), np.ones((5, 5)))


def fill(px, m):
    m = m * (1 - front)
    I[:] = I * (1 - m[..., None]) + px * m[..., None]


shadow = SH(was)[..., None]
fill(at(12, -60), diag * (X > 1471))  # the dark stud
fill(at(-36, 0.5), ras([(1366, 264), (1418, 264), (1418, 318), (1366, 318)]) * np.clip((X - 1367) / 14, 0, 1))  # the wall beam
patch = ras([(1300, 80), (1418, 80), (1418, 264.5), (1302.5, 264.5)])
g_at = lambda x, y: cv2.remap(grain, x.astype(np.float32), y.astype(np.float32), cv2.INTER_LINEAR)
t = np.clip((X - 1352) / 18, 0, 1)
g2 = (g_at(X - 246, Y) * (1 - t) + g_at(X - 304, 382 - Y) * t) / np.sqrt(t * t + (1 - t) ** 2)
side = (1 - 0.42 * np.exp(-np.maximum(X - 1300, 0) / 9)) * (1 - 0.42 * np.exp(-np.maximum(1418 - X, 0) / 7))
fill((np.array([106, 152, 206], np.float32) * ((1 + g2) * side)[..., None]) * shadow, patch)
# the chimney's top corner, past the diagonal's soft shadow
m = blur(ras([(1185, 60), (1277.5, 60), (1277.5, 172), (1262, 160)]), 5) * (X < 1278)
fill(at(0, 80) * shadow, np.clip(m * 2, 0, 1))
yy = 208 + (Y - 105) * 0.5
face = cv2.remap(I, X, yy.astype(np.float32), cv2.INTER_LINEAR)
fill(face * shadow, ras([(1277.5, 60), (1300, 60), (1302, 215), (1277.5, 215)]) * np.clip((210 - Y) / 18, 0, 1))
O = I.copy()

base = np.array([112, 158, 211], np.float32)  # the plaster beside the chimney and under the wall beam, in full light
light = 0.97 + 0.03 * np.clip((X - 520) / 300, 0, 1)
plaster = base * (light * (1 + grain))[..., None]
lay(plaster, gable)

# --- a stud over the one below, and a brace into its foot, as in the tavern
DARK = np.array([29, 46, 91], np.float32)
stud = ras([(985.5, 120), (1042, 120), (1042, 268), (985.5, 268)])
stud_px = at(0, 185)
stud_px = stud_px / blur(stud_px, 14) * DARK
B0, B1 = (838, 135), (985.5, 266)  # the brace's lower edge
s = (B1[1] - B0[1]) / (B1[0] - B0[0])
UP = 55
brace_p = [B0, B1, (985.5, B1[1] - UP), (B0[0], B0[1] - UP)]
brace = ras(brace_p)
r = np.arctan(s)
u, w_ = (X - B0[0]) * np.cos(r) + (Y - B0[1]) * np.sin(r), -(X - B0[0]) * np.sin(r) + (Y - B0[1]) * np.cos(r)
b_px = cv2.remap(I, (905 + u).astype(np.float32), (308 + w_).astype(np.float32), cv2.INTER_CUBIC)
b_px = b_px / np.maximum(blur(b_px, 14), 1) * DARK
rake_m = ras([(rake(290) - 60, 290), (rake(290), 290), (rake(100), 100), (rake(100) - 60, 100)])
wall = gable * (1 - np.maximum(stud, brace))
for m, dx, dy, sg, k in ((stud, 3, 0, 5, 0.5), (brace, 0, 4, 5, 0.5), (rake_m, 4, 3, 7, 0.6), (SIGN, 3, 6, 6, 0.65), (chimney, -2, 0, 6, 0.35)):  # fmt: skip
    shade(fall(m, dx, dy, sg, k), wall)
lay(b_px, brace)
EDGE = (134, 78, 48)
edge(np.array(B0), B1, EDGE, 1.3, 0.55)
edge(np.array(brace_p[3]), brace_p[2], EDGE, 1.3, 0.55)
shade(fall(stud, -3, 0, 4, 0.45), brace)
lay(stud_px, stud)
edge(np.array((986, 120)), (986, 268), EDGE, 1.3, 0.45)
edge(np.array((1041.5, 120)), (1041.5, 268), EDGE, 1.3, 0.3)
shade(fall(SIGN, 3, 6, 6, 0.5), np.maximum(stud, brace) * gable)
# the gable timber's outer edge, straight now the awning isn't over it
strip = ras([(rake(279) - 9, 279), (rake(279), 279), (rake(150), 150), (rake(150) - 14, 150)])
lay(at(-14, 14), strip * (ras([(560, 230), (680, 230), (680, 130), (560, 130)])))
# the wall beam's top edge, where the plaster now meets it
edge(np.array((512, 282)), (668, 279.2), (120, 70, 44), 1.4, 0.7)
edge(np.array((880, 272.8)), (1135, 267.2), (120, 70, 44), 1.4, 0.7)

# --- 4. above the beam: roof, and the rafter carried up on its own line
lines_new = [lambda y: 410 + (241 - y) * 1.048, lambda y: 434 + (249 - y) * 1.0426, lambda y: 475 + (265 - y) * 1.061,
             rake]  # fmt: skip
lines_old = [lambda y: 636 + (81 - y) * 1.037, lambda y: 659 + (80 - y) * 1.0125, lambda y: 735 + (72 - y) * 1.153]
rafter_r = [(1413, -8), (1420, 0), (1475, 61), (1545, 61), (1545, -8)]  # the far-right rafter and all beyond it
rt = ras(rafter_r)
above = ras([(550, -8), (1545, -8), (1545, top(1545) + 2), (415, top(415) + 2), (440, 100)]) * (1 - near) * (1 - rt)
roof = np.array([51, 57, 53], np.float32)
gr = I / np.maximum(blur(I, 7), 1)


def flat(x0, y0, w, h):
    """grain from a clean patch, mirrored to cover the picture"""
    c = gr[y0 : y0 + h, x0 : x0 + w].mean(2)
    c = np.block([[c, c[:, ::-1]], [c[::-1], c[::-1, ::-1]]])
    return np.tile(c, (H // (2 * h) + 1, W // (2 * w) + 1))[:H, :W]


roof_px = roof * flat(555, 12, 70, 58)[..., None]
band = ras([(lines_new[0](y), y) for y in (-8, 130)] + [(lines_new[3](y), y) for y in (130, -8)])
pair_l, pair_r = lambda y: 884 + 0.66 * y, lambda y: 976 + 0.64 * y
pair = ras([(pair_l(-8), -8), (pair_r(-8), -8), (pair_r(110), 110), (pair_l(110), 110)])
lay(roof_px, above)
roof_m = above * (1 - np.maximum(band, pair))
for m, dx, dy, sg, k in ((near, 4, 3, 11, 0.62), (band, 4, 4, 10, 0.6), (pair, 4, 3, 10, 0.55), (rt, -3, 3, 10, 0.55)):  # fmt: skip
    shade(fall(m, dx, dy, sg, k), roof_m)
# the crossing rafter: its own pixels, each face moved onto the line of the part below
a, b, c, d = [f(Y) for f in lines_new]
A, B, C = [f(Y) for f in lines_old]
mx = np.where(X < b, A + (X - a) / (b - a) * (B - A), B + (X - b) / (c - b) * (C - B))
src = lambda k: cv2.remap(I, (mx + k * 1.06).astype(np.float32), (Y - k).astype(np.float32), cv2.INTER_CUBIC)
t = np.clip((Y - 44) / 14, 0, 1)[..., None]
raft = src(0.0) * (1 - t) + src(44.0) * t
# its shaded side: the grain of the part below the beam, back and forth along its length
yy = 190 + np.abs((Y - 20) % 100 - 50)
dk = cv2.remap(I, (X - 1.06 * (yy - Y)).astype(np.float32), yy.astype(np.float32), cv2.INTER_LINEAR)
strip_px = np.array([19, 29, 52], np.float32) * dk / np.maximum(blur(dk, 9), 1)
raft = np.where((X > c)[..., None], strip_px, raft)
lay(raft, band * above)
q = [np.array((lines_new[2](y), y), float) for y in (-6, 120)]
O0 = O.copy()
edge(q[0], q[1], (122, 70, 46), 1.6, 0.8)
O = O0 * (1 - above[..., None]) + O * above[..., None]
# the pair of rafters by the ridge reach down to the beam, each edge kept on its own line
E0, E1 = np.array([884, 903.5, 951, 976]), np.array([0.66, 0.71, 0.673, 0.64])


def pair_src(k):
    y = Y - k
    mx = X - 0.67 * k
    for n in range(3):
        l, r_ = E0[n] + E1[n] * Y, E0[n + 1] + E1[n + 1] * Y
        L, R = E0[n] + E1[n] * y, E0[n + 1] + E1[n + 1] * y
        mx = np.where((X >= l) & (X < r_), L + (X - l) / (r_ - l) * (R - L), mx)
    return cv2.remap(I, mx.astype(np.float32), y.astype(np.float32), cv2.INTER_CUBIC)


t = np.clip((Y - 41) / 7, 0, 1)[..., None]  # no higher: 40 up from there is off the picture
lay(I * (1 - t) + pair_src(40.0) * t, pair * above)

# the far-right rafter comes down a little to sit on the beam
t = np.clip((Y - 18) / 10, 0, 1)[..., None]
lay(I * (1 - t) + at(-0.93 * 18, -18) * t, rt)

# --- 2, 3. the beam's shadow moves with it, then the beam
old_part = 1 - np.maximum.reduce([gable, above, rt])
shade(np.clip(SH(under) / SH(was), 0.3, 1.0), (Y < line((140, 146), (510, 280))(X)) * old_part * (1 - front) * (1 - near) * (X > 340))
shade(SH(under), gable)
# roof uncovered or newly under the beam at its left end
shade(np.clip(1 - 0.25 * np.exp(-np.maximum(top(X) - Y, 0) / 9), 0, 1), above * (1 - band) * (1 - pair))
# plaster and stud at the far right follow the beam's edge down
lay(beam_px, beam)

# --- everything in front goes back on top
lay(I, near)
lay(I, front * (1 - beam))
lay(I, SIGN)

# --- 5. the post runs up to the beam
Pl, Pr = 1417.5, 1471.5
post = ras([(Pl, bot(Pl) + LIP), (Pr, bot(Pr) + LIP), (Pr, 312), (Pl, 312)])
ramp = np.clip((312 - Y) / 24, 0, 1)
# its grain is the clean stretch below, mirrored (lower down, the bread peel hangs in front of it)
t = np.abs((312 - Y) % 160 - 80)
p_px = cv2.remap(I, X, (412 - t).astype(np.float32), cv2.INTER_LINEAR)
row = np.arange(332, 413)
lum = np.poly1d(np.polyfit(row, I[332:413, 1430:1460].mean((1, 2)), 1))
p_px = p_px * (lum(318) / lum(412 - t))[..., None]
shade(fall(post, 0, 0, 3.5, 0.55), ras([(1471, 200), (1490, 200), (1490, 322), (1471, 322)]) * front)
lay(p_px, post * ramp)
shade(SH(under), post * (Y < 200))

cv2.imwrite(sys.argv[2], np.clip(np.round(O), 0, 255).astype(np.uint8))
d = np.abs(np.round(O) - I).max(2) > 0
print("rows changed", np.nonzero(d.any(1))[0][[0, -1]], "share of the picture", round(float(d.mean()), 3))
