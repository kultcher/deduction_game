## Verifies the "Deliberating..." loading overlay: circular ring & percentage display,
## >1.5 s gate, full-screen input blocking while busy, placement centred above the log
## panel, and main-thread command execution parity.
##   godot --headless --path . --script res://tools/test_deliberating_overlay.gd
extends SceneTree

const DeliberatingOverlay = preload("res://ui/deliberating_overlay.gd")
const Game = preload("res://game/game.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	call_deferred("_run")

func _frames(n: int = 3) -> void:
	for _i in range(n):
		await process_frame

func _run() -> void:
	# 1. Overlay visuals & state reset.
	var ov := DeliberatingOverlay.new()
	check(not ov.visible, "overlay starts hidden")
	check(ov.title_label.text == "Deliberating...", "title says Deliberating...")
	check(ov.pct_label.text == "0%", "initial percentage is 0%")

	ov.show_indeterminate()
	check(ov.visible and ov.ring.visible and ov.ring.indeterminate and not ov.pct_label.visible,
		"show_indeterminate() shows animated spinner ring without 0%% label")

	ov.show_progress(0.75)
	check(ov.visible and ov.ring.visible and not ov.ring.indeterminate and ov.pct_label.visible and ov.pct_label.text == "75%" and absf(ov.ring.ratio - 0.75) < 1e-6,
		"show_progress(0.75) reveals overlay with circular ring at 75%% (%s)" % ov.pct_label.text)

	ov.finish()
	check(not ov.visible and ov.progress == 0.0 and ov.pct_label.text == "0%" and ov.ring.visible and not ov.ring.indeterminate and ov.pct_label.visible,
		"finish() hides and resets overlay")
	ov.free()

	# 2. Main UI main-thread deferred overlay, per-bucket gating, input blocker, placement above log panel, and state parity.
	var scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	scene.pacing_enabled = false
	root.add_child(scene)
	await _frames()
	scene.seed_box.value = 42
	scene.size_opt.select(0)
	scene._new_case()
	await _frames()

	var ref := Game.new()
	ref.new_case(42, 7)
	if ref.state == "approach":
		ref.command("decline")
	ref.command("wait")

	if scene.g.state == "approach":
		scene._run("decline")
	scene.defer_deliberating = true
	scene.use_worker_thread = false
	scene._est_deliberation_sec = {"light": 0.2, "case": 0.2, "dawn": 0.2}
	check(not scene._should_show_deliberating("go kitchen"), "non-deliberation command stays immediate")
	check(not scene._should_show_deliberating("wait"), "fast light estimate (< 1.5 s) does not flash overlay")
	check(scene._deliberation_bucket("press card 1") == "case", "press command is tracked in case bucket")
	check(not scene._should_show_deliberating("press card 1"), "fast case estimate (< 1.5 s) does not flash overlay")
	scene._est_deliberation_sec["case"] = 2.5
	check(scene._should_show_deliberating("press card 1"), "slow case estimate (>= 1.5 s) triggers overlay for press")
	check(not scene._should_show_deliberating("wait"), "slow case estimate does not trigger overlay for light commands")

	var orig_day: int = scene.g.w.day
	scene.g.w.day = 2
	scene._est_deliberation_sec = {"light": 0.1, "case": 0.1, "dawn": 0.1}
	check(scene._should_show_deliberating("lookout square"), "Day 2+ dawn always shows even when light/dawn estimates are fast")
	check(scene._should_show_deliberating("ward jory"), "Day 2+ ward always shows")
	check(scene._should_show_deliberating("sleep"), "Day 2+ sleep always shows")
	scene._est_deliberation_sec["dawn"] = 25.0
	check(not scene._should_show_deliberating("bye"), "slow dawn estimate (25 s) does not flash overlay on bye")
	check(not scene._should_show_deliberating("gossip"), "slow dawn estimate (25 s) does not flash overlay on gossip")
	check(not scene._should_show_deliberating("wait"), "slow dawn estimate (25 s) does not flash overlay on wait")
	scene.g.w.day = orig_day

	scene._est_deliberation_sec = {"light": 2.0}
	check(scene._should_show_deliberating("wait"), "slow light estimate (>= 1.5 s) activates overlay before command runs")
	scene._run("wait")
	check(scene._cmd_busy and scene.cmd_blocker.visible and scene.deliberating.visible and scene.deliberating.ring.visible and scene.deliberating.ring.indeterminate and not scene.deliberating.pct_label.visible,
		"while waiting frames, _cmd_busy, cmd_blocker, and animated indeterminate spinner are all active")

	# Verify placement centred above the text log while visible.
	scene._place_deliberating()
	var dr: Rect2 = scene.deliberating.get_global_rect()
	var lr: Rect2 = scene.log_panel.get_global_rect()
	check(absf(dr.get_center().x - lr.get_center().x) <= 2.0 and dr.end.y <= lr.position.y,
		"overlay sits centred horizontally above log_panel (ov %s vs log %s)" % [str(dr), str(lr)])

	# Re-entrant command/click during _cmd_busy is blocked cleanly.
	var prev_day: int = scene.g.w.day
	var prev_phase: int = scene.g.w.phase
	scene._run("sleep")
	check(scene.g.w.day == prev_day and scene.g.w.phase == prev_phase, "re-entrant command is ignored while _cmd_busy")

	await _frames(4)
	check(not scene._cmd_busy and not scene.cmd_blocker.visible and not scene.deliberating.visible,
		"overlay and input blocker clear once main-thread command finishes")
	check(scene.g.w.day == ref.w.day and scene.g.w.phase == ref.w.phase and scene.g.state == ref.state,
		"main-thread deferred command matches synchronous day/phase/state (%d/%d/%s)" % [scene.g.w.day, scene.g.w.phase, scene.g.state])

	# 3. Worker-thread execution path + live dawn progress counter (Michael, Dec 20).
	var tref := Game.new()
	tref.new_case(42, 7)
	while tref.w.day < 2 and tref.state != "over":
		if tref.meeting_streaming():
			while tref.meeting_streaming():
				tref.testimony_step()
			continue
		if tref.state == "approach": tref.command("decline")
		elif tref.state == "talk": tref.command("bye")
		elif tref.state == "meeting": tref.command("done" if tref.town_quiet else "wait")
		elif tref.state == "nomination": tref.command("vote no" if tref.w.meeting.pending.get("proceeded", false) else "hear")
		elif tref.state == "night": tref.command("sleep")
		else: tref.command("wait")
	var tprog: Vector2i = tref.read_progress()
	check(tprog.y > 0 and tprog.x > 0, "dawn _resolve_night populates progress counter (%d/%d)" % [tprog.x, tprog.y])

	scene.seed_box.value = 42
	scene.size_opt.select(0)
	scene._new_case()
	await _frames()
	scene.defer_deliberating = true
	scene.use_worker_thread = true
	# The Workshop's own work waits for the worker (Bailiff on #1562).
	scene._open_case_view()
	await _frames()
	var ed = scene.case_view.workshop.editor
	scene._cmd_busy = true
	check(ed.busy.is_valid() and ed.busy.call(), "the Workshop knows a command is running")
	scene._cmd_busy = false
	check(not ed.busy.call(), "and that it's over")
	scene.case_view.visible = false
	# Count only issued commands in tguard; use a separate wall-clock deadline for worker waits
	# so slower runners don't stop driving before Day 2 dawn (Codex on #1207).
	var tguard := 0
	var t_deadline: int = Time.get_ticks_msec() + 30000
	while scene.g.w.day < 2 and scene.g.state != "over" and tguard < 60 and Time.get_ticks_msec() < t_deadline:
		if scene.g.meeting_streaming():
			scene.finish_streaming()
			continue
		if scene._cmd_busy:
			await _frames(2)
			continue
		tguard += 1
		var cmd: String = "wait"
		if scene.g.state == "approach": cmd = "decline"
		elif scene.g.state == "talk": cmd = "bye"
		elif scene.g.state == "meeting": cmd = "done" if scene.g.town_quiet else "wait"
		elif scene.g.state == "nomination": cmd = "vote no" if scene.g.w.meeting.pending.get("proceeded", false) else "hear"
		elif scene.g.state == "night": cmd = "sleep"
		scene._run(cmd)
		await _frames(2)
	while scene._cmd_busy and Time.get_ticks_msec() < t_deadline:
		await _frames(2)
	check(Time.get_ticks_msec() < t_deadline, "worker-thread loop completed before deadline")
	check(scene._worker_thread == null and not scene.deliberating.visible and not scene.cmd_blocker.visible,
		"worker thread cleans up cleanly and hides overlay/blocker")
	check(scene.g.w.day == tref.w.day and scene.g.w.phase == tref.w.phase and scene.g.state == tref.state,
		"worker-thread path matches synchronous day/phase/state through Day 2 dawn (%d/%d/%s)" % [scene.g.w.day, scene.g.w.phase, scene.g.state])

	scene.queue_free()
	await _frames(2)
	print("Deliberating overlay: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
