extends SceneTree
const Fields = preload("res://ui/live_workshop_fields.gd")
const GameBoard = preload("res://game/game_board.gd")
const Session = preload("res://workshop/session.gd")
const Model = preload("res://workshop/canvas_model.gd")
const Solver = preload("res://workshop/solver.gd")
const Jury = preload("res://workshop/jury.gd")
const Game = preload("res://game/game.gd")
const Editor = preload("res://ui/live_case_workshop.gd")
const Live = preload("res://game/workshop_canvas.gd")
var checks = 0
var fails = 0

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var s = Session.new(692)
	var board = Model.new(s.scenario.public_view)
	check(board.nodes.values().filter(func(n): return n.kind == "evidence").size() == 16, "all fixture evidence has one distinct canvas copy")
	board.mockup()
	var main: String = board.selected
	var hollis: String = board.nodes.keys().filter(func(id): return board.nodes[id].kind == "premise" and board.nodes[id].conclusion.get("target") == "hollis")[0]
	var accusation = board.compile(main)
	check(accusation.cards.size() == 5 and accusation.disputes.size() == 1, "mockup compiles the reading chain and challenged alibi into one case")
	check(s.validate_case(accusation) == "", "canvas case passes the same input validation as list cases")
	var analysis = Solver.analyze(board.view, accusation)
	# Eight towns since the Dowser says only that someone was there (two with the first Dowser's count of three: Dec 31).
	check(analysis.compatible == 8 and analysis.movement_ok and analysis.errors.is_empty(), "quoting a challenged alibi no longer asserts home and out together")
	var roots = board.compile(hollis)
	check(roots.cards == ["dowse", "rumor", "survey"], "Merritt's shared links contribute one original report")
	var flat = Model.new(board.view)
	var flat_root = flat.add_premise("hollis", "evil", Vector2.ZERO)
	for id in ["survey", "rumor", "dowse"]:
		flat.connect_cards("e:" + id, flat_root)
	var neutral: Dictionary = s.baseline[3].duplicate(true)
	for id in neutral.npc_trust:
		neutral.npc_trust[id] = 0.5
		neutral.suspicion[id] = 0.1
	var linked = Jury.evaluate(board.view, roots, neutral.duplicate(true))
	var directly = Jury.evaluate(board.view, flat.compile(flat_root), neutral.duplicate(true))
	check(linked.agreement == directly.agreement and linked.suspicion_delta == directly.suspicion_delta, "Merritt through Bart/Finnegan and three direct links have identical evidential value")
	for insight in [0.1, 0.5, 0.9]:
		var bounded = neutral.duplicate(true)
		bounded.reasoning_mode = "bounded"
		bounded.insight = insight
		check(Jury.evaluate(board.view, roots, bounded.duplicate(true)).agreement == Jury.evaluate(board.view, flat.compile(flat_root), bounded.duplicate(true)).agreement, "the same chained/direct roots also agree under bounded Insight %.1f" % insight)
	var structure = flat.add_premise("constance", "support", Vector2.ZERO)
	flat.nodes[structure].positions = {"nisha": "evil"}
	flat.nodes[flat_root].positions = {"nisha": "good"}
	flat.connect_cards(structure, flat_root)
	# Compile no longer emits positions (Dec 1): the Assume UI is gone, so the node
	# fields stay out of the compiled case and nothing conflicts there.
	var compiled = flat.compile(flat_root)
	check(compiled.positions.is_empty() and compiled.lines.all(func(l): return not l.has("assumption_sets")), "compile emits no positions or assumption sets")
	# The solver core still flags the conflict when positions are present in the case
	# data (the dead-but-harmless machinery, as case_eval's derived positions can
	# still supply them): inject them the way compile used to.
	compiled.positions = {"nisha": "good"}
	for line in compiled.lines:
		if line.id == structure:
			line["assumption_sets"] = [{"nisha": "evil"}]
	check(not Solver.analyze(flat.view, compiled).errors.is_empty(), "incompatible assumptions on a root and supporting premise are exposed")
	var nested = flat.add_premise("constance", "support", Vector2.ZERO)
	flat.nodes[nested].positions = {"nisha": "good"}
	flat.connect_cards(nested, structure)
	flat.nodes[flat_root].positions = {}
	var compiled_nested = flat.compile(flat_root)
	compiled_nested.positions = {}
	for line in compiled_nested.lines:
		if line.id == structure:
			line["assumption_sets"] = [{"nisha": "evil"}, {"nisha": "good"}]
	check(not Solver.analyze(flat.view, compiled_nested).errors.is_empty(), "conflicting assumptions inside a nested branch cannot silently overwrite each other")
	board.nodes["e:rumor"].at = [987.0, 333.0]
	check(Jury.evaluate(board.view, board.compile(hollis), neutral.duplicate(true)).agreement == linked.agreement, "physical layout cannot alter conviction")
	var no_alibi = accusation.duplicate(true)
	no_alibi.cards = ["survey", "rumor", "dowse"]
	no_alibi.lines = []
	no_alibi.disputes = []
	var before = Jury.evaluate(board.view, no_alibi, neutral.duplicate(true))
	var after = Jury.evaluate(board.view, accusation, neutral.duplicate(true))
	check(after.agreement > before.agreement and after.assessment.compatible == before.assessment.compatible, "challenged alibi favors Constance without deleting the Nisha alternative")
	check(after.response.contains("not proof") and after.case_eval.movement.size() == 1, "false alibi remains one explicit circumstantial factor, not proof of evil")
	var duplicate_dispute = accusation.duplicate(true)
	duplicate_dispute.disputes.append(duplicate_dispute.disputes[0].duplicate(true))
	check(Jury.evaluate(board.view, duplicate_dispute, neutral.duplicate(true)).agreement == after.agreement, "repeating the same contradiction cannot multiply its factor")
	var watch_case = accusation.duplicate(true)
	watch_case.cards = ["survey", "rumor", "dowse", "watch1", "alibi1"]
	watch_case.lines = []
	watch_case.disputes = [{"reports": ["alibi1", "watch1"], "challenged": "alibi1", "preferred": "watch1"}]
	var impaired_watch = neutral.duplicate(true)
	impaired_watch.reading_reliability[Solver.semantic_key(Solver.card_by_id(board.view, "watch1"))] = 0.0
	var doubted = Jury.evaluate(board.view, watch_case, impaired_watch)
	check(doubted.case_eval.movement.is_empty() and Solver.Graph.compile_case(board.view, watch_case).quoted_cards == ["alibi1"], "rejecting the observation removes the false-alibi factor without endorsing the quoted alibi")
	var unframed = accusation.duplicate(true)
	unframed.disputes = []
	check(not Solver.analyze(board.view, unframed).movement_ok, "the same accounts still conflict if both are endorsed")
	check(Solver.analyze(board.view, accusation).movement_ok, "framed/unframed movement caches do not leak into each other")
	var doubter = neutral.duplicate(true)
	doubter.reasoning_mode = "bounded"
	doubter.insight = 0.9
	check(Jury.evaluate(board.view, accusation, doubter).reasoning.status != "inconsistent", "bounded reasoning also understands a challenged statement")
	check(flat.connect_cards(flat_root, "e:rumor") != "", "circular premise/evidence links are refused")
	var gift = Model.new(board.view)
	check(gift.connect_cards("e:gift_claim", "e:vigil1") == "" and gift.links[0].kind == "explains_outing", "an applicable walking claim defaults to an outing explanation")
	check(gift.connect_cards("e:vigil1", gift.selected) == "" and gift.compile(gift.selected).citations.get("constance:1") == "gift_claim", "role links compile to the same explicit gift citation as the old editor")
	gift.nodes["e:vigil1"].reasons = {"constance:1": "evil"}
	check(gift.compile(gift.selected).reasons["constance:1"] == "evil", "an explicit outing answer overrides the automatic gift-explanation default")
	var wrong_gift = Model.new(board.view)
	wrong_gift.connect_cards("e:gift_claim", "e:alibi1")
	check(wrong_gift.links[0].kind == "read_together", "a walking claim does not explain a report that the person stayed home")
	var group: String = board.nodes.keys().filter(func(id): return board.nodes[id].kind == "contradiction")[0]
	check(board.nodes["e:alibi1"].get("merged") == group and board.nodes["e:vigil1"].get("merged") == group, "merged contradiction retains both hidden original copies")
	var saved = JSON.parse_string(JSON.stringify(board.export_data()))
	var restored = Model.new(board.view)
	check(restored.restore(saved, s) == "" and restored.compile(main) == board.compile(main), "canvas layout and graph semantics survive JSON restoration")
	var corrupt = saved.duplicate(true)
	corrupt.nodes[group].dispute.preferred = "rumor"
	var unchanged = restored.export_data()
	check(restored.restore(corrupt, s) != "" and restored.export_data() == unchanged, "invalid contradiction provenance is rejected atomically")
	board.unmerge(group)
	check(not board.nodes["e:alibi1"].has("merged") and not board.nodes["e:vigil1"].has("merged") and board.compile(main).disputes.is_empty(), "unlink restores the original cards and removes the false-alibi interpretation")
	var deleted = Model.new(board.view)
	var disposable = deleted.add_premise("constance", "suspicious", Vector2.ZERO)
	deleted.connect_cards("e:vigil1", disposable)
	deleted.connect_cards("e:alibi1", disposable)
	deleted.connect_cards("e:vigil1", "e:alibi1")
	deleted.remove_premise(disposable)
	check(Model.new(board.view).restore(JSON.parse_string(JSON.stringify(deleted.export_data())), s) == "", "removing a premise also cleans merged originals' retained link references")
	_merged_gift_links(s)
	_given_link(board.view, s)
	_supports_index()
	await _ui()
	print("Workshop canvas: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## The canvas's input and answer controls, on the live Workshop (the fixture scene that used to
## carry these checks was retired, Nov 20): drag, the link handle, and a reading's answer slots.
func _ui() -> void:
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.new_case(5, 10)
	g.w.day = 2
	var goods: Array = g.w.living_good()
	var reading: int = GameBoard.add_card(g, {"kind": "info", "source": goods[0].id, "role": "archivist", "day": 0, "phase": 3,
		"data": {"pair": [goods[2].id, goods[3].id], "role": "poisoner"}, "text": "%s's Archivist reading: one of %s and %s is the Poisoner" % [goods[0].name, goods[2].name, goods[3].name]})
	var group: Array = goods.slice(1, 5).map(func(n): return n.id)
	var dowse: int = GameBoard.add_card(g, {"kind": "info", "source": goods[5].id, "role": "dowser", "day": 1, "phase": 1,
		"data": {"group": group, "yes": true, "block": "market"}, "text": "%s's Dowser reading: two evil among four on the Market" % goods[5].name})
	var scene = Editor.new()
	scene.g = g
	root.size = Vector2i(1400, 950)
	root.add_child(scene)
	await process_frame
	scene.add_evidence(reading)
	scene.add_evidence(dowse)
	var r_id: String = "e:" + Live.Evidence.normalize_card(g.board[reading - 1]).id
	var d_id: String = "e:" + Live.Evidence.normalize_card(g.board[dowse - 1]).id
	scene.board.nodes[r_id].at = [80.0, 120.0]
	scene.board.nodes[d_id].at = [520.0, 120.0]
	var canvas = scene.canvas
	canvas.queue_redraw()
	await process_frame
	await process_frame
	var original: Array = scene.board.nodes[r_id].at.duplicate()
	var point: Vector2 = canvas.hit[r_id].position + Vector2(35, 55)
	_mouse(canvas, point, true)
	var motion = InputEventMouseMotion.new()
	motion.position = point + Vector2(55, 25)
	canvas._gui_input(motion)
	_mouse(canvas, motion.position, false)
	check(scene.board.nodes[r_id].at != original, "left-drag moves the actual evidence card")
	await process_frame
	var link_point: Vector2 = canvas._link_rect(canvas.hit[r_id]).get_center()
	_mouse(canvas, link_point, true)
	_mouse(canvas, link_point, false)
	var dest: Vector2 = canvas.hit[d_id].position + Vector2(20, 65)
	_mouse(canvas, dest, true)
	_mouse(canvas, dest, false)
	check(scene.board.links.any(func(e): return e.from == r_id and e.to == d_id) and canvas.drag == "", "Link then destination connects actual cards without starting a drag")
	# Right-clicking its string cuts it, and Undo ties it again (Michael, Dec 26).
	var tied: Dictionary = scene.board.links.filter(func(e): return e.from == r_id and e.to == d_id)[0].duplicate(true)
	var others: int = scene.board.links.size() - 1
	scene.cut_string(scene.board.links.filter(func(e): return e.from == r_id and e.to == d_id)[0], Vector2(400, 200))
	check(scene.board.links.size() == others and scene.board.nodes.has(r_id) and scene.board.nodes.has(d_id) and not scene.undo_button.disabled, "cutting a string takes the link and leaves both cards")
	scene._undo_remove()
	check(scene.board.links.has(tied) and scene.board.links.size() == others + 1 and scene.undo_button.disabled, "Undo ties it again")
	# Double-click on an ordinary card starts a link (Michael, Dec 23), and on its Link button keeps the one begun.
	_mouse(canvas, canvas.hit[r_id].position + Vector2(20, 65), true, true)
	check(canvas.linking == r_id, "a double-click starts a link")
	_mouse(canvas, canvas._link_rect(canvas.hit[r_id]).get_center(), true, true)
	check(canvas.linking == r_id, "a double-click on Link leaves its link begun")
	canvas.linking = ""
	# A reading is answered on its card.
	var fact: String = r_id.trim_prefix("e:")
	Fields.set_evidence_field(scene, r_id, "pick:" + goods[2].id)
	check(scene.board.nodes[r_id].answers.get(fact, {}).get("slots", []) == [goods[2].id], "a click on a face records who it names")
	var d_fact: String = d_id.trim_prefix("e:")
	var asked: Array = scene._report(d_fact).data.group
	Fields.set_evidence_field(scene, d_id, "pick:" + asked[1])
	Fields.set_evidence_field(scene, d_id, "pick:" + asked[0])
	check(scene.board.nodes[d_id].answers[d_fact].positive == [asked[1], asked[0]], "a reading of two takes two")
	Fields.set_evidence_field(scene, d_id, "pick:" + asked[0])
	check(scene.board.nodes[d_id].answers[d_fact].positive == [asked[1]], "and a second click takes one back")
	scene.queue_free()
	await process_frame

func _mouse(canvas, at: Vector2, pressed: bool, double: bool = false) -> void:
	var event = InputEventMouseButton.new()
	event.position = at
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	event.double_click = double
	canvas._gui_input(event)

func check(okay: bool, label: String) -> void:
	checks += 1
	if okay:
		print("PASS: " + label)
	else:
		fails += 1
		push_error("FAIL: " + label)

func _merged_gift_links(session) -> void:
	for before_merge in [false, true]:
		for reverse in [false, true]:
			var board = Model.new(session.scenario.public_view)
			var premise: String = board.selected
			board.connect_cards("e:vigil1", premise)
			if before_merge:
				board.connect_cards("e:gift_claim", "e:vigil1")
			board.connect_cards("e:alibi1" if reverse else "e:vigil1", "e:vigil1" if reverse else "e:alibi1")
			var merged: String = board.nodes["e:vigil1"].merged
			if not before_merge:
				check(board.connect_cards("e:gift_claim", merged) == "", "gift claim can explain the original sighting inside a contradiction")
			var value = board.compile(premise)
			check(value.reasons.get("constance:1") == "gift" and value.citations.get("constance:1") == "gift_claim", "merge retains the original gift citation in either link order and drag direction")
			check(session.validate_case(value) == "", "gift-explained contradiction compiles to a valid case")
			var restored = Model.new(board.view)
			var error: String = restored.restore(JSON.parse_string(JSON.stringify(board.export_data())), session)
			check(error == "" and restored.compile(premise) == value, "gift-explained contradiction survives Save/Open: " + error)
			restored.unmerge(merged)
			check(restored.compile(premise).citations.get("constance:1") == "gift_claim", "unmerge retains gift links made before or after the merge")
			restored.unlink("e:gift_claim", "e:vigil1")
			check(not restored.compile(premise).citations.has("constance:1"), "unlinking the restored gift edge retracts its explanation")


## Triage 5.1 (the cheap version): premise -> card on a card that already argues another
## premise keeps its direction as "given <premise>": the premise and its evidence join the
## root's evidence. On a card that argues nothing yet, the drag still means it supports.
func _given_link(view: Dictionary, session) -> void:
	var m = Model.new(view)
	var root: String = m.add_premise("hollis", "evil", Vector2.ZERO)
	var aside: String = m.add_premise("constance", "good", Vector2(0, 200))
	m.connect_cards("e:survey", root)
	m.connect_cards("e:dowse", aside)
	check(m.connect_cards(aside, "e:survey") == "", "premise -> a card that argues another premise links")
	var edge: Array = m.links.filter(func(e): return e.from == aside and e.to == "e:survey")
	check(edge.size() == 1 and edge[0].kind == "given", "and keeps its direction, as \"given\" (%s)" % str(edge))
	var compiled: Dictionary = m.compile(root)
	check("survey" in compiled.cards and "dowse" in compiled.cards, "the premise's evidence joins the root's (%s)" % str(compiled.cards))
	var fresh: String = m.add_premise("nisha", "evil", Vector2(0, 400))
	check(m.connect_cards(fresh, "e:rumor") == "" and m.links.any(func(e): return e.from == "e:rumor" and e.to == fresh and e.kind == "supports"), "premise -> a card that argues nothing yet: the card supports the premise, as before")
	check(m.connect_cards(aside, "e:dowse") != "", "premise -> one of its own cards would be circular")
	# Merging a card with a given premise into a contradiction keeps the given link (Codex on #159).
	var mg = Model.new(view)
	var mroot: String = mg.add_premise("constance", "evil", Vector2.ZERO)
	var maside: String = mg.add_premise("nisha", "good", Vector2(0, 200))
	mg.connect_cards("e:alibi1", mroot)
	mg.connect_cards("e:survey", maside)
	mg.connect_cards(maside, "e:alibi1")
	check(mg.links.any(func(e): return e.from == maside and e.to == "e:alibi1" and e.kind == "given"), "(fixture) a given premise on the alibi")
	mg.connect_cards("e:vigil1", "e:alibi1")
	var merged: Array = mg.nodes.keys().filter(func(k): return mg.nodes[k].kind == "contradiction")
	check(merged.size() == 1 and mg.links.any(func(e): return e.from == maside and e.to == merged[0] and e.kind == "given"), "merging the alibi into a contradiction keeps the given link onto it")
	check("survey" in mg.compile(mroot).cards, "and the given premise's evidence stays in the root's (%s)" % str(mg.compile(mroot).cards))
	# A given premise's assumptions no longer go with the line it runs through (Dec 1):
	# compile emits no assumption_sets, so the direct line carries none.
	var ma = Model.new(view)
	var aroot: String = ma.add_premise("hollis", "evil", Vector2.ZERO)
	var aaside: String = ma.add_premise("constance", "good", Vector2(0, 200))
	ma.nodes[aaside].positions = {"nisha": "good"}
	ma.connect_cards("e:survey", aroot)
	ma.connect_cards("e:dowse", aaside)
	ma.connect_cards(aaside, "e:survey")
	var direct_lines: Array = ma.compile(aroot).lines.filter(func(l): return l.id == "direct")
	check(direct_lines.size() == 1 and not direct_lines[0].has("assumption_sets"), "a given premise's assumptions no longer ride the line it runs through (%s)" % str(direct_lines))
	var reopened = Model.new(view)
	check(reopened.restore(JSON.parse_string(JSON.stringify(m.export_data())), session) == "" and reopened.links.any(func(e): return e.kind == "given"), "a saved canvas with a given link reopens with it (Codex on #159)")

## WorkshopCanvas.supports() indexes receipts once while preserving first-match board order,
## alias_ids precedence, skipping of deleted/deduction cards, and missing-id reporting.
func _supports_index() -> void:
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.new_case(5, 7)
	var goods: Array = g.w.living_good()
	var s_del: int = GameBoard.add_card(g, {"kind": "claim", "source": goods[0].id, "subject": [goods[0].id], "role": "seer", "day": 1, "phase": 1, "text": "Deleted claim"})
	g.board[s_del - 1]["deleted"] = true
	var del_id: String = str(Live.Evidence.normalize_card(g.board[s_del - 1]).id)
	var s_ded: int = GameBoard.add_card(g, {"kind": "deduction", "source": "player", "day": 1, "phase": 1, "text": "Filed deduction"})
	var ded_id: String = str(Live.Evidence.normalize_card(g.board[s_ded - 1]).id)
	var s_first: int = GameBoard.add_card(g, {"kind": "claim", "source": goods[1].id, "subject": [goods[1].id], "role": "clerk", "day": 1, "phase": 1, "text": "First clerk claim"})
	var first_id: String = str(Live.Evidence.normalize_card(g.board[s_first - 1]).id)
	# Deliberately synthetic (real play and GameBoard.add_card cannot produce a duplicate receipt
	# or assign another claim's canonical id as an alias): these are the only way to test which
	# match wins first-match board-order precedence in WorkshopCanvas.supports().
	var dup_card: Dictionary = g.board[s_first - 1].duplicate(true)
	var s_dup: int = g.board.size() + 1
	dup_card["n"] = s_dup
	g.board.append(dup_card)
	var s_later: int = GameBoard.add_card(g, {"kind": "claim", "source": goods[2].id, "subject": [goods[2].id], "role": "dowser", "day": 1, "phase": 1, "text": "Later dowser claim"})
	var later_id: String = str(Live.Evidence.normalize_card(g.board[s_later - 1]).id)
	g.board[s_first - 1]["alias_ids"] = [later_id, "legacy:alias"]
	var res: Dictionary = Live.supports(g, {"cards": [first_id, later_id, "legacy:alias", del_id, ded_id, "missing:id"]})
	check(s_dup != s_first and res.numbers == [s_first, s_first, s_first],
		"supports() keeps first-match board order and earlier alias_ids precedence (%s)" % str(res.numbers))
	check(res.issues.size() == 3 and "missing:id" in res.issues[2] and del_id in res.issues[0] and ded_id in res.issues[1],
		"supports() skips deleted and deduction cards and reports missing ids (%s)" % str(res.issues))
	var empty_res: Dictionary = Live.supports(g, {"cards": []})
	check(empty_res.numbers.is_empty() and empty_res.issues.is_empty(),
		"supports() returns empty numbers and issues for empty cards")
