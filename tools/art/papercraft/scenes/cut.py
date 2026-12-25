"""Cut-paper pictures drawn from shapes: flat colour, paper grain, a thin light cut edge and a soft shadow.

The grain is lifted from the room pictures (the graveyard's bare path), so new scenes match them. Colours are BGR.
"""

import os
import numpy as np, cv2

ART = os.path.join(os.path.dirname(__file__), "..", "..", "..", "..", "assets", "art")


def blur(a, s):
    return cv2.GaussianBlur(a, (0, 0), s)


def _grain(h, w, seed=3, cell=108, scale=1.0):
    """a sheet of grain without repeats: random clean patches, blended so that the grain keeps its strength"""
    rng = np.random.default_rng(seed)
    src = cv2.imread(os.path.join(ART, "interiors_poc", "graveyard-papercraft-v1.png")).astype(np.float32)
    pats = []
    for x, y, a, b in ((790, 765, 400, 112), (560, 915, 520, 100)):
        p = src[y - 20 : y + b + 20, x - 20 : x + a + 20]
        p = (p / blur(p, 9)).mean(2)[20:-20, 20:-20] - 1
        pats.append(cv2.resize(p, None, fx=scale * 1.12, fy=scale * 1.12, interpolation=cv2.INTER_CUBIC))
    num, den = np.zeros((h, w), np.float32), np.zeros((h, w), np.float32)
    n = min(min(p.shape) for p in pats)
    cell = min(cell, n - 1)
    t = np.sin(np.pi * (np.arange(cell) + 0.5) / cell) ** 2
    win = np.outer(t, t).astype(np.float32) ** 1.5
    for oy in (0, cell // 2):
        for ox in (0, cell // 2):
            for y in range(-oy, h, cell):
                for x in range(-ox, w, cell):
                    p = pats[rng.integers(len(pats))]
                    j, i = rng.integers(p.shape[0] - cell), rng.integers(p.shape[1] - cell)
                    c = p[j : j + cell, i : i + cell][:: rng.choice([-1, 1]), :: rng.choice([-1, 1])]
                    y0, x0, y1, x1 = max(y, 0), max(x, 0), min(y + cell, h), min(x + cell, w)
                    s = np.s_[y0 - y : y1 - y, x0 - x : x1 - x]
                    num[y0:y1, x0:x1] += (c * win)[s]
                    den[y0:y1, x0:x1] += (win * win)[s]
    g = num / np.sqrt(np.maximum(den, 1e-6))
    return np.clip(g * 0.03 / g.std(), -0.12, 0.12)


def circle(x, y, r, ry=None, n=72):
    t = np.linspace(0, 2 * np.pi, n, endpoint=False)
    return np.stack([x + r * np.cos(t), y + (ry or r) * np.sin(t)], 1)


def smooth(pts, n=24, closed=True):
    """a smooth curve through the points"""
    p = np.array(pts, float)
    k = len(p)
    out = []
    for i in range(k if closed else k - 1):
        a, b, c, d = (p[j % k] if closed else p[min(max(j, 0), k - 1)] for j in (i - 1, i, i + 1, i + 2))
        for t in np.linspace(0, 1, n, endpoint=False):
            out.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t**3))
    return np.array(out if closed else out + [p[-1]])


