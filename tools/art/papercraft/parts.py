"""Step 4: the parts the portrait lacks: closing eyelids and four mouths.  parts.py <work dir> <out dir>

Needs cut.py run first. All positions are Edda's, in portrait pixels.
"""

import os, sys, math, json, numpy as np, cv2

b, O = sys.argv[1:3]
os.makedirs(O, exist_ok=True)
G = np.load(b + "/skin.npy").mean(2)
SS = 4
P = json.load(open(b + "/pieces.json"))


def ras(poly, w, h, x0, y0):
    m = np.zeros((h * SS, w * SS), np.uint8)
    cv2.fillPoly(
        m,
        [np.round((np.array(poly) - [x0, y0]) * SS * 16).astype(np.int32)],
        255,
        shift=4,
        lineType=cv2.LINE_AA,
    )
    return cv2.resize(m, (w, h), interpolation=cv2.INTER_AREA).astype(np.float32) / 255


class C:
    def __init__(s, x0, y0, w, h):
        s.o = (x0, y0, w, h)
        s.c = np.zeros((h, w, 3), np.float32)
        s.a = np.zeros((h, w), np.float32)

    def over(s, c, a):
        na = a + s.a * (1 - a)
        s.c = np.where(
            na[..., None] > 1e-4,
            (c * a[..., None] + s.c * (s.a * (1 - a))[..., None]) / np.maximum(na, 1e-4)[..., None],
            c,
        )
        s.a = na

    def paper(s, poly, rgb, bev=10, shadow=0.0, clip=None):
        x, y, w, h = s.o
        m = ras(poly, w, h, x, y)
        if clip is not None:
            m = m * clip
        if shadow:
            sh = cv2.GaussianBlur(np.roll(m, 2, 0), (0, 0), 2.2) * shadow
            if clip is not None:
                sh = sh * clip
            s.over(np.full((h, w, 3), (18, 34, 70), np.float32), sh)
        f = cv2.GaussianBlur(m, (0, 0), 1.1)
        gy = np.gradient(f, axis=0)
        gx = np.gradient(f, axis=1)
        s.over(
            np.array(rgb[::-1], np.float32) + (G[:h, :w] + bev * 3 * (gy + 0.4 * gx))[..., None], m
        )
        return m

    def save(s, n):
        cv2.imwrite(f"{O}/{n}.png", np.dstack([np.clip(s.c, 0, 255), s.a * 255]).astype(np.uint8))


def interp(k, u):
    k = np.array(k, float)
    x, y = k[:, 0], k[:, 1]
    from scipy.interpolate import PchipInterpolator

    return PchipInterpolator(x, y)(u)


# --- mouths, laid along the original's tilted lip line
A = np.array([391.0, 485])
L = 121.0
th = math.atan2(-34, 116)
ex = np.array([math.cos(th), math.sin(th)])
ey = np.array([-ex[1], ex[0]])
U = np.linspace(0, 1, 60)
M = (376, 430, 146, 112)
meta = {"mouths": dict(x=M[0], y=M[1], w=M[2], h=M[3])}
top = interp(
    [(0, 1), (0.14, -3), (0.24, -5), (0.32, -3), (0.42, -5), (0.62, -3), (0.82, -1), (1, 0)], U
)
mid = interp([(0, 2), (0.25, 7), (0.5, 9), (0.75, 7), (1, 1)], U)


def mouth(n, opn, u0=0, u1=1, teeth=0, tongue=0, lift=0, thick=17, round_=0):
    uu = u0 + (u1 - u0) * U
    s = np.sin(np.pi * U)
    Q = lambda v: [A + ex * L * a + ey * c for a, c in zip(uu, v)]
    t = top * (1 - round_) - round_ * 9 * s**0.6 - lift * s
    m = mid * (1 - round_) + round_ * 0 * s - lift * s * 0.7
    prof = (
        interp([(0, 0), (0.15, 0.52), (0.42, 1), (0.7, 0.78), (0.9, 0.32), (1, 0)], U)
        if not round_
        else s**0.6
    )
    lt = m + opn * prof
    lb = lt + thick * (
        interp([(0, 0), (0.1, 0.3), (0.35, 1), (0.65, 0.75), (0.9, 0.2), (1, 0)], U)
        if not round_
        else s**0.5
    )
    c = C(*M)
    poly = lambda a, z: Q(a) + Q(z)[::-1]
    hole = c.paper(poly(m - 2, lt + 2), (74, 24, 20), 4)
    if tongue:
        c.paper(
            [
                A
                + ex * L * (u0 + (u1 - u0) * 0.43)
                + ey * (m[26] + opn * 1.02)
                + ex * (L * (u1 - u0) * 0.27 * math.cos(q))
                + ey * (opn * 0.42 * math.sin(q))
                for q in np.linspace(0, math.tau, 40)
            ],
            (196, 84, 66),
            8,
            0.3,
            hole,
        )
    if teeth:
        c.paper(poly(m - 3, m + teeth * np.minimum(1, prof * 1.6)), (246, 222, 192), 8, 0.45, hole)
    c.paper(poly(lt, lb), (228, 125, 85), 9, 0.22)
    c.paper(poly(t, m + 1), (186, 88, 54), 9, 0.3)
    c.save("mouth_" + n)


mouth("small", 9, 0.03, 0.95, teeth=5)
mouth("open", 25, 0.05, 0.93, teeth=7, tongue=1, lift=1)
mouth("wide", 15, 0, 1, teeth=10, lift=1)
mouth("oh", 22, 0.24, 0.76, round_=1, thick=10)


# --- eyelid plates: skin that follows the lash line down behind the eye opening
def lid(n, x0, y0, w, h, line):
    c = C(x0, y0, w, h)
    xs = np.arange(x0, x0 + w + 1)
    ln = np.array(line, float)
    y = np.interp(xs, ln[:, 0], ln[:, 1])
    m = c.paper(
        [(x0 - 9, y0 - 9), (x0 + w + 9, y0 - 9)] + [(a, q) for a, q in zip(xs[::-1], y[::-1])],
        (238, 170, 113),
        0,
    )
    c.save(n)
    hole = P[[p["name"] for p in P].index("face")]["paths"][1 if n == "lid_l" else 2]
    mk = cv2.dilate(
        (ras(hole, w, h, x0, y0) * 255).astype(np.uint8), cv2.getStructuringElement(2, (7, 7))
    )
    cv2.imwrite(f"{O}/{n}_mask.png", cv2.merge([mk] * 3))
    meta[n] = dict(x=x0, y=y0, w=w, h=h)


lid(
    "lid_r",
    430,
    236,
    112,
    150,
    [(440, 328), (446, 323), (458, 316), (480, 312.5), (510, 317), (531, 323)],
)
lid(
    "lid_l",
    317,
    270,
    78,
    142,
    [(327, 360), (337, 352), (351, 347.5), (366, 349), (378, 356), (385, 365)],
)
# lashes on the same canvas as their lids so one shader moves both together
for side, (nm,) in dict(r=("lash_r",), l=("lash_l",)).items():
    lay = {l["name"]: l for l in json.load(open(b + "/cutout/layers.json"))}[nm]
    q = cv2.imread(f"{b}/cutout/{nm}.png", -1)
    k = meta["lid_" + side]
    im = np.zeros((k["h"], k["w"], 4), np.uint8)
    im[..., :3] = (24, 28, 38)
    y, x = lay["y"] - k["y"], lay["x"] - k["x"]
    im[y : y + lay["h"], x : x + lay["w"]] = q
    cv2.imwrite(f"{O}/{nm}.png", im)
json.dump(meta, open(O + "/parts.json", "w"), indent=1)
