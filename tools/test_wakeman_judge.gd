## The judge's half of the Wakeman (experimental; Michael, Dec 24): one person seen out on a block, or not seen there.
##   - "X was there" weighs on X as a Night Watch list naming X does, and "wasn't" as a list that leaves X out.
##   - It's no word about anyone else: the Storyteller picks whom it speaks of, and that choice says nothing.
##   - In towns where its teller is evil it says nothing of X either.
##   - A broken Wakeman's reading is wrong three times in four and true the rest (Michael, Dec 24), so its chance of being
##     wrong is that share of the chance the gift was broken.
##   - "Wasn't there" takes no error from a stolen face; "was there" takes a list's.
## The view is a real listener's, at a real meeting; the readings are set on top, from the real holder, about the living.
##   godot --headless --path . --script res://tools/test_wakeman_judge.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Solver = preload("res://workshop/solver.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")
const Tuning = preload("res://sim/tuning.gd")
const Caches = preload("res://workshop/caches.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_run()
	print("Wakeman, the judge's half: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _script(changeling: bool):
	var s = ScriptDef.default_script()
	s.town = s.town.map(func(r): return "wakeman" if r == "nightwatch" else r) + ["nightwatch"]
	s.forced = ["wakeman"]
	if not changeling:
		s.minions = s.minions.filter(func(r): return r != "changeling")
	elif not "changeling" in s.minions:
		s.minions.append("changeling")
	return s


func _run() -> void:
	for changeling in [false, true]:
		# Setup only: a good Wakeman alive at the second day's meeting, after a murder on night 1, and another good soul with a judged view.
		var f: Dictionary = Seeds.search(2, func(g):
			var wm = g.w.living_with_role("wakeman")
			if wm == null or wm.is_evil():
				return {}
			for l in g.w.living_good():
				var pl: Dictionary = g._workshop_plans.get(l.id + ":good", {})
				if l != wm and pl.has("prepared") and pl.prepared.view.timeline.events.any(func(e): return str(e.get("kind", "")) == "demon_death" and int(e.get("at", {}).get("day", -1)) == 1):
					return {"wm": wm.id, "l": l.id}
			return {}, 7, Seeds.SEEDS_FROM, 30, func(): return _script(changeling))
		check(not f.is_empty(), "a deal with a living Wakeman and a listener (%s a Changeling on the script)" % ("with" if changeling else "without"))
		if f.is_empty():
			return
		_town(f, changeling)


func _town(f: Dictionary, changeling: bool) -> void:
	var plan: Dictionary = f.g._workshop_plans[f.l + ":good"]
	var view: Dictionary = plan.prepared.view.duplicate(true)
	var others: Array = view.people.filter(func(p): return p.alive and p.id != f.wm and p.id != f.l)
	# The street of the first night's murder, and someone who doesn't live on it.
	var killed: Array = view.timeline.events.filter(func(e): return str(e.get("kind", "")) == "demon_death" and int(e.get("at", {}).get("day", -1)) == 1)
	check(not killed.is_empty(), "someone was killed on night 1")
	if killed.is_empty():
		return
	var block: String = str(view.people.filter(func(p): return p.id == killed[0].subjects[0])[0].home)
	others.sort_custom(func(a, b): return int(str(a.home) == block) < int(str(b.home) == block))
	var x: Dictionary = others[0]
	var report := func(id: String, role: String, data: Dictionary) -> Dictionary:
		return {"id": id, "fact_id": id, "kind": "report", "source": f.wm, "role": role, "data": data, "night": 1,
			"observed_at": {"day": 1, "phase": "night"}, "reported_at": {"day": 2, "phase": "evening"}, "text": id}
	var was: Dictionary = report.call("was", "wakeman", {"block": block, "who": x.id, "out": true})
	var wasnt: Dictionary = report.call("wasnt", "wakeman", {"block": block, "who": x.id, "out": false})
	var list: Dictionary = report.call("list", "nightwatch", {"block": block, "seen": [x.id]})
	var empty: Dictionary = report.call("empty", "nightwatch", {"block": block, "seen": []})
	var duty: Dictionary = report.call("duty", "nightwatch", {"block": block, "seen": []})
	duty["duty_only"] = true

	# How well each person's night fits, in the movement model.
	var fit := func(card: Dictionary, p: Dictionary) -> Array:
		Caches.clear_all()
		return ["good", "minion", "demon"].map(func(a): return LiveActivity._likelihood(view, [card], p, a))
	var same := func(a: Array, b: Array) -> bool: return range(3).all(func(i): return absf(a[i] - b[i]) < 1e-9)
	check(same.call(fit.call(was, x), fit.call(list, x)), "\"was there\" weighs on the one it names as a list naming them does")
	var bare: Array = fit.call(duty, x)
	check(not same.call(fit.call(was, x), bare) and not same.call(fit.call(wasnt, x), bare), "and both readings say something of them")
	if changeling:
		check(fit.call(wasnt, x)[0] >= fit.call(empty, x)[0], "\"wasn't there\" takes no error from a stolen face, as a list's silence does")
	else:
		check(same.call(fit.call(wasnt, x), fit.call(empty, x)), "\"wasn't there\" weighs as a list that leaves them out")
	var rest: Array = others.slice(1)
	check(rest.all(func(p): return same.call(fit.call(was, p), fit.call(duty, p)) and same.call(fit.call(wasnt, p), fit.call(duty, p))), "neither says anything of the others")
	check(rest.any(func(p): return not same.call(fit.call(empty, p), fit.call(duty, p))), "where a list that leaves them out does")
	var tm: Dictionary = view.people.filter(func(p): return p.id == f.wm)[0]
	check(same.call(fit.call(was, tm), fit.call(list, tm)), "the teller's own walk weighs as a watcher's")

	# Whether every night can be walked as told: strict routes.
	Caches.clear_all()
	var home: Dictionary = {"id": "home", "fact_id": "home", "kind": "alibi", "source": rest[0].id, "subject": x.id, "night": 1, "text": "home"}
	check(not LiveActivity.routes(view, [was, home]).okay and LiveActivity.routes(view, [wasnt, home]).okay, "seen there can't sit with \"was home\", not seen there can")

	# The judge, on the view with nothing else told of that night.
	var base: Array = view.cards.filter(func(c): return str(c.get("source", "")) != f.wm and int(c.get("night", -1)) != 1)
	var claim: Dictionary = duty.duplicate(true)
	claim.role = "wakeman"
	claim.data = {"block": block, "who": x.id, "out": false}
	var weigh := func(card: Dictionary, extra: Array = []) -> PackedFloat64Array:
		Caches.clear_all()
		var v: Dictionary = view.duplicate(true)
		v.cards = base + [card] + extra
		v["live_activity"] = true
		var q: Dictionary = Solver.empty_case()
		q.cards = ([card] + extra).map(func(c): return c.id)
		q.conclusion = {"type": "evil", "target": x.id, "at": v.get("alignment_epoch", "")}
		CaseEval.capture_worlds = true
		CaseEval.captured = []
		CaseEval.evaluate(v, q, plan.prepared.listener)
		CaseEval.capture_worlds = false
		var out: PackedFloat64Array = CaseEval.captured[-1].worlds if not CaseEval.captured.is_empty() else PackedFloat64Array()
		CaseEval.captured = []
		return out
	var towns: Array = Solver.universe(view)
	var xb: int = 1 << Solver.person_index(view, x.id)
	var tb: int = 1 << Solver.person_index(view, f.wm)
	var chance := func(w: PackedFloat64Array, given: Callable, bit: int) -> float:
		var all: float = 0.0
		var hit: float = 0.0
		for i in range(towns.size()):
			if given.call(int(towns[i].evil)):
				all += w[i]
				hit += w[i] if int(towns[i].evil) & bit != 0 else 0.0
		return hit / all if all > 0.0 else -1.0
	var w0: PackedFloat64Array = weigh.call(claim)
	var w1: PackedFloat64Array = weigh.call(was)
	var w2: PackedFloat64Array = weigh.call(wasnt)
	var honest := func(e): return e & tb == 0
	var lying := func(e): return e & tb != 0
	print("  chance the one named is evil, teller good: %.3f, seen there %.3f, not seen there %.3f; teller evil: %.3f, %.3f, %.3f" %
		([w0, w1, w2].map(func(w): return chance.call(w, honest, xb)) + [w0, w1, w2].map(func(w): return chance.call(w, lying, xb))))
	check(chance.call(w1, honest, xb) > chance.call(w0, honest, xb) and chance.call(w2, honest, xb) < chance.call(w0, honest, xb), "from a good teller, seen there raises suspicion and not seen there lowers it")
	# (An evil teller is allowed to tell the truth now and then, so its word isn't quite empty.)
	# Compared as odds: a step in chance shrinks as the honest side nears certainty, which made
	# the comparison turn on how suspected the one named already was in the deal.
	var odds := func(p: float) -> float: return log(p / (1.0 - p))
	var moved := func(w: PackedFloat64Array, given: Callable) -> float: return absf(odds.call(chance.call(w, given, xb)) - odds.call(chance.call(w0, given, xb)))
	check(moved.call(w1, lying) < moved.call(w1, honest) * 0.25 and moved.call(w2, lying) < moved.call(w2, honest) * 0.25, "from an evil teller, neither says much of them")

	# The listener was home that night, and is told they were out there.
	var me: Dictionary = was.duplicate(true)
	me.id = "me"
	me.data.who = f.l
	var own: Dictionary = {"id": "own", "fact_id": "own", "kind": "alibi", "source": f.l, "subject": f.l, "night": 1, "known_self": true, "text": "own"}
	var any := func(_e): return true
	var before: float = chance.call(weigh.call(claim, [own]), any, tb)
	var after: float = chance.call(weigh.call(me, [own]), any, tb)
	print("  the teller evil: %.3f, and %.3f after naming the listener, who was home" % [before, after])
	check(after > before, "a reading the listener knows is false counts against its teller")

	# Its chance of being wrong.
	var v2: Dictionary = view.duplicate(true)
	v2["live_activity"] = true
	v2.cards = base + [was]
	var lst: Array = plan.prepared.view.cards.filter(func(_c): return false) + [list]
	var v3: Dictionary = v2.duplicate(true)
	v3.cards = base + lst
	var err: float = SourceDoubt.unmixed_error(v2, plan.prepared.listener, was)
	var share: float = Tuning.Storyteller.SEER_BROKEN_WRONG
	var listener: Dictionary = plan.prepared.listener
	check(err > 0.0 and absf(err - share * SourceDoubt._list_broken_base(v3, listener, list)) < 1e-9 and SourceDoubt.list_broken_chance(v2, listener, was) == 0.0,
		"it's wrong three times in four that its gift is broken (%.3f), and isn't mixed as a whole list is" % err)
	# Someone persuaded that the gift was turned that night, and the Wakeman itself about its own reading.
	var told: Dictionary = listener.duplicate(false)
	told["gift_doubt"] = {"was": 1.0}
	check(absf(SourceDoubt.unmixed_error(v2, told, was) - share) < 1e-9, "sure its gift was turned, a listener still allows it one chance in four of being right")
	var self_l: Dictionary = {"id": f.wm, "knowledge": {"self": f.wm}}
	var own_list: Dictionary = list.duplicate(true)
	var mine: float = SourceDoubt.unmixed_error(v2, self_l, was)
	check(mine > 0.0 and absf(mine - share * SourceDoubt.unmixed_error(v3, self_l, own_list)) < 1e-9, "so does the Wakeman, of its own reading (%.3f)" % mine)
