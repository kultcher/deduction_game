## The gold outline on an unmade choice that can matter (Michael, Dec 23), as the Workshop shows it: there as soon
## as the card joins a case, gone once the choice is made. Which choices count is test_case_choices'.
## On playtest 84166's Day 4 board, where Nisha's Unrequited love could say why they were out.
##   godot --headless --path . --script res://tools/test_needed_outline.gd
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Editor = preload("res://ui/live_case_workshop.gd")
const Fields = preload("res://ui/live_workshop_fields.gd")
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
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day4.town")).g
	var ed = Editor.new()
	ed.g = g
	root.add_child(ed)
	for i in 3:
		await process_frame
	ed.juror_timer.wait_time = 1000.0   # each step below runs it itself
	Fields.set_premise_field(ed, ed.case_root, "type", "evil")
	Fields.set_premise_field(ed, ed.case_root, "person", "nisha")
	var view: Dictionary = Live.view(g)
	var nisha: String = _add(ed, view, func(c): return c.kind == "sighting" and int(c.night) == 1 and c.source == "player" and "nisha" in c.subjects)
	check(ed.canvas.needed.is_empty(), "a card outside the case asks for nothing")
	ed.board.connect_cards(nisha, ed.case_root)
	ed._session_changed()
	check(ed.canvas.needed == {nisha: ["why:nisha"]}, "linked into one, why Nisha was out is outlined at once (%s)" % [ed.canvas.needed])
	ed.canvas.fields = {nisha: [{"rect": Rect2(10, 10, 44, 44), "field": "why:nisha"}, {"rect": Rect2(80, 10, 44, 44), "field": "why:other"}]}
	var rings: Array = ed.canvas.needed_rings(nisha)
	check(rings.size() == 1 and rings[0].encloses(Rect2(10, 10, 44, 44)) and not rings[0].intersects(Rect2(80, 10, 44, 44)), "round that person alone (%s)" % [rings])
	# The choices for one question share a single outline.
	ed.canvas.needed[nisha] = ["mode:lie", "mode:failed"]
	ed.canvas.fields = {nisha: [{"rect": Rect2(10, 10, 40, 26), "field": "mode:lie"}, {"rect": Rect2(60, 10, 40, 26), "field": "mode:failed"}]}
	rings = ed.canvas.needed_rings(nisha)
	check(rings.size() == 1 and rings[0].encloses(Rect2(10, 10, 90, 26)), "a row of chips gets one outline (%s)" % [rings])
	ed._session_changed()
	ed.board.unlink(nisha, ed.case_root)
	ed._session_changed()
	check(ed.canvas.needed.is_empty(), "taking the card out of the case takes it off")
	ed.board.connect_cards(nisha, ed.case_root)
	ed._session_changed()
	Fields.set_evidence_field(ed, nisha, "why:nisha")
	Fields.field_chosen(ed, ed._field_target.values.find(["evil", ""]))
	ed.field_menu.hide()
	check(ed.canvas.needed.is_empty(), "answering it takes the outline off at once")
	ed._run_test_juror()
	ed.refresh()
	check(ed.canvas.needed.is_empty(), "and it stays off")
	ed.queue_free()
	await process_frame
	print("Needed outline: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _add(ed, view: Dictionary, pick: Callable) -> String:
	var id: String = view.cards.filter(pick)[0].id
	for c in ed.g.board:
		if Live.Evidence.normalize_card(c).id == id:
			ed.add_evidence(c.n)
	return "e:" + id
