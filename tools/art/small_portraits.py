"""The small portraits, cut from the papercraft portraits (Limner, Dec 6; Michael: "bring the
smaller NPC head-level portraits and standees up to date with the current style"). Reads
assets/art/portraits_paper/<id>.webp (1024x1536) and writes assets/art/portraits/<id>.png: the
head and shoulders, rounded off below (about 375x440). The same picture at full size, about 790x930, goes to
assets/art/portraits_large/<id>.webp for the death scenes, where one fills most of the screen (Michael, Dec 24).
The map standees (assets/art/standees/) are Michael's, regenerated in the papercraft style on
Dec 6; this script leaves them alone.
    python3 tools/art/small_portraits.py
"""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

SRC = "assets/art/portraits_paper/"
PORTRAITS = "assets/art/portraits/"
LARGE = "assets/art/portraits_large/"
H_CROP, W_CROP = 930, 790     # canvas px of the portrait: the top of the hair to the upper chest
PORTRAIT_H = 440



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
    os.makedirs(LARGE, exist_ok=True)
    c.save(LARGE + n + ".webp", quality=92, method=6)
    k = PORTRAIT_H / c.height
    c = c.resize((round(c.width * k), PORTRAIT_H), Image.LANCZOS)
    c.save(PORTRAITS + n + ".png", optimize=True)


if __name__ == "__main__":
    for n in sorted(f[:-5] for f in os.listdir(SRC) if f.endswith(".webp")):
        portrait(n)
        print(n)
