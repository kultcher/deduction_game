## C1a (agency review step 2, Michael, Dec 14; never merges): the Merrin/Hollis overlap of
## playtest 73881, rebuilt on real deals. A sober good Dowser reads one evil among {M, H} on day 1
## and one among {M, X, Y, Z} on day 2, where M is really evil ("Merrin explains both"). Both
## readings reach a good listener through the real delivery path, after the Dowser's public claim.
## Prints the listener's chance for M, H and X/Y/Z, and where each comes from (agency_judge.gd),
## with both readings, the first alone, and the second alone. Arms: 7 or 10 NPCs, Poisoner on the
## script or not. The "at least one" and more-often-broken arms need judge changes on this branch.
##   godot --headless --path . --script res://tools/experiments/c1a_merrin_hollis.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const Judge = preload("res://tools/probes/agency_judge.gd")
const Caches = preload("res://workshop/caches.gd")


func _init() -> void:
	for npcs in [7, 10]:
		for poison in [false, true]:
			_arm(npcs, poison)
	quit(0)


func _arm(npcs: int, poison: bool) -> void:
	var make := func():
		var sc = ScriptDef.default_script()
		sc.forced = ["dowser"]
		if poison:
			sc.forced.append("poisoner")
		else:
			sc.minions.erase("poisoner")
		sc.secrets = ["unrequited"]  # no Delusional or Marked: the counts are the only doubt
		return sc
	# Five deals per arm. Each deal is dealt again for each arm ("none" then "both"), so the two
	# readings are the only difference.
	var start: int = Seeds.SEEDS_FROM
	var deals: int = 0
	var sum_m := 0.0
	var sum_h := 0.0
	while deals < 5 and start < Seeds.SEEDS_FROM + 120:
		var probe := Seeds.search_deal(func(g): return _cast(g.w), npcs, start, Seeds.SEEDS_FROM + 120 - start, make)
		if probe.is_empty():
			break
		start = int(probe.seed) + 1
		var got: Dictionary = {}
		for which in ["none", "both"]:
			Caches.clear_all()
			var found := Seeds.search_deal(func(g): return _cast(g.w), npcs, int(probe.seed), 1, make)
			if found.is_empty():
				break
			var r := _play(found, which)
			if r.is_empty():
				break
			got[which] = r
		if got.size() < 2:
			continue
		deals += 1
		var dm: float = got.both.m.posterior - got.none.m.posterior
		var dh: float = got.both.h.posterior - got.none.h.posterior
		sum_m += dm
		sum_h += dh
		var rest_n: Array = [got.none.x.posterior, got.none.y.posterior] + ([got.none.z.posterior] if got.none.z.posterior >= 0.0 else [])
		var rest_b: Array = [got.both.x.posterior, got.both.y.posterior] + ([got.both.z.posterior] if got.both.z.posterior >= 0.0 else [])
		var mean := func(a: Array) -> float: return a.reduce(func(s, v): return s + v, 0.0) / max(1, a.size())
		print("ABS %d NPCs, Poisoner %s, seed %d: none M %.3f H %.3f rest %.3f | both M %.3f H %.3f rest %.3f" % [npcs, "yes" if poison else "no", probe.seed,
			got.none.m.posterior, got.none.h.posterior, mean.call(rest_n), got.both.m.posterior, got.both.h.posterior, mean.call(rest_b)])
		print("DELTA %d NPCs, Poisoner %s, seed %d: M %+.2f (%.2f->%.2f)  H %+.2f (%.2f->%.2f)" % [npcs, "yes" if poison else "no", probe.seed,
			dm, got.none.m.posterior, got.both.m.posterior, dh, got.none.h.posterior, got.both.h.posterior])
	if deals > 0:
		print("MEAN %d NPCs, Poisoner %s over %d deals: M %+.3f  H %+.3f" % [npcs, "yes" if poison else "no", deals, sum_m / deals, sum_h / deals])


