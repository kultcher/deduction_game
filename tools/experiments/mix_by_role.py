"""Presentations by what the case brings each listener (Seneschal, Dec 15; mock only, never merges).

Per presented card, from the agency_presentation row:
  disclosure  the listener didn't hold it before the case (held_before false)
  reminder    held, but its item had faded (0 <= attention_before < 1)
  in_view     held and fully attended (attention_before 1, or -1 with attention off), or in the
              listener's core
Per row: argument = |joint_vs_own.joint| >= ARG (the stored case's joint value on the target, in
log-odds; what the cards say together beyond their own values). Mix:
  "disclosure" (any card new), else "reminder" (any faded), else "in view"; plus "+argument".
Joined to agency_reply's dry vote (stance = 0.5 + margin) on (seed, seq, listener, target):
mean shift and carried-over share by mix and strength band (case_strength.lr).
Run: python3 mix_by_role.py NAME=DIR [NAME=DIR ...]
"""
import collections
import gzip
import json
import os
import sys

ARG = 0.1  # log-odds; about 2-3 points near the middle (small call, Quill to Lantern Dec 15)


def rows(path):
    with gzip.open(path, "rt") as fh:
        for line in fh:
            try:
                yield json.loads(line)
            except ValueError:
                continue


def band(cs):
    if not cs or cs.get("impossible"):
        return None
    lr = float(cs.get("lr", 1.0))
    return "strong" if lr >= 10 else "moderate" if lr >= 3 else "weak" if lr > 1 else "unsupported"


def mix_of(r):
    roles = collections.Counter()
    for c in r.get("cards", []):
        if not c.get("held_before"):
            roles["disclosure"] += 1
        else:
            a = c.get("attention_before", -1)
            # A card in the listener's core counts as in view (as the probe's own `role`, Lantern).
            faded = a is not None and 0 <= a < 0.999 and not c.get("in_core_before")
            roles["reminder" if faded else "in_view"] += 1
    j = (r.get("joint_vs_own") or {}).get("joint")
    arg = None if j is None else abs(float(j)) >= ARG
    base = "disclosure" if roles["disclosure"] else "reminder" if roles["reminder"] else "in view"
    return base, arg, roles


def run(name, d):
    pres = {}
    for r in rows(os.path.join(d, "probe_agency_presentation.jsonl.gz")):
        if r.get("event") != "present":
            continue
        pres[(r["seed"], r["seq"], r["listener"], r["target"])] = (band(r.get("case_strength")),) + mix_of(r)
    per = collections.defaultdict(list)
    for r in rows(os.path.join(d, "probe_agency_reply.jsonl.gz")):
        k = (r.get("seed"), r.get("seq"), r.get("listener"), r.get("target"))
        if k not in pres:
            continue
        vb, va = r.get("vote_before") or {}, r.get("vote_after") or {}
        if vb.get("margin") is None or va.get("margin") is None:
            continue
        b, base, arg, _ = pres[k]
        key = base + ("" if arg is None else (" +argument" if arg else ""))
        per[(key, b)].append((0.5 + float(vb["margin"]), 0.5 + float(va["margin"])))
        per[(key, "all")].append((0.5 + float(vb["margin"]), 0.5 + float(va["margin"])))
    print("\n== %s (%s)" % (name, d))
    print("%-24s %-9s %6s %11s %14s %9s" % ("mix", "band", "n", "mean shift", "below line", "carried"))
    for key in sorted({k for k, _ in per}):
        for b in ["all", "strong", "moderate", "weak"]:
            xs = per.get((key, b), [])
            if not xs:
                continue
            below = [x for x in xs if x[0] < 0.5]
            car = [x for x in below if x[1] >= 0.5]
            print("%-24s %-9s %6d %+11.3f %14d %9s" % (key, b, len(xs), sum(x[1] - x[0] for x in xs) / len(xs), len(below),
                  "%d (%d%%)" % (len(car), round(100 * len(car) / len(below))) if below else "-"))


for arg in sys.argv[1:]:
    n, d = arg.split("=", 1)
    run(n, d)
