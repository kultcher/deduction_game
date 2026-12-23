## Playtest 32927's interface fixes (Michael, Dec 22): names in their own colours in menus and the
## night's result, room under a long speech for the cards it files, a case window sized to what it
## lists, and names that can be picked when someone asks you to name one.
##   godot --headless --path . --script res://tools/test_playtest_32927_ui.gd
extends SceneTree
const C = preload("res://sim/content.gd")
const UITheme = preload("res://ui/theme.gd")
const NameColours = preload("res://ui/name_colours.gd")
const Pickers = preload("res://ui/main_pickers.gd")
const MainActions = preload("res://ui/main_actions.gd")
const GameBoard = preload("res://game/game_board.gd")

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
	for _i in range(n):
		await process_frame

func _buttons(top: Node) -> Array:
	return top.find_children("*", "Button", true, false).filter(func(b): return not b.is_queued_for_deletion())

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	check(NameColours.person_in("Agnes") == "agnes" and NameColours.person_in("Bartholomew (dead)") == "bart" and NameColours.person_in("Agnes's gift") == "" and NameColours.person_in("Agnes Row") == "", "a menu entry is a person only when it's their name")
	var night: String = NameColours.bbcode("Isolde went out. [Agnes] stayed.")
	check("[color=#%s]Isolde[/color]" % C.npc_color("isolde").to_html(false) in night and "[lb]" in night, "names are coloured in the night's result, and brackets stay text")

	var m = load("res://ui/main.tscn").instantiate()
	m.reduced_motion = true
	root.add_child(m)
	await _frames(6)
	m.title_screen.hide()
	m.seed_box.value = 7   # any deal will do: the interface is what's under test
	m._new_case()
	await _frames(8)
	var g = m.g
	if g.state == "approach":
		m._run("decline")
		m.finish_streaming()
		await _frames(4)

	# The board's People filter, through the panel every dropdown opens as.
	m._open_case_view()
	await _frames(4)
	var pm: PopupMenu = m.case_view.person_menu.get_popup()
	m.case_view.person_menu.show_popup()
	await _frames(4)
	var panel = pm.get_meta("column_popup") if pm.has_meta("column_popup") else null
	check(is_instance_valid(panel), "the People filter opens")
	if is_instance_valid(panel):
		var entries: Array = _buttons(panel)
		check(entries.size() == g.w.npcs.size() and entries.all(func(b):
			var id: String = pm.get_item_metadata(int(b.get_meta("menu_index")))
			return b.get_theme_color("font_color") == UITheme.ink_of(C.npc_color(id))), "each name in the filter has its own ink")
	preload("res://ui/column_menus.gd").close(pm)
	m.case_view.visible = false
	await _frames(3)

	# Someone asks you to name one: every living name can be picked and answers (in Michael's
	# build they were all greyed out). The request is set by hand, in game_questions.gd's shape.
	var who = null
	for n in g.w.living():
		if g.can_see(n) and n.busy_with == "" and not n.silenced and not n.at_home():
			who = n
			break
	m._run("go " + who.loc)
	m.finish_streaming()
	for q in ["suspect", "sure_good"]:
		if g.state != "talk":
			m._run("talk " + who.id)
			m.finish_streaming()
		await _frames(4)
		g.pending_request = {"kind": "question", "q": q, "answers": "person"}
		MainActions.refresh(m)
		await _frames(2)
		var ask: Button = _buttons(m.conversation_view.controls).filter(func(b): return b.text.begins_with("Name someone"))[0]
		ask.pressed.emit()
		await _frames(4)
		var living: Array = g.w.living().map(func(n): return n.name)
		var names: Array = _buttons(m.popup).filter(func(b): return b.text in living)
		check(names.size() == living.size() and names.all(func(b): return not b.disabled), "\"%s\": every living name can be picked (%d)" % [q, names.size()])
		m.popup.hide()
		await _frames(2)
	g.pending_request = {}
	MainActions.refresh(m)

	# A long speech with cards: the text ends above them. Without cards it has the whole paper.
	var view = m.conversation_view
	var card: int = GameBoard.add_card(g, {"kind": "info", "source": who.id, "role": "clerk", "day": 0, "phase": 3, "subject": [], "data": {}, "class": "speech", "text": "A reading."})
	var long: String = "One of these two statements was a lie or a misreading, and I dread to say which. ".repeat(30)
	view.consume([{"k": "speech", "speaker": who.id, "text": long}, {"k": "card", "n": card}])
	view._on_dialogue_input(_click())
	await _frames(4)
	var lowest: float = view.speech.get_global_rect().end.y
	var tag: Rect2 = view.card_tag.get_global_rect()
	check(view.card_tag.visible and view.card_room.visible and lowest <= tag.position.y + 1.0, "a long speech stops above the cards it files (%d, cards at %d)" % [int(lowest), int(tag.position.y)])
	view.consume([{"k": "speech", "speaker": who.id, "text": long}])
	view._on_dialogue_input(_click())
	await _frames(4)
	check(not view.card_room.visible and view.speech.get_global_rect().end.y > lowest + 40.0, "with no cards the speech has the whole paper")

	# The case window: compact with nothing filed, note and all, and never the screen's height.
	Pickers.card(m, "Present a case…", func(c): return c["kind"] == "deduction", func(_n, _x): pass, false, false, MainActions.NO_CASES_NOTE, true)
	await _frames(6)
	var empty_h: int = m.popup.size.y
	check(empty_h > 150 and empty_h < 420, "with no case filed the window is compact (%d)" % empty_h)
	m.popup.hide()
	await _frames(2)
	Pickers.card(m, "Any card", func(_c): return true, func(_n, _x): pass, false, false, MainActions.NO_CASES_NOTE, true)
	await _frames(6)
	check(m.popup.size.y <= 560, "with many cards it still stops growing (%d)" % m.popup.size.y)
	m.popup.hide()
	print("Playtest 32927 UI: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _click() -> InputEventMouseButton:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	return ev
