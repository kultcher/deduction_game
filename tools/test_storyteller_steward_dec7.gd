## Steward's Dec 7 Storyteller findings, as Michael approved them (Dec 7):
## A18, with the Storyteller off a broken Gravedigger draws the old way (every other role, no
## plausible/arbitrary split); the broken Seer's off coin is in test_storyteller_batch1.
## A19, the deal counts the ordinary Demon as a night-walker when scoring bluffs for walker cover.
## A20, the Minions the Sexton's bell stops carry a tag, the Changeling's included, and the deal
## reads it. A21, an Augur hanged at the meeting still learns its day at the start of the night.
extends SceneTree

const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const Tuning = preload("res://sim/tuning.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Deal = preload("res://sim/storyteller_deal.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Storyteller = preload("res://sim/storyteller.gd")

var checks: int = 0
var fails: int = 0


func _check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + msg)


func _init() -> void:
	Storyteller.mode_override = ""

	# ---- A19: walker cover counts the ordinary Demon. With a Minion that doesn't walk (the
	# Scion), a bluff pool with a night-walking gift scores apart from one without, for the
	# ordinary Demon as it does for a walking Minion; the day-killing Hexer doesn't walk.
	var walker: String = ""
	var sitter: String = ""
	for r in C.GOOD_ROLES:
		var t: Array = ScriptDef.tags_of(r)
		if walker == "" and "night_walker" in t:
			walker = r
		elif sitter == "" and not ("night_walker" in t) and not Deal.is_curated_ongoing_info(r) and r not in ["sexton", "veteran", "warden"]:
			sitter = r
	var with_w: Array = [walker, sitter]
	var without_w: Array = [sitter, sitter]
	var d_gap: float = Deal._score_bluffs(with_w, ["scion"], "demon") - Deal._score_bluffs(without_w, ["scion"], "demon")
	var p_gap: float = Deal._score_bluffs(with_w, ["poisoner"], "daykiller") - Deal._score_bluffs(without_w, ["poisoner"], "daykiller")
	var h_gap: float = Deal._score_bluffs(with_w, ["scion"], "daykiller") - Deal._score_bluffs(without_w, ["scion"], "daykiller")
	_check(not is_zero_approx(d_gap) and is_equal_approx(d_gap, p_gap), "the ordinary Demon's walks want walker cover, as a walking Minion's do (%+.2f, %+.2f; %s vs %s)" % [d_gap, p_gap, walker, sitter])
	_check(not is_equal_approx(h_gap, d_gap), "a Hexer with a Scion has no night walker to cover (%+.2f)" % h_gap)

	# ---- A20: the bell's Minions carry a tag, the Changeling's included, and nobody else's.
	for m in ["poisoner", "scion", "revenant", "brute", "changeling"]:
		_check("bell_stopped" in ScriptDef.tags_of(m), "the bell stops the %s (tagged)" % m)
	for r in C.GOOD_ROLES + ["demon"]:
		if "bell_stopped" in ScriptDef.tags_of(r):
			_check(false, "%s isn't a Minion the bell stops" % r)
	_check(not ("bell_stopped" in ScriptDef.TAG_NAMES), "the tag stays internal (not in the script editor's or wiki's tag names)")

	# ---- A21 and A18 on a dealt 10-NPC case: two good souls given the Augur's and the
	# Gravedigger's gifts by hand (the Seer/Augur rule rarely deals an Augur beside a Gravedigger).
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		return {"ok": true} if g.w.npcs.filter(func(m): return not m.is_evil() and m.secret_mod == "").size() >= 4 else {}, 10)
	_check(not found.is_empty(), "found a 10-NPC deal with four unburdened good souls")
	if found.is_empty():
		_finish()
		return
	var w = found.g.w
	var Augur = C.role_def("augur")
	var plain: Array = w.npcs.filter(func(m): return not m.is_evil() and m.secret_mod == "")
	var a = plain[0]
	a.role = "augur"
	plain[1].role = "gravedigger"
	# The Augur worked the morning and spent the afternoon at the tavern on day 2, then was hanged.
	w.day = 2
	w.phase = C.NIGHT
	a.work_phases = [C.MORNING]
	a.history[w.time_key(2, C.AFTERNOON)] = "tavern"
	a.alive = false
	a.death_day = 2
	a.death_cause = "executed"
	a.info_log = a.info_log.filter(func(e): return e.get("role", "") != "augur")
	# The night-start hook's choice of Augur, as resolve_night makes it.
	var picked = w.living_with_role("augur")
	if picked == null:
		for m in w.npcs:
			if m.role == "augur" and not m.alive and int(m.death_day) == w.day:
				picked = m
				break
	_check(picked == a, "the hook finds the Augur hanged this evening")
	if picked != null:
		Augur.run_night_start(w, picked, Mind)
	var got: Array = a.info_log.filter(func(e): return e.get("role", "") == "augur" and int(e.get("day", -1)) == 2)
	_check(got.size() == 1 and int(got[0].get("phase", -1)) == C.EVENING, "a hanged Augur still learns its day, stamped that evening, for a Medium to relay (%d)" % got.size())
	a.death_day = 1
	var picked2 = w.living_with_role("augur")
	if picked2 == null:
		for m in w.npcs:
			if m.role == "augur" and not m.alive and int(m.death_day) == w.day:
				picked2 = m
	_check(picked2 == null, "one dead since an earlier day learns nothing")

	# ---- A18, the Gravedigger: off, a broken reading draws among every other role in town and the
	# Minions, as before the Storyteller.
	var gd = w.npcs.filter(func(m): return m.role == "gravedigger" and not m.is_evil())[0]
	var hanged = w.npcs.filter(func(m): return m != gd and m != a and not m.is_evil())[0]
	hanged.alive = false
	hanged.death_day = 2
	hanged.death_cause = "executed"
	w.executions.append({"day": 2, "id": hanged.id, "yes": [], "no": [], "player_yes": false})
	gd.poisoned = true
	w.executed_today = hanged.id
	w.storyteller.mode = "off"
	var seen: Dictionary = {}
	var GD = C.role_def("gravedigger")
	for i in 300:
		var e: Dictionary = GD.generate_reading(w, gd, {}, Mind)
		if not e.is_empty():
			seen[str(e.get("data", {}).get("role", ""))] = true
	var pool: Array = (w.case_script.town + w.case_script.minions).filter(func(x): return x != hanged.role and x != "hearthwitch")
	_check(not seen.is_empty() and seen.keys().all(func(r): return r in pool) and seen.size() >= mini(pool.size(), 6), "off, a broken Gravedigger draws among every other role, as before (%d of %d seen)" % [seen.size(), pool.size()])
	_finish()


func _finish() -> void:
	if fails == 0:
		print("test_storyteller_steward_dec7: ALL %d CHECKS PASSED" % checks)
		quit(0)
	else:
		printerr("test_storyteller_steward_dec7: %d/%d FAILED" % [fails, checks])
		quit(1)
