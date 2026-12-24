"""Step 4: the parts the portrait lacks: closing eyelids and four mouths.  parts.py <character> <work dir>

Needs cut.py run first. Writes parts/. Positions come from characters/<character>.py.
"""

import sys, os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from outline import character

K, b = character(sys.argv[1]), sys.argv[2]
import math, json, numpy as np, cv2

O = b + "/parts"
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


# where there is face to take a shadow: none falls past a face seen in profile
FACE = np.zeros((1536, 1024), np.float32)
l = next(l for l in json.load(open(b + "/cutout/layers.json")) if l["name"] == "face_base")
q = cv2.imread(b + "/cutout/face_base.png", -1)[..., 3] / 255
FACE[l["y"] : l["y"] + l["h"], l["x"] : l["x"] + l["w"]] = q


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
            sh = sh * (FACE[y : y + h, x : x + w] if clip is None else clip)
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


# --- mouths, laid along the portrait's own lip line
m_ = K.MOUTH  # None when the mouths are supplied (pack.py)
meta = {}
if m_:
    A = np.array(m_["start"], float)
    L = m_["length"]
    th = math.atan2(*m_["slope"])
    ex = np.array([math.cos(th), math.sin(th)])
    ey = np.array([-ex[1], ex[0]])
    U = np.linspace(0, 1, 60)
    M = m_["canvas"]
    col = m_["colours"]
    meta["mouths"] = dict(zip("xywh", M))
    top = interp(m_["top"], U)
    mid = interp(m_["line"], U)


    def mouth(n, opn, u0=0, u1=1, teeth=0, tongue=0, lift=0, thick=17, round_=0, gap=None):
        # gap=(from, to) opens only that stretch of the lips and leaves their corners shut where they rest, for lips
        # framed by a beard: narrowing them whole with u0 and u1 pulls them off the frame (Michael, Dec 23)
        uu = u0 + (u1 - u0) * U
        s = np.sin(np.pi * U)
        lean = m_.get("lean", 0)
        Q = lambda v: [A + ex * (L * a + lean * min(c, 0) * (1 - a)) + ey * c for a, c in zip(uu, v)]
        t = top * (1 - round_) - round_ * 9 * s**0.6 - lift * s
        m = mid * (1 - round_) - lift * s * 0.7
        prof = interp(m_["opening"], U) if not round_ else s**0.6
        if gap:
            prof = np.sin(np.pi * np.clip((U - gap[0]) / (gap[1] - gap[0]), 0, 1)) ** 1.3
        lt = m + opn * prof
        if "bottom" in m_:  # the lower lip's own edge, for a lip line too wavy to be copied down to it
            lb = np.maximum(lt, interp(m_["bottom"], U) + opn * 0.75 * prof)
        else:
            lb = lt + thick * (interp(m_["lower"], U) if not round_ else s**0.5)
        c = C(*M)
        poly = lambda a, z: Q(a) + Q(z)[::-1]
        crease = m_.get("crease", 0)  # a dark lip line that runs on past the lips at both corners
        edge = 2 * np.minimum(1, s * 3) if crease else 2
        hole = c.paper(poly(m - edge, lt + edge), col["hole"], 4)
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
                col["tongue"],
                8,
                0.3,
                hole,
            )
        if teeth:
            c.paper(poly(m - 3, m + teeth * np.minimum(1, prof * 1.6)), col["teeth"], 8, 0.45, hole)
        c.paper(poly(lt, lb), col["lower"], 9, 0.22)
        c.paper(poly(t, m + 1), col["upper"], 9, 0.3)
        if crease:
            w = crease * (0.45 + 0.55 * np.abs(2 * U - 1) ** 3)
            c.paper(poly(m - w, m + w), col["hole"], 0)
            for q in (Q(m)[0], Q(m)[-1]):
                a = np.linspace(0, math.tau, 16)
                c.paper([q + crease * np.array([math.cos(t), math.sin(t)]) for t in a], col["hole"], 0)
        c.save(n)


    for i, (_, args) in enumerate(m_["shapes"]):
        mouth(f"mouth_{i + 1}", **args)


# --- eyelids: a skin plate that follows the lash line down behind the eye opening, and the lash
# itself on the same canvas, so one movement carries both
for n, k in K.LIDS.items():
    x0, y0, w, h = k["canvas"]
    c = C(x0, y0, w, h)
    xs = np.arange(x0, x0 + w + 1)
    ln = np.array(k["line"], float)
    y = np.interp(xs, ln[:, 0], ln[:, 1])
    c.paper(
        [(x0 - 9, y0 - 9), (x0 + w + 9, y0 - 9)] + [(a, q) for a, q in zip(xs[::-1], y[::-1])],
        k["colour"],
        0,
    )
    c.save(n)
    hole = k["opening"]
    if isinstance(hole, tuple):  # (piece, which of its outlines)
        hole = P[[p["name"] for p in P].index(hole[0])]["paths"][hole[1]]
    mk = cv2.dilate(
        (ras(hole, w, h, x0, y0) * 255).astype(np.uint8), cv2.getStructuringElement(2, (7, 7))
    )
    cv2.imwrite(f"{O}/{n}_mask.png", cv2.merge([mk] * 3))
    meta[n] = dict(x=x0, y=y0, w=w, h=h)
    lay = {l["name"]: l for l in json.load(open(b + "/cutout/layers.json"))}[k["lash"]]
    q = cv2.imread(f"{b}/cutout/{k['lash']}.png", -1)
    im = np.zeros((h, w, 4), np.uint8)
    im[..., :3] = (24, 28, 38)
    y, x = lay["y"] - y0, lay["x"] - x0
    im[y : y + lay["h"], x : x + lay["w"]] = q
    cv2.imwrite(f"{O}/{k['lash']}.png", im)
json.dump(meta, open(O + "/parts.json", "w"), indent=1)
