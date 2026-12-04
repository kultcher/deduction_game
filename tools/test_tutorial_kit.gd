## The tutorial's authoring helpers (Michael, Nov 30): a spotlight that dims the screen round a
## box, on_start / on_end hooks, forbidden commands, goto, the debug step list, Skip on the
## narrator panel, and the real tutorial case started from the step list.
##   godot --headless --path . --script res://tools/test_tutorial_kit.gd
extends SceneTree

var checks = 0
var fails = 0
var calls: Array = []

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

class Hooks:
	extends RefCounted
	var log: Array
	func mark_start(_main) -> void:
		log.append("start")
	func mark_end(_main) -> void:
		log.append("end")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	root.add_child(scene)
	await process_frame

	# The real tutorial: Beadle's case and the step list's first steps.
	scene.start_tutorial()
	await process_frame
	var t = scene.tutorial
	check(scene.g.w.npcs.size() == 7 and scene.g.w.by_id.has("dorian") and scene.g.w.by_id["dorian"].role == "demon", "start_tutorial deals Beadle's case")
	check(t.current().get("id", "") == "welcome" and t.panel.visible and t.panel_skip.visible, "it opens on the welcome text, with Skip on the narrator panel")
	t._acknowledge()   # welcome
	t._acknowledge()   # winning and losing
	await process_frame
	var r: Rect2 = t.spotlight_rect()
	check(t.current().get("id", "") == "script" and r.has_area() and r.encloses(t.target("button:Roles").get_global_rect()), "a spotlight on an element boxes that element")

	# A fixture list: a box by screen fractions, hooks, forbid, goto.
	var h := Hooks.new()
	h.log = calls
	var steps: Array = [
		{"id": "a", "spotlight": {"rect": [0.25, 0.25, 0.5, 0.5]}, "on_start": "mark_start", "on_end": "mark_end", "until": {"ack": true}},
		{"id": "b", "spotlight": "no_such_thing", "forbid": ["records"], "reason": "Not the Town Hall.", "until": {"ack": true}},
		{"id": "c", "until": {"ack": true}},
	]
	scene.start_tutorial(steps)
	t = scene.tutorial
	t.hooks = h
	t.goto("a")   # re-entering a: its on_end as it's left, then its on_start
	calls.clear()
	t.goto("a")
	await process_frame
	var screen: Vector2 = t.overlay.get_viewport_rect().size
	check(t.spotlight_rect().is_equal_approx(Rect2(screen * 0.25, screen * 0.5)), "a spotlight rect is a box in fractions of the screen")
	check(calls == ["end", "start"], "on_start runs as the step begins, after the left step's on_end (%s)" % str(calls))
	t._acknowledge()
	await process_frame
	check(calls == ["end", "start", "end"] and t.current().get("id", "") == "b", "on_end runs as it ends")
	check(not t.spotlight_rect().has_area(), "a spotlight on something not on screen dims nothing")
	check(t.refuse("records") == "Not the Town Hall." and t.refuse("wait") == "", "forbid refuses only its commands")
	check(t.goto("c") and t.current().get("id", "") == "c" and not t.goto("nowhere"), "goto jumps by id; an unknown id does nothing")
	t.toggle_navigator()
	await process_frame
	var list = t.navigator.find_child("List", true, false)
	check(t.navigator.visible and list.get_child_count() == 3, "the debug step list shows every step")
	t.goto("a")
	calls.clear()
	t.goto("c")
	check(calls == ["end"], "a jump runs only the left step's on_end, not the skipped step's (%s)" % str(calls))
	list.get_child(0).pressed.emit()
	await process_frame
	check(t.current().get("id", "") == "a", "pressing a step in it jumps there")
	t.panel_skip.pressed.emit()
	check(not t.active() and not t.navigator.visible, "Skip tutorial ends it")
	# The starter list's day 1 morning can't strand the player; night 1 takes the real buttons;
	# a New case the player asks for ends the tutorial (Codex on #693).
	scene.start_tutorial()
	await process_frame
	t = scene.tutorial
	t.goto("d1_morning")
	check(t.refuse("go docks") != "" and t.refuse("go agnes") == "" and t.refuse("go hill") == "" and t.refuse("go market") != "", "the first morning opens only the trip to Agnes (Michael, Dec 4)")
	t.goto("d1_evening")
	check(t.refuse("go docks") != "" and t.refuse("go tavern") == "" and t.refuse("gossip") == "", "the first evening opens only the trip to the tavern")
	var night: Dictionary = t.steps[t.find_step("d1_night")]
	check(t._matches("Keep your word: lookout on the Market", night["buttons"]) and t._matches("Keep a lookout on…", night["buttons"]), "night 1 leaves the real lookout buttons enabled")
	scene._new_case_button()
	await process_frame
	check(scene.tutorial == null and scene._case_override.is_empty() and scene.g.w.scripted.is_empty(), "New case ends the tutorial and deals an ordinary case")
	print("Tutorial kit: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
