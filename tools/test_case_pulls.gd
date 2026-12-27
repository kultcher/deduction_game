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

	# #118, "is good": a Confessor's reading speaks for them, and the first night's lookout against.
	var value: Dictionary = g.board[117].workshop_case
	var kept: Dictionary = value.duplicate(true)
	var job: Dictionary = _pulls(g, value)
	check(of.call(job.result["for"]) == [67] and of.call(job.result.against) == [29], "one card for the case and one against it")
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
	check(_pulls(g, turned).result == job.result, "whatever order the cards were added in")

	# #76, "is suspicious": the player's lookout and a Night Watch who saw the same, worth nothing apart.
	var pair: Dictionary = _pulls(g, g.board[75].workshop_case)
	check(of.call(pair.result["for"]) == [29, 62] and pair.result.against.is_empty(), "two cards that need each other are named together, and nobody pulls against it")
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
