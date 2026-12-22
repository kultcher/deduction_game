"""Agnes's puppet layers, made ready for her rig (Limner, Dec 22).

Michael directed Nano Banana 3 layer by layer. The pieces already sit exactly on her portrait, so
this only names them for the rig, splits what has to move apart, and paints what motion uncovers:
    python3 -I tools/art/puppet_agnes_prep.py <layers folder> assets/art/puppets/agnes
Writes the rig's PNGs (1024x1536), her half-shut and shut lids, and stand-in talking mouths made
from her own lips (mouth_1..3) until she has a mouth set. Needs numpy and Pillow.
"""
import os
import sys

import numpy as np
from PIL import Image, ImageFilter

SRC, OUT = sys.argv[1], sys.argv[2]
SIZE = (1024, 1536)
os.makedirs(OUT, exist_ok=True)
Y, X = np.mgrid[0:SIZE[1], 0:SIZE[0]]


def load(name):
    im = Image.open(os.path.join(SRC, "agnes_%s.png" % name)).convert("RGBA")
    a = np.array(im.convert("RGBa").resize(SIZE, Image.LANCZOS).convert("RGBA"))
    a[a[..., 3] < 16] = 0
    return a


def grow(mask, r):
    return np.array(Image.fromarray(mask.astype(np.uint8) * 255).filter(ImageFilter.MaxFilter(2 * r + 1))) > 0


def soft(mask, r):
    return np.array(Image.fromarray(mask.astype(np.uint8) * 255).filter(ImageFilter.GaussianBlur(r))) / 255.0


def cut(a, keep):
    """The part of a layer under a mask (True/False, or 0..1 for a soft edge)."""
    b = a.copy()
    b[..., 3] = (b[..., 3] * np.asarray(keep, float)).round()
    b[b[..., 3] == 0] = 0
    return b


def bleed(a, where, steps):
    """Paints the layer outward from its own solid edge into `where`, a pixel a step."""
    ys, xs = np.nonzero(where)
    box = (slice(max(0, ys.min() - 3), ys.max() + 4), slice(max(0, xs.min() - 3), xs.max() + 4))
    full, a, where = a.copy(), a[box], where[box]
    rgb, solid = a[..., :3].astype(float), a[..., 3] > 200
    rgb[~solid] = 0
    for _ in range(steps):
        n, c = np.zeros(solid.shape), np.zeros(rgb.shape)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0), (1, 1), (1, -1), (-1, 1), (-1, -1)):
            s = np.roll(solid, (dy, dx), (0, 1))
            n += s
            c += np.roll(rgb, (dy, dx), (0, 1)) * s[..., None]
        new = ~solid & where & (n > 0)
        rgb[new] = c[new] / n[new][:, None]
        solid |= new
    b = a.copy()
    fill = solid & (a[..., 3] <= 200)
    b[fill, :3] = rgb[fill]
    b[fill, 3] = 255
    full[box] = b
    return full


def over(low, high):
    return np.array(Image.alpha_composite(Image.fromarray(low), Image.fromarray(high)))


def save(name, a):
    Image.fromarray(a).save(os.path.join(OUT, name + ".png"), optimize=True)


# --- the head: the plain head (no smile, no lid folds) has a white ground; the detailed one has
# the same outline cut out, so its alpha and edge pixels are used.
plain, detailed = load("head"), load("head2")
rim = grow(detailed[..., 3] < 250, 3)
head = detailed.copy()
head[~rim, :3] = plain[~rim, :3]
neck = load("neck")
# The jaw belongs to the head and the throat to the body: the neck layer's top edge is the jaw line.
throat = neck[..., 3] > 128
below = np.maximum.accumulate(throat, axis=0)       # everything under the jaw line, column by column
below |= (Y > 560)
below &= (Y > 400)
below = np.roll(below, 5, axis=0)       # the jaw's own dark rim stays with the head
face = cut(head, 1.0 - soft(below, 0.6))
# the dimple by her smile is only on the detailed head
dimple = np.exp(-(((X - 612) / 16.0) ** 2 + ((Y - 425) / 34.0) ** 2) ** 2)[..., None]
face[..., :3] = (face[..., :3] * (1 - dimple) + detailed[..., :3] * dimple).round()
curl_art = load("hair_lock")
face = bleed(face, (curl_art[..., 3] > 0) & (X > 740) & (Y > 180) & (Y < 290), 8)   # under the curl at her temple
save("face_base", face)

# The throat goes up behind the jaw, so a nod opens no gap.
torso, shawl = load("torso"), load("shawl")
full_neck = bleed(neck, (face[..., 3] > 0) & (Y > 380) & (X > 464) & (X < 658), 40)
torso = bleed(torso, (Y > 640) & (Y < 850) & (X > 325) & (X < 480), 14)      # the blouse goes in under the neck
save("neck", full_neck)


