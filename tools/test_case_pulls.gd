## Which cards in a case pull its grade hardest, for it and against it (game/case_pulls.gd; Michael, Dec 27; playtest 54667).
##   godot --headless --path . --script res://tools/test_case_pulls.gd
## On two cases Michael filed in playtest 84166, from its Day 3 board.
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const CasePulls = preload("res://game/case_pulls.gd")
const Live = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")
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

func _id(g, n: int) -> String:
	return str(Evidence.normalize_card(g.board[n - 1]).id)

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
	check(of.call(job.result["for"]) == [67] and of.call(job.result.against) == [29], "one card for the case and one against it (%s, %s)" % [of.call(job.result["for"]), of.call(job.result.against)])
	print("  #29: ", g.board[28].text)
	check(is_equal_approx(exp(job.full), float(Live.test_juror(g, value).lr)), "read at the grade's own strength")
	var top: String = job.result["for"][0]
	var against: String = job.result.against[0]
	check(job.pull.values().all(func(x): return x <= job.pull[top] and x >= job.pull[against]), "no other card pulls harder either way")
	check(value == kept, "the case itself is left alone")
	# Filed again without a card that pulls nothing (#66), its cards in another order, and not put to the town, which still remembers #118.
	var turned: Dictionary = CasePulls._without(value, [_id(g, 66)])
	for c in [turned] + turned.arguments.map(func(a): return a.case):
		c.cards.reverse()
	var revised: Dictionary = _pulls(g, g.board[Live.file(g, turned, 118) - 1].workshop_case)
	check(revised.result == job.result, "a revision the town hasn't heard names the same, whatever order the cards were added in")
	check(revised.pull.keys().all(func(id): return absf(revised.pull[id] - job.pull[id]) < 0.01), "and each card pulls as hard: the town's memory of the last version doesn't bring it back")

	# #76, "is suspicious", put to the town and then edited (without #20, which pulls nothing) but not filed. Their own denial (#22) carries it.
	# With a card taken out still remembered from #76, the Night 1 lookout (#29) carried it instead. Nothing pulls against it: their love for
	# another (#60) excuses the nights they were seen out, and pulled the case down only while that was counted twice (Michael, Dec 30; #1720).
	var edited: Dictionary = _pulls(g, CasePulls._without(g.board[75].workshop_case, [_id(g, 20)]))
	check(of.call(edited.result["for"]) == [22] and of.call(edited.result.against) == [], "a case the town has heard, being edited, is judged without the card in every version (%s, %s)" % [of.call(edited.result["for"]), of.call(edited.result.against)])
	# Two cards that need each other, that love and Jory's Night Watch reading. The pulls are injected (what it measured on Dec 27, before the
	# excuse was counted once); the two together are judged here.
	var both: Dictionary = CasePulls.start(g, g.board[75].workshop_case)
	both["full"] = log(2.16)
	both.pull = {_id(g, 60): -1.08, _id(g, 21): -0.91}
	CasePulls._side(both, -1.0)
	check(of.call(both.result.against) == [21, 60], "two cards that need each other are named together")

	# Two traces from one murder, in a case put to the town and then edited: the second counts for as much as it does in one nobody's heard.
	# The case is made here, and "put" by hand.
	var model = CanvasModel.new(Live.view(g))
	var accused: String = model.add_premise("kiran", "evil", Vector2.ZERO)
	model.connect_cards(model.add_trace_chain({1: _id(g, 50)}), accused)
	for nid in model.nodes.keys():
		if model.nodes[nid].kind == "evidence" and model.nodes[nid].card in [_id(g, 51), _id(g, 29)]:
			model.connect_cards(nid, accused)
	var traced: Dictionary = model.compile(accused)
	var second = func() -> float: return CasePulls._strength({"g": g, "value": traced, "filed": []}, []) - CasePulls._strength({"g": g, "value": traced, "filed": []}, [_id(g, 51)])
	var unheard: float = second.call()
	var put: int = Live.file(g, CasePulls._without(traced, [_id(g, 29)]))
	g.public_presentations[put] = 3
	var stored: Dictionary = g.board[put - 1].workshop_case.duplicate(true)
	var heard: float = second.call()
	print("  the second trace: %.3f unheard, %.3f heard" % [unheard, heard])
	check(absf(unheard) > 0.01 and absf(heard - unheard) < 0.005, "a second trace counts for as much once the town has heard the case as before")
	check(g.board[put - 1].workshop_case == stored, "and the case as put is left alone")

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
