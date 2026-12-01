#!/usr/bin/env python3
"""Pick one CI shard's suites for a pull request, balanced by recorded time.

Usage: python3 tools/ci_pick_suites.py --shard 1 --shards 4 tools/ci_fast_suites.txt [tools/ci_slow_suites.txt]

Reads each list (one suite per line; '#' comments and blank lines ignored), looks up each suite's
time in tools/ci_suite_times.txt ("<suite> <seconds>" per line), and deals the suites out
longest first, each to the shard with the least time so far. Every shard computes the same deal,
so they agree without talking. A suite with no recorded time counts as DEFAULT_SECONDS.

Main and the nightly run don't use this: they keep their own split in ci.yml (Michael, Dec 1:
main unchanged).
"""
import argparse
import os

DEFAULT_SECONDS = 15.0
TIMES = os.path.join(os.path.dirname(os.path.abspath(__file__)), "ci_suite_times.txt")


def read_list(path):
    out = []
    with open(path) as fh:
        for line in fh:
            name = line.split("#", 1)[0].strip()
            if name:
                out.append(name)
    return out


def read_times(path):
    times = {}
    if os.path.exists(path):
        with open(path) as fh:
            for line in fh:
                parts = line.split("#", 1)[0].split()
                if len(parts) == 2:
                    times[parts[0]] = float(parts[1])
    return times


def deal(suites, times, shards):
    """Longest first, each to the least-loaded shard; ties broken by name and shard number."""
    load = [0.0] * shards
    picked = [[] for _ in range(shards)]
    order = sorted(set(suites), key=lambda s: (-times.get(s, DEFAULT_SECONDS), s))
    for s in order:
        i = min(range(shards), key=lambda k: (load[k], k))
        picked[i].append(s)
        load[i] += times.get(s, DEFAULT_SECONDS)
    return picked, load


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--shard", type=int, required=True, help="1-based shard number")
    ap.add_argument("--shards", type=int, default=4)
    ap.add_argument("--summary", action="store_true", help="print every shard's estimated time instead")
    ap.add_argument("lists", nargs="+")
    args = ap.parse_args()
    suites = []
    for path in args.lists:
        suites += read_list(path)
    picked, load = deal(suites, read_times(TIMES), args.shards)
    if args.summary:
        for i, (p, t) in enumerate(zip(picked, load), 1):
            print(f"shard {i}: {len(p)} suites, ~{t / 60:.1f} min")
        return
    print(" ".join(sorted(picked[args.shard - 1])))


if __name__ == "__main__":
    main()
