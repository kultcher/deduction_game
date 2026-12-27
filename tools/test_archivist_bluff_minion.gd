extends SceneTree
## Which Minion a made-up Archivist reading names (Michael, Dec 27; docs/roles/archivist.md, Part 3): about two times in three one that isn't in play, and
## never the Revenant unless it's the only Minion in play. The deals are real ones, found by set-up alone; the draw is set by hand where a check needs it.
## Statistical cohort: the 20 ten-person deals from FixtureSeeds.SEEDS_FROM, with all ten in turn as the teller (injected: a good soul never makes one up; the
## draw goes by id alone, so it only adds draws); expected 2 in 3, within 0.1.

const C = preload("res://sim/content.gd")
const Archivist = preload("res://sim/roles/archivist.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks: int = 0
var fails: int = 0


func _check(ok: bool, what: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1


func _dealt(sd: int, npcs: int):
	var g = load("res://game/game.gd").new()
	g.detailed_logging = false
	g.new_case(sd, npcs)
	return g.w


func _roles(w) -> Array:
	return w.minion_ids.map(func(id): return str(w.by_id[id].role))


func _initialize() -> void:
	var told: int = 0
	var absent: int = 0
	var revenant: int = 0
	var only_revenant = null
	var with_revenant = null
	for sd in range(FixtureSeeds.SEEDS_FROM, FixtureSeeds.SEEDS_FROM + 20):
		var w = _dealt(sd, 10)
		var dealt: Array = _roles(w)
		if "revenant" in dealt and dealt.size() > 1 and with_revenant == null:
			with_revenant = w
		for n in w.npcs:
			var role: String = Archivist.bluff_minion(w, n.id, dealt[0])
			told += 1
			absent += int(not role in dealt)
			revenant += int(role == "revenant" and dealt != ["revenant"])
	for sd in range(FixtureSeeds.SEEDS_FROM, FixtureSeeds.SEEDS_FROM + 60):
		var w = _dealt(sd, 7)
		if _roles(w) == ["revenant"]:
			only_revenant = w
			break
	var share: float = absent / maxf(1.0, told)
	_check(told > 0 and absf(share - Tuning.Roles.ARCHIVIST.bluff_absent_role_chance) < 0.1, "a Minion that isn't in play, %d times in %d (%.2f)" % [absent, told, share])
	_check(revenant == 0, "never the Revenant while another Minion is in play")

	_check(with_revenant != null and only_revenant != null, "a deal with the Revenant and another Minion, and one with the Revenant alone")
	if with_revenant == null or only_revenant == null:
		_done()
		return
	var other: Array = _roles(with_revenant).filter(func(x): return x != "revenant")
	var n = with_revenant.evil_team()[0]
	with_revenant.decision_draw_override = func(_d, _p, _w, topic, _t, _e, draw, _n): return 0.99 if topic == "archivist_bluff_minion" else draw
	_check(Archivist.bluff_minion(with_revenant, n.id, "revenant") in other, "drawn to name one in play, it names another than the Revenant (%s)" % str(other))
	# The whole reading, as a bluffer makes it up on the first night (injected: the day is set back to it).
	var target = with_revenant.living_good()[0]
	var day: int = with_revenant.day
	with_revenant.day = 0
	var made: Dictionary = C.role_def("archivist").generate_bluff_reading(with_revenant, n, with_revenant.evil_plan, target.id, null, [])
	with_revenant.day = day
	_check(str(made.entry.data.role) in other and target.id in made.entry.data.pair and C.role_name(made.entry.data.role) in made.entry.text and C.role_name(made.entry.data.role) in made.why, "and its reading, words and reason all name the same one: %s" % made.entry.text)

	var m = only_revenant.evil_team()[0]
	only_revenant.decision_draw_override = func(_d, _p, _w, topic, _t, _e, draw, _n): return 0.99 if topic == "archivist_bluff_minion" else draw
	_check(Archivist.bluff_minion(only_revenant, m.id, "revenant") == "revenant", "the only Minion in play, the Revenant can be named")
	_check(Archivist.bluff_minion(only_revenant, m.id, "revenant", true) != "revenant", "but not while evil wants its own Revenant hanged")
	only_revenant.decision_draw_override = func(_d, _p, _w, topic, _t, _e, draw, _n): return 0.0 if topic == "archivist_bluff_minion" else draw
	var gone: String = Archivist.bluff_minion(only_revenant, m.id, "revenant")
	_check(gone != "revenant" and gone in only_revenant.case_script.minions, "and otherwise it names one on the script that isn't in play (%s)" % gone)
	_done()


func _done() -> void:
	print("test_archivist_bluff_minion: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
