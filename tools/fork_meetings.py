#!/usr/bin/env python3
"""Forked meetings (narrowing and agency plan, C5; Michael, Dec 14). Mock branch only.

For each seed, play the bot once (A) with logs, then for each day the bot presented a case at the
meeting, replay the same seed with that day's meeting presentation skipped (B, --skip-present-day,
stopped after that day). The game is identical up to the presentation (checked by state digests),
so that day's meeting is the only thing compared: every vote tally, the block, the hanging, and
each good voter's margin on nominations both runs held.

  python3 tools/fork_meetings.py --godot godot --seeds 100000:100010 --npcs 7 --out DIR
Writes DIR/forks.jsonl (one row per forked meeting) and prints a summary.
"""
import argparse, json, os, subprocess, sys
from collections import defaultdict


def run(godot, seed, npcs, logdir, extra):
    cmd = [godot, "--headless", "--path", ".", "--script", "res://tools/autoplay.gd", "--", "--seed", str(seed),
           "--games", "1", "--npcs", str(npcs), "--dynamic", "--log-dir", logdir] + extra
    subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=3600)
    path = os.path.join(logdir, "active", "case_%d.jsonl" % seed)
    if not os.path.exists(path):
        return None
    return [json.loads(l) for l in open(path, encoding="utf-8") if l.strip()]


def meeting_presents(ev):
    """Days with a meeting presentation: a 'present' command made in the evening."""
    days = []
    for e in ev:
        if e["type"] == "player_command" and str(e["data"].get("cmd", "")).startswith("present ") and e.get("phase") == "Evening":
            if e["day"] not in days:
                days.append(e["day"])
    return days


def first_present_seq(ev, day):
    """The first log entry of the day's first meeting presentation. A player_command entry is
    written after the events it caused, so cut at the entry just after the previous command."""
    prev = 0
    for e in ev:
        if e["type"] == "player_command":
            if e["day"] == day and e.get("phase") == "Evening" and str(e["data"].get("cmd", "")).startswith("present "):
                return prev + 1
            prev = e["seq"]
    return None


def digests(ev, upto):
    return [e["data"] for e in ev if e["type"] == "state_digest" and e["seq"] < upto]


def day_meeting(ev, day):
    tallies = [e["data"] for e in ev if e["type"] == "vote_tally" and e["day"] == day]
    hanged = [e["target"] for e in ev if e["type"] == "execution" and e["day"] == day]
    return tallies, (hanged[0] if hanged else "")


def compare(a_ev, b_ev, day, seed, good_ids):
    ta, ha = day_meeting(a_ev, day)
    tb, hb = day_meeting(b_ev, day)
    by_a = {t["nominee"]: t for t in ta}
    by_b = {t["nominee"]: t for t in tb}
    common = [n for n in by_a if n in by_b]
    voter_flips = 0
    margin_deltas = []
    for n in common:
        pa, pb = by_a[n].get("voter_parts", {}), by_b[n].get("voter_parts", {})
        for v in pa:
            if v in pb:
                margin_deltas.append(pa[v]["margin"] - pb[v]["margin"])
                voter_flips += int(pa[v]["yes"] != pb[v]["yes"])
    return {"seed": seed, "day": day, "hanged_with": ha, "hanged_without": hb, "hanging_changed": ha != hb,
            "hanged_with_good": ha in good_ids if ha else None, "hanged_without_good": hb in good_ids if hb else None,
            "nominees_with": [t["nominee"] for t in ta], "nominees_without": [t["nominee"] for t in tb],
            "same_nominations": [t["nominee"] for t in ta] == [t["nominee"] for t in tb],
            "outcomes_with": {n: by_a[n]["outcome"] for n in by_a}, "outcomes_without": {n: by_b[n]["outcome"] for n in by_b},
            "common": common, "voter_flips": voter_flips,
            "mean_margin_delta": (sum(margin_deltas) / len(margin_deltas)) if margin_deltas else None,
            "votes_compared": len(margin_deltas),
            # Step 3 (Lantern): who nominated whom in each run, each ballot as cast, and per nominator
            # what they nominated with and without the case, so rows join to I4 by seed/day/nominator.
            "nominations_detail_with": [_nom(t) for t in ta], "nominations_detail_without": [_nom(t) for t in tb],
            "nominator_changes": _nominator_changes(ta, tb)}


def _nom(t):
    return {"nominee": t["nominee"], "by": t.get("by", ""), "outcome": t.get("outcome", ""),
            "yes": list(t.get("yes", [])), "no": list(t.get("no", []))}


