## Evil caught out at night, with a gift that stays home for its bluff and nothing claimed yet, thinks of a spare walking gift
## (sim/caught_out.gd; Michael, Dec 27; playtest 70821, Kiran).
##   godot --headless --path . --script res://tools/test_caught_out_bluff.gd
## The deal is a 7-NPC game at its day-2 meeting (setup only): someone evil who was really out on the first night, has said
## nothing of a gift, and has a spare walking gift that would explain the night. Its bluff is then set to a gift on the script
## that stays home and nobody claims, since most deals give a walker a walking one (sim/evil.gd deals either). The sighting it's shown
## is the Demonologist's own lookout on its block, as a Vigil gives. Draws are steered through w.decision_draw_override (#1016).
extends SceneTree

const C = preload("res://sim/content.gd")
const CaughtOut = preload("res://sim/caught_out.gd")
const Press = preload("res://sim/mind_press.gd")
const Podium = preload("res://sim/mind_podium.gd")
const Approaches = preload("res://sim/social_approaches.gd")
const GamePresentation = preload("res://game/game_presentation.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const Mind = preload("res://sim/mind.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var fails = 0
var checks = 0
var draws: Dictionary = {}   # topic -> the draw it gets
var asked: Array = []        # topics drawn

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _steer(_day, _phase, _id, topic, _target, _event, draw, _count):
	asked.append(topic)
	return draws.get(topic, draw)

func _walker(w):
	for m in w.living():
		if m.is_evil() and not m.turned and not CaughtOut.committed(w, m) and CaughtOut._really_out(w, m, 1) \
				and _plain(w) != "" \
				and not w.evil_plan.get("unrequited_beloved", {}).has(m.id) and CaughtOut.nights(w, m).is_empty() \
				and not Press.spare_walking_gifts(w, m, 1).is_empty():
			return m
	return null

## A stay-home gift nobody has claimed and no teammate bluffs, or "".
func _plain(w) -> String:
	for r in ["clerk", "archivist", "rumormonger", "surveyor", "magistrate", "seer", "dowser"]:
		if r in w.case_script.town and not r in w.evil_plan["bluffs"].values() and not w.public_claims.any(func(pc): return str(pc.role) == r):
			return r
	return ""

func _fresh(seed_v: int) -> Array:
	var g = FixtureSeeds.play_to_meeting(seed_v, 2)
	g.w.decision_draw_override = Callable(self, "_steer")
	draws = {}
	asked = []
	var m = _walker(g.w)
	MindMeeting._change_bluff(g.w, m, str(g.w.evil_plan["bluffs"][m.id]), _plain(g.w))
	return [g.w, m, str(g.w.evil_plan["bluffs"][m.id])]

func _lookout(n) -> Dictionary:
	return {"n": 900, "kind": "sighting", "source": "player", "subject": [n.id], "block": n.home_block, "day": 1, "phase": C.NIGHT, "text": "Night 1 lookout: you saw %s leave home." % n.name}

func _init() -> void:
	var found: Dictionary = FixtureSeeds.search(2, func(g): return {"ok": true} if _walker(g.w) != null else {})
	_check(not found.is_empty(), "a 7-NPC deal has a silent evil walker with a spare walking gift")
	if not found.is_empty():
		_run(int(found["seed"]))
	print("Caught-out bluff: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _run(sd: int) -> void:
	# Never caught: its gift answers are as before.
	var x: Array = _fresh(sd)
	var w = x[0]
	var m = x[1]
	Mind.answer_gift(w, m, 2)
	_check("caught_out_gift" not in asked and w.evil_plan["bluffs"][m.id] == x[2], "not caught, it doesn't think of another gift")

	# Shown a sighting of it, then asked: it takes the spare.
	x = _fresh(sd)
	w = x[0]; m = x[1]
	draws = {"caught_out_gift": 0.0, "unrequited": 1.0, "evil_burden_bluff": 1.0}
	CaughtOut.note_shown(w, m, _lookout(m))
	_check(CaughtOut.nights(w, m) == [1], "shown the sighting, it knows it was caught on that night")
	var r: Dictionary = Mind.answer_gift(w, m, 3)
	var now: String = str(w.evil_plan["bluffs"][m.id])
	_check(now != x[2] and Press.bluff_duty_covers(w, m, now, 1), "asked about its gift, it takes one that explains the night (%s -> %s)" % [x[2], now])
	_check(m.claimed_role == now and r.facts.any(func(f): return f.get("kind", "") == "claim" and f.get("role", "") == now), "and that's the gift it names")

	# The draw goes the other way: it keeps quiet, and isn't asked to think again that day.
	x = _fresh(sd)
	w = x[0]; m = x[1]
	draws = {"caught_out_gift": 0.99}
	CaughtOut.note_shown(w, m, _lookout(m))
	r = Mind.answer_gift(w, m, 3)
	_check(w.evil_plan["bluffs"][m.id] == x[2] and m.claimed_role == "" and r.facts.any(func(f): return f.get("kind", "") == "refusal"), "or it refuses, and doesn't name the stay-home gift")
	Mind.answer_gift(w, m, 2)
	_check(asked.count("caught_out_gift") == 1 and m.max_tier == 1, "asked again that day, it refuses again without a second try, and doesn't hint")

	# Before the town, on its Insight.
	for sharp in [true, false]:
		x = _fresh(sd)
		w = x[0]; m = x[1]
		m.traits["insight"] = 0.9 if sharp else 0.1
		draws = {"claim": 0.0, "podium_claim": 0.0, "caught_out_claim": 0.5}
		CaughtOut.note_shown(w, m, _lookout(m))
		var role: String = MindMeeting._public_claim_decision(w, m, 10.0)
		if role == "":
			_check(false, "it claims before the town when steered to")
		elif sharp:
			_check(role != x[2] and Press.bluff_duty_covers(w, m, role, 1), "about to claim before the town, a sharp one claims a gift that explains the night")
		else:
			_check(role == x[2], "a dull one blunders into the gift that stays home")

	# What it has said binds it.
	var binds := {
		"hinted at a gift": func(_w, n): n.max_tier = 2,
		"named it to a neighbour": func(ww, n): ww.living_good()[0].known_claims[n.id] = {"role": ww.evil_plan["bluffs"][n.id]},
		"told the town it was home": func(ww, n): Podium._town_hears(ww, n, [Podium._alibi_home(n, 1)]),
	}
	for what in binds:
		x = _fresh(sd)
		w = x[0]; m = x[1]
		m.traits["insight"] = 1.0
		draws = {"claim": 0.0, "caught_out_claim": 0.0, "caught_out_gift": 0.0}
		CaughtOut.note_shown(w, m, _lookout(m))
		binds[what].call(w, m)
		_check(CaughtOut.before_claim(w, m) == "" and str(CaughtOut.asked_gift(w, m).get("to", "")) == "" and w.evil_plan["bluffs"][m.id] == x[2], "having %s, it can't switch" % what)
	x = _fresh(sd)
	w = x[0]; m = x[1]
	draws = {"caught_out_gift": 0.0}
	m.dialogue_memory["night_accounts"] = {"1": Mind._alibi_home(m, 1)}
	CaughtOut.note_shown(w, m, _lookout(m))
	_check(str(CaughtOut.asked_gift(w, m).get("to", "")) != "", "\"I was home\", said to one person, doesn't stop it")

	# Said to the town, it binds even once it has owned the night in private (Bailiff on #1540).
	x = _fresh(sd)
	w = x[0]; m = x[1]
	m.traits["insight"] = 1.0
	draws = {"claim": 0.0, "caught_out_claim": 0.0, "caught_out_gift": 0.0}
	CaughtOut.note_shown(w, m, _lookout(m))
	Podium._town_hears(w, m, [Podium._alibi_home(m, 1)])
	Press._own_night_account(w, m, 1, m.home_block)
	_check(CaughtOut.before_claim(w, m) == "" and str(CaughtOut.asked_gift(w, m).get("to", "")) == "", "having told the town it was home, then owned the night in private, it can't switch")

	# A Minion that chose a double claim keeps it, asked in private or before the town (Bailiff on #1540).
	x = _fresh(sd)
	w = x[0]; m = x[1]
	m.traits["insight"] = 1.0
	draws = {"caught_out_claim": 0.0, "caught_out_gift": 0.0}
	CaughtOut.note_shown(w, m, _lookout(m))
	m.dialogue_memory["double_claim"] = {"day": w.day, "rival": w.living_good()[0].id, "role": x[2]}
	_check(CaughtOut.before_claim(w, m) == "" and CaughtOut.asked_gift(w, m).is_empty(), "a double claim it chose isn't dropped")

	# The spare it takes: the Lamplighter even beside a Night Watch, which names one person (Michael, Dec 28), and none if it has told of seeing from its window.
	x = _fresh(sd)
	w = x[0]; m = x[1]
	w.bluffs = ["lamplighter"]   # injected: the only spare
	for id in w.evil_plan["bluffs"]:
		if str(w.evil_plan["bluffs"][id]) == "lamplighter":
			w.evil_plan["bluffs"][id] = "clerk"
	# Injected: nobody has claimed it, though in this deal somebody may have (Finnegan in seed 100023; Lantern, Dec 30).
	for id in MindMeeting.rival_claimants(w, m, "lamplighter"):
		w.by_id[id].claim_public = false
		m.known_claims.erase(id)
	var had: Array = Press.spare_walking_gifts(w, m, 1)
	var watcher = w.living_good()[0]
	var claims: Array = w.public_claims.duplicate()
	w.public_claims.append({"who": watcher.id, "role": "nightwatch", "day": w.day})   # injected: only the claim matters here
	_check(had == ["lamplighter"] and Press.spare_walking_gifts(w, m, 1) == had, "knowing of a Night Watch, it may still take the Lamplighter (%s before)" % str(had))
	w.public_claims = claims
	m.beliefs.append({"kind": "saw", "who": watcher.id, "loc": "", "block": m.home_block, "day": 1, "phase": C.NIGHT, "how": "window", "detail": "street"})
	m.told_to["player|saw:%s:1" % watcher.id] = true   # injected: it told the player of seeing this from its window
	_check(Press.spare_walking_gifts(w, m, 1).is_empty(), "having told of seeing from its window, it takes no walking gift")

	# Guessed right, caught out: the answer a wrong guess gets, whichever way its own draw goes, so neither shows the guess was right.
	for p in [0.0, 0.99]:
		x = _fresh(sd)
		w = x[0]; m = x[1]
		m.trust = 1.0
		draws = {"caught_out_gift": p, "unrequited": 1.0, "evil_burden_bluff": 1.0}
		CaughtOut.note_shown(w, m, _lookout(m))
		var right: Dictionary = Approaches.answer_is_role(w, m, x[2])
		var weighed: bool = "caught_out_gift" in asked
		_check(weighed and right.facts.is_empty() and m.claimed_role == "" and m.max_tier < 2, "asked \"are you the %s?\", rightly, it deflects with no card" % x[2])
		x = _fresh(sd)
		w = x[0]; m = x[1]
		m.trust = 1.0
		draws = {"own_up_to_gift": 0.0, "caught_out_gift": p, "unrequited": 1.0, "evil_burden_bluff": 1.0}
		CaughtOut.note_shown(w, m, _lookout(m))
		var who: Dictionary = Approaches.answer_about_role(w, m, x[2])
		_check("caught_out_gift" in asked and m.claimed_role == "" and not who.facts.any(func(f): return str(f.get("source", "")) == m.id and str(f.get("kind", "")) in ["refusal", "claim", "hint"]), "asked who the %s is, it doesn't own up or refuse" % x[2])

	# A case put to the town with the sighting on it counts as being shown it (Bailiff on #1540).
	var g = FixtureSeeds.play_to_meeting(sd, 2)
	m = _walker(g.w)
	g.board.append(_lookout(m))
	GamePresentation.hear_town(g, [], {"n": 0, "supports": [g.board.size()], "conclusion": {"a": m.id, "type": "evil"}}, 1.0, "meeting")
	_check(CaughtOut.nights(g.w, m) == [1], "a case before the town with that sighting on it: it knows it was caught")

	# Someone good is never touched by it, nor evil shown a sighting for a night it was home.
	x = _fresh(sd)
	w = x[0]
	var good = w.living_good()[0]
	CaughtOut.note_shown(w, good, _lookout(good))
	_check(CaughtOut.unexplained(w, good).is_empty() and not good.dialogue_memory.has("shown_out"), "a good soul isn't affected")
	m = x[1]
	m.history[w.time_key(1, C.NIGHT)] = "home:" + m.home_block   # injected: the same soul on a night at home
	CaughtOut.note_shown(w, m, _lookout(m))
	_check(CaughtOut.nights(w, m).is_empty(), "nor evil that was really home (a Changeling wore its face)")
