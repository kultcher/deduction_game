## The lookout's result names the watched block's residents nobody saw go out (game/game_day_night.gd;
## Michael, Dec 21; playtest 73956): "No one stirred." or who went out, then "A, B and C did not
## leave their homes."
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
	_check(DayNight.stayed_home_line(g0.w, []) == "", "nobody to name: no line")
	var poss = func(i): return {"she": "her", "he": "his"}.get(str(g0.w.by_id[ids[i]].pron), "their")
	_check(DayNight.stayed_home_line(g0.w, [ids[0]]) == "%s did not leave %s home." % [nm.call(0), poss.call(0)], "one: by their own pronoun (%s)" % DayNight.stayed_home_line(g0.w, [ids[0]]))
	var she: Array = ids.filter(func(i): return g0.w.by_id[i].pron == "she")
	var he: Array = ids.filter(func(i): return g0.w.by_id[i].pron == "he")
	_check(she.is_empty() or DayNight.stayed_home_line(g0.w, [she[0]]).ends_with("did not leave her home."), "she: 'her home'")
	_check(he.is_empty() or DayNight.stayed_home_line(g0.w, [he[0]]).ends_with("did not leave his home."), "he: 'his home'")
	_check(DayNight.stayed_home_line(g0.w, [ids[0], ids[1]]) == "%s and %s did not leave their homes." % [nm.call(0), nm.call(1)], "two: 'A and B'")
	_check(DayNight.stayed_home_line(g0.w, [ids[0], ids[1], ids[2]]) == "%s, %s and %s did not leave their homes." % [nm.call(0), nm.call(1), nm.call(2)], "three: 'A, B and C'")

	# A script whose Demon may be the Vindictus (Michael, Dec 24), on every night: what the player didn't see, never who
	# stayed in. The role isn't built yet, so its name alone goes on the script.
	var g1 = Game.new()
	g1.detailed_logging = false
	g1.new_case(3, 7)
	g1.w.case_script.demons = ["demon", "vindictus"]
	_check(DayNight.stayed_home_line(g1.w, [ids[0], ids[1], ids[2]]) == "You didn't see %s, %s and %s leave their homes." % [nm.call(0), nm.call(1), nm.call(2)], "a Vindictus script: \"You didn't see A, B and C leave their homes.\"")
	_check(DayNight.stayed_home_line(g1.w, [ids[0]]) == "You didn't see %s leave %s home." % [nm.call(0), poss.call(0)], "and one alone")
	_vindictus_night()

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
	var stayed: Array = residents.filter(func(i): return not i in seen and not g.w.by_id[i].out_last_night)
	# Nobody who went out that night is named as staying in, seen or not (a walker killed out
	# there is missing from the sightings: Codex on #1201).
	var walked: Array = residents.filter(func(i): return g.w.by_id[i].out_last_night)
	_check(walked.all(func(i): return not (g.w.by_id[i].name + " did not") in reply and not (g.w.by_id[i].name + ",") in DayNight.stayed_home_line(g.w, stayed) and not (g.w.by_id[i].name + " and") in DayNight.stayed_home_line(g.w, stayed)),
		"no resident who walked that night is named as staying in")
	var line: String = DayNight.stayed_home_line(g.w, stayed)
	_check(stayed.is_empty() or line in reply, "the result names who stayed in (%s)" % line)
	_check(seen.all(func(i): return not g.w.by_id[i].name + " did not" in reply and not (", " + g.w.by_id[i].name) in line),
		"no one seen going out is named as staying in")
	var card: Dictionary = g.board.filter(func(c): return c.get("source", "") == "player" and int(c.get("day", -1)) == g.w.day - 1 and c.get("block", "") == "square" and c.get("kind", "") in ["vigil", "sighting"]).back() if not g.board.is_empty() else {}
	_check(stayed.is_empty() or line in str(card.get("text", "")), "the card says it too (%s)" % str(card.get("text", "")))
	_finish()

## A night's lookout on that script: nobody unseen is missing from the list, which would show they were out. The hidden
## walk is made here, since the role that hides one isn't built yet.
func _vindictus_night() -> void:
	var g = FixtureSeeds.search_deal(func(d):
		return {"ok": true} if d.w.npcs.filter(func(n): return n.home_block == "square").size() >= 2 else {}, 10).g
	g.w.case_script.demons = ["demon", "vindictus"]
	var steps := 0
	while steps < 200 and not g.w.game_over and g.state != "night":
		g.command(_passive(g))
		steps += 1
	var residents: Array = g.w.living().filter(func(n): return n.home_block == "square").map(func(n): return n.id)
	var reply: String = g.command("lookout square")
	var unseen: Array = residents.filter(func(i): return not i in g.w.player_vigil_seen)
	_check(unseen.is_empty() or DayNight.stayed_home_line(g.w, unseen) in reply, "everyone unseen is named, out or not (%d of %d)" % [unseen.size(), residents.size()])
	g.w.player_vigil_seen = []   # as a blackout leaves it: one resident out, and nobody seen
	g.w.by_id[residents[0]].out_last_night = true
	_check(DayNight.unseen_residents(g.w, residents) == residents, "one who was out and hidden is named with the rest")
	g.w.case_script.demons = ["demon"]
	_check(not residents[0] in DayNight.unseen_residents(g.w, residents), "where on any other script they're left out")
	_check(not "did not leave" in reply and not "obody stirred" in reply, "and nothing says who stayed in")

func _finish() -> void:
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
