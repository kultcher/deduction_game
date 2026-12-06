"""One-off (mock branch): copies Michael's Constance layers (Krita export, Dec 6) from
assets/art/animation_test/constance_layers/ to assets/art/paper_puppet_poc/constance/ with
snake_case names, and erases two stray specks in FrontHairRight1.
    python3 tools/paper_puppet_constance_prep.py
"""
import os, re
import numpy as np
from PIL import Image
import cv2

SRC = "assets/art/animation_test/constance_layers/"
DST = "assets/art/paper_puppet_poc/constance/"
os.makedirs(DST, exist_ok=True)

def snake(name):
    name = name.replace(" ", "")
    return re.sub(r"(?<!^)(?=[A-Z0-9])", "_", name).lower().replace("_1", "1").replace("_2", "2")

for f in sorted(os.listdir(SRC)):
    stem, ext = os.path.splitext(f)
    if ext.upper() != ".PNG":
        continue
    a = np.array(Image.open(SRC + f).convert("RGBA"))
    if stem == "FrontHairRight1":
        n, lab, st, _ = cv2.connectedComponentsWithStats((a[..., 3] > 0).astype(np.uint8), 8)
        for i in range(1, n):
            if st[i][4] < 200:
                a[lab == i] = 0
    out = DST + snake(stem) + ".png"
    Image.fromarray(a).save(out, optimize=True)
    print(f, "->", out)
