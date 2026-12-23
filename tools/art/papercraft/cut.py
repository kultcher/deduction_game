"""Step 3: cut the portrait into layers and paint in what other pieces hide.  cut.py <character> <work dir>

Needs prep.py run first. Writes cutout/<layer>.png and cutout/layers.json, then restacks them and
prints how far the result is from the portrait. Everything
about one character (K.*) comes from characters/<character>.py.
"""

import sys, os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from outline import character

K, b = character(sys.argv[1]), sys.argv[2]
import json
import numpy as np, cv2
from scipy import ndimage as nd

P = json.load(open(b + "/pieces.json"))
src = cv2.imread(b + "/src.png", -1)
H, W = src.shape[:2]
rgb = src[..., :3].astype(np.float32)
al = src[..., 3]
n = len(P)


def ras(p):
    m = np.zeros((H, W), np.uint8)
    cv2.fillPoly(m, [np.round(np.array(q) * 16).astype(np.int32) for q in p["paths"]], 1, shift=4)
    return m


M = [ras(p) for p in P]
lab = np.full((H, W), -1)
for i, m in enumerate(M):
    lab[m > 0] = i
mk = np.zeros((H, W), np.int32)
for i in range(n):
    v = ((lab == i) & (al > 10)).astype(np.uint8)
    for k in (7, 5, 3):
        e = cv2.erode(v, cv2.getStructuringElement(2, (k, k)))
        if e.sum() > 0.3 * v.sum():
            break
    mk[e > 0] = i + 2
mk[al <= 10] = 1
cv2.watershed(cv2.GaussianBlur(src[..., :3], (0, 0), 0.7), mk)
lab2 = mk - 2
bad = lab2 < 0
idx = nd.distance_transform_edt(bad, return_distances=False, return_indices=True)
L = lab2[idx[0], idx[1]]
L[al <= 10] = -1
# dark paper thickness outside every traced outline belongs to the nearest traced piece
un = (lab == -1) & (al > 10)
ix = nd.distance_transform_edt(lab == -1, return_distances=False, return_indices=True)
L[un] = lab[ix[0], ix[1]][un]
# smooth ragged cut lines and absorb slivers by local vote (big pieces only)
big = [i for i, p in enumerate(P) if p["group"].startswith(K.SMOOTH)]
best = np.zeros((H, W), np.float32)
who = np.full((H, W), -1)
for i in big:
    q = cv2.GaussianBlur((L == i).astype(np.float32), (0, 0), 2.6)
    u = q > best
    best[u] = q[u]
    who[u] = i
bm = np.isin(L, big) & (who >= 0) & (al > 10)
L[bm] = who[bm]
# the dark cut edge on the inside of each loose curl must travel with the curl
Y = rgb @ np.array([0.11, 0.59, 0.3], np.float32)
bgd = nd.distance_transform_edt(al > 10)
if K.CURLS:
    back = [i for i, p in enumerate(P) if p["group"] in K.CURLS["behind_groups"]]
    curl = [i for i, p in enumerate(P) if p["name"] in K.CURLS["names"]]
    C = np.isin(L, curl)
    d, ix = nd.distance_transform_edt(~C, return_indices=True)
    rim = (
        np.isin(L, back + [i for i, p in enumerate(P) if p["name"] in K.CURLS["behind"]])
        & ~C
        & (d + bgd < 12)
        & (Y < 82)
        & (al > 10)
    )
    rim = cv2.morphologyEx(rim.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((3, 3))) > 0
    rim &= (al > 10) & ~C & (d < 16)
    cc, nn = nd.label(rim)
    for k in range(1, nn + 1):
        q = cc == k
        if q.sum() > 25 and d[q].min() < 2:
            L[q] = L[ix[0], ix[1]][q]
# the eyes use the traced outline, not the found edge
eye = [i for i, p in enumerate(P) if p["name"] in K.TRACED]
e = np.isin(L, eye) | np.isin(lab, eye)
L[e] = lab[e]


def near(groups, r):
    return (
        cv2.dilate(
            np.isin(L, [i for i, p in enumerate(P) if p["name"].startswith(groups)]).astype(
                np.uint8
            ),
            cv2.getStructuringElement(2, (2 * r + 1, 2 * r + 1)),
        )
        > 0
    )


