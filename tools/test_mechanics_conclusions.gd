extends SceneTree
const LiveWorkshopFields = preload("res://ui/live_workshop_fields.gd")
const GamePresentation = preload("res://game/game_presentation.gd")
const GameBoard = preload("res://game/game_board.gd")
const Game = preload("res://game/game.gd")
const Assess = preload("res://workshop/live_assessment.gd")
const Solver = preload("res://workshop/solver.gd")
const Eval = preload("res://workshop/case_eval.gd")
const Challenges = preload("res://workshop/reading_challenges.gd")
const Editor = preload("res://ui/live_case_workshop.gd")
const Live = preload("res://game/workshop_canvas.gd")
var checks = 0
var fails = 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL: ", message)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var g = Game.new()
	g.new_case(44814, 10)
	g.w.dlog.detailed = false
	var number = GameBoard.add_card(g, {"kind": "info", "role": "surveyor", "source": "greta", "subject": [], "day": 0, "phase": 3, "data": {"count": 1}, "text": "Mechanics Surveyor."})
	var other = GameBoard.add_card(g, {"kind": "info", "role": "dowser", "source": "odette", "subject": ["greta"], "day": 1, "phase": 1, "data": {"group": ["greta", "hollis"], "yes": true, "block": "market"}, "text": "Independent mechanics support."})
	for type in ["notdemon", "secret_mod", "notrole", "lied", "truthful", "misled", "unreliable"]:
		var conclusion = {"type": type, "a": "greta", "role": "surveyor", "mod": "delusional", "card": number}
		var filed = GameBoard.file_deduction(g, conclusion, [number, other], true)
		check(filed > 0, type + " files: " + g.last_error)
		var prepared = Assess.prepare(GamePresentation.workshop_snapshot(g, [filed], "nisha"))
		check(prepared.ready, type + " has a shared adapter: " + str(prepared.issues))
		if not prepared.ready:
			continue
		var result = Eval.evaluate(prepared.view, prepared.case, prepared.listener)
		check(not result.impossible and is_finite(result.posterior), type + " has a finite posterior")
		var response = GamePresentation._evaluate_deduction(g, g.w.by_id.nisha, g.board[filed - 1], 1.0)
		check(response.get("workshop", false), type + " uses the shared judge in live delivery")
		if type == "notdemon":
			check(result.prior > 0.0 and result.prior < 1.0 and prepared.view.world_options.get("identities", false), "notdemon enables the same identity domain as demon")
			var opposite = prepared.case.duplicate(true)
			opposite.conclusion.type = "demon"
			check(is_equal_approx(result.posterior + Eval.evaluate(prepared.view, opposite, prepared.listener).posterior, 1.0), "notdemon negates the same identity question")
		if type == "secret_mod":
			for w in Solver.universe(prepared.view):
				if Solver.holds(prepared.view, w, prepared.case.conclusion):
					check(w.modifier == "delusional" and (w.holders & (1 << Solver.person_index(prepared.view, "greta"))) != 0, "modifier question uses the existing holder bits")
		if type == "unreliable":
			_fraction_parity(prepared)
	for type in ["secret", "red_herring"]:
		var filed = GameBoard.file_deduction(g, {"type": type, "a": "greta"}, [number, other], true)
		check(not Assess.prepare(GamePresentation.workshop_snapshot(g, [filed], "nisha")).ready, type + " stays explicit without a represented fact")
	await _ui(g, number, other)
	print("Mechanics conclusion checks: %d; failures: %d" % [checks, fails])
	quit(1 if fails else 0)

func _ui(g, number: int, other: int) -> void:
	var editor = Editor.new()
	editor.g = g
	root.add_child(editor)
	await process_frame
	for type in ["secret_mod", "notrole", "unreliable"]:
		LiveWorkshopFields.add_premise(editor)
		var id: String = editor.board.selected
		check(editor.board.nodes[id].get("draft", false), "Add premise adds a blank premise")
		editor.add_evidence(number)   # each case has its own tab, and its own cards
		editor.add_evidence(other)
		LiveWorkshopFields.set_premise_field(editor, id, "type", type)
		LiveWorkshopFields.set_premise_field(editor, id, "person", "greta")
		check(editor.board.nodes[id].conclusion.get("type") == type and editor.board.nodes[id].conclusion.get("target") == "greta", type + " premise is set on the card")
		for n in [number, other]:
			editor.board.connect_cards("e:" + Live.Evidence.normalize_card(g.board[n - 1]).id, id)
		# The premise answer window is gone by design (Michael: drop the whole
		# premise answer window); the same pickers live on the canvas itself,
		# so drive the premise fields there instead of opening the window.
		var expected_field: String = {"secret_mod": "mod", "notrole": "role", "unreliable": "report"}[type]
		var detail: Dictionary = LiveWorkshopFields.detail_label(editor, editor.board.nodes[id])
		check(not detail.is_empty() and detail.get("field") == expected_field, type + " exposes its question controls")
		if type == "secret_mod":
			LiveWorkshopFields.set_premise_field(editor, id, "mod", "delusional")
		elif type == "notrole":
			LiveWorkshopFields.set_premise_field(editor, id, "role", "surveyor")
		else:
			# The old answer-window picker listed ["Choose the report being
			# questioned"] + reports_for(greta); index 1 was the first report.
			var reports: Array = LiveWorkshopFields.reports_for(editor, "greta")
			check(not reports.is_empty(), "unreliable has a report to question")
			if not reports.is_empty():
				LiveWorkshopFields.set_premise_field(editor, id, "report", reports[0].id)
		var filed: int = editor._file()
		check(filed > 0, type + " files from the actual editor: " + g.last_error)
		if filed > 0:
			var captured = Assess.prepare(GamePresentation.workshop_snapshot(g, [filed], "nisha"))
			check(captured.ready, type + " retains question parameters after UI filing: " + str(captured.issues))
	editor.queue_free()
	await process_frame

func _fraction_parity(prepared: Dictionary) -> void:
	var view: Dictionary = prepared.view
	var listener: Dictionary = prepared.listener
	var report: Dictionary = view.cards.filter(func(c): return c.get("kind") == "report" and c.source == "greta")[0]
	var knowledge: Dictionary = listener.knowledge.duplicate(true)
	if report.source not in knowledge.good:
		knowledge.good.append(report.source)
	var reference: Array = Solver.solve(view, [], {}, {}, knowledge).worlds
	var denominator = {}
	var numerator = {}
	for world in reference:
		if not Solver.Domain.healthy(view, world, report.source):
			continue
		var key = str([world.evil, world.get("modifier", "marked"), world.get("holders", 1 << world.marked)])
		denominator[key] = true
		if Solver._report_holds(view, world, report, {}) and Solver.Roles.fits(view, world, [report], listener.knowledge) and Solver.Domain.claims_compatible([report], listener.knowledge):
			numerator[key] = true
	var expected: float = float(numerator.size()) / maxf(denominator.size(), 1)
	var actual = Challenges._fraction(view, report, listener.knowledge, Solver.solve(view, [], {}, {}, listener.knowledge).worlds)
	check(actual.fraction == expected and actual.possible == not denominator.is_empty(), "integer challenge counts match the original counting routine")
