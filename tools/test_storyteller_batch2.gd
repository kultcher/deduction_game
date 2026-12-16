## Storyteller Phase 2, batch 2 (sim/storyteller.gd; Michael, Dec 6-7): the Augur learns of the
## day at the start of the night (stamped as of that day's evening) and mirrors the Seer (a Marked Hot per lean, a broken level
## wrong 75% of the time, never simply working, and leaning evil: the Demon's level reads Cold,
## a Marked soul's stands); the Archivist names the Revenant a quarter as often (a weighted
## draw). Calls the Augur's hooks on a dealt 10-NPC case, with the lean set by hand.
extends SceneTree

const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const Tuning = preload("res://sim/tuning.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Storyteller = preload("res://sim/storyteller.gd")

var checks: int = 0
var fails: int = 0


func _check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + msg)


func _lean(w, mode: String) -> void:
	w.storyteller.mode = mode
	var d: int = w.day
	w.storyteller.read_town(w)
	w.day = d


## Everyone's afternoon of day 2 at `other`; the Augur works the morning and spends the
## afternoon at `loc`.
func _stage(w, a, loc: String, other: String) -> void:
	w.day = 2
	w.phase = C.NIGHT
	a.work_phases = [C.MORNING]
	a.history[w.time_key(2, C.AFTERNOON)] = loc
	for m in w.npcs:
		if m != a:
			m.history[w.time_key(2, C.AFTERNOON)] = other
			if m.secret_mod == "marked":
				m.secret_mod = ""


func _levels(w, Augur, a, n: int) -> Dictionary:
	var out: Dictionary = {"cold": 0, "warm": 0, "hot": 0}
	for i in n:
		a.info_log = a.info_log.filter(func(e): return e.get("role", "") != "augur")
		var e: Dictionary = Augur.generate_reading(w, a, {"night_start": true}, Mind)
		out[str(e.data.level)] += 1
	return out


