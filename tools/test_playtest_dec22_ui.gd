## Three fixes from playtests 84166 and 38229 (Michael, Dec 22): the "ward" filter shows scorched sigils
## too, a Revenant's curse stands out in the log, and the Trace Solver opens tall enough for its buttons.
##   godot --headless --path . --script res://tools/test_playtest_dec22_ui.gd
extends SceneTree
const GameBoard = preload("res://game/game_board.gd")
const LogText = preload("res://ui/log_text.gd")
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

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	var m = load("res://ui/main.tscn").instantiate()
	root.add_child(m)
	await _frames(3)
	m.title_screen.hide()
	m.show_script_at_start = false
	m._new_case()
	m.roles_win.hide()
	var g = m.g
	if g.state == "approach":
		m._run("decline")
		m.finish_streaming()
	var L: Array = g.w.living()
	# A ward's two outcomes, as GameDayNight files them: one held against nobody, one scorched.
	var ward: int = GameBoard.add_card(g, {"kind": "ward", "source": "evidence", "subject": [L[0].id], "target": L[0].id, "loc": "home_" + L[0].id, "block": L[0].home_block, "day": 1, "phase": 3, "text": "Your ward went untouched."})
	var sigil: int = GameBoard.add_card(g, {"kind": "scorched_sigil", "source": "evidence", "subject": [L[1].id], "target": L[1].id, "loc": "home_" + L[1].id, "block": L[1].home_block, "day": 1, "phase": 3, "text": "Your sigil is scorched."})
	m.case_view.visible = true
	m.case_view.refresh()
	await _frames(8)
	var cv = m.case_view
	for v in ["places", "all"]:
		cv.state.set_view(v)
		cv._fill_kinds()
		var pop: PopupMenu = cv.kind_menu.get_popup()
		var offered: Array = range(pop.item_count).map(func(i): return pop.get_item_metadata(i))
		check("ward" in offered and not "scorched_sigil" in offered, "the %s view offers one ward filter: %s" % [v, offered])
		cv.state.toggle(cv.state.kinds, "ward")
		check(cv.state.apply(g).map(func(c): return c.n) == [ward, sigil], "and it shows both kinds (%s)" % str(cv.state.apply(g).map(func(c): return c.kind)))
		cv.state.clear()
	check(preload("res://game/card_model.gd").view_of(g.board[sigil - 1]) == "places", "a scorched sigil still lives in the places view")

	# The log.
	var log_text = LogText.new()
	var label := RichTextLabel.new()
	root.add_child(label)
	var curse: String = "As %s swings, a cold wind moans through Vesper's Cross. A Revenant's curse has taken one of those who voted to hang them: someone among you has turned.  [case board: #123]" % L[2].name
	log_text.append_to(label, "The meeting closes. %s is hanged at dusk.\n%s\nYou get the measure of %s." % [L[2].name, curse, L[3].name])
	var said: PackedStringArray = label.get_parsed_text().split("\n")
	var at: int = -1
	for i in said.size():
		if "cold wind" in said[i]:
			at = i
	check(at == 2 and said[1] == "" and said[3] == "" and said[4].begins_with("You get the measure"), "the curse has an empty line on either side: %s" % str(said))
	# The words the game really says.
	check(LogText.CURSE_LINE in FileAccess.get_file_as_string("res://game/game_meeting.gd"), "and it's the game's own line that's picked out")

	# The Trace Solver, with a night's traces found.
	L[4].alive = false
	g.w.public_event("demon_death", [L[4].id], "town")
	GameBoard.add_card(g, {"kind": "death", "source": "player", "subject": [L[4].id], "day": 1, "phase": 3, "night": 1, "block": L[4].home_block, "text": "Death"})
	for slot in 2:
		GameBoard.add_card(g, {"kind": "trace", "source": "evidence", "day": 1, "phase": 2, "crime_night": 1, "victim": L[4].id, "scene": "scene_" + L[4].id, "scene_block": L[4].home_block,
			"trace_family": "locations", "trace_subtype": "token", "trace_slot": slot, "scene_trace_count": 2, "locs": [["bakery", "tavern"], ["chapel", "wharf"]][slot], "item_label": "a grease-darkened brass farthing", "text": "Trace %d." % slot})
	cv.refresh()
	var panel = cv.panels["traces"]
	cv.set_panel_open("traces", true)
	await _frames(12)
	var button: Rect2 = cv.trace_solver.commit_btn.get_global_rect()
	check(cv.trace_solver.matrix_row.get_child_count() > 0, "a night's traces are laid out")
	check(panel.scroll.get_global_rect().grow(1.0).encloses(button), "its buttons show without scrolling (%s in %s)" % [button, panel.scroll.get_global_rect()])
	check(cv.canvas.get_global_rect().grow(1.0).encloses(panel.get_global_rect()), "and it stays inside the board")
	panel.resize_to(Vector2(500, 400))
	cv.set_panel_open("traces", false)
	cv.set_panel_open("traces", true)
	await _frames(12)
	check(panel.size == Vector2(500, 400), "a size the player chose is kept (%s)" % panel.size)
	print("Playtest Dec 22 UI: %d checks, %d failures" % [checks, fails])
	m.queue_free()
	label.queue_free()
	await _frames(2)
	quit(1 if fails else 0)
