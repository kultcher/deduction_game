## C1c (Michael's question via Seneschal, Dec 14; never merges): does group size change what one
## Dowser reading does to a listener, and what would a yes/no Dowser ("at least one evil" or "none")
## do instead of an exact count? A sober good Dowser reads one group on day 1, of 2 to 5 people,
## holding either one evil (count 1) or none (count 0). The reading reaches a good listener through
## the real delivery path, after the Dowser's public claim. Prints the listener's change in chance,
## against hearing nothing, for the evil member and for the good members of the group.
## Run once as is (exact count) and once with DOWSER_YESNO=1 (none / at least one).
##   godot --headless --path . --script res://tools/experiments/c1c_group_size.gd -- [--poison]
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const Judge = preload("res://tools/probes/agency_judge.gd")
const Caches = preload("res://workshop/caches.gd")

const SIZES := [2, 3, 4, 5]
const DEALS := 5
var poison := false
# Counts to read: 1 (one evil), 0 (none), and with --two, 2 (two evil; groups of 3 or more).
var counts: Array = [1, 0]


func _init() -> void:
	poison = "--poison" in OS.get_cmdline_user_args()
	if "--two" in OS.get_cmdline_user_args():
		counts = [2]
	if "--zero" in OS.get_cmdline_user_args():
		counts = [0]
	var make := func():
		var sc = ScriptDef.default_script()
		sc.forced = ["dowser"]
		if poison:
			sc.forced.append("poisoner")
		else:
			sc.minions.erase("poisoner")
		sc.secrets = ["unrequited"]  # no Delusional or Marked: the count is the only doubt
		return sc
	# sums[content][size] = {m, good, n}
	var sums: Dictionary = {}
	for c in counts:
		sums[c] = {}
	for c in sums:
		for k in SIZES:
			sums[c][k] = {"m": 0.0, "good": 0.0, "n": 0}
	var start: int = Seeds.SEEDS_FROM
	var deals: int = 0
	while deals < DEALS and start < Seeds.SEEDS_FROM + 200:
		var probe := Seeds.search_deal(func(g): return _cast(g.w), 10, start, Seeds.SEEDS_FROM + 200 - start, make)
		if probe.is_empty():
			break
		start = int(probe.seed) + 1
		var base := _run(int(probe.seed), make, -1, 0)
		if base.is_empty():
			continue
		var ok := true
		var got: Dictionary = {}
		for c in counts:
			for k in SIZES:
				if k <= c:
					continue
				var r := _run(int(probe.seed), make, c, k)
				if r.is_empty():
					ok = false
					break
				got["%d:%d" % [c, k]] = r
			if not ok:
				break
		if not ok:
			continue
		deals += 1
		for key in got:
			var c: int = int(key.get_slice(":", 0))
			var k: int = int(key.get_slice(":", 1))
			var r: Dictionary = got[key]
			var dg := 0.0
			for id in r.good_ids:
				dg += r.rows[id].posterior - base.rows[id].posterior
			dg /= max(1, r.good_ids.size())
			var dm := 0.0
			for id in r.evil_ids:
				dm += r.rows[id].posterior - base.rows[id].posterior
			dm /= max(1, r.evil_ids.size())
			sums[c][k].m += dm
			sums[c][k].good += dg
			sums[c][k].n += 1
			if c == 0:
				# How sure the listener is that the reading is true: each member's chance of being good,
				# and the expected number of evil in the group (their summed chances; 0 if fully believed).
				var sum_after := 0.0
				var sum_before := 0.0
				for id in r.good_ids:
					sum_after += r.rows[id].posterior
					sum_before += base.rows[id].posterior
				print("ABS seed %d size %d: expected evil in group %.3f -> %.3f; Dowser's evil chance %.3f -> %.3f" % [probe.seed, k, sum_before, sum_after, base.rows[r.dw_id].posterior, r.rows[r.dw_id].posterior])
			print("DELTA seed %d count %d size %d: evil members %+.3f, good members %+.3f (mean of %d)" % [probe.seed, c, k, dm, dg, r.good_ids.size()])
	print("MODE %s, Poisoner %s, %d deals" % ["yes/no" if OS.get_environment("DOWSER_YESNO") == "1" else "exact", "yes" if poison else "no", deals])
	for c in counts:
		for k in SIZES:
			var s: Dictionary = sums[c][k]
			if s.n > 0:
				print("MEAN count %d size %d: evil members %+.3f, good members %+.3f" % [c, k, s.m / s.n, s.good / s.n])
	quit(0)


## A deal with a sober good Dowser, an evil M, and at least six other good souls who register good:
## five for the largest all-good group, and the listener.
func _cast(w) -> Dictionary:
	var dw = w.living_with_role("dowser")
	if dw == null or dw.is_evil() or dw.poisoned:
		return {}
	var evil: Array = w.evil_team().filter(func(e): return e.alive)
	var good: Array = w.living_good().filter(func(p): return p != dw and not w.registers_evil(p))
	if evil.size() < 2 or good.size() < 6:
		return {}
	return {"dw": dw, "m": evil[0], "m2": evil[1], "good": good.slice(0, 5), "l": good[5]}


## Deal the seed again and play one reading: count c (1: M plus k-1 good; 0: k good) over a group
## of size k. c < 0 is the baseline: the Dowser goes public but the listener hears no reading.
func _run(seed: int, make: Callable, c: int, k: int) -> Dictionary:
	Caches.clear_all()
	var found := Seeds.search_deal(func(g): return _cast(g.w), 10, seed, 1, make)
	if found.is_empty():
		return {}
	var g = found.g
	var w = g.w
	var dw = found.dw
	var group: Array = []
	if c == 2:
		group = [found.m, found.m2] + found.good.slice(0, k - 2)
	elif c == 1:
		group = [found.m] + found.good.slice(0, k - 1)
	elif c == 0:
		group = found.good.slice(0, k)
	var entry: Dictionary = {}
	if c >= 0:
		w.phase = C.AFTERNOON
		for p in w.npcs:
			p.loc = "well" if p == dw or p in group else "smithy"
		dw.dowsed_day = -1
		w._day_gifts()
		entry = dw.info_log.back() if not dw.info_log.is_empty() else {}
		var want: Array = group.map(func(p): return p.id)
		want.sort()
		var got: Array = entry.get("data", {}).get("group", []).duplicate()
		got.sort()
		if entry.is_empty() or entry.get("role", "") != "dowser" or int(entry.data.count) != c or got != want:
			print("  setup: reading %s, wanted count %d of %s" % [str(entry.get("data", {})), c, str(want)])
			return {}
	load("res://sim/mind_meeting.gd")._go_public(w, dw, [], [], false)
	if c >= 0:
		Mind.apply_info(w, found.l, dw, entry, Mind.heard_weight(found.l, dw))
	g._workshop_evaluations.erase(found.l.id + ":good")
	w.defer_beliefs = false
	Mind.refresh_beliefs(w, found.l, " (c1c)")
	var rows: Dictionary = Judge.judge_rows(g, found.l.id)
	var ids: Array = [found.m.id, found.m2.id, dw.id] + found.good.map(func(p): return p.id)
	for id in ids:
		if not rows.has(id):
			print("  %s not judged" % id)
			return {}
	var good_ids: Array = group.filter(func(p): return not p.is_evil()).map(func(p): return p.id)
	var evil_ids: Array = group.filter(func(p): return p.is_evil()).map(func(p): return p.id)
	return {"rows": rows, "m_id": found.m.id, "good_ids": good_ids, "evil_ids": evil_ids, "dw_id": dw.id}
