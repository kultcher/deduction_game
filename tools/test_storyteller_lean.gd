## The Storyteller's hand during play (sim/storyteller.gd; Storyteller Phase 2 framework):
## the nightly read of the town and its thresholds, the modes, the lean's share, `choose` and
## `choose_chance`, the separate random stream, the drama tracker, and the setup-choice count.
## Builds the town's suspicion by hand on a dealt 10-NPC case and calls `read_town` directly.
extends SceneTree

const Game = preload("res://game/game.gd")
const Storyteller = preload("res://sim/storyteller.gd")
const Tuning = preload("res://sim/tuning.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks: int = 0
var fails: int = 0


func _check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + msg)


## A dealt 10-NPC case at `sd`.
func _case(sd: int):
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(sd, 10)
	return g.w


## The first seed from `from` whose 10-NPC deal fits the thresholds checks: two Minions besides
## the Demon and at least six good townsfolk (tools/fixture_seeds.gd).
func _find_seed(from: int) -> int:
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var w = g.w
		var mins: int = w.npcs.filter(func(n): return n.id in w.minion_ids).size()
		var goods: int = w.npcs.filter(func(n): return not n.is_evil()).size()
		return {"ok": true} if mins >= 2 and goods >= 6 and w.demon() != null else {}, 10, from)
	return int(found.get("seed", -1))


## Every living good NPC holds the same suspicion of each person: `level[id]`, 0 otherwise.
func _set_town(w, level: Dictionary) -> void:
	for g in w.npcs:
		if g.is_evil():
			continue
		for m in w.npcs:
			if m != g:
				g.suspicion[m.id] = float(level.get(m.id, 0.0))


func _goods(w) -> Array:
	return w.npcs.filter(func(n): return not n.is_evil())


func _minions(w) -> Array:
	return w.npcs.filter(func(n): return n.id in w.minion_ids)


func _read(w, night: int) -> String:
	w.day = night
	w.storyteller.read_town(w)
	return w.storyteller.lean


