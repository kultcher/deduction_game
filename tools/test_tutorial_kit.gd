## The tutorial's authoring helpers (Michael, Nov 30): windows with buttons that jump to a step,
## outlines round screen elements, callouts beside them, forbidden commands, goto, and the real
## tutorial case started from the step list.
##   godot --headless --path . --script res://tools/test_tutorial_kit.gd
extends SceneTree

const Tutorial = preload("res://ui/tutorial.gd")
const TutorialCase = preload("res://sim/tutorial_case.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	root.add_child(scene)
	await process_frame

	# The real tutorial: Beadle's case, the step list's first window.
	scene.start_tutorial()
	await process_frame
	var t = scene.tutorial
	check(scene.g.w.npcs.size() == 7 and scene.g.w.by_id.has("dorian") and scene.g.w.by_id["dorian"].role == "demon", "start_tutorial deals Beadle's case")
	check(t.current().get("id", "") == "welcome" and t.window_box != null and t.window_box.mouse_filter == Control.MOUSE_FILTER_STOP, "the first step is a window that blocks the screen behind it")
	t.choose("next")
	await process_frame
	check(t.current().get("id", "") == "script" and t.window_box == null, "its Begin button moves on and closes it")
	check(t.callout_box.visible and "script" in t.callout_text.text, "a callout shows its text")
	check(t.pointed_rects().size() == 1, "point_at finds the Roles button by its label")

	# goto, forbid and the named targets, on a fixture list.
	var steps: Array = [
		{"id": "a", "window": {"text": "x", "buttons": [{"label": "To c", "goto": "c"}]}},
		{"id": "b", "coach": "never reached"},
		{"id": "c", "point_at": ["map", "log", "no_such_thing"], "forbid": ["records"], "reason": "Not the Town Hall.", "until": {"ack": true}},
		{"id": "d", "run": ["wait"], "until": {"ack": true}},
	]
	scene.start_tutorial(steps)
	await process_frame
	t = scene.tutorial
	check(t.current().get("id", "") == "a" and not t._done(t.current()), "a window step waits for its buttons")
	t.choose("c")
	await process_frame
	check(t.current().get("id", "") == "c", "a window button jumps to a step by id")
	check(t.pointed_rects().size() == 2, "named targets resolve; unknown ones are skipped")
	check(t.refuse("records") == "Not the Town Hall." and t.refuse("wait") == "", "forbid refuses only its commands")
	var phase0: int = scene.g.w.phase
	check(t.goto("d") and scene.g.w.phase != phase0, "goto jumps, and a step's run commands play for the player")
	check(not t.goto("nowhere"), "goto to an unknown id does nothing")
	t.skip()
	check(not t.active() and t.window_box == null and not t.callout_box.visible, "skip clears the window, callout and outlines")

	# Skipping from the first window.
	scene.start_tutorial()
	await process_frame
	scene.tutorial.choose("skip")
	check(not scene.tutorial.active(), "Skip tutorial ends it")
	print("Tutorial kit: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
