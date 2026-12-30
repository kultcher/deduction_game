## The Case Workshop's layout (Michael, Dec 22-23; playtest 32927): what adds things shares the title's
## row, the rest runs along the bottom, each premise has its own File button, and a refusal or a filing
## is a note over the cards that fades. The drawn buttons are clicked as the canvas hears them.
##   godot --headless --path . --script res://tools/test_workshop_layout.gd
extends SceneTree
const GameBoard = preload("res://game/game_board.gd")
const TermDefs = preload("res://ui/term_defs.gd")
var checks := 0
var fails := 0
var ed

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _marks(ed, reading: String) -> Array:
	return ed.board.nodes.keys().filter(func(id): return ed.board.nodes[id].kind == "modifier" and "e:" + ed.board.nodes[id].card == reading)

func _frames(n: int) -> void:
	for i in n:
		await process_frame

func _click(at: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = at
		ed.canvas._gui_input(e)
	ed.canvas.queue_redraw()
	await _frames(3)

func _names(row: Node) -> Array:
	return row.get_children().filter(func(c): return c is Button and c.visible).map(func(b): return b.text)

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
	# A lookout's sighting, as the player's own watch would file it.
	var subject = g.w.living()[0]
	var number: int = GameBoard.add_card(g, {"kind": "sighting", "source": "player", "subject": [subject.id], "day": 1, "phase": 3, "block": "market", "text": "You saw %s in the Market." % subject.name})
	m.case_view.visible = true
	m.case_view.refresh()
	m.case_view.open_workshop()
	await _frames(12)
	ed = m.case_view.workshop.editor

	# The first note said, where it's one that wraps: it once stayed a blank sheet over the cards (Limner, Dec 28).
	ed.say(preload("res://ui/workshop_tabs.gd").CARDS_GONE)
	await _frames(3)
	check(ed.note.visible and ed.note.size.y > 45.0 and ed.note.size.y < 100.0, "a first note that wraps is two lines tall (%s)" % ed.note.size)
	check(ed.canvas.get_global_rect().encloses(ed.note.get_global_rect()), "and sits over the cards (%s)" % ed.note.get_global_rect())
	ed.say("")

	# The rows.
	check(_names(ed.top_row) == ["Add Profile Info", "Evidence Tools ▾"], "beside the title: %s" % str(_names(ed.top_row)))
	check(_names(ed.bottom_row) == ["Clear Workshop", "Undo", "All cards", "Fit case", "Fullscreen", "?"], "along the bottom: %s" % str(_names(ed.bottom_row)))
	var pop: PopupMenu = ed.solver_menu.get_popup()
	check(range(pop.item_count).map(func(i): return pop.get_item_text(i)) == ["Circumstantial Evidence", "Trace Solver", "Whereabouts"], "Evidence Tools lists all three")
	check(range(pop.item_count).all(func(i): return pop.get_item_tooltip(i) != ""), "each with its tooltip")
	var asked := []
	ed.trace_solver_requested.connect(func(_s): asked.append("trace"))
	ed.location_solver_requested.connect(func(_q): asked.append("where"))
	pop.id_pressed.emit(ed.SolverItem.TRACE)
	pop.id_pressed.emit(ed.SolverItem.WHEREABOUTS)
	check(asked == ["trace", "where"], "and opens them (%s)" % str(asked))
	check(ed.support_label.get_parent() == ed.selection_label.get_parent(), "Selected and Ready share a row")
	for width in [0.5, 0.36]:
		m.case_view.workshop.set_fraction(width)
		await _frames(6)
		var right: float = ed.get_global_rect().end.x
		var over: Array = (ed.top_row.get_children() + ed.bottom_row.get_children()).filter(func(c): return c.visible and c.get_global_rect().end.x > right)
		check(over.is_empty(), "nothing runs off a drawer %d%% wide" % int(width * 100))
	m.case_view.workshop.set_fraction(0.5)
	await _frames(6)

	# A blank premise can't be filed, and says why.
	var pid: String = ed.board.selected
	check(ed.canvas.file_buttons.has(pid) and ed.file_state(pid).disabled and ed.canvas._get_tooltip(ed.canvas.file_buttons[pid].get_center()) == ed.FILE_NEEDS_CASE, "a blank premise's File button is greyed and says why")
	var before: int = g.board.size()
	await _click(ed.canvas.file_buttons[pid].get_center())
	check(g.board.size() == before, "clicking it files nothing")

	# File, then update, from the card.
	ed.board.nodes[pid].erase("draft")
	ed.board.nodes[pid].erase("pick")
	ed.board.nodes[pid].conclusion = {"type": "evil", "target": subject.id, "at": ed.board.view.alignment_epoch}
	var card: String = ed.add_evidence(number)
	ed._session_changed()
	ed.canvas.fit_case(true)
	await _frames(3)
	check(not ed.note.visible, "adding a card says nothing: the card shows it")
	ed._begin_link(card)
	check(ed.note.visible and "Esc" in ed.status.text and (ed._note_fade == null or not ed._note_fade.is_valid()), "while linking, the note says what to click and stays")
	# A one-line note: a wrapping label with no width yet once measured as a column of words.
	check(ed.note.size.y < 60.0, "the first note is one line tall (%.0f px)" % ed.note.size.y)
	await _frames(3)
	check(ed.note.size.y < 60.0, "and stays so (%.0f px)" % ed.note.size.y)
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	ed.canvas._gui_input(esc)
	check(not ed.note.visible and ed.canvas.linking == "", "Esc clears it")
	ed._begin_link(card)
	ed._select_card(pid)
	check(not ed.note.visible and ed.board.links.size() == 1, "a link made says nothing: the string shows it")
	ed._begin_link(card)
	ed._select_card(pid)
	await _frames(2)
	check(ed.note.visible and ed.status.text == "These cards are already linked." and ed._note_fade != null and ed._note_fade.is_valid(), "a refused link says why, then fades")
	var over_canvas: Rect2 = ed.canvas.get_global_rect()
	check(over_canvas.encloses(ed.note.get_global_rect()), "the note sits over the cards (%s in %s)" % [ed.note.get_global_rect(), over_canvas])
	ed.say("A long refusal, " + "with a good many words in it, ".repeat(12) + "wraps.")
	await _frames(3)
	check(ed.note.size.y > 60.0 and ed.note.size.y < 200.0 and ed.note.size.x < 660.0 and over_canvas.encloses(ed.note.get_global_rect()), "a long one wraps, and stays over the cards (%s)" % ed.note.get_global_rect())
	# Another card is selected: the button files the premise it's on, not the selection.
	ed.board.selected = card
	ed.canvas.fit_case(true)
	ed._session_changed()
	await _frames(3)
	await _click(ed.canvas.file_buttons[pid].get_center())
	var filed: int = int(ed.files.get(pid, 0))
	check(filed > 0 and g.board[filed - 1].conclusion.a == subject.id, "the button on the card files that case")
	check(ed.status.text.begins_with("Filed as case #%d." % filed) and ed.note.visible, "and the note says so: %s" % ed.status.text)
	check(ed.file_state(pid).label == "Update case" and ed.file_state(pid).number == filed, "it now reads Update case")
	await _click(ed.canvas.file_buttons[pid].get_center())
	check(ed.status.text.begins_with("Updated case #"), "again, it updates: %s" % ed.status.text)

	# Clear and undo.
	var nodes: Dictionary = ed.board.nodes.duplicate(true)
	var links: Array = ed.board.links.duplicate(true)
	var files: Dictionary = ed.files.duplicate(true)
	var cards: int = g.board.size()
	ed.clear_button.pressed.emit()
	await _frames(3)
	check(ed.board.nodes.size() == 1 and ed.board.nodes.values()[0].get("draft", false) and ed.board.links.is_empty() and not ed.undo_button.disabled, "Clear Workshop leaves one blank premise, without asking")
	check(g.board.size() == cards and not g.board[filed - 1].get("deleted", false) and ed.file_state(ed.board.selected).label == "File case", "the filed case stays filed, and the blank premise isn't it")
	ed.undo_button.pressed.emit()
	await _frames(3)
	check(JSON.stringify(ed.board.nodes) == JSON.stringify(nodes) and ed.board.links == links and ed.files == files and ed.undo_button.disabled, "Undo brings everything back, filings too")

	# Undo keeps what's been done since (Michael, Dec 22; Bailiff on #1280). A new case after a clear:
	ed.clear_button.pressed.emit()
	await _frames(2)
	var fresh_id: String = ed.board.selected
	var third = g.w.living()[2]
	ed.board.nodes[fresh_id].erase("draft")
	ed.board.nodes[fresh_id].conclusion = {"type": "suspicious", "target": third.id, "at": ed.board.view.alignment_epoch}
	var number2: int = GameBoard.add_card(g, {"kind": "sighting", "source": "player", "subject": [third.id], "day": 1, "phase": 3, "block": "market", "text": "You saw %s in the Market." % third.name})
	ed.g = g
	ed.refresh()
	var card2: String = ed.add_evidence(number2)
	ed._begin_link(card2)
	ed._select_card(fresh_id)
	ed._session_changed()
	ed.file_premise(fresh_id)
	var second: int = int(ed.files.get(fresh_id, 0))
	check(second > 0 and second != filed, "the new case files as its own (#%d; %s)" % [second, ed.status.text])
	ed.undo_button.pressed.emit()
	await _frames(3)
	# One case to a tab (Michael, Dec 23): the old one comes back in its own, beside the new one.
	check(ed.tabs.tabs.size() == 2 and ed.tabs.open == 1 and JSON.stringify(ed.board.nodes) == JSON.stringify(nodes) and ed.board.links == links, "a case built after a clear stays when Undo brings the old one back in its own tab")
	check(int(ed.files.get(pid, 0)) == int(files[pid]) and ed.tabs.number_of(0) == second and ed.tabs._premise(0).conclusion.target == third.id and ed.file_state(pid).label == "Update case", "and both keep their filings (%d, %d)" % [ed.tabs.number_of(0), ed.tabs.number_of(1)])
	# The same card in both: one card, and the newer copy stands.
	ed.clear_button.pressed.emit()
	ed.add_evidence(number)
	ed.board.nodes[card].answers = {}
	ed.board.nodes[card].at = [900.0, 900.0]
	ed.undo_button.pressed.emit()
	await _frames(2)
	check(ed.board.nodes[card].at == [900.0, 900.0] and ed.board.links.any(func(e): return e.from == card and e.to == pid), "a card in both cases keeps its newer place, linked as before")
	# One card removed, another added, then Undo.
	ed.remove_node(card)
	var added: String = ed.add_evidence(number2)
	ed.undo_button.pressed.emit()
	await _frames(2)
	check(ed.board.nodes.has(card) and ed.board.nodes[card].at == [900.0, 900.0] and ed.board.nodes.has(added) and ed.board.links.any(func(e): return e.from == card and e.to == pid), "a removed card goes back where it was, and one added since stays")
	# A reading has one challenge: a newer one stands, however the old one went (Codex on #1295).
	var teller = g.w.living()[0]
	var count: int = GameBoard.add_card(g, {"kind": "info", "source": teller.id, "role": "lamplighter", "day": 1, "phase": 3, "subject": [], "data": {"count": 2}, "class": "speech", "text": "%s's Lamplighter reading: 2 others were out that night." % teller.name})
	ed.refresh()
	var reading: String = ed.add_evidence(count)
	ed.board.connect_cards(reading, pid)
	check(ed.board.add_modifier(reading, "misled") == "", "the reading can be challenged")
	var old_mark: String = ed.board.selected
	ed.remove_node(old_mark)
	ed.board.add_modifier(reading, "lying")
	var new_mark: String = ed.board.selected
	ed.undo_button.pressed.emit()
	await _frames(2)
	check(new_mark != old_mark and _marks(ed, reading) == [new_mark] and ed.board.compile(pid).reading_challenges.values().map(func(c): return c.mode) == ["lying"], "a challenge made since stands: %s" % str(ed.board.compile(pid).reading_challenges))
	check(ed.board.links.filter(func(e): return e.from == reading).map(func(e): return e.to) == [new_mark], "and the reading supports the premise only through it")
	# The same after a clear, with the reading in both cases, challenged differently, then not at all.
	for mode in ["misled", ""]:
		ed.clear_button.pressed.emit()
		ed.add_evidence(count)
		if mode != "":
			ed.board.add_modifier(reading, mode)
		var mark: String = ed.board.selected if mode != "" else ""
		ed.undo_button.pressed.emit()
		await _frames(2)
		var got: Array = ed.board.compile(pid).reading_challenges.values().map(func(c): return c.mode)
		check(_marks(ed, reading) == ([mark] if mode != "" else []) and got == ([mode] if mode != "" else []) and ed.board.ancestors(pid).has(reading), "after a clear, the newer case's %s stands, and the old premise keeps the reading (%s)" % [mode if mode != "" else "unchallenged reading", got])
	# Unchallenged in the old case, challenged in the new one: both cases have the challenge (Codex on #1295).
	ed.clear_button.pressed.emit()
	ed.add_evidence(count)
	ed.board.add_modifier(reading, "lying")
	var late_mark: String = ed.board.selected
	ed.undo_button.pressed.emit()
	await _frames(2)
	check(ed.board.compile(pid).reading_challenges.values().map(func(c): return c.mode) == ["lying"] and ed.board.links.filter(func(e): return e.from == reading).map(func(e): return e.to) == [late_mark], "a reading challenged since is challenged in the old case too")
	# The old premise removed, its reading challenged, then Undo: the same.
	ed.board.remove_modifier(late_mark)
	ed.remove_node(pid)
	ed.board.add_modifier(reading, "misled")
	late_mark = ed.board.selected
	ed.undo_button.pressed.emit()
	await _frames(2)
	check(ed.board.compile(pid).reading_challenges.values().map(func(c): return c.mode) == ["misled"], "and so with a premise removed on its own")
	ed.board.remove_modifier(late_mark)
	# A challenge removed, its reading linked elsewhere, then Undo: the new string runs through it.
	ed.board.add_modifier(reading, "lying")
	var back_mark: String = ed.board.selected
	ed.remove_node(back_mark)
	ed.board.connect_cards(reading, added)
	ed.undo_button.pressed.emit()
	await _frames(2)
	check(ed.board.links.filter(func(e): return e.from == reading).map(func(e): return e.to) == [back_mark] and ed.board.links.any(func(e): return e.from == back_mark and e.to == added), "a string tied since runs through the challenge that came back")
	# A contradiction whose cards also support each other's premises: not a circle (Codex on #1295).
	var spare: String = ed.add_evidence(GameBoard.add_card(g, {"kind": "sighting", "source": "player", "subject": [third.id], "day": 1, "phase": 3, "block": "chapel", "text": "You saw %s on Chapel Hill." % third.name}))
	# Meanwhile a string tied straight from the challenged reading is nothing to do with this undo.
	ed.board.connect_cards(reading, spare)
	var alibi: int = GameBoard.add_card(g, {"kind": "alibi", "source": subject.id, "subject": [subject.id], "home": true, "day": 1, "phase": 3, "block": subject.home_block, "text": "%s says they were home on night 1." % subject.name})
	ed.refresh()
	var home: String = ed.add_evidence(alibi)
	ed.board.links = ed.board.links.filter(func(e): return e.from != card and e.to != card)
	ed.board.connect_cards(card, pid)
	ed.board.connect_cards(home, added)
	ed.board.connect_cards(added, card)
	ed.board.connect_cards(home, card)
	var tied: Array = ed.board.links.duplicate(true)
	var strife: Array = tied.filter(func(e): return e.kind == "contradicts")
	check(strife.size() == 1 and ed.board._reaches(strife[0].to, strife[0].from), "a contradiction set against a path of support (%s)" % str(tied.map(func(e): return [e.from.left(8), e.to.left(8), e.kind])))
	ed.remove_node(home)
	ed.undo_button.pressed.emit()
	await _frames(2)
	check(ed.board.links.size() == tied.size() and tied.all(func(e): return ed.board.links.has(e)), "comes back with its card, and every other string is as it was")
	ed.remove_node(home)
	# So with a person's profile card and a circumstantial card for the same people.
	var info: String = ed.board.add_profile_info(subject.id)
	var circ: String = ed.board.add_circumstantial_set(subject.id, "", [ed.board.nodes[card].card])
	ed.board.connect_cards(info, pid)
	ed.board.connect_cards(circ, pid)
	ed.clear_button.pressed.emit()
	var info2: String = ed.board.add_profile_info(subject.id)
	var circ2: String = ed.board.add_circumstantial_set(subject.id, "", [ed.board.nodes[ed.add_evidence(number)].card])
	ed.undo_button.pressed.emit()
	await _frames(2)
	check(info2 != info and circ2 != circ and not ed.board.nodes.has(info) and not ed.board.nodes.has(circ) and [info2, circ2].all(func(id): return ed.board.links.any(func(e): return e.from == id and e.to == pid)), "one profile card and one circumstantial card, the newer, linked to the old premise")
	var copy = ed.board.get_script().new(ed.board.view)
	var session = preload("res://workshop/session.gd").new()
	session.scenario = {"public_view": ed.board.view}
	var broken: String = copy.restore(ed.board.export_data(), session)
	check(broken == "", "and the canvas is still a valid one: %s" % broken)

	# Clearing an empty Workshop, which leaves the undo alone.
	ed.clear_button.pressed.emit()
	ed.clear_button.pressed.emit()
	await _frames(2)
	check(not ed.undo_button.disabled, "clearing an empty Workshop doesn't use up the undo")
	ed.undo_button.pressed.emit()
	await _frames(2)
	check(nodes.keys().all(func(id): return ed.board.nodes.has(id)) and ed.board.nodes.has(added), "which still brings everything back")
	# A card held the premise up through a challenge. That goes, a new one is made that leads back to
	# the card, and the old string would now be a circle: the card still supports the premise.
	ed.clear_button.pressed.emit()
	ed.add_evidence(count)
	ed.add_evidence(number)
	var held: String = ed.case_root
	ed.board.connect_cards(reading, held)
	ed.board.add_modifier(reading, "lying")
	ed.board.connect_cards(card, ed.board.selected)
	ed.remove_node(ed.board.selected)
	ed.board.add_modifier(reading, "misled")
	ed.board.connect_cards(ed.board.selected, card)
	ed.undo_button.pressed.emit()
	await _frames(2)
	check(ed.board.ancestors(held).has(card) and ed.board.ancestors(held).has(reading), "a card whose old string can't come back keeps the one that stood in for it")
	# A challenge with a second card under it goes; the reading is linked to that card; then Undo. Run
	# through the challenge the new string would be a circle, so it stays as it was tied (Codex on #1295).
	ed.clear_button.pressed.emit()
	ed.add_evidence(count)
	ed.add_evidence(number)
	ed.board.connect_cards(reading, ed.case_root)
	ed.board.add_modifier(reading, "lying")
	var under: String = ed.board.selected
	ed.board.connect_cards(card, under)
	ed.remove_node(under)
	ed.board.connect_cards(reading, card)
	ed.undo_button.pressed.emit()
	await _frames(2)
	check([[reading, under], [card, under], [reading, card]].all(func(p): return ed.board.links.any(func(e): return e.from == p[0] and e.to == p[1])), "a newer string that can't run through the challenge stays as it was")

	# A challenge with no strings says it does nothing (Michael, Dec 27); one string, and it doesn't.
	ed.clear_button.pressed.emit()
	ed.add_evidence(count)
	ed.board.add_modifier(reading, "lying")
	var loose: String = ed.board.selected
	var says := func(): return ed.canvas.tips.filter(func(t): return str(t.get("text", "")) == ed.canvas.LOOSE_TIP)
	ed.canvas.fit_case(true)
	ed.canvas.queue_redraw()
	await _frames(3)
	check(says.call().is_empty(), "a challenge tied to its reading says nothing of being loose")
	ed.board.unlink(reading, loose)
	ed.canvas.queue_redraw()
	await _frames(3)
	check(says.call().size() == 1 and absf(says.call()[0].rect.size.x - ed.canvas.WIDTH * ed.canvas.zoom) < 1.0, "with no strings it says so, as wide as the card (%s)" % str(says.call()))

	# The tutorial's lock.
	ed.file_lock = "Not yet."
	check(ed.file_state(pid).disabled and ed.file_state(pid).tip == "Not yet.", "a locked File button says why")
	print("Workshop layout: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
