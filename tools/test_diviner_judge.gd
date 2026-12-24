## The judge's half of the Diviner (experimental; Michael, Dec 24): whether a crowd held a Minion.
##   - A "yes" fits towns where someone in the crowd was a Minion, or was Marked (at the judge's usual rate).
##   - The Demon never counts, so a "no" clears nobody of being the Demon.
##   - A Scion counts until it rises: after a hanging, today's Demon may have been a Minion on the reading's day.
##   - C# and GDScript agree in every town, for every answer the player can give.
## The view is a real listener's, at a real meeting; the reading is set on top, about a crowd of the living.
##   godot --headless --path . --script res://tools/test_diviner_judge.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Solver = preload("res://workshop/solver.gd")
const History = preload("res://workshop/live_history.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Caches = preload("res://workshop/caches.gd")
const Tuning = preload("res://sim/tuning.gd")
const Assess = preload("res://workshop/live_assessment.gd")
const GameBoard = preload("res://game/game_board.gd")
const GamePresentation = preload("res://game/game_presentation.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_run()
	print("Diviner, the judge's half: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _run() -> void:
	var script := func():
		var s = ScriptDef.default_script()
		s.town = s.town.map(func(r): return "diviner" if r == "dowser" else r)
		s.forced = ["diviner"]
		if not "scion" in s.minions:
			s.minions.append("scion")
		return s
	# Setup only: a good Diviner alive at the second day's meeting, and another good soul with a judged view.
	var f: Dictionary = Seeds.search(2, func(g):
		var d = g.w.living_with_role("diviner")
		if d == null or d.is_evil():
			return {}
		for l in g.w.living_good():
			if l != d and g._workshop_plans.get(l.id + ":good", {}).has("prepared"):
				return {"d": d.id, "l": l.id}
		return {}, 7, Seeds.SEEDS_FROM, 30, script)
	check(not f.is_empty(), "a deal with a living Diviner and a listener")
	if f.is_empty():
		return
	var plan: Dictionary = f.g._workshop_plans[f.l + ":good"]
	var view: Dictionary = plan.prepared.view.duplicate(true)
	var crowd: Array = view.people.filter(func(p): return p.alive and p.id != f.d and p.id != f.l).map(func(p): return str(p.id)).slice(0, 2)
	var card := func(yes: bool) -> Dictionary:
		return {"id": "div", "fact_id": "div", "kind": "report", "source": f.d, "role": "diviner", "data": {"group": crowd, "block": "market", "yes": yes},
			"night": -1, "observed_at": {"day": 1, "phase": "afternoon"}, "text": "diviner"}
	_tables(view, card, crowd, "today")
	var hanged: Dictionary = view.duplicate(true)
	hanged.timeline = History.from_events(view.timeline.events + [{"kind": "execution", "subjects": [crowd[0]], "at": {"day": 1, "phase": "evening"}, "by": ""}])
	check(Solver.augur_later_hanged_mask(hanged, 1) != 0, "a hanging since, that a Scion could have followed")
	_tables(hanged, card, crowd, "after a hanging")
	_scion(hanged, card, crowd)
	_marked(view, card, crowd)
	_judged(plan, view, card, crowd)
	_alone(f, crowd)


func _tables(view: Dictionary, card: Callable, crowd: Array, when: String) -> void:
	Caches.clear_all()
	var towns: Array = Solver.universe(view)
	var apart: int = 0
	var tried: int = 0
	for yes in [true, false]:
		var c: Dictionary = card.call(yes)
		var valid: PackedByteArray = Solver.valid_table(view, c)
		for answer in [{}, {"positive": [crowd[0]]}, {"positive": crowd}, {"positive": [crowd[0]], "marked": [crowd[0]]}, {"positive": [c.source]}]:
			var table: PackedByteArray = Solver.report_table(view, c, answer.get("positive", []), [], answer.get("marked", []))
			for i in range(towns.size()):
				var want: bool = valid[i] == 1 and Solver._report_content(view, towns[i], c, answer)
				tried += 1
				apart += int(want != (table[i] == 1))
	check(tried > 0 and apart == 0, "%s: C# and GDScript agree in every town (%d of %d apart)" % [when, apart, tried])


## A case with nothing but a Diviner's "no" in it (Codex on #1408): the judge must tell the Demon from a Minion, or the
## "no" would clear the Demon too, as a Dowser's nought does.
func _alone(f: Dictionary, crowd: Array) -> void:
	var n: int = GameBoard.add_card(f.g, {"kind": "info", "role": "diviner", "source": f.d, "subject": [], "day": 1, "phase": 1,
		"data": {"group": crowd, "block": "market", "yes": false}, "text": "A Diviner's no."})
	var filed: int = GameBoard.file_deduction(f.g, {"type": "evil", "a": crowd[0]}, [n], true)
	# Injected: everything else the listener holds is taken away. A Night Watch's report, say, has the judge tell the
	# Demon apart whatever else is in the case.
	var snap: Dictionary = GamePresentation.workshop_snapshot(f.g, [filed], f.l)
	snap.evidence = snap.evidence.filter(func(e): return str(e.get("content", {}).get("role", "")) == "diviner" and str(e.kind) == "info")
	var prepared: Dictionary = Assess.prepare(snap)
	check(filed > 0 and prepared.ready, "a case with only a Diviner's reading is judged (%s)" % str(prepared.get("issues", [])))
	if not prepared.ready:
		return
	check(bool(prepared.view.world_options.get("identities", false)), "and its towns say who the Demon is")
	var no: Dictionary = prepared.view.cards.filter(func(c): return str(c.get("role", "")) == "diviner" and str(c.get("kind", "")) == "report")[0]
	var m: int = _bits(prepared.view, crowd)
	var alone: Array = _fits(prepared.view, no, func(w): return int(w.get("demon", -1)) >= 0 and int(w.evil) & m == 1 << int(w.demon))
	check(alone[0] > 0 and alone[0] == alone[1], "so a no fits every town with only the Demon there (%s)" % str(alone))


## The towns' own answer: `yes` told, by who is in the crowd.
func _fits(view: Dictionary, card: Dictionary, ok: Callable) -> Array:
	var towns: Array = Solver.universe(view)
	var valid: PackedByteArray = Solver.valid_table(view, card)
	var table: PackedByteArray = Solver.report_table(view, card)
	var mine: Array = range(towns.size()).filter(func(i): return valid[i] == 1 and ok.call(towns[i]))
	return [mine.size(), mine.filter(func(i): return table[i] == 1).size()]


func _bits(view: Dictionary, ids: Array) -> int:
	return ids.reduce(func(m, id): return m | (1 << Solver.person_index(view, str(id))), 0)


func _scion(view: Dictionary, card: Callable, crowd: Array) -> void:
	var gone: int = _bits(view, [crowd[0]])
	var other: int = _bits(view, [crowd[1]])
	# The hanged one evil and today's Demon beside them in the crowd: a Scion then, or not.
	var both := func(w): return int(w.evil) & gone != 0 and int(w.demon) >= 0 and (1 << int(w.demon)) == other
	var yes: Array = _fits(view, card.call(true), both)
	check(yes[0] > 0 and yes[0] == yes[1], "a yes fits where the crowd held someone evil since hanged and today's Demon")
	# The player may call either of them the Minion, but not both: one was the Demon that day (Codex on #1401).
	var towns: Array = Solver.universe(view)
	var valid: PackedByteArray = Solver.valid_table(view, card.call(true))
	var picks := func(who: Array) -> int:
		var table: PackedByteArray = Solver.report_table(view, card.call(true), who, [], [])
		return range(towns.size()).filter(func(i): return valid[i] == 1 and both.call(towns[i]) and int(towns[i].marked) < 0 and table[i] == 1).size()
	check(picks.call([crowd[0]]) > 0 and picks.call([crowd[1]]) > 0 and picks.call(crowd) == 0, "either can be named the Minion, never both")
	# Nobody but today's Demon evil in the crowd, and the hanged soul good: it was the Demon then too.
	var alone := func(w): return int(w.evil) & gone == 0 and int(w.demon) >= 0 and (1 << int(w.demon)) == other and int(w.marked) < 0
	var no: Array = _fits(view, card.call(false), alone)
	var wrong: Array = _fits(view, card.call(true), alone)
	check(no[0] > 0 and no[0] == no[1] and wrong[1] == 0, "with the hanged one good there was no rise: only a no fits")


func _marked(view: Dictionary, card: Callable, crowd: Array) -> void:
	var m: int = _bits(view, crowd)
	var towns: Array = Solver.universe(view)
	var none: Array = towns.filter(func(w): return int(w.evil) & m == 0 and int(w.marked) >= 0 and (1 << int(w.marked)) & m != 0)
	var minion: Array = towns.filter(func(w): return int(w.evil) & m & ~(1 << int(w.demon)) != 0)
	var p: float = Tuning.Setup.MARKED_CHECK_CHANCE
	check(not none.is_empty() and none.all(func(w): return absf(Solver.marked_count_weight(view, w, card.call(true)) - p) < 1e-9 and absf(Solver.marked_count_weight(view, w, card.call(false)) - (1.0 - p)) < 1e-9),
		"only a Marked soul there: a yes at the usual rate, a no the rest")
	check(minion.all(func(w): return Solver.marked_count_weight(view, w, card.call(true)) == 1.0), "a Minion there: a yes whoever else was Marked")
	# The vectorised weight the judge uses.
	var pack: PackedFloat64Array = CaseEval._marked_count_weights_cs(view, towns, [card.call(true)], "", true, -1, PackedInt32Array())
	var valid: PackedByteArray = Solver.valid_table(view, card.call(true))
	var apart: int = range(towns.size()).filter(func(i): return valid[i] == 1 and absf(pack[i] - Solver.marked_count_weight(view, towns[i], card.call(true))) > 1e-9).size()
	check(apart == 0, "and C# weighs it the same (%d apart)" % apart)


func _judged(plan: Dictionary, view: Dictionary, card: Callable, crowd: Array) -> void:
	var ask := func(type: String, held: Array) -> float:
		Caches.clear_all()
		var v: Dictionary = view.duplicate(true)
		v.cards = v.cards.filter(func(c): return str(c.get("source", "")) != str(card.call(true).source)) + held
		var q: Dictionary = Solver.empty_case()
		q.cards = held.map(func(c): return c.id)
		q.conclusion = {"type": type, "target": crowd[0], "at": v.get("alignment_epoch", "")}
		return float(CaseEval.evaluate(v, q, plan.prepared.listener).posterior)
	var evil: Array = [[], [card.call(true)], [card.call(false)]].map(func(h): return ask.call("evil", h))
	var demon: Array = [[], [card.call(true)], [card.call(false)]].map(func(h): return ask.call("demon", h))
	print("  one of the crowd: evil %.3f, after a yes %.3f, after a no %.3f; the Demon %.3f, %.3f, %.3f" % (evil + demon))
	check(evil[1] > evil[0] and evil[2] < evil[0], "a yes raises suspicion of the crowd, a no lowers it")
	check(demon[2] >= demon[0] - 1e-6, "but a no doesn't make any of them less likely to be the Demon")
