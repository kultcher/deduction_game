## Before a vote, someone who means to vote yes doesn't speak up for the nominee, and someone who means to vote no doesn't speak against them:
## the line gives way, not the vote (MindSupport._fits_its_vote; Michael, Dec 27; playtest 54667: Finnegan spoke up for Odette, then voted to hang them).
##   godot --headless --path . --script res://tools/test_words_fit_votes.gd
## The deal is a 7-NPC game at its day-2 meeting (setup only). What the speaker believes of the nominee is placed directly, and draws are
## steered through w.decision_draw_override (#1016) so that they want to speak: the point is the rule, not how they came to it.
extends SceneTree

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const MindSupport = preload("res://sim/mind_support.gd")
const MindVote = preload("res://sim/mind_vote.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var fails = 0
var checks = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _speaks(_day, _phase, _id, topic, _target, _event, draw, _count):
	return 0.0 if str(topic).begins_with("support") else draw

func _init() -> void:
	var found: Dictionary = FixtureSeeds.search(2, func(g):
		var evil: Array = g.w.living().filter(func(m): return m.is_evil() and not C.is_demon(m.role) and m.role != "scion" and m.shadow != null)
		var good: Array = g.w.living_good().filter(func(m): return m.role != "martyr" and m.secret_mod == "")
		return {"s": good[0], "d": good[1], "e": evil[0]} if good.size() >= 2 and not evil.is_empty() else {})
	_check(not found.is_empty(), "a 7-NPC deal reaches its day-2 meeting with two good people and a Minion")
	if not found.is_empty():
		_run(found)
	print("Words fit votes: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## What `s`, whose beliefs `m` holds, says of `d` when it believes them evil this strongly and trusts them this much; and whether it would vote yes.
func _says(w, s, m, d, sus: float, trust: float) -> Array:
	m.suspicion[d.id] = sus
	m.npc_trust[d.id] = trust
	w.meeting["evil_side"] = {}
	return [str(MindSupport.choose(w, s, d, {"for_ids": [], "accused": 0, "spoken": [], "nominator": "player", "case_facts": []}).get("side", "")),
		bool(MindVote.dry_vote(w, m, d.id, "player").yes)]

func _run(f: Dictionary) -> void:
	var w = f.g.w
	var s = f.s
	var d = f.d
	w.decision_draw_override = Callable(self, "_speaks")
	w.meeting["block"] = ""
	w.meeting["block_count"] = 0
	w.meeting["accusations"] = []
	# Injected: a sighting of the nominee staying in, which speaks for them whatever else the witness thinks (MindSupport.window_alibis).
	var nd: int = 1
	s.beliefs = s.beliefs.filter(func(b): return not (b.get("kind", "") == "stayed_in" and b.get("who", "") == d.id))
	s.beliefs.append({"kind": "stayed_in", "who": d.id, "day": nd, "phase": C.NIGHT, "block": d.home_block})
	w.public_log.append({"kind": "sighting", "by": "player", "day": nd, "subjects": [d.id]})
	var r: Array = _says(w, s, s, d, 0.05, 0.9)
	_check(r == ["for", false], "meaning to vote no, they speak up for them: %s" % str(r))
	r = _says(w, s, s, d, 0.95, 0.05)
	_check(r == ["", true], "meaning to vote yes, they don't, though they'd have had something to say: %s" % str(r))
	s.beliefs = s.beliefs.filter(func(b): return not (b.get("kind", "") == "stayed_in" and b.get("who", "") == d.id))
	r = _says(w, s, s, d, 0.95, 0.05)
	_check(r == ["against", true], "with nothing to say for them, they speak against: %s" % str(r))
	s.traits["confidence"] = 0.0   # placed: the least sure of themselves need the most to vote yes
	r = _says(w, s, s, d, Tuning.Meeting.VIBES_SUSP_MIN + 0.01, 0.6)
	_check(r == ["", false], "uneasy about them, but meaning to vote no, they keep quiet: %s" % str(r))
	# Working it out leaves nothing behind but the note in the log.
	var before: String = JSON.stringify([w.rng.state, w.meeting, w.evil_plan])
	MindSupport._fits_its_vote(w, s, d, "against", "player")
	_check(JSON.stringify([w.rng.state, w.meeting, w.evil_plan]) == before, "looking at their own vote changes nothing")

	# Evil goes by its own vote, not its good self's: here its good self would hang its Demon, and evil would not.
	var e = f.e
	_check(not MindSupport._fits_its_vote(w, e, w.demon(), "against", "player"), "a Minion doesn't speak against its Demon")
	r = _says(w, e, e.shadow, d, 0.95, 0.05)
	_check(r == ["against", true], "against someone good it means to hang, it does: %s" % str(r))