def cream(a):
    """The blouse came back a cooler white in some layers than others: match her portrait's."""
    lum = a[..., :3] @ [0.299, 0.587, 0.114]
    sat = a[..., 0].astype(float) - a[..., 2]
    cloth = (a[..., 3] > 0) & (lum > 120) & (sat < 95)
    lit = cloth & (lum > 190)
    gain = CREAM / np.median(a[lit][:, :3], 0)
    b = a.astype(float)
    b[..., :3] = np.where((soft(cloth, 2) * (a[..., 3] > 0))[..., None] > 0,
                          b[..., :3] * (1 + (gain - 1) * soft(cloth, 2)[..., None]), b[..., :3])
    return np.clip(b.round(), 0, 255).astype(np.uint8)


CREAM = np.array([234, 205, 171.0])   # the blouse in the light, in her portrait
# The bun hangs in front of the shawl and behind the neck, so the neck's bare column is drawn again
# in front of the bun.
column = (shawl[..., 3] < 8) & (torso[..., 3] < 8) & (Y < 600)
save("neck_front", cut(full_neck, column))
save("shirt", cream(torso))
save("shawl", shawl)
save("left_arm", cream(load("arm1")))
save("right_arm", cream(load("arm2")))
necklace = load("necklace")
save("necklace", necklace)
# In the portrait the pendant lies on the shawl; its chain runs beneath.
save("pendant", cut(necklace, Y > 866))

# --- hair
lock, front, back, bun = load("hair_lock"), load("hair_front"), load("hair_back"), load("hair_braid")
save("curl", lock)
front = cut(front, ~grow(lock[..., 3] > 8, 2) | (X < 735))   # the curl is its own piece
save("hair_front", cut(front, (Y < 396) | (X > 420)))         # and so is the bun's pale strand
save("hair_back", back)
bun = bleed(bun, (X > 226) & (X < 400) & (Y > 345) & (Y < 400), 16)      # up under the crown
save("bun", bleed(bun, (X > 440) & (X < 500) & (Y > 400) & (Y < 570), 24))   # and behind the neck
save("left_earring", load("earring"))

# --- the face
MID = 700      # between the eyes


def pair(name, a):
    halves = cut(a, X < MID), cut(a, X >= MID)
    save("left_" + name, halves[0])
    save("right_" + name, halves[1])
    return halves


whites = load("schlera")
whites = bleed(whites, (face[..., 3] > 0) & ((X < 740) | (face[..., 3] > 250)), 6)        # a little past the opening, behind the face
pair("eye", whites)
# Rounder irises (Michael, Dec 22: the first, narrow ones looked reptilian). They came on white with
# ragged edges, so each is cut again as a clean oval of the same size.
iris = load("iris_round")
ink = iris[..., :3].min(-1) < 170
iris[..., 3] = np.where(grow(~ink, 2), 0, 255)          # sure of the colour only well inside
iris = bleed(iris, grow(ink, 4), 8)
oval = np.zeros(ink.shape)
for on in (X < MID, X >= MID):
    ys, xs = np.nonzero(ink & on)
    (x0, x1), (y0, y1) = np.percentile(xs, (0.5, 99.5)), np.percentile(ys, (0.5, 99.5))
    rx, ry = (x1 - x0 + 1) / 2, (y1 - y0 + 1) / 2
    far = np.hypot((X - (x0 + x1) / 2) / rx, (Y - (y0 + y1) / 2) / ry)
    oval += np.clip((1 - far) * min(rx, ry) + 0.5, 0, 1) * on
iris = cut(iris, oval)
iris[:, MID:] = np.roll(iris[:, MID:], -4, axis=1)     # the far one stays inside her face's outline
pair("iris", iris)
pair("brow", load("eyebrows"))
nose = load("nose")       # its left edge fades into the cheek: the plain head has the same outline
save("nose", cut(nose, np.clip(soft(~grow(nose[..., 3] < 200, 6), 4) * 1.6, 0, 1)))
mouth = load("mouth")
fold = (X < 660) & (Y < 455) & ~((X > 652) & (Y > 420))
save("face_detail", cut(mouth, fold))
lips = cut(mouth, ~fold)
save("mouth_0", lips)

# The lids and the stand-in mouths are warped at four times the size, so their edges stay smooth.
UP = 4
BOX = (560, 230, 820, 500)


def big(a, resample=Image.BICUBIC):
    im = Image.fromarray(a).crop(BOX)
    im = im.convert("RGBa").resize((im.width * UP, im.height * UP), resample).convert("RGBA")
    return np.array(im)


