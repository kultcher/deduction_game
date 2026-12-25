## The New Case screen, at launch and from More ▸ New case: Town Population (7 / 10) →
## Script (The Usual Sinners / Dynamic open their preview, whose Play starts the case; Custom;
## Load from File…) → The Storyteller (Friendly / Balanced / Spiteful) → Start. Remembers the
## last town size, Storyteller and
## script between runs (user://settings.cfg, [new_case]): Default, Dynamic (the mode: each
## case number deals its own), or the custom or loaded script itself.
extends Control

signal start_requested(count: int, script_def, case_seed: int)
signal cancelled

const Sfx = preload("res://ui/sfx.gd")
const C = preload("res://sim/content.gd")
const UITheme = preload("res://ui/theme.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const ScriptBuilder = preload("res://sim/script_builder.gd")
const PlaytestMarks = preload("res://ui/playtest_marks.gd")
const CaseScriptEditor = preload("res://ui/script_editor.gd")
const Roles = preload("res://ui/main_roles.gd")
const Storyteller = preload("res://sim/storyteller.gd")

enum Pick { DEFAULT, LOAD, CUSTOM, DYNAMIC }

var count: int = 7
var chosen = ScriptDef.default_script()
## Dynamic is a mode, not a fixed script: each time the screen opens it deals a fresh one.
var dynamic_mode: bool = false
## The seed the case will start with. The caller sets it before `open`. A dynamic script is
## built from this same seed (as `autoplay.gd --dynamic` does), so one case number
## reproduces the whole case. Reroll picks a new seed.
var case_seed: int = 1
var seed_spin: SpinBox
var reroll_btn: Button
## Debug only: playtest marks skew dynamic scripts (ui/playtest_marks.gd).
var debug: bool = false
var marks_panel
var marks_btn: Button
var marks_label: Label
var sheet: PanelContainer
var size_opt: OptionButton
## The script choice, as buttons (Michael, Dec 7): one pressed at a time.
var usual_btn: Button
var dynamic_btn: Button
var custom_btn: Button
var load_btn: Button
## The Storyteller setting for the next case (Michael, Dec 7): one of
## Storyteller.PLAYER_SETTINGS. Impartial is internal and never offered here.
var storyteller: String = Storyteller.DEFAULT_SETTING
var storyteller_btns: Dictionary = {}
## The "Good townsfolk may lie" switch (docs/design/good_lies.md, section 12; Michael, Dec 24): off by default, and kept between runs.
## NOT OFFERED to players until good people's safety lies are in: while only evil takes claims back, a changed story would prove evil.
## Turning this on is all it takes to offer it.
const GOOD_LIES_READY = false
const GOOD_LIES_NAME = Roles.GOOD_LIES_NAME
var good_lies_offered: bool = GOOD_LIES_READY
var good_lies: bool = false
var good_lies_row: HBoxContainer
var good_lies_btns: Dictionary = {}   # false (Off) and true (On)
## Preview: the script sheet as a popup, with Back and Play (and Reroll for Dynamic).
var preview: Control
var preview_box: VBoxContainer
var preview_play: Button
var preview_dynamic: bool = false
var script_label: Label
var notes: Label
var warn_label: Label
var start_btn: Button
var cancel_btn: Button
var editor
var load_dialog: FileDialog
## Where the last choice is kept between runs. Headless runs (tests, tools) neither read nor
## write it unless a test turns `remember` on, so a run never depends on an earlier one.
var settings_path: String = "user://settings.cfg"
var remember: bool = DisplayServer.get_name() != "headless"


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim = ColorRect.new()
	dim.color = Color(0.03, 0.04, 0.07, 0.9)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var center = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	sheet = PanelContainer.new()
	sheet.custom_minimum_size = Vector2(620, 0)
	sheet.add_theme_stylebox_override("panel", UITheme.panel("paper"))
	center.add_child(sheet)
	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	sheet.add_child(v)
	v.add_child(_label("A New Case", 30, UITheme.color("red")))

	v.add_child(_label("Town population", 18, UITheme.color("ink")))
	size_opt = OptionButton.new()
	size_opt.tooltip_text = preload("res://ui/term_defs.gd").TIPS.town_size
	for n in [7, 10]:
		var cfg: Dictionary = C.SETUPS[n]
		size_opt.add_item("%d townsfolk  (%d gifts · %d minion%s · 1 demon)" % [n, cfg.town, cfg.minions, "" if cfg.minions == 1 else "s"])
		size_opt.set_item_metadata(size_opt.item_count - 1, n)
	size_opt.item_selected.connect(func(i):
		count = int(size_opt.get_item_metadata(i))
		_refresh())
	v.add_child(size_opt)

	var seed_row = HBoxContainer.new()
	seed_row.add_theme_constant_override("separation", 8)
	seed_row.add_child(_label("Case number", 18, UITheme.color("ink")))
	seed_spin = SpinBox.new()
	seed_spin.min_value = 1
	seed_spin.max_value = 999999
	seed_spin.tooltip_text = "The same number, town size and script choice deal the same case."
	seed_spin.value_changed.connect(func(val):
		case_seed = int(val)
		if dynamic_mode:
			_roll_dynamic()
		_refresh())
	seed_row.add_child(seed_spin)
	v.add_child(seed_row)

	v.add_child(_label("Script", 18, UITheme.color("ink")))
	var picks := ButtonGroup.new()
	# The name opens its preview, and the preview is the way into the case (Michael, Dec 7).
	usual_btn = _pick_button(ScriptDef.DEFAULT_NAME, picks, func(): open_preview(false))
	usual_btn.tooltip_text = PREVIEW_TIP
	v.add_child(_pick_row([usual_btn]))
	dynamic_btn = _pick_button("Dynamic", picks, func(): open_preview(true))
	dynamic_btn.tooltip_text = DYNAMIC_TIP
	v.add_child(_pick_row([dynamic_btn]))
	custom_btn = _pick_button("Custom", picks, func(): _on_script_pick(Pick.CUSTOM))
	custom_btn.tooltip_text = CUSTOM_TIP
	load_btn = Button.new()
	load_btn.text = "Load from File..."
	load_btn.tooltip_text = LOAD_TIP
	load_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	load_btn.pressed.connect(func(): _on_script_pick(Pick.LOAD))
	v.add_child(_pick_row([custom_btn, load_btn]))
	# The Storyteller (Michael, Dec 7): a row under the script, Balanced pressed by default.
	v.add_child(_label("The Storyteller", 18, UITheme.color("ink")))
	var st_group := ButtonGroup.new()
	var st_row: Array = []
	for key in Storyteller.PLAYER_SETTINGS:
		var k: String = key
		var b := _pick_button(STORYTELLER_NAMES[k], st_group, func():
			storyteller = k
			_refresh())
		b.name = "Storyteller_" + k
		b.tooltip_text = STORYTELLER_TIPS[k]
		storyteller_btns[k] = b
		st_row.append(b)
	v.add_child(_pick_row(st_row))
	good_lies_row = HBoxContainer.new()
	good_lies_row.name = "GoodLies"
	good_lies_row.add_theme_constant_override("separation", 8)
	var gl_name: Label = _label(GOOD_LIES_NAME, 18, UITheme.color("ink"))
	gl_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gl_name.mouse_filter = Control.MOUSE_FILTER_STOP
	gl_name.tooltip_text = Roles.GOOD_LIES_TIP
	good_lies_row.add_child(gl_name)
	var gl_group := ButtonGroup.new()
	for on in [false, true]:
		var choice: bool = on
		var b := _pick_button("On" if on else "Off", gl_group, func():
			good_lies = choice
			_refresh())
		b.size_flags_horizontal = Control.SIZE_FILL
		b.custom_minimum_size.x = 90
		b.tooltip_text = Roles.GOOD_LIES_TIP
		good_lies_btns[on] = b
		good_lies_row.add_child(b)
	v.add_child(good_lies_row)
	# Reroll lives on Dynamic's preview now (Michael, Dec 7).
	reroll_btn = Button.new()
	reroll_btn.text = "Reroll"
	reroll_btn.tooltip_text = REROLL_TIP
	reroll_btn.pressed.connect(func():
		case_seed = fresh_seed()
		_roll_dynamic()
		_refresh()
		if preview != null and preview.visible:
			_fill_preview())
	var marks_row = HBoxContainer.new()
	marks_row.add_theme_constant_override("separation", 8)
	marks_btn = Button.new()
	marks_btn.text = "Playtest marks…"
	marks_btn.tooltip_text = "Debug: favour, list or deal specific roles in dynamic scripts."
	marks_btn.pressed.connect(func():
		sheet.hide()
		marks_panel.open())
	marks_row.add_child(marks_btn)
	marks_label = _label("", 13, UITheme.color("ink"))
	marks_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	marks_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	marks_row.add_child(marks_label)
	v.add_child(marks_row)
	script_label = _label("", 15, UITheme.color("ink"))
	script_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(script_label)
	notes = _label("", 13, UITheme.color("ink"))
	notes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(notes)

	warn_label = _label("Starting a new case ends the current one; its board will be lost.", 13, UITheme.color("red"))
	warn_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(warn_label)
	var foot = HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 8)
	v.add_child(foot)
	cancel_btn = Button.new()
	cancel_btn.text = "Back to the case"
	cancel_btn.pressed.connect(func():
		hide()
		cancelled.emit())
	foot.add_child(cancel_btn)
	start_btn = Button.new()
	start_btn.text = "Start"
	Sfx.mark(start_btn, "commit")   # deals the case (sfx catalog §2)
	start_btn.custom_minimum_size.x = 120
	start_btn.pressed.connect(func():
		hide()
		save_last()
		start_requested.emit(count, chosen.duplicate_script(), case_seed))
	foot.add_child(start_btn)

	editor = CaseScriptEditor.new()
	editor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	editor.offset_left = 60
	editor.offset_top = 40
	editor.offset_right = -60
	editor.offset_bottom = -40
	editor.hide()
	editor.finished.connect(_on_editor_done)
	add_child(editor)

	marks_panel = PlaytestMarks.new()
	marks_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	marks_panel.offset_left = 360
	marks_panel.offset_top = 60
	marks_panel.offset_right = -360
	marks_panel.offset_bottom = -60
	marks_panel.hide()
	marks_panel.finished.connect(func():
		marks_panel.hide()
		sheet.show()
		if dynamic_mode:
			_roll_dynamic()
		_refresh())
	add_child(marks_panel)

	_build_preview()

	load_dialog = FileDialog.new()
	load_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	load_dialog.access = FileDialog.ACCESS_USERDATA
	load_dialog.filters = PackedStringArray(["*.json ; Demonologist scripts"])
	load_dialog.file_selected.connect(func(path):
		var s = ScriptDef.load_file(path)
		if s != null:
			chosen = s
			dynamic_mode = false
		_refresh())
	load_dialog.canceled.connect(_refresh)
	add_child(load_dialog)
	load_last()


