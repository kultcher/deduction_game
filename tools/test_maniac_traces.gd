## The Maniac in the Trace Solver (docs/design/maniac_traces.md; Michael, Dec 24): on its scripts two lit traces are one killer's, the
## Maniac's, and one is the Demon's; and a hanged person can be marked as having been the Maniac. Checks the clicks, who fits which
## nights, nights that can't be, the Workshop card and its way into a filed case and back, and that other scripts are as they were.
## The deal is a real one on a script with the Maniac. The deaths, hangings, haunts and trace cards are placed by hand: a scene with
## three traces isn't something the game makes yet (Beadle's part), and the solver is what's under test.
##   godot --headless --path . --script res://tools/test_maniac_traces.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const GameBoard = preload("res://game/game_board.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const TraceSolver = preload("res://workshop/trace_solver.gd")
const WorkshopCanvas = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")
const CanvasTabs = preload("res://workshop/canvas_tabs.gd")
const Ghost = preload("res://workshop/ghost_juror.gd")
const SolverPanel = preload("res://ui/trace_solver_panel.gd")
const C = preload("res://sim/content.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _town(minions: Array) -> Object:
	var s = ScriptDef.default_script()
	s.name = "Maniac test"
	s.minions = minions
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(7350, 10, s)
	return g

func _spots(g, p, work: String, haunts: Array) -> void:
	p.work = work
	p.haunts = haunts
	for h in haunts:
		GameBoard.add_profile_receipt(g, {"kind": "haunt", "subject": [p.id], "source": "town", "loc": h, "locs": [h], "block": g.w.loc_block(h), "day": 1, "phase": 0, "text": "%s visits %s" % [p.id, h]})

## A scene's trace cards, their ids in the order given.
func _scene(g, victim, night: int, places: Array) -> Array:
	g.w.day = night
	victim.alive = false
	g.w.public_event("demon_death", [victim.id], "town")
	var out: Array = []
	for i in places.size():
		var n: int = GameBoard.add_card(g, {"kind": "trace", "source": "evidence", "day": night, "phase": C.EVENING, "crime_night": night, "victim": victim.id,
			"scene": "scene_" + victim.id, "scene_block": victim.home_block, "trace_family": "locations", "trace_subtype": "token", "trace_slot": i,
			"scene_trace_count": places.size(), "locs": places[i], "item_label": "a thing", "text": "Night %d, trace %d." % [night, i]})
		out.append(WorkshopCanvas.Evidence.normalize_card(g.board[n - 1]).id)
	return out

func _entry(ev: Dictionary, p) -> Dictionary:
	return ev.all_entries.filter(func(e): return e.id == p.id)[0]

func _run() -> void:
	var g = _town(["maniac", "poisoner", "changeling", "revenant"])
	var w = g.w
	g.profile_receipts.clear()
	g._profile_card_keys.clear()
	g._profile_fact_keys.clear()
	var who: Array = w.living_good()
	var hanged = who[0]    # fits the pairs of nights 1 and 2
	var other = who[1]     # fits the single trace of night 3
	var nobody = who[2]    # fits neither
	_spots(g, hanged, "bakery", ["chapel", "mill"])
	_spots(g, other, "smithy", ["well", "graveyard"])
	_spots(g, nobody, "wharf", ["mill", "tavern"])
	GameBoard._home_cards(g)
	var n1: Array = _scene(g, who[3], 1, [["bakery", "tavern"], ["chapel", "well"]])
	var n2: Array = _scene(g, who[4], 2, [["smithy", "graveyard"], ["mill", "tavern"], ["bakery", "well"]])
	w.day = 3
	hanged.alive = false
	w.public_event("execution", [hanged.id], "town")
	var view: Dictionary = WorkshopCanvas.view(g)
	var early: Dictionary = TraceSolver.build_matrix(view)
	check(early.maniac_script and early.hanging_dividers.size() == 1 and early.hanging_dividers[0].after_night == 2 and early.scion_dividers.is_empty(), "a hanging has its divider before any later scene, and it isn't the Scion's")
	var n3: Array = _scene(g, who[5], 3, [["smithy", "graveyard"], ["well", "tavern"]])
	view = WorkshopCanvas.view(g)
	var matrix: Dictionary = TraceSolver.build_matrix(view)
	check(matrix.max_rows == 3 and matrix.columns[1].rows.size() == 3, "a scene with three traces shows all three")

	check(matrix.columns.all(func(c): return not c.bell_claimed), "with no toll told of, no night is marked for one")
	var told: Dictionary = view.duplicate(true)
	told.cards.append({"id": "toll", "kind": "report", "role": "sexton", "source": other.id, "night": 2, "data": {"night": 2}})
	check(TraceSolver.build_matrix(told).columns.map(func(c): return c.bell_claimed) == [false, true, false], "a claimed toll marks its own night")

	# The clicks.
	var sel: Dictionary = {}
	for id in n2:
		sel = TraceSolver.toggled(sel, 2, id, true)
	check(TraceSolver.lit(sel, 2) == [n2[1], n2[2]], "two can be lit, and a third puts out the first")
	check(TraceSolver.toggled(sel, 2, n2[1], true) == {2: n2[2]} and TraceSolver.toggled({2: n2[2]}, 2, n2[2], true).is_empty(), "a lit one goes out")
	check(TraceSolver.toggled({2: n2[0]}, 2, n2[1], false) == {2: n2[1]}, "without the Maniac a second click swaps")

	# Who fits: the Maniac's nights 1 and 2, the Demon's night 3.
	sel = {1: n1, 2: [n2[1], n2[2]], 3: n3[0]}
	var ev: Dictionary = TraceSolver.evaluate_selection(view, sel)
	check(ev.maniac_nights == [1, 2] and ev.demon_nights == [3], "two lit is the Maniac's night, one the Demon's")
	check(_entry(ev, hanged).maniac_fit == "matches" and _entry(ev, hanged).demon_fit == "contradicts", "the hanged fit the Maniac's nights, and aren't the Demon, since the case went on (%s)" % [_entry(ev, hanged).demon_reason])
	check(_entry(ev, other).maniac_fit == "contradicts" and _entry(ev, other).demon_fit == "matches" and other.id in ev.matches_ids, "another fits the Demon's")
	check(_entry(ev, nobody).maniac_fit == "contradicts" and _entry(ev, nobody).demon_fit == "contradicts" and nobody.id in ev.contradicts_ids, "and someone fits neither")
	var wrong: Dictionary = TraceSolver.evaluate_selection(view, {1: n1, 2: [n2[0], n2[1]]})
	check(_entry(wrong, hanged).maniac_fit == "contradicts", "with the wrong two of three, the real one doesn't fit")
	check(not ["matches", "suggest"].any(func(k): return wrong.has(k)) and wrong.broken_nights.is_empty(), "and nothing says so")
	# A bell's night in the middle: the Demon's, between the Maniac's.
	var bell: Dictionary = TraceSolver.evaluate_selection(view, {1: n1, 2: n2[0]})
	check(bell.maniac_nights == [1] and bell.demon_nights == [2] and _entry(bell, other).demon_fit == "matches", "a night with one lit is the Demon's, whatever comes before it")

	# The mark.
	var marked: Dictionary = TraceSolver.marked(sel, hanged.id)
	ev = TraceSolver.evaluate_selection(view, marked)
	check(ev.marked_maniac == hanged.id and _entry(ev, hanged).maniac_fit == "matches" and _entry(ev, other).maniac_fit == "contradicts" and ev.broken_nights.is_empty(), "marked, the hanged person answers for the Maniac's nights, and nobody else does")
	check(TraceSolver.marked(marked, hanged.id) == sel, "a second click takes the mark off")
	ev = TraceSolver.evaluate_selection(view, TraceSolver.marked({1: n1, 3: n3}, hanged.id))
	check(ev.broken_nights == [3] and _entry(ev, hanged).maniac_fit == "matches", "a pair after the hanging can't be, and the nights before it still count")
	check(not TraceSolver.evaluate_selection(view, TraceSolver.marked(sel, other.id)).selected_by_night.has(TraceSolver.MARK), "only someone hanged can be marked")

	# On the Workshop board, into a case and back.
	var model = CanvasModel.new(view)
	var root_id: String = model.selected
	model.nodes[root_id].conclusion = {"type": "evil", "target": other.id, "at": view.alignment_epoch}
	var tc: String = model.add_trace_chain(marked)
	check(model.add_trace_chain({1: [n1[1], n1[0]], 2: [n2[2], n2[1]], 3: n3[0], TraceSolver.MARK: hanged.id}) == tc, "the same choice, lit in another order, is the same card")
	check(model.nodes[tc].trace_ids.size() == 5 and model.nodes[tc].sibling_trace_ids.size() == 2 and "3 nights" in model.title(tc), "the card holds what's lit, and the passers' beside it (%s)" % model.title(tc))
	model.connect_cards(tc, root_id)
	var compiled: Dictionary = model.compile(root_id)
	var ta: Dictionary = compiled.trace_assessments[0]
	check((n1 + n2 + n3).all(func(id): return id in compiled.cards) and ta.scenes[1].lit == [n2[1], n2[2]] and ta.scenes[1].third_trace_id == n2[2] and ta.scenes[1].w3.size() == view.people.size() and ta.marked_maniac == hanged.id, "the case cites every trace, and hands on what was lit, the third trace and the mark")
	var seen := func(choice: Dictionary) -> Array: return TraceSolver.compile_assessment(view, choice).scenes.map(func(sc): return [sc.w1, sc.w2, sc.w3, sc.scene_trace_count])
	check(seen.call({2: n2[0]}) == seen.call({2: [n2[1], n2[2]]}) and seen.call({1: n1[1]}) == seen.call({1: n1}), "whichever were lit, the judge is shown the same traces")
	# The developer's trace check (Debug, Preview): at a scene of three, whoever killed there left two.
	var three: Dictionary = compiled.duplicate(true)
	three.erase("trace_assessments")
	three.cards = n2 + model.nodes[tc].receipt_ids   # with everyone's haunts
	var sums: Dictionary = WorkshopCanvas.trace_summary(g, three)
	check(sums.has_traces and nobody.name in sums.contradicted and other.name in sums.compatible and "Three-trace scene (3 linked)" in sums.text, "one trace of three isn't enough to have killed there (%s)" % [sums.text])
	three.cards.erase(n2[2])
	sums = WorkshopCanvas.trace_summary(g, three)
	check(sums.unresolved.any(func(t): return t.begins_with(nobody.name)), "and with one of the three not linked, it's left open")
	check(Ghost.live(WorkshopCanvas.snapshot(g, compiled)).ready, "and can be weighed")
	var again: Dictionary = CanvasTabs.rebuild(view, compiled)
	var chains: Array = again.canvas.nodes.values().filter(func(n): return n.kind == "trace_chain")
	check(chains.size() == 1 and chains[0].selected_by_night == model.nodes[tc].selected_by_night, "a filed case opens with the same choice")
	var session = preload("res://workshop/session.gd").new()
	session.scenario = {"public_view": view}
	var copy = CanvasModel.new(view)
	check(copy.restore(JSON.parse_string(JSON.stringify(model.export_data())), session) == "" and copy.nodes[tc].selected_by_night == model.nodes[tc].selected_by_night, "and so does a saved board")

	# The panel's clicks.
	var panel = SolverPanel.new()
	root.add_child(panel)
	panel.set_game(g)
	panel.toggle_trace(2, n2[0])
	panel.toggle_trace(2, n2[2])
	panel.toggle_mark(hanged.id)
	check(TraceSolver.lit(panel.selected_by_night, 2) == [n2[0], n2[2]] and panel.last_evaluation.marked_maniac == hanged.id, "the panel lights a pair and takes the mark")
	panel.set_selection(model.nodes[tc].selected_by_night)
	check(panel.last_evaluation.maniac_nights == [1, 2], "and opens a card's choice again")
	panel.queue_free()

	# Every other script is as it was: one trace a night, and no mark.
	var plain: Dictionary = view.duplicate(true)
	plain.script_minions = ["poisoner", "changeling", "revenant", "scion"]
	ev = TraceSolver.evaluate_selection(plain, marked)
	check(ev.selected_by_night == {1: n1[0], 2: n2[1], 3: n3[0]} and not ev.matrix.maniac_script and not _entry(ev, other).has("maniac_fit"), "without the Maniac on the script, one trace a night and no mark")
	var old: Dictionary = TraceSolver.compile_assessment(plain, {1: n1[0]})
	check(not old.has("marked_maniac") and not old.scenes[0].has("lit") and old.scenes[0].two_cited, "and a card hands on just what it did")
	print("Maniac traces: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
