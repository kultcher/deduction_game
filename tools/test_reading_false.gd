## A heard reading the listener may know is false (SourceDoubt.reading_false_share, Beadle's
## "readings proven false"; Michael, Dec 6), through the sim's LieGuilt.reading_false and the
## game's hook. A good listener X hears A's first-night Archivist reading "one of X and Y is a
## Minion" where Y died to the Demon: X knows it is good, and a Demon victim is good in 95% of
## worlds, so the reading is all but proven false; the honest share is the judge's own broken
## branch for A. The same reading naming X and the soul X suspects most isn't proven.
##   godot --headless --path . --script res://tools/test_reading_false.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Social = preload("res://sim/social.gd")
const Mind = preload("res://sim/mind.gd")
const LieGuilt = preload("res://sim/lie_guilt.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Caches = preload("res://workshop/caches.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	_main()
	print("Reading false: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _main() -> void:
	# The second day's meeting: a good listener X, a Demon victim Y, a living teller A with no
	# gift claimed (so the reading claims no second gift), and a living stranger Z.
	var found: Dictionary = Seeds.search(2, func(g):
		var w = g.w
		var ys: Array = w.npcs.filter(func(m): return not m.alive and m.death_cause == "demon")
		var minions: Array = w.npcs.filter(func(m): return m.is_evil() and m.id != w.demon_id)
		if ys.is_empty() or minions.is_empty():
			return {}
		var goods: Array = w.living_good()
		goods.sort_custom(func(a, b): return a.id < b.id)
		for x in goods:
			var plan: Dictionary = g._workshop_plans.get(x.id + ":good", {})
			if plan.is_empty() or not plan.get("ready", false):
				continue
			# No gift the listener has heard it claim or read: the reading claims no second one.
			var claimed: Array = plan.prepared.view.cards.filter(func(c): return str(c.get("kind", "")) in ["claim", "report"]).map(func(c): return str(c.get("source", "")))
			var cands: Array = w.npcs.filter(func(m): return m.alive and m != x and Mind.susp(x, m.id) < 0.35 and m.role != "archivist" and not m.id in claimed)
			cands.sort_custom(func(a, b): return a.id < b.id)
			# The control: the living soul it suspects most, whom a reading may well be right about.
			var others: Array = w.npcs.filter(func(m): return m.alive and m != x and not cands.slice(0, 1).has(m))
			others.sort_custom(func(a, b): return Mind.susp(x, a.id) > Mind.susp(x, b.id) or (Mind.susp(x, a.id) == Mind.susp(x, b.id) and a.id < b.id))
			if not cands.is_empty() and not others.is_empty() and Mind.susp(x, others[0].id) >= 0.2:
				return {"x": x.id, "y": ys[0].id, "a": cands[0].id, "z": others[0].id, "role": minions[0].role}
		return {})
	check(not found.is_empty(), "found a listener, a Demon victim, a teller with no gift claimed, and a suspect")
	if found.is_empty():
		return
	var g = found.g
	var w = g.w
	var x = w.by_id[found.x]
	var a = w.by_id[found.a]
	var entry: Dictionary = {"day": 0, "phase": 3, "role": "archivist", "data": {"pair": [x.id, found.y], "role": found.role}, "text": "test"}
	var stranger: Dictionary = {"day": 0, "phase": 3, "role": "archivist", "data": {"pair": [x.id, found.z], "role": found.role}, "text": "test"}
	Mind.flush_beliefs(w)
	# Before it's told: the card is built from the entry.
	var pre: Dictionary = LieGuilt.reading_false(w, x, a.id, entry)
	check(not pre.is_empty() and float(pre.p_false) >= 0.9, "naming me and the Demon's victim: all but proven false (%s)" % [pre])
	check(not pre.is_empty() and float(pre.honest_share) > 0.0 and float(pre.honest_share) < 1.0, "an honest share remains: a broken gift, or the victim Marked (%s)" % [pre])
	var open: Dictionary = LieGuilt.reading_false(w, x, a.id, stranger)
	check(not open.is_empty() and float(open.p_false) < 0.9, "naming me and the one I suspect most: not proven (%s)" % [open])
	var nw: Dictionary = {"day": 0, "phase": 3, "role": "nightwatch", "data": {"block": "square", "seen": [x.id]}}
	check(LieGuilt.reading_false(w, x, a.id, nw).is_empty(), "a Night Watch list stays on the sighting path")
	# Told: the plan's own copy, and the judge's own number for the teller.
	Social._deliver(w, a, x, {"kind": "reading", "entry": entry, "about": "", "from": a.id, "key": "reading:0:archivist:test"})
	Mind.flush_beliefs(w)
	var post: Dictionary = LieGuilt.reading_false(w, x, a.id, entry)
	check(not post.is_empty() and absf(float(post.p_false) - float(pre.p_false)) < 0.05 and absf(float(post.honest_share) - float(pre.honest_share)) < 0.05,
		"heard, the plan's copy agrees with the built card (%s against %s)" % [post, pre])
	var plan: Dictionary = g._workshop_plans.get(x.id + ":good", {})
	Caches.clear_all()
	var bare: Dictionary = plan.prepared.case.duplicate(true)
	bare.cards = []
	var judged: float = float(CaseEval.evaluate(plan.prepared.view, bare, plan.prepared.listener).get("people", {}).get(a.id, {}).get("posterior", -1.0))
	var guilt: float = float(post.get("p_false", 0.0)) * (1.0 - float(post.get("honest_share", 1.0)))
	check(absf(guilt - judged) < 0.05, "guilt matches the listener's own judge of the teller (%.3f against %.3f)" % [guilt, judged])
	check(LieGuilt.reading_false(w, x, a.id, entry) == post, "asked again, the cached answer")
	# No judge attached (a bare simulation): nothing to score with.
	var saved: Callable = w.workshop_reading_false
	w.workshop_reading_false = Callable()
	check(LieGuilt.reading_false(w, x, a.id, entry).is_empty(), "without a judge attached: {}")
	w.workshop_reading_false = saved
	print("reading false (seed %d): %s tells %s that one of %s and %s is the %s: %s; naming %s instead: %s; judge %.3f" % [found.seed, a.id, x.id, x.id, found.y, found.role, post, found.z, open, judged])
