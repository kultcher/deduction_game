extends SceneTree
## A night sighting told before the town is remembered by everyone there, whichever way it came to be said: in testimony, called on, as a
## reason to nominate, in a defence, or for or against a nominee (Michael, Dec 27; playtest 54667: Bartholomew's sighting of Odette, given
## as his reason to nominate, was on the player's board and in nobody's memory).
## A fixed cohort of 7-person games (SEEDS), played to their fourth day with the draws to accuse, nominate and bring out a reason set to yes, and with someone
## called on at each meeting who still has a sighting to tell. Every sighting card a meeting puts on the board is looked for in the memory
## of everyone good who was there. Injected: the town is made discreet (traits), so that sightings aren't all volunteered in testimony.

const C = preload("res://sim/content.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const CallOn = preload("res://sim/mind_call_on.gd")
const SEEDS: int = 5

var fails: int = 0
var checks: int = 0
var told: Dictionary = {}
var missed: Dictionary = {}
var twice: Array = []


func _check(ok: bool, what: String) -> void:
	checks += 1
	print(("  ok: " if ok else "  FAIL: ") + what)
	if not ok:
		fails += 1


func _holds(l, f: Dictionary) -> int:
	var n: int = 0
	for k in l.ledger:
		var c = l.ledger[k].get("meta", {}).get("workshop_card", {}) if l.ledger[k] is Dictionary else {}
		if c is Dictionary and str(c.get("kind", "")) == "sighting" and str(c.get("source", "")) == str(f.source) and c.get("subjects", []) == f.subject and int(c.get("observed_at", {}).get("day", -1)) == int(f.day):
			n += 1
	return n


func _command(g, cmd: String) -> void:
	var from: int = g.board.size()
	var route: String = "called on" if cmd.begins_with("call ") else ("at a nomination" if g.state == "nomination" else "")
	var there: Array = g.w.living()
	var noms: int = g.w.meeting.get("nominated", []).size()
	g.command(cmd)
	if g.w.phase != C.EVENING:
		return
	if route == "":
		route = "nominating or defending" if g.w.meeting.get("nominated", []).size() > noms else "testimony"
	for f in g.board.slice(from):
		if str(f.get("kind", "")) != "sighting" or int(f.get("phase", -1)) != C.NIGHT or f.has("via") or f.get("subject", []).size() != 1 or f.subject[0] == str(f.source):
			continue
		var src = g.w.by_id.get(str(f.source))
		if src == null or not src in there:
			continue
		for l in there:
			if l == src or l.is_evil():
				continue
			told[route] = int(told.get(route, 0)) + 1
			var n: int = _holds(l, f)
			if n == 0:
				missed[route] = missed.get(route, []) + ["%s: %s" % [l.id, f.text]]
			elif n > 1:
				twice.append(f.text)


func _initialize() -> void:
	for sd in range(FixtureSeeds.SEEDS_FROM, FixtureSeeds.SEEDS_FROM + SEEDS):
		var g = FixtureSeeds.play_to_meeting(sd, 1)
		if g == null:
			continue
		var w = g.w
		w.decision_draw_override = func(_d, _p, _who, topic, _t, _e, draw, _n): return 0.0 if str(topic) in ["nominate", "accuse", "reveal_to_nominate"] else draw
		for n in w.npcs:
			n.traits["discretion"] = 0.95
			n.traits["confidence"] = 0.1
		var called: int = -1
		for step in 400:
			if w.day > 4 or g.state == "over":
				break
			var cmd: String = str({"approach": "decline", "day": "wait", "talk": "bye", "night": "sleep", "nomination": "vote no" if w.meeting.get("pending", {}).get("proceeded", false) else "hear"}.get(g.state, ""))
			if g.state == "meeting":
				cmd = "done" if g.town_quiet else "wait"
				if called != w.day:
					called = w.day
					var held: Array = w.living().filter(func(n): return not n.silenced and not CallOn._untold_sightings(w, n).is_empty())
					if not held.is_empty():
						held[0].traits["confidence"] = 1.0   # injected: ready to say it when asked
						held[0].traits["discretion"] = 0.0
						cmd = "call " + held[0].name
			if cmd == "":
				break
			_command(g, cmd)
	print("  sightings told, by listener: ", told)
	for route in ["testimony", "called on", "nominating or defending"]:
		_check(int(told.get(route, 0)) > 0, "some sightings came out: %s (%d hearings)" % [route, int(told.get(route, 0))])
	for route in told:
		var m: Array = missed.get(route, [])
		_check(m.is_empty(), "all of them remembered: %s%s" % [route, "" if m.is_empty() else " (%d weren't: %s)" % [m.size(), m[0]]])
	_check(twice.is_empty(), "none is held twice%s" % ("" if twice.is_empty() else ": " + str(twice[0])))
	# The same telling delivered twice in a meeting is heard once; another day's is heard again.
	var g2 = FixtureSeeds.play_to_meeting(FixtureSeeds.SEEDS_FROM, 2)
	var w2 = g2.w
	var goods: Array = w2.living_good()
	var said: Dictionary = {"kind": "sighting", "subject": [goods[1].id], "block": "docks", "day": 1, "phase": C.NIGHT, "source": goods[0].id, "how": "street", "text": "x"}   # injected
	var Social = load("res://sim/social.gd")
	var sizes: Array = [goods[2].hearsay.size()]
	for again in [false, false, true]:
		if again:
			w2.day += 1
		Social.deliver_public_sighting(w2, goods[0], said)
		sizes.append(goods[2].hearsay.size())
	_check(sizes[1] == sizes[0] + 1 and sizes[2] == sizes[1] and sizes[3] == sizes[2] + 1, "told twice in one meeting, it's heard once, and heard again if it's told another day (%s)" % str(sizes))
	print("test_town_hears_sightings: %d/%d passed" % [checks - fails, checks])
	quit(1 if fails > 0 else 0)
