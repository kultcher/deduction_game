## Any command that could be slow runs on the worker thread, with the popup if it is, so none freezes the window (Michael's playtest
## 97629, Days 4 and 5: `hear`, `search`, `case` and the town's testimony did). Quick ones don't flash the popup, and only a short list
## of commands that just show something runs at once.
##   godot --headless --path . --script res://tools/test_commands_on_worker.gd
extends SceneTree

const Game = preload("res://game/game.gd")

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

func _frames(n: int = 3) -> void:
	for i in n:
		await process_frame

## Runs `cmd` as a click does. {"worker": whether it ran there, "popup": whether the popup came up}
func _do(cmd: String) -> Dictionary:
	var seen := {"worker": false, "popup": false}
	scene._run(cmd)
	var deadline: int = Time.get_ticks_msec() + 60000
	while scene._cmd_busy and Time.get_ticks_msec() < deadline:
		seen.worker = seen.worker or scene._worker_thread != null
		seen.popup = seen.popup or scene.deliberating.visible
		await process_frame
	await _frames()
	return seen

## The next command of a passive game, in a case being played by `g`.
static func _next(g) -> String:
	match str(g.state):
		"approach": return "decline"
		"talk": return "bye"
		"meeting": return "done" if g.town_quiet else "wait"
		"nomination": return "vote no" if g.w.meeting.pending.get("proceeded", false) else "hear"
		"night": return "sleep"
	return "wait"

func _run() -> void:
	scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	scene.pacing_enabled = false
	root.add_child(scene)
	await _frames()
	scene.seed_box.value = 42
	scene.size_opt.select(0)
	scene._new_case()
	await _frames()

	for cmd in ["hear", "search", "case 3", "clemency", "answer yes", "ask gift", "talk agnes", "go market", "accept", "withdraw 2", "something nobody has listed"]:
		check(scene._is_deliberation_cmd(cmd), "'%s' may go to the worker" % cmd)
	for cmd in ["help", "board", "note agnes hello", "guess agnes seer 2", "profile agnes", "roles", "hide 3"]:
		check(not scene._is_deliberation_cmd(cmd), "'%s' runs at once" % cmd)
	scene.use_worker_thread = true
	scene._est_deliberation_sec = {scene._deliberation_bucket("hear"): 30.0}
	check(scene._should_show_deliberating("hear") and not scene._should_show_deliberating("vote no") and not scene._should_show_deliberating("clemency"), "a slow one shows the popup at once next time, and only that one")
	scene.use_worker_thread = false
	check(not scene._should_show_deliberating("hear"), "without a worker, the unlisted ones stay as they were")

	# Whatever takes a while shows the popup; whatever doesn't, doesn't.
	scene.use_worker_thread = true
	scene.defer_deliberating = true
	var popup: Array = []
	for ms in [50, 900]:
		var up: Array = [false]
		var over: Array = [false]
		(func():
			await scene._run_with_overlay(func(): OS.delay_msec(ms); return "", false)
			over[0] = true).call()
		while not over[0]:
			up[0] = up[0] or scene.deliberating.visible
			await process_frame
		popup.append(up[0])
	check(popup == [false, true], "the popup comes up for slow work and not for quick (%s)" % str(popup))

	# A whole case to its first nomination, against the same one played without the screen.
	var ref := Game.new()
	ref.new_case(42, 7)
	var ran := {}
	var searched := false
	var steps: int = 0
	var streamed := false
	while steps < 80 and scene.g.state != "over" and not (ran.has("hear") and searched):
		steps += 1
		if scene.g.meeting_streaming():
			while scene.g.meeting_streaming() or scene._stream != null:
				streamed = streamed or scene._worker_thread != null
				if scene.meeting_view.stage.waiting() > 0:
					scene.meeting_view.stage.advance()
				await process_frame
			scene.meeting_view.stage.skip_all() if scene.meeting_view.stage.has_method("skip_all") else null
			await _frames()
			continue
		scene.inspect_pages.clear()
		scene._phase_held = false
		scene.conversation_finished = false
		var cmd: String = _next(scene.g)
		if not searched and scene.g.state == "day" and scene.g.w.day >= 2 and not scene.g.w.scenes.is_empty():
			cmd = "search"
			searched = true
		var got: Dictionary = await _do(cmd)
		ran[cmd.get_slice(" ", 0)] = got.worker
		ref.command(cmd)
		while ref.meeting_streaming():
			ref.testimony_step()
	check(streamed, "the town's testimony is worked out there too, from its first speaker")
	check(searched and ran.get("search", false), "a search ran on the worker (%s)" % str(ran))
	check(ran.get("hear", false), "and so did 'hear'")
	check([scene.g.w.day, scene.g.w.phase, scene.g.state] == [ref.w.day, ref.w.phase, ref.state] and scene.g.w.rng.state == ref.w.rng.state, "and the case came out as it does without the screen (day %d, %s)" % [scene.g.w.day, scene.g.state])
	check(not scene._cmd_busy and scene._worker_thread == null and not scene.deliberating.visible and not scene.cmd_blocker.visible, "nothing is left up")

	# A click on the speaker while the next one is being worked out isn't lost.
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(-50, -50)
	click.global_position = click.position
	scene._stream = RefCounted.new()
	scene._on_blocked_click(click)
	check(not scene._stage_clicked, "a click off the stage isn't one on the speaker")
	scene._stream = null

	scene.queue_free()
	await _frames(2)
	print("Commands on the worker: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
