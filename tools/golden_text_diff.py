#!/usr/bin/env python3
"""Shows that a change of wording moved golden in its wording only. For a change that renames people or places (Dec 26), where golden_diff.py says
"different" because the captures store the names, and hashes of texts that hold them.

  python3 tools/golden_text_diff.py BASELINE_DIR CANDIDATE_DIR "Isolde=Isobel" "Hollis=Howell" ...

It swaps each old text for its new one in the baseline, then compares record by record, and sorts what's left into:
  card ids      some card ids end in a hash of the card's text. Each old id is paired with the new one at the same place in a record's list of owned
                cards, and swapped too. The pairs are printed.
  fingerprints  connections' rebuild_known: a hash of each card a belief was built from.
  order         a list with the same things in another order: ids are sorted, and a new hash sorts elsewhere.
  rounding      numbers under ROUNDING apart: the same cards added up in that other order.
  OTHER         anything else. The change did more than change the wording. Exits 1.
"engine" (timings and counters) is skipped, as golden_diff.py does.
"""
import collections
import glob
import gzip
import json
import os
import re
import sys

ROUNDING = 1e-12
MISSING = object()


def records(directory, name):
	path = os.path.join(directory, name)
	if os.path.exists(path + ".gz"):
		with gzip.open(path + ".gz", "rt", encoding="utf-8", newline="") as f:
			return f.read().splitlines()
	with open(path, encoding="utf-8", newline="") as f:
		return f.read().splitlines()


def number(x):
	return isinstance(x, (int, float)) and not isinstance(x, bool)


def differences(a, b, path=()):
	"""(path, old, new) for each difference, stopping at a list that's only reordered."""
	if isinstance(a, dict) and isinstance(b, dict):
		for k in sorted(a.keys() | b.keys()):
			if k != "engine":
				yield from differences(a.get(k, MISSING), b.get(k, MISSING), path + (k,))
	elif isinstance(a, list) and isinstance(b, list) and len(a) == len(b):
		if a != b and sorted(map(repr, a)) == sorted(map(repr, b)):
			yield path, a, b
		else:
			for i, (x, y) in enumerate(zip(a, b)):
				yield from differences(x, y, path + (i,))
	elif a is MISSING or b is MISSING or a != b:
		yield path, a, b


def kind(path, a, b):
	if "rebuild_known" in path and number(a) and number(b):
		return "fingerprints"
	if isinstance(a, list) and isinstance(b, list) and len(a) == len(b):
		return "order"
	if number(a) and number(b) and abs(a - b) < ROUNDING:
		return "rounding"
	return "OTHER"


def swapper(pairs):
	if not pairs:
		return lambda text: text
	rx = re.compile("|".join(re.escape(k) for k in sorted(pairs, key=len, reverse=True)))
	return lambda text: rx.sub(lambda m: pairs[m[0]], text)


def card_ids(old, new):
	pairs = {}
	for x, y in zip(old, new):
		if x == y:
			continue
		a, b = json.loads(x).get("owned", []), json.loads(y).get("owned", [])
		if len(a) != len(b):
			continue
		for p, q in zip(map(str, a), map(str, b)):
			if p != q and p.rpartition(":")[0] == q.rpartition(":")[0]:
				pairs[p.rpartition(":")[2]] = q.rpartition(":")[2]
	return pairs


def main(argv):
	if len(argv) < 4 or any("=" not in p for p in argv[3:]):
		sys.exit(__doc__)
	# As JSON writes it inside a string, so a quote or an accent still matches.
	words = swapper({k: json.dumps(v, ensure_ascii=False)[1:-1] for k, v in (p.split("=", 1) for p in argv[3:])})
	names = sorted({os.path.basename(p).removesuffix(".gz") for p in glob.glob(os.path.join(argv[1], "seed_*.jsonl*"))})
	bad = 0 if names else 1
	for name in names:
		old = [words(line) for line in records(argv[1], name)]
		new = records(argv[2], name)
		ids = card_ids(old, new)
		swap = swapper(ids)
		found, shown, most = collections.Counter(), [], 0.0
		if len(old) != len(new):
			found["OTHER"] += 1
			shown.append("%d records became %d" % (len(old), len(new)))
		for i, (x, y) in enumerate(zip(old, new)):
			x = swap(x)
			if x == y:
				continue
			for path, a, b in differences(json.loads(x), json.loads(y)):
				k = kind(path, a, b)
				found[k] += 1
				if k == "rounding":
					most = max(most, abs(a - b))
				elif k == "OTHER" and len(shown) < 5:
					shown.append("record %d, %s: %.100r -> %.100r" % (i, "/".join(map(str, path)), a, b))
		bad += found["OTHER"]
		print("%s: %d records, %s%s" % (name, len(new), dict(found) or "identical", ", largest rounding %.1e" % most if most else ""))
		for k, v in ids.items():
			print("    card id %s -> %s" % (k, v))
		for line in shown:
			print("    OTHER " + line)
	print("DIFFERENT: %d differences beyond the wording" % bad if bad else "OK: only the wording differs")
	return 1 if bad else 0


if __name__ == "__main__":
	sys.exit(main(sys.argv))
