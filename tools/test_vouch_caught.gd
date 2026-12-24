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
	# Through the real judge, on a real glimpse (found, as Lantern's test_sighting_false_share finds
	# it): a listener that saw a good soul out off its own block, and an evil member to vouch.
	var rf: Dictionary = Seeds.search(2, func(g):
		for n in g.w.living_good():
			for b in n.beliefs:
				if str(b.get("kind", "")) != "saw" or int(b.get("phase", -1)) != C.NIGHT or str(b.get("block", "")) == "":
					continue
				var y = g.w.by_id.get(str(b.get("who", "")))
				if y == null or not y.alive or y.is_evil() or str(b.block) == str(y.home_block):
					continue
				var liars: Array = g.w.evil_team().filter(func(m): return m.alive and m.id != y.id)
				if not liars.is_empty():
					return {"listener": n.id, "who": y.id, "night": int(b.day), "liar": liars[0].id, "block": str(b.block)}
		return {}, 10)
	check(not rf.is_empty(), "a listener that saw a good soul out off its own block, and an evil member to vouch")
	if not rf.is_empty():
		var rw = rf.g.w
		# With a Changeling on the script the listener may allow that its own glimpse was a stolen face (the
		# seeded roll in Social._guilt_from_share), and then there's no catch. Set both ways here, so the check
		# is of the judge and not of which town the search lands on.
		var roll: String = "face_aside_other:%s:%s:%d" % [rf.liar, rf.who, rf.night]
		rw.by_id[rf.listener].dialogue_memory[roll] = true
		var real: Dictionary = Social.vouch_lie_guilt(rw, rw.by_id[rf.listener], rf.liar, rf.who, rf.night)
		check(not real.is_empty() and float(real.guilt) > 0.0, "seed %d: saw them out elsewhere; the judge finds the vouch false (%s)" % [rf.seed, str(real.get("guilt", "none"))])
		if "changeling" in rw.case_script.minions:
			rw.by_id[rf.listener].dialogue_memory[roll] = false
			check(Social.vouch_lie_guilt(rw, rw.by_id[rf.listener], rf.liar, rf.who, rf.night).is_empty(), "allowing it may have been a stolen face: no catch")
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
	# Silenced: it still hears the vouch and trusts the supporter less, but says nothing (Codex on #997).
	var l4s: Array = w.living().filter(func(m): return not m.is_evil() and m != s and m != d and m != l and m != l3 and m != l2 \
		and not m.dialogue_memory.has("caught_other:%s:%s:1" % [s.id, d.id]))
	if not l4s.is_empty():
		var l4 = l4s[0]
		l4.beliefs.append({"kind": "saw", "who": d.id, "loc": "", "block": str(l4.home_block), "day": 1, "phase": C.NIGHT, "how": "window"})
		l4.silenced = true
		var t4: float = float(l4.npc_trust.get(s.id, 0.5))
		var lines4: Array = []
		load("res://sim/mind_support.gd")._vouch_caught(w, s, d, 1, lines4, [])
		check(float(l4.npc_trust.get(s.id, 0.5)) < t4 and not l4.dialogue_memory.get("rebutted_other:%s:%s:1" % [s.id, d.id], false),
			"silenced: trusts the supporter less (%.2f -> %.2f), says nothing" % [t4, float(l4.npc_trust.get(s.id, 0.5))])
		l4.silenced = false
	Social.other_share_override = null
	print("Vouch caught: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
