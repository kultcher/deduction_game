## One the town saw proven good never reads as evil (Michael, Dec 11; playtest 73881 review of
## #896): a hanged Martyr, or a soul a Martyr's save proved good, to a broken Gravedigger, an evil
## soul bluffing the Gravedigger, or a broken Executor, under every Storyteller setting. A Martyr
## who died in someone's place reads as the Martyr: always to an evil bluffer, and to a broken
## reader all but MARTYR_BROKEN_WRONG of the time. The Demon's victims already never read as evil
## to the Executor (batch 5).
extends SceneTree

const C = preload("res://sim/content.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Storyteller = preload("res://sim/storyteller.gd")

const DRAWS = 300
const Tuning = preload("res://sim/tuning.gd")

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
	w.day = 1
	w.storyteller.read_town(w)
	w.day = d


func _init() -> void:
	Storyteller.mode_override = ""
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var goods: Array = g.w.npcs.filter(func(m): return not m.is_evil())
		return {"ok": true} if goods.size() >= 5 and not g.w.case_script.minions.is_empty() else {}, 10)
	_check(not found.is_empty(), "found a 10-NPC deal with five good souls and Minions on the script")
	if found.is_empty():
		quit(1)
		return
	var w = found.g.w
	var evil_roles: Array = w.case_script.minions + w.case_script.demons
	var goods: Array = w.npcs.filter(func(m): return not m.is_evil())
	var reader = goods[0]
	var hanged = goods[1]
	var GD = C.role_def("gravedigger")
	var EX = C.role_def("executor")
	w.day = 2

	# The two ways to be proven good: the Martyr hanged in someone's place, and the one it saved.
	var cases: Array = [["a hanged Martyr", "martyr"], ["a soul a Martyr's save proved good", "saved"]]
	for c in cases:
		var saved_state: Array = [hanged.alive, hanged.death_cause, hanged.death_day, hanged.secret_mod]
		hanged.alive = false
		hanged.death_day = 2
		hanged.secret_mod = ""
		var log_size: int = w.public_log.size()
		var saved_hrole: String = hanged.role
		if c[1] == "martyr":
			hanged.death_cause = "martyr"
			hanged.role = "martyr"
		else:
			hanged.death_cause = "executed"
			w.public_event("martyr_declared", [goods[2].id, hanged.id], goods[2].id, {"saved": true})
		_check(GD.never_reads_evil(w, hanged), "%s never reads as evil" % c[0])

		# A broken Gravedigger, under every setting.
		var saved_role: String = reader.role
		reader.role = "gravedigger"
		reader.poisoned = true
		w.executed_today = hanged.id
		for mode in ["off", "neutral", "evil", "good"]:
			_lean(w, mode)
			var bad: int = 0
			var as_martyr: int = 0
			for i in DRAWS:
				var e: Dictionary = GD.generate_reading(w, reader, {}, null)
				if str(e.data.role) in evil_roles:
					bad += 1
				if str(e.data.role) == "martyr":
					as_martyr += 1
			_check(bad == 0, "%s, %s: a broken Gravedigger never names an evil role (%d of %d)" % [c[0], mode, bad, DRAWS])
			if c[1] == "martyr":
				var wrong: float = 1.0 - as_martyr / float(DRAWS)
				var want: float = 0.0 if mode == "evil" else Tuning.Storyteller.MARTYR_BROKEN_WRONG
				_check(absf(wrong - want) < 0.06, "%s, %s: a broken Gravedigger names the Martyr all but %.2f of the time (wrong %.3f)" % [c[0], mode, want, wrong])

		# A broken Executor whose charge it was.
		reader.role = "executor"
		w.phase = C.MORNING
		for mode in ["off", "neutral", "evil"]:
			_lean(w, mode)
			var bad_ex: int = 0
			var ex_martyr: int = 0
			for i in DRAWS:
				reader.executor_target = hanged.id
				reader.executor_resolved = false
				EX.run_morning_gift(w, reader)
				var r: String = str(reader.info_log.pop_back().data.get("role", ""))
				if r in evil_roles:
					bad_ex += 1
				if r == "martyr":
					ex_martyr += 1
			_check(bad_ex == 0, "%s, %s: a broken Executor never names an evil role (%d of %d)" % [c[0], mode, bad_ex, DRAWS])
			if c[1] == "martyr":
				if mode == "evil":
					_check(ex_martyr == DRAWS, "%s, leaning evil: a broken Executor always names the Martyr (%d of %d)" % [c[0], ex_martyr, DRAWS])
				else:
					_check(ex_martyr > DRAWS * 0.8 and ex_martyr < DRAWS, "%s, %s: a broken Executor names the Martyr most of the time, not always (%d of %d)" % [c[0], mode, ex_martyr, DRAWS])
		reader.poisoned = false
		reader.role = saved_role

		# An evil soul bluffing the Gravedigger: no frame.
		var liar = w.evil_team()[0]
		var framed: int = 0
		var plan: Dictionary = w.evil_plan
		for i in DRAWS:
			var b: Dictionary = GD.generate_bluff_reading(w, liar, plan, "", null, [])
			if not b.is_empty() and str(b.entry.data.role) in evil_roles:
				framed += 1
		_check(framed == 0, "%s: a Gravedigger bluff never frames them as a Minion (%d of %d)" % [c[0], framed, DRAWS])
		if c[1] == "martyr":
			var truthful: bool = true
			for i in 50:
				var b2: Dictionary = GD.generate_bluff_reading(w, liar, plan, "", null, [])
				truthful = truthful and not b2.is_empty() and str(b2.entry.data.role) == "martyr"
			_check(truthful, "an evil Gravedigger bluff always names a proven Martyr the Martyr")

		hanged.role = saved_hrole
		hanged.alive = saved_state[0]
		hanged.death_cause = saved_state[1]
		hanged.death_day = saved_state[2]
		hanged.secret_mod = saved_state[3]
		w.public_log.resize(log_size)
		w.executed_today = ""

	# Unchanged: an ordinary hanged good soul can still read as a Minion to a broken Gravedigger.
	hanged.alive = false
	hanged.death_cause = "executed"
	hanged.death_day = 2
	reader.role = "gravedigger"
	reader.poisoned = true
	w.executed_today = hanged.id
	_lean(w, "evil")
	var minion_hits: int = 0
	for i in DRAWS:
		if str(GD.generate_reading(w, reader, {}, null).data.role) in evil_roles:
			minion_hits += 1
	_check(minion_hits > 0, "an ordinary hanged good soul can still read as a Minion leaning evil (%d of %d)" % [minion_hits, DRAWS])

	if fails == 0:
		print("test_proven_good_never_evil: ALL %d CHECKS PASSED" % checks)
		quit(0)
	else:
		printerr("test_proven_good_never_evil: %d/%d FAILED" % [fails, checks])
		quit(1)
