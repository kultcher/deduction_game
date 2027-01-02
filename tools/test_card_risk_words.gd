## What the Workshop says about the risk of answering a card (Michael, Dec 25; docs/design/card_choices.md): where a blank is free and an answer
## can help or hurt, how to go back to blank, and the note on a case that keeps an earlier answer.
##   godot --headless --path . --script res://tools/test_card_risk_words.gd
extends SceneTree
const GameBoard = preload("res://game/game_board.gd")
const Game = preload("res://game/game.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Canvas = preload("res://workshop/canvas_model.gd")
const CanvasView = preload("res://ui/workshop_canvas_view.gd")
const Layout = preload("res://ui/workshop_card_layout.gd")
const Editor = preload("res://ui/live_case_workshop.gd")

var checks := 0
var fails := 0
var view

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _lay(id: String) -> Dictionary:
	return Layout.evidence_layout(view, "e:" + id)

func _tip(id: String, field: String) -> String:
	var hit: Array = _lay(id).els.filter(func(el): return el.get("field", "") == field)
	return str(hit[0].tip) if hit.size() == 1 else "(%d)" % hit.size()

## A click on an answer, as the Workshop takes it.
func _click(id: String, field: String) -> void:
	var node: Dictionary = view.model.nodes["e:" + id]
	var kind: String = field.get_slice(":", 0)
	node.answers[id] = view.model.apply_answer(view._evidence_card("e:" + id), node.answers.get(id, {}), kind, field.substr(kind.length() + 1))

func _run() -> void:
	var g = Game.new()
	g.new_case(692, 7)
	g.w.dlog.detailed = false
	var src = g.w.npcs[0]
	var o: Array = g.w.npcs.filter(func(n): return n != src)
	var group: Array = [o[0].id, o[1].id, o[2].id]
	# Placed: one of each kind of card, since no one deal holds them all. Only their shape matters here.
	var put := func(fact: Dictionary) -> String:
		fact.merge({"source": src.id, "subject": group, "day": 1 if fact.get("role", "") in ["seer", "lamplighter", "dowser"] else 0, "text": "%s, card %d." % [str(fact.get("role", fact.kind)), g.board.size()]})
		return Live.Evidence.normalize_card(g.board[GameBoard.add_card(g, fact) - 1]).id
	var ids: Dictionary = {
		"dowser": put.call({"kind": "info", "role": "dowser", "phase": 0, "data": {"group": group, "yes": true, "block": "market"}}),
		"clerk": put.call({"kind": "info", "role": "clerk", "data": {"pair": group.slice(0, 2), "role": "seer"}}),
		"seer_no": put.call({"kind": "info", "role": "seer", "data": {"pair": group.slice(0, 2), "yes": false}}),
		"lamplighter": put.call({"kind": "info", "role": "lamplighter", "data": {"count": 1}}),
		"town_hall": put.call({"kind": "town_hall", "source": "player", "subject": [], "day": 1, "phase": 0, "roles": ["seer", "warden"]})}
	view = CanvasView.new()
	view.model = Canvas.new(Live.view(g))
	root.add_child(view)
	await process_frame

	# ---- a Confessor's card says which night and where, and that the summoned came to them (Michael, Dec 30; playtest 57096)
	var heard := func(data: Dictionary) -> String:
		var id: String = put.call({"kind": "info", "role": "confessor", "subject": [], "day": 2, "phase": 3, "data": data})
		view.model = Canvas.new(Live.view(g))
		var lay: Dictionary = _lay(id)
		check(lay.text.is_empty(), "the short line above doesn't say it twice")
		return " / ".join(PackedStringArray(lay.els.filter(func(el): return el.t == "label").map(func(el): return el.text)))
	var named: String = heard.call({"target": o[0].id, "good": true, "loc": "chapel"})
	check(named == "Night 2, at the chapel / %s came to confess: Good" % o[0].name, named)
	var lost: String = heard.call({"forgot": true, "loc": "graveyard"})
	check(lost.begins_with("Night 2, at the graveyard / ") and lost.replace(" / ", " ").ends_with("Someone came to confess, but the Confessor can't remember who"), lost)
	# A challenge to one draws the same card's short line, and has no lines of its own (Codex on #1711).
	var report: String = view.model.nodes.keys().filter(func(k): return view.model.nodes[k].kind == "evidence" and view._evidence_card(k).get("role", "") == "confessor")[0]
	var refused: String = view.model.add_modifier(report, "lying")
	check(refused == "" and not Layout.evidence_layout(view, view.model.selected).text.is_empty(), "a challenge to it still says which reading it's about %s" % refused)
	var bare: String = heard.call({"forgot": true})
	check(bare.begins_with("Night 2 / "), "one that names no place gives the night alone: %s" % bare)

	# ---- where the rule is said
	for k in ["dowser", "clerk", "town_hall"]:
		check(_lay(ids[k]).risk == Layout.LEAVE_BLANK, "%s: a blank is free, and an answer is a risk" % k)
	check(_lay(ids.seer_no).risk == "", "a reading with nothing to answer doesn't say so")
	check(_lay(ids.lamplighter).risk == "", "nor a Lamplighter's, whose answer is never scored")
	view.queue_redraw()
	await process_frame

	# ---- the way back to blank
	view.model.marked_answers = false
	var pick: String = "pick:" + o[0].id
	check(not Layout.CLICK_CLEARS in _tip(ids.dowser, pick) and "click to mark" in _tip(ids.dowser, pick), "a face not picked says what a click does: %s" % _tip(ids.dowser, pick))
	_click(ids.dowser, pick)
	check(_tip(ids.dowser, pick) == "%s. %s" % [o[0].name, Layout.CLICK_CLEARS], "picked, it says how to clear it: %s" % _tip(ids.dowser, pick))
	_click(ids.dowser, pick)
	check(view.model.nodes["e:" + ids.dowser].answers[ids.dowser].positive.is_empty(), "and that click clears it")
	_click(ids.clerk, pick)
	check(_tip(ids.clerk, pick) == "%s. %s" % [o[0].name, Layout.CLICK_CLEARS], "a pair's face too")
	_click(ids.town_hall, "th_role:seer")
	check(_tip(ids.town_hall, "th_role:seer") == "Seer. " + Layout.CLICK_CLEARS, "and a Town Hall role: %s" % _tip(ids.town_hall, "th_role:seer"))
	check(not Layout.CLICK_CLEARS in _tip(ids.town_hall, "th_role:warden"), "but not the role left alone")
	# Where someone may be Marked, the second click marks them and the third clears.
	view.model.marked_answers = true
	if view.model.marked_answers_open():
		_click(ids.dowser, pick)
		check(not Layout.CLICK_CLEARS in _tip(ids.dowser, pick) and "Marked" in _tip(ids.dowser, pick), "one who may be Marked says that first: %s" % _tip(ids.dowser, pick))
		_click(ids.dowser, pick)
		check(_tip(ids.dowser, pick) == "%s. %s" % [o[0].name, Layout.CLICK_CLEARS], "and then how to clear it")
	else:
		check(false, "a script with the Marked (setup only)")

	# ---- a Lying or Mistaken call
	view.model.add_modifier("e:" + ids.clerk, "lying")
	var call_id: String = view.model.nodes.keys().filter(func(k): return view.model.nodes[k].kind == "modifier")[0]
	var lay: Dictionary = Layout.evidence_layout(view, call_id)
	check(lay.risk == Layout.REMOVE_CALL, "a call says it's taken out by removing its card")
	var chips: Array = lay.els.filter(func(el): return str(el.get("field", "")).begins_with("mode:"))
	check(chips.size() == 2 and chips.all(func(el): return (Layout.REMOVE_CALL in el.tip) == el.on), "and so does the one chosen, not the other")

	# ---- the filing note
	var ed = Editor.new()
	ed.board = view.model
	var kept := func(k: String, answer: Dictionary) -> Dictionary: return {"card": ids[k], "answer": answer, "from": 1}
	var note: String = ed.carried_note([kept.call("dowser", {"positive": [o[0].id]})])
	check(note == "This case keeps your earlier answer: %s's Dowser reading (%s). If it's wrong, it can weaken this case. Clear it on the card to leave it out." % [src.name, o[0].name], note)
	var two: String = ed.carried_note([kept.call("dowser", {"positive": [o[0].id]}), kept.call("town_hall", {"in_play_role": "seer"})])
	check("earlier answers: " in two and two.ends_with(" If one is wrong, it can weaken this case. Clear them on the card to leave them out."), two)
	check(not "weaken" in ed.carried_note([kept.call("lamplighter", {"positive": [o[0].id]})]), "no warning about an answer that's never scored")
	ed.free()
	view.queue_free()
	print("Card risk words: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