## The last town size and script started, from settings_path ([new_case]). A saved script
## that no longer reads (a role removed since) falls back to Default.
func load_last() -> void:
	if not remember:
		return
	var cfg := ConfigFile.new()
	if cfg.load(settings_path) != OK:
		return
	var n: int = int(cfg.get_value("new_case", "town_size", count))
	var st: String = Storyteller.setting_key(str(cfg.get_value("new_case", "storyteller", storyteller)))
	if st in Storyteller.PLAYER_SETTINGS:
		storyteller = st
	good_lies = bool(cfg.get_value("new_case", "good_lies", false))
	if C.SETUPS.has(n):
		count = n
	match str(cfg.get_value("new_case", "script", "default")):
		"dynamic":
			dynamic_mode = true
		"custom":
			var d = cfg.get_value("new_case", "custom", {})
			var s = ScriptDef.from_dict(d) if d is Dictionary and d.has("town") else null
			if s != null and s.check(count).errors.is_empty():
				chosen = s
				dynamic_mode = false


## Keep this choice for the next run (other sections of the settings file are left alone).
func save_last() -> void:
	if not remember:
		return
	var cfg := ConfigFile.new()
	cfg.load(settings_path)
	cfg.set_value("new_case", "town_size", count)
	cfg.set_value("new_case", "storyteller", storyteller)
	if good_lies_offered:
		cfg.set_value("new_case", "good_lies", good_lies)
	var kind: String = "dynamic" if dynamic_mode else ("default" if chosen.is_default() else "custom")
	cfg.set_value("new_case", "script", kind)
	if kind == "custom":
		cfg.set_value("new_case", "custom", chosen.to_dict())
	elif cfg.has_section_key("new_case", "custom"):
		cfg.erase_section_key("new_case", "custom")
	cfg.save(settings_path)


