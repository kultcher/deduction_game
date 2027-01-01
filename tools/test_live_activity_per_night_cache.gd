## Verifies Pass 1 per-night LiveActivity caches (_route_night_cache, _monitor_crossing_cache,
## _scene_crossing_cache) match fresh uncached C# calls bit-for-bit across real deals and
## single-card drops on one night, actually record cache hits for untouched nights, and clear
## cleanly in Caches.clear_all().
##   godot --headless --path . --script res://tools/test_live_activity_per_night_cache.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")
const Caches = preload("res://workshop/caches.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Canvas = preload("res://game/workshop_canvas.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _exact_eq(a, b) -> bool:
	if typeof(a) != typeof(b):
		if (a is int or a is float) and (b is int or b is float):
			return float(a) == float(b)
		return false
	if a is Dictionary:
		if a.size() != b.size():
			return false
		for k in a:
			if not b.has(k) or not _exact_eq(a[k], b[k]):
				return false
		return true
	if a is Array:
		if a.size() != b.size():
			return false
		for i in range(a.size()):
			if not _exact_eq(a[i], b[i]):
				return false
		return true
	return a == b


func _init() -> void:
	Caches.clear_all()
	LiveActivity._per_night_stats = {"route_hits": 0, "route_misses": 0, "mon_hits": 0, "mon_misses": 0, "scene_hits": 0, "scene_misses": 0}

	var route_cases := 0
	var route_mismatches: Array = []
	var mon_cases := 0
	var mon_mismatches: Array = []
	var scene_cases := 0
	var scene_mismatches: Array = []

	# Setup only: an ordinary town and a Vindictus one, each at its second meeting with clues from two nights or more, so there's something to keep.
	var two_nights := func(g) -> Dictionary:
		var nights: Dictionary = {}
		for c in Canvas.view(g).get("cards", []):
			if int(c.get("night", -1)) >= 0 and not c.get("quoted", false) and str(c.get("kind", "")) in ["sighting", "report", "alibi", "coverage"]:
				nights[int(c.night)] = true
		return {"nights": nights.size()} if nights.size() >= 2 else {}
	var vindictus := func():
		var made = ScriptDef.default_script()
		made.demons = ["vindictus"]
		return made
	var worlds: Array = []
	for want in [["an ordinary town", Seeds.search(2, two_nights, 7, Seeds.SEEDS_FROM, 10)], ["a Vindictus town", Seeds.search(2, two_nights, 7, Seeds.SEEDS_FROM, 10, vindictus)]]:
		check(not want[1].is_empty(), "%s with clues from two nights was dealt (seed %s)" % [want[0], str(want[1].get("seed", "none"))])
		if not want[1].is_empty():
			worlds.append([want[0], want[1].g])

	for pair in worlds:
		var tag: String = pair[0]
		var g = pair[1]
		var view: Dictionary = Canvas.view(g)
		var cards: Array = view.get("cards", []).filter(func(c): return not bool(c.get("quoted", false)))
		var ids: Array = view.people.map(func(p): return p.id)
		var env: Dictionary = LiveActivity._pack_view_env(view, ids)
		var curse: Dictionary = view.get("chronology", {}).get("curse", {})
		var knowledge: Dictionary = {}

		# Collect candidate droppable night cards (at least 1 per distinct night, up to 4).
		var drop_indices: Array = []
		var seen_nights: Dictionary = {}
		for i in range(cards.size()):
			var c: Dictionary = cards[i]
			var nt: int = int(c.get("night", -1))
			if nt >= 0 and not seen_nights.has(nt) and str(c.get("kind", "")) in ["sighting", "report", "alibi", "coverage"]:
				seen_nights[nt] = true
				drop_indices.append(i)
				if drop_indices.size() >= 2:
					break

		# Warm full set first, then compare single-card drops against fresh uncached C# calls.
		var sets_to_test: Array = [cards]
		for di in drop_indices:
			var wo: Array = cards.duplicate()
			wo.remove_at(di)
			sets_to_test.append(wo)

		for si in range(sets_to_test.size()):
			var cset: Array = sets_to_test[si]
			for strict in [false, true]:
				# Compare _routes_plain (using _route_night_cache) directly against a fresh _routes_cs call.
				route_cases += 1
				var got_p: Dictionary = LiveActivity._routes_plain(view, cset, {}, knowledge, strict)
				var ref_p: Dictionary = LiveActivity._routes_cs(view, cset, {}, knowledge, strict)
				if not _exact_eq(got_p, ref_p):
					route_mismatches.append("%s set=%d strict=%s" % [tag, si, str(strict)])

			var packed: Dictionary = LiveActivity._pack_activity_cards(ids, env.homes, cset, {}, {}, curse, env.get("summon", []), env.get("face", {}), false)
			var got_m: Array = LiveActivity._build_monitor_tables_cs(view, ids, env, cset, packed)
			if not got_m.is_empty():
				var saved_mc: Dictionary = LiveActivity._monitor_crossing_cache
				LiveActivity._monitor_crossing_cache = {}
				var ref_m: Array = LiveActivity._build_monitor_tables_cs(view, ids, env, cset, packed)
				LiveActivity._monitor_crossing_cache = saved_mc
				mon_cases += 1
				if not _exact_eq(got_m, ref_m):
					mon_mismatches.append("%s set=%d" % [tag, si])

			var got_s: Array = LiveActivity._build_scene_tables_cs(view, ids, env, cset, packed)
			if not got_s.is_empty():
				var saved_sc: Dictionary = LiveActivity._scene_crossing_cache
				LiveActivity._scene_crossing_cache = {}
				var ref_s: Array = LiveActivity._build_scene_tables_cs(view, ids, env, cset, packed)
				LiveActivity._scene_crossing_cache = saved_sc
				scene_cases += 1
				if not _exact_eq(got_s, ref_s):
					scene_mismatches.append("%s set=%d" % [tag, si])

	# Also verify a synthetic multi-night call with a Monitor and a trace scene exercises monitor/scene hits
	# directly if the sampled deals had no Monitor reports.
	var syn_view := {
		"people": [
			{"id": "a", "name": "A", "home": "square", "alive": true, "haunt_count": 1},
			{"id": "b", "name": "B", "home": "market", "alive": true, "haunt_count": 1},
			{"id": "c", "name": "C", "home": "docks", "alive": true, "haunt_count": 1},
			{"id": "d", "name": "D", "home": "hill", "alive": true, "haunt_count": 1},
		],
		"evil_count": 1,
		"script_town": ["monitor", "seer", "nightwatch"],
		"script_minions": ["poisoner"],
		"script_demons": ["imp"],
		"timeline": {"deaths": {}, "executions": {}, "death_ticks": {}},
		"chronology": {},
	}
	var syn_cards: Array = [
		{"id": "m1", "kind": "report", "source": "a", "role": "monitor", "night": 1, "data": {"block": "square", "walked": true, "role": "seer"}},
		{"id": "m2", "kind": "report", "source": "a", "role": "monitor", "night": 2, "data": {"block": "market", "walked": true, "role": "seer"}},
		{"id": "s1", "kind": "sighting", "source": "b", "subject": "c", "subjects": ["c"], "block": "square", "night": 1},
		{"id": "s2", "kind": "sighting", "source": "b", "subject": "d", "subjects": ["d"], "block": "market", "night": 2},
	]
	var syn_ids: Array = ["a", "b", "c", "d"]
	var syn_env: Dictionary = LiveActivity._pack_view_env(syn_view, syn_ids)
	var syn_p0: Dictionary = LiveActivity._pack_activity_cards(syn_ids, syn_env.homes, syn_cards, {}, {}, {}, [], {}, false)
	var syn_m0: Array = LiveActivity._build_monitor_tables_cs(syn_view, syn_ids, syn_env, syn_cards, syn_p0)
	var syn_drop: Array = syn_cards.filter(func(x): return x.id != "s2")
	var syn_p1: Dictionary = LiveActivity._pack_activity_cards(syn_ids, syn_env.homes, syn_drop, {}, {}, {}, [], {}, false)
	var syn_m1: Array = LiveActivity._build_monitor_tables_cs(syn_view, syn_ids, syn_env, syn_drop, syn_p1)
	var saved_sm: Dictionary = LiveActivity._monitor_crossing_cache
	LiveActivity._monitor_crossing_cache = {}
	var syn_m1_ref: Array = LiveActivity._build_monitor_tables_cs(syn_view, syn_ids, syn_env, syn_drop, syn_p1)
	LiveActivity._monitor_crossing_cache = saved_sm
	mon_cases += 2
	if not _exact_eq(syn_m1, syn_m1_ref):
		mon_mismatches.append("synthetic_drop_s2")
	# Drop m1 on night 1 (keeping m2 on night 2) and check night 2 route hits too.
	var r0: Dictionary = LiveActivity._routes_plain(syn_view, syn_cards, {}, {}, true)
	var r1: Dictionary = LiveActivity._routes_plain(syn_view, syn_drop, {}, {}, true)
	var r1_ref: Dictionary = LiveActivity._routes_cs(syn_view, syn_drop, {}, {}, true)
	route_cases += 1
	if not _exact_eq(r1, r1_ref) or syn_m0.is_empty():
		route_mismatches.append("synthetic_drop_s2")

	# Two scenes with two traces each, a night apart: dropping a card of the second night leaves the first's crossings as they were.
	var scenes: Dictionary = syn_view.duplicate(true)
	scenes["trace_assessments"] = [{"digest": "made", "scenes": [1, 2].map(func(nt): return {"scene": "sc%d" % nt, "night": nt, "scene_block": "market", "victim_id": "d", "scene_trace_count": 2, "w1": [0.1, 0.2, 0.3, 0.4]})}]
	for cset in [syn_cards, syn_drop]:
		var sp: Dictionary = LiveActivity._pack_activity_cards(syn_ids, syn_env.homes, cset, {}, {}, {}, [], {}, false)
		var kept_s: Array = LiveActivity._build_scene_tables_cs(scenes, syn_ids, syn_env, cset, sp)
		var saved_ss: Dictionary = LiveActivity._scene_crossing_cache
		LiveActivity._scene_crossing_cache = {}
		var fresh_s: Array = LiveActivity._build_scene_tables_cs(scenes, syn_ids, syn_env, cset, sp)
		LiveActivity._scene_crossing_cache = saved_ss
		scene_cases += 1
		if kept_s.size() != 2 or not _exact_eq(kept_s, fresh_s):
			scene_mismatches.append("synthetic scenes, %d cards" % cset.size())

	# What spans nights, or belongs to two, has to survive the split (Lantern's review of #1740). Hand-made cards: each is a shape the split got wrong.
	var out_at := func(id: String, who: String, block: String, night: int) -> Dictionary:
		return {"id": id, "kind": "sighting", "source": "d", "subject": who, "subjects": [who], "block": block, "night": night}
	# Seen on every far block in one night, only a Lamplighter fits: somebody on the first night, somebody else on the second (Codex).
	var two_lamps: Array = []
	for blk in ["market", "docks", "hill"]:
		two_lamps.append(out_at.call("la_" + blk, "a", blk, 1))
	for blk in ["square", "docks", "hill"]:
		two_lamps.append(out_at.call("lb_" + blk, "b", blk, 2))
	# A Sexton's toll told with a card of another night: that night has no stolen face either.
	var faces: Dictionary = syn_view.duplicate(true)
	faces.script_minions = ["changeling"]
	faces["evil_count"] = 2
	var toll: Array = [out_at.call("f1", "a", "docks", 1), {"id": "h1", "kind": "alibi", "source": "a", "subject": "a", "night": 1}, out_at.call("f2", "b", "square", 2),
		{"id": "t1", "kind": "report", "source": "c", "role": "sexton", "night": 1, "data": {"night": 2}}]
	# A night only a quoted card speaks of.
	var quoted: Array = [out_at.call("q1", "a", "docks", 1), out_at.call("q2", "b", "docks", 2), out_at.call("q3", "c", "hill", 3).merged({"quoted": true})]
	for made in [["two Lamplighters, a night apart", syn_view, two_lamps], ["a toll told with another night's card", faces, toll], ["a night only quoted", syn_view, quoted]]:
		Caches.clear_all()
		var split: Dictionary = LiveActivity._routes_plain(made[1], made[2], {}, {}, true)
		var whole: Dictionary = LiveActivity._routes_cs(made[1], made[2], {}, {}, true)
		check(_exact_eq(split, whole), "%s: split by night, the same as together" % made[0])
	check(not LiveActivity._routes_plain(syn_view, two_lamps, {}, {}, true).okay, "and two different Lamplighters can't both be so")

	var stats: Dictionary = LiveActivity._per_night_stats.duplicate()
	Caches.clear_all()

	check(route_cases > 0 and route_mismatches.is_empty(), "routes per-night cache exact parity across %d calls%s" % [route_cases, "" if route_mismatches.is_empty() else (": " + str(route_mismatches.slice(0, 5)))])
	check(mon_cases > 0 and mon_mismatches.is_empty(), "monitor crossings cache exact parity across %d calls%s" % [mon_cases, "" if mon_mismatches.is_empty() else (": " + str(mon_mismatches.slice(0, 5)))])
	check(scene_cases > 0 and scene_mismatches.is_empty(), "scene crossings cache exact parity across %d calls%s" % [scene_cases, "" if scene_mismatches.is_empty() else (": " + str(scene_mismatches.slice(0, 5)))])
	check(int(stats.route_hits) > 0, "per-night route cache hit on untouched nights (hits=%d, misses=%d)" % [int(stats.route_hits), int(stats.route_misses)])
	check(int(stats.mon_hits) > 0, "per-night monitor crossing cache hit on untouched nights (hits=%d, misses=%d)" % [int(stats.mon_hits), int(stats.mon_misses)])
	check(int(stats.scene_hits) > 0, "per-night scene crossing cache hit on untouched nights (hits=%d, misses=%d)" % [int(stats.scene_hits), int(stats.scene_misses)])
	check(LiveActivity._route_night_cache.is_empty() and LiveActivity._monitor_crossing_cache.is_empty() and LiveActivity._scene_crossing_cache.is_empty(), "Caches.clear_all() empties all three per-night caches")
	print("INFO: scene_hits=%d scene_misses=%d" % [int(stats.scene_hits), int(stats.scene_misses)])
	print("DONE %d checks, %d failed" % [checks, fails])
	quit(0 if fails == 0 else 1)
