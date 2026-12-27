## Which cards in a case pull its grade hardest, for it and against it (game/case_pulls.gd; Michael, Dec 27; playtest 54667).
##   godot --headless --path . --script res://tools/test_case_pulls.gd
## On two cases Michael filed in playtest 84166, from its Day 3 board.
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const CasePulls = preload("res://game/case_pulls.gd")
const Live = preload("res://game/workshop_canvas.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Evidence = preload("res://workshop/live_evidence.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _pulls(g, value: Dictionary) -> Dictionary:
	var job: Dictionary = CasePulls.start(g, value)
	while not job.done:
		CasePulls.step(job)
	return job

func _run() -> void:
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day3.town")).g
	var numbers := {}
	for c in g.board:
		numbers[Evidence.normalize_card(c).id] = int(c.n)
	var of := func(ids: Array) -> Array:
		var out: Array = ids.map(func(id): return numbers[id])
		out.sort()
		return out

	# #118, "is good": a Confessor's reading speaks for them, and that Confessor's next one a little against.
	var value: Dictionary = g.board[117].workshop_case
	var kept: Dictionary = value.duplicate(true)
	var job: Dictionary = _pulls(g, value)
	check(of.call(job.result["for"]) == [67] and of.call(job.result.against) == [108], "one card for the case and one against it")
	check(is_equal_approx(exp(job.full), float(Live.test_juror(g, value).lr)), "read at the grade's own strength")
	var top: String = job.result["for"][0]
	var against: String = job.result.against[0]
	var without = func(id: String) -> float: return float(Live.test_juror(g, CasePulls._without(value, [id])).lr)
	check(without.call(top) < exp(job.full) and without.call(against) > exp(job.full), "the case is graded weaker without the one, and stronger without the other")
	check(job.pull.values().all(func(x): return x <= job.pull[top] and x >= job.pull[against]), "and no other card pulls harder either way")
	check(value == kept, "the case itself is left alone")
	var turned: Dictionary = value.duplicate(true)
	for c in [turned] + turned.arguments.map(func(a): return a.case):
		c.cards.reverse()
	g.board[117].workshop_case = turned
	g.public_presentations.erase(118)
	var unput: Dictionary = _pulls(g, turned)
	check(unput.result == job.result, "whatever order the cards were added in, and whether or not the town has heard the case")
	check(job.pull.keys().all(func(id): return absf(job.pull[id] - unput.pull[id]) < 0.001), "each card pulls as hard either way: the case as put isn't counted beside the one with a card out")
	g.board[117].workshop_case = value
	g.public_presentations[118] = 3

	# #76, "is suspicious": their own denial carries it; a Night Watch reading and their love for another, together, pull against it.
	var pair: Dictionary = _pulls(g, g.board[75].workshop_case)
	check(of.call(pair.result["for"]) == [22] and of.call(pair.result.against) == [21, 60], "two cards that need each other are named together")

	# Injected: what else speaks of a card taken out goes with it.
	var hubs := {"cards": ["a", "b"], "circumstantial": [{"id": "h", "cards": ["a", "b"]}, {"id": "k", "cards": ["a"]}],
		"trace_assessments": [{"digest": "d", "scenes": [{"scene": "x", "selected_trace_id": "b", "sibling_trace_id": "a"}, {"scene": "y", "selected_trace_id": "b", "sibling_trace_id": ""}]}]}
	var fewer: Dictionary = CasePulls._without(hubs, ["a"])
	check(fewer.circumstantial == [{"id": "h", "cards": ["b"]}], "it leaves the gathered circumstances it was part of, and one left empty goes")
	check(fewer.trace_assessments[0].scenes.map(func(sc): return sc.scene) == ["y"] and fewer.trace_assessments[0].digest != "d", "and a search worked out with it is worked out again")
	check(of.call(_pulls(g, CasePulls._without(value, value.cards.filter(func(id): return id != top))).result["for"]) == [], "a case of one card names none: there's nothing to compare it with")

	# Injected weights: the whole case is two cards each as good as the other, so that taking out either changes nothing.
	var cover := {"g": g, "value": {"cards": ["a", "b"]}, "result": {"for": [], "against": []}, "alone": {"a": 1.0, "b": 0.9}, "pull": {"a": 0.0, "b": 0.0}, "full": 1.0}
	CasePulls._side(cover, 1.0)
	check(cover.result["for"] == ["a", "b"], "so are two that cover for each other")
	var faint := {"g": g, "value": {"cards": ["a", "b"]}, "result": {"for": [], "against": []}, "alone": {}, "pull": {"a": 0.9 * log(CaseEval.LR_WEAK), "b": -0.9 * log(CaseEval.LR_WEAK)}, "full": 0.0}
	CasePulls._side(faint, 1.0)
	CasePulls._side(faint, -1.0)
	check(faint.result == {"for": [], "against": []}, "a pull too small to matter isn't named")
	print("%d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)
