## The Workshop's tabs (ui/workshop_tabs.gd; Michael, Dec 23): one case to a tab, switching, copying, closing and
## opening filed cases again. Splitting an old canvas is workshop/canvas_tabs.gd's own suite.
## On playtest 84166's Day 4 board.
##   godot --headless --path . --script res://tools/test_workshop_tabs.gd
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Editor = preload("res://ui/live_case_workshop.gd")
const Fields = preload("res://ui/live_workshop_fields.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Tabs = preload("res://ui/workshop_tabs.gd")
var checks := 0
var fails := 0
var ed
var g

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day4.town")).g
	ed = Editor.new()
	ed.g = g
	root.add_child(ed)
	await _frames(3)
	ed.juror_timer.wait_time = 1000.0   # no grading while this runs
	var tabs = ed.tabs
	var sightings: Array = Live.view(g).cards.filter(func(c): return c.kind == "sighting" and int(c.night) >= 1)
	check(sightings.size() >= 2 and tabs.tabs.size() == 1 and _words() == [Tabs.NEW_CASE], "it opens on one blank case")
	var before: Array = tabs.filed_numbers()   # what the player had filed by Day 4

	# A case, and another beside it.
	var first: String = _add(sightings[0])
	Fields.prefill_premise(ed, "nisha", "evil")
	ed.board.connect_cards(first, ed.case_root)
	ed._session_changed()
	# As _run_test_juror leaves it, without the seconds of grading: how a badge is worked out is test_badge_text's.
	ed.canvas.badges = {ed.case_root: {"category": "weak", "ready": true, "text": ""}}
	ed.tabs.tabs[0]["graded"] = ed.tabs.graded_on()
	ed.tabs.refresh()
	var badge: Dictionary = ed.canvas.badges[ed.case_root]
	check(_words() == ["Nisha is evil"] and _faces()[0].info.strength == badge.category and _faces()[0].info.who == "nisha", "the tab shows who, what and how strong (%s)" % [_faces()[0].info])
	ed.canvas.zoom = 0.77
	tabs.plus.pressed.emit()
	check(tabs.open == 1 and _words() == ["Nisha is evil", Tabs.NEW_CASE] and ed.board.nodes.size() == 1, "\"+\" starts a blank case in its own tab (%s)" % [_words()])
	Fields.add_premise(ed)
	check(tabs.tabs.size() == 2, "a blank case is used before another tab is added")
	var second: String = _add(sightings[1])
	Fields.prefill_premise(ed, "jory", "good")
	check(tabs.tabs.size() == 2 and tabs.open == 1 and _words()[1] == "Jory is good", "filled in where it is")
	var here: int = _number(sightings[1])
	var there: int = _number(sightings[0])
	check(ed.board_numbers() == [here] and ed.other_numbers() == [there], "the board can mark this case's cards, and another tab's (%s, %s)" % [ed.board_numbers(), ed.other_numbers()])

	# Switching keeps each as it was.
	await _click(0)
	check(tabs.open == 0 and ed.board.nodes.has(first) and not ed.board.nodes.has(second) and ed.board.links.size() == 1 and is_equal_approx(ed.canvas.zoom, 0.77), "a click opens the other tab as it was left")
	check(ed.canvas.badges.get(ed.case_root, {}) == badge and ed.juror_timer.is_stopped(), "with its strength kept, not worked out again")
	ed.canvas.badges[ed.case_root]["clashing"] = [first]
	tabs.show_tab(1)
	tabs.show_tab(0)
	check(ed.canvas.clashing.has(first), "and the red outline on a card that clashes")
	Fields.prefill_premise(ed, "jory", "good")
	check(tabs.open == 1 and tabs.tabs.size() == 2, "starting a case that's already in a tab opens that tab")
	ed.remove_node(second)
	tabs.show_tab(0)
	check(ed.undo_button.disabled, "Undo is each tab's own")
	tabs.show_tab(1)
	ed.undo_button.pressed.emit()
	check(ed.board.nodes.has(second), "and still there on coming back")
	ed.clear_workshop()
	check(tabs.tabs.size() == 2 and tabs.tabs[0].canvas.nodes.has(first) and ed.board.nodes.size() == 1, "clearing clears the open tab alone")
	ed.undo_button.pressed.emit()

	# Filing, copying, and closing.
	tabs.show_tab(0)
	ed.file_premise(ed.case_root)
	var number: int = tabs.number_of(0)
	check(number > 0 and tabs.open == 0 and _faces()[0].info.number == number and not tabs.filed_button.disabled, "a filed case stays open, with its number on the tab (#%d; %s)" % [number, ed.status.text])
	tabs.duplicate_tab(0)
	check(tabs.open == 1 and _words() == ["Nisha is evil", "Nisha is evil", "Jory is good"] and tabs.number_of(1) == 0 and ed.board.links.size() == 1, "a copy opens beside it, not filed")
	tabs.close_tab(1)
	check(tabs.tabs.size() == 3 and tabs.ask.visible and tabs.ask.dialog_text == Tabs.CLOSE_UNFILED, "closing a case that isn't filed asks first")
	tabs.ask.hide()
	check(tabs.tabs.size() == 3, "and keeps it on a no")
	tabs.close_tab(1)
	tabs.ask.hide()
	tabs.ask.confirmed.emit()
	check(tabs.tabs.size() == 2 and _words() == ["Nisha is evil", "Jory is good"], "and closes it on a yes")
	tabs.show_tab(0)
	ed.board.nodes[first].at = [500.0, 500.0]
	ed._store()
	tabs.close_tab(0)
	check(tabs.tabs.size() == 1 and not tabs.ask.visible and _words() == ["Jory is good"], "a filed case closes without asking")
	tabs._open_filed_menu()
	check(tabs.filed_menu.item_count == before.size() + 1 and tabs.filed_menu.get_item_text(0) == "#%d  Nisha is evil" % number, "Filed cases lists it")
	tabs.filed_menu.hide()
	tabs.open_filed(number)
	check(tabs.open == 1 and tabs.number_of(1) == number and ed.board.links.size() == 1 and ed.file_state(ed.case_root).label == "Update case", "and opens it again as it was filed")
	tabs.show_tab(0)
	tabs.open_filed(number)
	check(tabs.open == 1 and tabs.tabs.size() == 2, "or its tab, when it has one")

	# Changed since it was filed.
	var third: String = _add(sightings[1])
	ed.board.connect_cards(third, ed.case_root)
	ed._session_changed()
	tabs.close_tab(1)
	check(tabs.ask.visible and tabs.ask.dialog_text == Tabs.CLOSE_CHANGED, "closing one with changes that aren't filed asks first")
	tabs.ask.hide()
	ed.file_premise(ed.case_root)
	var later: int = tabs.number_of(1)
	check(later != number and tabs.filed_numbers() == [later] + before and tabs.filed_canvases.keys() == [str(later)], "updating it leaves only the newer filing on the list")

	# With no canvas kept, it's put back together from the filed case.
	tabs.close_tab(1)
	tabs.filed_canvases = {}
	tabs.open_filed(later)
	var again: Dictionary = ed.board.compile(ed.case_root)
	check(again.cards.size() == 2 and again.conclusion == g.board[later - 1].workshop_case.conclusion, "a case whose canvas wasn't kept is rebuilt")
	check(tabs._would_lose(tabs.open) == "", "and closes without asking, though it's laid out afresh")

	# The draft holds it all.
	tabs.show_tab(0)
	var draft: Dictionary = g.workshop_draft
	check(draft.tabs.size() == 2 and draft.open == 0, "the draft keeps every tab")
	ed.case_world = null
	ed.refresh()
	check(tabs.tabs.size() == 2 and _words() == ["Jory is good", "Nisha is evil"] and tabs.number_of(1) == later, "and they come back from it (%s)" % [_words()])

	# Two cases built alike, with a different card in each: closing one leaves the other's cards marked.
	tabs.add_tab()
	_add(sightings[0])
	ed._session_changed()
	tabs.add_tab()
	_add(sightings[1])
	ed._session_changed()
	tabs.show_tab(2)
	var was: Array = [ed.board.version, ed.board_numbers()]
	tabs._close(2)
	check(ed.board.version == was[0] and was[1] == [there] and ed.board_numbers() == [here], "the board marks the cards of the case that takes a closed one's place (%s)" % [ed.board_numbers()])
	tabs._close(2)

	# The last one leaves a blank case behind it.
	tabs._close(1)
	tabs._close(0)
	check(tabs.tabs.size() == 1 and _words() == [Tabs.NEW_CASE], "closing the last tab leaves a blank one")
	tabs.close_tab(0)
	check(not tabs.ask.visible, "which closes without asking")
	tabs.open_filed(later)
	check(tabs.tabs.size() == 1 and tabs.number_of(0) == later, "and gives way to a filed case")

	# "Holds a Burden" is a "secret_mod" premise underneath: its tab and its filed case use the menu's name (Bailiff on #1382).
	tabs.add_tab()
	Fields.set_premise_field(ed, ed.case_root, "person", "nisha")
	Fields.set_premise_field(ed, ed.case_root, "type", "holds")
	ed.board.connect_cards(_add(sightings[0]), ed.case_root)
	ed._session_changed()
	check(_words()[-1] == "Nisha holds a Burden", "a burden case's tab reads \"%s\"" % _words()[-1])
	check(tabs.find_claim("nisha", "holds", "") == tabs.open and tabs.find_claim("nisha", "secret_mod", "") == -1, "and is found by that name")
	ed.file_premise(ed.case_root)
	var burden: int = tabs.number_of(tabs.open)
	tabs._open_filed_menu()
	var listed: Array = range(tabs.filed_menu.item_count).map(func(i): return tabs.filed_menu.get_item_text(i))
	check(burden > 0 and listed.any(func(t): return t.begins_with("#%d  Nisha holds a Burden" % burden)), "so does Filed cases (%s; %s)" % [listed, g.last_error])
	tabs.filed_menu.hide()
	tabs.close_tab(tabs.open)
	check(not tabs.ask.visible, "and filed, it closes without asking")
	tabs.open_filed(burden)
	check(ed.board.menu_type(ed.board.nodes[ed.case_root].conclusion) == "holds", "and opens again as it was")
	ed.queue_free()
	await process_frame
	print("Workshop tabs: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _frames(n: int) -> void:
	for i in n:
		await process_frame

func _faces() -> Array:
	return ed.tabs.get_children().filter(func(c): return c is Tabs.Tab)

func _words() -> Array:
	return _faces().map(func(f): return f.info.text)

func _click(i: int) -> void:
	await _frames(2)
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = Vector2(20, 20)
	_faces()[i]._gui_input(press)
	await _frames(1)

func _number(card: Dictionary) -> int:
	for c in g.board:
		if Live.Evidence.normalize_card(c).id == card.id:
			return int(c.n)
	return 0

func _add(card: Dictionary) -> String:
	ed.add_evidence(_number(card))
	return "e:" + card.id
