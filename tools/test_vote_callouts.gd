## Vote callouts (ui/meeting_view.gd; Michael, Dec 21, playtest 73956): up to three voters who
## explain their vote say it in a small bubble by their standee as their vote lands; every vote line
## goes to the log, not back onto the stage; bubbles keep clear of the neighbours' standees.
##   godot --headless --path . --script res://tools/test_vote_callouts.gd
extends SceneTree

const MeetingView = preload("res://ui/meeting_view.gd")
const Game = preload("res://game/game.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var _checks: int = 0
var _fails: int = 0

func _check(ok: bool, label: String) -> void:
	_checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		_fails += 1
		push_error("FAIL: " + label)

func _speech(id: String, text: String, vote: bool) -> Dictionary:
	var e: Dictionary = {"k": "speech", "speaker": id, "name": id.capitalize(), "text": text}
	if vote:
		e["vote_line"] = true
	return e

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	# Which voters get a bubble: the first three who explain a vote, one line each.
	var evs: Array = [
		{"k": "narration", "text": "Votes to execute Kiran: 5 of 9 (...)."},
		_speech("agnes", "Aye, though it was a close thing.", true),
		_speech("agnes", "And another thought.", true),
		_speech("bart", "Aye. Nearly didn't.", true),
		_speech("hollis", "Something else entirely.", false),
		_speech("greta", "Aye. I barely came round to it.", true),
		_speech("jory", "Aye! Though I nearly went the other way!", true),
	]
	var picked: Dictionary = MeetingView.pick_callouts(evs)
	_check(picked.keys() == ["agnes", "bart", "greta"], "the first three who explain a vote get a bubble (%s)" % str(picked.keys()))
	_check(picked["agnes"] == "Aye, though it was a close thing.", "one line each: the first")
	_check(not picked.has("hollis"), "a line that isn't a vote line gets no bubble")

	# A real meeting view: vote lines go to the log; anything else still comes to the stage.
	var found: Dictionary = FixtureSeeds.search_deal(func(g): return {"ok": true}, 10, 1, 1)
	var g = found.g
	var mv = MeetingView.new()
	mv.size = Vector2(820, 600)
	root.add_child(mv)
	mv.set_game(g)
	var logged: Array = []
	mv.stage.logged.connect(func(chunk): logged.append_array(chunk))
	mv.consume(evs)
	_check(mv._callouts.size() == 3, "consume() picks the bubbles from what follows the tally")
	_check(mv._callout_on.is_empty(), "no bubble shows before its vote is counted")
	mv._push_after_count(evs.slice(1))
	# Log-only entries behind a speaker wait for them, so the log keeps the order things were said.
	var queued_log: Array = []
	for q in mv.stage.queue:
		if str(q.get("speaker", "")) == "":
			queued_log.append_array(q.get("log", []))
	var logged_votes: Array = (logged + queued_log).filter(func(e): return e.get("vote_line", false))
	_check(logged_votes.size() == 5, "every vote line goes to the log, in order (%d of 5)" % logged_votes.size())
	_check(logged.filter(func(e): return e.get("vote_line", false)).size() == 3 and queued_log.any(func(e): return e.get("speaker", "") == "jory"),
		"the line said after Hollis's waits behind it")
	_check(mv.stage.queue.any(func(q): return str(q.get("speaker", "")) == "hollis") or str(mv.stage.current.get("speaker", "")) == "hollis",
		"a line that isn't a vote line still comes to the stage")
	_check(not mv.stage.queue.any(func(q): return str(q.get("speaker", "")) in ["agnes", "bart", "greta", "jory"]) and not str(mv.stage.current.get("speaker", "")) in ["agnes", "bart", "greta", "jory"],
		"vote lines aren't spoken again on the stage")

	# Placement: a bubble keeps clear of a neighbour's standee where it can.
	var bounds := Rect2(4, 70, 812, 526)
	var head := Rect2(100, 300, 60, 90)
	var bsz := Vector2(150, 40)
	var plain: Rect2 = MeetingView.place_callout(head, bsz, [], [], bounds, false)
	_check(plain.end.y <= head.position.y + head.size.y * 0.2, "with room, it sits above the head")
	var neighbour := Rect2(plain.position.x + 20, plain.position.y - 20, 60, 90)   # a standee right where it would go
	var moved: Rect2 = MeetingView.place_callout(head, bsz, [neighbour], [], bounds, false)
	_check(moved != plain and not moved.intersects(neighbour.grow(-2.0)), "a neighbour in the way moves it to a clear spot (%s)" % str(moved))
	var first: Rect2 = MeetingView.place_callout(head, bsz, [], [], bounds, false)
	var second: Rect2 = MeetingView.place_callout(Rect2(head.position + Vector2(10, 0), head.size), bsz, [], [first], bounds, false)
	_check(not second.intersects(first), "two bubbles side by side don't cover each other")
	var top_head := Rect2(400, 75, 60, 90)
	var top: Rect2 = MeetingView.place_callout(top_head, bsz, [], [], bounds, true)
	_check(bounds.encloses(top), "at the back of the ring, it stays below the breadcrumbs (%s)" % str(top))
	mv.queue_free()
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
