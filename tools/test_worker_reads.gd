## While a command runs on the worker thread, nothing on screen reads the game (Argon, Dec 27; ui/worker_guard.gd): what runs every
## frame waits, and a view that must be drawn stands in for itself till the command is done. The commands here only sleep.
##   godot --headless --path . --script res://tools/test_worker_reads.gd
extends SceneTree
const Editor = preload("res://ui/live_case_workshop.gd")
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const WorkerGuard = preload("res://ui/worker_guard.gd")

## Stands in for the game: counts what's asked of it.
class Spy extends RefCounted:
	var asked := 0
	func _get(_property: StringName) -> Variant:
		asked += 1
		return null

var checks := 0
var fails := 0
var scene

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _command(ms: int) -> void:
	await scene._run_with_overlay(func(): OS.delay_msec(ms); return null, false)

func _started() -> void:
	while not WorkerGuard.running():
		await process_frame

func _done() -> void:
	while scene._cmd_busy:
		await process_frame

func _run() -> void:
	scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	scene.pacing_enabled = false
	root.add_child(scene)
	for i in 3:
		await process_frame
	scene.seed_box.value = 42
	scene._new_case()
	if scene.g.state == "approach":
		scene._run("decline")
	for i in 5:
		await process_frame
	scene.use_worker_thread = true
	check(not WorkerGuard.running() and scene.map.is_visible_in_tree(), "the map is up and nothing's running (setup)")

	# The map is moving in on a street as a command starts.
	var drawn: Array = [0]
	scene.map.draw.connect(func(): drawn[0] += 1)
	scene.map.reduced_motion = false
	scene.map.zoom_to(preload("res://sim/content.gd").BLOCKS.keys()[0])
	await process_frame
	await process_frame
	check(drawn[0] > 0, "it draws as it moves")
	_command(400)
	await _started()
	drawn[0] = 0
	for i in 12:
		await process_frame
	check(WorkerGuard.running() and drawn[0] == 0, "with a command running it doesn't, and the command isn't held up")
	# Something needs it drawn all the same: a window resized.
	scene.map.queue_redraw()
	await process_frame
	await process_frame
	check(drawn[0] > 0 and WorkerGuard.running(), "drawn anyway, it doesn't hold the command up")
	drawn[0] = 0
	await _done()
	await process_frame
	await process_frame
	check(drawn[0] > 0, "and it's drawn again when that's done")

	# Every picture that reads the game, or looks cards up in the solver, drawn while a command runs (Argon on #1583).
	var tray = preload("res://ui/deduction_tray.gd").new()
	tray.g = scene.g
	var strip = preload("res://ui/place_strip.gd").new()
	strip.show_person(scene.g, scene.g.w.npcs[0])
	var town = preload("res://ui/cast_list.gd").new()
	town.setup(scene.g)
	var board = preload("res://ui/board_view.gd").new()
	board.g = scene.g
	board.state = scene.case_state
	var canvas = preload("res://ui/workshop_canvas_view.gd").new()
	for v in [["the case tray", tray, "g"], ["a profile's row of places", strip, "n"], ["the townsfolk list", town, "g"], ["the case board", board, "g"], ["the Workshop", canvas, "model"]]:
		v[1].size = Vector2(400, 300)
		root.add_child(v[1])
		await process_frame
		await process_frame
		_command(150)
		await _started()
		var real = v[1].get(v[2])
		var spy := Spy.new()
		v[1].set(v[2], spy)
		v[1].queue_redraw()
		await process_frame
		await process_frame
		check(WorkerGuard.running() and spy.asked == 0, "drawn meanwhile, %s reads nothing" % v[0])
		v[1].set(v[2], real)
		await _done()
		if v[1] != canvas:
			v[1].queue_free()
	canvas.strings._landing = {"a>b": 0.0}
	_command(120)
	await _started()
	canvas.strings._process(0.1)
	check(canvas.strings._landing["a>b"] == 0.0, "a string landing in the Workshop holds still")
	await _done()
	canvas.queue_free()

	# A count going round at a meeting.
	var view = scene.meeting_view
	view._target = {"nobody": 1.0}
	view._offset = {"nobody": 0.0}
	_command(120)
	await _started()
	view._process(0.1)
	check(view._offset.nobody == 0.0, "a meeting's ring holds still")
	await _done()
	view._process(0.1)
	check(view._offset.nobody > 0.0, "and goes on after")
	view._target = {}
	view._offset = {}
	scene.queue_free()
	for i in 2:
		await process_frame
	check(not WorkerGuard.running(), "a screen that's gone runs nothing")

	# The Workshop's grade, due while a command runs.
	var ed = Editor.new()
	ed.g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day4.town")).g
	root.add_child(ed)
	for i in 3:
		await process_frame
	ed.juror_timer.stop()
	ed.canvas.badges = {"kept": {}}
	ed.busy = func(): return true
	ed._run_test_juror()
	check(ed.canvas.badges.has("kept") and not ed.juror_timer.is_stopped(), "a case isn't graded while a command runs, but soon after")
	ed.busy = Callable()
	ed._run_test_juror()
	check(not ed.canvas.badges.has("kept"), "then it is")
	ed.queue_free()
	await process_frame
	print("Worker reads: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
