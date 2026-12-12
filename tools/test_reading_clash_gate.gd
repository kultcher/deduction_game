## The pre-filter for a heard reading about someone else (SourceDoubt.reading_clash_people;
## Beadle's "caught lying about others", readings; Michael, Dec 12): only a reading that speaks to
## someone the listener's own readings also speak to goes on to the judge.
##   godot --headless --path . --script res://tools/test_reading_clash_gate.gd
## The deal and the listener's own reading are real (searched for, tools/fixture_seeds.gd). The
## heard readings are built by hand: an evil member can make up an Archivist reading about anyone
## (its bluff's made-up readings), but whom it names is the plan's, and the checks need given names.
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Mind = preload("res://sim/mind.gd")
const Gifts = preload("res://sim/gifts.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")
const LieGuilt = preload("res://sim/lie_guilt.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	_main()
	print("Reading clash gate: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _own(n) -> Array:
	return n.info_log.filter(func(e): return e is Dictionary and not e.get("fake", false))


func _main() -> void:
	# A good listener with a plan and a reading of its own that names someone else, a living evil
	# member to tell a reading, and someone neither of its readings names.
	var found: Dictionary = Seeds.search(2, func(g):
		var w = g.w
		var minion_roles: Array = w.npcs.filter(func(m): return m.is_evil() and m.id != w.demon_id).map(func(m): return str(m.role))
		if minion_roles.is_empty():
			return {}
		for n in w.living_good():
			var plan: Dictionary = g._workshop_plans.get(n.id + ":good", {})
			if plan.is_empty() or not plan.get("ready", false):
				continue
			var named: Array = []
			for e in _own(n):
				for x in Gifts.subjects(e):
					if str(x) != n.id and not x in named:
						named.append(str(x))
			if named.is_empty():
				continue
			var liars: Array = w.evil_team().filter(func(m): return m.alive and m.id != n.id and not m.id in named)
			var strangers: Array = w.npcs.filter(func(m): return m.id != n.id and not m.id in named and not liars.slice(0, 1).has(m))
			if liars.is_empty() or strangers.is_empty():
				continue
			return {"listener": n.id, "x": named[0], "liar": liars[0].id, "stranger": strangers[0].id, "role": minion_roles[0]}
		return {})
	check(not found.is_empty(), "found a listener whose own reading names someone, an evil teller and a stranger")
	if found.is_empty():
		return
	var w = found.g.w
	var n = w.by_id[found.listener]
	var own: Array = _own(n)
	var label: String = "seed %d: %s's own readings name %s" % [found.seed, n.id, found.x]
	var about_x: Dictionary = {"day": 0, "phase": 3, "role": "archivist", "data": {"pair": [found.x, found.stranger], "role": found.role}, "text": "test"}
	var about_stranger: Dictionary = {"day": 0, "phase": 3, "role": "archivist", "data": {"pair": [found.stranger, found.liar], "role": found.role}, "text": "test"}
	var about_me: Dictionary = {"day": 0, "phase": 3, "role": "archivist", "data": {"pair": [n.id, found.stranger], "role": found.role}, "text": "test"}
	var clash: Array = SourceDoubt.reading_clash_people(own, about_x, n.id)
	check(clash == [found.x], "%s: a reading naming %s goes on to the judge (%s)" % [label, found.x, clash])
	check(SourceDoubt.reading_clash_people(own, about_stranger, n.id).is_empty(), "%s: one naming only souls its readings never named is skipped" % label)
	check(SourceDoubt.reading_clash_people(own, about_me, n.id).is_empty(), "%s: one naming the listener and a stranger is \"lied about me\", not this" % label)
	check(SourceDoubt.reading_clash_people([], about_x, n.id).is_empty(), "%s: no readings of its own, nothing to contradict" % label)
	# What passes the gate the judge scores through the game's hook, the listener's own doubt
	# about its readings included.
	Mind.flush_beliefs(w)
	var judged: Dictionary = LieGuilt.reading_false(w, n, found.liar, about_x)
	print("%s: judged %s" % [label, judged])
	check(not judged.is_empty() and judged.has("p_false") and judged.has("honest_share"), "%s: the judge scores what passes the gate (%s)" % [label, judged])
