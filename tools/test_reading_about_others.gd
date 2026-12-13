## Caught lying about others, readings (BACKLOG Priority 4; Michael, Dec 12; Lantern's #985):
##   - a reading heard firsthand that names only others is weighed only when the listener's own
##     readings speak to someone it names (SourceDoubt.reading_clash_people);
##   - then the judge (LieGuilt.reading_false) with the "lied about me" proof gates
##     (LIE_PROVEN_MIN, LIE_PROVEN_LIFT); caught, trust in the teller drops and it's remembered;
##   - hearsay is never caught; evil never catches a teammate.
## The deal and the listener's own readings are real (searched for); the heard reading is built by
## hand, as an evil teller's made-up Archivist reading could be.
##   godot --headless --path . --script res://tools/test_reading_about_others.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Mind = preload("res://sim/mind.gd")
const Gifts = preload("res://sim/gifts.gd")
const LieGuilt = preload("res://sim/lie_guilt.gd")
const Social = preload("res://sim/social.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

## A heard Archivist reading "one of x and the liar is the <Minion role>", against a listener whose
## own reading speaks for x, that the judge finds proven false: {listener, x, liar, entry}.
static func _pick(g) -> Dictionary:
	var w = g.w
	Mind.flush_beliefs(w)
	var mroles: Array = w.npcs.filter(func(m): return m.is_evil() and m.id != w.demon_id).map(func(m): return str(m.role))
	if mroles.is_empty():
		return {}
	for n in w.living_good():
		var cleared: Array = []
		for e in n.info_log:
			if e is Dictionary and not e.get("fake", false):
				for x in Gifts.clears(e):
					if str(x) != n.id and not x in cleared:
						cleared.append(str(x))
		var liars: Array = w.evil_team().filter(func(m): return m.alive and m.id != n.id and not m.id in cleared)
		if liars.is_empty():
			continue
		for x in cleared.slice(0, 2):
			var e2: Dictionary = {"day": 1, "phase": 3, "role": "archivist", "data": {"pair": [x, liars[0].id], "role": mroles[0]}, "text": "test reading"}
			var rf: Dictionary = LieGuilt.reading_false(w, n, liars[0].id, e2)
			if float(rf.get("p_false", 0.0)) >= Tuning.Social.LIE_PROVEN_MIN and Social._proof_lift(rf) >= Tuning.Social.LIE_PROVEN_LIFT:
				return {"listener": n.id, "x": x, "liar": liars[0].id, "entry": e2, "p_false": float(rf.p_false)}
	return {}

func _init() -> void:
	var found: Dictionary = Seeds.search(2, _pick, 10)
	check(not found.is_empty(), "a listener whose own reading speaks for x, and a heard reading about x the judge finds proven false")
	if found.is_empty():
		print("Reading about others: %d checks, %d failures" % [checks, fails])
		quit(1)
		return
	var w = found.g.w
	var n = w.by_id[found.listener]
	var liar = w.by_id[found.liar]
	print("seed %d: %s hears %s's reading about %s (p_false %.3f)" % [found.seed, n.id, liar.id, found.x, found.p_false])
	# Hearsay: never.
	var before: float = float(n.npc_trust.get(liar.id, 0.5))
	check(not Social.caught_lying(w, n, liar.id, "reading", {"entry": found.entry}, false) and float(n.npc_trust.get(liar.id, 0.5)) == before, "heard as hearsay: not caught")
	# A reading naming only souls its own readings never speak to: skipped before the judge.
	var named: Array = []
	for e in n.info_log:
		if e is Dictionary and not e.get("fake", false):
			named.append_array(Gifts.subjects(e))
	var strangers: Array = w.npcs.filter(func(m): return m.id != n.id and m.id != liar.id and not m.id in named)
	if not strangers.is_empty():
		var e_s: Dictionary = {"day": 1, "phase": 3, "role": "archivist", "data": {"pair": [strangers[0].id, liar.id], "role": str(found.entry.data.role)}, "text": "test reading"}
		check(not Social.caught_lying(w, n, liar.id, "reading", {"entry": e_s}, true), "naming only souls its readings never named: not caught")
	# Firsthand, proven false: caught.
	var caught: bool = Social.caught_lying(w, n, liar.id, "reading", {"entry": found.entry}, true)
	var after: float = float(n.npc_trust.get(liar.id, 0.5))
	check(caught and after < before, "firsthand and proven false: caught, trust %.2f -> %.2f" % [before, after])
	var lied: Array = n.dialogue_memory.get("lied_about_other", [])
	check(not lied.is_empty() and str(lied[-1].get("kind", "")) == "reading" and found.x in lied[-1].get("subjects", []), "remembered as a reading about others")
	check(not Social.caught_lying(w, n, liar.id, "reading", {"entry": found.entry}, true), "once per teller and reading")
	# Evil never catches a teammate's reading.
	var evils: Array = w.evil_team().filter(func(m): return m.alive)
	if evils.size() >= 2:
		var ev = evils[0] if evils[0] != liar else evils[1]
		var mate = liar if liar.is_evil() and liar != ev else evils[1]
		check(not Social.caught_lying(w, ev, mate.id, "reading", {"entry": found.entry}, true), "evil doesn't catch a teammate's reading")
	print("Reading about others: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
