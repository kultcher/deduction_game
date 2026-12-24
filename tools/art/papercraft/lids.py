"""Suggests a character's eyelid numbers (LIDS) from the traced lash and eye.  lids.py <character> <work dir>

The corners stay at the lash tips or outside them: inside, the lash kinks as it closes.
Run it once src.png is there, and paste what it prints. For each eye it finds the corners, skew and drop
that bring the lash down onto the lower rim, the lash's centre line, and the skin colour just above it.
"off by" is how far (px) the closed lash misses the rim, on average and at worst.
"""

import sys, os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from outline import character

K, b = character(sys.argv[1]), sys.argv[2]
import cv2, numpy as np

rgb = cv2.imread(b + "/src.png", -1)[..., 2::-1].astype(float)
P = {p["name"]: p for p in K.P}


def span(path, xs):
    """Top and bottom of an outline at each x."""
    m = np.zeros((1536 * 4, 1024 * 4), np.uint8)
    cv2.fillPoly(m, [np.round(np.array(path) * 4).astype(np.int32)], 1)
    out = [np.where(m[:, int(x * 4)])[0] for x in xs]
    return np.array([(q.min() / 4, q.max() / 4) if len(q) else (np.nan, np.nan) for q in out])


for s, side in (("l", "left"), ("r", "right")):
    if "lash_" + s not in P:
        continue
    lash = P["lash_" + s]["paths"][0]
    lx = np.array(lash)[:, 0]
    # the eye opening: the one already in LIDS, or OPENINGS for a new character, or the face's own holes
    opening = getattr(K, "LIDS", {}).get(side + "_lid", {}).get("opening")
    opening = opening or getattr(K, "OPENINGS", {}).get(s, ("face", 1 if s == "l" else 2))
    hole = P[opening[0]]["paths"][opening[1]] if isinstance(opening, tuple) else opening
    hx = np.array(hole)[:, 0]
    xs = np.arange(max(lx.min(), hx.min()) + 2, min(lx.max(), hx.max()) - 1)
    mid = span(lash, xs).mean(1)
    rim = span(hole, xs)[:, 1]
    want = np.maximum(rim - mid, 0)
    fit = np.ones(len(xs))
    n = len(xs) // 6
    fit[:n] = fit[-n:] = 0.15  # the rim can be near vertical at its ends; don't chase it there
    best = None
    for c0 in range(int(lx.min()) - 20, int(lx.min()) + 2):
        for c1 in range(int(lx.max()) - 1, int(lx.max()) + 21):
            for skew in np.arange(0.4, 2.6, 0.05):
                u = np.clip((xs - c0) / (c1 - c0), 0, 1)
                q = np.maximum(np.sin(np.pi * u**skew), 0) ** 0.8
                drop = (fit * q * want).sum() / (fit * q * q).sum() + 0.5
                e = np.abs(q * drop - want)
                if best is None or (fit * e**2).mean() < best[0]:
                    best = ((fit * e**2).mean(), c0, c1, skew, drop, e)
    _, c0, c1, skew, drop, e = best
    x0, x1 = int(lx.min()) - 10, int(lx.max()) + 11
    ly = np.array(lash)[:, 1]
    y0, y1 = int(ly.min()) - 32, int(max(rim.max(), (mid + want).max())) + 12
    fx = np.linspace(lx.min() + 2, lx.max() - 2, 8)
    line = [(round(x), round(y)) for x, y in zip(fx, span(lash, fx).mean(1))]
    up = [rgb[int(t) - 11 : int(t) - 6, int(x)] for x, t in zip(xs, span(lash, xs)[:, 0])]
    col = tuple(int(v) for v in np.percentile(np.concatenate(up), 65, 0))
    print(
        f'    "{side}_lid": dict(\n        canvas=({x0}, {y0}, {x1 - x0}, {y1 - y0}),\n'
        f"        line={line},\n        opening={opening},\n        colour={col},\n"
        f'        lash="{side}_lash",\n        corners=({c0}, {c1}),\n        skew={skew:.2f},\n'
        f"        drop={drop:.0f},\n    ),  # off by {e.mean():.1f}, {e.max():.1f}"
    )
