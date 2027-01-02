## The New Case flow (Michael, Dec 26): Script Select's cards, then the picked script's setup page, with Dynamic's experimental roles and Demon
## count and Custom's editor and Load from File. "See the script" opens the sheet with its name on top, whose Play starts the case (Back, and
## Reroll for Dynamic).
##   godot --headless --path . --script res://tools/test_new_case_scripts.gd
extends SceneTree

const NewCaseScreen = preload("res://ui/new_case_screen.gd")
const ScriptDef = preload("res://sim/script_def.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	call_deferred("_run")

func _frames(n: int = 3) -> void:
	for i in range(n):
		await process_frame

func _header(box: Node) -> String:
	var t = box.find_child("ScriptName", true, false)
	return t.text if t != null else ""

func _run() -> void:
	check(ScriptDef.default_script().name == "The Usual Sinners", "the default script is The Usual Sinners")
	var ncs = NewCaseScreen.new()
	root.add_child(ncs)
	ncs.case_seed = 4242
	ncs.open(false, false, true)
	await _frames()
	# Script Select comes first: the scripts as cards, in Michael's order (Dec 26).
	check(ncs.select.visible and not ncs.sheet.visible, "New Case opens on Script Select")
	var titles: Array = ncs.select.find_children("Card_*", "Button", true, false).map(func(c): return c.title)
	check(titles == [ScriptDef.STARTER_NAME, "The Usual Sinners", "Dynamic", "Custom"], "four cards, the one to play after the tutorial first (%s)" % str(titles))
	check(ncs.select.cards.values().all(func(c): return not c.disabled), "and every one can be picked")
	check(ncs.select.cards.usual.has_focus(), "the keyboard starts on the script played last")
	check(ncs.select.back_btn.text == "Back" and ncs.select.back_btn.visible, "with a way back to the title")

	# However narrow the window, all four cards are on it (Limner, Dec 26: 1280x800 at 150% ran off both sides).
	for wide in [853.0, 1280.0, 1920.0]:
		var narrow = preload("res://ui/script_select.gd").new()
		var frame := Control.new()
		root.add_child(frame)
		frame.size = Vector2(wide, wide * 0.6)
		frame.add_child(narrow)
		await _frames()
		var row: Array = narrow.find_children("Card_*", "Button", true, false).map(func(c): return c.get_global_rect())
		check(row.size() == 4 and row[0].position.x >= 0.0 and row[3].end.x <= wide, "the four cards fit a space %d wide (%d to %d)" % [wide, row[0].position.x, row[3].end.x])
		frame.queue_free()

	# Each card's town sizes and role counts (Michael, Dec 26), counted from the scripts.
	var said := func(id: String) -> String:
		var f: Dictionary = ncs.select.cards[id].foot
		return f.sizes + " | " + (f.note if f.has("note") else " ".join(PackedStringArray(f.roles.map(func(r): return r[0]))))
	check(said.call("usual") == "Townsfolk: 7 or 10 | 15 gifts 4 burdens 4 minions 1 demon", "The Usual Sinners' card (%s)" % said.call("usual"))
	check(said.call("starter") == "Townsfolk: 7 | 10 gifts 2 burdens 2 minions 1 demon", "the first script's (%s)" % said.call("starter"))
	check(said.call("dynamic") == said.call("usual"), "Dynamic's (%s)" % said.call("dynamic"))
	check(said.call("custom") == "Townsfolk: 7 or 10 | Possible roles: up to you", "Custom's, with no script made yet (%s)" % said.call("custom"))
	ncs.custom_script = ScriptDef.starter_script()
	ncs.custom_script.town_sizes = []
	ncs.open_select()
	check(said.call("custom") == "Townsfolk: 7 or 10 | 10 gifts 2 burdens 2 minions 1 demon", "and with one, that script's (%s)" % said.call("custom"))
	ncs.custom_script = null

	# The first script (Michael, Dec 26): always seven townsfolk, whatever size the player likes for the others.
	ncs.count = 10
	ncs.select.cards.starter.pressed.emit()
	await _frames()
	check(ncs.title_label.text == ScriptDef.STARTER_NAME and ncs.chosen.is_starter(), "the first card opens its own page")
	check(not ncs.size_opt.is_visible_in_tree() and ncs.size_fixed.is_visible_in_tree() and ncs.size_fixed.text.begins_with("7 townsfolk"), "the population is shown, fixed at seven (%s)" % ncs.size_fixed.text)
	check(ncs.notes.text == "" and not ncs.start_btn.disabled, "no advice about its short list, and it can start (%s)" % ncs.notes.text)
	ncs.preview_btn.pressed.emit()
	await _frames()
	check(_header(ncs.preview_box) == "%s #4242 (7 townsfolk)" % ScriptDef.STARTER_NAME, "its sheet says seven too (%s)" % _header(ncs.preview_box))
	ncs.close_preview()
	var sent: Array = []
	var note := func(n, s, _sd): sent.append([n, s.is_starter()])
	ncs.start_requested.connect(note)
	ncs.start_btn.pressed.emit()
	ncs.start_requested.disconnect(note)
	check(sent == [[7, true]] and ncs.count == 10, "it starts with seven, and the player's own ten is kept (%s, %d)" % [sent, ncs.count])
	ncs.open(false, false, true)
	await _frames()
	check(ncs.select.cards.starter.has_focus(), "opened again, the keyboard is on it")
	ncs.count = 7

	# The Usual Sinners' page: the shared fields only.
	ncs.select.cards.usual.pressed.emit()
	await _frames()
	check(ncs.sheet.visible and not ncs.select.visible and ncs.title_label.text == "The Usual Sinners", "picking a card opens its setup page")
	check(ncs.seed_spin.is_visible_in_tree() and ncs.size_opt.is_visible_in_tree() and ncs.storyteller_btns["balanced"].is_visible_in_tree()
		and ncs.seed_spin.global_position.y < ncs.size_opt.global_position.y and ncs.size_opt.global_position.y < ncs.storyteller_btns["balanced"].global_position.y,
		"case number, town population, the Storyteller, in that order")
	check(not ncs.dynamic_box.is_visible_in_tree() and not ncs.custom_box.is_visible_in_tree() and not ncs.page_reroll.is_visible_in_tree(), "and nothing of Dynamic's or Custom's")
	ncs.preview_btn.pressed.emit()
	await _frames()
	check(ncs.preview.visible and _header(ncs.preview_box) == "The Usual Sinners #4242 (%d townsfolk)" % ncs.count, "See the script shows the sheet under the script's name, number and town size (Michael, Dec 19) (%s)" % _header(ncs.preview_box))
	check(ncs.preview_box.find_child("ScriptSections", true, false) != null and not ncs.reroll_btn.visible, "the sheet's sections, and no Reroll for a fixed script")
	check(not ncs.sheet.visible, "the setup behind hides while the preview is up, so nothing behind it can be reached (Codex on #815)")
	var back: Button = null
	for b in ncs.preview.find_children("*", "Button", true, false):
		if b.text == "Back":
			back = b
	back.pressed.emit()
	check(not ncs.preview.visible and ncs.visible and ncs.sheet.visible, "Back closes the preview and shows the setup again")
	ncs.cancel_btn.pressed.emit()
	await _frames()
	check(ncs.select.visible and not ncs.sheet.visible and ncs.visible, "Back on the setup page returns to the cards")

	# Custom's page: its editor and Load from File.
	ncs.select.cards.custom.pressed.emit()
	await _frames()
	check(ncs.title_label.text == "Custom" and ncs.edit_btn.is_visible_in_tree() and ncs.load_btn.is_visible_in_tree() and not ncs.dynamic_box.is_visible_in_tree(), "Custom's page holds the editor and Load from File")
	ncs.edit_btn.pressed.emit()
	await _frames()
	check(ncs.editor.visible and not ncs.sheet.visible, "Edit script opens the editor")
	ncs.editor.finished.emit(null)
	check(ncs.sheet.visible and not ncs.editor.visible, "and leaving it comes back to the page")
	ncs.cancel_btn.pressed.emit()

	# Dynamic's page: Reroll, the experimental roles and the Demon count.
	ncs.select.cards.dynamic.pressed.emit()
	await _frames()
	check(ncs.dynamic_box.is_visible_in_tree() and ncs.page_reroll.is_visible_in_tree() and not ncs.custom_box.is_visible_in_tree(), "Dynamic's page has its own choices, and Reroll by the case number")
	var boxes: Dictionary = ncs.experimental_boxes
	check(boxes.values().map(func(b): return b.text) == ["Townsfolk", "Burdens", "Minions", "Demons"] and boxes.values().all(func(b): return not b.button_pressed), "four kinds of experimental role, none allowed at first")
	check(boxes.secrets.disabled and not boxes.town.disabled and not boxes.minions.disabled and not boxes.demons.disabled, "Burdens greyed out for now")
	check(ncs.demon_opt.disabled and ncs.demon_opt.item_count == 3 and ncs.demon_opt.selected == 0, "the Demon count is 1, up to 3, greyed out for now")
	check(ncs.dynamic_box.find_child("ExperimentalHelp", true, false).tooltip_text == ncs.EXPERIMENTAL_TIP, "the ? says what experimental means")
	ncs.preview_btn.pressed.emit()
	await _frames()
	var first: String = _header(ncs.preview_box)
	check(first == "Dynamic #4242 (%d townsfolk)" % ncs.count and ncs.reroll_btn.visible, "Dynamic's sheet shows this number's draw, with Reroll (%s)" % first)
	check(ncs.preview_box.find_child("ExperimentalAllowed", true, false) == null, "and nothing about experimental roles when none are allowed")
	ncs.close_preview()
	boxes.minions.button_pressed = true
	check(ncs.experimental.minions and not ncs.experimental.town, "ticking Minions allows them alone")
	ncs.preview_btn.pressed.emit()
	await _frames()
	var allowed = ncs.preview_box.find_child("ExperimentalAllowed", true, false)
	check(allowed != null and allowed.text == "Experimental roles allowed: Minions", "the sheet then says so beside the case number, since both are needed to deal the script again")
	ncs.reroll_btn.pressed.emit()
	await _frames()
	check(_header(ncs.preview_box) == "Dynamic #%d (%d townsfolk)" % [ncs.case_seed, ncs.count] and ncs.case_seed != 4242, "Reroll redraws and the sheet follows (%s)" % _header(ncs.preview_box))

	# Play starts the case with the script as shown.
	var got: Array = []
	ncs.start_requested.connect(func(n, s, sd): got.append([n, s, sd]))
	ncs.preview_play.pressed.emit()
	await _frames()
	check(got.size() == 1 and got[0][1].name == "Dynamic #%d" % ncs.case_seed and got[0][2] == ncs.case_seed and not ncs.visible, "Play starts that very script")
	ncs.queue_free()

	# The Storyteller (Michael, Dec 7): Friendly, Balanced, Spiteful, Balanced by default; no
	# Impartial; remembered between runs, older keys read as their new names.
	var st = NewCaseScreen.new()
	root.add_child(st)
	st.open(false, false, true)
	await _frames()
	var names: Array = st.storyteller_btns.keys().map(func(k): return st.storyteller_btns[k].text)
	check(names == ["Friendly", "Balanced", "Spiteful"] and st.storyteller == "balanced" and st.storyteller_btns["balanced"].button_pressed,
		"three Storyteller options, Balanced pressed by default (%s)" % str(names))
	check(not st.storyteller_btns.has("impartial") and st.find_children("*", "Button", true, false).all(func(b): return b.text != "Impartial"), "Impartial isn't offered")
	check(st.storyteller_btns["balanced"].tooltip_text.begins_with("The Storyteller presents a curated but fair challenge"), "Balanced carries Michael's tooltip")
	st.storyteller_btns["spiteful"].pressed.emit()
	await _frames()
	check(st.storyteller == "spiteful" and st.storyteller_btns["spiteful"].button_pressed and not st.storyteller_btns["balanced"].button_pressed, "pressing Spiteful chooses it")
	var cfg_path := "user://test_storyteller_settings.cfg"
	st.settings_path = cfg_path
	st.remember = true
	st.save_last()
	var cfg := ConfigFile.new()
	cfg.load(cfg_path)
	check(str(cfg.get_value("new_case", "storyteller", "")) == "spiteful", "the choice is saved under its new key")
	for pair in [["favours_good", "friendly"], ["neutral", "balanced"], ["impartial", "balanced"]]:
		cfg.set_value("new_case", "storyteller", pair[0])
		cfg.save(cfg_path)
		st.storyteller = "balanced"
		st.load_last()
		check(st.storyteller == pair[1], "a saved %s loads as %s (%s)" % [pair[0], pair[1], st.storyteller])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(cfg_path))
	st.queue_free()

	# The first script is recommended until the player has won a real case (Michael, Dec 26), and stays so however Past Cases change.
	var won = NewCaseScreen.new()
	root.add_child(won)
	won.settings_path = cfg_path
	won.progress_path = "user://test_new_case_progress/progress.cfg"
	won.archive_dir = "user://test_new_case_progress/archive"
	won.remember = true
	won.open(false, false, true)
	check(won.select.cards.starter.badge == "Recommended" and won.select.cards.usual.badge == "", "before a win, the first script is recommended, and only that one")
	won.note_win()
	won.open(false, false, true)
	check(won.select.cards.starter.badge == "", "after a win, no more")
	won.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_new_case_progress/progress.cfg"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_new_case_progress"))

	# In play, the Roles sheet carries the script's name too.
	var scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	root.add_child(scene)
	await _frames(4)
	preload("res://ui/main_roles.gd").open(scene)
	await _frames()
	check(_header(scene.roles_box).begins_with(scene.g.w.case_script.name), "the in-game script sheet opens with the script's name (%s)" % _header(scene.roles_box))
	# Start a case with Friendly chosen: the game carries it.
	scene.new_case_screen.storyteller = "friendly"
	scene._new_case()
	await _frames(4)
	check(scene.g.storyteller_setting == "friendly" and scene.g.w.storyteller_setting == "friendly", "a case started from the screen takes its Storyteller setting (%s)" % scene.g.storyteller_setting)
	scene.queue_free()
	print("New case scripts: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
