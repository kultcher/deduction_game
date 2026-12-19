## The New Case screen's script choice as buttons (Michael, Dec 7): The Usual Sinners and Dynamic
## open their preview, the script sheet with its name on top, whose Play starts the case (Back,
## and Reroll for Dynamic); Custom and Load from File... as before.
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
	check(ncs.usual_btn.text == "The Usual Sinners" and ncs.dynamic_btn.text == "Dynamic" and ncs.custom_btn.text == "Custom" and ncs.load_btn.text == "Load from File...",
		"four script buttons, named as Michael set them")
	check(ncs.find_children("*", "Button", true, false).all(func(b): return b.text != "Preview") and ncs.custom_btn.get_parent() == ncs.load_btn.get_parent(),
		"no separate Preview buttons; Custom and Load share the third row")
	check(ncs.find_children("*", "Button", true, false).all(func(b): return b.text != "Edit…"), "no Edit button on the screen")
	check(ncs.usual_btn.button_pressed and not ncs.dynamic_btn.button_pressed, "The Usual Sinners is chosen at first")

	# Clicking The Usual Sinners opens its preview: the sheet with its name on top, Back and Play.
	ncs.usual_btn.pressed.emit()
	await _frames()
	check(ncs.preview.visible and _header(ncs.preview_box) == "The Usual Sinners #4242 (%d townsfolk)" % ncs.count, "Preview shows the sheet under the script's name, number and town size (Michael, Dec 19) (%s)" % _header(ncs.preview_box))
	check(ncs.preview_box.find_child("ScriptSections", true, false) != null and not ncs.reroll_btn.visible, "the sheet's sections, and no Reroll for a fixed script")
	check(not ncs.sheet.visible, "the setup behind hides while the preview is up, so nothing behind it can be reached (Codex on #815)")
	var back: Button = null
	for b in ncs.preview.find_children("*", "Button", true, false):
		if b.text == "Back":
			back = b
	back.pressed.emit()
	check(not ncs.preview.visible and ncs.visible and ncs.sheet.visible, "Back closes the preview and shows the setup again")

	# Clicking Dynamic: its draw for the case number, and Reroll deals another.
	ncs.dynamic_btn.pressed.emit()
	await _frames()
	var first: String = _header(ncs.preview_box)
	check(first == "Dynamic #4242 (%d townsfolk)" % ncs.count and ncs.reroll_btn.visible and ncs.dynamic_btn.button_pressed, "Dynamic's preview shows this number's draw, with Reroll (%s)" % first)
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

	# In play, the Roles sheet carries the script's name too.
	var scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	root.add_child(scene)
	await _frames(4)
	preload("res://ui/main_roles.gd").open(scene)
	await _frames()
	check(_header(scene.roles_box) == scene.g.w.case_script.name, "the in-game script sheet opens with the script's name (%s)" % _header(scene.roles_box))
	# Start a case with Friendly chosen: the game carries it.
	scene.new_case_screen.storyteller = "friendly"
	scene._new_case()
	await _frames(4)
	check(scene.g.storyteller_setting == "friendly" and scene.g.w.storyteller_setting == "friendly", "a case started from the screen takes its Storyteller setting (%s)" % scene.g.storyteller_setting)
	scene.queue_free()
	print("New case scripts: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