func _init() -> void:
	Storyteller.mode_override = ""
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var w = g.w
		var goods: Array = w.npcs.filter(func(m): return not m.is_evil() and m.secret_mod == "")
		return {"ok": true} if goods.size() >= 4 and w.demon() != null else {}, 10)
	_check(not found.is_empty(), "found a 10-NPC deal with four unburdened good souls")
	if found.is_empty():
		printerr("test_storyteller_batch2: no fixture deal found")
		quit(1)
		return
	var w = found.g.w
	var st = w.storyteller
	var Augur = C.role_def("augur")
	var goods: Array = w.npcs.filter(func(m): return not m.is_evil() and m.secret_mod == "")
	var a = goods[0]
	var demon = w.by_id[w.demon_id]
	var loc: String = "tavern"
	var other: String = "wharf"

	# ---- 1. Timing: the Augur reads at the start of the night, stamped night, never in the
	# evening (Michael, Dec 7), and the judge takes a night reading as its gift time.
	_stage(w, a, loc, other)
	w.phase = C.EVENING
	_check(Augur.generate_reading(w, a, {"night_start": true}, Mind).is_empty(), "no Augur reading in the evening")
	w.phase = C.NIGHT
	_check(not Augur.generate_reading(w, a, {"night_start": true}, Mind).is_empty(), "the Augur reads at night")
	_check(Augur.is_valid_gift_time({"day": 2, "phase": "evening"}) and not Augur.is_valid_gift_time({"day": 2, "phase": "night"}), "its reading is stamped as of the day it reads (the evening), so the judge's poison rule holds")
	# Learned at the start of the night: a played night stamps it as of that day's evening.
	w.phase = C.NIGHT
	var before: int = a.info_log.size()
	Augur.run_night_start(w, a, Mind)
	var stamped: Array = a.info_log.slice(before)
	_check(stamped.size() == 1 and int(stamped[0].get("phase", -1)) == C.EVENING and int(stamped[0].day) == 2, "run at the start of the night, it's stamped the evening of the day it read (%s)" % str(stamped))
	_check(Augur.learns_at_night and Augur.day, "the Augur is a day gift learned at night")

	# ---- 2. A broken Augur (last night's poison, still on it at the start of the night).
	a.poisoned = true
	# No Demon frame here, so these are the lean's own rules: a frame where the Augur's crowd is
	# is never cleared (Michael, Dec 12), checked in test_storyteller_demon_frame.
	w.evil_plan["demon_frame"] = ""
	# Nobody near: healthy Cold. Wrong 75% of the time under neutral and leaning good; leaning
	# evil too (no Demon, no Marked soul), and then a Hot on the crowd when there is one.
	for m in goods.slice(1, 3):
		m.history[w.time_key(2, C.AFTERNOON)] = loc  # a crowd of two good souls
	for mode in ["neutral", "good", "evil"]:
		_lean(w, mode)
		var lv: Dictionary = _levels(w, Augur, a, 400)
		var wrong: float = (lv.warm + lv.hot) / 400.0
		_check(absf(wrong - Tuning.Storyteller.AUGUR_BROKEN_WRONG) < 0.08, "%s: a broken Augur is wrong at AUGUR_BROKEN_WRONG (%.3f; %s)" % [mode, wrong, str(lv)])
		if mode == "evil":
			_check(lv.warm == 0, "leaning evil, its wrong level is a Hot on those present (%s)" % str(lv))
	# The Demon at the place: leaning evil, always Cold (the Demon hidden).
	demon.history[w.time_key(2, C.AFTERNOON)] = loc
	_lean(w, "evil")
	var dl: Dictionary = _levels(w, Augur, a, 200)
	_check(dl.cold == 200, "leaning evil, a broken Augur beside the Demon reads Cold (%s)" % str(dl))
	_lean(w, "neutral")
	var dn: Dictionary = _levels(w, Augur, a, 400)
	_check(absf(dn.hot / 400.0 - (1.0 - Tuning.Storyteller.AUGUR_BROKEN_WRONG)) < 0.08, "neutral, beside the Demon it still reads Hot a quarter of the time (%s)" % str(dn))
	demon.history[w.time_key(2, C.AFTERNOON)] = other
	# A Marked soul at the place: leaning evil, its misleading Hot stands when it registers.
	var mk = goods[3]
	mk.secret_mod = "marked"
	mk.history[w.time_key(2, C.AFTERNOON)] = loc
	_lean(w, "evil")
	var ml: Dictionary = _levels(w, Augur, a, 300)
	_check(ml.hot > 200 and ml.warm == 0, "leaning evil, a broken Augur beside a Marked soul reads Hot (%s)" % str(ml))
	a.poisoned = false
	_check(st.drama.any(func(d): return d.kind == "poisoned" and d.get("reader", "") == a.id), "a broken Augur's wrong level is kept for the reveal")

	# ---- 3. A healthy Augur's Marked Hot per lean: 0.65 neutral, 0.80 evil, 0.50 good.
	for pair in [["neutral", Tuning.Setup.MARKED_CHECK_CHANCE], ["evil", Tuning.Storyteller.MARKED_CHECK_EVIL], ["good", Tuning.Storyteller.MARKED_CHECK_GOOD]]:
		_lean(w, pair[0])
		var hl: Dictionary = _levels(w, Augur, a, 600)
		_check(absf(hl.hot / 600.0 - float(pair[1])) < 0.06, "%s: a Marked soul at the place reads Hot at %.2f (%.3f)" % [pair[0], float(pair[1]), hl.hot / 600.0])
	_check(st.drama.any(func(d): return d.kind == "marked" and d.get("reader", "") == a.id), "a Marked Hot heard is kept for the reveal")
	mk.secret_mod = ""
	mk.history[w.time_key(2, C.AFTERNOON)] = other

	# ---- 3a. The omen (Codex on #817): one that fell at this day's meeting, after the day it
	# reads, leaves the reading healthy; one that fell the evening before breaks it.
	_check(not Augur.broken_on_day(a, 2), "a healthy Augur reads its day healthy")
	a.omen_poisoned_day = 2
	_check(not Augur.broken_on_day(a, 2) and a.gift_broken(), "an omen that fell at this day's hanging doesn't break the day's reading")
	_lean(w, "neutral")
	var om: Dictionary = _levels(w, Augur, a, 100)
	var om_truth: String = str(Augur.true_level(w, a, 2, C.AFTERNOON, loc, true, null).level)
	_check(int(om.get(om_truth, 0)) == 100, "and the reading works (%s; healthy %s)" % [str(om), om_truth])
	a.omen_poisoned_day = 1
	_check(Augur.broken_on_day(a, 2), "an omen that fell the evening before breaks it")
	a.omen_poisoned_day = -1

	# ---- 3a'. Turned by the Revenant's curse at this day's hanging (Codex on #817): it was good
	# the day it reads, so it still learns it, and makes up no second reading of that day.
	var saved_role: String = a.role
	a.role = "augur"
	a.alignment = "evil"
	a.turned = true
	a.turned_day = 2
	a.info_log = a.info_log.filter(func(e): return not (e.get("role", "") == "augur" and int(e.get("day", -1)) == 2))
	var n0: int = a.info_log.size()
	Augur.run_night_start(w, a, Mind)
	_check(a.info_log.size() == n0 + 1 and not a.info_log[-1].get("fake", false), "a soul turned at this day's hanging still learns the day it was good")
	_check(Augur.generate_bluff_reading(w, a, w.evil_plan, "", null, []).is_empty(), "and makes up no second reading of that day")
	a.info_log = a.info_log.slice(0, n0)
	a.turned_day = 1
	Augur.run_night_start(w, a, Mind)
	_check(a.info_log.size() == n0, "one turned on an earlier day learns nothing real")
	a.role = saved_role
	a.alignment = "good"
	a.turned = false
	a.turned_day = -1

	# ---- 3b. A Scion that rose at the day's hanging (Codex on #817): the reading, learned after
	# the meeting, still reads the day's Demon (the hanged one), and the Scion as a Minion.
	var minions: Array = w.npcs.filter(func(m): return m.is_evil() and m.id != w.demon_id)
	if not minions.is_empty():
		var sc = minions[0]
		var old_id: String = w.demon_id
		var saved: Array = [w.demon_id, w.scion_rose, w.scion_rose_day, w.scion_rose_from, sc.role]
		w.scion_rose = sc.id
		w.scion_rose_day = 2
		w.scion_rose_from = old_id
		w.demon_id = sc.id
		sc.role = demon.role
		sc.history[w.time_key(2, C.AFTERNOON)] = loc
		demon.history[w.time_key(2, C.AFTERNOON)] = other
		_check(Augur.true_level(w, a, 2, C.AFTERNOON, loc, false).level == "warm", "the risen Scion at the place that day reads Warm (a Minion then), not Hot")
		sc.history[w.time_key(2, C.AFTERNOON)] = other
		demon.history[w.time_key(2, C.AFTERNOON)] = loc
		_check(Augur.true_level(w, a, 2, C.AFTERNOON, loc, false).level == "hot", "the Demon hanged that evening, at the place that day, reads Hot")
		_check(Augur.demon_on_day(w, 3) == sc.id, "from the next day the Scion is the Demon")
		w.demon_id = saved[0]; w.scion_rose = saved[1]; w.scion_rose_day = saved[2]; w.scion_rose_from = saved[3]; sc.role = saved[4]
		demon.history[w.time_key(2, C.AFTERNOON)] = other
		sc.history[w.time_key(2, C.AFTERNOON)] = other

	# ---- 4. The Archivist's Revenant (Michael, Dec 7): a quarter as often as any other Minion.
	var Arch = C.role_def("archivist")
	_check(is_equal_approx(Arch.role_weight("revenant"), Tuning.Storyteller.ARCHIVIST_REVENANT_WEIGHT) and Arch.role_weight("poisoner") == 1.0, "the Revenant's weight is ARCHIVIST_REVENANT_WEIGHT, the others 1")
	_lean(w, "neutral")
	var counts: Dictionary = {"revenant": 0, "poisoner": 0}
	for i in 4000:
		counts[st.choose(w, "test_rev", ["revenant", "poisoner"], Callable(), {}, false, false, func(r): return Arch.role_weight(r))] += 1
	var share: float = counts.revenant / 4000.0
	var expect: float = Tuning.Storyteller.ARCHIVIST_REVENANT_WEIGHT / (1.0 + Tuning.Storyteller.ARCHIVIST_REVENANT_WEIGHT)
	_check(absf(share - expect) < 0.03, "the Revenant is drawn a quarter as often as the Poisoner (%.3f, expect %.3f)" % [share, expect])

	if fails == 0:
		print("test_storyteller_batch2: ALL %d CHECKS PASSED" % checks)
		quit(0)
	else:
		printerr("test_storyteller_batch2: %d/%d FAILED" % [fails, checks])
		quit(1)
