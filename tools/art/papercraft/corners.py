"""Finish an eye for glancing: corners.py <puppet dir> <character>

A portrait that looks aside hides the eye's inner corner behind the iris, so the opening was traced round the
iris and ends in a wall. When the iris slides in, that left a square block of flat white, with a seam where the
drawn shading began and a glint sticking out of the iris (playtest 79944: "Nisha's eye looks a bit off when it
moves toward the center"). This paints what the iris uncovers, on the layers under it:

  - the eye: one even white with the lid's shadow along its top, and skin closing the corner to a point;
  - the iris: no traced lid line or stray glint, and a round glint inside its edge.

At rest the iris covers the corner, so the portrait looks as it was drawn. Run it once, on the layers pack.py wrote.
"""

import json, sys
import cv2, numpy as np
from scipy import ndimage as nd

SS = 6
# In canvas px. tip: the corner's point; top and low: where the lids leave the old opening; lid: the lash's lower edge
# (left to right); glint: its centre and radii, inside the iris at rest; skin: a colour line for the lower lid's edge.
# tilt: the iris's lean, as in the character's outline. An eye with no tip keeps its opening (a far eye, seen side on).
EYES = {
    "nisha": [dict(eye="right_eye", iris="right_iris", tip=(389.0, 284.5), top=(402, 269.5), low=(414, 296.6),
                   lid=[(376, 269), (397, 271), (410, 272), (430, 275), (455, 281)], glint=(401.6, 277.0, 1.5, 1.6)),
              dict(eye="left_eye", iris="left_iris",
                   lid=[(322, 268), (335, 271), (345, 275), (354, 276)], glint=(331.6, 274.5, 1.0, 1.2))],
    "jory": [dict(eye="left_eye", iris="left_iris", tip=(610, 313), top=(596, 295.5), low=(588, 330),
                  lid=[(535, 311), (555, 302), (570, 297), (585, 294), (600, 295), (610, 296)], glint=(589.6, 304.0, 1.9, 1.9))],
    "agnes": [dict(eye="left_eye", iris="left_iris", tip=(692, 302.5), top=(679, 288), low=(672, 316.0),
                   lid=[(616, 308), (628, 306), (644, 300), (661, 292), (674, 287.6), (695, 287.6)], glint=(677.4, 296.0, 1.4, 1.5))],
    "kiran": [dict(eye="left_eye", iris="left_iris", tip=(675, 275), top=(666, 257), low=(656, 283.6),
                   lid=[(606, 258.6), (616, 260), (626, 258), (641, 255.4), (655, 255), (666, 256.4), (674, 260)], glint=(665.9, 263.5, 1.1, 1.4))],
    "odette": [dict(eye="left_eye", iris="left_iris", tip=(614.8, 404), top=(603, 384.0), low=(594, 412.6), tilt=6,
                    lid=[(555, 385), (568, 383), (582, 383), (601, 386.4), (611, 391.4), (616, 394.6)], glint=(601.8, 394.0, 1.4, 1.4))],
}


def spline(p0, c, p1, n=40):
    t = np.linspace(0, 1, n)[:, None]
    return (1 - t) ** 2 * np.array(p0, float) + 2 * t * (1 - t) * np.array(c, float) + t * t * np.array(p1, float)


def cover(poly, x, y, w, h):
    """How much of each pixel of a layer's box a polygon in canvas px covers, 0..1."""
    m = np.zeros((h * SS, w * SS), np.uint8)
    cv2.fillPoly(m, [np.round((np.array(poly) - (x, y)) * SS).astype(np.int32)], 255)
    return cv2.resize(m, (w, h), interpolation=cv2.INTER_AREA).astype(float) / 255


