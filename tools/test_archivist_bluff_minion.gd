extends SceneTree
## Which Minion a made-up Archivist reading names (Michael, Dec 27; docs/roles/archivist.md, Part 3): about two times in three one that isn't in play, and
## the Revenant only about one time in ten while another Minion is in play. The deals are real ones, found by set-up alone; the draw is set by hand where a check needs it.
## Statistical cohort: the 20 ten-person deals from FixtureSeeds.SEEDS_FROM, with all ten in turn as the teller (injected: a good soul never makes one up; the
## draw goes by id alone, so it only adds draws); expected 2 in 3 of the rest, within 0.1, and the Revenant 1 in 10, within 0.05.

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
			absent += int(role != "revenant" and not role in dealt)
			revenant += int(role == "revenant")
	for sd in range(FixtureSeeds.SEEDS_FROM, FixtureSeeds.SEEDS_FROM + 60):
		var w = _dealt(sd, 7)
		if _roles(w) == ["revenant"]:
			only_revenant = w
			break
	var share: float = absent / maxf(1.0, told - revenant)
	var rv_share: float = revenant / maxf(1.0, told)
	_check(told > 0 and absf(share - Tuning.Roles.ARCHIVIST.bluff_absent_role_chance) < 0.1, "a Minion that isn't in play, %d times in %d (%.2f)" % [absent, told - revenant, share])
	_check(absf(rv_share - Tuning.Roles.ARCHIVIST.bluff_revenant_chance) < 0.05, "the Revenant, with another Minion in play, %d times in %d (%.2f)" % [revenant, told, rv_share])

	_check(with_revenant != null and only_revenant != null, "a deal with the Revenant and another Minion, and one with the Revenant alone")
	if with_revenant == null or only_revenant == null:
		_done()
		return
	var other: Array = _roles(with_revenant).filter(func(x): return x != "revenant")
	var n = with_revenant.evil_team()[0]
	with_revenant.decision_draw_override = func(_d, _p, _w, topic, _t, _e, draw, _n): return 0.0 if topic == "archivist_bluff_revenant" else draw
	_check(Archivist.bluff_minion(with_revenant, n.id, other[0]) == "revenant", "drawn to, it names the Revenant")
	_check(Archivist.bluff_minion(with_revenant, n.id, other[0], true) != "revenant", "but not while evil wants its own Revenant hanged")
	with_revenant.decision_draw_override = func(_d, _p, _w, topic, _t, _e, draw, _n): return 0.99 if topic in ["archivist_bluff_minion", "archivist_bluff_revenant"] else draw
	_check(Archivist.bluff_minion(with_revenant, n.id, "revenant") in other, "drawn to name one in play and not that one, it names another (%s)" % str(other))
	# The whole reading, as a bluffer makes it up on the first night (injected: the day is set back to it).
	var target = with_revenant.living_good()[0]
	var day: int = with_revenant.day
	with_revenant.day = 0
	var made: Dictionary = C.role_def("archivist").generate_bluff_reading(with_revenant, n, with_revenant.evil_plan, target.id, null, [])
	with_revenant.day = day
	_check(str(made.entry.data.role) in other and target.id in made.entry.data.pair and C.role_name(made.entry.data.role) in made.entry.text and C.role_name(made.entry.data.role) in made.why, "and its reading, words and reason all name the same one: %s" % made.entry.text)

	# A Gainsayer tells the town that Minion isn't here, and the reading is still untold (injected: the Gainsayer's claim and word).
	var Evil = load("res://sim/evil.gd")
	var FabricationCheck = load("res://sim/fabrication_check.gd")
	var rd = C.role_def("archivist")
	var absent_role: String = with_revenant.case_script.minions.filter(func(x): return x != "revenant" and x != "breathstealer" and not (x in _roles(with_revenant)))[0]
	var goods: Array = with_revenant.living_good()
	var lie: Dictionary = {"role": "archivist", "day": 0, "fake": true, "shared": false, "data": {"pair": [goods[0].id, goods[1].id], "role": absent_role}, "text": "x"}
	_check(rd.bluff_alternatives(with_revenant, n, {}, "", null, lie).all(func(a): return str(a.entry.data.role) == absent_role), "with nothing said against it, its other readings keep the %s" % C.role_name(absent_role))
	var gs = goods[2]
	FixtureSeeds.inject_claim(gs, "gainsayer", true, "only the word it gives the town matters here")
	var word: Dictionary = {"role": "gainsayer", "day": 0, "data": {"minion": absent_role, "secret": "", "person": ""}, "shared": true, "true": true, "text": "x"}
	gs.info_log.append(word)
	_check(rd.bluff_alternatives(with_revenant, n, {}, "", null, lie).all(func(a): return str(a.entry.data.role) == absent_role), "nor does a Gainsayer's word the town hasn't heard change that")
	Evil.note_told_town(with_revenant, gs.id, word)
	var alts: Array = rd.bluff_alternatives(with_revenant, n, {}, "", null, lie)
	_check(not alts.is_empty() and alts.all(func(a): return not str(a.entry.data.role) in [absent_role, "revenant"] and a.entry.data.pair == lie.data.pair), "ruled out before the town, it can name the same two with another Minion (%s)" % str(alts.map(func(a): return a.entry.data.role)))
	with_revenant.decision_draw_override = func(_d, _p, _w, topic, _t, _e, draw, _n): return 0.0 if topic == "notice_self_incrimination" else draw
	var vetted: Dictionary = FabricationCheck.vet(with_revenant, n, lie.duplicate(true), func(): return alts.map(func(a): return {"entry": a.entry.merged({"role": "archivist", "day": 0}), "why": a.why}), "", true)
	_check(vetted.outcome == "reworked" and str(vetted.entry.data.role) != absent_role, "and a liar who notices tells that one instead (%s, lift %s)" % [vetted.outcome, str(vetted.entry.get("vet", {}).get("lift"))])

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
