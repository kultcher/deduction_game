"""Puppet layers from an image model, made ready for the paper-puppet rig (Limner, Dec 20).

Michael decomposes a portrait into layers with Gemini, one prompt per layer (the skill:
docs/art/puppet_decompose_skill.md). The pieces come back good but not tidy: canvases of
different sizes, faint stray pixels, a pair of eyes in one file, the model's own file names.
This tidies them into a folder the rig's builder can read:

    python3 tools/art/puppet_normalize.py IN_DIR OUT_DIR [--map map.json] [--original portrait.png]

Files named as the skill asks (a part's name, or a pair's: eyes.png, irises.png, brows.png) need
no map. A map handles anything else.

For each layer named in the map it:
  1. puts it on one canvas: the size most layers share. A layer at the same proportions is
     scaled to fit; one on some other canvas is placed by matching it against the rest
     (a masked search over scale and position), and the match is reported;
  2. drops faint pixels (alpha under 16) and stray specks (small islands far from the piece);
  3. splits a pair into left and right where the map asks (`"split": [left, right]`; left is
     the viewer's left);
  4. scales to the rig's canvas (default 1024x1536), premultiplied so edges keep no fringe;
  5. writes it under the rig's part name, and `manifest.json` (stacking order, group, pivots).
Then it checks the set: two layers that are nearly the same piece, required parts with no layer,
and, given the original portrait, where the restack leaves a gap the original filled. It writes
`_restack.png` (and `_gaps.png`) to look at.

The map is JSON, the model's file name to a part:
    {"face.png": "face_base",
     "schleras.png": {"split": ["left_eye", "right_eye"]},
     "ear.png": {"part": "right_ear", "order_after": "face_base"},
     "hair_right.png": null}                      # null: leave this file out
A layer on another canvas that the script can't place can be placed by hand with
"place": [scale, x, y] (where its canvas's top-left lands, in the common canvas's pixels).
A part may also carry "pivot": [x, y] in the final canvas's pixels, and "group": "body" or "head"
(an accessory_<name> piece moves with the head unless its entry says "body").

Presentation art only; nothing in the game reads this script. Needs numpy and Pillow.
"""
import argparse
import json
import os
import sys
from collections import Counter, deque

import numpy as np
from PIL import Image

# The rig's parts, back to front, and what each moves with ("body" breathes; "head" also turns
# and nods). The skill lists the same names in the same order.
PARTS = [
    ("back_hair", "head"), ("back_hair_2", "head"),
    ("neck", "body"), ("shirt", "body"), ("left_arm", "body"), ("right_arm", "body"),
    ("jacket", "body"), ("collar", "body"),
    ("left_eye", "head"), ("right_eye", "head"), ("left_iris", "head"), ("right_iris", "head"),
    ("left_ear", "head"), ("right_ear", "head"), ("face_base", "head"),
    ("left_lid", "head"), ("right_lid", "head"), ("left_brow", "head"), ("right_brow", "head"),
    ("nose", "head"), ("mouth_0", "head"), ("face_detail", "head"),
    ("left_earring", "head"), ("right_earring", "head"),
    ("hair_top", "head"), ("front_hair_side", "head"),
    ("front_hair_left_1", "head"), ("front_hair_left_2", "head"),
    ("front_hair_right_1", "head"), ("front_hair_right_2", "head"),
    ("bangs", "head"), ("hat", "head"),
]
GROUP = dict(PARTS)
# Parts every rig needs (a character without one still gets an empty layer from the builder).
REQUIRED = ["back_hair", "neck", "shirt", "left_eye", "right_eye", "left_iris", "right_iris",
            "face_base", "left_brow", "right_brow", "mouth_0", "hair_top"]
# Pairs the skill asks for in one file; the script splits them (viewer's left first).
PAIRS = {"eyes": ["left_eye", "right_eye"], "irises": ["left_iris", "right_iris"],
         "brows": ["left_brow", "right_brow"], "ears": ["left_ear", "right_ear"],
         "lids": ["left_lid", "right_lid"], "earrings": ["left_earring", "right_earring"],
         "arms": ["left_arm", "right_arm"]}
FAINT = 16           # alpha below this is noise
SPECK_FRACTION = 0.005   # an island under this share of the layer's largest piece is a speck
LABEL_SCALE = 4      # islands are found on a mask this many times smaller


def load(path):
    return Image.open(path).convert("RGBA")


