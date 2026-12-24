"""Check: draws the puppet moved, from manifest.json alone.  nudge.py <character> <work dir> [x0,y0,x1,y1]

Writes nudge.png: at rest, then poses that push every seam a little past what the game asks for.
Look here, not only at cut.py's restack: most faults show only when pieces move.
"""

import sys, os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import json, math, numpy as np, cv2

b = sys.argv[2]
box = [int(v) for v in sys.argv[3].split(",")] if len(sys.argv) > 3 else (0, 0, 1024, 1536)
D = json.load(open(b + "/puppet/manifest.json"))
W, H = D["canvas"]
IM = {}
for l in D["layers"]:
    q = cv2.imread(f"{b}/puppet/{l['name']}.png", -1).astype(np.float32)
    q[..., :3] *= q[..., 3:] / 255
    if "mask" in l.get("lid", {}):
        q *= cv2.imread(f"{b}/puppet/{l['lid']['mask']}")[..., :1].astype(np.float32) / 255
    IM[l["name"]] = q
JAW = (0, 0.3, 0.8, 1, 0.9)  # how open each mouth is, as in ui/paper_puppet.gd
GX, GY = np.meshgrid(np.arange(W, dtype=np.float32), np.arange(H, dtype=np.float32))


def pose(tilt=0, shift=(0, 0), bend=0, blink=0, gaze=(0, 0), brow=0, mouth=0):
    """tilt in degrees, bend as a multiple of a light breeze, shift and brow in px, blink 0..1, gaze -1..1."""
    out = np.full((H, W, 3), (222, 228, 230), np.float32)
    a = math.radians(-tilt)
    px, py = D["head_pivot"]
    X, Y = GX - shift[0] - px, GY - shift[1] - py
    hx, hy = X * math.cos(a) - Y * math.sin(a) + px, X * math.sin(a) + Y * math.cos(a) + py
    for i, l in enumerate(D["layers"]):
        n = l["name"]
        if n.startswith("mouth_") and n != f"mouth_{mouth}":
            continue
        x, y = (hx, hy) if l["group"] == "head" else (GX, GY)
        if "gaze" in l:
            x, y = x - gaze[0] * l["gaze"][0], y - gaze[1] * l["gaze"][1]
        if n.endswith("_brow"):
            y = y + brow
        if "jaw" in l:
            y = y - l["jaw"] * JAW[mouth]
        if "sway" in l and bend:
            rx, ry = l["pivot"]
            t = math.radians(-l["sway"]["degrees"] * max(-1, min(1, bend)))
            dx, dy = x - rx, y - ry
            x, y = rx + dx * math.cos(t) - dy * math.sin(t), ry + dx * math.sin(t) + dy * math.cos(t)
        if "bend" in l and bend:
            rx, ry = l["bend"]["root"]
            dx, dy = x - rx, y - ry
            u = np.clip((np.hypot(dx, dy) / l["bend"]["reach"] - 0.1) / 0.9, 0, 1)
            t = math.radians(-bend * l["bend"]["degrees"]) * u * u * (3 - 2 * u)
            x, y = rx + dx * np.cos(t) - dy * np.sin(t), ry + dx * np.sin(t) + dy * np.cos(t)
        x, y = x - l["x"], y - l["y"]
        q = IM[n]
        if "lid" in l:
            k = l["lid"]
            c0, c1 = k["corners"][0] - l["x"], k["corners"][1] - l["x"]
            u = np.clip((x - c0) / (c1 - c0), 0, 1)
            d = blink * k["drop"] * np.maximum(np.sin(np.pi * u ** k["skew"]), 0) ** 0.8
            raw = cv2.imread(f"{b}/puppet/{n}.png", -1).astype(np.float32)
            raw[..., :3] *= raw[..., 3:] / 255
            s = cv2.remap(raw, x.astype(np.float32), np.maximum(y - d, 0).astype(np.float32), 1)
            s[(y < 0) | (y > l["h"]) | (x < 0) | (x > l["w"])] = 0
            if "mask" in k:
                m = cv2.imread(f"{b}/puppet/{k['mask']}").astype(np.float32)[..., 0] / 255
                s *= cv2.remap(m, x.astype(np.float32), y.astype(np.float32), 1)[..., None]
        else:
            s = cv2.remap(q, x.astype(np.float32), y.astype(np.float32), 1)
        out = out * (1 - s[..., 3:] / 255) + s[..., :3]
    return out[box[1] : box[3], box[0] : box[2]]


if __name__ == "__main__":
    P = [
        ("rest", {}),
        ("tilt 2.5, breeze", dict(tilt=2.5, bend=1.3, mouth=1)),
        ("tilt -2.5, breeze back", dict(tilt=-2.5, bend=-1.3, mouth=2)),
        ("shift 8,-4, gaze", dict(shift=(8, -4), gaze=(1, 0), brow=6, mouth=3)),
        ("shift -8,3, half lid", dict(shift=(-8, 3), blink=0.45, gaze=(0.5, 0), mouth=4)),
        ("blink", dict(blink=1, bend=2)),
    ]
    t = []
    for name, k in P:
        im = np.clip(pose(**k), 0, 255).astype(np.uint8).copy()
        cv2.putText(im, name, (8, 24), 0, 0.7, (40, 40, 40), 2, cv2.LINE_AA)
        t.append(im)
    cv2.imwrite(b + "/nudge.png", np.vstack([np.hstack(t[:3]), np.hstack(t[3:])]))
