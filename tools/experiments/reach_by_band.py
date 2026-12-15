"""Reach by band on the agency lead-pair sweeps (Michael, Dec 15; mock only, never merges).

For each run's merged probe rows (a sweep-results branch: probe_agency_presentation.jsonl.gz and
probe_agency_reply.jsonl.gz), join each assessed listener's reply row (dry vote on the target
before and after the case, at the moment of the case) to the presentation row's case_strength,
on (seed, seq, listener, target).
  stance_before/after = 0.5 + dry-vote margin (Lantern's reach measure)
  band = strong (LR >= 10), moderate (3-10), weak (1-3); target distance 0.25 / 0.15 / 0.05
  carried = stance_before < 0.5 <= stance_after
Per band: listeners, mean stance shift, how many started below the line within the band's
distance and how many of those were carried over, and the farthest carried. Also the voiced
stance shares and, where present, how many presented cards had drifted (attention_before < 1).
Run: python3 reach_by_band.py NAME=DIR [NAME=DIR ...]   (DIR holds the run's .jsonl.gz files)
"""
import collections
import gzip
import json
import os
import sys

DIST = {"strong": 0.25, "moderate": 0.15, "weak": 0.05}


def band(cs):
    if not cs or cs.get("impossible"):
        return None
    lr = float(cs.get("lr", 1.0))
    if lr <= 1.0:
        return "unsupported"
    if lr < 3.0:
        return "weak"
    if lr < 10.0:
        return "moderate"
    return "strong"


def rows(path):
    with gzip.open(path, "rt") as fh:
        for line in fh:
            try:
                yield json.loads(line)
            except ValueError:
                continue  # a truncated row from a timed-out game


def run(name, d, cell):
    pres = {}
    drifted = collections.Counter()
    for r in rows(os.path.join(d, "probe_agency_presentation.jsonl.gz")):
        if r.get("event") != "present" or (cell and r.get("cell", cell) != cell):
            continue
        k = (r["seed"], r["seq"], r["listener"], r["target"])
        b = band(r.get("case_strength"))
        held_att = [c.get("attention_before", -1) for c in r.get("cards", []) if c.get("held_before") and (c.get("attention_before", -1) or 0) >= 0]
        pres[k] = (b, "drifted" if any(a < 0.999 for a in held_att) else ("attended" if held_att else "no held cards"))
        for c in r.get("cards", []):
            a = c.get("attention_before", -1)
            if a is not None and a >= 0:
                drifted[(b, "drifted" if a < 0.999 else "attended")] += 1
    per = collections.defaultdict(list)
    voiced = collections.defaultdict(collections.Counter)
    for r in rows(os.path.join(d, "probe_agency_reply.jsonl.gz")):
        if cell and r.get("cell", cell) != cell:
            continue
        k = (r.get("seed"), r.get("seq"), r.get("listener"), r.get("target"))
        b, dr = pres.get(k, (None, None))
        vb, va = r.get("vote_before") or {}, r.get("vote_after") or {}
        if b is None or vb.get("margin") is None or va.get("margin") is None:
            continue
        s0, s1 = 0.5 + float(vb["margin"]), 0.5 + float(va["margin"])
        per[b].append((s0, s1))
        per[(b, dr)].append((s0, s1))
        voiced[b][str(r.get("voiced_stance", ""))] += 1
    print("\n== %s (%s)" % (name, d))
    print("%-12s %9s %12s %18s %9s %7s %10s %22s" % ("band", "listeners", "mean shift", "near (below, <=d)", "carried", "share", "farthest", "voiced acc/part/rej"))
    for b in ["strong", "moderate", "weak", "unsupported"]:
        xs = per.get(b, [])
        if not xs:
            continue
        dd = DIST.get(b, 0.0)
        near = [x for x in xs if 0.5 - dd <= x[0] < 0.5]
        car = [x for x in near if x[1] >= 0.5]
        far = max([0.5 - x[0] for x in xs if x[0] < 0.5 <= x[1]], default=0.0)
        v = voiced[b]
        print("%-12s %9d %+12.3f %18d %9d %7s %10.3f %22s" % (b, len(xs), sum(x[1] - x[0] for x in xs) / len(xs), len(near), len(car),
              ("%d%%" % round(100 * len(car) / len(near))) if near else "-", far, "%d/%d/%d" % (v["accept"], v["partial"], v["reject"])))
    if drifted:
        print("presented cards by attention before the case:", dict(drifted))
        print("by whether any held presented card had drifted (attention_before < 1):")
        for b in ["strong", "moderate", "weak"]:
            for dr in ["drifted", "attended", "no held cards"]:
                xs = per.get((b, dr), [])
                if not xs:
                    continue
                dd = DIST[b]
                near = [x for x in xs if 0.5 - dd <= x[0] < 0.5]
                car = [x for x in near if x[1] >= 0.5]
                print("  %-9s %-14s n=%4d  mean shift %+.3f  near %3d  carried %3d  %s" % (b, dr, len(xs), sum(x[1] - x[0] for x in xs) / len(xs), len(near), len(car),
                      ("%d%%" % round(100 * len(car) / len(near))) if near else "-"))


cell = os.environ.get("CELL", "")
for arg in sys.argv[1:]:
    name, d = arg.split("=", 1)
    run(name, d, cell)
