## "I'm being framed" (Michael, Dec 22): a nominee with nothing to show says so, rather than that it doesn't
## know what's going on, when it takes its nominator for evil or the main evidence against it is a lie it
## caught. Its confidence and composure set the chance; never when the player nominates it. Evil judges as
## its good self does. The deal is a real one found by setup alone; what the defender believes of the
## nominator, its traits and the draw are set by hand.
##   godot --headless --path . --script res://tools/test_framed_plea.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Mind = preload("res://sim/mind.gd")
const MindDefence = preload("res://sim/mind_defence.gd")
const Voices = preload("res://sim/dialogue_voices.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)


func _init() -> void:
	for evil in [false, true]:
		_case(evil)
	_lie()
	for id in Voices.VOICES:
		if not Voices.VOICES[id].has("defence_framed"):
			check(false, "%s has the line" % id)
	print("Framed plea: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## The moves of d nominated by `by`, with nothing against it, when it rates the nominator at `view`.
func _moves(evil: bool, view: float, by_player: bool, confidence: float, composure: float, draw: float) -> Array:
	var found: Dictionary = Seeds.search_deal(func(dg):
		var goods: Array = dg.w.living_good().filter(func(n): return n.secret_mod == "" and n.role != "martyr")
		return {"d": dg.w.minion().id if evil else goods[0].id, "by": goods[1].id} if goods.size() > 1 and dg.w.minion() != null else {}, 10)
	if found.is_empty():
		return []
	var w = found.g.w
	w.day = 2
	for n in w.npcs:
		for m in [n, n.shadow]:
			if m != null:
				m.ledger = {}
				m.beliefs = []
	var d = w.by_id[found.d]
	d.claim_public = true  # out already, so it isn't fear that keeps it quiet
	d.claimed_role = str(w.evil_plan["bluffs"][d.id]) if evil else d.role
	d.traits["confidence"] = confidence
	d.traits["composure"] = composure
	(d.shadow if evil else d).suspicion[found.by] = view
	w.decision_draw_override = func(_day, _phase, _who, topic, _target, _event, dr, _size): return draw if topic == "defence_framed" else dr
	return Mind.defend_self(w, d, "player" if by_player else found.by, []).moves


func _case(evil: bool) -> void:
	var tag: String = "evil, by its good self's view" if evil else "good"
	check(_moves(evil, 0.9, false, 0.5, 0.5, 0.49) == ["framed"], "%s: takes the nominator for evil, says it's being framed" % tag)
	check(_moves(evil, 0.9, false, 0.5, 0.5, 0.51) == ["desperation"], "%s: an average soul does so half the time" % tag)
	check(_moves(evil, 0.9, false, 0.9, 0.9, 0.85) == ["framed"], "%s: a bold and steady one nearly always" % tag)
	check(_moves(evil, 0.9, false, 0.1, 0.1, 0.15) == ["desperation"], "%s: a timid and shaken one seldom" % tag)
	check(_moves(evil, 0.05, false, 0.9, 0.9, 0.0) == ["desperation"], "%s: never when it thinks well of the nominator" % tag)
	check(_moves(evil, 0.9, true, 0.9, 0.9, 0.0) == ["desperation"], "%s: never when the player nominates it" % tag)


func _lie() -> void:
	var found: Dictionary = Seeds.search_deal(func(dg): return {"d": dg.w.living_good()[0]}, 10)
	var d = found.d
	d.dialogue_memory["lied_about_me"] = [{"liar": "x", "night": 1, "day": 2, "kind": "night"}]
	var lie: Dictionary = {"eid": "sighting:x:%s:1:docks" % d.id, "contrib": 0.3}
	var other: Dictionary = {"eid": "info:y:1:seer", "contrib": 0.2}
	check(MindDefence._main_evidence_a_lie(d, [other, lie]), "the main evidence against it is a lie it caught")
	check(MindDefence._main_evidence_a_lie(d, [{"eid": "info:x:1:nightwatch", "contrib": 0.3}]), "a made-up list counts too")
	lie.contrib = 0.1
	check(not MindDefence._main_evidence_a_lie(d, [other, lie]), "a lie that isn't the main evidence doesn't count")
	check(not MindDefence._main_evidence_a_lie(d, [{"eid": "sighting:x:%s:2:docks" % d.id, "contrib": 0.3}]), "nor the same teller about another night")
	check(not MindDefence._main_evidence_a_lie(d, []), "nor nothing at all")
