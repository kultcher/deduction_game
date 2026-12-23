extends SceneTree
const LiveWorkshopFields = preload("res://ui/live_workshop_fields.gd")
const GamePresentation = preload("res://game/game_presentation.gd")
const GameBoard = preload("res://game/game_board.gd")
const Game = preload("res://game/game.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Canvas = preload("res://workshop/canvas_model.gd")
const Ghost = preload("res://workshop/ghost_juror.gd")
const Editor = preload("res://ui/live_case_workshop.gd")
const Bridge = preload("res://game/workshop_bridge.gd")
const Solver = preload("res://workshop/solver.gd")
var checks = 0
var fails = 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL: ", message)

func _run() -> void:
	_alibis()
	_readings()
	_ownership()
	_restore()
	_graded_content()
	await _ui()
	print("Reading challenge checks: %d; failures: %d" % [checks, fails])
	quit(1 if fails else 0)

func _alibis() -> void:
	var g = Game.new()
	g.new_case(44814, 10)
	g.w.dlog.detailed = false
	var n = g.w.by_id.nisha
	n.history[g.w.time_key(1, 3)] = "night:docks"
	# A vigil sees residents leaving the block (Nov 17): it watches Nisha's own block, and
	# Constance is made her neighbour so both can be seen going out.
	g.w.by_id.constance.home_block = n.home_block
	var vigil = GameBoard.add_card(g, {"kind": "sighting", "source": "player", "subject": ["constance", "nisha"], "vigil": true,
		"day": 1, "phase": 3, "block": n.home_block, "text": "Regression vigil: Constance and Nisha leaving home."})
	var home = GameBoard.add_card(g, {"kind": "alibi", "source": "nisha", "subject": ["nisha"], "day": 1, "phase": 3,
		"block": "docks", "text": "Regression Nisha says she was home."})
	for reverse in [false, true]:
		var board = Canvas.new(Live.view(g))
		var root: String = board.selected
		board.nodes[root].conclusion = {"target": "nisha", "type": "suspicious", "at": "Original alignment"}
		var v: String = "e:" + Live.Evidence.normalize_card(g.board[vigil - 1]).id
		var h: String = "e:" + Live.Evidence.normalize_card(g.board[home - 1]).id
		board.connect_cards(h, root)
		check(board.connect_cards(h if reverse else v, v if reverse else h) == "", "either direction connects")
		var merged: String = board.nodes[v].get("merged", "")
		check(board.nodes.get(merged, {}).get("kind", "") == "contradiction", "second vigil subject merges with matching alibi")
		check(board.selected == root, "merging already-linked evidence keeps the premise selected")
		board.connect_cards(merged, root)
		var value = board.compile(root)
		check(value.cards.size() == 2 and value.disputes.size() == 1, "both receipts survive even when the alibi was already linked to the premise")
		check(Live.status(g, value).ready, "live alibi challenge has an evaluator")
		var preview = Ghost.live(Live.snapshot(g, value))
		check(preview.ready and preview.proposal.effects.nisha.requested > 0, "ghost sees circumstantial suspicion")
		var filed = Live.file(g, value)
		check(g.board[filed - 1].supports.size() == 2, "filing retains both original board cards")
		var response = GamePresentation._evaluate_deduction(g, n, g.board[filed - 1], 1.0)
		if not response.get("workshop", false):
			print("Alibi fallback: ", n.workshop_state.get("issues", []), " / ", response)
			var captured = GamePresentation.workshop_snapshot(g, [filed], n.id)
			print("Prepare: ", Live.Assess.prepare(captured).issues)
			print("Union: ", preload("res://workshop/shared_ledger.gd").prepare(GamePresentation.workshop_snapshot(g, [], n.id), {str(filed): captured}, n.ledger).issues)
		check(response.get("workshop", false), "live presentation uses shared evaluation")
		check(response.get("repeated", false) or str(response.get("lines", [])).contains("Fine, I was out"), "good NPC admits a known false home account or retains that response on repetition")
		var applied = n.workshop_state.requested.duplicate(true)
		GamePresentation._evaluate_deduction(g, n, g.board[filed - 1], 1.0)
		check(n.workshop_state.requested == applied, "repeated alibi challenge does not stack")
		board.unmerge(merged)
		check(board.nodes.has(v) and board.nodes.has(h) and not board.nodes[v].has("merged") and not board.nodes[h].has("merged"), "unmerge restores both originals as visible evidence")
	# (The Sleepwalker's unremembered-outing check retired with Sleepwalker 1.0: burdens rework.)

func _readings() -> void:
	var g = Game.new()
	g.new_case(44814, 10)
	g.w.dlog.detailed = false
	var count1 = GameBoard.add_card(g, {"kind": "info", "role": "surveyor", "source": "greta", "subject": [],
		"day": 0, "phase": 3, "data": {"count": 1}, "text": "Regression Surveyor one block."})
	var count3 = GameBoard.add_card(g, {"kind": "info", "role": "surveyor", "source": "greta", "subject": [],
		"day": 0, "phase": 3, "data": {"count": 3}, "text": "Regression Surveyor three blocks."})
	for number in [count1, count3]:
		var board = Canvas.new(Live.view(g))
		var root: String = board.selected
		board.nodes[root].conclusion.target = "hollis"
		var id: String = Live.Evidence.normalize_card(g.board[number - 1]).id
		board.connect_cards("e:" + id, root)
		check(board.add_modifier("e:" + id, "unlikely") != "" and board.compile(root).reading_challenges.is_empty(), "no count can be called unlikely (removed, Michael, Dec 22)")
		check(board.add_modifier("e:" + id, "misled") == "", "a count can be called mistaken")
		var modifier: String = board.selected
		var value = board.compile(root)
		check(value.cards == [id] and value.reading_challenges[id].mode == "misled", "attached modifier preserves a single original")
		check(Ghost.live(Live.snapshot(g, value)).ready, "live challenge preview supported")
		var unsupported = Ghost.live(Live.snapshot(g, board.compile(root)))
		check(unsupported.proposal.reading_challenges[0].multiplier == 1, "bare Misled modifier supplies no free discount")
		board.add_modifier("e:" + id, "lying")
		var lying = Ghost.live(Live.snapshot(g, board.compile(root)))
		check(lying.proposal.reading_challenges[0].agreement == 0, "bare allegation cannot discredit a source")
		board.remove_modifier(modifier)
		check(board.compile(root).reading_challenges.is_empty(), "removing modifier restores direct report support")
	var ordinary = 0
	var extremes = 0
	var valid_draws = true
	for _i in range(1000):
		var result: int = g.w.surveyor_result(3)
		valid_draws = valid_draws and result != 3 and result in [1, 2, 4]
		if result == 2:
			ordinary += 1
		else:
			extremes += 1
	check(ordinary > 750 and extremes > 0, "impaired Surveyor strongly favors ordinary counts but retains rare tails")
	check(valid_draws, "all impaired draws exclude the true result")

## The graded test's holds mask for a role-checked gift (an Archivist pair) asks only
## whether the content holds: worlds where the reader is evil still count when one of the
## pair is a Minion (Codex on #142; the reader's honesty is weighed separately).
func _graded_content() -> void:
	var g = Game.new()
	g.new_case(44814, 10)
	g.w.dlog.detailed = false
	var goods: Array = g.w.npcs.filter(func(m): return not m.is_evil())
	var t = goods[0]
	var a = goods[1]
	var b = goods[2]
	var card: Dictionary = Bridge._reading(t.id, {"role": "archivist", "data": {"pair": [a.id, b.id], "role": "poisoner"}, "day": 0, "text": "Regression Archivist pair."})
	var view: Dictionary = Live.Assess.prepare(GamePresentation.workshop_snapshot(g, [GameBoard.add_card(g, card)], goods[3].id)).view
	var report: Dictionary = view.cards.filter(func(c): return c.get("role", "") == "archivist")[0]
	var worlds: Array = Solver.universe(view)
	var holds: PackedByteArray = Solver.reading_holds_table(view, report)
	var ti: int = Solver.person_index(view, t.id)
	var evil_reader := 0
	var evil_reader_holds := 0
	var wrong := 0
	for i in range(worlds.size()):
		var w: Dictionary = worlds[i]
		var minion_in_pair: bool = [a.id, b.id].any(func(p): return Solver.position_holds(view, w, p, "minion"))
		if holds[i] == 1 and not minion_in_pair:
			wrong += 1
		if (w.evil & (1 << ti)) != 0 and minion_in_pair:
			evil_reader += 1
			evil_reader_holds += holds[i]
	check(wrong == 0, "graded holds mask: an Archivist pair never holds without a Minion in the pair")
	# A Marked good person in the pair registers as evil, so an honest Archivist could get this
	# result, but it isn't true: the content-only mask doesn't hold there (Codex, #142).
	var marked_only := 0
	var marked_only_holds := 0
	for i in range(worlds.size()):
		var w: Dictionary = worlds[i]
		var mk: int = int(w.get("marked", -1))
		if mk < 0 or not Solver.person_ids(view)[mk] in [a.id, b.id]:
			continue
		if [a.id, b.id].any(func(p): return Solver.position_holds(view, w, p, "minion")):
			continue
		marked_only += 1
		marked_only_holds += holds[i]
	check(marked_only_holds == 0, "graded holds mask: a Marked good person in the pair doesn't make it hold (%d of %d)" % [marked_only_holds, marked_only])
	# The Gravedigger, which takes the Marked registration: a hanged good person read as a
	# Poisoner holds only where they really were one, not where they were Marked (Codex, #142).
	var g2 = Game.new()
	g2.new_case(44814, 10)
	g2.w.dlog.detailed = false
	var goods2: Array = g2.w.npcs.filter(func(m): return not m.is_evil())
	var hanged = goods2[1]
	hanged.alive = false
	g2.w.executions.append({"day": 1, "id": hanged.id, "yes": [], "no": []})
	GameBoard._facts(g2, [{"kind": "execution", "subject": [hanged.id], "source": "player", "day": 1, "phase": 2, "alive_before": g2.w.living().size() + 1,
		"text": "Regression: %s was executed on day 1." % hanged.name}])
	var gd: Dictionary = Bridge._reading(goods2[0].id, {"role": "gravedigger", "data": {"executed": hanged.id, "role": "poisoner"}, "day": 1, "text": "Regression Gravedigger reading."})
	var view2: Dictionary = Live.Assess.prepare(GamePresentation.workshop_snapshot(g2, [GameBoard.add_card(g2, gd)], goods2[3].id)).view
	var rep2: Array = view2.cards.filter(func(c): return c.get("role", "") == "gravedigger")
	if rep2.is_empty():
		check(false, "graded holds mask: the Gravedigger reading reaches the view")
		return
	var worlds2: Array = Solver.universe(view2)
	var holds2: PackedByteArray = Solver.reading_holds_table(view2, rep2[0])
	var hi: int = Solver.person_index(view2, hanged.id)
	var marked_hanged := 0
	var marked_hanged_holds := 0
	for i in range(worlds2.size()):
		var w2: Dictionary = worlds2[i]
		if int(w2.get("marked", -1)) == hi and (int(w2.evil) & (1 << hi)) == 0:
			marked_hanged += 1
			marked_hanged_holds += holds2[i]
	var total_holds := 0
	var poisoner_holds := 0
	for i in range(worlds2.size()):
		total_holds += holds2[i]
		if Solver.position_holds(view2, worlds2[i], hanged.id, "minion"):
			poisoner_holds += holds2[i]
	print("  Gravedigger, Marked good hanged: %d worlds, %d hold; all worlds %d, holding %d; hanged a Minion, holding %d" % [marked_hanged, marked_hanged_holds, worlds2.size(), total_holds, poisoner_holds])
	check(marked_hanged > 0 and marked_hanged_holds == 0, "graded holds mask: a Gravedigger's Poisoner read of a Marked good hanged person doesn't hold (%d of %d)" % [marked_hanged_holds, marked_hanged])
	check(evil_reader > 0 and evil_reader_holds == evil_reader, "graded holds mask is content-only: it holds where the reader is evil too (%d of %d)" % [evil_reader_holds, evil_reader])

func _ui() -> void:
	var g = Game.new()
	g.new_case(44814, 10)
	g.w.dlog.detailed = false
	var number = GameBoard.add_card(g, {"kind": "info", "role": "surveyor", "source": "greta", "day": 0, "phase": 3,
		"subject": [], "data": {"count": 3}, "text": "UI ordinary Surveyor regression."})
	var editor = Editor.new()
	editor.g = g
	root.add_child(editor)
	# A fresh Workshop starts blank; these checks argue the old preset premise.
	LiveWorkshopFields.set_premise_field(editor, editor.case_root, "type", "evil")
	LiveWorkshopFields.set_premise_field(editor, editor.case_root, "person", editor.board._default_target())
	await process_frame

	var premise: String = editor.board.selected
	editor.add_evidence(number)
	var evidence: String = editor.board.selected
	editor._context(evidence)
	check(not editor.context_menu.is_item_disabled(editor.context_menu.get_item_index(200)) and editor.context_menu.get_item_index(202) < 0, "a reading offers Mistaken, and no Unlikely call")
	editor.context_menu.hide()
	editor._context_action(200)
	var modifier: String = editor.board.selected
	check(editor.board.nodes[modifier].kind == "modifier" and editor.board.nodes[modifier].mode == "misled", "actual context action attaches Misled card")
	editor.board.connect_cards(modifier, premise)
	editor._open_answer(modifier)
	var selectors: Array = editor.case_box.find_children("*", "OptionButton", true, false)
	check(selectors.size() == 1, "modifier inspection offers one explanation selector")
	selectors[0].item_selected.emit(1)
	check(editor.board.nodes[modifier].mode == "lying", "actual answer signal changes the proposed cause")
	# Each entry sets the call it names: the menu picks by position (Dec 22, when "unlikely" left it).
	for pick in [["Mistaken", "impaired"], ["Suspected lie", "lying"], ["all along", "delusional"]]:
		selectors = editor.case_box.find_children("*", "OptionButton", true, false)
		var at: int = range(selectors[0].item_count).filter(func(i): return selectors[0].get_item_text(i).contains(pick[0])).back() if pick[0] == "all along" else range(selectors[0].item_count).filter(func(i): return selectors[0].get_item_text(i).contains(pick[0])).front()
		selectors[0].item_selected.emit(at)
		check(editor.board.nodes[modifier].mode == pick[1], "\"%s\" sets %s (got %s)" % [pick[0], pick[1], editor.board.nodes[modifier].mode])
	check(selectors[0].item_count == 3, "three ways to challenge a reading")
	LiveWorkshopFields.set_evidence_field(editor, modifier, "mode:lying")
	editor.answer_window.hide()
	editor.board.selected = premise
	var filed: int = editor._file()
	check(filed > 0 and g.board[filed - 1].workshop_case.reading_challenges.size() == 1, "UI filing retains modifier semantics")
	check(number in Live.supports(g, g.board[filed - 1].workshop_case).numbers and editor.status.text.contains("#%d" % filed), "the filed case holds the original, and the note gives its number")
	editor.refresh()
	check(editor.board.nodes.has(modifier), "live refresh retains attached modifier")
	editor._context(modifier)
	editor.context_menu.hide()
	editor._context_action(203)
	check(not editor.board.nodes.has(modifier) and editor.board.compile(premise).cards.size() == 1, "context removal keeps the underlying evidence linked")
	editor.queue_free()
	await process_frame

func _ownership() -> void:
	var g = Game.new()
	g.new_case(44814, 10)
	g.w.dlog.detailed = false
	# Chosen by what the case needs rather than by name (the deal moves with the Storyteller's
	# curation, Dec 6): the listener and the case's target are good townsfolk without a burden;
	# the teller is a Minion telling a made-up Surveyor reading, as the original fixture's was.
	var plain: Array = g.w.living_good().filter(func(m): return m.secret_mod == "")
	var n = plain[0]
	var target = plain[1]
	var teller = g.w.by_id[g.w.minion_ids[0]]
	n.info_log = []
	n.known_claims = {}
	n.ledger = {}
	n.role = "warden"
	n.workshop_state = {"reasoning_mode": "full", "confidence_mode": "scale"}
	n.trust = 0.8
	n.npc_trust[teller.id] = 0.9
	var number = GameBoard.add_card(g, {"kind": "info", "role": "surveyor", "source": teller.id, "day": 0, "phase": 3,
		"subject": [], "data": {"count": 1}, "text": "Owned Surveyor one regression."})
	var board = Canvas.new(Live.view(g))
	var root_id: String = board.selected
	board.nodes[root_id].conclusion.target = target.id
	var id: String = Live.Evidence.normalize_card(g.board[number - 1]).id
	board.connect_cards("e:" + id, root_id)
	var filed = Live.file(g, board.compile(root_id))
	GamePresentation._evaluate_deduction(g, n, g.board[filed - 1], 1.0)
	var initial: Dictionary = n.workshop_state.requested.duplicate(true)
	board.add_modifier("e:" + id, "misled")
	var modifier: String = board.selected
	filed = Live.file(g, board.compile(root_id), filed)
	check(n.workshop_state.requested == initial, "editing and filing alone do not change live challenge effects")
	var response = GamePresentation._evaluate_deduction(g, n, g.board[filed - 1], 1.0)
	check(response.get("workshop", false) and not response.get("reading_challenges", response.get("assessment", {}).get("reading_challenges", [])).is_empty(), "challenge reaches actual shared response")
	var challenged: Dictionary = n.workshop_state.requested.duplicate(true)
	# Smaller either way: the case may implicate or clear its target, as the deal falls.
	check(absf(challenged.get(target.id, 0.0)) < absf(initial.get(target.id, 0.0)), "accepted skepticism reduces the actual owned report effect (%.3f -> %.3f)" % [initial.get(target.id, 0.0), challenged.get(target.id, 0.0)])
	GamePresentation._evaluate_deduction(g, n, g.board[filed - 1], 1.0)
	check(n.workshop_state.requested == challenged, "repeated challenge cannot stack discount")
	board.remove_modifier(modifier)
	filed = Live.file(g, board.compile(root_id), filed)
	GamePresentation._evaluate_deduction(g, n, g.board[filed - 1], 1.0)
	check(n.workshop_state.requested == initial, "heard revision retracts exclusive challenge and restores original report weight")
	g.workshop_retract(filed, n.id)
	# The case's report and its challenge go with the case; what the listener holds from the
	# board itself (the player's public sightings) stays, and may still move people a little.
	var facts_left: Array = n.workshop_state.get("facts", [])
	check(not facts_left.any(func(f): return id in str(f)) and n.workshop_state.get("owned", {}).is_empty(),
		"withdrawal removes case-only report and challenge effects (%d board facts left)" % facts_left.size())

func _restore() -> void:
	var session = preload("res://workshop/session.gd").new()
	var board = Canvas.new(session.scenario.public_view)
	var main: String = board.selected
	var reading: Dictionary = session.scenario.public_view.cards.filter(func(c): return c.kind == "report" and c.role == "surveyor")[0]
	board.connect_cards("e:" + reading.id, main)
	board.add_modifier("e:" + reading.id, "misled")
	var value = board.compile(main)
	var copy = Canvas.new(session.scenario.public_view)
	var error: String = copy.restore(JSON.parse_string(JSON.stringify(board.export_data())), session)
	check(error == "" and copy.compile(main) == value, "modifier graph and original provenance survive JSON restoration")
	var listener = session.listeners[0].duplicate(true)
	var result = preload("res://workshop/jury.gd").evaluate(session.scenario.public_view, value, listener)
	var changed: Dictionary = value.duplicate(true)
	changed.reading_challenges[reading.id].mode = "lying"
	var second = preload("res://workshop/jury.gd").evaluate(session.scenario.public_view, changed, listener)
	check(not result.repeated and not second.repeated, "changing the proposed cause invalidates remembered assessment")
