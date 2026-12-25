## The Trace Solver panel on a script with the Maniac (docs/design/maniac_traces.md; Michael, Dec 24): a wider panel that fits a
## Steam Deck with three traces a night, the bracket joining two lit ones, a mark each for the Maniac's nights and the Demon's, and
## a hanging that can be clicked. Other scripts keep the panel they had. The solver itself is tools/test_maniac_traces.gd.
## The deal is a real one on a script with the Maniac; the deaths, the hanging and the trace cards are placed by hand, because three
## traces at a scene isn't something the game makes yet (Beadle's part).
##   godot --headless --path . --script res://tools/test_maniac_trace_panel.gd
extends SceneTree

const GameBoard = preload("res://game/game_board.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const TraceSolver = preload("res://workshop/trace_solver.gd")
const WorkshopCanvas = preload("res://game/workshop_canvas.gd")
const Maniac = preload("res://ui/trace_solver_maniac.gd")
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

func _frames(n: int) -> void:
	for i in n:
		await process_frame

func _case(m, minions: Array) -> Object:
	var s = ScriptDef.default_script()
	s.name = "Maniac panel test"
	s.minions = minions
	for i in m.size_opt.item_count:
		if int(m.size_opt.get_item_metadata(i)) == 10:
			m.size_opt.select(i)
	m.seed_box.value = 7350
	m.current_script = s
	m._new_case()
	return m.g

func _scene(g, victim, night: int, places: Array) -> Array:
	g.w.day = night
	victim.alive = false
	g.w.public_event("demon_death", [victim.id], "town")
	var out: Array = []
	for i in places.size():
		var n: int = GameBoard.add_card(g, {"kind": "trace", "source": "evidence", "day": night, "phase": C.EVENING, "crime_night": night, "victim": victim.id,
			"scene": "scene_" + victim.id, "scene_block": victim.home_block, "trace_family": "locations", "trace_subtype": "token", "trace_slot": i,
			"scene_trace_count": places.size(), "locs": places[i], "item_label": "a grease-darkened brass farthing", "text": "Night %d, trace %d." % [night, i]})
		out.append(WorkshopCanvas.Evidence.normalize_card(g.board[n - 1]).id)
	return out

## Four nights, three traces each, and a hanging before the third.
func _nights(g) -> Dictionary:
	var who: Array = g.w.living_good()
	var ids: Dictionary = {}
	for night in [1, 2, 3, 4]:
		if night == 3:
			g.w.day = 3
			who[0].alive = false
			g.w.public_event("execution", [who[0].id], "town")
		ids[night] = _scene(g, who[night], night, [["bakery", "tavern"], ["wharf", "mill", "graveyard"], ["chapel", "smithy"]])
	return {"hanged": who[0], "ids": ids}

func _live(root_node: Node, kind: String) -> Array:
	return root_node.find_children("*", kind, true, false).filter(func(n): return not n.is_queued_for_deletion())

func _brackets(p) -> Array:
	return _live(p.matrix_row, "Control").filter(func(n): return n is Maniac.Bracket)

func _heads(p) -> Array:
	return _live(p.matrix_row, "Label").map(func(l): return l.text).filter(func(t): return t.begins_with("Night"))

func _hanging(p) -> Button:
	return _live(p.matrix_row, "Button").filter(func(b): return b.has_meta("hanged"))[0]

func _run() -> void:
	root.size = Vector2i(1280, 800)
	var m = load("res://ui/main.tscn").instantiate()
	m.reduced_motion = true
	root.add_child(m)
	await _frames(6)
	m.title_screen.hide()

	var g = _case(m, ["maniac", "poisoner", "changeling", "revenant"])
	root.content_scale_factor = 1.25   # a Steam Deck's own scale
	var set_up: Dictionary = _nights(g)
	var hanged = set_up.hanged
	var ids: Dictionary = set_up.ids
	m._refresh_all()
	m._open_case_view()
	await _frames(4)
	var cv = m.case_view
	cv.set_panel_open("traces", true)
	await _frames(8)
	var panel = cv.panels["traces"]
	var p = cv.trace_solver
	check(p.maniac and panel.size.x == Maniac.PANEL_W, "a wider panel (%s)" % panel.size)
	check(not panel.scroll.get_v_scroll_bar().visible and Rect2(Vector2.ZERO, cv.canvas.size).encloses(panel.get_rect()), "three traces a night fit a Steam Deck without scrolling down (%s in %s)" % [panel.get_rect(), cv.canvas.size])
	check(_live(p.matrix_row, "Button").size() == 13, "every trace shows, and the hanging")
	check(_heads(p).all(func(t): return not "Maniac" in t and not "Demon" in t), "with nothing lit, no night is anyone's")

	# Light the first and third of night 1: the Maniac's, joined past the one between.
	p.toggle_trace(1, ids[1][0])
	await _frames(2)   # the old row goes at the end of the frame
	check("Demon" in _heads(p)[0], "one lit: the Demon's night (%s)" % _heads(p)[0])
	p.toggle_trace(1, ids[1][2])
	p.toggle_trace(3, ids[3][1])
	await _frames(3)
	check("Maniac" in _heads(p)[0] and _brackets(p)[0].cells.size() == 2 and _brackets(p)[1].cells.is_empty(), "two lit: the Maniac's, with a bracket (%s)" % _heads(p)[0])
	var tiles: Array = p._tiles_by_id.values()
	check(tiles.all(func(t): return t.entry.maniac_fit != "idle" and t.entry.demon_fit != "idle"), "everyone has both marks")
	check(tiles.any(func(t): return "Maniac's nights:" in t._get_tooltip(Vector2.ZERO) and "Demon's nights:" in t._get_tooltip(Vector2.ZERO)), "and a reason for each")
	check(Maniac.tile_fit({"maniac_fit": "matches", "demon_fit": "matches"}) == "both", "someone who fits both stands out")

	# The hanging.
	check(not _hanging(p).button_pressed and hanged.name in _hanging(p).text, "the hanging stands between the nights")
	_hanging(p).pressed.emit()
	await _frames(2)   # the old row goes at the end of the frame
	check(p.last_evaluation.marked_maniac == hanged.id and _hanging(p).button_pressed and "was the" in _hanging(p).text, "a click says it was the Maniac")
	p.toggle_trace(4, ids[4][0])
	p.toggle_trace(4, ids[4][1])
	await _frames(2)   # the old row goes at the end of the frame
	check(_brackets(p)[3].broken and not _brackets(p)[0].broken, "two lit after it are marked as wrong")
	check(not p.commit_btn.disabled, "it can go to the Workshop")
	var sent: Array = []
	p.commit_requested.connect(func(sel): sent.append(sel))
	p._on_commit()
	check(sent.size() == 1 and sent[0].get(TraceSolver.MARK, "") == hanged.id, "with the mark")
	p.clear_selection()
	await _frames(2)   # the old row goes at the end of the frame
	check(not _hanging(p).button_pressed and _brackets(p).all(func(b): return b.cells.is_empty()), "Clear puts everything out, the mark too")
	check(p.clear_btn.disabled, "with nothing left to clear")
	p.toggle_mark(hanged.id)
	await _frames(2)
	check(not p.clear_btn.disabled and p.commit_btn.disabled, "a mark alone can be cleared, but isn't a card")
	p.clear_btn.pressed.emit()
	await _frames(2)
	check(p.last_evaluation.marked_maniac == "" and not _hanging(p).button_pressed, "and Clear takes it off")
	# Nothing tells the player what three traces mean, or which two belong together (Michael, Dec 24).
	var tips: Array = _live(p.matrix_row, "Button").map(func(b): return b.tooltip_text)
	check(tips.all(func(t): return not "Demon, 1" in t) and tips.any(func(t): return "3 traces at this cottage." in t), "a trace's tooltip only counts them")
	check(not "three" in (p.intro_label.text + p.legend_label.text).to_lower(), "and the panel's own words don't mention three")

	# Any other script.
	g = _case(m, ["poisoner", "changeling", "revenant", "scion"])
	_nights(g)
	m._refresh_all()
	m._open_case_view()
	cv.set_panel_open("traces", true)
	await _frames(8)
	check(not p.maniac and panel.size.x == cv.TRACES_SIZE.x and _brackets(p).is_empty() and p.intro_label.text == p.INTRO, "without the Maniac, the panel is as it was (%s)" % panel.size)
	print("Maniac trace panel: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
