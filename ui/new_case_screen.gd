## A new case, at launch and from More ▸ New case, in two pages (Michael, Dec 26). Script Select shows each script as a large card
## (ui/script_select.gd). Picking one opens its setup page here: Case number → Town population → The Storyteller → Start, with what only that script
## needs: Dynamic's experimental roles and Demon count, Custom's editor and Load from File. "See the script" opens its sheet, whose Play also starts.
## Remembers the last choices between runs (user://settings.cfg, [new_case]): Dynamic as a mode, since each case number deals its own, and the last
## custom script whole.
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
const PlayerProfile = preload("res://ui/player_profile.gd")
const CaseArchive = preload("res://ui/archive/case_archive.gd")
const ScriptSelect = preload("res://ui/script_select.gd")

var count: int = 7
var chosen = ScriptDef.default_script()
## Dynamic is a mode, not a fixed script: each time the screen opens it deals a fresh one.
var dynamic_mode: bool = false
## Custom's page is up, or was when the last case started (`page`).
var custom_mode: bool = false
## The last script made or loaded for Custom, kept while others are played.
var custom_script = null
## Dynamic's own choices (Michael, Dec 26). Which kinds of experimental role it may draw; burdens have none yet.
var experimental: Dictionary = {"town": false, "secrets": false, "minions": false, "demons": false}
const EXPERIMENTAL_KINDS = [["town", "Townsfolk"], ["secrets", "Burdens"], ["minions", "Minions"], ["demons", "Demons"]]
const EXPERIMENTAL_NOT_YET = ["secrets"]
## How many kinds of Demon a dynamic script may list. Shown but not offered yet: always 1 for now.
const DEMON_COUNT_READY = false
const MOST_DEMONS = 3
var demon_count: int = 1
## The seed the case will start with. The caller sets it before `open`. A dynamic script is
## built from this same seed (as `autoplay.gd --dynamic` does), so one case number
## reproduces the whole case. Reroll picks a new seed.
var case_seed: int = 1
var seed_spin: SpinBox
var reroll_btn: Button      # on the sheet
var page_reroll: Button     # on the setup page
## Debug only: playtest marks skew dynamic scripts (ui/playtest_marks.gd).
var debug: bool = false
var marks_panel
var marks_btn: Button
var marks_label: Label
var sheet: PanelContainer
var size_opt: OptionButton
var size_fixed: Label      # in its place when the script has one town size
var select: ScriptSelect
var title_label: Label
var dynamic_box: VBoxContainer
var experimental_boxes: Dictionary = {}
var demon_opt: OptionButton
var custom_box: HBoxContainer
var edit_btn: Button
var load_btn: Button
var preview_btn: Button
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
	dim.color = ScriptSelect.GROUND   # both pages on the same dark ground (Michael, Dec 26)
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
	title_label = _label("", 36, UITheme.color("red"))
	title_label.name = "PageTitle"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER   # clear of the frame's corner leaves
	title_label.add_theme_font_override("font", UITheme.headline_font())
	v.add_child(title_label)
	var seed_row = HBoxContainer.new()
	seed_row.add_theme_constant_override("separation", 8)
	seed_row.add_child(_label("Case number", 18, UITheme.color("ink")))
	seed_spin = SpinBox.new()
	seed_spin.min_value = 1
	seed_spin.max_value = 999999
	seed_spin.tooltip_text = "The same number, town size and script choices deal the same case."
	seed_spin.value_changed.connect(func(val):
		case_seed = int(val)
		if dynamic_mode:
			_roll_dynamic()
		_refresh())
	seed_row.add_child(seed_spin)
	# Reroll sits by the number it changes, and on Dynamic's sheet (Michael, Dec 7).
	page_reroll = _reroll_button()
	seed_row.add_child(page_reroll)
	v.add_child(seed_row)

	v.add_child(_label("Town population", 18, UITheme.color("ink")))
	size_opt = OptionButton.new()
	size_opt.tooltip_text = preload("res://ui/term_defs.gd").TIPS.town_size
	for n in [7, 10]:
		size_opt.add_item(size_text(n))
		size_opt.set_item_metadata(size_opt.item_count - 1, n)
	size_opt.item_selected.connect(func(i):
		count = int(size_opt.get_item_metadata(i))
		_refresh())
	v.add_child(size_opt)
	size_fixed = _label("", 18, UITheme.color("ink"))
	size_fixed.name = "FixedSize"
	v.add_child(size_fixed)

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
	reroll_btn = _reroll_button()
	_build_dynamic(v)
	_build_custom(v)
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
	cancel_btn.text = "Back"
	cancel_btn.pressed.connect(open_select)
	foot.add_child(cancel_btn)
	preview_btn = Button.new()
	preview_btn.text = "See the script"
	preview_btn.tooltip_text = PREVIEW_TIP
	preview_btn.pressed.connect(open_preview)
	foot.add_child(preview_btn)
	start_btn = Button.new()
	start_btn.text = "Start"
	Sfx.mark(start_btn, "commit")   # deals the case (sfx catalog §2)
	start_btn.custom_minimum_size.x = 120
	start_btn.pressed.connect(func():
		if not (before_start.is_valid() and before_start.call(_start)):
			_start())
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
			_use_custom(s)
		_refresh())
	load_dialog.canceled.connect(_refresh)
	add_child(load_dialog)
	select = ScriptSelect.new()
	select.picked.connect(open_page)
	select.back_pressed.connect(func():
		hide()
		cancelled.emit())
	add_child(select)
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
	var exp = cfg.get_value("new_case", "experimental", {})
	for k in experimental:
		experimental[k] = exp is Dictionary and bool(exp.get(k, false)) and not k in EXPERIMENTAL_NOT_YET
	var d = cfg.get_value("new_case", "custom", {})
	var s = ScriptDef.from_dict(d) if d is Dictionary and d.has("town") else null
	if s != null and s.check(town_for(s)).errors.is_empty():
		custom_script = s
	match str(cfg.get_value("new_case", "script", "default")):
		"dynamic":
			dynamic_mode = true
		"custom":
			if custom_script != null:
				_use_custom(custom_script)
		"starter":
			chosen = ScriptDef.starter_script()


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
	var kind: String = {"dynamic": "dynamic", "usual": "default", "starter": "starter"}.get(page(), "custom")
	cfg.set_value("new_case", "script", kind)
	cfg.set_value("new_case", "experimental", experimental)
	if kind == "custom":
		custom_script = chosen
	if custom_script != null:   # kept while other scripts are played, so Custom's card opens on it
		cfg.set_value("new_case", "custom", custom_script.to_dict())
	cfg.save(settings_path)


