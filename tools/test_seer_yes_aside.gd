## What a Seer says about a "yes" (Michael, Dec 9, playtest 73881). A Seer's Red Herring is part
## of its gift, so doubting a "yes" no longer means saying the gift was turned. It says it isn't
## sure of either (each under Meeting.SEER_YES_DOUBT_BELOW as its own chance of being the Demon),
## names the one it believes (at SEER_YES_NAME_FROM or more, and twice the other), or tells the
## reading plain. Naming someone is its accusation: it doesn't make a second. Bluffers name their
## scapegoat, and now and then voice the doubt.
extends SceneTree
const Dialogue = preload("res://sim/dialogue.gd")
const Game = preload("res://game/game.gd")
const GameMeeting = preload("res://game/game_meeting.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const OwnGiftDoubt = preload("res://workshop/own_gift_doubt.gd")
const MindPodium = preload("res://sim/mind_podium.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _init() -> void:
	_cases()
	print("Seer yes aside: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## A real deal with a good Seer, at the second day's meeting, its pair two other living good souls.
func _table() -> Dictionary:
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var s = g.w.living_good().filter(func(m): return m.role == "seer")
		return {"ok": true} if not s.is_empty() else {}, 10)
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(int(found.seed), 10)
	if g.state == "approach":
		g.command("decline")
	g.w.day = 2
	g.w.phase = C.EVENING
	g.stream_meeting = false
	GameMeeting._start_meeting(g)
	var n = g.w.living_good().filter(func(m): return m.role == "seer")[0]
	var others: Array = g.w.living_good().filter(func(m): return m != n)
	n.claimed_role = "seer"
	n.claim_public = true
	n.info_log = []  # each case hands the Seer its own readings (_reading)
	return {"g": g, "w": g.w, "n": n, "a": others[0], "b": others[1]}

## The test sets the Seer's chances: the judge can't be asked for particular ones in a real deal.
func _chances(t: Dictionary, a: float, b: float) -> void:
	t.n.set_meta(OwnGiftDoubt.META, {"demon_chances": {t.a.id: a, t.b.id: b}})

## The test hands the Seer a reading on that pair: which pair a game draws can't be chosen.
func _reading(t: Dictionary, yes: bool, night: int = 1) -> Dictionary:
	var e: Dictionary = {"day": night, "role": "seer", "shared": true, "text": "x", "data": {"pair": [t.a.id, t.b.id], "yes": yes}}
	t.n.info_log.append(e)
	return e

func _accused(t: Dictionary) -> Array:
	return t.w.meeting.get("accusations", []).filter(func(a): return a.by == t.n.id)

func _cases() -> void:
	# Neither believed: the doubt, and no accusation.
	var t: Dictionary = _table()
	_chances(t, 0.1, 0.05)
	var e: Dictionary = _reading(t, true)
	var lines: Array = []
	var facts: Array = []
	MindMeeting._seer_yes_aside(t.w, t.n, [e], lines, facts)
	_check(lines.size() == 1 and "either of them" in str(lines[0].statement), "both under the floor: says it isn't sure of either (%s)" % str(lines))
	_check(_accused(t).is_empty(), "and accuses nobody")
	_check(not t.w.public_log.any(func(p): return p.kind == "self_doubt"), "and doesn't tell the town its gift has failed")

	# One believed: named, and that's its accusation.
	t = _table()
	_chances(t, 0.6, 0.05)
	e = _reading(t, true)
	lines = []
	facts = []
	MindMeeting._seer_yes_aside(t.w, t.n, [e], lines, facts)
	_check(lines.back().text.contains(t.a.name) and _accused(t).size() == 1 and _accused(t)[0].target == t.a.id, "one well ahead: names them, as an accusation")
	_check(facts.any(func(f): return f.get("kind", "") == "accusation"), "the accusation goes on the board")
	var before: float = t.w.public_log.filter(func(p): return p.kind == "accusation").size()
	var second = MindMeeting._public_accusation(t.w, t.n, [], [])
	_check(second == null and _accused(t).size() == 1 and t.w.public_log.filter(func(p): return p.kind == "accusation").size() == before, "and no standard accusation follows it (Michael)")

	# Close, or in the middle: the reading alone.
	for pair in [[0.45, 0.4], [0.3, 0.25]]:
		t = _table()
		_chances(t, pair[0], pair[1])
		e = _reading(t, true)
		lines = []
		MindMeeting._seer_yes_aside(t.w, t.n, [e], lines, [])
		_check(lines.is_empty() and _accused(t).is_empty(), "at %s, the reading stands alone" % str(pair))

	# A "no" draws neither.
	t = _table()
	_chances(t, 0.6, 0.05)
	e = _reading(t, false)
	lines = []
	MindMeeting._seer_yes_aside(t.w, t.n, [e], lines, [])
	_check(lines.is_empty(), "a no draws neither")

	# Doubting a "yes" isn't a turned gift; doubting a "no" still is.
	t = _table()
	_reading(t, true, 0)
	_reading(t, false, 1)
	var seer = C.role_def("seer")
	_check(not seer.doubt_means_turned(t.n, 0) and seer.doubt_means_turned(t.n, 1), "only a doubted no means a turned gift")
	_check(C.role_def("dowser").doubt_means_turned(t.n, 0), "other gifts are unchanged")
	t.n.set_meta(OwnGiftDoubt.META, {"result": {0: 0.9}})
	MindMeeting._good_gift_doubt(t.w, t.n)
	_check(t.n.gift_doubt.is_empty(), "a Seer doubting only its yes plans no 'turned gift' line")
	t.n.set_meta(OwnGiftDoubt.META, {"result": {1: 0.9}})
	MindMeeting._good_gift_doubt(t.w, t.n)
	_check(int(t.n.gift_doubt.get("night", -9)) == 1, "a Seer doubting its no does")

	# Told before it came to doubt: says so once, at its next chance.
	t = _table()
	_chances(t, 0.1, 0.05)
	e = _reading(t, true)
	var e2: Dictionary = _reading(t, true, 0)
	lines = []
	MindMeeting._seer_late_doubt(t.w, t.n, lines)
	_check(lines.size() == 1 and t.a.name in str(lines[0].text), "a later doubt names the pair (%s)" % str(lines))
	lines = []
	MindMeeting._seer_late_doubt(t.w, t.n, lines)
	_check(lines.is_empty(), "once a game")
	t = _table()
	_chances(t, 0.1, 0.05)
	e = _reading(t, true)
	lines = []
	MindMeeting._seer_yes_aside(t.w, t.n, [e], lines, [])
	lines = []
	MindMeeting._seer_late_doubt(t.w, t.n, lines)
	_check(lines.is_empty(), "a doubt said at the telling isn't said again")

	# Ordinary testimony turn (share_readings = true) checks late Seer doubt too (Codex on #899).
	t = _table()
	_chances(t, 0.1, 0.05)
	t.n.get_meta(OwnGiftDoubt.META)["result"] = {}
	e = _reading(t, true, 1)
	lines = []
	MindMeeting._public_disclosure(t.w, t.n, lines, [])
	var late_line: String = Dialogue.voice_line(t.n.id, "seer_yes_doubt_late", "", {"a": t.a.name, "b": t.b.name})
	_check(lines.any(func(l): return str(l.get("text", "")) == late_line), "ordinary testimony voices late doubt for a previously shared yes (%s)" % str(lines))
	lines = []
	MindMeeting._public_disclosure(t.w, t.n, lines, [])
	_check(not lines.any(func(l): return str(l.get("text", "")) == late_line), "ordinary testimony voices that late doubt only once")

	# Same-turn newly shared readings (just_shared) must not also trigger seer_yes_doubt_late on that turn.
	t = _table()
	_chances(t, 0.1, 0.05)
	t.n.get_meta(OwnGiftDoubt.META)["result"] = {}
	var e_yes: Dictionary = {"day": 1, "role": "seer", "shared": false, "true": true, "text": "x", "data": {"pair": [t.a.id, t.b.id], "yes": true}}
	t.n.info_log.append(e_yes)
	lines = []
	MindMeeting._public_disclosure(t.w, t.n, lines, [])
	_check(not lines.any(func(l): return str(l.get("text", "")) == late_line), "newly shared yes does not trigger late-doubt on its telling turn (%s)" % str(lines))

	# Every voice has its own three lines, and they fill their names in (Michael, Dec 9).
	var slots: Dictionary = {"target": "Someone", "a": "Someone", "b": "Another"}
	for p in C.CAST:
		var nothing := "?"
		var said: Array = ["seer_yes_doubt", "seer_yes_names", "seer_yes_doubt_late"].map(func(k): return Dialogue.voice_line(str(p["id"]), k, nothing, slots))
		_check(not nothing in said and not said.any(func(l): return "{" in l) and "Someone" in said[1] and "Another" in said[2], "%s has the Seer's lines in their own voice" % str(p["id"]))

	# Pressed for its role (playtest 73881: Merrin came out at 98%): privacy counts once, as
	# openness, and a gift that keeps giving costs more than it does at a meeting.
	t = _table()
	t.n.claim_public = false
	t.n.claimed_role = ""
	t.w.day = 1
	t.n.pressure = 0.0
	MindPodium.press_role(t.w, t.n, true)
	var thought: Array = t.w.dlog.entries.filter(func(x): return x.get("actor", "") == t.n.id and str(x.get("data", {}).get("topic", "")) == "podium_claim")
	_check(not thought.is_empty() and not thought.back().data.has("cost_privacy") and thought.back().data.has("openness"), "pressed, privacy counts once")
	_check(not thought.is_empty() and is_equal_approx(float(thought.back().data.get("cost_gift_keeps_giving", 0.0)), -0.6), "and the gift that keeps giving costs half as much again on the first day (%s)" % str(thought.back().data if not thought.is_empty() else {}))
	_check(not thought.is_empty() and is_equal_approx(float(thought.back().data.get("urgency", 0.0)), Tuning.Meeting.PODIUM_PRESS_URGENCY), "with the press's urgency")

	# A bluffer names its scapegoat, or rarely doubts; a real Seer's chance isn't what it reads.
	t = _table()
	var liar = t.g.w.npcs.filter(func(m): return m.is_evil() and m.alive)[0]
	FixtureSeeds.inject_claim(liar, "seer", true, "an evil soul bluffing the Seer, as a bluff can")
	t.w.evil_plan["scapegoat"] = t.a.id
	var fake: Dictionary = {"day": 1, "role": "seer", "shared": true, "text": "x", "data": {"pair": [t.a.id, t.b.id], "yes": true}}
	lines = []
	MindMeeting._seer_yes_aside(t.w, liar, [fake], lines, [])
	_check(lines.back().text.contains(t.a.name) and t.w.meeting.accusations.any(func(a): return a.by == liar.id and a.target == t.a.id), "a bluffer names its scapegoat")
	liar.info_log.append(fake)
	# Evil's plan then moves to the other of the pair, the town warm on them: it keeps to its word at this meeting (Michael, Dec 30; playtest 57096).
	t.w.evil_plan["scapegoat"] = t.b.id
	t.w.evil_plan["demon_frame"] = t.b.id
	liar.pressure = 0.0
	liar.traits["confidence"] = 1.0
	liar.traits["composure"] = 0.0
	for who in t.w.living_good().filter(func(m): return not m in [t.a, t.b]).slice(0, 2):
		t.w.public_log.append({"day": t.w.day, "phase": C.EVENING, "by": who.id, "kind": "accusation", "subjects": [t.b.id]})
	t.w.public_log.append({"day": t.w.day, "phase": C.EVENING, "by": t.n.id, "kind": "reading", "subjects": [t.b.id]})
	var pick = MindMeeting._evil_nomination(t.w, liar, t.w.meeting, "")
	_check(pick == null or pick.nominee != t.b.id, "having named one of its pair, a bluffer doesn't nominate the other at that meeting (%s)" % str(pick))
	var said_so: Array = t.w.meeting.accusations
	t.w.meeting["accusations"] = []
	pick = MindMeeting._evil_nomination(t.w, liar, t.w.meeting, "")
	_check(pick != null and pick.nominee == t.b.id, "as it would have, not having said so (%s)" % str(pick))
	t.w.meeting["accusations"] = said_so
	_check(not MindMeeting.other_of_pair(t.w, liar, t.a.id), "it may nominate the one it named")
	GameMeeting._start_meeting(t.g)
	_check(not MindMeeting.other_of_pair(t.w, liar, t.b.id), "and may change its mind at a later meeting")
	t.w.evil_plan["scapegoat"] = ""
	var said: int = 0
	for i in range(400):
		lines = []
		MindMeeting._seer_yes_aside(t.w, liar, [fake], lines, [])
		said += lines.size()
	_check(said > 20 and said < 110, "and otherwise voices the doubt rarely (%d in 400)" % said)
