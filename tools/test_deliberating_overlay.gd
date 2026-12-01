## Verifies the "Deliberating..." loading overlay: 1.5 s show delay, circular progress ring &
## percentage label, placement centred above the log panel, and async command thread parity.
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
	# 1. Overlay delay, step progress, and finish reset.
	var ov := DeliberatingOverlay.new()
	check(not ov.visible and not ov.active, "overlay starts hidden and inactive")
	check(ov.title_label.text == "Deliberating...", "title says Deliberating...")
	check(ov.pct_label.text == "0%", "initial percentage is 0%")

	ov.begin(4)
	check(ov.active and not ov.visible, "begin() marks active but keeps hidden before 1.5 s")
	ov.tick(1.49)
	check(not ov.visible, "still hidden at 1.49 s")
	ov.tick(0.05)
	check(ov.visible, "becomes visible once 1.5 s elapses")
	var p0: float = ov.progress
	check(p0 > 0.0 and ov.pct_label.text.ends_with("%"), "shows positive percentage below the ring (%s)" % ov.pct_label.text)

	ov.note_step()
	ov.tick(0.01)
	var p1: float = ov.progress
	check(p1 > p0, "note_step() advances progress monotonically (%.3f -> %.3f)" % [p0, p1])

	for _i in range(6):
		ov.note_step()
	ov.tick(0.01)
	var p2: float = ov.progress
	check(p2 >= p1 and p2 < 1.0, "progress stays bounded < 100%% without regressing even past initial estimate (%.3f)" % p2)

	ov.finish()
	check(not ov.visible and not ov.active and ov.progress == 0.0 and ov.pct_label.text == "0%", "finish() hides and resets overlay")
	ov.free()

	# 2. Main UI async command execution, placement above log panel, and state parity.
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
	scene.async_commands = true
	scene._run("wait")
	check(scene._cmd_busy and scene.deliberating.active, "async _run sets _cmd_busy and activates deliberating overlay")

	# Verify placement centred above the text log when visible.
	scene.deliberating.visible = true
	scene._place_deliberating()
	var dr: Rect2 = scene.deliberating.get_global_rect()
	var lr: Rect2 = scene.log_panel.get_global_rect()
	check(absf(dr.get_center().x - lr.get_center().x) <= 2.0 and dr.end.y <= lr.position.y,
		"overlay sits centred horizontally above log_panel (ov %s vs log %s)" % [str(dr), str(lr)])

	var guard: int = 0
	while scene._cmd_busy and guard < 2400:
		await process_frame
		guard += 1
	await _frames(2)

	check(not scene._cmd_busy and not scene.deliberating.active and not scene.deliberating.visible,
		"overlay clears cleanly once async command completes")
	check(scene.g.w.day == ref.w.day and scene.g.w.phase == ref.w.phase and scene.g.state == ref.state,
		"async threaded command matches synchronous day/phase/state (%d/%d/%s)" % [scene.g.w.day, scene.g.w.phase, scene.g.state])

	scene.queue_free()
	await _frames(2)
	print("Deliberating overlay: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