def same_aspect(a, b, tol=0.006):
    return abs(a[0] / a[1] - b[0] / b[1]) < tol


def resize_premultiplied(im, size):
    """Resize without the colour of clear pixels bleeding into the edges."""
    return im.convert("RGBa").resize(size, Image.LANCZOS).convert("RGBA")


def corr(a, k):
    """Valid-mode cross-correlation of a with kernel k, by FFT."""
    H, W = a.shape
    h, w = k.shape
    F = np.fft.rfft2(a, (H, W))
    K = np.fft.rfft2(k[::-1, ::-1], (H, W))
    return np.fft.irfft2(F * K, (H, W))[h - 1:H, w - 1:W]


def masked_sse(ref, t, m, cov=None):
    """Mean squared difference of template t (masked by m) at every position over ref, counting
    only where the reference has content (cov). A position with under half the template on
    content scores infinity: the empty space around a portrait isn't something to match, though
    a piece may reach past the other layers (Codex on #1183)."""
    if cov is None:
        cov = np.ones(ref.shape[:2])
    e = np.zeros((ref.shape[0] - t.shape[0] + 1, ref.shape[1] - t.shape[1] + 1))
    for c in range(3):
        T = t[..., c] * m
        e += corr(ref[..., c] ** 2 * cov, m) - 2 * corr(ref[..., c] * cov, T) + corr(cov, T * t[..., c])
    n = corr(cov, m)
    e = e / np.maximum(n, 1.0)
    e[n < 0.5 * m.sum()] = np.inf
    return e


