"""One-off (mock branch): Constance's half-shut and shut lids, made from her own layers
(Limner, Dec 6). For each eye, the lash line slides down to the bottom of the eye opening
(the hole in face_base) and the eyeshadow colour fills the opening above it.
    python3 tools/paper_puppet_constance_blink.py
Writes {left,right}_lid_{half,shut}.png next to the layers.
"""
import numpy as np
from PIL import Image
import cv2

D = "assets/art/paper_puppet_poc/constance/"
def load(n): return np.array(Image.open(D + n + ".png").convert("RGBA"))
face = load("face_base")

def lid_frames(lid_name, eye_name):
    lid = load(lid_name)
    eye = load(eye_name)
    ys, xs = np.nonzero(eye[..., 3] > 8)
    x0, x1, y0, y1 = xs.min() - 8, xs.max() + 8, ys.min() - 8, ys.max() + 8
    # The opening: where the face is clear, inside the eye's box.
    hole = np.zeros(face.shape[:2], bool)
    hole[y0:y1, x0:x1] = face[y0:y1, x0:x1, 3] < 128
    hole = cv2.dilate(hole.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool)
    rgb = lid[..., :3].astype(float)
    lum = rgb @ [0.299, 0.587, 0.114]
    near = np.zeros(hole.shape, bool); near[y0 - 20:y1 + 4, x0 - 20:x1 + 20] = True
    lash = (lid[..., 3] > 40) & (lum < 120) & near
    shadow = (lid[..., 3] > 200) & (lum >= 120) & near & ~cv2.dilate(lash.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool)
    shade = np.median(lid[shadow][:, :3], axis=0) if shadow.any() else np.array([215, 150, 110])
    hx = np.nonzero(hole.any(axis=0))[0]
    lx = np.nonzero(lash.any(axis=0))[0]
    # How far the lash travels at each column: from its bottom edge to the opening's.
    shift = {}
    for x in hx:
        if lash[:, x].any():
            shift[x] = max(0, np.nonzero(hole[:, x])[0].max() - np.nonzero(lash[:, x])[0].max() + 1)
    sx = np.array(sorted(shift))
    for x in lx:
        if x not in shift and len(sx):   # the wing past the opening drops with the lid
            shift[x] = shift[sx[np.argmin(abs(sx - x))]]
    # Smoothed along the lid, so the closed lash is a curve, not a staircase.
    ks = sorted(shift)
    vals = np.array([shift[x] for x in ks], float)
    vals = np.convolve(np.pad(vals, 4, mode="edge"), np.ones(9) / 9, mode="valid")
    shift = dict(zip(ks, vals))
    out = {}
    for tag, f in (("half", 0.55), ("shut", 1.0)):
        a = lid.copy()
        # The lash and its soft edge come away.
        a[cv2.dilate(lash.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool) & (lum < 200)] = 0
        moved = np.zeros_like(lid)
        bottom = {}
        for x in lx:
            d = int(round(shift.get(x, 0) * f))
            col = np.nonzero(lash[:, x])[0]
            moved[col + d, x] = lid[col, x]
            bottom[x] = col.max() + d
        # The lid itself: the opening above the moved lash, in eyeshadow.
        cover = np.zeros(hole.shape, bool)
        for x in lx:   # where the lash was, down to where it is now: lid (over the eye only)
            if not hole[:, x].any():
                continue
            col = np.nonzero(lash[:, x])[0]
            cover[col.min() - 2:bottom[x] + 1, x] = True   # from just above, where its soft edge was
        for x in hx:
            b = bottom.get(x, None)
            if b is None:
                if f < 1.0:
                    continue
                b = 10 ** 6
            cover[:b + 1, x] |= hole[:b + 1, x]
        a[cover & ~(moved[..., 3] > 0)] = [*shade.astype(np.uint8), 255]
        m = moved[..., 3:4].astype(float) / 255
        a[..., :3] = (a[..., :3] * (1 - m) + moved[..., :3] * m).astype(np.uint8)
        a[..., 3] = np.maximum(a[..., 3], moved[..., 3])
        out[tag] = a
        Image.fromarray(a).save(D + "%s_%s.png" % (lid_name, tag), optimize=True)
    print(lid_name, "shade", shade, "max travel", max(shift.values()) if shift else 0)

lid_frames("left_lid", "left_eye")
lid_frames("right_lid", "right_eye")