## can_cancel: false when there is nothing to go back to. debug_on shows the playtest marks and
## applies them to dynamic scripts. from_title: opened from the title screen, so Back returns
## there and no case is abandoned (playtest release, Nov 29).
## Opened from the title screen: Back returns there, even with a case behind it (Codex on #809).
var opened_from_title: bool = false

func open(can_cancel: bool, debug_on: bool = false, from_title: bool = false) -> void:
	debug = debug_on
	opened_from_title = from_title
	can_leave = can_cancel or from_title
	warn_label.visible = can_cancel and not from_title
	if dynamic_mode:
		_roll_dynamic()
	show()
	open_select()
	_refresh()


## Asked as Start is pressed, with what starting does. True: it has something to say first, and will call that itself (ui/first_case.gd).
var before_start: Callable

func _start() -> void:
	hide()
	save_last()
	start_requested.emit(town(), chosen.duplicate_script(), case_seed)


## Whether there's anything behind this screen to go back to.
var can_leave: bool = false

## Which script's page is up, or was last: its card's id.
func page() -> String:
	if dynamic_mode:
		return "dynamic"
	if custom_mode:
		return "custom"
	return "usual" if chosen.is_default() else ("starter" if chosen.is_starter() else "custom")


## The town this case will have: the player's choice, unless the script is made for one size only (Michael, Dec 26: the first script is always seven).
## Their choice is kept for the other scripts.
func town() -> int:
	return town_for(chosen)

func town_for(s) -> int:
	if s.town_sizes.is_empty() or count in s.town_sizes:
		return count
	var real: Array = s.town_sizes.filter(func(n): return C.SETUPS.has(n))
	return real[0] if not real.is_empty() else count   # none the game has: check() says so, and it can't start (Codex on #1513)


static func size_text(n: int) -> String:
	var cfg: Dictionary = C.SETUPS[n]
	return "%d townsfolk  (%d gifts · %d minion%s · 1 demon)" % [n, cfg.town, cfg.minions, "" if cfg.minions == 1 else "s"]


## Whether this player has ever won a case, the tutorial's aside: the first script is recommended until then (Michael, Dec 26). It has a file of its
## own in the profile, so clearing Past Cases doesn't bring the tag back; a win from before that file counts through Past Cases.
var progress_path: String = PlayerProfile.folder("progress.cfg")
var archive_dir: String = CaseArchive.default_dir()

func has_won() -> bool:
	if not remember:
		return false
	var cfg := ConfigFile.new()
	cfg.load(progress_path)
	if not cfg.has_section_key("cases", "won"):
		cfg.set_value("cases", "won", CaseArchive.list(archive_dir).cases.any(func(c): return c.won))
		_save_progress(cfg)
	return bool(cfg.get_value("cases", "won"))


