"""The small portraits and the map standees, cut from the papercraft portraits (Limner, Dec 6;
Michael: "bring the smaller NPC head-level portraits and standees up to date with the current
style"). Reads assets/art/portraits_paper/<id>.webp (1024x1536) and writes
  assets/art/portraits/<id>.png   head and shoulders, rounded off below (about 375x440);
  assets/art/standees/<id>.png    the same bust set in a base of the person's own colour, with a
                                  cream paper border (about 410x525).
    python3 tools/art/small_portraits.py
"""
import os, colorsys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import cv2

SRC = "assets/art/portraits_paper/"
PORTRAITS = "assets/art/portraits/"
STANDEES = "assets/art/standees/"
H_CROP, W_CROP = 930, 790     # canvas px of the portrait: the top of the hair to the upper chest
PORTRAIT_H = 440
STANDEE_SCALE = 0.5
CREAM = (241, 230, 207)
CREAM_EDGE = (196, 180, 152)
BORDER = 11
# Each person's colour in the game (sim/content.gd CAST_COLORS), as their roster ring has it.
CAST = {"agnes": (0.98, 0.62, 0.42), "bart": (0.55, 0.78, 0.98), "constance": (0.86, 0.60, 0.95),
	"dorian": (0.62, 0.92, 0.55), "edda": (0.98, 0.86, 0.40), "fenwick": (0.40, 0.90, 0.85),
	"greta": (0.98, 0.52, 0.68), "hollis": (0.75, 0.72, 0.98), "isolde": (0.95, 0.75, 0.55),
	"jory": (0.60, 0.98, 0.78), "kiran": (1.00, 0.74, 0.22), "lian": (0.80, 0.88, 0.42),
	"merrin": (1.00, 0.47, 0.40), "nisha": (0.38, 0.72, 1.00), "odette": (0.96, 0.45, 0.95)}


def bust(n):
    """The head and shoulders: the crop is centred on the head (the top band of the figure)."""
    im = Image.open(SRC + n + ".webp").convert("RGBA")
    a = np.asarray(im)[..., 3]
    ys, xs = np.nonzero(a > 40)
    top = ys.min()
    band = a[top:top + 340] > 40
    cols = np.nonzero(band.any(axis=0))[0]
    cx = int(np.average(cols, weights=band.sum(axis=0)[cols]))
    x0 = min(max(0, cx - W_CROP // 2), 1024 - W_CROP)
    y0 = max(0, top - 12)
    return im.crop((x0, y0, x0 + W_CROP, y0 + H_CROP))


def portrait(n):
    c = bust(n)
    w, h = c.size
    # A bust's rounded bottom: an ellipse wider than the crop, its lower half cut away.
    m = Image.new("L", c.size, 0)
    d = ImageDraw.Draw(m)
    d.rectangle((0, 0, w, h * 0.72), fill=255)
    d.ellipse((-w * 0.12, h * 0.36, w * 1.12, h * 1.06), fill=255)
    m = m.filter(ImageFilter.GaussianBlur(1.2))
    al = np.minimum(np.asarray(c)[..., 3], np.asarray(m)).astype(np.uint8)
    c.putalpha(Image.fromarray(al))
    ys, xs = np.nonzero(al > 8)
    c = c.crop((max(0, xs.min() - 3), max(0, ys.min() - 3), min(w, xs.max() + 4), min(h, ys.max() + 4)))
    k = PORTRAIT_H / c.height
    c = c.resize((round(c.width * k), PORTRAIT_H), Image.LANCZOS)
    c.save(PORTRAITS + n + ".png", optimize=True)


def cast_colour(n):
    h, s, v = colorsys.rgb_to_hsv(*CAST[n])
    return tuple(int(x * 255) for x in colorsys.hsv_to_rgb(h, min(1, s * 1.25), v * 0.74))


def standee(n):
    b = bust(n)
    b = b.resize((round(b.width * STANDEE_SCALE), round(b.height * STANDEE_SCALE)), Image.LANCZOS)
    w, h = b.size
    col = cast_colour(n)
    dark = tuple(int(x * 0.55) for x in col)
    rim = tuple(min(255, int(x * 1.18)) for x in col)
    pad = BORDER + 4
    ew, eh, band = w * 0.93, w * 0.17, w * 0.07      # the base: an oval top and a band below it
    W, H = w + 2 * pad, int(h + band + eh * 0.5 + 2 * pad)
    cx = W / 2
    top_y = pad + h - eh * 0.35                       # centre of the base's top oval
    canvas = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(canvas)
    top = (cx - ew / 2, top_y - eh / 2, cx + ew / 2, top_y + eh / 2)
    bot = (top[0], top[1] + band, top[2], top[3] + band)
    # The base's body, then its top face (the bust stands in it).
    d.ellipse(bot, fill=dark + (255,))
    d.rectangle((top[0], top_y, top[2], top_y + band), fill=dark + (255,))
    d.ellipse((bot[0] + 3, bot[1], bot[2] - 3, bot[3] - 3), fill=col + (255,))
    d.rectangle((top[0] + 3, top_y, top[2] - 3, top_y + band - 1), fill=col + (255,))
    d.ellipse(top, fill=dark + (255,))
    d.ellipse((top[0] + 4, top[1] + 3, top[2] - 4, top[3] - 3), fill=rim + (255,))
    # The bust, cut where it meets the front of the base's top.
    clip = Image.new("L", (W, H), 255)
    cd = ImageDraw.Draw(clip)
    cd.rectangle((0, top_y, W, H), fill=0)
    cd.ellipse((top[0] + 4, top[1] + 3, top[2] - 4, top[3] - 3), fill=255)
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    layer.alpha_composite(b, (pad, pad))
    la = np.minimum(np.asarray(layer)[..., 3], np.asarray(clip.filter(ImageFilter.GaussianBlur(0.8))))
    layer.putalpha(Image.fromarray(la.astype(np.uint8)))
    canvas.alpha_composite(layer)
    # The front lip of the base over the bust's foot.
    lip = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ld = ImageDraw.Draw(lip)
    ld.arc((top[0] + 4, top[1] + 3, top[2] - 4, top[3] - 3), 10, 170, fill=dark + (255,), width=3)
    canvas.alpha_composite(lip)
    # The paper border round the whole piece.
    a = (np.asarray(canvas)[..., 3] > 30).astype(np.uint8)
    k = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * BORDER + 1, 2 * BORDER + 1))
    outer = cv2.dilate(a, k)
    edge = outer - cv2.erode(outer, np.ones((3, 3), np.uint8))
    paper = np.zeros((H, W, 4), np.uint8)
    paper[outer > 0] = CREAM + (255,)
    paper[edge > 0] = CREAM_EDGE + (255,)
    out = Image.fromarray(paper)
    out = out.filter(ImageFilter.GaussianBlur(0.6))
    out.alpha_composite(canvas)
    al = np.asarray(out)[..., 3]
    ys, xs = np.nonzero(al > 8)
    out = out.crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
    out.save(STANDEES + n + ".png", optimize=True)

if __name__ == "__main__":
    for n in sorted(f[:-5] for f in os.listdir(SRC) if f.endswith(".webp")):
        portrait(n)
        standee(n)
        print(n)
