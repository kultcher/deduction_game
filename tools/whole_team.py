#!/usr/bin/env python3
"""How soon the town has worked it all out (Michael, Dec 29), from games run with tools/probes/whole_team.gd.

    python3 tools/whole_team.py DIR [DIR ...]      each DIR one version of the game, with the probe's files anywhere below it

A living good person knows the whole team when every living evil person is at the top of their list: with two left, the two they suspect most. Once
one good person is left among only evil there's nobody to tell them from, so those meetings are left out. It's
read at the end of each meeting, before the hanging, and again the first time each of them thinks afterwards. The town knows when most of them do.
Reported: when that first happens, the days left, and whether each hanging from then on was of somebody evil. Beside it, how sure people are
(70% or more), whether that lasts to the next day, how far they agree, good people hanged a game, and games with none.
A day's people aren't independent, nor are a game's days: read the counts, and compare whole games."""
import collections
import glob
import gzip
import json
import os
import sys

SURE = 0.7


def games(folder):
    """Each finished game: the probe's own files, one a game, or a sweep's probe_whole_team.jsonl.gz, which holds many."""
    files = [f for name in ("whole_team_*.jsonl", "probe_whole_team.jsonl.gz") for f in glob.glob(os.path.join(folder, "**", name), recursive=True)]
    for f in sorted(files):
        played = collections.defaultdict(list)
        with (gzip.open if f.endswith(".gz") else open)(f, "rt", encoding="utf-8") as fh:
            for line in fh:
                if line.rstrip().endswith("}"):   # the last line of a game that was cut short may not
                    r = json.loads(line)
                    played[(str(r.get("cell", "")), r["seed"])].append(r)
        for (cell, seed), rows in sorted(played.items()):
            # autoplay closes a game it gives up on as well, so the end row alone isn't enough.
            if rows[-1]["t"] == "end" and any(r["t"] == "ev" and r["type"] == "game_over" for r in rows):
                yield ("%s %d" % (cell, seed)).strip(), rows


def tops(row, k):
    others = [p for p in row["posts"]["acts"] if p in row["alive"] and p != row["who"]]
    return sorted(others, key=lambda p: -row["posts"]["acts"][p])[:k]


def knows(row):
    """Every living evil person above everyone else alive: a tie is not knowing. None for the last good person left, who has nobody innocent to tell
    them from: whatever they thought, they'd count as knowing (Codex on #1695)."""
    others = {p: x for p, x in row["posts"]["acts"].items() if p in row["alive"] and p != row["who"]}
    evil = [x for p, x in others.items() if p in row["evil"]]
    rest = [x for p, x in others.items() if p not in row["evil"]]
    if not rest:
        return None
    return bool(evil) and min(evil) > max(rest)


def read(rows):
    """{day: {who: their last thought before the meeting closed}}, {day of a hanging: {who: their first thought after it}}, {day: [(who hanged, evil?)]},
    {(day, who): first row}, the last meeting's day. A day counts once its meeting has closed, with a hanging or without one: a game can end in the morning
    when the days run out (Codex on #1695)."""
    before, after, hanged, first, latest = {}, collections.defaultdict(dict), collections.defaultdict(list), {}, {}
    evil = []   # as it stood while they were meeting: a hanging can turn somebody (the Revenant's curse), and its own row says so already
    for r in rows:
        d = r["day"]
        if r["t"] == "ev" and r["type"] in ("execution", "martyr", "no_execution"):
            who = {"execution": r["target"], "martyr": r["actor"]}.get(r["type"])   # a Martyr dies in the place of whoever was to hang
            if who:
                hanged[d].append((who, r["data"].get("align") == "evil" if r["type"] == "execution" else who in r["evil"]))
            there = r["alive"] + ([who] if who else [])
            # Whoever turned evil at an earlier hanging has no say here (Codex on #1695).
            before[d] = {w: dict(x, alive=there, evil=evil) for w, x in latest.items() if w in there and w not in evil}
        if r["t"] == "mind":
            latest[r["who"]] = r
            evil = r["evil"]
            first.setdefault((d, r["who"]), r)
            if hanged and r["thought"]:
                after[max(hanged)].setdefault(r["who"], r)
    return before, after, hanged, first, max(before, default=0)


def main():
    for folder in sys.argv[1:]:
        n, left, then, wrong, lines = 0, [], [], [], []
        day, aft, sure, agree = (collections.defaultdict(list) for _ in range(4))
        certain = collections.Counter()
        for name, rows in games(folder):
            n += 1
            before, after, hanged, first, last = read(rows)
            when = None
            for d in sorted(before):
                people = before[d]
                if len(people) < 2:   # one good person among only evil: the game is lost, and knows() says nothing
                    continue
                got = [knows(r) for r in people.values()]
                day[d] += got
                agree[d].append(collections.Counter(tops(r, 1)[0] for r in people.values()).most_common(1)[0][1] / len(people))
                if when is None and sum(got) * 2 > len(got):
                    when = d
                for w, r in people.items():
                    on = [p for p, x in r["posts"]["acts"].items() if p in r["alive"] and x >= SURE]
                    sure[d].append(len(on))
                    certain["sure"] += len(on)
                    certain["right"] += sum(p in r["evil"] for p in on)
                    nxt = first.get((d + 1, w))
                    for p in on:
                        if nxt and p in nxt["alive"]:
                            certain["asked again"] += 1
                            certain["still"] += nxt["posts"]["acts"][p] >= SURE
            for d in after:
                aft[d] += [knows(r) for r in after[d].values() if any(p in r["alive"] for p in r["evil"]) and knows(r) is not None]
            wrong.append(sum(not e for d in hanged for _, e in hanged[d]))
            if when is not None:
                left.append(last - when)
                then += [e for d in hanged if d >= when for _, e in hanged[d]]
            lines.append("  %-28s last met on Day %d; the town knew %s; hanged %s" % (name, last, "from Day %d" % when if when else "never",
                ", ".join("%s (%s, Day %d)" % (w, "evil" if e else "good", d) for d in sorted(hanged) for w, e in hanged[d]) or "nobody"))
        if not n:
            print(folder, "no finished games")
            continue
        by = lambda t, f: "  ".join("Day %d %s" % (d, f(v)) for d, v in sorted(t.items()) if v)
        print("== %s: %d games" % (folder, n))
        print("the town knew the whole living team in %d; days left then %s; hangings from then on: %d evil, %d good" % (len(left), left, sum(then), len(then) - sum(then)))
        print("who knows, end of meeting:   ", by(day, lambda v: "%d/%d" % (sum(v), len(v))))
        print("who knows, after the hanging:", by(aft, lambda v: "%d/%d" % (sum(v), len(v))))
        print("people each is 70%+ sure of: ", by(sure, lambda v: "%.1f" % (sum(v) / len(v))), "| right %d of %d, lasting %d of %d" % (certain["right"], certain["sure"], certain["still"], certain["asked again"]))
        print("share with the same top name:", by(agree, lambda v: "%.0f%%" % (100 * sum(v) / len(v))))
        print("good people hanged a game: %.1f (%s); games with none %d" % (sum(wrong) / n, wrong, wrong.count(0)))
        print("\n".join(lines))


if __name__ == "__main__":
    main()