def finish(folder, k):
    L = {l["name"]: l for l in json.load(open(folder + "/manifest.json"))["layers"]}
    read = lambda n: cv2.imread(f"{folder}/{n}.png", -1).astype(float)
    eye, iris, face = read(k["eye"]), read(k["iris"]), read("face_base")
    e, i, f = L[k["eye"]], L[k["iris"]], L["face_base"]
    tip = k.get("tip")
    side = 1 if tip and k["low"][0] > k["tip"][0] else -1   # which way the eye opens from its corner
    rng = np.random.default_rng(1)

    # the white: its own commonest colour, a little paper grain, the lid's shadow along the top
    X, Y = np.meshgrid(np.arange(e["w"]) + e["x"] + 0.5, np.arange(e["h"]) + e["y"] + 0.5)
    solid = eye[..., 3] > 250
    white = np.median(eye[solid][:, :3], 0)
    grain = nd.gaussian_filter(rng.normal(size=X.shape), 0.8)
    lid = np.interp(X, *np.array(k["lid"], float).T)
    shade = 0.30 * np.exp(-np.clip(Y - lid, 0, None) / 4.0)
    corner = 0.16 * np.exp(-np.hypot(X - tip[0], Y - tip[1]) / 5.0) if tip else 0 * X
    line = (eye[..., :3].sum(-1) < white.sum() * 0.72) & (Y > lid + 6)   # the lower lid's own drawn edge stays
    new = white * (1 + 0.012 * grain / grain.std())[..., None]
    new = new * (1 - (shade + corner)[..., None] * np.array([1.0, 0.82, 0.55]))   # BGR: shadow goes warm

    new = np.where(line[..., None], eye[..., :3], new)

    # skin over the old wall, closing to a point: the face beside the wall, mirrored across it
    if tip:
        t, top, low = k["tip"], k["top"], k["low"]
        up = spline(top, (t[0] + side * 4.0, top[1] + 4.0), t)
        dn = spline(t, (t[0] + side * 5.0, low[1] - 1.5), low)
        skin_at = 1 - cover(np.concatenate([up, dn, [(low[0] + side * 80, low[1] + 30), (low[0] + side * 80, top[1] - 30), (top[0], top[1] - 30)]]), e["x"], e["y"], e["w"], e["h"])
        skin_at *= np.clip(((low[0] - X) * side + 1.0), 0, 1)
        fx = np.clip(np.round(2 * (t[0] - side * 1.5) - X - f["x"]).astype(int), 0, f["w"] - 1)
        fy = np.clip(np.round(np.clip(Y, top[1] + 1, low[1] - 4) - f["y"]).astype(int), 0, f["h"] - 1)
        skin = face[fy, fx][..., :3]
        ok = face[fy, fx][..., 3] > 250
        base = np.median(skin[ok & (skin_at > 0.5)], 0)
        skin = np.where((ok & (np.abs(skin - base).sum(-1) < 60))[..., None], skin, base)
        edge = nd.gaussian_filter(skin_at, 0.9) * nd.gaussian_filter(1 - skin_at, 0.9) * 4   # a fine line where the lids meet the white
        new = new * (1 - skin_at[..., None]) + skin * skin_at[..., None]
        new = new * (1 - 0.42 * np.clip(edge, 0, 1)[..., None] * np.clip((abs(low[0] - t[0]) - np.abs(X - t[0])) / 10.0, 0, 1)[..., None])
    eye[..., :3] = new
    cv2.imwrite(f"{folder}/{k['eye']}.png", np.clip(np.round(eye), 0, 255).astype(np.uint8))

    # the iris: its own paint, in a clean oval; repainted only round the old glint, at the edge and under the lid
    h, w = iris.shape[:2]
    X, Y = np.meshgrid(np.arange(w) + 0.5, np.arange(h) + 0.5)
    a = iris[..., 3]
    ys, xs = np.nonzero(a > 127)
    cx, cy, rx, ry = (xs.min() + xs.max() + 1) / 2, (ys.min() + ys.max() + 1) / 2, (xs.max() - xs.min() + 1) / 2, (ys.max() - ys.min() + 1) / 2
    th = np.linspace(0, 2 * np.pi, 60)
    tl = np.radians(k.get("tilt", 0))
    if tl:   # the box round a leaning oval is a little wider than the oval
        rx = np.sqrt(max(rx**2 - (ry * np.sin(tl)) ** 2, 1)) / np.cos(tl)
    U, V = (X - cx) * np.cos(tl) + (Y - cy) * np.sin(tl), (Y - cy) * np.cos(tl) - (X - cx) * np.sin(tl)
    r = np.hypot(U / rx, V / ry)
    tone = iris[int(cy + ry * 0.45) - 2:int(cy + ry * 0.45) + 3, int(cx) - 3:int(cx) + 4, :3].reshape(-1, 3)
    tone = np.median(tone, 0)
    pupil = np.clip((0.50 - r) / 0.22, 0, 1)
    g = tone * (1 + 0.03 * nd.gaussian_filter(rng.normal(size=r.shape), 0.8) / 0.35)[..., None]
    g *= (1 - 0.72 * pupil)[..., None]
    g *= (1 - 0.45 * np.clip((r - 0.80) / 0.20, 0, 1))[..., None]
    lash = np.interp(X + i["x"], *np.array(k["lid"], float).T) - i["y"]
    g *= (1 - 0.62 * np.exp(-np.clip(Y - lash, 0, None) / 3.0))[..., None]
    own = iris[..., :3]
    pale = own.sum(-1) > tone.sum() * 1.35
    redo = (nd.binary_dilation(pale & (a > 60), iterations=2) | (Y < lash + 1.0) | (a < 250)).astype(float)
    redo = np.maximum(redo, nd.gaussian_filter(redo, 1.0))
    redo[a < 250] = 1
    g = own * (1 - redo)[..., None] + g * redo[..., None]
    gx, gy, grx, gry = k["glint"]
    gl = cover(np.stack([gx + grx * np.cos(th), gy + gry * np.sin(th)], 1), i["x"], i["y"], w, h)[..., None]
    g = g * (1 - gl) + np.array([226, 240, 250.0]) * gl
    ou, ov = rx * np.cos(th), ry * np.sin(th)
    oval = cover(np.stack([i["x"] + cx + ou * np.cos(tl) - ov * np.sin(tl), i["y"] + cy + ou * np.sin(tl) + ov * np.cos(tl)], 1), i["x"], i["y"], w, h)
    cv2.imwrite(f"{folder}/{k['iris']}.png", np.clip(np.round(np.dstack([g, oval * 255])), 0, 255).astype(np.uint8))


if __name__ == "__main__":
    for one in EYES[sys.argv[2]]:
        finish(sys.argv[1], one)
