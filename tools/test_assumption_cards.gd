## The assumption cards on the Workshop's canvas (ui/workshop_assumptions.gd; Michael, Dec 23): what they
## say and why, where they sit, and that the player can only put one away or open it. What gets one is
## test_case_assumptions'. On playtest 84166 as it stood on Day 4, as there.
##   godot --headless --path . --script res://tools/test_assumption_cards.gd
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Editor = preload("res://ui/live_case_workshop.gd")
const Fields = preload("res://ui/live_workshop_fields.gd")
const Cards = preload("res://ui/workshop_assumptions.gd")
const Live = preload("res://game/workshop_canvas.gd")
var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	root.size = Vector2i(1600, 900)
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day4.town")).g
	var ed = await _editor(g)
	var view: Dictionary = Live.view(g)
	Fields.set_premise_field(ed, ed.case_root, "type", "evil")
	Fields.set_premise_field(ed, ed.case_root, "person", "agnes")
	check(ed.canvas.assumed.is_empty(), "a premise with no cards shows none")
	var scion: String = _add(ed, view, func(c): return c.source == "kiran" and c.role == "archivist" and c.kind == "report")
	check(ed.canvas.assumed.is_empty(), "nor does a card that isn't in a case yet")
	var before: Dictionary = ed.board.compile(ed.case_root)
	ed.board.connect_cards(scion, ed.case_root)
	ed._session_changed()
	var kill: Dictionary = _one(ed, "demon_kill", "jory")
	var said: Dictionary = Cards.words(ed.board, kill)
	check(said.title == "Killed by the Demon" and said.says == "Jory was killed on the second night. The Demon rarely kills its own, so the town assumes Jory was good.", "a killing says what the town assumes: " + said.says)
	check(said.why == "Added because Kiran's reading names Jory.", "and why it's here: " + said.why)
	said = Cards.words(ed.board, _one(ed, "public_claim", "kiran"))
	check(said.says == "Kiran told the town they're the Archivist. It may be a lie, but the town weighs this case with that claim in mind." and said.why == "Added because this case uses Kiran's reading.", "a public claim likewise: %s %s" % [said.says, said.why])
	check(before.cards.is_empty() and ed.board.compile(ed.case_root).cards.size() == 1 and ed.board.nodes.size() == 2, "they add nothing to the case or its cards")
	_reasons(ed)
	_fit()
	await _places(ed, scion, kill)
	# Kept with the canvas, so reopening the Workshop finds them as they were left.
	ed.canvas.put_away = {kill.id: true}
	ed._store()
	var again = await _editor(g)
	check(again.canvas.put_away == {kill.id: true} and not _one(again, "demon_kill", "jory").is_empty(), "one put away stays so when the Workshop is reopened")
	# A second case that leans on the same killing shows it once.
	var other: String = ed.board.add_premise("nisha", "evil", Vector2(900, 0))
	ed.board.connect_cards(_add(ed, view, func(c): return c.source == "jory" and c.role == "nightwatch" and c.kind == "report"), other)
	ed._session_changed()
	check(ed.canvas.assumed.filter(func(a): return a.kind == "demon_kill" and a.person == "jory").size() == 1, "two cases that lean on one killing show it once")
	ed.board.unlink(scion, ed.case_root)
	ed._session_changed()
	check(_one(ed, "public_claim", "kiran").is_empty(), "taking the card out of the case takes its assumption away")
	ed.queue_free()
	again.queue_free()
	await process_frame
	print("Assumption cards: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## However many tabs a card has, they stay beside it, apart and big enough to click (playtest 76676).
func _fit() -> void:
	var wrong: Array = []
	for tall in [90.0, 150.0, 220.0, 400.0]:
		for n in range(1, 13):
			var card := Rect2(100, 50, 300, tall)
			var tabs: Array = range(n).map(func(_i): return {"rect": Rect2()})
			Cards._seat_tabs(tabs, card)
			for i in n:
				var r: Rect2 = tabs[i].rect
				if r.end.y > card.end.y or r.position.y < card.position.y + Cards.TAB_TOP or r.size.y < Cards.TAB_LEAST or r.size.y > Cards.TAB.y:
					wrong.append([tall, n, i, r])
				for j in i:
					if r.intersects(tabs[j].rect):
						wrong.append([tall, n, i, "over", j])
	check(wrong.is_empty(), "up to 12 tabs fit beside a card, short or tall, none over another (%s)" % [wrong.slice(0, 2)])
	var two: Array = [{"rect": Rect2()}, {"rect": Rect2()}]
	Cards._seat_tabs(two, Rect2(0, 0, 300, 400))
	check(two[1].rect.size == Cards.TAB, "with room to spare they're full size")

func _editor(g):
	var ed = Editor.new()
	ed.g = g
	root.add_child(ed)
	for i in 3:
		await process_frame
	ed.canvas.size = Vector2(1500, 800)
	return ed

func _add(ed, view: Dictionary, pick: Callable) -> String:
	var id: String = view.cards.filter(pick)[0].id
	for c in ed.g.board:
		if Live.Evidence.normalize_card(c).id == id:
			ed.add_evidence(c.n)
	return "e:" + id

func _one(ed, kind: String, person: String) -> Dictionary:
	var hits: Array = ed.canvas.assumed.filter(func(a): return a.kind == kind and a.person == person)
	return hits[0] if hits.size() == 1 else {}

## Each way in, in Michael's words. Made by hand: one board doesn't hold them all.
func _reasons(ed) -> void:
	var base := {"id": "x", "kind": "demon_came", "person": "jory", "node": ed.case_root, "also": [], "day": 3, "role": ""}
	var says: Dictionary = Cards.words(ed.board, base.merged({"via": "premise", "card_kind": "premise"}))
	check(says.says == "The Demon came for Jory on the third night, but your ward held. The Demon rarely attacks its own, so the town assumes Jory is good." and says.title == "Saved by your ward", "a ward's: " + says.says)
	check(Cards.words(ed.board, base.merged({"kind": "proven_innocent", "via": "premise", "card_kind": "premise"}, true)).says == "Jory has been proven innocent, so the town knows Jory is good.", "and a proof of innocence's")
	for row in [["premise", "premise", "Added because this case is about Jory."], ["passed_on", "report", "Added because Jory passed on a reading this case uses."],
			["teller", "sighting", "Added because this case uses Jory's sighting."], ["named", "trace", "Added because this case uses a trace left when Jory was killed."],
			["named", "whereabouts", "Added because this case asks who was about when Jory was killed."]]:
		var got: String = Cards.words(ed.board, base.merged({"via": row[0], "card_kind": row[1]})).why
		check(got == row[2], "%s, %s: %s" % [row[0], row[1], got])

func _places(ed, host: String, kill: Dictionary) -> void:
	var canvas = ed.canvas
	canvas.assumed = [kill]
	var card := Rect2(400, 100, 300, 200)
	var seat: Dictionary = Cards.seats(canvas, {host: card})[0]
	check(seat.open and seat.rect.end.x < card.position.x and seat.rect.position.y == card.position.y, "with room, it sits open to the left of its card")
	check(not Cards.seats(canvas, {host: card, "n": Rect2(80, 100, 300, 200)})[0].open, "where it would cover another card, it starts as a tab")
	canvas.put_away = {kill.id: false}
	check(Cards.seats(canvas, {host: card, "n": Rect2(80, 100, 300, 200)})[0].open, "unless the player opened it")
	canvas.put_away = {}
	# A draft from before contradictions were links: the card is merged into one, which is what shows.
	ed.board.nodes[host]["merged"] = "x:1"
	var merged: Array = Cards.seats(canvas, {"x:1": card})
	check(merged.size() == 1 and merged[0].host == "x:1", "on a card merged into an old contradiction, it sits beside the contradiction")
	ed.board.nodes[host].erase("merged")
	ed._session_changed()
	var all: Array = Cards.seats(canvas, {host: card})
	var overlap: bool = false
	for i in all.size():
		for j in i:
			overlap = overlap or all[i].rect.intersects(all[j].rect)
	check(all.size() >= 2 and not overlap, "several on one card stack without covering each other (%d)" % all.size())
	# Headless draws nothing, so where they are is set as the drawing sets it.
	canvas.fields = {}
	canvas.hit = {host: card}
	canvas.assumed_at = [{"id": kill.id, "rect": Rect2(100, 100, 262, 200), "open": true, "button": Rect2(332, 109, 22, 22)}]
	_press(canvas, Vector2(150, 200))
	check(canvas.put_away.is_empty() and canvas.drag == "" and not canvas.panning and ed.board.nodes.has(host), "pressing its body does nothing: it can't be moved or removed")
	_press(canvas, Vector2(340, 115))
	check(canvas.put_away.get(kill.id) == true, "its button puts it away")
	canvas.assumed_at = [{"id": kill.id, "rect": Rect2(366, 108, 35, 66), "open": false, "button": Rect2(366, 108, 35, 66)}]
	_press(canvas, Vector2(380, 140))
	check(canvas.put_away.get(kill.id) == false, "and its tab opens it again")

func _press(canvas, at: Vector2) -> void:
	var event = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = at
	event.pressed = true
	canvas._gui_input(event)