# a thin edge the watershed gave to the wrong neighbour, inside a box (x0, y0, x1, y1)
yy, xx = np.mgrid[:H, :W]
for to, frm, px, (x0, y0, x1, y1) in K.EDGE_FIXES:
    ti = [i for i, p in enumerate(P) if p["name"] == to]
    fi = [i for i, p in enumerate(P) if p["name"] in frm]
    df = nd.distance_transform_edt(~np.isin(L, ti))
    box = (xx >= x0) & (xx < x1) & (yy >= y0) & (yy < y1)
    L[np.isin(L, fi) & (df < px) & box] = ti[0]
# skin next to a part that moves is repainted, so no residue shows when it does
dirty = {k: np.logical_or.reduce([near(names, r) for names, r in v]) for k, v in K.REPAINT.items()}
# real paper grain lifted from a patch of cheek, 80 px wide unless GRAIN gives a third number; it must
# hold nothing but skin
x, y, g = (*K.GRAIN, 80)[:3]
pt = rgb[y : y + g, x : x + g]
pt = pt - cv2.GaussianBlur(pt, (0, 0), 5)
pt = np.vstack([np.hstack([pt, pt[:, ::-1]]), np.hstack([pt[::-1], pt[::-1, ::-1]])])
SKIN = np.tile(pt, (H // (2 * g) + 1, W // (2 * g) + 1, 1))[:H, :W]
np.save(b + "/skin.npy", SKIN)
# contiguous runs of a group = one layer
layers = []
for i, p in enumerate(P):
    if layers and layers[-1][0] == p["group"]:
        layers[-1][1].append(i)
    else:
        layers.append([p["group"], [i]])
# loose crumbs of a layer join whatever they touch
for k, (g, ids) in enumerate(layers):
    if not g.startswith(K.CRUMBS):
        continue
    v = np.isin(L, ids)
    cc, nn = nd.label(v)
    sz = np.bincount(cc.ravel())
    small = np.isin(cc, [i for i in range(1, nn + 1) if sz[i] < 160])
    if small.any():
        ix = nd.distance_transform_edt(v | (L < 0), return_distances=False, return_indices=True)
        L[small] = L[ix[0], ix[1]][small]
cnt = {}
grain = (cv2.imread(b + "/paper_grain.png", 0).astype(np.float32) - 236) * 0.45
G = np.tile(grain, (H // 512 + 1, W // 512 + 1))[:H, :W]
out = b + "/cutout"
os.makedirs(out, exist_ok=True)
meta = []
for g, ids in layers:
    cnt[g] = cnt.get(g, 0) + 1
    name = g + ("" if cnt[g] == 1 else f"_{cnt[g]}")
    name = K.NAMES.get(name, name)
    vis = np.isin(L, ids)
    loc = np.full((H, W), -1)
    for i in ids:
        loc[M[i] > 0] = i
    full = vis | ((loc >= 0) & (L > max(ids)))
    tuck = np.zeros((H, W), bool)
    if g.startswith(K.TUCK):
        tuck = (
            (cv2.dilate(vis.astype(np.uint8), cv2.getStructuringElement(2, (17, 17))) > 0)
            & (L > max(ids))
            & ~full
        )
    col = np.zeros((H, W, 3), np.float32)
    keep = vis & ~dirty.get(name, np.zeros((H, W), bool))
    col[keep] = rgb[keep]
    for i in ids:
        hid = (loc == i) & ~keep & full
        if not hid.any():
            continue
        clean = np.array(P[i]["src"][::-1], np.float32)
        own = (L == i) & keep
        f = np.tile(clean, (H, W, 1))
        if own.sum() > 30:
            core = cv2.erode(own.astype(np.uint8), np.ones((3, 3))) > 0
            core = core if core.sum() > 20 else own
            w = cv2.GaussianBlur(core.astype(np.float32), (0, 0), 3)
            sm = cv2.GaussianBlur(rgb * core[..., None], (0, 0), 3) / np.maximum(w, 1e-4)[..., None]
            d, ix = nd.distance_transform_edt(~core, return_indices=True)
            t = np.exp(-d / K.FADE.get(g, 9))[..., None]
            nb = cv2.GaussianBlur(sm[ix[0], ix[1]], (0, 0), 2)
            f = clean + (nb - clean) * t
        if name in dirty and own.any():
            k = own.astype(np.float32)
            w = cv2.GaussianBlur(k, (0, 0), 7)
            g2 = cv2.GaussianBlur(rgb * k[..., None], (0, 0), 7) / np.maximum(w, 1e-5)[..., None]
            q = np.clip(w / 0.03, 0, 1)[..., None] * (name not in K.FLAT)
            f = g2 * q + clean * (1 - q)
            col[hid] = (f + SKIN)[hid]
        else:
            col[hid] = (f + G[..., None] * 0.7)[hid]
    un = vis & ~keep & (loc < 0)
    if un.any():
        ix = nd.distance_transform_edt(~full | un, return_distances=False, return_indices=True)
        col[un] = col[ix[0], ix[1]][un]
    if tuck.any():
        ix = nd.distance_transform_edt(~full, return_distances=False, return_indices=True)
        col[tuck] = col[ix[0], ix[1]][tuck]
        full = full | tuck
    if g.startswith(K.TIDY):
        cc, nn = nd.label(full)
        sz = np.bincount(cc.ravel())
        has = np.bincount(cc.ravel(), vis.ravel().astype(float))
        full &= ~np.isin(cc, [i for i in range(1, nn + 1) if has[i] == 0 or sz[i] < 100]) | vis
    a = cv2.GaussianBlur(full.astype(np.float32), (0, 0), 0.6)
    if name in K.FINE:  # round off the pixel steps, then sharpen again (Limner's recipe)
        a = cv2.GaussianBlur(full.astype(np.float32), (0, 0), K.FINE[name])
        a = np.clip((a - 0.5) * 2.2 + 0.5, 0, 1)
    brink = cv2.dilate(((al <= 10)).astype(np.uint8), np.ones((5, 5))) > 0
    a[brink & vis] = 1
    a = np.where(brink, a * al / 255.0, a)
    ix = nd.distance_transform_edt(~full, return_distances=False, return_indices=True)
    col = col[ix[0], ix[1]]
    y, x = np.where(a > 0.004)
    x0, x1, y0, y1 = x.min() - 2, x.max() + 3, y.min() - 2, y.max() + 3
    pad = 44 if name in K.RIG["bend"] or g.startswith(K.PAD) else 2
    x0 -= pad
    x1 += pad
    y0 -= pad
    y1 += pad
    B = 60
    im = np.dstack([np.clip(col, 0, 255), a * 255]).astype(np.uint8)
    im = np.dstack(
        [
            cv2.copyMakeBorder(im[..., :3], B, B, B, B, cv2.BORDER_REPLICATE),
            cv2.copyMakeBorder(im[..., 3], B, B, B, B, cv2.BORDER_CONSTANT),
        ]
    )
    cv2.imwrite(f"{out}/{name}.png", im[y0 + B : y1 + B, x0 + B : x1 + B])
    meta.append(dict(name=name, group=g, x=int(x0), y=int(y0), w=int(x1 - x0), h=int(y1 - y0)))
json.dump(meta, open(out + "/layers.json", "w"), indent=1)
c = np.zeros((H, W, 3), np.float32)
A = np.zeros((H, W, 1), np.float32)
for m in meta:
    q = cv2.imread(f"{out}/{m['name']}.png", -1).astype(np.float32)
    y, x = max(0, m["y"]), max(0, m["x"])
    s = (slice(y, m["y"] + m["h"]), slice(x, m["x"] + m["w"]))
    q = q[y - m["y"] :, x - m["x"] :]
    q = q[: H - y, : W - x]
    a = q[..., 3:] / 255
    c[s] = c[s] * (1 - a) + q[..., :3] * a
    A[s] = A[s] * (1 - a) + a
v = al > 250
print(
    len(meta),
    "layers; reassembled mean abs diff",
    np.abs(c - rgb)[v].mean().round(2),
    [m["name"] for m in meta],
)
