#!/usr/bin/env python3
"""Browns the painted flowers on the cottages, for the town in mourning (ui/map_mourning.gd; Michael, Dec 25).

Writes assets/art/mourning/wilted/<cottage>.png: only the flowers, wilted, on transparent, to draw over the cottage.
    python3 tools/art/wilted_flowers.py
"""
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter

ART = Path(__file__).resolve().parents[2] / "assets/art"
# Each cottage's flowers: left, top, right, bottom, as shares of its picture.
BOXES = {"agnes": (0.14, 0.72, 0.40, 0.84), "constance": (0.36, 0.77, 0.56, 0.93), "edda": (0.17, 0.73, 0.42, 0.84),
         "jory": (0.225, 0.73, 0.395, 0.83), "merrin": (0.17, 0.75, 0.42, 0.87)}

def main():
    out = ART / "mourning/wilted"
    out.mkdir(parents=True, exist_ok=True)
    for name, (l, t, r, b) in BOXES.items():
        rel = f"{name}-cottage-papercraft-v1.png"
        a = np.asarray(Image.open(ART / "cottages_poc" / rel).convert("RGBA")).astype(float)
        h, w = a.shape[:2]
        red, green, blue = a[..., 0], a[..., 1], a[..., 2]
        lum = a[..., :3] @ [0.3, 0.55, 0.15]
        box = np.zeros((h, w), bool)
        box[int(t * h):int(b * h), int(l * w):int(r * w)] = True
        leaf = box & (green > red * 0.88) & (green > blue * 1.22) & (lum < 140)
        if name == "jory":
            leaf &= green < red * 1.22   # not the green shutters
        # The petals are pale, like the walls, so take only those among the leaves.
        near = Image.fromarray(leaf.astype("uint8") * 255).filter(ImageFilter.MedianFilter(5))
        near = np.asarray(near.filter(ImageFilter.MaxFilter(45)).filter(ImageFilter.MinFilter(45))) > 0
        # The top flower stands clear of the leaves, in front of the window.
        cols = np.nonzero(leaf.any(0))[0]
        mid = np.zeros((h, w), bool)
        mid[:, int(np.percentile(cols, 28)):int(np.percentile(cols, 72))] = True
        above = np.asarray(Image.fromarray(near.astype("uint8") * 255).filter(ImageFilter.MaxFilter(61))) > 0
        near |= above & mid & box & ((blue > 130) | (lum > 150) & (blue > 70) & (green < 215))
        petal = (near & ~leaf & (lum > 150)) if name != "constance" else (box & (blue > green + 25) & (blue > 140))
        # Soft edges come from a small blur of the choice, so no hard rim shows.
        pick = Image.fromarray(((leaf | petal) & (a[..., 3] > 0)).astype("uint8") * 255).resize((w // 2, h // 2), Image.BOX).resize((w, h), Image.BILINEAR)
        lum = lum[..., None]
        brown = np.where(petal[..., None], lum * [0.70, 0.56, 0.42], lum * [1.10, 0.84, 0.52])
        img = np.dstack([brown.clip(0, 255), np.asarray(pick) * (a[..., 3] / 255.0)]).astype("uint8")
        Image.fromarray(img).resize((w // 2, h // 2), Image.LANCZOS).save(out / rel, optimize=True)
        print(name, int((np.asarray(pick) > 128).sum()))

if __name__ == "__main__":
    main()