## The main screen calls this when a case that isn't the tutorial's is won.
func note_win() -> void:
	if not remember:
		return
	var cfg := ConfigFile.new()
	cfg.load(progress_path)
	if not bool(cfg.get_value("cases", "won", false)):
		cfg.set_value("cases", "won", true)
		_save_progress(cfg)


func _save_progress(cfg: ConfigFile) -> void:
	DirAccess.make_dir_recursive_absolute(progress_path.get_base_dir())
	cfg.save(progress_path)


## Page one: the scripts as cards.
func open_select() -> void:
	for c in [editor, marks_panel, preview, sheet]:
		c.hide()
	select.open(page(), can_leave, "Back" if opened_from_title else "Back to the case",
		{"starter": ScriptDef.starter_script(), "usual": ScriptDef.default_script(), "dynamic": _dynamic_script(), "custom": custom_script}, not has_won())


## Page two: one script's setup.
func open_page(id: String) -> void:
	dynamic_mode = id == "dynamic"
	custom_mode = id == "custom"
	match id:
		"dynamic":
			_roll_dynamic()
		"custom":
			chosen = custom_script if custom_script != null else ScriptDef.default_script()
		"starter":
			chosen = ScriptDef.starter_script()
		_:
			chosen = ScriptDef.default_script()
	select.hide()
	sheet.show()
	_refresh()
	if not start_btn.disabled:
		start_btn.grab_focus.call_deferred()


func _use_custom(s) -> void:
	chosen = s
	custom_script = s
	dynamic_mode = false
	custom_mode = true


## A new case number. Never 0: ScriptBuilder reads seed 0 as "pick one at random".
static func fresh_seed() -> int:
	return randi() % 99999 + 1


func _roll_dynamic() -> void:
	chosen = _dynamic_script()


func _dynamic_script():
	var opts = {"seed": case_seed, "name": "Dynamic #%d" % case_seed, "experimental": experimental.keys().filter(func(k): return experimental[k]), "demons": demon_count}
	if debug:
		opts["favoured"] = marks_panel.ids("favoured")
		opts["include"] = marks_panel.ids("include")
		opts["forced"] = marks_panel.ids("forced")
	return ScriptBuilder.dynamic(opts)


func _reroll_button() -> Button:
	var b := Button.new()
	b.text = "Reroll"
	b.tooltip_text = REROLL_TIP
	b.pressed.connect(func():
		case_seed = fresh_seed()
		_roll_dynamic()
		_refresh()
		if preview != null and preview.visible:
			_fill_preview())
	return b


## Dynamic's own part of the page (Michael, Dec 26).
func _build_dynamic(v: VBoxContainer) -> void:
	dynamic_box = VBoxContainer.new()
	dynamic_box.name = "DynamicChoices"
	dynamic_box.add_theme_constant_override("separation", 12)
	v.add_child(dynamic_box)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	head.add_child(_label("Allow Experimental?", 18, UITheme.color("ink")))
	var why := Button.new()
	why.name = "ExperimentalHelp"
	why.text = "?"
	why.tooltip_text = EXPERIMENTAL_TIP
	why.focus_mode = Control.FOCUS_NONE
	head.add_child(why)
	dynamic_box.add_child(head)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	for kind in EXPERIMENTAL_KINDS:
		var key: String = kind[0]
		var box := CheckBox.new()
		box.text = kind[1]
		box.disabled = key in EXPERIMENTAL_NOT_YET
		box.tooltip_text = EXPERIMENTAL_NONE_TIP if box.disabled else EXPERIMENTAL_TIP
		for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
			box.add_theme_color_override(c, UITheme.color("ink"))
		box.add_theme_color_override("font_disabled_color", Color(UITheme.color("ink_soft"), 0.6))
		box.toggled.connect(func(on):
			experimental[key] = on
			_roll_dynamic()
			_refresh())
		experimental_boxes[key] = box
		row.add_child(box)
	dynamic_box.add_child(row)
	var count_row := HBoxContainer.new()
	count_row.add_theme_constant_override("separation", 8)
	count_row.add_child(_label("Possible Demon count:", 18, UITheme.color("ink") if DEMON_COUNT_READY else UITheme.color("ink_soft")))
	demon_opt = OptionButton.new()
	for i in range(1, MOST_DEMONS + 1):
		demon_opt.add_item(str(i))
	demon_opt.disabled = not DEMON_COUNT_READY
	demon_opt.tooltip_text = DEMON_COUNT_TIP
	demon_opt.item_selected.connect(func(i):
		demon_count = i + 1
		_roll_dynamic()
		_refresh())
	count_row.add_child(demon_opt)
	dynamic_box.add_child(count_row)


