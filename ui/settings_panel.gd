## The Settings panel (playtest release, Michael, Nov 29): fullscreen, music and sound-effect volume and mute,
## reduced motion (moved here from More, Michael, Dec 20), and the questions a player can turn
## off from the question itself, so they can be turned back on (Michael, Dec 20). Opened from the title screen and from More ▸ Settings…. Each change
## applies and saves at once.
extends RefCounted

const UITheme = preload("res://ui/theme.gd")
const GameSettings = preload("res://ui/game_settings.gd")
const TravelConfirm = preload("res://ui/travel_confirm.gd")
const TalkConfirm = preload("res://ui/talk_confirm.gd")
const MIN_DB := -40.0
const MAX_DB := 0.0

## `on_motion(on)` runs when reduced motion changes, so the open screen follows it.
static func open(host: Control, on_motion: Callable = Callable()) -> PopupPanel:
	var popup := PopupPanel.new()
	popup.name = "Settings"
	popup.theme = host.theme
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.custom_minimum_size.x = 480
	popup.add_child(box)
	var head := Label.new()
	head.text = "Settings"
	head.add_theme_color_override("font_color", UITheme.color("accent"))
	head.add_theme_font_size_override("font_size", 26)
	box.add_child(head)

	var full := CheckBox.new()
	full.name = "Fullscreen"
	full.text = "Fullscreen"
	full.button_pressed = GameSettings.fullscreen()
	box.add_child(full)
	full.add_theme_font_size_override("font_size", 20)

	var res_row := HBoxContainer.new()
	res_row.add_theme_constant_override("separation", 10)
	box.add_child(res_row)
	var res_lbl := Label.new()
	res_lbl.text = "Window resolution"
	res_lbl.add_theme_font_size_override("font_size", 20)
	res_row.add_child(res_lbl)
	var res_opt := OptionButton.new()
	res_opt.name = "Resolution"
	res_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	res_opt.add_theme_font_size_override("font_size", 18)
	for entry in GameSettings.RESOLUTIONS:
		res_opt.add_item(str(entry.label))
	res_opt.select(GameSettings.resolution_index())
	res_opt.disabled = full.button_pressed
	res_opt.item_selected.connect(func(idx: int):
		GameSettings.set_resolution(str(GameSettings.RESOLUTIONS[idx].key)))
	res_row.add_child(res_opt)
	full.toggled.connect(func(on):
		res_opt.disabled = on
		GameSettings.set_fullscreen(on))

	var scale_row := HBoxContainer.new()
	scale_row.add_theme_constant_override("separation", 10)
	box.add_child(scale_row)
	var scale_lbl := Label.new()
	scale_lbl.text = "UI scale"
	scale_lbl.add_theme_font_size_override("font_size", 20)
	scale_row.add_child(scale_lbl)
	var scale_opt := OptionButton.new()
	scale_opt.name = "UIScale"
	scale_opt.tooltip_text = preload("res://ui/term_defs.gd").TIPS.ui_scale
	scale_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scale_opt.add_theme_font_size_override("font_size", 18)
	for entry in GameSettings.UI_SCALES:
		scale_opt.add_item(str(entry.label))
	scale_opt.select(GameSettings.ui_scale_index())
	scale_opt.item_selected.connect(func(idx: int):
		GameSettings.set_ui_scale(float(GameSettings.UI_SCALES[idx].value), host.get_window())
		popup.popup_centered())
	scale_row.add_child(scale_opt)

	var music: Node = host.get_node_or_null("/root/Soundtrack")
	var vol_row := HBoxContainer.new()
	vol_row.add_theme_constant_override("separation", 10)
	box.add_child(vol_row)
	var vol_lbl := Label.new()
	vol_lbl.text = "Music volume"
	vol_lbl.add_theme_font_size_override("font_size", 20)
	vol_row.add_child(vol_lbl)
	var vol := HSlider.new()
	vol.name = "MusicVolume"
	vol.min_value = 0.0
	vol.max_value = 100.0
	vol.step = 1.0
	vol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vol.custom_minimum_size.x = 220
	vol.value = db_to_percent(float(music.volume_db) if music != null else -10.0)
	vol.value_changed.connect(func(v):
		if music != null:
			music.set_volume_db(percent_to_db(v)))
	vol_row.add_child(vol)

	var mute := CheckBox.new()
	mute.name = "MuteMusic"
	mute.text = "Mute music"
	mute.button_pressed = music != null and not bool(music.enabled)
	mute.toggled.connect(func(on):
		vol.editable = not on
		if music != null:
			music.set_enabled(not on))
	vol.editable = not mute.button_pressed
	mute.add_theme_font_size_override("font_size", 20)
	box.add_child(mute)

	# The interface sounds (ui/sfx.gd), set like the music. Wording Michael, Dec 21.
	var sfx: Node = host.get_node_or_null("/root/UISounds")
	var sfx_row := HBoxContainer.new()
	sfx_row.add_theme_constant_override("separation", 10)
	box.add_child(sfx_row)
	var sfx_lbl := Label.new()
	sfx_lbl.text = "Sound effects volume"
	sfx_lbl.add_theme_font_size_override("font_size", 20)
	sfx_row.add_child(sfx_lbl)
	var sfx_vol := HSlider.new()
	sfx_vol.name = "SfxVolume"
	sfx_vol.min_value = 0.0
	sfx_vol.max_value = 100.0
	sfx_vol.step = 1.0
	sfx_vol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sfx_vol.custom_minimum_size.x = 220
	sfx_vol.value = db_to_percent(float(sfx.volume_db) if sfx != null else -6.0)
	sfx_vol.value_changed.connect(func(v):
		if sfx != null:
			sfx.set_volume_db(percent_to_db(v)))
	sfx_row.add_child(sfx_vol)
	var sfx_mute := CheckBox.new()
	sfx_mute.name = "MuteSfx"
	sfx_mute.text = "Mute sound effects"
	sfx_mute.button_pressed = sfx != null and not bool(sfx.enabled)
	sfx_mute.toggled.connect(func(on):
		sfx_vol.editable = not on
		if sfx != null:
			sfx.set_enabled(not on))
	sfx_vol.editable = not sfx_mute.button_pressed
	sfx_mute.add_theme_font_size_override("font_size", 20)
	box.add_child(sfx_mute)

	var motion := CheckBox.new()
	motion.name = "ReducedMotion"
	motion.text = "Reduced motion"
	motion.tooltip_text = preload("res://ui/term_defs.gd").TIPS.reduced_motion
	motion.button_pressed = GameSettings.reduced_motion()
	motion.toggled.connect(func(on):
		GameSettings.set_reduced_motion(on)
		if on_motion.is_valid():
			on_motion.call(on))
	motion.add_theme_font_size_override("font_size", 20)
	box.add_child(motion)

	# The questions you can skip, ticked while they're asked. Wording approved (Michael, Dec 20).
	var questions := Label.new()
	questions.text = "Ask me"
	questions.add_theme_color_override("font_color", UITheme.color("accent"))
	questions.add_theme_font_size_override("font_size", 20)
	box.add_child(questions)
	for q in [
			["AskTravel", "Before travelling to a block", not TravelConfirm.skip_confirm(), func(on): TravelConfirm.set_skip_confirm(not on)],
			["AskTalk", "Before walking over to talk to someone", not TalkConfirm.skip_confirm(), func(on): TalkConfirm.set_skip_confirm(not on)],
			["AskSuspicions", "For my suspicions after each meeting", GameSettings.ask_suspicions() and not _suspicions_off_this_case(host), func(on):
				GameSettings.set_ask_suspicions(on)
				# Ticking it also undoes the question's own "Don't ask again this case" (Codex on #1138).
				if on and _suspicions_off_this_case(host):
					host.set("daily_guess_off_for", null)]]:
		var tick := CheckBox.new()
		tick.name = q[0]
		tick.text = q[1]
		tick.button_pressed = q[2]
		tick.toggled.connect(q[3])
		tick.add_theme_font_size_override("font_size", 18)
		box.add_child(tick)

	# The notes a new player gets once (ui/first_case.gd). Wording approved by Michael, Dec 26.
	var first = host.get("first_case")
	if first != null:
		var again := Button.new()
		again.name = "NotesAgain"
		again.text = "Show first-case notes again"
		again.tooltip_text = preload("res://ui/term_defs.gd").TIPS.notes_again
		again.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		again.add_theme_font_size_override("font_size", 18)
		again.pressed.connect(func():
			first.show_again()
			again.disabled = true)
		box.add_child(again)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	box.add_child(row)
	var close := Button.new()
	close.text = "Close"
	close.add_theme_font_size_override("font_size", 20)
	close.pressed.connect(func(): popup.hide())
	row.add_child(close)
	host.add_child(popup)
	popup.popup_hide.connect(popup.queue_free, CONNECT_ONE_SHOT)
	popup.popup_centered()
	close.grab_focus()
	return popup

## Whether the case in play has the suspicions question off ("Don't ask again this case").
static func _suspicions_off_this_case(host: Object) -> bool:
	var off = host.get("daily_guess_off_for")
	return off != null and off == host.get("g")

## The slider runs 0–100; the bus, in decibels. 0 is the quietest step, not silence (Mute is).
static func percent_to_db(p: float) -> float:
	return lerpf(MIN_DB, MAX_DB, clampf(p, 0.0, 100.0) / 100.0)

static func db_to_percent(db: float) -> float:
	return clampf((db - MIN_DB) / (MAX_DB - MIN_DB) * 100.0, 0.0, 100.0)
