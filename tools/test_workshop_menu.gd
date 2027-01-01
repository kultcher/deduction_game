## The Workshop without its "Answer / inspect" window (Michael, Dec 23): what only the window could do is
## on the right-click menu, a double-click opens a tool's card or starts a link, and the "?" lists the
## shortcuts.
##   godot --headless --path . --script res://tools/test_workshop_menu.gd
extends SceneTree
const Editor = preload("res://ui/live_case_workshop.gd")
const Fields = preload("res://ui/live_workshop_fields.gd")
const CardLayout = preload("res://ui/workshop_card_layout.gd")
const TermDefs = preload("res://ui/term_defs.gd")
const GameBoard = preload("res://game/game_board.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Game = preload("res://game/game.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const C = preload("res://sim/content.gd")
var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS " if ok else "FAIL ") + label)

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	# A custom game with an Augur and a Night Watch both forced into play, as the New Case screen allows.
	var g = Game.new()
	g.detailed_logging = false
	var sc = ScriptDef.default_script()
	sc.town.append("augur")
	sc.forced = ["augur", "nightwatch"]
	g.new_case(1, 7, sc)
	var held: Dictionary = {}
	for n in g.w.npcs:
		held[n.role] = n
	check(held.has("augur") and held.has("nightwatch"), "a town with an Augur and a Night Watch")
	if not held.has("augur") or not held.has("nightwatch"):
		_done()
		return
	# A phase spent at the smithy, for the Whereabouts card to draw on.
	g.command("go smithy")
	var augur = held.augur
	var others: Array = g.w.npcs.filter(func(n): return n != augur)
	var hot: int = GameBoard.add_card(g, {"kind": "info", "role": "augur", "source": augur.id, "day": 1, "phase": C.EVENING,
		"data": {"level": "hot", "phase": 1, "loc": "wharf"}, "text": "%s felt evil close by." % augur.name})
	var cold: int = GameBoard.add_card(g, {"kind": "info", "role": "augur", "source": augur.id, "day": 1, "phase": C.EVENING,
		"data": {"level": "cold", "phase": 0, "loc": "wharf"}, "text": "%s felt nothing." % augur.name})
	g.w.day = 2
	var ed = Editor.new()
	ed.g = g
	root.add_child(ed)
	await process_frame
	await _near(ed, augur, others, hot, cold)
	await _shortcuts(ed)
	var watcher = held.nightwatch
	var seen = g.w.npcs.filter(func(n): return n != watcher and n != augur)[0]
	var alibi: int = GameBoard.add_card(g, {"kind": "alibi", "subject": [seen.id], "home": true, "day": 1, "phase": C.NIGHT, "source": seen.id,
		"block": seen.home_block, "text": "%s says they were home on night 1." % seen.name})
	var watch: int = GameBoard.add_card(g, {"kind": "info", "source": watcher.id, "role": "nightwatch", "day": 1, "phase": C.NIGHT,
		"data": {"block": seen.home_block, "who": seen.id, "out": true}, "text": "%s's watch on night 1 saw %s" % [watcher.name, seen.name]})
	_contradiction(ed, alibi, watch)
	_greyed(ed)
	_gift_notes()
	await _tools(ed)
	ed.queue_free()
	await process_frame
	_done()

func _add(ed, number: int) -> String:
	ed.add_evidence(number)
	return ed.board.selected

func _entry(ed, id: String, action: int) -> String:
	ed._context(id)
	var at: int = ed.context_menu.get_item_index(action)
	var text: String = ed.context_menu.get_item_text(at) if at >= 0 else ""
	ed.context_menu.hide()
	return text

func _near(ed, augur, others: Array, hot: int, cold: int) -> void:
	var id: String = _add(ed, hot)
	var quiet: String = _add(ed, cold)
	check(_entry(ed, quiet, ed.WAS_THERE) == "", "a Cold reading asks for nobody")
	check(_entry(ed, id, ed.WAS_THERE).ends_with("(?)"), "a Hot one asks who was there: " + _entry(ed, id, ed.WAS_THERE))
	ed.context_id = id
	ed._context_action(ed.WAS_THERE)
	var people: Array = ed._field_target.values
	check(people.size() == ed.board.view.people.size() and augur.id not in people, "everyone but the Augur can be named")
	Fields.field_chosen(ed, people.find(others[2].id))
	ed.field_menu.hide()
	var card: String = ed.board.nodes[id].card
	check(ed.board.nodes[id].answers[card].get("positive", []) == [others[2].id], "naming someone answers the card")
	check(others[2].name in _entry(ed, id, ed.WAS_THERE), "and the menu says who")
	Fields.set_premise_field(ed, ed.case_root, "type", "evil")
	Fields.set_premise_field(ed, ed.case_root, "person", others[2].id)
	ed.board.connect_cards(id, ed.case_root)
	check(ed.board.compile(ed.case_root).answers.get(card, {}).get("positive", []) == [others[2].id], "the case carries it")
	ed.context_id = id
	ed._context_action(ed.WAS_THERE)
	check(ed.field_menu.is_item_checked(people.find(others[2].id)), "opened again, they're ticked")
	Fields.field_chosen(ed, 0)
	ed.field_menu.hide()
	check(not ed.board.compile(ed.case_root).answers.has(card), "\"No one named\" takes it back")
	await process_frame

func _contradiction(ed, alibi_n: int, watch_n: int) -> void:
	var alibi: String = _add(ed, alibi_n)
	var watch: String = _add(ed, watch_n)
	check(_entry(ed, alibi, ed.DOUBT_REPORT) == "" and _entry(ed, alibi, ed.REMOVE_CONTRADICTION) == "", "a card nothing contradicts offers neither")
	check(ed.board.connect_cards(watch, alibi) == "" and ed.board.contradicted_by(alibi) == watch, "the watch contradicts the alibi")
	check(_entry(ed, alibi, ed.DOUBT_REPORT) != "" and _entry(ed, alibi, ed.REMOVE_CONTRADICTION) != "", "the contradicted card offers both")
	ed.context_id = alibi
	ed._context_action(ed.REMOVE_CONTRADICTION)
	check(ed.board.contradicted_by(alibi) == "", "the contradiction can be removed")
	ed.board.connect_cards(watch, alibi)
	ed.context_id = alibi
	ed._context_action(ed.DOUBT_REPORT)
	var lies: Array = ed.board.nodes.values().filter(func(n): return n.kind == "modifier" and n.mode == "lying")
	check(ed.board.contradicted_by(alibi) == "" and lies.size() == 1 and lies[0].card == ed.board.nodes[watch].card, "or the report doubted instead")

func _tools(ed) -> void:
	var asked: Array = []
	ed.location_solver_requested.connect(func(q): asked.append(q))
	var question: Dictionary = {"kind": "place", "day": 1, "loc": "smithy"}
	var id: String = ed.board.add_whereabouts(question)
	check(id != "" and _entry(ed, id, ed.OPEN_TOOL) != "", "a Whereabouts card's menu opens its tool: " + _entry(ed, id, ed.OPEN_TOOL))
	ed._session_changed()
	ed.canvas.size = Vector2(900, 700)
	ed.canvas.centre_on([id])
	ed.canvas.queue_redraw()
	await process_frame
	await process_frame
	# Headless draws nothing, so the card's place is set here as the drawing sets it.
	ed.canvas.hit = {id: Rect2(100, 100, 300, 200)}
	ed.canvas.fields = {}
	_double(ed.canvas, Vector2(150, 200))
	check(asked.size() == 1 and asked[0] == question and ed.canvas.linking == "", "a double-click opens it on the same question, and starts no link")
	check(TermDefs.TIPS.card_open != "" and not CardLayout.whereabouts_rows(ed.canvas, id).is_empty(), "its tooltip lists who fits")

func _double(canvas, at: Vector2) -> void:
	var event = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = at
	event.pressed = true
	event.double_click = true
	canvas._gui_input(event)

## A greyed choice on a challenge says why (Michael's wording, Dec 22): it was in the window's list. The
## script here is one the game can't deal, with nothing to fool a reading, so the choice is sure to grey.
func _greyed(ed) -> void:
	var lie: String = ed.board.nodes.keys().filter(func(id): return ed.board.nodes[id].kind == "modifier")[0]
	var kept: Dictionary = ed.board.view
	ed.board.view = kept.duplicate()
	ed.board.view["world_options"] = {"modifiers": []}
	ed.board.view["script_minions"] = ["maniac"]
	var chips: Array = CardLayout.evidence_layout(ed.canvas, lie).els.filter(func(e): return e.get("disabled", false))
	ed.board.view = kept
	check(chips.size() == 1 and chips[0].tip == TermDefs.TIPS.why_not_mistaken, "a greyed Mistaken says why on the card: %s" % [chips.map(func(c): return c.tip)])

## What a gift's reading does and doesn't prove is on its card's tooltip (Michael, Dec 23).
func _gift_notes() -> void:
	for role in ["warden", "gravedigger", "veteran", "martyr", "sexton", "coroner", "registrar", "monitor", "confessor"]:
		check(CardLayout.gift_note({"kind": "report", "role": role, "data": {}}) != "", "the %s's reading is explained" % role)
	check(CardLayout.gift_note({"kind": "report", "role": "registrar", "data": {"target": "agnes"}}) != CardLayout.gift_note({"kind": "report", "role": "registrar", "data": {}}), "a Registrar's slate and check are told apart")
	check(CardLayout.gift_note({"kind": "report", "role": "warden", "duty_only": true}) == "" and CardLayout.gift_note({"kind": "claim", "role": "warden"}) == "", "a night's account, or a claim, has no reading to explain")

func _shortcuts(ed) -> void:
	ed.toggle_shortcuts()
	await process_frame
	check(ed.shortcuts_panel.visible and ed.shortcuts_panel.size.y < 40 * TermDefs.WORKSHOP_SHORTCUTS.size(), "the ? shows the shortcuts, in a panel no taller than they need (%s)" % ed.shortcuts_panel.size)
	var words: String = "\n".join(PackedStringArray(ed.shortcuts_panel.find_children("*", "Label", true, false).map(func(l): return l.text)))
	var page: String = FileAccess.get_file_as_string("res://ui/wiki/pages/guide/case_workshop.txt")
	for pair in TermDefs.WORKSHOP_SHORTCUTS:
		check(pair[0] in words and pair[1] in words and "- **%s**: %s" % pair in page, "\"%s\" is in the list and on the Diabologue's page" % pair[0])
	ed.shortcuts_panel.hide()
	check(not ("Shift" in ed.fullscreen_btn.tooltip_text), "and no longer in the Fullscreen tooltip")

func _done() -> void:
	print("Workshop menu: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
