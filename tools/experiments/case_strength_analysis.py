"""Case strength against votes moved, on the case-strength rerun of the step-3 sweep's bot cell.

A case = one presentation (seed, seq, signature, target). Its class comes from case_strength.lr.
"Moved a vote" (a stand-in, no replay): a good listener who heard the case voted yes on the target
at the target's next counted tally, and would have fallen short without what the case did to its
belief: margin - (judge_after - judge_before) < 0. The vote's suspicion part enters its margin
one for one (sim/mind_vote.gd), and the judge's posterior change stands in for the suspicion change.
Also reach (Michael, Dec 15): per listener, stance = 0.5 + vote margin at the target's next
tally, start = stance minus the case's shift, carried = start < 0.5 <= stance.
Run: python3 case_strength_analysis.py <rerun out dir> [per-listener rows .jsonl]
"""
import collections
import glob
import json
import os
import sys

root = sys.argv[1]
done = set()
for f in glob.glob(os.path.join(root, "results_*.jsonl")):
    for line in open(f):
        if line.strip():
            r = json.loads(line)
            if r.get("winner"):
                done.add(int(r["seed"]))


def band(lr):
    if lr is None:
        return "unreadable"
    if lr <= 1.0:
        return "unsupported (<=1)"
    if lr < 3.0:
        return "weak (1-3)"
    if lr < 10.0:
        return "moderate (3-10)"
    return "strong (>=10)"


cases = {}
for seed in sorted(done):
    pres = [json.loads(l) for l in open(os.path.join(root, "probe", "agency_presentation_%d.jsonl" % seed)) if l.strip()]
    vf = os.path.join(root, "probe", "local_votes_%d.jsonl" % seed)
    votes = [json.loads(l) for l in open(vf) if l.strip()] if os.path.exists(vf) else []
    for r in pres:
        if r.get("event") != "present":
            continue
        k = (seed, r["seq"], r.get("signature", ""), r["target"])
        cs = r.get("case_strength") or {}
        c = cases.setdefault(k, {"lr": cs.get("lr"), "impossible": cs.get("impossible"), "listeners": [], "moved": [],
                                 "yes_after": 0, "tally": None})
        jb = float((r.get("judge_before") or {}).get("posterior", 0.0))
        ja = float((r.get("judge_after") or {}).get("posterior", 0.0))
        c["listeners"].append({"id": r["listener"], "delta": ja - jb, "stance": r.get("stance"), "scoped": r.get("scoped_stance")})
    for k, c in cases.items():
        if k[0] != seed or c["tally"] is not None:
            continue
        nxt = [v for v in votes if v["nominee"] == k[3] and v["seq"] > k[1]]
        if not nxt:
            c["tally"] = False
            continue
        v = min(nxt, key=lambda v: v["seq"])
        c["tally"] = True
        for li in c["listeners"]:
            vp = v.get("voter_parts", {}).get(li["id"])
            if not vp or vp.get("margin") is None:
                continue
            # Reach (Michael, Dec 15, via Seneschal and Lantern): stance = 0.5 + vote margin at the
            # target's next tally; the starting stance takes out what the case did to the belief.
            li["stance_after"] = 0.5 + float(vp["margin"])
            li["stance_start"] = li["stance_after"] - li["delta"]
            li["carried"] = li["stance_start"] < 0.5 <= li["stance_after"]
            if vp.get("yes"):
                c["yes_after"] += 1
                if float(vp["margin"]) - li["delta"] < 0.0:
                    c["moved"].append(li["id"])

print("games: %d (seeds %s)" % (len(done), ", ".join(str(s) for s in sorted(done))))
print("cases presented: %d" % len(cases))
by = collections.defaultdict(list)
for k, c in cases.items():
    by[band(c["lr"] if not c["impossible"] else None)].append(c)
order = ["strong (>=10)", "moderate (3-10)", "weak (1-3)", "unsupported (<=1)", "unreadable"]
print("\n%-20s %6s %14s %16s %18s %16s" % ("class", "cases", "voted on T", "moved >=1 vote", "of those voted on", "mean shift"))
for b in order:
    cs = by.get(b, [])
    if not cs:
        continue
    voted = [c for c in cs if c["tally"]]
    moved = [c for c in voted if c["moved"]]
    shifts = [li["delta"] for c in cs for li in c["listeners"]]
    print("%-20s %6d %14d %16d %17s %+15.3f" % (b, len(cs), len(voted), len(moved),
          ("%d%%" % round(100 * len(moved) / len(voted))) if voted else "-", sum(shifts) / len(shifts) if shifts else 0.0))
# Reach: per band, listeners who started below the line within the band's distance (0.25 strong,
# 0.15 moderate, 0.05 weak), and how often the case carried them over.
DIST = {"strong (>=10)": 0.25, "moderate (3-10)": 0.15, "weak (1-3)": 0.05}
print("\nReach (stance = 0.5 + vote margin at the target's next tally; start = that minus the case's shift):")
print("%-20s %10s %26s %10s %12s %22s" % ("class", "listeners", "start in [0.5-d, 0.5)", "carried", "share", "farthest carried (from 0.5)"))
rows_out = []
for b in order:
    if b not in DIST:
        continue
    lis = [li for c in by.get(b, []) for li in c["listeners"] if "stance_start" in li]
    d = DIST[b]
    near = [li for li in lis if 0.5 - d <= li["stance_start"] < 0.5]
    car = [li for li in near if li["carried"]]
    far = max([0.5 - li["stance_start"] for li in lis if li["carried"]], default=0.0)
    print("%-20s %10d %26d %10d %11s %22.3f" % (b, len(lis), len(near), len(car), ("%d%%" % round(100 * len(car) / len(near))) if near else "-", far))
for k, c in cases.items():
    for li in c["listeners"]:
        if "stance_start" in li:
            rows_out.append({"seed": k[0], "seq": k[1], "signature": k[2], "target": k[3], "lr": c["lr"],
                             "class": band(c["lr"] if not c["impossible"] else None), "listener": li["id"],
                             "stance_start": round(li["stance_start"], 4), "shift": round(li["delta"], 4),
                             "stance_after": round(li["stance_after"], 4), "carried": li["carried"],
                             "stance": li["stance"], "scoped_stance": li["scoped"]})
if len(sys.argv) > 2:
    with open(sys.argv[2], "w") as fh:
        for r in rows_out:
            fh.write(json.dumps(r) + "\n")
    print("per-listener rows: %d -> %s" % (len(rows_out), sys.argv[2]))
print("\nlr values:", sorted(round(c["lr"], 2) for c in cases.values() if c["lr"] is not None))