def register(layer, ref_img, scales=np.arange(0.4, 2.61, 0.04)):
    """Where a layer on another canvas sits on the reference canvas: (scale, x, y, error).
    A coarse search at a quarter size over all scales, then a fine one at half size near the
    best. Works when the layer's piece also shows in the reference (the composite of the
    layers that already fit), which is how a decomposition's pieces overlap."""
    a = np.array(layer)
    ys, xs = np.nonzero(a[..., 3] > 200)
    if len(xs) == 0:
        return None
    box = (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)
    crop = layer.crop(box)

    def search(f, scale_list, around=None):
        small = np.asarray(ref_img.resize((ref_img.width // f, ref_img.height // f)), np.float64) / 255
        ref = small[..., :3]
        # Where the reference has content: only that is compared, so dark art (lashes, pupils)
        # can't match the empty space around the portrait (Codex on #1183)
        cov = (small[..., 3] >= 0.5).astype(np.float64)
        best = None
        for s in scale_list:
            w, h = int(round(crop.width * s / f)), int(round(crop.height * s / f))
            # Thin pieces (a lash line) are searched down to 2 px (Codex on #1183)
            if w < 2 or h < 2 or w >= ref.shape[1] or h >= ref.shape[0]:
                continue
            t = np.asarray(crop.resize((w, h)), np.float64) / 255
            m = (t[..., 3] > 0.8).astype(np.float64)
            if m.sum() < 4:
                continue
            e = masked_sse(ref, t, m, cov)
            if around is not None:   # stay near the coarse answer
                x0, y0 = around
                mask = np.full(e.shape, np.inf)
                ya, yb = max(0, y0 // f - 6), min(e.shape[0], y0 // f + 7)
                xa, xb = max(0, x0 // f - 6), min(e.shape[1], x0 // f + 7)
                mask[ya:yb, xa:xb] = 0
                e = e + mask
            y, x = np.unravel_index(np.argmin(e), e.shape)
            if not np.isfinite(e[y, x]):
                continue
            if best is None or e[y, x] < best[0]:
                best = (e[y, x], s, x * f, y * f)
        return best

    # A thin piece (a lash line) is searched at a finer size, so it isn't lost when shrunk
    thin = min(crop.size)
    fc = 4 if thin >= 64 else (2 if thin >= 16 else 1)
    coarse = search(fc, scales)
    if coarse is None:
        return None
    fine = search(max(1, fc // 2), np.arange(coarse[1] - 0.04, coarse[1] + 0.041, 0.01), (coarse[2], coarse[3])) or coarse
    err, s, x, y = fine
    return s, int(round(x - box[0] * s)), int(round(y - box[1] * s)), float(err)


def place(layer, s, x, y, size):
    im = resize_premultiplied(layer, (round(layer.width * s), round(layer.height * s)))
    out = Image.new("RGBA", size, (0, 0, 0, 0))
    # Composite at the offset, cropping whatever falls off the canvas. (A masked paste would
    # blend the colour and alpha of soft edges against clear black: Codex on #1183.)
    sx, sy = max(0, -x), max(0, -y)
    dx, dy = max(0, x), max(0, y)
    w, h = min(im.width - sx, size[0] - dx), min(im.height - sy, size[1] - dy)
    if w > 0 and h > 0:
        out.alpha_composite(im, (dx, dy), (sx, sy, sx + w, sy + h))
    return out


def islands(mask):
    """8-connected islands of a boolean mask: (labels, [sizes])."""
    lab = np.zeros(mask.shape, np.int32)
    sizes = []
    H, W = mask.shape
    for y0, x0 in zip(*np.nonzero(mask)):
        if lab[y0, x0]:
            continue
        n = len(sizes) + 1
        lab[y0, x0] = n
        q = deque([(y0, x0)])
        size = 0
        while q:
            y, x = q.popleft()
            size += 1
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    yy, xx = y + dy, x + dx
                    if 0 <= yy < H and 0 <= xx < W and mask[yy, xx] and not lab[yy, xx]:
                        lab[yy, xx] = n
                        q.append((yy, xx))
        sizes.append(size)
    return lab, sizes


def coarse_islands(a):
    """Islands on a small mask (any opaque pixel in each LABEL_SCALE block), for speed."""
    f = LABEL_SCALE
    H, W = a.shape
    # Pad to whole blocks, so the last rows and columns of an odd-sized canvas are kept (Codex on #1183)
    ph, pw = -H % f, -W % f
    if ph or pw:
        a = np.pad(a, ((0, ph), (0, pw)))
    small = a.reshape(a.shape[0] // f, f, a.shape[1] // f, f).max(axis=(1, 3)) > 0
    return islands(small)


def upscale_mask(m, shape):
    f = LABEL_SCALE
    big = np.repeat(np.repeat(m, f, 0), f, 1)
    return big[:shape[0], :shape[1]]


def despeckle(im):
    """Clears faint pixels and the small islands far from the piece. Returns (image, removed px)."""
    a = np.array(im)
    alpha = a[..., 3]
    faint = (alpha > 0) & (alpha < FAINT)
    removed = int(faint.sum())
    alpha[faint] = 0
    lab, sizes = coarse_islands(alpha)
    if sizes:
        keep_ids = [i + 1 for i, s in enumerate(sizes) if s >= max(sizes) * SPECK_FRACTION]
        keep = np.isin(lab, keep_ids)
        # grow by a block so the kept piece's own soft edge isn't trimmed
        grown = keep.copy()
        grown[1:] |= keep[:-1]; grown[:-1] |= keep[1:]
        grown[:, 1:] |= grown[:, :-1].copy(); grown[:, :-1] |= grown[:, 1:].copy()
        drop = ~upscale_mask(grown, alpha.shape) & (alpha > 0)
        removed += int(drop.sum())
        alpha[drop] = 0
    a[..., 3] = alpha
    a[alpha == 0, :3] = 0
    return Image.fromarray(a), removed


def split_pair(im):
    """Splits a layer holding a pair (two eyes, two brows) into (viewer's left, viewer's right):
    its islands, divided at the widest gap between their centres from left to right."""
    a = np.array(im)
    lab, sizes = coarse_islands(a[..., 3])
    if len(sizes) < 2:
        return None
    cx = []
    for i in range(1, len(sizes) + 1):
        ys, xs = np.nonzero(lab == i)
        cx.append(xs.mean())
    order = np.argsort(cx)
    gaps = np.diff(np.array(cx)[order])
    cut = int(np.argmax(gaps)) + 1
    left_ids = [int(i) + 1 for i in order[:cut]]
    left = upscale_mask(np.isin(lab, left_ids), a.shape[:2])
    # pixels between blocks go to the nearer side by column
    split_x = (max(np.array(cx)[order][:cut]) + min(np.array(cx)[order][cut:])) / 2 * LABEL_SCALE
    cols = np.arange(a.shape[1])[None, :]
    left = left | ((a[..., 3] > 0) & (cols < split_x) & ~upscale_mask(np.isin(lab, [int(i) + 1 for i in order[cut:]]), a.shape[:2]))
    la, ra = a.copy(), a.copy()
    la[~left, 3] = 0
    ra[left, 3] = 0
    for x in (la, ra):
        x[x[..., 3] == 0, :3] = 0
    return Image.fromarray(la), Image.fromarray(ra)


def iou(a, b):
    ma, mb = np.array(a)[..., 3] > 128, np.array(b)[..., 3] > 128
    u = (ma | mb).sum()
    return (ma & mb).sum() / u if u else 0.0


def stack_rank(spec, mapping_specs=None):
    """Where a map entry's layer stacks, back to front: its part's place in the rig's list (the
    first of a split pair), just after its "order_after" part if it gives one. Unknown parts go
    in front."""
    index = {p: i for i, (p, _) in enumerate(PARTS)}
    spec = {"part": spec} if isinstance(spec, str) else dict(spec)
    if spec.get("order_after") in index:
        return index[spec["order_after"]] + 0.5
    name = spec["split"][0] if spec.get("split") else spec.get("part", "")
    return index.get(name, len(PARTS))


def default_map(folder):
    """The map for files named as the skill asks: a part's own name, or a pair's (eyes.png)."""
    m = {}
    for f in sorted(os.listdir(folder)):
        stem, ext = os.path.splitext(f)
        if ext.lower() != ".png" or stem.startswith("_"):
            continue
        if stem in PAIRS:
            m[f] = {"split": PAIRS[stem]}
        elif stem == "mouth":
            m[f] = "mouth_0"
        elif stem in GROUP or stem.startswith("accessory_"):
            # The skill's accessory_<name> pieces too (Codex on #1183)
            m[f] = stem
        else:
            print(f"left out (not a rig part name; give a --map to use it): {f}")
    return m


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("inp")
    ap.add_argument("out")
    ap.add_argument("--map", help="JSON: model file name -> part (default: files named as the skill asks)")
    ap.add_argument("--original", help="the portrait the layers came from, for the gap check")
    ap.add_argument("--character", help="the character's id (default: the output folder's name)")
    ap.add_argument("--size", default="1024x1536", help="the rig's canvas, WxH")
    args = ap.parse_args(argv)
    target = tuple(int(v) for v in args.size.lower().split("x"))
    mapping = json.load(open(args.map)) if args.map else default_map(args.inp)
    os.makedirs(args.out, exist_ok=True)
    report = []

    missing = [f for f, v in mapping.items() if v is not None and not os.path.exists(os.path.join(args.inp, f))]
    if missing:
        sys.exit("not found: " + ", ".join(missing))
    files = {f: load(os.path.join(args.inp, f)) for f, v in mapping.items() if v is not None}
    base = Counter(im.size for im in files.values()).most_common(1)[0][0]
    if not same_aspect(base, target):
        report.append(f"WARNING: the layers' canvas {base} isn't the rig's shape {target}; they'll be stretched")

    # 1. one canvas
    fitted, odd = {}, []
    for f, im in files.items():
        spec = mapping[f] if isinstance(mapping[f], dict) else {}
        if spec.get("place"):   # placed by hand: [scale, x, y], before any automatic fitting (Codex on #1183)
            sc, x, y = spec["place"]
            fitted[f] = place(im, float(sc), int(x), int(y), base)
            report.append(f"{f}: placed by hand at scale {sc}, ({x}, {y})")
        elif im.size == base:
            fitted[f] = im
        elif same_aspect(im.size, base):
            fitted[f] = resize_premultiplied(im, base)
            report.append(f"{f}: {im.size[0]}x{im.size[1]}, scaled to {base[0]}x{base[1]}")
        else:
            odd.append(f)
    if odd:
        ref = Image.new("RGBA", base, (0, 0, 0, 0))   # clear where no layer is: see register()
        # stacked as the output will be, so a front piece isn't hidden behind the face or the
        # hair top while it's matched (Codex on #1183)
        for f in sorted(fitted, key=lambda k: stack_rank(mapping[k])):
            ref.alpha_composite(fitted[f])
        for f in odd:
            if files[f].getchannel("A").getbbox() is None:
                report.append(f"{f}: EMPTY, left out")
                continue
            r = register(files[f], ref)
            if r is None:
                # Never dropped quietly: it has art, it just couldn't be matched (Codex on #1183)
                report.append(f"{f}: CHECK: couldn't be placed automatically, so it's left out; "
                              f"give it \"place\": [scale, x, y] in the map (canvas px)")
                continue
            s, x, y, err = r
            fitted[f] = place(files[f], s, x, y, base)
            flag = "  CHECK: weak match" if err > 0.02 else ""
            report.append(f"{f}: {files[f].size[0]}x{files[f].size[1]}, placed at scale {s:.2f}, ({x}, {y}), match error {err:.4f}{flag}")

    # 2-4. clean, split, scale, name
    parts, after, pivots, group_of = {}, {}, {}, {}
    for f, v in mapping.items():
        if v is None or f not in fitted:
            continue
        spec = {"part": v} if isinstance(v, str) else dict(v)
        im, removed = despeckle(fitted[f])
        if removed:
            report.append(f"{f}: {removed} stray or faint pixels cleared")
        names = spec.get("split")
        if names:
            halves = split_pair(im)
            if halves is None:
                report.append(f"{f}: CHECK: asked to split, but it's one piece; written as {names[0]}")
                pieces = [(names[0], im)]
            else:
                pieces = list(zip(names, halves))
        else:
            pieces = [(spec["part"], im)]
        for name, piece in pieces:
            if spec.get("group"):
                group_of[name] = spec["group"]
            elif name.startswith("accessory_"):
                report.append(f"{f}: {name} goes in front, moving with the head; give a map entry with \"group\": \"body\" (and \"order_after\") for one worn on the body")
            elif name not in GROUP:
                report.append(f"{f}: CHECK: '{name}' isn't a rig part name")
            if name in parts:
                report.append(f"{f}: CHECK: '{name}' given twice; the later file wins")
            parts[name] = resize_premultiplied(piece, target)
            if spec.get("order_after"):
                after[name] = spec["order_after"]
            if spec.get("pivot"):
                pivots[name] = spec["pivot"]

    # stacking order: the rig's list, with any "order_after" moves
    order = [p for p, _ in PARTS if p in parts] + sorted(p for p in parts if p not in GROUP)
    for name, anchor in after.items():
        if anchor in order and name in order:
            order.remove(name)
            order.insert(order.index(anchor) + 1, name)

    character = args.character or os.path.basename(os.path.normpath(args.out))
    manifest = {"character": character, "canvas": list(target), "head_pivot": None, "layers": []}
    for i, name in enumerate(order, 1):
        parts[name].save(os.path.join(args.out, name + ".png"))
        manifest["layers"].append({"file": name + ".png", "group": group_of.get(name, GROUP.get(name, "head")), "order": i,
                                   "pivot": pivots.get(name), "empty": False, "note": ""})
    json.dump(manifest, open(os.path.join(args.out, "manifest.json"), "w"), indent=2)

    # 5. checks
    names = list(parts)
    for i in range(len(names)):
        for j in range(i + 1, len(names)):
            o = iou(parts[names[i]], parts[names[j]])
            if o > 0.6:
                report.append(f"CHECK: {names[i]} and {names[j]} are nearly the same piece ({o:.0%} overlap); one may be a duplicate")
    lacking = [p for p in REQUIRED if p not in parts]
    if lacking:
        report.append("Parts with no layer (the builder will treat them as empty): " + ", ".join(lacking))
    stack = Image.new("RGBA", target, (0, 0, 0, 0))
    for name in order:
        stack.alpha_composite(parts[name])
    bg = Image.new("RGBA", target, (64, 64, 76, 255))
    bg.alpha_composite(stack)
    bg.convert("RGB").save(os.path.join(args.out, "_restack.png"))
    if args.original:
        orig = load(args.original)
        if orig.size != target:
            if not same_aspect(orig.size, target):
                report.append("WARNING: the original isn't the rig's shape; the gap check stretches it")
            orig = resize_premultiplied(orig, target)
        gap = (np.array(orig)[..., 3] > 200) & (np.array(stack)[..., 3] < 128)
        n = int(gap.sum())
        report.append(f"Gaps: {n} px the original fills are clear in the restack" + (" (see _gaps.png)" if n else ""))
        if n:
            g = np.array(bg.convert("RGB"))
            g[gap] = [255, 0, 255]
            Image.fromarray(g).save(os.path.join(args.out, "_gaps.png"))

    with open(os.path.join(args.out, "_report.txt"), "w") as fh:
        fh.write("\n".join(report) + "\n")
    print("\n".join(report))
    print(f"{len(order)} layers -> {args.out} (manifest.json, _restack.png, _report.txt)")


if __name__ == "__main__":
    main()