## can_cancel: false when there is nothing to go back to. debug_on shows the playtest marks and
## applies them to dynamic scripts. from_title: opened from the title screen, so Back returns
## there and no case is abandoned (playtest release, Nov 29).
## Opened from the title screen: Back returns there, even with a case behind it (Codex on #809).
var opened_from_title: bool = false

func open(can_cancel: bool, debug_on: bool = false, from_title: bool = false) -> void:
	debug = debug_on
	opened_from_title = from_title
	cancel_btn.visible = can_cancel or from_title
	cancel_btn.text = "Back" if from_title else "Back to the case"
	warn_label.visible = can_cancel and not from_title
	editor.hide()
	marks_panel.hide()
	preview.hide()
	sheet.show()
	if dynamic_mode:
		_roll_dynamic()
	show()
	_refresh()


## A new case number. Never 0: ScriptBuilder reads seed 0 as "pick one at random".
static func fresh_seed() -> int:
	return randi() % 99999 + 1


func _roll_dynamic() -> void:
	var opts = {"seed": case_seed, "name": "Dynamic #%d" % case_seed}
	if debug:
		opts["favoured"] = marks_panel.ids("favoured")
		opts["include"] = marks_panel.ids("include")
		opts["forced"] = marks_panel.ids("forced")
	chosen = ScriptBuilder.dynamic(opts)


