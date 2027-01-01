## Whom a Lamplighter counted, picked by role on the Workshop card (Michael, Dec 27; playtest 54667). What can be chosen is
## test_lamp_answer's. On Greta's counts in 54667 (Day 5) and Dorian's in 84166 (Day 4).
##   godot --headless --path . --script res://tools/test_lamp_picker.gd
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Editor = preload("res://ui/live_case_workshop.gd")
const Fields = preload("res://ui/live_workshop_fields.gd")
const Layout = preload("res://ui/workshop_card_layout.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Lamp = preload("res://workshop/lamp_answer.gd")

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

## A new Workshop on `town`'s board, with every Lamplighter's count on its canvas: {night: node id}. Checks that each fits its card.
func _open(town: String) -> Dictionary:
	if ed != null:
		ed.queue_free()
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/%s.town" % town)).g
	ed = Editor.new()
	ed.g = g
	root.add_child(ed)
	for i in 3:
		await process_frame
	ed.juror_timer.wait_time = 1000.0
	var ids: Dictionary = {}
	for card in Live.view(g).cards.filter(Lamp.asks):
		ed.add_evidence(int(g.board.filter(func(b): return Live.card_is(b, card.id))[0].n), false)
		var id: String = "e:" + card.id
		ids[int(card.night)] = id
		var all: Dictionary = Layout.evidence_layout(ed.canvas, id)
		var rects: Array = _els(id, "chip").map(func(el): return el.rect)
		var fits: bool = rects.all(func(r): return r.position.x >= 0.0 and r.end.x <= ed.canvas.WIDTH and r.end.y < all.h)
		for i in rects.size():
			fits = fits and rects.slice(i + 1).all(func(r): return not r.intersects(rects[i]))
		check(rects.size() > 0 and fits, "%s, night %d: %d choices, all on the card, none over another" % [town, card.night, rects.size()])
	return ids

func _els(id: String, kind: String) -> Array:
	return Layout.evidence_layout(ed.canvas, id).els.filter(func(el): return el.t == kind)

func _chosen(id: String) -> Array:
	return _els(id, "chip").filter(func(el): return el.on).map(func(el): return el.text)

## What's under the choices, as one line.
func _under(id: String) -> String:
	return " ".join(PackedStringArray(_els(id, "label").slice(1).map(func(el): return el.text)))

## Presses the choice that says `words`, where it's drawn.
func _press(id: String, words: String) -> void:
	await process_frame
	var field: String = _els(id, "chip").filter(func(el): return el.text == words)[0].field
	check(ed.canvas.fields[id].any(func(f): return f.field == field), "\"%s\" can be clicked" % words)
	Fields.set_evidence_field(ed, id, field)
	await process_frame

func _run() -> void:
	var id: String = (await _open("playtest_54667_day5"))[1]
	check(_els(id, "chip").map(func(el): return el.text) == ["Demon", "Changeling", "Poisoner", "Maniac", "Warden (Bartholomew)", "Night Watch", "Medium", "Unrequited"], "Greta's count is answered by role: %s" % [_els(id, "chip").map(func(el): return el.text)])
	var greyed: Array = _els(id, "chip").filter(func(el): return el.disabled)
	check(greyed.map(func(el): return [el.text, el.tip]) == [["Medium", "The Medium only goes out once the Demon has killed."]] and not ed.canvas.fields.get(id, []).any(func(f): return f.field == "out:medium"), "the Medium, who couldn't have been out, is greyed, says why, and can't be clicked (%s)" % str(greyed.map(func(el): return el.text)))
	check(_els(id, "face").is_empty() and _els(id, "label")[0].text == "Who was out?", "not by face")
	check(_chosen(id).is_empty() and _under(id) == "1 you can't place", "nothing's chosen to begin with")
	var height: float = Layout.evidence_layout(ed.canvas, id).h
	await _press(id, "Demon")
	check(_chosen(id) == ["Demon"] and _under(id) == "", "one role fills a count of one")
	check(Layout.evidence_layout(ed.canvas, id).h == height, "and the card keeps its height")
	check(_els(id, "chip")[0].tip == Layout.CLICK_CLEARS and _els(id, "chip")[1].tip == "", "a choice made says how to clear it")
	await _press(id, "Changeling")
	await _press(id, "Poisoner")
	check(_chosen(id) == ["Demon", "Changeling", "Poisoner"] and _under(id) == "That's three, and the count was one. Either someone stayed in, or the count is wrong.", "too many is allowed, and says so: %s" % _under(id))
	check(_els(id, "label")[-1].color == Layout.OVER_COUNT, "in red")
	for words in ["Demon", "Changeling", "Poisoner"]:
		await _press(id, words)
	check(_chosen(id).is_empty() and _under(id) == "1 you can't place", "a second click clears each")
	check(Layout.evidence_layout(ed.canvas, id).risk == "", "nothing's scored, so there's no warning about a wrong answer")

	id = (await _open("playtest_84166_day4"))[2]
	await _press(id, "Demon")
	check(_under(id) == "1 you can't place", "with a count of two, one's left over")
	# Injected: a count of none.
	ed.canvas._evidence_card(id).data.count = 0
	check(_under(id) == "That's one, and the count was none. Either someone stayed in, or the count is wrong.", "a count of none reads right")
	ed.queue_free()
	await process_frame
	print("Lamp picker: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
