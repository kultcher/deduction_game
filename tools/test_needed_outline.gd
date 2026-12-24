## The gold outline on an unmade choice that would change the case (Michael, Dec 23), as the Workshop
## shows it: worked out after the badge, gone once the choice is made. Which choices count is test_case_choices'.
## On playtest 84166's Day 4 board: why Nisha was out that night would count, and Jory's wouldn't.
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
	await _graded(ed)
	check(ed.canvas.needed.is_empty(), "a card outside the case asks for nothing")
	ed.board.connect_cards(nisha, ed.case_root)
	ed._session_changed()
	ed._run_test_juror()
	check(ed.canvas.badges.has(ed.case_root) and ed.canvas.needed.is_empty(), "the badge comes first")
	await _settle()
	check(ed.canvas.needed == {nisha: ["why:nisha"]}, "then why Nisha was out is outlined (%s)" % [ed.canvas.needed])
	ed.canvas.fields = {nisha: [{"rect": Rect2(10, 10, 44, 44), "field": "why:nisha"}, {"rect": Rect2(80, 10, 44, 44), "field": "why:other"}]}
	var rings: Array = ed.canvas.needed_rings(nisha)
	check(rings.size() == 1 and rings[0].encloses(Rect2(10, 10, 44, 44)) and not rings[0].intersects(Rect2(80, 10, 44, 44)), "round that person alone (%s)" % [rings])
	# An edit while it's being worked out drops the old answer rather than showing it.
	ed._needed_known = {}
	ed.canvas.needed = {}
	ed._run_test_juror()
	ed._session_changed()
	await _settle()
	check(ed.canvas.needed.is_empty(), "an edit meanwhile stops it")
	await _graded(ed)
	check(ed.canvas.needed.has(nisha), "and the next pause works it out")
	Fields.set_evidence_field(ed, nisha, "why:nisha")
	Fields.field_chosen(ed, ed._field_target.values.find(["evil", ""]))
	ed.field_menu.hide()
	check(ed.canvas.needed.is_empty(), "answering it takes the outline off at once")
	await _graded(ed)
	check(ed.canvas.needed.is_empty(), "and it stays off")
	ed.queue_free()
	await process_frame
	print("Needed outline: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _graded(ed) -> void:
	ed._run_test_juror()
	await _settle()

func _settle() -> void:
	for i in 4:
		await process_frame

func _add(ed, view: Dictionary, pick: Callable) -> String:
	var id: String = view.cards.filter(pick)[0].id
	for c in ed.g.board:
		if Live.Evidence.normalize_card(c).id == id:
			ed.add_evidence(c.n)
	return "e:" + id
