## The "Good townsfolk may lie" switch (docs/design/good_lies.md, section 12; Michael, Dec 24): not offered to players yet; once it is,
## off by default, remembered, kept with the case and its log, shown on the Roles sheet and in Past Cases, and never used by the
## tutorial. Nothing in the game acts on it yet.
##   godot --headless --path . --script res://tools/test_good_lies_switch.gd
extends SceneTree

const NewCaseScreen = preload("res://ui/new_case_screen.gd")
const Roles = preload("res://ui/main_roles.gd")
const CFG := "user://test_good_lies_settings.cfg"

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _frames(n: int = 4) -> void:
	for i in n:
		await process_frame

func _screen(offered: bool) -> Control:
	var s = NewCaseScreen.new()
	s.remember = true
	s.settings_path = CFG
	s.good_lies_offered = offered
	root.add_child(s)
	s.load_last()
	s.open(false)
	s.open_page("usual")
	return s

func _rule(sheet: Node) -> Node:
	return sheet.find_child("GoodLiesRule", true, false)

func _logged(g) -> int:
	return g.w.dlog.entries.filter(func(e): return e["type"] == "good_lies").size()

func _run() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(CFG))
	# Hidden from players for now.
	check(not NewCaseScreen.GOOD_LIES_READY, "not offered until good people's safety lies are in")
	var s = _screen(NewCaseScreen.GOOD_LIES_READY)
	await _frames()
	check(not s.good_lies_row.is_visible_in_tree(), "so the New Case screen doesn't show it")
	s.good_lies = true
	check(not s.chosen_good_lies(), "and no case can take it")
	s.queue_free()

	# Once it's offered.
	s = _screen(true)
	await _frames()
	check(s.good_lies_row.is_visible_in_tree() and s.good_lies_row.get_index() > s.storyteller_btns["balanced"].get_parent().get_index(), "offered, it sits under the Storyteller")
	check(not s.chosen_good_lies() and s.good_lies_btns[false].button_pressed and not s.good_lies_btns[true].button_pressed, "off by default")
	s.good_lies_btns[true].pressed.emit()
	check(s.chosen_good_lies() and s.good_lies_btns[true].button_pressed and not s.good_lies_btns[false].button_pressed, "a click turns it on")
	check(s.good_lies_btns[true].tooltip_text == Roles.GOOD_LIES_TIP, "with a tooltip saying what it means")
	s.open_preview()
	check(_rule(s.preview_box) != null, "the script's preview shows it")
	s.close_preview()
	s.save_last()
	s.queue_free()
	s = _screen(true)
	check(s.chosen_good_lies(), "the next run remembers it")
	s.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(CFG))

	# Through the game.
	var m = load("res://ui/main.tscn").instantiate()
	m.show_script_at_start = false
	root.add_child(m)
	await _frames()
	check(not m.g.w.good_lies and _logged(m.g) == 0, "a usual case plays without it, and its log says nothing of it")
	Roles.open(m)
	await _frames()
	check(_rule(m.roles_box) == null, "nor does the Roles sheet")
	m.new_case_screen.good_lies_offered = true
	m.new_case_screen.good_lies = true
	m._new_case()
	await _frames()
	check(m.g.w.good_lies and _logged(m.g) == 1, "a case started with it on keeps it, and logs it for a replay")
	Roles.open(m)
	await _frames()
	check(_rule(m.roles_box) != null and _rule(m.roles_box).text == "Good townsfolk may lie", "the Roles sheet shows it during the case")

	# Past Cases keep it (tools/test_case_archive.gd), and playing one again uses its choice rather than the screen's.
	var facts := {"seed": 12, "people": range(7), "script": m.g.w.case_script.to_dict(), "script_kind": "default", "storyteller": "balanced"}
	m._replay_case(facts)
	await _frames()
	check(not m.g.w.good_lies and m.new_case_screen.good_lies, "a case played before there was a switch is played again without it, and the screen keeps its own choice")
	m._replay_case(facts.merged({"good_lies": true}))
	await _frames()
	check(m.g.w.good_lies, "and one played with it, with it")

	# The tutorial never has it.
	m.new_case_screen.good_lies = true
	m.start_tutorial()
	await _frames(8)
	check(not m._case_override.is_empty() and not m.g.w.good_lies, "the tutorial never uses it")
	print("Good lies switch: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
