## The tutorial's authoring helpers (Michael, Nov 30): a yellow-orange spotlight box, on_start /
## on_end hooks, forbidden commands, goto, the debug step list, top-bar Skip with confirmation,
## movable/scrollable narrator panel, and the real tutorial case started from the step list.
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
	await process_frame
	var at: Rect2 = t.panel.get_global_rect()
	var town_map: Rect2 = scene.map_stage.get_global_rect()
	check(absf(at.end.x - scene.profile.get_global_rect().position.x) < 10.0 and absf(at.end.y - town_map.end.y) < 10.0, "the window starts at the bottom right of the map, beside the profile (Michael, Dec 26) (%s; map %s)" % [at, town_map])
	check(t.current().get("id", "") == "welcome" and t.panel.visible and t.panel_skip == scene.tutorial_skip_button and t.panel_skip.visible and not t.panel.is_ancestor_of(t.panel_skip), "it opens on the welcome text, with Skip in the top bar")
	# Scrollable history & movable narrator panel.
	var welcome_text: String = t.panel_text.text
	var start_pos: Vector2 = t.panel.position
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.global_position = start_pos + Vector2(20, 12)
	t._on_panel_gui_input(press)
	var motion := InputEventMouseMotion.new()
	motion.global_position = press.global_position + Vector2(80, 50)
	t._on_panel_gui_input(motion)
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.global_position = motion.global_position
	t._on_panel_gui_input(release)
	var dragged_pos: Vector2 = t.panel.position
	check(t.panel.size.y < 400.0 and dragged_pos.is_equal_approx(start_pos + Vector2(80, 50)), "dragging moves the tutorial panel (%s -> %s)" % [str(start_pos), str(dragged_pos)])
	t.move_panel(Vector2(-500, -500))
	check(t.panel.position.x >= t.PANEL_MARGIN - 0.1 and t.panel.position.y >= t.PANEL_MARGIN - 0.1, "clamping keeps the moved panel inside the viewport")
	t.move_panel(dragged_pos)

	t._acknowledge()   # welcome -> win_lose
	check(t.panel.position.is_equal_approx(dragged_pos), "moving to the next step keeps the panel where the player put it")
	t._acknowledge()   # win_lose -> script
	await process_frame
	check(t.coach_log.size() == 3 and t.panel_counter.text == "3 / 3" and t.panel_button.visible, "history tracks all 3 visited coach notes")
	t.panel_prev.pressed.emit()
	check(t.view_index == 1 and t.panel_counter.text == "2 / 3" and not t.panel_button.visible, "◀ steps back and hides Continue")
	t._acknowledge()
	check(t.current().get("id", "") == "script", "Continue does not advance while reading an older note")
	t.panel_prev.pressed.emit()
	check(t.view_index == 0 and t.panel_text.text == welcome_text and t.panel_prev.disabled, "◀ reaches the first note and disables itself")
	t.panel_next.pressed.emit()
	check(t.view_index == 1 and not t.panel_next.disabled and not t.panel_latest.disabled, "▶ steps forward through history")
	t.panel_latest.pressed.emit()
	check(t.view_index == 2 and t.panel_button.visible and t.panel_latest.disabled, "▶▶ fast-forwards to the current note and restores Continue")
	t.panel_prev.pressed.emit()
	t.goto("d1_morning")
	await process_frame
	check(t.current().get("id", "") == "d1_morning" and t.at_latest() and t.view_index == 3, "advancing the tutorial while scrolled back auto-jumps to the new note")
	t.goto("script")
	await process_frame
	var r: Rect2 = t.spotlight_rect()
	check(t.current().get("id", "") == "script" and r.has_area() and r.encloses(t.target("button:Roles").get_global_rect()), "a spotlight on an element boxes that element")
	scene.reduced_motion = true
	var rm_pulse: float = t._spotlight_pulse()
	t._process(0.4)
	check(is_equal_approx(t._spotlight_pulse(), rm_pulse) and t.SPOTLIGHT_COLOR.r > t.SPOTLIGHT_COLOR.g and t.SPOTLIGHT_COLOR.g > t.SPOTLIGHT_COLOR.b, "reduced motion keeps the yellow-orange highlight box static")
	scene.reduced_motion = false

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
	await process_frame
	var dlg = t.skip_confirm
	var dlg_lbl = dlg.find_children("*", "Label", true, false)[0] if dlg != null else null
	check(t.active() and dlg != null and dlg.visible and dlg_lbl != null and dlg_lbl.text == "End tutorial? Your progress won't be saved.", "pressing Skip opens the confirmation prompt without ending yet")
	var cancel_btn = dlg.find_child("Cancel", true, false) if dlg != null else null
	if cancel_btn != null:
		cancel_btn.pressed.emit()
	await process_frame
	check(t.active() and t.skip_confirm == null and t.panel_skip.visible, "Cancel keeps the tutorial running")
	t.panel_skip.pressed.emit()
	await process_frame
	var ok_btn = t.skip_confirm.find_child("Ok", true, false) if t.skip_confirm != null else null
	if ok_btn != null:
		ok_btn.pressed.emit()
	await process_frame
	check(not t.active() and not t.navigator.visible and not scene.tutorial_skip_button.visible, "Ok confirms Skip, ends the tutorial, and hides the top-bar Skip button")
	# Replaying right after a skip/replace keeps the top-bar Skip button visible after deferred cleanup.
	scene.start_tutorial()
	await process_frame
	check(scene.tutorial != null and scene.tutorial.active() and scene.tutorial_skip_button.visible, "restarting keeps the top-bar Skip button visible after old node cleanup")
	scene.tutorial.skip()
	await process_frame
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
