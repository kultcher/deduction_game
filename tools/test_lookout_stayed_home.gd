## The lookout's result, on every script (game/game_day_night.gd; Michael, Dec 24; playtest 73956): who the player saw
## leave their home, or "You saw nobody go out.", then "You didn't see A, B and C leave their homes."
##   godot --headless --path . --script res://tools/test_lookout_stayed_home.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const DayNight = preload("res://game/game_day_night.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var _checks: int = 0
var _fails: int = 0

func _check(ok: bool, label: String) -> void:
	_checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		_fails += 1
		push_error("FAIL: " + label)

func _passive(g) -> String:
	match g.state:
		"approach": return "decline"
		"talk": return "bye"
		"meeting": return "done" if g.town_quiet else "wait"
		"nomination": return "vote no" if g.w.meeting.pending.get("proceeded", false) else "hear"
	return "wait"

func _initialize() -> void:
	# The line itself: the usual list joining, and one alone by their own pronoun.
	var g0 = Game.new()
	g0.detailed_logging = false
	g0.new_case(3, 7)
	var ids: Array = g0.w.npcs.map(func(n): return n.id)
	var nm = func(i): return g0.w.by_id[ids[i]].name
	_check(DayNight.lookout_line(g0.w, [], true) == "" and DayNight.lookout_line(g0.w, [], false) == "", "nobody to name: no line")
	var poss = func(i): return {"she": "her", "he": "his"}.get(str(g0.w.by_id[ids[i]].pron), "their")
	_check(DayNight.lookout_line(g0.w, [ids[0]], false) == "You didn't see %s leave %s home." % [nm.call(0), poss.call(0)], "one unseen: by their own pronoun")
	_check(DayNight.lookout_line(g0.w, [ids[0]], true) == "You saw %s leave %s home." % [nm.call(0), poss.call(0)], "one seen, the same")
	var she: Array = ids.filter(func(i): return g0.w.by_id[i].pron == "she")
	var he: Array = ids.filter(func(i): return g0.w.by_id[i].pron == "he")
	_check(she.is_empty() or DayNight.lookout_line(g0.w, [she[0]], false).ends_with("leave her home."), "she: 'her home'")
	_check(he.is_empty() or DayNight.lookout_line(g0.w, [he[0]], false).ends_with("leave his home."), "he: 'his home'")
	_check(DayNight.lookout_line(g0.w, [ids[0], ids[1]], true) == "You saw %s and %s leave their homes." % [nm.call(0), nm.call(1)], "two: 'A and B'")
	_check(DayNight.lookout_line(g0.w, [ids[0], ids[1], ids[2]], false) == "You didn't see %s, %s and %s leave their homes." % [nm.call(0), nm.call(1), nm.call(2)], "three: 'A, B and C'")

	# A real night: a bounded, setup-only search for a deal whose first night falls on a block
	# with residents; the lookout is the player's own choice, and the walks are the night's own.
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		return {"ok": true} if g.w.npcs.filter(func(n): return n.home_block == "square").size() >= 2 else {}, 10)
	_check(not found.is_empty(), "a deal with two or more living on the Square")
	if found.is_empty():
		_finish()
		return
	var g = found.g
	var steps := 0
	while steps < 200 and not g.w.game_over and g.state != "night":
		g.command(_passive(g))
		steps += 1
	_check(g.state == "night", "the first night comes")
	var residents: Array = g.w.living().filter(func(n): return n.home_block == "square").map(func(n): return n.id)
	var reply: String = g.command("lookout square")
	var seen: Array = g.w.player_vigil_seen.duplicate()
	# Each resident is in exactly one of the two lists, out unseen or not: a gap would give the outing away (Michael, Dec 24).
	var unseen: Array = residents.filter(func(i): return not i in seen)
	_check(seen.all(func(i): return i in residents), "a lookout sees only the watched block's own residents leave")
	var saw: String = DayNight.lookout_line(g.w, seen, true) if not seen.is_empty() else "You saw nobody go out."
	var line: String = DayNight.lookout_line(g.w, unseen, false)
	_check(saw in reply, "the result says who was seen leaving (%s)" % saw)
	_check(unseen.is_empty() or line in reply, "and everyone who wasn't (%s)" % line)
	_check(not "did not leave" in reply and not "obody stirred" in reply, "and nothing claims anyone stayed in")
	var cards: Array = g.board.filter(func(c): return c.get("source", "") == "player" and int(c.get("day", -1)) == g.w.day - 1 and c.get("block", "") == "square" and c.get("kind", "") in ["vigil", "sighting"])
	_check(not cards.is_empty(), "the lookout makes a card")
	if not cards.is_empty():
		var text: String = str(cards.back().get("text", ""))
		_check(saw.substr(1) in text and (unseen.is_empty() or line in text), "which says both (%s)" % text)
		_check(cards.back().get("subject", []) == seen and cards.back().kind == ("vigil" if seen.is_empty() else "sighting"), "and is evidence only of who was seen")
		# The profile's "About them" lists it for each resident, seen or not (Michael, Jan 2; playtest 11604).
		_check(cards.back().get("not_seen", []) == unseen, "it keeps who wasn't seen apart from that")
		var panel = preload("res://ui/profile_panel.gd").new()
		root.add_child(panel)
		panel.setup(g, preload("res://ui/case_state.gd").new())
		panel.tab = 2
		for id in residents:
			panel.show_person(id)
			_check("#%d " % cards.back().n in panel.body.get_parsed_text(), "%s's page lists the lookout (%s)" % [g.w.by_id[id].name, "seen leaving" if id in seen else "not seen leaving"])
		var elsewhere: Array = g.w.living().filter(func(n): return n.home_block != "square")
		if not elsewhere.is_empty():
			panel.show_person(elsewhere[0].id)
			_check(not "#%d " % cards.back().n in panel.body.get_parsed_text(), "and nobody's who lives elsewhere")
		panel.queue_free()
	# Someone who goes out and is killed there was still seen leaving (Michael, Dec 29; playtest 90566). Placed on the night just past: who
	# walked, and that they and a neighbour at home are dead.
	var w = g.w
	var gone = w.by_id[residents[0]]
	var stayed = w.by_id[residents[1]]
	w.night_walkers = [{"id": gone.id, "block": "docks", "path": ["square", "docks"], "why": "test"}]
	gone.alive = false
	stayed.alive = false
	w.player_vigil = "square"
	w._night_sightings()
	_check(w.player_vigil_seen == [gone.id], "a walker killed that night was seen leaving, and somebody killed at home wasn't (%s)" % str(w.player_vigil_seen))
	_finish()

func _finish() -> void:
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
