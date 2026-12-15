#!/usr/bin/env python3
"""Momentum and sheep gates for the acting-layer mocks (Michael, Dec 15; mock branches only).

Compares a variant sweep's records with a baseline sweep's, per cell and on the seeds both hold,
and checks Michael's guardrails:
  - meetings with no hanging: within +-5 points of the baseline;
  - days with an execution, and nominations per meeting day: near the baseline (reported, with a
    +-10% band flagged);
  - unanimous-but-the-nominee share of votes: within +-3 points of the baseline;
  - good wins: within +-5 points of the baseline (passive is the cell Michael named).

  python3 tools/momentum_gate.py BASELINE.jsonl[.gz] VARIANT.jsonl[.gz] [VARIANT2 ...] [--md OUT]
Records are sweep_merged.jsonl(.gz) rows (tools/sweep_record.gd). Incomplete, stuck or failed
games are left out, as in sweep_report.py.
"""
import argparse, gzip, json, math
from collections import defaultdict


def load(path):
    op = gzip.open if path.endswith(".gz") else open
    rows = {}
    with op(path, "rt", encoding="utf-8") as fh:
        for line in fh:
            if not line.strip():
                continue
            try:
                r = json.loads(line)
            except ValueError:
                continue
            if not r.get("complete", True) or r.get("stuck") or "winner" not in r:
                continue
            cell = "%s_%s" % (r.get("npcs"), r.get("mode"))
            rows[(cell, r["seed"])] = r
    return rows


def metrics(rows):
    n = len(rows)
    if not n:
        return None
    meetings = sum(r.get("meetings_with_activity", 0) for r in rows)
    no_hang = sum(r.get("meetings_without_execution", 0) for r in rows)
    exec_days = sum(len({e["day"] for e in r.get("executions", [])}) for r in rows)
    noms = sum(r.get("nominations", 0) for r in rows)
    votes = sum(r.get("votes", 0) for r in rows)
    unan = sum(r.get("votes_unanimous", 0) for r in rows)
    only = sum(r.get("votes_only_nominator", 0) for r in rows)
    wins = sum(1 for r in rows if r.get("winner") == "good")
    wrong = sum(sum(1 for e in r.get("executions", []) if e.get("alignment") == "good") for r in rows)
    return {"games": n, "good_wins": wins / n, "no_hang": no_hang / meetings if meetings else float("nan"),
            "exec_days": exec_days / meetings if meetings else float("nan"),
            "noms_per_meeting": noms / meetings if meetings else float("nan"),
            "unanimous": unan / votes if votes else float("nan"), "only_nominator": only / votes if votes else float("nan"),
            "wrongful_per_game": wrong / n, "days": sum(r.get("days", 0) for r in rows) / n}


def wilson(p, n):
    if n == 0:
        return (float("nan"), float("nan"))
    z = 1.96
    d = 1 + z * z / n
    c = (p + z * z / (2 * n)) / d
    h = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d
    return (c - h, c + h)


GATES = [  # key, label, kind, band
    ("no_hang", "Meetings with no hanging", "points", 0.05),
    ("exec_days", "Meetings with an execution", "relative", 0.10),
    ("noms_per_meeting", "Nominations per meeting", "relative", 0.10),
    ("unanimous", "Unanimous but the nominee (share of votes)", "points", 0.03),
    ("good_wins", "Good wins", "points", 0.05),
]
INFO = [("only_nominator", "Only the nominator voted yes"), ("wrongful_per_game", "Wrongful hangings a game"), ("days", "Days a game")]


def fmt(key, v):
    if v != v:
        return "-"
    if key in ("noms_per_meeting", "wrongful_per_game", "days"):
        return "%.2f" % v
    return "%.1f%%" % (100 * v)


def compare(base, var, label):
    out = ["## %s" % label, ""]
    cells = sorted({c for c, _ in var})
    fails = []
    for cell in cells:
        seeds = sorted(s for c, s in var if c == cell and (c, s) in base)
        if not seeds:
            out.append("**%s**: no seeds shared with the baseline.\n" % cell)
            continue
        mb = metrics([base[(cell, s)] for s in seeds])
        mv = metrics([var[(cell, s)] for s in seeds])
        out.append("**%s** (%d paired seeds)" % (cell, len(seeds)))
        out.append("")
        out.append("| Measure | Baseline | Variant | Change | Gate |")
        out.append("|---|---|---|---|---|")
        for key, name, kind, band in GATES:
            b, v = mb[key], mv[key]
            if kind == "points":
                delta = v - b
                ok = abs(delta) <= band
                ch = "%+.1f pts" % (100 * delta)
                gate = "±%d pts" % round(100 * band)
            else:
                delta = (v - b) / b if b else float("nan")
                ok = abs(delta) <= band
                ch = "%+.0f%%" % (100 * delta)
                gate = "±%d%%" % round(100 * band)
            mark = "pass" if ok else "**FAIL**"
            if not ok:
                fails.append("%s: %s" % (cell, name))
            extra = ""
            if key == "good_wins":
                lo, hi = wilson(v, mv["games"])
                extra = " (%.0f-%.0f%%)" % (100 * lo, 100 * hi)
            out.append("| %s | %s | %s%s | %s | %s %s |" % (name, fmt(key, b), fmt(key, v), extra, ch, gate, mark))
        for key, name in INFO:
            out.append("| %s | %s | %s | | info |" % (name, fmt(key, mb[key]), fmt(key, mv[key])))
        out.append("")
    out.append("Gates failed: " + ("none" if not fails else "; ".join(fails)))
    out.append("")
    return out, fails


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("baseline")
    ap.add_argument("variants", nargs="+")
    ap.add_argument("--md")
    a = ap.parse_args()
    base = load(a.baseline)
    lines = ["# Momentum and sheep gates", "", "Baseline: `%s`. Each cell is compared on the seeds both runs hold." % a.baseline, ""]
    any_fail = False
    for v in a.variants:
        body, fails = compare(base, load(v), v)
        lines += body
        any_fail = any_fail or bool(fails)
    text = "\n".join(lines)
    print(text)
    if a.md:
        open(a.md, "w", encoding="utf-8").write(text + "\n")
    return 1 if any_fail else 0


if __name__ == "__main__":
    raise SystemExit(main())
