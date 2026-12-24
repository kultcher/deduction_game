"""Compares a render with the portrait and saves one colour correction for the model.

calibrate.py <work dir> <render.png> [check]   ("check" only prints; run prep.py again after saving)
"""

import sys, json, os, numpy as np, cv2

b = sys.argv[1]
a = cv2.imread(b + "/src.png", -1).astype(float)
r = cv2.resize(cv2.imread(sys.argv[2], -1), (1024, 1536), interpolation=cv2.INTER_AREA).astype(
    float
)
r = r if r.shape[2] == 4 else np.dstack([r, np.full(r.shape[:2], 255.0)])
l = np.load(b + "/lab.npy")
P = json.load(open(b + "/pieces.json"))
f = b + "/corr.json"
old = json.load(open(f))["all"] if os.path.exists(f) else [1, 1, 1]
K = []
for i, p in enumerate(P):
    m = (
        cv2.erode(
            ((l == i) & (a[..., 3] > 250) & (r[..., -1] > 250)).astype(np.uint8), np.ones((5, 5))
        )
        > 0
    )
    if m.sum() > 6000:
        K.append(np.median(a[m], 0)[2::-1] / np.median(r[m], 0)[2::-1])
k = np.median(K, 0)
0 if len(sys.argv) > 3 else json.dump({"all": list(k * np.array(old))}, open(f, "w"))
v = (a[..., 3] > 250) & (r[..., -1] > 250)
print("gain", k.round(3), "mean abs diff /255:", np.abs(a - r)[v][:, :3].mean().round(1))
