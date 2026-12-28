## While the grim reveal compares votes on another thread, nothing on the main screen may use the
## solver: they share its caches (Bailiff on #1240, Dec 22). The case board's timers pause, the
## screen's refreshes wait, and both come back once the reveal has gone, or a new case starts.
##   godot --headless --path . --script res://tools/test_reveal_solver_hold.gd
extends SceneTree

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

## A stand-in for a long comparison: scheduling is under test, not the scoring
## (test_influence_cases covers that).
class SlowReport extends "res://game/influence_record.gd":
	func next_comparison() -> Callable:
		return func():
			OS.delay_msec(400)
			return {}
	func apply_comparison(_row: Dictionary) -> void:
		pending.pop_back()

func _init() -> void:
	call_deferred("_run")

## Ends the case by hand and opens the reveal over it with `jobs` comparisons waiting. Only the
## screens are under test, so the case needn't be played to its end.
func _open(scene, jobs: int):
	var record := SlowReport.new()
	record.events = scene.g.influence.events
	for i in jobs:
		record.pending.append({"task": i})
	scene.g.influence = record
	scene.g.w.game_over = true
	scene.g.why_lost = {}   # worked out already: the comparisons are what's timed here
	scene.open_reveal()
	return scene.get_node("GrimReveal")

func _gone(scene) -> void:
	for i in 600:
		await process_frame
		if scene.get_node_or_null("GrimReveal") == null:
			break
		OS.delay_msec(5)
	await process_frame

func _press(key: Key) -> void:
	for down in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = key
		ev.physical_keycode = key
		ev.pressed = down
		root.push_input(ev)
		await process_frame

func _run() -> void:
	var scene = load("res://ui/main.tscn").instantiate()
	root.add_child(scene)
	for i in 6:
		await process_frame
	scene.roles_win.hide()   # the Script window would take the keys
	scene.case_view.visible = false
	var reveal = _open(scene, 6)
	reveal.show_final()
	await process_frame
	await process_frame
	check(reveal.scoring() and reveal._comparison != null, "a comparison runs behind the open reveal")
	check(scene.case_view.process_mode == Node.PROCESS_MODE_DISABLED and not scene.case_view.workshop.can_process(),
		"the case board and its Workshop timers are paused")
	# The keyboard can't reach the town behind it (Quill on #1241, Dec 22).
	check(reveal.is_ancestor_of(root.gui_get_focus_owner()), "the reveal takes the keyboard focus")
	scene.case_board_button.grab_focus()
	await _press(KEY_ENTER)
	check(not scene.case_view.visible, "Enter on a town button behind the reveal does nothing")
	await process_frame
	check(reveal.is_ancestor_of(root.gui_get_focus_owner()), "and the focus comes back")
	for i in 12:
		await _press(KEY_TAB)
		await process_frame
	check(reveal.is_ancestor_of(root.gui_get_focus_owner()), "Tab doesn't leave the focus in the town")
	scene._open_case_view()
	check(not scene.case_view.visible, "nor does the case board open any other way")
	scene.side_list.context_numbers = {"held": true}
	scene._refresh_all()
	scene._refresh_side()
	check(scene.side_list.context_numbers.has("held") and scene._refresh_after_reveal, "a refresh waits rather than using the solver")
	reveal._close()
	scene._refresh_all()
	check(scene.get_node_or_null("GrimReveal") != null and scene.side_list.context_numbers.has("held"), "and still waits after Close, while the comparison ends")
	await _gone(scene)
	check(scene.get_node_or_null("GrimReveal") == null and scene.case_view.process_mode == Node.PROCESS_MODE_INHERIT, "then the case board runs again")
	check(not scene._refresh_after_reveal and not scene.side_list.context_numbers.has("held"), "and the held refresh happens")
	check(scene.g.influence.pending.size() < 6 and scene.g.influence.pending.size() > 0, "what's left waits for the reveal to be opened again")
	# A new case under an unfinished reveal waits for the running comparison, then starts clean.
	reveal = _open(scene, 2)
	await process_frame
	await process_frame
	var old = scene.g
	scene._new_case()
	for i in 4:
		await process_frame
	check(scene.g != old and scene.get_node_or_null("GrimReveal") == null and scene.case_view.process_mode == Node.PROCESS_MODE_INHERIT,
		"a new case closes the reveal and leaves nothing paused")
	check(scene.g.influence.pending.is_empty(), "and none of the old comparisons")
	print("Reveal solver hold: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