## Custom's own part: the editor, and a script saved from it.
func _build_custom(v: VBoxContainer) -> void:
	edit_btn = Button.new()
	edit_btn.text = "Edit script"
	edit_btn.tooltip_text = CUSTOM_TIP
	edit_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	edit_btn.pressed.connect(func():
		sheet.hide()
		editor.edit(chosen)
		editor.show())
	load_btn = Button.new()
	load_btn.text = "Load from File..."
	load_btn.tooltip_text = LOAD_TIP
	load_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	load_btn.pressed.connect(func():
		DirAccess.make_dir_recursive_absolute(ScriptDef.USER_DIR)
		load_dialog.current_dir = ScriptDef.USER_DIR
		load_dialog.popup_centered_ratio(0.6))
	custom_box = _pick_row([edit_btn, load_btn])
	custom_box.name = "CustomChoices"
	v.add_child(custom_box)


func _on_editor_done(s) -> void:
	editor.hide()
	sheet.show()
	if s != null:
		_use_custom(s)
	_refresh()


## Whether the next case lets good people lie: never while the switch isn't offered, whatever was saved.
func chosen_good_lies() -> bool:
	return good_lies_offered and good_lies


func _refresh() -> void:
	for i in range(size_opt.item_count):
		if int(size_opt.get_item_metadata(i)) == count:
			size_opt.select(i)
	var on_page: String = page()
	title_label.text = {"dynamic": "Dynamic", "custom": "Custom", "starter": ScriptDef.STARTER_NAME}.get(on_page, ScriptDef.DEFAULT_NAME)
	size_opt.visible = chosen.town_sizes.size() != 1
	size_fixed.visible = not size_opt.visible
	size_fixed.text = size_text(town())
	dynamic_box.visible = on_page == "dynamic"
	page_reroll.visible = on_page == "dynamic"
	custom_box.visible = on_page == "custom"
	for k in experimental_boxes:
		experimental_boxes[k].set_pressed_no_signal(experimental[k])
	demon_opt.select(demon_count - 1)
	seed_spin.set_value_no_signal(case_seed)
	for k in storyteller_btns:
		storyteller_btns[k].set_pressed_no_signal(k == storyteller)
	good_lies_row.visible = good_lies_offered
	for on in good_lies_btns:
		good_lies_btns[on].set_pressed_no_signal(on == good_lies)
	marks_btn.get_parent().visible = debug and on_page == "dynamic"
	var ms: String = marks_panel.summary()
	marks_label.text = ("Marks apply to dynamic scripts. " + ms) if ms != "" else "No playtest marks."
	script_label.text = "%s — %s" % [chosen.name, chosen.summary()]
	if not chosen.is_default():
		script_label.text += "\nTown: " + ", ".join(PackedStringArray(chosen.town.map(func(r): return ScriptDef.display(r))))
	var res: Dictionary = chosen.check(town())
	var lines: Array = []
	for e in res.errors:
		lines.append("✕ " + e)
	for w in res.warnings if on_page in ["dynamic", "custom"] else []:   # advice for building a script, not for playing a set one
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
const CUSTOM_TIP = "Choose the roles yourself."
## Approved by Michael, Dec 26; the first is his own, tidied.
const EXPERIMENTAL_TIP = "Experimental roles work, but they haven't been thoroughly tested or optimized. With them in play, the town may take longer to think, and there may be some situations it has trouble judging properly."
const EXPERIMENTAL_NONE_TIP = "There are no experimental burdens yet."
const DEMON_COUNT_TIP = "How many kinds of Demon may be on the script. Not ready yet."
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


## The chosen script's sheet, as the current case number deals it.
func open_preview() -> void:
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
	var minions: int = int(C.SETUPS.get(town(), {"minions": 1}).minions)
	Roles.build_sheet(preview_box, chosen, town(), minions, null, false, chosen_good_lies())
	var title = preview_box.find_child("ScriptName", true, false)
	if title != null:
		title.text = preview_title(str(chosen.name), case_seed, town())
		# Which experimental roles were allowed: with the case number, what it takes to deal this script again (Quill, Dec 26).
		var allowed: Array = EXPERIMENTAL_KINDS.filter(func(k): return experimental[k[0]]).map(func(k): return k[1])
		if dynamic_mode and not allowed.is_empty():
			var line: Label = _label("Experimental roles allowed: " + ", ".join(PackedStringArray(allowed)), 15, UITheme.color("ink"))
			line.name = "ExperimentalAllowed"
			line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			title.add_sibling(line)
	reroll_btn.visible = dynamic_mode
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
