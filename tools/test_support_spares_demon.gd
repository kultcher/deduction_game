## A Minion never speaks against its own Demon from the floor (Michael, Dec 15 and Dec 17; #1045):
## when its good self would offer "I don't trust them" or pile on against the nominee and the nominee
## is its own Demon, the Minion keeps quiet instead of leaving it to evil_override's draw.
##   godot --headless --path . --script res://tools/test_support_spares_demon.gd
## The deal is a 10-NPC game at its day-2 meeting with a living Minion and Demon, found with
## FixtureSeeds (setup only). The Minion's good self is set to distrust its Demon, as a cover mind
## that doesn't know its teammates can come to; the belief is placed directly, since the point is the
## support rule, not how the cover mind got there. Draws are steered through w.decision_draw_override
## (#1016): yes to the lines against, no to the ones for, so the good self speaks against.
extends SceneTree

const C = preload("res://sim/content.gd")
const MindSupport = preload("res://sim/mind_support.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var fails = 0
var checks = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _minion(g):
	for m in g.w.living():
		if m.is_evil() and not C.is_demon(m.role) and m.shadow != null:
			return m
	return null

## "Yes" to speaking against, "no" to speaking for: this deal's Minion carries a made-up reading
## that clears its Demon, and the point here is the line against, not that one for.
func _yes(_day, _phase, _id, topic, _target, _event, _draw, _count):
	return 1.0 if topic in ["support_reveal", "support_alibi", "support_vouch"] or (topic == "support_vibes" and _event == "for") else 0.0

func _init() -> void:
	var found: Dictionary = FixtureSeeds.search(2, func(g):
		var d = g.w.demon()
		return {"ok": true} if d != null and d.alive and _minion(g) != null else {}, 10)
	_check(not found.is_empty(), "a 10-NPC deal reaches its day-2 meeting with a living Minion and Demon")
	if found.is_empty():
		_done()
		return
	var g = found["g"]
	var w = g.w
	var d = w.demon()
	var m = _minion(g)
	w.decision_draw_override = Callable(self, "_yes")
	var ctx: Dictionary = {"for_ids": [], "accused": 0, "spoken": [], "nominator": "", "case_facts": []}
	m.npc_trust[d.id] = 0.05
	for t in w.living():
		m.shadow.suspicion[t.id] = 0.1
	m.shadow.suspicion[d.id] = 0.95
	m.shadow.npc_trust[d.id] = 0.05
	var good_self: Dictionary = MindSupport._choose_good(w, m.shadow, d, ctx)
	_check(str(good_self.get("side", "")) == "against", "its good self would speak against the Demon (%s)" % str(good_self))
	var pick: Dictionary = MindSupport.choose(w, m, d, ctx)
	_check(pick.is_empty(), "the Minion keeps quiet instead (%s)" % str(pick))
	var said: bool = w.dlog.entries.slice(-30).any(func(e): return str(e).contains("spare_own_demon"))
	_check(said, "and the reason is logged")
	w.decision_draw_override = Callable()
	_done()

func _done() -> void:
	print("Support spares Demon: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