class Paper:
    """One picture, painted back to front. With clear=True it starts transparent, and shadows only fall on paper."""

    def __init__(self, w, h, clear=False, seed=3):
        self.w, self.h = w, h
        self.rgb = np.zeros((h, w, 3), np.float32)
        self.a = np.zeros((h, w), np.float32) if clear else np.ones((h, w), np.float32)
        self.grain = _grain(h, w, seed)
        self.rng = np.random.default_rng(seed)

    def mask(self, polys):
        """(box, mask) for the union of some shapes"""
        polys = [np.array(p, float) for p in (polys if isinstance(polys, list) else [polys])]
        q = np.concatenate(polys)
        x0, y0 = np.maximum(np.floor(q.min(0)).astype(int) - 70, 0)
        x1, y1 = np.minimum(np.ceil(q.max(0)).astype(int) + 70, (self.w, self.h))
        m = np.zeros(((y1 - y0) * 3, (x1 - x0) * 3), np.uint8)
        for p in polys:
            cv2.fillPoly(m, [np.round((p - (x0, y0)) * 3 * 16).astype(np.int32)], 255, cv2.LINE_AA, 4)
        m = cv2.resize(m, (x1 - x0, y1 - y0), interpolation=cv2.INTER_AREA).astype(np.float32) / 255
        return np.s_[y0:y1, x0:x1], m

    @staticmethod
    def shift(m, dx, dy, edge=cv2.BORDER_REPLICATE):
        return cv2.warpAffine(m, np.float32([[1, 0, dx], [0, 1, dy]]), (m.shape[1], m.shape[0]), borderMode=edge)

    def shadow(self, s, m, dx, dy, soft, k):
        f = 1 - k * blur(self.shift(m, dx, dy), soft)
        self.rgb[s] *= f[..., None] ** np.array([0.85, 1.0, 1.05], np.float32)

    def paint(self, s, m, bgr, grain=1.0, tone=None):
        gy, gx = self.rng.integers(0, 400, 2)
        g = np.roll(self.grain, (gy, gx), (0, 1))[s]
        px = np.array(bgr, np.float32) * (1 + grain * g)[..., None]
        if tone is not None:
            px = px * tone[..., None]
        self.rgb[s] = self.rgb[s] * (1 - m[..., None]) + px * m[..., None]
        self.a[s] += m - self.a[s] * m

    def piece(self, polys, bgr, shadow=(4, 7, 9, 0.5), rim=0.3, w=1.6, low=0.16, thick=0, grain=1.0, tone=None, clip=None):
        """one sheet of paper: its shadow, its cut thickness if any, its face, then its light and dark edges"""
        s, m = self.mask(polys)
        if clip is not None:
            m = m * clip[s]
        if shadow:
            self.shadow(s, m, *shadow)
        if thick:
            under = np.maximum(self.shift(m, 0, thick), self.shift(m, 0, thick / 2))
            self.paint(s, under, np.array(bgr) * 0.6, grain)
        self.paint(s, m, bgr, grain, None if tone is None else tone[s])
        hi = np.clip(m - self.shift(m, w, w), 0, 1)
        lo = np.clip(m - self.shift(m, -w, -w), 0, 1)
        self.rgb[s] *= (1 + rim * hi - low * lo)[..., None]
        return s, m

    def picture(self, img, x, y, height, shadow=(6, 5, 9, 0.45)):
        """an existing cut-out, its foot centred on (x, y)"""
        ys, xs = np.nonzero(img[..., 3] > 40)
        c = img[ys.min() : ys.max() + 1, xs.min() : xs.max() + 1].astype(np.float32)
        c[..., :3] *= c[..., 3:] / 255
        k = height / c.shape[0]
        c = cv2.resize(c, None, fx=k, fy=k, interpolation=cv2.INTER_AREA)
        h, w = c.shape[:2]
        pad = 40
        c = cv2.copyMakeBorder(c, pad, pad, pad, pad, cv2.BORDER_CONSTANT)
        x0, y0 = int(x - w / 2) - pad, int(y - h) - pad
        cx0, cy0, cx1, cy1 = max(x0, 0), max(y0, 0), min(x0 + w + 2 * pad, self.w), min(y0 + h + 2 * pad, self.h)
        c = c[cy0 - y0 : cy1 - y0, cx0 - x0 : cx1 - x0]
        s, m = np.s_[cy0:cy1, cx0:cx1], c[..., 3] / 255
        self.shadow(s, m, *shadow)
        self.rgb[s] = self.rgb[s] * (1 - m[..., None]) + c[..., :3]
        self.a[s] += m - self.a[s] * m

    def save(self, path):
        # colours are stored multiplied by their alpha, so undo that for a cut-out
        o = np.clip(np.round(self.rgb / np.maximum(self.a, 1 / 255)[..., None]), 0, 255).astype(np.uint8)
        if self.a.min() < 1:
            o = np.dstack([o, np.round(self.a * 255).astype(np.uint8)])
        cv2.imwrite(path, o, [cv2.IMWRITE_PNG_COMPRESSION, 9])
