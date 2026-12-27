## Nominations that fold up on the case board, worked by hand on the real screen (Michael, Dec 26): the strip on the card,
## the slip on someone else's row, the button for all of them, a card picked elsewhere, and "Fit day" sizing its rows.
## The layout behind it is checked in test_board.gd.
##   godot --headless --path . --script res://tools/test_board_nominations.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const GameBoard = preload("res://game/game_board.gd")
const GameMeeting = preload("res://game/game_meeting.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _frames(k: int = 4) -> void:
	for i in k:
		await process_frame

func _click(bv, at: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = at
		bv._gui_input(e)
	await _frames()

func _shown(bv, n: int) -> bool:
	return bv.lay["items"].any(func(it): return it["card"] == n and it["mark"] != "slip")

## Bring a row to the top of the board, so what's on it is drawn and can be clicked.
func _to_row(bv, id: String) -> void:
	bv.pan.y = bv.row_y[id]
	bv.queue_redraw()
	await _frames()

func _run() -> void:
	var scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	root.add_child(scene)
	scene._new_case()
	scene.roles_win.hide()
	await process_frame
	# Setup only: a day 2 meeting with someone the player can nominate.
	var found: Dictionary = FixtureSeeds.search_deal(func(d):
		if d.state == "approach":
			d.command("decline")
		d.w.day = 2
		d.w.phase = C.EVENING
		d.stream_meeting = false
		GameMeeting._start_meeting(d)
		var can: Array = d.w.living().filter(func(n): return d.w.can_nominate("player", n.id) == "")
		return {"on": can[0]} if d.state == "meeting" and can.size() > 1 else {}, 7, 1, 40)
	check(not found.is_empty(), "(fixture) a meeting with someone to nominate")
	if found.is_empty():
		quit(1)
		return
	var g = found.g
	var t = found.on
	var other = g.w.living().filter(func(n): return n != t)[0]
	g.command("nominate %s raw" % t.name.to_lower())
	# Hand-made cards, so the check doesn't rest on what this deal's town happens to say: one on the nominee, one on someone else.
	var on_t: int = GameBoard.add_card(g, {"kind": "opinion", "subject": [t.id], "source": other.id, "stance": "against", "text": "Said of the nominee."})
	var on_other: int = GameBoard.add_card(g, {"kind": "accusation", "subject": [other.id], "source": t.id, "text": "Said of someone else."})
	# A long stack, with the card about someone else at the foot of it.
	for i in 12:
		GameBoard.add_card(g, {"kind": "opinion", "subject": [t.id], "source": other.id, "stance": "against", "text": "Said of the nominee, again (%d)." % i})
	var low: int = GameBoard.add_card(g, {"kind": "accusation", "subject": [other.id], "source": t.id, "text": "Said of someone else, last."})
	g.command("hear")
	g.command("vote no")
	var nom: int = int(g.board.filter(func(c): return c.kind == "nomination").back()["n"])

	scene.g = g
	var cv = scene.case_view
	cv.set_game(g)
	scene._open_case_view()
	cv.state.set_view("statements")
	await _frames()
	var bv = cv.board
	bv.fit_day(2)
	await _to_row(bv, t.id)
	check(not _shown(bv, on_t) and _shown(bv, nom), "a nomination starts closed")
	check(cv.fold_btn.visible and cv.fold_btn.text == "Open nominations", "with a button for all of them")
	var strip: Array = bv._fold_hits.filter(func(f): return f["n"] == nom)
	check(strip.size() == 1, "and a strip on its card")
	if strip.size() == 1:
		await _click(bv, strip[0]["rect"].get_center())
	check(_shown(bv, on_t) and _shown(bv, on_other) and cv.fold_btn.text == "Close nominations", "a click on it shows what was filed inside")
	var drawn: Array = bv._items.filter(func(x): return x["n"] == on_t)
	check(drawn.size() == 1 and bv._get_drag_data(drawn[0]["rect"].get_center()) == {"cards": [on_t]}, "a card inside can be dragged to the Workshop")
	cv.state.set_view("places")
	cv.state.set_view("statements")
	await _frames()
	check(_shown(bv, on_t), "it's left open when you come back")
	cv.fold_btn.pressed.emit()
	await _frames()
	check(not _shown(bv, on_t), "the button closes it again")

	# The slip on the other person's row leads there.
	bv.fit_day(2)
	await _to_row(bv, other.id)
	var slip: Array = bv._slip_hits.filter(func(s): return s["it"]["row"] == other.id)
	check(slip.size() == 1 and "Said of someone else." in bv._get_tooltip(slip[0]["rect"].get_center()), "the other person's row has a slip that says what it holds")
	if slip.size() == 1:
		await _click(bv, slip[0]["rect"].get_center())
	check(_shown(bv, on_other) and cv.state.selected_card == on_other and bv._items.any(func(x): return x["n"] == on_other and bv._visible_rect().encloses(x["rect"])), "a click on it opens the nomination with that card in view")

	cv.state.select_card(low)
	bv.fit_selection()
	await _frames()
	var seen: Array = bv._items.filter(func(x): return x["n"] == low)
	check(seen.size() == 1 and bv._visible_rect().encloses(seen[0]["rect"]), "a card at the foot of a long stack is brought into view (Codex on #1530)")

	# Picked from a list, a profile or the log.
	cv.state.open_nominations.clear()
	cv.state.select_card(0)
	bv.rebuild()
	cv.state.select_card(on_t)
	await _frames()
	check(_shown(bv, on_t), "a card picked elsewhere opens the nomination it's in")

	# Rows sized to the days in view.
	cv.state.select_card(0)
	cv.fold_btn.pressed.emit() if cv.fold_btn.text == "Open nominations" else null
	bv.fit_all()
	bv.fit_day(1)
	check(bv.row_h[t.id] < bv._stack_h("%s|2:4" % t.id, 99), "Fit day sizes a row to that day's cards, not to the busy day after")
	bv.fit_day(2)
	check(bv.row_h[t.id] >= bv._stack_h("%s|2:4" % t.id, 99), "and to the busy day once it's in view")
	print("Board nominations: %d checks, %d failures" % [checks, fails])
	scene.queue_free()
	await process_frame
	quit(1 if fails else 0)
