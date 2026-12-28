## The worker thread has the game to itself (Argon, Dec 27): a meeting that has finished streaming can't free the screen while a
## command runs, and no second worker starts over a running one. CI crashed on both in test_deliberating_overlay.
##   godot --headless --path . --script res://tools/test_worker_overlap.gd
extends SceneTree
const SLOW := 700   # ms: well past _stream_meeting's sleep between speakers

var checks := 0
var fails := 0
var scene
var _lock := Mutex.new()
var _running := 0
var _most := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _frames(n: int = 3) -> void:
	for i in n:
		await process_frame

## Work that touches nothing, and counts how many of it run at once.
func _slow() -> Variant:
	_lock.lock()
	_running += 1
	_most = maxi(_most, _running)
	_lock.unlock()
	OS.delay_msec(SLOW)
	_lock.lock()
	_running -= 1
	_lock.unlock()
	return "done"

## A new case played to its first meeting, with the town still speaking and the stream asleep after a speaker.
func _to_meeting() -> bool:
	scene.defer_deliberating = false
	scene.use_worker_thread = false
	scene._new_case()
	await _frames()
	for i in 20:
		if scene.g.meeting_streaming():
			break
		scene._run({"approach": "decline", "talk": "bye"}.get(scene.g.state, "wait"))
		await process_frame
	for i in 5:   # past the stage's own wait for the speaker on it, if any
		await process_frame
	return scene.g.meeting_streaming()

func _run() -> void:
	scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	scene.pacing_enabled = false
	root.add_child(scene)
	await _frames()
	scene.seed_box.value = 42
	scene.size_opt.select(0)

	check(await _to_meeting(), "a meeting is under way, the town still speaking (setup)")
	scene.finish_streaming()
	scene.use_worker_thread = true
	var got: Array = []
	var command := func():
		got.append(await scene._run_with_overlay(_slow, false))
	command.call()
	await create_timer(0.35).timeout   # the finished meeting's sleep ends in here
	check(scene._cmd_busy and scene.cmd_blocker.visible and scene._worker_thread != null, "a meeting that's finished doesn't free the screen under a running command")
	command.call()   # something else asks for the worker meanwhile
	await create_timer(0.1).timeout
	check(_most == 1, "a second piece of work doesn't start over the first")
	var deadline: int = Time.get_ticks_msec() + 20000
	while got.size() < 2 and Time.get_ticks_msec() < deadline:
		await process_frame
	check(got == ["done", "done"] and _most == 1, "it runs once the first is done (%d at most at once)" % _most)
	check(not scene._cmd_busy and not scene.cmd_blocker.visible and scene._worker_thread == null, "and then the screen is free")

	# Work that's no longer wanted once its turn comes (Argon on #1573).
	command.call()
	var wanted: Array = [true]
	var late: Array = []
	(func(): late.append(await scene._run_with_overlay(func(): return _slow(), true, -1.0, "", true, func(): return wanted[0]))).call()
	wanted[0] = false
	deadline = Time.get_ticks_msec() + 20000
	while (late.is_empty() or got.size() < 3) and Time.get_ticks_msec() < deadline:
		await process_frame
	check(late == [null] and got.size() == 3 and scene._worker_thread == null, "work no longer wanted when its turn comes isn't done")
	check(not scene._cmd_busy and not scene.cmd_blocker.visible and not scene.deliberating.visible, "and leaves the screen free")

	# A command that runs at once, and a case put to the town, each as the stream winds down.
	for put in [func(): scene._run("help"), func(): scene._run_seq(["help"]), func(): scene._run_workshop("present 999 nobody", func(_p): pass)]:
		check(await _to_meeting(), "a meeting (setup)")
		while scene.g.meeting_streaming():
			scene.g.testimony_step()
		scene.defer_deliberating = true   # as in play; nothing here is slow enough for the worker
		put.call()
		check(scene._stream == null, "it ends the stream first")
		await _frames(5)

	# The meeting's last speaker has spoken and the stream is asleep: a command given now is its own.
	check(await _to_meeting(), "another meeting (setup)")
	while scene.g.meeting_streaming():
		scene.g.testimony_step()   # as the stream does, without its last pause
	scene.defer_deliberating = true
	scene.use_worker_thread = true
	var game = scene.g
	scene._run_deferred("help", scene.g.state, [game.w.day, game.w.phase, true])
	check(scene._stream == null and scene._cmd_busy, "a command takes the screen from a meeting still winding down")
	deadline = Time.get_ticks_msec() + 20000
	while scene._cmd_busy and Time.get_ticks_msec() < deadline:
		await process_frame
	check(not scene._cmd_busy and scene._worker_thread == null, "and gives it back")

	# A speaker being worked out on the worker when the meeting is finished at once.
	check(await _to_meeting(), "a third meeting (setup)")
	scene.use_worker_thread = true
	scene._run_with_overlay(_slow, false, -1.0, "", true)
	while scene._worker_thread == null:   # once what the click changed is drawn
		await process_frame
	scene.finish_streaming()
	check(_running == 0 and scene._worker_thread == null and not scene.g.meeting_streaming() and not scene._cmd_busy, "finishing a meeting waits for the speaker being worked out")
	await _frames(5)
	check(not scene.deliberating.visible and not scene.cmd_blocker.visible, "and leaves nothing up")

	scene.queue_free()
	await _frames(2)
	print("Worker overlap: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
