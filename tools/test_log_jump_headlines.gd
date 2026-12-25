## Playtest 35941 (Michael, Dec 21): the text log's "Scroll to bottom" button shows once the
## player has scrolled back about two pages (U6); headlines centre on the main view, the meeting
## circle included, not the whole screen (U9).
##   godot --headless --path . --script res://tools/test_log_jump_headlines.gd
extends SceneTree

const LogJump = preload("res://ui/log_jump.gd")

var _checks: int = 0
var _fails: int = 0

func _check(ok: bool, label: String) -> void:
	_checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		_fails += 1
		push_error("FAIL: " + label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_check(not LogJump.should_show(900.0, 100.0, 1000.0), "at the bottom: no button")
	_check(not LogJump.should_show(750.0, 100.0, 1000.0), "a page and a half back: no button yet")
	_check(LogJump.should_show(700.0, 100.0, 1000.0), "two pages back: the button")
	_check(not LogJump.should_show(0.0, 100.0, 50.0), "a log shorter than its page never shows it")

	var main = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	for _i in range(4):
		await process_frame
	_check(main.log_jump != null and main.log_jump.text == LogJump.TEXT and main.log_jump.get_parent() == main.out, "the log carries the button")
	# Fill the log, then scroll back and forward.
	for i in range(400):
		main.out.append_text("Line %d of a long day.\n" % i)
	for _i in range(4):
		await process_frame
	var bar: VScrollBar = main.out.get_v_scroll_bar()
	bar.value = bar.max_value
	await process_frame
	_check(not main.log_jump.visible, "at the latest line it's hidden")
	bar.value = 0.0
	await process_frame
	_check(main.log_jump.visible or bar.max_value - bar.page < bar.page * LogJump.PAGES_BACK, "scrolled to the top of a long log, it shows")
	main.log_jump.pressed.emit()
	await process_frame
	_check(not main.log_jump.visible and bar.value >= bar.max_value - bar.page - 1.0, "pressing it goes back to the latest line")

	# Headlines: centred on the meeting circle when it holds the stage.
	var provider: Callable = main.headlines.center_rect_provider
	main.map_stage.visible = false
	main.meeting_view.visible = true
	await process_frame
	var r = provider.call()
	_check(r is Rect2 and r == main.meeting_view.get_global_rect(), "a meeting headline centres on the meeting circle (%s)" % str(r))
	main.meeting_view.visible = false
	main.map_stage.visible = true
	await process_frame
	_check(provider.call() == main.map_stage.get_global_rect(), "on the map, on the map")
	main.queue_free()
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
