"""What the interior repairs share: masks, sampling, cut edges and shadows. Colours are BGR."""

import numpy as np, cv2


def line(p, q):
    s = (q[1] - p[1]) / (q[0] - p[0])
    return lambda x: p[1] + s * (x - p[0])


def blur(a, s):
    return cv2.GaussianBlur(a, (0, 0), s)


class Picture:
    """I is the picture as it was, and every sample comes from it; O is the repair, painted back to front."""

    def __init__(self, path):
        self.I = cv2.imread(path).astype(np.float32)
        self.O = self.I.copy()
        self.H, self.W = self.I.shape[:2]
        self.X, self.Y = np.meshgrid(np.arange(self.W, dtype=np.float32), np.arange(self.H, dtype=np.float32))
        self.gr = self.I / np.maximum(blur(self.I, 7), 1)

    def ras(self, *polys, soft=0):
        m = np.zeros((self.H * 4, self.W * 4), np.uint8)
        for p in polys:
            cv2.fillPoly(m, [np.round((np.array(p, float) + 0.5) * 64).astype(np.int32)], 255, lineType=cv2.LINE_AA, shift=4)
        m = cv2.resize(m, (self.W, self.H), interpolation=cv2.INTER_AREA).astype(np.float32) / 255
        return blur(m, soft) if soft else m

    def src(self, x, y, img=None):
        x, y = np.broadcast_to(x, self.X.shape), np.broadcast_to(y, self.X.shape)
        img = self.I if img is None else img
        return cv2.remap(img, x.astype(np.float32), y.astype(np.float32), cv2.INTER_CUBIC, borderMode=cv2.BORDER_REFLECT)

    def at(self, dx, dy):
        return self.src(self.X + dx, self.Y + dy)

    def lay(self, px, m):
        self.O = self.O * (1 - m[..., None]) + px * m[..., None]

    def shade(self, f, m=1.0):
        self.O = self.O * (1 - m + m * f)[..., None]

    def edge(self, p, q, bgr, w=1.4, a=0.8, m=1.0):
        """a thin bright cut edge"""
        p, q = np.array(p, float), np.array(q, float)
        n = np.array([-(q - p)[1], (q - p)[0]]) / np.hypot(*(q - p)) * w / 2
        self.lay(np.full_like(self.I, bgr), self.ras([p + n, q + n, q - n, p - n]) * a * m)

    def fall(self, m, dx, dy, s, k):
        """the soft shadow a piece throws: 1 - k at its foot"""
        return 1 - k * blur(cv2.warpAffine(m, np.float32([[1, 0, dx], [0, 1, dy]]), (self.W, self.H)), s)

    def flat(self, x0, y0, w, h):
        """the grain of a clean patch, mirrored to cover the picture"""
        c = self.gr[y0 : y0 + h, x0 : x0 + w].mean(2)
        c = np.block([[c, c[:, ::-1]], [c[::-1], c[::-1, ::-1]]])
        return np.tile(c, (self.H // (2 * h) + 1, self.W // (2 * w) + 1))[: self.H, : self.W, None]

    def tone(self, x0, y0, w, h):
        return np.median(self.I[y0 : y0 + h, x0 : x0 + w], (0, 1))

    def trace(self, p, q, x0, x1, deg=1, r=4, step=12):
        """fits the bright cut edge that runs near the line p-q"""
        f, g, xs, ys = line(p, q), self.I.mean(2), range(x0, x1, step), []
        for x in xs:
            y = int(round(f(x)))
            ys.append(y - r + int(g[y - r : y + r + 1, x - 3 : x + 4].mean(1).argmax()))
        return np.poly1d(np.polyfit(xs, ys, deg))

    def save(self, path):
        cv2.imwrite(path, np.clip(np.round(self.O), 0, 255).astype(np.uint8))


def fold(d, n):
    """0..n and back again, for grain that has to run further than its clean stretch"""
    return n - np.abs(d % (2 * n) - n)


def along(X, Y, yy, edges):
    """where to sample x so that a timber's edges, each x = e(y), stay on their lines when row Y is taken from row yy"""
    mx = edges[0](yy) + X - edges[0](Y)
    for a, b in zip(edges, edges[1:]):
        t = (X - a(Y)) / (b(Y) - a(Y))
        mx = np.where(t >= 0, a(yy) + np.minimum(t, 0.985) * (b(yy) - a(yy)), mx)
    return mx


def under(d, k=0.68, s=17):
    """the shadow below a beam, d pixels under it, as measured on the bakery's wall"""
    return 1 - k * np.exp(-((np.maximum(d, 0) / s) ** 1.15))
