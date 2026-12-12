## Finding your way on the Workshop canvas (Michael, Nov 19): an added card is centred and
## glows until moved; cards off-screen get one marker per direction; a right-click on empty
## canvas adds a person's readings, given by them or naming them.
##   godot --headless --path . --script res://tools/test_workshop_nav.gd
extends SceneTree
const CardLayout = preload("res://ui/workshop_card_layout.gd")
const LiveWorkshopFields = preload("res://ui/live_workshop_fields.gd")
const MainPickers = preload("res://ui/main_pickers.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene = load("res://ui/main.tscn").instantiate()
	root.add_child(scene)
	scene.show_script_at_start = false
	scene.seed_box.value = 692
	scene.size_opt.select(1)
	scene._new_case()
	scene.roles_win.hide()
	var g = scene.g
	# Play on until a reading that names someone reaches the board.
	var reading: Dictionary = {}
	for i in range(80):
		for c in g.board:
			if c.get("kind", "") == "info" and not c.get("subject", []).is_empty() and c.get("workshop_usable", true):
				reading = c
				break
		if not reading.is_empty():
			break
		match g.state:
			"approach": scene._run("decline")
			"talk": scene._run("bye")
			"meeting", "nomination": scene._run("done" if g.town_quiet else "wait")
			"night": scene._run("sleep")
			_: scene._run("wait")
		scene.finish_streaming()
		scene.meeting_view.stage.clear()
		if scene.conversation_finished:
			scene._leave_finished_conversation()
			scene.finish_streaming()
			scene.meeting_view.stage.clear()
	check(not reading.is_empty(), "a reading reaches the board (day %d, state %s, %d cards)" % [g.w.day, g.state, g.board.size()])
	if reading.is_empty():
		_done(scene)
		return
	scene.case_view.open_workshop()
	await process_frame
	await process_frame
	var ed = scene.case_view.workshop.editor
	var canvas = ed.canvas
	# The tools column floats over the canvas (Dec 7): it reserves no layout width,
	# the canvas spans the page, and clicks pass through except on the buttons.
	check(ed.tools != null and ed.tools.get_parent() == ed, "the tools column floats over the editor, not beside the canvas")
	check(ed.tools.mouse_filter == Control.MOUSE_FILTER_IGNORE, "the tools column itself is click-through")
	var tools_buttons: Array = ed.tools.get_children().filter(func(c): return c is Button)
	check(not tools_buttons.is_empty() and tools_buttons.all(func(b): return b.mouse_filter == Control.MOUSE_FILTER_STOP), "its buttons still take clicks (%d)" % tools_buttons.size())
	check(absf(canvas.size.x - (ed.size.x - 32.0)) < 2.0, "the canvas spans the page (%s of %s)" % [str(canvas.size.x), str(ed.size.x)])
	check(absf(canvas.overlay_width - (8.0 + ed.tools.size.x)) < 2.0, "the canvas knows where the floating column ends (%.1f)" % canvas.overlay_width)
	# The fresh-case first open fits the premise at up to 1.25x (Dec 7): readable,
	# not the old ~0.73 fit on the half-width sheet — and centred clear of the
	# floating tools column, not parked underneath it.
	var fit: float = minf((canvas.size.x - canvas.overlay_width - 100.0) / 300.0, (canvas.size.y - 60.0) / 236.0)
	check(absf(canvas.zoom - clampf(minf(fit, 1.25), 0.35, 1.5)) < 0.01, "the first open zooms to %.2f (fit %.2f)" % [canvas.zoom, fit])
	var premise_at: Vector2 = canvas._screen(canvas.world_rect(ed.board.selected)).get_center()
	var visible_centre := Vector2((canvas.size.x + canvas.overlay_width) / 2.0, canvas.size.y / 2.0)
	check(premise_at.distance_to(visible_centre) < 2.0, "and the premise is centred clear of the tools column (%s vs %s)" % [str(premise_at), str(visible_centre)])
	var reader: String = str(reading.source)
	var named: String = str(reading.subject[0])
	check(int(reading.n) in ed.readings_for(reader, true), "FROM the reader includes their reading")
	check(int(reading.n) in ed.readings_for(named, false), "ABOUT a person it names includes it")
	check(not (int(reading.n) in ed.readings_for(named, true)) or named == reader, "FROM someone it only names doesn't")
	var rid: String = ed.Live.Evidence.normalize_card(reading).id
	var rcs: Array = ed.board.view.cards.filter(func(c): return c.id == rid)
	if not rcs.is_empty() and str(reading.get("role", "")) != "medium" and not rcs[0].get("unweighable", false):
		check(rcs[0].get("support_note", "x") == "", "a weighable reading carries no note (%s)" % rcs[0].get("support_note", ""))

	# Adding a card centres it and marks it fresh.
	canvas.pan = Vector2(-5000, -5000)
	var id: String = ed.add_evidence(int(reading.n))
	check(id != "" and canvas.fresh.has(id), "the added card glows")
	var at: Vector2 = canvas._screen(canvas.world_rect(id)).get_center()
	# Centred clear of the tools column, not under it (Michael, Dec 12).
	check(at.distance_to(canvas.view_centre()) < 2.0, "and the view centres on it, clear of the tools (%s vs %s)" % [str(at), str(canvas.view_centre())])
	var card_rect: Rect2 = canvas._screen(canvas.world_rect(id))
	check(canvas.overlay_width <= 0.0 or card_rect.position.x >= canvas.overlay_width, "the centred card isn't under the tools column (left %.0f, column %.0f)" % [card_rect.position.x, canvas.overlay_width])
	canvas.pan = Vector2(-5000, -5000)
	canvas.fit_case(true)
	var all_left: float = INF
	for cid in canvas.model.nodes:
		if not canvas.model.nodes[cid].has("merged"):
			all_left = minf(all_left, canvas._screen(canvas.world_rect(cid)).position.x)
	check(canvas.overlay_width <= 0.0 or all_left >= canvas.overlay_width - 1.0, "All cards leaves every card clear of the tools column (left %.0f, column %.0f)" % [all_left, canvas.overlay_width])
	# Moving it ends the glow.
	canvas.drag = id
	var mv = InputEventMouseMotion.new()
	mv.position = canvas.last_mouse + Vector2(30, 0)
	canvas._gui_input(mv)
	canvas.drag = ""
	check(not canvas.fresh.has(id), "moving the card ends its glow")

	# Off-screen cards: one marker per direction, with the cards it covers.
	canvas.pan = canvas.view_centre() - canvas.world_rect(id).get_center() * canvas.zoom + Vector2(canvas.size.x * 3.0, 0)
	canvas.queue_redraw()
	await process_frame
	await process_frame
	check(canvas.edge_marks.size() == 1 and id in canvas.edge_marks[0].ids, "cards all off to one side get one marker between them (%d)" % canvas.edge_marks.size())
	if canvas.edge_marks.size() == 1:
		var click = InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = true
		click.position = canvas.edge_marks[0].rect.get_center()
		canvas._gui_input(click)
		check(Rect2(Vector2.ZERO, canvas.size).intersects(canvas._screen(canvas.world_rect(id))), "clicking the marker brings those cards back into view")

	# The right-click menu on empty canvas.
	ed._background_menu(Vector2.ZERO)
	check(ed.bg_from.item_count == g.w.npcs.size() and ed.bg_about.item_count == g.w.npcs.size(), "both submenus list everyone")
	var ri: int = ed._bg_people.find(named)
	var before: int = ed.board.nodes.size()
	var want: Array = ed.readings_for(named, false)
	ed._bg_add(ri, false)
	var have: int = want.filter(func(n): return ed.board.nodes.has("e:" + ed.Live.Evidence.normalize_card(g.board[n - 1]).id)).size()
	check(have == want.size() and ed.board.nodes.size() >= before, "\"Add all readings about\" puts each of them on the canvas (%d of %d)" % [have, want.size()])
	ed.bg_menu.hide()
	# A person's voting and nomination record (Michael, Dec 7): a vote card counts when they
	# voted for, voted against, or nominated.
	var ppl: Array = g.w.living()
	var GB = preload("res://game/game_board.gd")
	GB._facts(g, [{"kind": "nomination", "subject": [ppl[0].id, ppl[2].id, ppl[1].id, ppl[3].id], "source": "player", "day": g.w.day, "phase": 3,
		"nominee": ppl[0].id, "nominator": ppl[2].id, "yes": [ppl[1].id], "no": [ppl[3].id], "player_vote": "no",
		"vote_outcome": "fails", "count": 1, "threshold": 4, "text": "Day %d vote on %s." % [g.w.day, ppl[0].name]}])
	var vote_n: int = int(g.board.back().n)
	check(vote_n in ed.votes_for(ppl[1].id) and vote_n in ed.votes_for(ppl[3].id) and vote_n in ed.votes_for(ppl[2].id),
		"a vote is on the record of those for, those against, and the nominator")
	check(not (vote_n in ed.votes_for(ppl[0].id)), "but not the nominee's own")
	ed._background_menu(Vector2.ZERO)
	check(ed.bg_votes.item_count == g.w.npcs.size() and ed.bg_menu.get_item_text(2) == ed.BG_VOTES_LABEL, "the menu offers everyone's record")
	ed._bg_add_votes(ed._bg_people.find(ppl[3].id))
	check(ed.board.nodes.has("e:" + ed.Live.Evidence.normalize_card(g.board[vote_n - 1]).id), "adding a record puts its votes on the canvas")
	ed.bg_menu.hide()
	# Several cards dropped at once come into view together (Codex, #323).
	var several: Array = g.board.filter(func(c): return ed._usable(int(c.n))).map(func(c): return int(c.n)).slice(0, 4)
	canvas.pan = Vector2(-9000, -9000)
	scene.case_view.workshop._drop_cards(several)
	var in_view: int = 0
	for nb in several:
		var nid: String = "e:" + ed.Live.Evidence.normalize_card(g.board[nb - 1]).id
		if ed.board.nodes.has(nid) and Rect2(Vector2.ZERO, canvas.size).intersects(canvas._screen(canvas.world_rect(nid))):
			in_view += 1
	check(several.size() >= 2 and in_view == several.size(), "a drop of several cards brings them all into view (%d of %d)" % [in_view, several.size()])
	# A card that leaves the board stays on the canvas, marked unweighable in plain words (Michael, Nov 19).
	var gone_n: int = int(reading.n)
	g.board[gone_n - 1].deleted = true
	ed.refresh()
	var gone: Dictionary = canvas._evidence_card(id) if ed.board.nodes.has(id) else {}
	check(gone.get("off_board", false) and CardLayout.unsupported(canvas, gone), "a card no longer on the board is marked unsupported")
	check(gone.get("support_note", "") == "This card has changed or is no longer on your board.", "and its note says so plainly (%s)" % gone.get("support_note", ""))
	g.board[gone_n - 1].deleted = false
	await _nomination_prefill(scene)
	_done(scene)

## From the nomination menu, "File a case against X in the Workshop" starts the case as
## "X is evil" (Michael, Nov 19); doing it again doesn't add a second one.
func _nomination_prefill(scene) -> void:
	var g = scene.g
	var who = g.w.living()[1]
	if not g.on_deck_case(who.id).is_empty():
		check(false, "%s has no case on deck (the menu offers filing one)" % who.name)
		return
	MainPickers.nomination_menu(scene, scene.actions, who.id)
	var file_btn: Button = _find_button(scene.popup, "File a case against %s in the Workshop" % who.name)
	check(file_btn != null, "the nomination menu offers filing a case against %s" % who.name)
	if file_btn == null:
		return
	file_btn.pressed.emit()
	await process_frame
	var ed = scene.case_view.workshop.editor
	var node: Dictionary = ed.board.nodes.get(ed.board.selected, {})
	check(node.get("kind", "") == "premise" and not node.get("draft", false) and node.conclusion.get("type", "") == "evil" and node.conclusion.get("target", "") == who.id, "the Workshop opens on \"%s is evil\"" % who.name)
	var count: int = ed.board.nodes.values().filter(func(n): return n.kind == "premise" and n.get("conclusion", {}).get("target", "") == who.id and n.get("conclusion", {}).get("type", "") == "evil").size()
	LiveWorkshopFields.prefill_premise(ed, who.id, "evil")
	var again: int = ed.board.nodes.values().filter(func(n): return n.kind == "premise" and n.get("conclusion", {}).get("target", "") == who.id and n.get("conclusion", {}).get("type", "") == "evil").size()
	check(count == 1 and again == 1, "opening it again selects that premise, not a second one (%d, %d)" % [count, again])
	# A premise about another alignment epoch (before a curse) isn't reused (Codex, #370).
	var mine: String = ed.board.selected
	ed.board.nodes[mine].conclusion.at = "Original alignment" if str(ed.board.view.alignment_epoch) != "Original alignment" else "Current alignment"
	var fresh: String = LiveWorkshopFields.prefill_premise(ed, who.id, "evil")
	check(fresh != mine and str(ed.board.nodes[fresh].conclusion.get("at", "")) == str(ed.board.view.alignment_epoch), "a premise about another alignment epoch isn't reused")

func _find_button(node: Node, text: String) -> Button:
	if node is Button and node.text == text:
		return node
	for c in node.get_children():
		var b = _find_button(c, text)
		if b != null:
			return b
	return null

func _done(scene) -> void:
	print("Workshop navigation: %d checks, %d failures" % [checks, fails])
	scene.queue_free()
	quit(1 if fails else 0)
