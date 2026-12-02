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

	ov.show_progress(0.75)
	check(ov.visible and ov.pct_label.text == "75%" and absf(ov.ring.ratio - 0.75) < 1e-6,
		"show_progress(0.75) reveals overlay with circular ring at 75%% (%s)" % ov.pct_label.text)

	ov.finish()
	check(not ov.visible and ov.progress == 0.0 and ov.pct_label.text == "0%",
		"finish() hides and resets overlay")
	ov.free()

	# 2. Main UI main-thread deferred overlay, input blocker, placement above log panel, and state parity.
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
	scene._est_deliberation_sec = 0.2
	check(not scene._should_show_deliberating("go kitchen"), "non-deliberation command stays immediate")
	check(not scene._should_show_deliberating("wait"), "fast estimate (< 1.5 s) does not flash overlay")

	scene._est_deliberation_sec = 2.0
	check(scene._should_show_deliberating("wait"), "slow estimate (>= 1.5 s) activates overlay before command runs")
	scene._run("wait")
	check(scene._cmd_busy and scene.cmd_blocker.visible and scene.deliberating.visible,
		"while waiting a frame, _cmd_busy, cmd_blocker, and deliberating overlay are all active")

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

	await _frames(3)
	check(not scene._cmd_busy and not scene.cmd_blocker.visible and not scene.deliberating.visible,
		"overlay and input blocker clear once main-thread command finishes")
	check(scene.g.w.day == ref.w.day and scene.g.w.phase == ref.w.phase and scene.g.state == ref.state,
		"main-thread deferred command matches synchronous day/phase/state (%d/%d/%s)" % [scene.g.w.day, scene.g.w.phase, scene.g.state])

	scene.queue_free()
	await _frames(2)
	print("Deliberating overlay: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
