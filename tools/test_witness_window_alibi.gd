## A witness weighs its own "I saw them go in for the night, and they never came out" (Michael,
## Dec 22; playtest 38229: Lian watched Nisha go in, then half believed the Demon's made-up
## sighting of her). The bridge passed a mind only the people it saw out, so everyone it told
## counted the alibi and the witness didn't.
##   - the witness's own card is the very card its spoken words make, so telling it adds nothing;
##   - with it, a made-up sighting of that neighbour clears them and points at the teller;
##   - the alibi evil makes up for its Demon (Evil.alibi_lies) never reaches its cover mind.
##   godot --headless --path . --script res://tools/test_witness_window_alibi.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const Evil = preload("res://sim/evil.gd")
const Social = preload("res://sim/social.gd")
const MindAnswers = preload("res://sim/mind_answers.gd")
const Bridge = preload("res://game/workshop_bridge.gd")
const Evidence = preload("res://workshop/live_evidence.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


## `n`'s chances for everyone, read afresh from what it holds now.
func _read(g, n) -> Dictionary:
	g._workshop_evaluations.erase(n.id + ":good")
	g.w.defer_beliefs = false
	Mind.refresh_beliefs(g.w, n, " (test)")
	return g._workshop_evaluations.get(n.id + ":good", {}).get("proposal", {}).get("connections", {}).get("posterior", {}).duplicate()


## The witness's own cards about `who` staying in on `night`, in its prepared view.
func _own_alibis(g, n, who: String, night: int) -> Array:
	return g._workshop_plans.get(n.id + ":good", {}).get("prepared", {}).get("view", {}).get("cards", []).filter(func(c):
		return str(c.get("kind", "")) == "alibi" and str(c.get("source", "")) == n.id and str(c.get("subject", "")) == who and int(c.get("night", -1)) == night)


func _init() -> void:
	# A real deal's day-2 meeting with the cast for it: a good soul home on night 1, a good neighbour
	# on the same block home too, and an evil soul across town whose claim lets it sit at its window.
	# The evil soul then tells the planter's window frame as Seeds.told_frame does (which picks its
	# own subject, seldom one with such a neighbour).
	var nd1: int = 1
	var f: Dictionary = Seeds.search(2, func(g0):
		var w0 = g0.w
		for m in w0.evil_team():
			var bluff: String = str(w0.evil_plan.get("bluffs", {}).get(m.id, ""))
			if not m.alive or m.silenced or Evil.bluff_forbids_window(bluff, nd1) or Evil.bluff_forbids_window(str(m.claimed_role), nd1) or "monitor" in [bluff, str(m.claimed_role)]:
				continue
			if w0.evil_plan.get("fake_sightings", {}).get("%s:%d" % [m.id, nd1]) is Dictionary or not Evil._own_fake_reading(m, nd1, "nightwatch").is_empty():
				continue
			for t in w0.living_good():
				if Seeds.was_out(w0, t, nd1) or str(t.home_block) == str(m.home_block):
					continue
				for n in w0.living_good():
					if n != t and n.home_block == t.home_block and n.role != "monitor" and not Seeds.was_out(w0, n, nd1) \
							and not n.beliefs.any(func(b): return str(b.get("who", "")) == t.id and int(b.get("day", -1)) == nd1 and int(b.get("phase", -1)) == C.NIGHT):
						return {"sighter": m.id, "subject": t.id, "witness": n.id}
		return {})
	var l = null
	var night: int = nd1
	if not f.is_empty():
		var m = f.g.w.by_id[f.sighter]
		l = f.g.w.by_id[f.witness]
		var sb: Dictionary = {"kind": "saw", "who": f.subject, "loc": "", "block": str(m.home_block), "day": nd1, "phase": C.NIGHT, "how": "window", "detail": "street"}
		f.g.w.evil_plan["fake_sightings"]["%s:%d" % [m.id, nd1]] = sb.duplicate(true)
		m.told_to["town|sighting:%s:%s:%d:%d:%s" % [m.id, f.subject, nd1, C.NIGHT, str(sb.block)]] = true
		Social.deliver_public_sighting(f.g.w, m, Mind.sighting_report(f.g.w, m, sb, nd1).fact)
	check(l != null, "a day-2 town with a good soul, a good neighbour at home and an evil soul across town")
	if l == null:
		print("Witness window alibi: %d checks, %d failures" % [checks, fails])
		quit(1)
		return
	var g = f.g
	var w = g.w
	var label: String = "seed %d: %s watched %s, sighted by %s on night %d" % [int(f.seed), l.id, f.subject, f.sighter, night]
	var before: Dictionary = _read(g, l)
	check(_own_alibis(g, l, f.subject, night).is_empty(), "%s: no alibi card before it saw anything" % label)
	# The neighbour roll (World night: NIGHT_NEIGHBOUR_ALIBI_CHANCE) coming up, in the sim's own form:
	# both were home on one block, so the game could have dealt it that night.
	var seen: Dictionary = {"kind": "stayed_in", "who": f.subject, "loc": "", "block": l.home_block, "day": night, "phase": C.NIGHT, "how": "window"}
	l.beliefs.append(seen)
	var after: Dictionary = _read(g, l)
	var own: Array = _own_alibis(g, l, f.subject, night)
	check(own.size() == 1, "%s: the witness weighs its own window alibi (%d cards)" % [label, own.size()])
	var said: Dictionary = Evidence.normalize_card(MindAnswers.sighting_report(w, l, seen, night).fact)
	check(own.size() == 1 and str(own[0].id) == str(said.id), "it is the same card its spoken words make, so telling it counts nothing twice")
	print("%s: %s %.3f to %.3f, %s %.3f to %.3f" % [label, f.subject, before.get(f.subject, -1.0), after.get(f.subject, -1.0), f.sighter, before.get(f.sighter, -1.0), after.get(f.sighter, -1.0)])
	check(float(after.get(f.subject, 1.0)) < float(before.get(f.subject, 0.0)), "the framed soul looks less evil to the one who watched them go in")
	check(float(after.get(f.sighter, 0.0)) > float(before.get(f.sighter, 1.0)), "and the one who made it up looks more so")

	# Evil's made-up alibi for its Demon (Evil.alibi_lies): a story, not a memory, so its cover mind
	# never weighs it. A true one it saw from its window is weighed, as its good self would.
	var evil = w.by_id[f.sighter]
	var cover = evil.shadow if evil.shadow != null else evil
	var passed := func(who: String) -> bool:
		var seen_by: Dictionary = Bridge.capture(g, [], cover.id, "private", cover)
		return seen_by.evidence.any(func(e): return e.id in seen_by.private_evidence and e.kind == "alibi" and e.source == cover.id and who in e.subjects and int(e.observed_at.day) == nd1)
	var other: String = str(w.npcs.filter(func(x): return x.id != evil.id and not passed.call(x.id))[0].id)
	cover.beliefs.append({"kind": "stayed_in", "who": other, "loc": "", "block": evil.home_block, "day": nd1, "phase": C.NIGHT, "how": "window", "fake": true})
	check(not passed.call(other), "evil's made-up alibi never reaches its cover mind's judge")
	cover.beliefs[-1].erase("fake")
	check(passed.call(other), "a true one does")
	print("Witness window alibi: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