def _nominator_changes(ta, tb):
    wa, wb = defaultdict(list), defaultdict(list)
    for t in ta:
        wa[t.get("by", "")].append(t["nominee"])
    for t in tb:
        wb[t.get("by", "")].append(t["nominee"])
    out = []
    for who in sorted(set(wa) | set(wb)):
        if wa.get(who, []) != wb.get(who, []):
            out.append({"nominator": who, "with": wa.get(who, []), "without": wb.get(who, [])})
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--godot", default="godot")
    ap.add_argument("--seeds", required=True)
    ap.add_argument("--npcs", type=int, default=7)
    ap.add_argument("--out", required=True)
    a = ap.parse_args()
    s0, s1 = (int(x) for x in a.seeds.split(":"))
    os.makedirs(a.out, exist_ok=True)
    rows_path = os.path.join(a.out, "forks.jsonl")
    # Resume: skip forks already written, and reuse a finished A log (a killed run leaves both behind).
    done = set()
    if os.path.exists(rows_path):
        done = {(r["seed"], r["day"]) for r in (json.loads(l) for l in open(rows_path, encoding="utf-8") if l.strip())}
    with open(rows_path, "a", encoding="utf-8") as fh:
        for seed in range(s0, s1):
            a_path = os.path.join(a.out, "A_%d" % seed, "active", "case_%d.jsonl" % seed)
            a_ev = None
            if os.path.exists(a_path):
                a_ev = [json.loads(l) for l in open(a_path, encoding="utf-8") if l.strip()]
                if not a_ev or a_ev[-1]["type"] != "case_summary":
                    a_ev = None
            if a_ev is None:
                a_ev = run(a.godot, seed, a.npcs, os.path.join(a.out, "A_%d" % seed), [])
            if a_ev is None:
                print("seed %d: no log" % seed, flush=True)
                continue
            grim = next((e for e in a_ev if e["type"] == "grimoire"), None)
            good_ids = {p["id"] for p in grim["data"]["npcs"] if p.get("align") == "good"} if grim else set()
            for day in meeting_presents(a_ev):
                if (seed, day) in done:
                    continue
                b_ev = run(a.godot, seed, a.npcs, os.path.join(a.out, "B_%d_%d" % (seed, day)),
                           ["--skip-present-day", str(day), "--stop-after-day", str(day)])
                if b_ev is None:
                    continue
                cut = first_present_seq(a_ev, day)
                same_prefix = digests(a_ev, cut) == digests(b_ev, cut)
                row = compare(a_ev, b_ev, day, seed, good_ids)
                row["same_prefix"] = same_prefix
                fh.write(json.dumps(row) + "\n")
                fh.flush()
                print("seed %d day %d: prefix %s, hanged %s -> %s, nominations %s, voter flips %d" % (
                    seed, day, "same" if same_prefix else "DIVERGED", row["hanged_without"] or "-", row["hanged_with"] or "-",
                    "same" if row["same_nominations"] else "differ", row["voter_flips"]), flush=True)
    summarize(rows_path)


def summarize(path):
    rows = [json.loads(l) for l in open(path, encoding="utf-8") if l.strip()]
    ok = [r for r in rows if r["same_prefix"]]
    print("\n%d forked meetings (%d with an identical prefix)" % (len(rows), len(ok)))
    if not ok:
        return
    changed = [r for r in ok if r["hanging_changed"]]
    print("hanging changed by the case: %d of %d" % (len(changed), len(ok)))
    print("  evil hanged only with the case: %d; good hanged only with the case: %d" % (
        sum(1 for r in changed if r["hanged_with"] and r["hanged_with_good"] is False),
        sum(1 for r in changed if r["hanged_with"] and r["hanged_with_good"] is True)))
    print("same nominations both ways: %d of %d" % (sum(1 for r in ok if r["same_nominations"]), len(ok)))
    flips = sum(r["voter_flips"] for r in ok)
    comp = sum(r["votes_compared"] for r in ok)
    print("good votes compared on shared nominations: %d; flipped by the case: %d" % (comp, flips))


def recheck(out):
    """Recompute every row from the logs already in OUT (no games played)."""
    rows = []
    for name in sorted(os.listdir(out)):
        if not name.startswith("B_"):
            continue
        _, seed, day = name.split("_")
        seed, day = int(seed), int(day)
        load = lambda d: [json.loads(l) for l in open(os.path.join(out, d, "active", "case_%d.jsonl" % seed), encoding="utf-8") if l.strip()]
        a_ev, b_ev = load("A_%d" % seed), load(name)
        grim = next((e for e in a_ev if e["type"] == "grimoire"), None)
        good_ids = {p["id"] for p in grim["data"]["npcs"] if p.get("align") == "good"} if grim else set()
        cut = first_present_seq(a_ev, day)
        row = compare(a_ev, b_ev, day, seed, good_ids)
        row["same_prefix"] = digests(a_ev, cut) == digests(b_ev, cut)
        rows.append(row)
    path = os.path.join(out, "forks.jsonl")
    with open(path, "w", encoding="utf-8") as fh:
        for r in rows:
            fh.write(json.dumps(r) + "\n")
    summarize(path)


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "--summary":
        summarize(sys.argv[2])
    elif len(sys.argv) > 1 and sys.argv[1] == "--recheck":
        recheck(sys.argv[2])
    else:
        main()
