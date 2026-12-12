## The vouch (Michael, Dec 12; Social.vouch_lie_guilt, MindSupport._vouch_caught):
##   - told the town that someone stayed home on a night, an NPC that saw them out that night has
##     caught a lie about someone else, as sure as the judge allows (Lantern #993);
##   - a glimpse on their own block may only have been them leaving home: no catch;
##   - the catch costs trust in the teller and is remembered as a vouch;
##   - evil never catches a teammate's vouch, nor one about a teammate;
##   - told at a defence, the one who saw them answers on the spot (rebut_seen_out).
##   godot --headless --path . --script res://tools/test_vouch_caught.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Social = preload("res://sim/social.gd")
const C = preload("res://sim/content.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _other_block(w, home: String) -> String:
	for b in C.BLOCKS if "BLOCKS" in C else []:
		if b != home:
			return b
	for m in w.npcs:
		if str(m.home_block) != home:
			return str(m.home_block)
	return ""

func _init() -> void:
	var found: Dictionary = Seeds.search(2, func(g): return {"ok": true} if g.w.living_good().size() >= 4 and not g.w.evil_team().filter(func(m): return m.alive).is_empty() else {}, 10)
	check(not found.is_empty(), "a day-2 town with four good souls and a living evil one")
	if found.is_empty():
		print("Vouch caught: %d checks, %d failures" % [checks, fails])
		quit(1)
		return
	var w = found.g.w
	var goods: Array = w.living_good()
	var l = goods[0]
	var s = goods[1]
	var d = goods[2]
	var away: String = _other_block(w, str(d.home_block))
	check(away != "", "a block that isn't the subject's own")
	l.beliefs.append({"kind": "saw", "who": d.id, "loc": "", "block": away, "day": 1, "phase": C.NIGHT, "how": "street"})
	# Through the real judge.
	var real: Dictionary = Social.vouch_lie_guilt(w, l, s.id, d.id, 1)
	check(not real.is_empty() and float(real.guilt) > 0.0 and str(real.seen_block) == away, "saw them out elsewhere: the judge finds the vouch false (%s)" % str(real))
	var l2 = goods[3]
	l2.beliefs.append({"kind": "saw", "who": d.id, "loc": "", "block": str(d.home_block), "day": 1, "phase": C.NIGHT, "how": "window", "detail": "leaving_home"})
	check(Social.vouch_lie_guilt(w, l2, s.id, d.id, 1).is_empty(), "a glimpse on their own block may be them leaving home: no catch")
	# The catch, with the judge's split fixed.
	Social.other_share_override = func(_w, _l, _t, _s, _nd, _b, _seen): return {"p_false": 0.9, "honest_share": 0.1, "face_share": 0.0, "walker_share": 0.0}
	var before: float = float(l.npc_trust.get(s.id, 0.5))
	var cv: Dictionary = Social.caught_lying_about_other(w, l, s.id, d.id, 1, "", true, true)
	check(not cv.is_empty() and float(l.npc_trust.get(s.id, 0.5)) < before, "caught: trust in the teller drops (%.2f -> %.2f)" % [before, float(l.npc_trust.get(s.id, 0.5))])
	var lied: Array = l.dialogue_memory.get("lied_about_other", [])
	check(not lied.is_empty() and bool(lied[-1].get("vouch", false)) and str(lied[-1].subject) == d.id, "remembered as a vouch")
	# Evil never catches a teammate, nor a vouch about one.
	var evils: Array = w.evil_team().filter(func(m): return m.alive)
	var ev = evils[0]
	ev.beliefs.append({"kind": "saw", "who": d.id, "loc": "", "block": away, "day": 1, "phase": C.NIGHT, "how": "street"})
	if evils.size() >= 2:
		check(Social.vouch_lie_guilt(w, ev, evils[1].id, d.id, 1).is_empty(), "evil doesn't catch a teammate's vouch")
	l.beliefs.append({"kind": "saw", "who": ev.id, "loc": "", "block": _other_block(w, str(ev.home_block)), "day": 1, "phase": C.NIGHT, "how": "street"})
	check(not Social.vouch_lie_guilt(w, l, s.id, ev.id, 1).is_empty(), "a good soul catches a vouch for evil")
	var ev_l = ev
	ev_l.beliefs.append({"kind": "saw", "who": evils[1].id if evils.size() >= 2 else ev.id, "loc": "", "block": away, "day": 1, "phase": C.NIGHT, "how": "street"})
	if evils.size() >= 2:
		check(Social.vouch_lie_guilt(w, ev_l, s.id, evils[1].id, 1).is_empty(), "evil doesn't catch a vouch about a teammate")
	# Told at a defence: the one who saw them answers on the spot.
	# A witness home that night tells only what it saw from its window, on its own block (the gate on
	# any sighting told the town).
	var l3s: Array = w.living().filter(func(m): return not m.is_evil() and m != s and m != d and m != l and str(m.home_block) != str(d.home_block))
	check(not l3s.is_empty(), "a good witness living on another block")
	if l3s.is_empty():
		quit(1)
		return
	var l3 = l3s[0]
	l3.beliefs.append({"kind": "saw", "who": d.id, "loc": "", "block": str(l3.home_block), "day": 1, "phase": C.NIGHT, "how": "window"})
	var lines: Array = []
	var facts: Array = []
	load("res://sim/mind_support.gd")._vouch_caught(w, s, d, 1, lines, facts)
	var said: Array = lines.map(func(x): return str(x.get("statement", x.get("text", ""))) if x is Dictionary else str(x))
	check(said.any(func(t): return t.contains(s.name) and t.contains(d.name) and t.contains("home")), "the witness answers before the town (%s)" % str(said))
	check(facts.any(func(f): return str(f.get("kind", "")) == "sighting" and str(f.get("rebuts", "")) == s.id), "its sighting goes on record, against the vouch")
	Social.other_share_override = null
	print("Vouch caught: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