func _init() -> void:
	Storyteller.mode_override = ""

	# ---- 1. Made at setup; night 0 leans evil; the read draws nothing from the world's stream.
	var seed_a: int = _find_seed(FixtureSeeds.SEEDS_FROM)
	var seed_b: int = _find_seed(seed_a + 1)
	_check(seed_a >= 0 and seed_b >= 0, "found two 10-NPC deals with two Minions and six good townsfolk (%d, %d)" % [seed_a, seed_b])
	if seed_a < 0 or seed_b < 0:
		printerr("test_storyteller_lean: no fixture deal found")
		quit(1)
		return
	var w = _case(seed_a)
	var st = w.storyteller
	_check(st != null and st.mode == "auto", "a dealt case has a Storyteller in auto mode (got %s)" % (st.mode if st != null else "none"))
	_check(not st.reads.is_empty() and st.reads[0].night == 0 and st.reads[0].lean == "evil", "night 0 leans evil: %s" % str(st.reads.slice(0, 1)))
	_check(w.dlog.entries.any(func(e): return e["type"] == "storyteller_read"), "the night's read is in the dev log")
	var dm = w.demon()
	var mins: Array = _minions(w)
	var goods: Array = _goods(w)
	_check(mins.size() >= 2 and goods.size() >= 6, "the 10-NPC case has two Minions and enough good townsfolk")

	# ---- 2. The thresholds (Michael, Nov 29).
	var state0: String = str(w.rng.state)
	_set_town(w, {dm.id: 0.9})
	_check(_read(w, 1) == "evil", "the Demon leading the town's suspicion leans evil")
	_check(str(w.rng.state) == state0, "reading the town draws nothing from the world's stream")
	_set_town(w, {mins[0].id: 0.8, mins[1].id: 0.7, goods[0].id: 0.6})
	_check(_read(w, 2) == "evil", "two Minions in the top three lean evil (got %s, %s)" % [st.lean, str(st.reads[-1])])
	var lv: Dictionary = {}
	for i in goods.size():
		lv[goods[i].id] = 0.9 - 0.05 * i
	_set_town(w, lv)
	_check(_read(w, 1) == "good", "no evil in the top half leans good (got %s, %s)" % [st.lean, str(st.reads[-1])])
	_set_town(w, {goods[0].id: 0.9, mins[0].id: 0.8, goods[1].id: 0.7, goods[2].id: 0.6})
	_check(_read(w, 1) == "neutral", "one evil in the top three, the Demon not first: neutral (got %s)" % st.lean)
	_set_town(w, {dm.id: 0.9})
	_check(_read(w, Tuning.Storyteller.LEAN_LAST_NIGHT + 1) == "neutral", "past the last leaning night, auto is neutral")

	# ---- 3. A hanged evil counts as one of the top three.
	var w2 = _case(seed_b)
	var mins2: Array = _minions(w2)
	var goods2: Array = _goods(w2)
	mins2[0].alive = false
	w2.executions.append({"day": 1, "id": mins2[0].id})
	_set_town(w2, {mins2[1].id: 0.8, goods2[0].id: 0.7, goods2[1].id: 0.6})
	_check(_read(w2, 2) == "evil", "a hanged Minion plus a Minion in the top three leans evil (got %s, %s)" % [w2.storyteller.lean, str(w2.storyteller.reads[-1])])
	_set_town(w2, {goods2[0].id: 0.9, goods2[1].id: 0.8, goods2[2].id: 0.7})
	_check(_read(w2, 2) != "good", "a hanged evil keeps the town from leaning good")

	# ---- 4. The forced modes.
	st.mode = "good"
	_set_town(w, {dm.id: 0.9})
	_check(_read(w, 1) == "good", "the good arm leans good even with the Demon first")
	_check(_read(w, 5) == "good", "the good arm leans good on every night")
	st.mode = "evil"
	_check(_read(w, 6) == "evil", "the evil arm leans evil on every night")
	st.mode = "neutral"
	_check(_read(w, 1) == "neutral", "the neutral arm never leans")
	st.mode = "off"
	_check(_read(w, 1) == "neutral", "off never leans")

	# ---- 5. choose / choose_chance.
	var score := func(o): return {"a": 1.0, "b": 0.0, "c": -1.0}[o]
	st.mode = "off"
	var r0: String = str(w.rng.state)
	var s0: String = str(st.rng.state)
	st.choose(w, "test", ["a", "b", "c"], score)
	_check(str(w.rng.state) != r0 and str(st.rng.state) == s0, "off: a choice is the world's own draw")
	r0 = str(w.rng.state)
	st.choose_chance(w, "test", 0.5, true)
	_check(str(w.rng.state) != r0, "off: a chance is the world's own draw")
	st.mode = "evil"
	_read(w, 1)
	r0 = str(w.rng.state)
	var evil_picks: Array = []
	for i in 20:
		evil_picks.append(st.choose(w, "test_evil", ["a", "b", "c"], score))
	_check(st.choose(w, "test_evil_ability", ["a", "b", "c"], score, {}, false, true) == "a", "leaning evil, an evil ability's choice still goes evil's way")
	_check(evil_picks.all(func(p): return p == "a"), "leaning evil at full share picks the option that helps evil: %s" % str(evil_picks))
	_check(str(w.rng.state) == r0, "an active Storyteller's choices draw nothing from the world's stream")
	_check(st.choose_chance(w, "test_ch", 0.1, true) == true and st.choose_chance(w, "test_ch", 0.9, false) == false, "leaning evil, a chance comes out evil's way")
	_check(int(st.choices.get("test_evil", {}).get("favoured_evil", 0)) == 20, "choices are counted by kind and favour: %s" % str(st.choices.get("test_evil", {})))
	_check(w.dlog.entries.any(func(e): return e["type"] == "storyteller_choice" and e["data"].get("kind", "") == "test_evil"), "a choice is in the dev log")
	_check(st.drama.any(func(d): return d.kind == "choice" and str(d.get("picked", "")) == "a"), "a leaned choice is kept for the reveal")
	var tie_picks: Dictionary = {}
	for i in 40:
		tie_picks[st.choose(w, "test_tie", ["a", "a2", "c"], func(o): return {"a": 1.0, "a2": 1.0, "c": -1.0}[o])] = true
	_check(tie_picks.has("a") and tie_picks.has("a2") and not tie_picks.has("c"), "ties among the lean's best are drawn from the Storyteller's stream: %s" % str(tie_picks.keys()))
	st.mode = "good"
	_read(w, 1)
	_check(st.choose(w, "test_good", ["a", "b", "c"], score) == "c", "leaning good picks the option that helps good")
	_check(st.choose_chance(w, "test_ch", 0.9, true) == false, "leaning good, a chance comes out good's way")
	var ev_picks: Dictionary = {}
	for i in 60:
		ev_picks[st.choose(w, "test_evil_ability", ["a", "b", "c"], score, {}, false, true)] = true
	_check(ev_picks.size() == 3 and int(st.choices["test_evil_ability"].favoured_good) == 0, "leaning good, an evil ability's choice is drawn evenly, never good's way: %s" % str(ev_picks.keys()))
	var ev_ch: Dictionary = {}
	for i in 60:
		ev_ch[st.choose_chance(w, "test_evil_ability_ch", 0.5, true, {}, false, true)] = true
	_check(ev_ch.size() == 2, "leaning good, an evil ability's chance is drawn at its odds")
	var flat: Dictionary = {}
	for i in 60:
		flat[st.choose(w, "test_flat", ["a", "b"], func(_o): return 0.0)] = true
	_check(flat.size() == 2 and int(st.choices["test_flat"].even) == 60, "options that all score alike are drawn evenly and count as even")

	# ---- 6. Auto's share: about LEAN_SHARE of choices lean; setup choices about SETUP_LEAN_SHARE.
	st.mode = "auto"
	_set_town(w, {dm.id: 0.9})
	_check(_read(w, 1) == "evil", "auto with the Demon first leans evil")
	for i in 2000:
		st.choose(w, "share_play", ["a", "b", "c"], score)
		st.choose(w, "share_setup", ["a", "b", "c"], score, {}, true)
	var play_share: float = st.choices["share_play"].favoured_evil / 2000.0
	var setup_share: float = st.choices["share_setup"].favoured_evil / 2000.0
	_check(absf(play_share - Tuning.Storyteller.LEAN_SHARE) < 0.04, "auto leans about LEAN_SHARE of choices (%.3f)" % play_share)
	_check(absf(setup_share - Tuning.Storyteller.SETUP_LEAN_SHARE) < 0.04, "auto leans about SETUP_LEAN_SHARE of setup choices (%.3f)" % setup_share)

	# ---- 7. Same seed, same Storyteller.
	var wa = _case(seed_a)
	var wb = _case(seed_a)
	var pa: Array = []
	var pb: Array = []
	for i in 30:
		pa.append(wa.storyteller.choose(wa, "det", ["a", "b", "c"], score))
		pb.append(wb.storyteller.choose(wb, "det", ["a", "b", "c"], score))
	_check(pa == pb, "the same seed gives the same Storyteller choices")
	_check(str(wa.storyteller.rng.state) != str(_case(seed_b).storyteller.rng.state), "another seed gives another stream")

	# ---- 8. Scripted cases keep the Storyteller out; the mode override reaches new cases.
	var gs = Game.new()
	gs.detailed_logging = false
	gs.new_case(seed_a, 10, null, {"no_burdens": true})
	_check(gs.w.storyteller.mode == "off", "a scripted case has the Storyteller off")
	Storyteller.mode_override = "neutral"
	_check(_case(seed_a).storyteller.mode == "neutral", "autoplay's --storyteller reaches new cases")
	Storyteller.mode_override = ""

	# ---- 8b. The player's Storyteller setting (Michael, Dec 6; renamed Dec 7: Friendly, Impartial
	# (off: the old draws), Balanced, Spiteful): fixed for the case, balanced by default; tools'
	# override wins; a scripted case stays off whatever the setting. Keys saved before the rename
	# still load, the old "neutral" as Balanced (Michael, Dec 7: players can't pick it now).
	var expect_modes: Dictionary = {"friendly": "good", "impartial": "off", "balanced": "auto", "spiteful": "evil",
		"favours_good": "good", "neutral": "auto", "favours_evil": "evil"}
	for setting in expect_modes:
		var gx = Game.new()
		gx.detailed_logging = false
		gx.storyteller_setting = setting
		gx.new_case(seed_a, 10)
		_check(gx.w.storyteller.mode == expect_modes[setting] and gx.w.storyteller_setting == setting,
			"the %s setting gives the %s mode (got %s)" % [setting, expect_modes[setting], gx.w.storyteller.mode])
		_check(gx.w.dlog.entries.any(func(e): return e["type"] == "storyteller_setting") == (setting != "balanced"),
			"the %s setting is logged for replay only when it isn't the default" % setting)
	_check(Game.new().storyteller_setting == "balanced", "a new game's setting is balanced")
	_check(Storyteller.PLAYER_SETTINGS == ["friendly", "balanced", "spiteful"] and Storyteller.PLAYER_SETTINGS.all(func(k): return Storyteller.SETTINGS.has(k)), "the player picks Friendly, Balanced or Spiteful; Impartial stays internal")
	var gev = Game.new()
	gev.detailed_logging = false
	gev.storyteller_setting = "spiteful"
	gev.new_case(seed_a, 10)
	_check(gev.w.storyteller.reads.all(func(r): return r.lean == "evil"), "spiteful leans evil from night 0")
	var gr = load("res://tools/log_replay.gd").new_game(gev.w.dlog.entries.duplicate(true))
	_check(gr != null and gr.storyteller_setting == "spiteful" and gr.w.storyteller.mode == "evil", "a replayed log keeps its Storyteller setting")
	var gsc = Game.new()
	gsc.detailed_logging = false
	gsc.storyteller_setting = "spiteful"
	gsc.new_case(seed_a, 10, null, {"no_burdens": true})
	_check(gsc.w.storyteller.mode == "off", "a scripted case stays off whatever the setting")
	Storyteller.mode_override = "neutral"
	var gov = Game.new()
	gov.detailed_logging = false
	gov.storyteller_setting = "spiteful"
	gov.new_case(seed_a, 10)
	_check(gov.w.storyteller.mode == "neutral", "a tool's --storyteller override wins over the setting")
	Storyteller.mode_override = ""

	# ---- 9. Setup choices: one per good holder of a listed role.
	var w9 = _case(seed_a)
	var expect: int = 0
	var marked: bool = w9.npcs.any(func(n): return n.secret_mod == "marked")
	for n in w9.npcs:
		if not n.is_evil() and (Storyteller.SETUP_CHOICES.has(n.role) or (marked and Storyteller.SETUP_MARKED_CHOICES.has(n.role))):
			expect += 1
	_check(Storyteller.setup_choices(w9).size() == expect, "setup_choices lists each good holder of a listed role (%d)" % expect)
	var sm: Dictionary = w9.storyteller.summary()
	_check(sm.mode == "auto" and sm.leans == ["evil"] and int(sm.nights_by_lean.evil) == 1, "the sweep summary: mode, leans by night: %s" % str(sm))

	if fails == 0:
		print("test_storyteller_lean: ALL %d CHECKS PASSED" % checks)
		quit(0)
	else:
		printerr("test_storyteller_lean: %d/%d FAILED" % [fails, checks])
		quit(1)
