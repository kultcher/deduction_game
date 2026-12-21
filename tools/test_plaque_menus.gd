## Menus as plaque buttons (Michael, Nov 28, item 4): "More ▾" and the case board's filters
## open as a themed panel of buttons like the dialogue options, not bare text on a grey box.
##   godot --headless --path . --script res://tools/test_plaque_menus.gd
extends SceneTree

const ColumnMenus = preload("res://ui/column_menus.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	call_deferred("_run")

func _frames(n: int = 4) -> void:
	for i in range(n):
		await process_frame

func _buttons(menu: PopupMenu) -> Array:
	var panel = menu.get_meta("column_popup") if menu.has_meta("column_popup") else null
	if not is_instance_valid(panel):
		return []
	return panel.find_children("*", "Button", true, false)

func _run() -> void:
	var scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	scene.pacing_enabled = false
	root.add_child(scene)
	await _frames()
	var more: MenuButton = scene.find_children("*", "MenuButton", true, false).filter(func(b): return b.text.begins_with("More"))[0]
	var mp: PopupMenu = more.get_popup()
	more.show_popup()
	await _frames()
	var panel = mp.get_meta("column_popup") if mp.has_meta("column_popup") else null
	check(ColumnMenus.is_open(mp) and not mp.visible, "More opens as a panel of buttons, not the bare menu")
	check(is_instance_valid(panel) and panel.theme == scene.theme, "and the panel wears the screen's theme (plaques, not the engine's grey)")
	var entries: int = 0
	for i in range(mp.item_count):
		if not mp.is_item_separator(i):
			entries += 1
	check(_buttons(mp).size() == entries, "one button per entry (%d of %d)" % [_buttons(mp).size(), entries])
	# The build is a small footnote at the bottom right, not a greyed entry (Michael, Dec 20).
	var note: Label = panel.find_child("Footnote", true, false) if is_instance_valid(panel) else null
	var label: String = preload("res://ui/game_settings.gd").version_label()
	check(label == "" or (note != null and note.text == label and note.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT), "the build sits as a footnote under More's entries (%s)" % label)
	# Clicking More again while its panel is open closes it, not a flicker closed and open
	# again (Michael, Dec 19). The click lands on the button: the panel closes on the press
	# outside it, then the button's own press arrives.
	if is_instance_valid(panel):
		panel.hide()
	more.show_popup()
	await _frames()
	check(not ColumnMenus.is_open(mp), "clicking More while it's open closes it, rather than reopening it")
	await create_timer(ColumnMenus.RECLICK_MS / 1000.0 + 0.1).timeout
	more.show_popup()
	await _frames()
	check(ColumnMenus.is_open(mp), "and a later click opens it again")
	# A slow or held click on the button (playtest 35941, U1/U2): the panel closes on the press,
	# the button's press arrives well past the quick-reclick window, and it still only closes.
	# Headless has no pointer to put on the button, so the close is marked as the button's own.
	panel = mp.get_meta("column_popup") if mp.has_meta("column_popup") else null
	if is_instance_valid(panel):
		panel.hide()
	mp.set_meta("column_closed_on_button", Time.get_ticks_msec())
	await create_timer(ColumnMenus.RECLICK_MS / 1000.0 + 0.2).timeout
	more.show_popup()
	await _frames()
	check(not ColumnMenus.is_open(mp), "a held click on the button while it's open still closes it")
	more.show_popup()
	await _frames()
	check(ColumnMenus.is_open(mp), "and the next click opens it")
	# Escape with the pointer resting on the button isn't a click (Codex on #1212): with no mouse
	# button held, the close isn't the button's, so the next click opens it.
	check(not ColumnMenus.mouse_down() and not ColumnMenus.closed_on_button(mp), "with no mouse button held, a close isn't the button's click")
	ColumnMenus.close(mp)
	await _frames()

	scene._open_case_view()
	await _frames()
	var cv = scene.case_view
	var pm: PopupMenu = cv.person_menu.get_popup()
	cv.person_menu.show_popup()
	await _frames()
	var people: Array = _buttons(pm)
	check(ColumnMenus.is_open(pm) and people.size() == pm.item_count, "the board's People filter opens as buttons too (%d)" % people.size())
	if not people.is_empty():
		people[0].pressed.emit()
		await _frames(2)
		check(pm.is_item_checked(0) and people[0].button_pressed and people[0].text.begins_with("☑"), "pressing one ticks it, and it turns red")
		check(people.size() < 2 or people[1].text.begins_with("☐"), "an unticked one shows an empty box, so it reads as a setting")
	scene.queue_free()
	print("Plaque menus: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