func _on_script_pick(pick: int) -> void:
	match pick:
		Pick.DEFAULT:
			dynamic_mode = false
			chosen = ScriptDef.default_script()
			_refresh()
		Pick.DYNAMIC:
			dynamic_mode = true
			_roll_dynamic()
			_refresh()
		Pick.LOAD:
			DirAccess.make_dir_recursive_absolute(ScriptDef.USER_DIR)
			load_dialog.current_dir = ScriptDef.USER_DIR
			load_dialog.popup_centered_ratio(0.6)
		Pick.CUSTOM:
			sheet.hide()
			editor.edit(chosen)
			editor.show()


func _on_editor_done(s) -> void:
	editor.hide()
	sheet.show()
	if s != null:
		chosen = s
		dynamic_mode = false
	_refresh()


## Whether the next case lets good people lie: never while the switch isn't offered, whatever was saved.
func chosen_good_lies() -> bool:
	return good_lies_offered and good_lies


func _refresh() -> void:
	for i in range(size_opt.item_count):
		if int(size_opt.get_item_metadata(i)) == count:
			size_opt.select(i)
	var pick: int = Pick.DYNAMIC if dynamic_mode else (Pick.DEFAULT if chosen.is_default() else Pick.CUSTOM)
	usual_btn.set_pressed_no_signal(pick == Pick.DEFAULT)
	dynamic_btn.set_pressed_no_signal(pick == Pick.DYNAMIC)
	custom_btn.set_pressed_no_signal(pick == Pick.CUSTOM)
	seed_spin.set_value_no_signal(case_seed)
	for k in storyteller_btns:
		storyteller_btns[k].set_pressed_no_signal(k == storyteller)
	good_lies_row.visible = good_lies_offered
	for on in good_lies_btns:
		good_lies_btns[on].set_pressed_no_signal(on == good_lies)
	marks_btn.get_parent().visible = debug
	var ms: String = marks_panel.summary()
	marks_label.text = ("Marks apply to dynamic scripts. " + ms) if ms != "" else "No playtest marks."
	script_label.text = "%s — %s" % [chosen.name, chosen.summary()]
	if not chosen.is_default():
		script_label.text += "\nTown: " + ", ".join(PackedStringArray(chosen.town.map(func(r): return ScriptDef.display(r))))
	var res: Dictionary = chosen.check(count)
	var lines: Array = []
	for e in res.errors:
		lines.append("✕ " + e)
	for w in res.warnings:
		lines.append("! " + w)
	notes.text = "\n".join(PackedStringArray(lines))
	notes.add_theme_color_override("font_color", UITheme.color("red") if not res.errors.is_empty() else UITheme.color("ink"))
	start_btn.disabled = not res.errors.is_empty()
	start_btn.tooltip_text = preload("res://ui/term_defs.gd").TIPS.start_blocked if start_btn.disabled else ""


