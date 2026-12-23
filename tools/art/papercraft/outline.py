"""Turns the traced outline text (see characters/) into point lists.

One piece per line, back to front:  name|colour|thickness|group|outline[|hole|hole...]
Outline points are image pixels, "x,y x,y ...", joined by a smooth curve.
  "x,y!"             a sharp corner
  "R12:x,y x,y"      a straight-sided shape with corners rounded by 12 px
  "Ox,y,rx,ry,deg"   an ellipse
"""

import math


def cr(p, cor):
    n = len(p)
    out = []
    for i in range(n):
        a, b = p[i], p[(i + 1) % n]
        pr = p[i - 1] if not cor[i] else None
        nx = p[(i + 2) % n] if not cor[(i + 1) % n] else None
        L = math.dist(a, b) or 1

        def tan(q0, q1, q2):
            d0 = math.dist(q0, q1) or 1
            d1 = math.dist(q1, q2) or 1
            t = [
                ((q1[k] - q0[k]) / d0 * d1 + (q2[k] - q1[k]) / d1 * d0) / (d0 + d1) for k in (0, 1)
            ]
            return t

        ta = tan(pr, a, b) if pr else None
        tb = tan(a, b, nx) if nx else None
        ch = [(b[k] - a[k]) / L for k in (0, 1)]
        if not ta:
            ta = [2 * ch[k] - tb[k] for k in (0, 1)] if tb else ch
        if not tb:
            tb = [2 * ch[k] - ta[k] for k in (0, 1)] if pr else ch
        m = max(2, int(L / 2.5)) if (pr or nx) else 1
        for j in range(m):
            t = j / m
            h = (
                2 * t**3 - 3 * t * t + 1,
                t**3 - 2 * t * t + t,
                -2 * t**3 + 3 * t * t,
                t**3 - t * t,
            )
            out.append(
                tuple(
                    h[0] * a[k] + h[1] * L * ta[k] + h[2] * b[k] + h[3] * L * tb[k] for k in (0, 1)
                )
            )
    return out


def path(s):
    if s[0] == "O":
        x, y, a, b, r = map(float, s[1:].split(","))
        r = math.radians(r)
        return [
            (
                x + a * math.cos(t) * math.cos(r) - b * math.sin(t) * math.sin(r),
                y + a * math.cos(t) * math.sin(r) + b * math.sin(t) * math.cos(r),
            )
            for t in [i * math.tau / 48 for i in range(48)]
        ]
    if s[0] == "R":
        r, q = s[1:].split(":")
        r = float(r)
        p = [tuple(map(float, a.split(","))) for a in q.split()]
        out = []
        for i, b in enumerate(p):
            a, c = p[i - 1], p[(i + 1) % len(p)]
            da, dc = math.dist(a, b), math.dist(b, c)
            t = min(r, da * 0.45, dc * 0.45)
            u = [b[k] + (a[k] - b[k]) / da * t for k in (0, 1)]
            v = [b[k] + (c[k] - b[k]) / dc * t for k in (0, 1)]
            out += [
                tuple((1 - w) ** 2 * u[k] + 2 * w * (1 - w) * b[k] + w * w * v[k] for k in (0, 1))
                for w in [j / 6 for j in range(7)]
            ]
        return out
    q = s.split()
    return cr(
        [tuple(map(float, a.rstrip("!").split(","))) for a in q], [a.endswith("!") for a in q]
    )


def load(text):
    P = []
    for l in text.strip().splitlines():
        f = l.split("|")
        P.append(
            dict(name=f[0], col=f[1], h=float(f[2]), group=f[3], paths=[path(s) for s in f[4:]])
        )
    return P


def character(name):
    """The character's module, e.g. character("edda")."""
    import importlib, os, sys

    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    return importlib.import_module("characters." + name)