def small(a):
    im = Image.fromarray(a).convert("RGBa")
    im = im.resize((im.width // UP, im.height // UP), Image.BOX).convert("RGBA")
    out = Image.new("RGBA", SIZE, (0, 0, 0, 0))
    out.paste(im, BOX[:2])
    b = np.array(out)
    b[b[..., 3] == 0] = 0
    return b


def smooth_line(xs, ys, order):
    """A soft curve through the points, so a paper edge isn't a staircase."""
    u = (xs - xs.mean()) / max(1.0, np.ptp(xs) / 2)
    return np.polyval(np.polyfit(u, ys, order), u)


def biggest(mask):
    """The largest connected piece of a mask (found on a quarter-size copy, for speed)."""
    whole, mask = mask, mask[::4, ::4]
    left, best = mask.copy(), np.zeros_like(mask)
    while left.any():
        y, x = np.argwhere(left)[0]
        piece = np.zeros_like(mask)
        piece[y, x] = True
        while True:
            wider = grow(piece, 1) & left
            if wider.sum() == piece.sum():
                break
            piece = wider
        if piece.sum() > best.sum():
            best = piece
        left &= ~piece
    return grow(np.repeat(np.repeat(best, 4, 0), 4, 1)[:whole.shape[0], :whole.shape[1]], 4) & whole


bface, bwhite, blids, blips = big(face), big(whites), big(load("eyelids")), big(lips)
BY, BX = np.mgrid[0:bface.shape[0], 0:bface.shape[1]]
opening_all = (big(load("schlera"))[..., 3] > 100)
grain = np.roll(bface[..., :3].astype(float), -80 * UP, 0) - np.median(bface[..., :3][bface[..., 3] > 250], 0)

# --- lids: the lash line slides down to the bottom of the opening, and lid skin covers the eye
for side, on in (("left", BX < (MID - BOX[0]) * UP), ("right", BX >= (MID - BOX[0]) * UP)):
    save(side + "_lid", cut(load("eyelids"), X < MID if side == "left" else X >= MID))
    lid, opening = cut(blids, on), opening_all & on
    lum = lid[..., :3] @ [0.299, 0.587, 0.114]
    lash = biggest((lid[..., 3] > 60) & (lum < 85))
    piece = grow(lash, 4) & (lid[..., 3] > 0) & (lum < 150)
    cols = np.nonzero(piece.any(0))[0]
    foot = np.array([np.nonzero(piece[:, x])[0].max() for x in cols], float)
    has = np.array([opening[:, x].any() for x in cols])
    floor = np.array([np.nonzero(opening[:, x])[0].max() if h else 0 for x, h in zip(cols, has)], float)
    fall = np.interp(cols, cols[has], np.clip(floor - foot, 0, None)[has])
    fall = np.clip(smooth_line(cols, fall, 3), 0, None)
    near = grow(opening, 40) & on & (bface[..., 3] > 250) & (BY < np.nonzero(opening)[0].mean())
    skin = np.median(bface[near][:, :3], 0)
    for tag, part in (("half", 0.5), ("shut", 1.0)):
        rest = lid.copy()
        rest[grow(piece, 10) & (lum < 150)] = 0
        moved, cover = np.zeros_like(lid), np.zeros(opening.shape, bool)
        for x, d in zip(cols, (fall * part).round().astype(int)):
            col = np.nonzero(piece[:, x])[0]
            moved[col + d, x] = lid[col, x]
            cover[col.min():col.max() + d - 2, x] = True
        wide = grow(opening, 5)
        if part == 1.0:
            cover |= wide
        else:      # above the moved lash line, carried on to the corner of the eye
            edge = np.interp(np.arange(cover.shape[1]), cols, foot + fall * part)
            cover |= wide & (BY < edge[None, :])
        shade = np.zeros_like(lid)
        shade[..., :3] = np.clip(skin * 0.97 + np.clip(grain, -8, 8), 0, 255)
        shade[..., 3] = cover * 255
        if side == "right":   # her far eye meets the outline of her face: nothing past it
            shade[..., 3] = np.where(np.maximum(bface[..., 3], bwhite[..., 3]) > 100, shade[..., 3], 0)
        shade[shade[..., 3] == 0] = 0
        save("%s_lid_%s" % (side, tag), small(over(over(shade, rest), moved)))

# --- stand-in talking mouths: the lower lip drops from the line between the lips
lum = blips[..., :3] @ [0.299, 0.587, 0.114]
cols = np.nonzero((blips[..., 3] > 128).any(0))[0]
line = []
for x in cols:
    ys = np.nonzero(blips[:, x, 3] > 128)[0]
    line.append(ys[np.argmin(lum[ys, x])])
line = smooth_line(cols, np.array(line, float), 5)
u = np.linspace(0, 1, len(cols))
shape = np.sin(np.pi * np.clip((u - 0.06) / 0.94, 0, 1) ** 1.25)      # shut at both corners
for k, gap in ((1, 5), (2, 9), (3, 14)):
    out = np.zeros_like(blips)
    for x, m, d in zip(cols, line.round().astype(int), (shape * gap * UP).round().astype(int)):
        out[:m, x] = blips[:m, x]
        out[m:m + d, x] = [62, 22, 18, 255]
        out[m + d:, x] = blips[m:blips.shape[0] - d, x]
    save("mouth_%d" % k, small(out))
print("wrote", len([f for f in os.listdir(OUT) if f.endswith(".png")]), "pieces to", OUT)