func _label(t: String, size: int, col: Color) -> Label:
	var l = Label.new()
	l.text = t
	l.add_theme_font_override("font", UITheme.serif())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l


## Tooltips (approved, Michael, Dec 7).
const DYNAMIC_TIP = "A fresh script each case, built from every gift, minion and demon."
const CUSTOM_TIP = "Choose the roles yourself."
const LOAD_TIP = "Play a script saved from the editor."
const REROLL_TIP = "Deal another case: a new case number, and the dynamic script built from it."
const PREVIEW_TIP = "See this script's roles before you play."
## The Storyteller's names and tooltips (Michael, Dec 7: approved; Balanced in his words).
const STORYTELLER_NAMES = {"friendly": "Friendly", "balanced": "Balanced", "spiteful": "Spiteful"}
const STORYTELLER_TIPS = {
	"friendly": "The Storyteller is on the town's side: its close calls go good's way, all case long.",
	"balanced": "The Storyteller presents a curated but fair challenge, ensuring evil isn't too easily defeated but helping good if they are struggling.",
	"spiteful": "The Storyteller is against the town: its close calls go evil's way, all case long.",
}


func _pick_button(text: String, group: ButtonGroup, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.toggle_mode = true
	b.button_group = group
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(on_press)
	return b


func _pick_row(buttons: Array) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	for b in buttons:
		row.add_child(b)
	return row


## The script sheet as a popup over the screen, as Roles shows it in play, with the script's
## name on top; Back closes it, Play starts the case with this script as shown.
func _build_preview() -> void:
	preview = Control.new()
	preview.name = "ScriptPreview"
	preview.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preview.mouse_filter = Control.MOUSE_FILTER_STOP
	preview.hide()
	add_child(preview)
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.04, 0.07, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preview.add_child(dim)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UITheme.panel("paper"))
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 80
	panel.offset_right = -80
	panel.offset_top = 30
	panel.offset_bottom = -30
	preview.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	preview_box = VBoxContainer.new()
	preview_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_box.add_theme_constant_override("separation", 10)
	scroll.add_child(preview_box)
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 8)
	v.add_child(foot)
	var back := Button.new()
	back.text = "Back"
	back.pressed.connect(close_preview)
	foot.add_child(back)
	foot.add_child(reroll_btn)
	preview_play = Button.new()
	preview_play.text = "Play"
	preview_play.custom_minimum_size.x = 120
	preview_play.pressed.connect(_play_preview)
	foot.add_child(preview_play)


## Preview The Usual Sinners, or Dynamic (as the current case number deals it).
func open_preview(dynamic: bool) -> void:
	preview_dynamic = dynamic
	if dynamic:
		dynamic_mode = true
		_roll_dynamic()
	else:
		dynamic_mode = false
		chosen = ScriptDef.default_script()
	_refresh()
	_fill_preview()
	# The setup underneath hides while the preview is up, so neither the mouse nor the keyboard
	# can change the choice behind the sheet (Codex on #815).
	sheet.hide()
	preview.show()
	if not preview_play.disabled:
		preview_play.grab_focus()


func close_preview() -> void:
	preview.hide()
	sheet.show()


func _fill_preview() -> void:
	for ch in preview_box.get_children():
		preview_box.remove_child(ch)
		ch.queue_free()
	var minions: int = int(C.SETUPS.get(count, {"minions": 1}).minions)
	Roles.build_sheet(preview_box, chosen, count, minions, null, false, chosen_good_lies())
	var title = preview_box.find_child("ScriptName", true, false)
	if title != null:
		title.text = preview_title(str(chosen.name), case_seed, count)
	reroll_btn.visible = preview_dynamic
	preview_play.disabled = start_btn.disabled


## The preview's heading: the script, the case number and the town size, as in "The Usual
## Sinners #13809 (10 townsfolk)" (Michael, Dec 19). A dynamic script's name already
## carries its number.
static func preview_title(script_name: String, case_seed: int, town: int) -> String:
	var numbered: String = script_name if "#" in script_name else "%s #%d" % [script_name, case_seed]
	return "%s (%d townsfolk)" % [numbered, town]


func _play_preview() -> void:
	if start_btn.disabled:
		return
	close_preview()
	start_btn.pressed.emit()