## A deal with a sober good Dowser, one evil M, and at least five other good souls for H, X, Y,
## Z and the listener.
func _cast(w) -> Dictionary:
	var dw = w.living_with_role("dowser")
	if dw == null or dw.is_evil() or dw.poisoned:
		return {}
	var evil: Array = w.evil_team().filter(func(e): return e.alive)
	# Good souls who register good (no Marked), so the honest counts are exactly one each day.
	var good: Array = w.living_good().filter(func(p): return p != dw and not w.registers_evil(p))
	if evil.is_empty() or good.size() < 4:
		return {}
	# 7 NPCs: the second group is {M, X, Y}; 10 NPCs: {M, X, Y, Z}.
	var z = good[4] if good.size() >= 5 else null
	return {"dw": dw, "m": evil[0], "h": good[0], "x": good[1], "y": good[2], "z": z, "l": good[3] if z == null else good[4]}


func _play(f: Dictionary, which: String) -> Dictionary:
	var g = f.g
	var w = g.w
	var dw = f.dw
	var groups := [[f.m, f.h], [f.m, f.x, f.y] + ([f.z] if f.z != null else [])]
	var others: Array = w.living_good().filter(func(p): return not (p in [dw, f.h, f.x, f.y, f.z, f.l]))
	var victim = others[0] if not others.is_empty() else null
	w.scripted = {"kills": {1: victim.id if victim != null else ""}, "poison": {}}
	var entries: Array = []
	for day_i in [0, 1]:
		w.phase = C.AFTERNOON
		for p in w.npcs:
			p.loc = "well" if p == dw or p in groups[day_i] else "smithy"
		dw.dowsed_day = -1  # read again here, at the placed site, even if the day's own reading is in
		w._day_gifts()
		var last = dw.info_log.back() if not dw.info_log.is_empty() else {}
		var want: Array = groups[day_i].map(func(p): return p.id)
		want.sort()
		var got: Array = last.get("data", {}).get("group", []).duplicate()
		got.sort()
		if last.is_empty() or last.get("role", "") != "dowser" or int(last.data.count) != 1 or got != want:
			var who: Array = groups[day_i].map(func(p): return "%s(%s%s%s%s)" % [p.id, p.role, " EVIL" if p.is_evil() else "", " alive" if p.alive else " dead", " regs" if w.registers_evil(p) else ""])
			print("  setup: day %d reading %s; group %s; secret mods %s" % [w.day, str(last.get("data", {})), str(who), str(w.npcs.filter(func(p): return str(p.secret_mod) != "").map(func(p): return p.id + ":" + str(p.secret_mod)))])
			return {}
		entries.append(last)
		if day_i == 0:
			w.resolve_night()
			if w.game_over:
				return {}
			w.start_new_day()
	# The Dowser claims in public (the meeting's own step), then tells the listener its readings.
	load("res://sim/mind_meeting.gd")._go_public(w, dw, [], [], false)
	var told: Array = {"none": [], "both": entries, "first": [entries[0]], "second": [entries[1]]}[which]
	for e in told:
		Mind.apply_info(w, f.l, dw, e, Mind.heard_weight(f.l, dw))
	g._workshop_evaluations.erase(f.l.id + ":good")
	w.defer_beliefs = false
	Mind.refresh_beliefs(w, f.l, " (c1a)")
	var rows: Dictionary = Judge.judge_rows(g, f.l.id)
	if rows.is_empty():
		return {}
	var zrow: Dictionary = rows.get(f.z.id, {"posterior": -1.0}) if f.z != null else {"posterior": -1.0}
	for k in ["m", "h", "x", "y"]:
		if not rows.has(f[k].id):
			print("  %s (%s) not judged: alive %s" % [k, f[k].id, f[k].alive])
			return {}
	return {"m": rows[f.m.id], "h": rows[f.h.id], "x": rows[f.x.id], "y": rows[f.y.id], "z": zrow}
