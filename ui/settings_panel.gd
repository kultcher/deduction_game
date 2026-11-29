## The Settings panel (playtest release, Michael, Nov 29): fullscreen, music volume and mute,
## and reduced motion. Opened from the title screen and from More ▸ Settings…. Each change
## applies and saves at once.
extends RefCounted

const UITheme = preload("res://ui/theme.gd")
const GameSettings = preload("res://ui/game_settings.gd")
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
	full.toggled.connect(func(on): GameSettings.set_fullscreen(on))
	box.add_child(full)
	full.add_theme_font_size_override("font_size", 20)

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

	var motion := CheckBox.new()
	motion.name = "ReducedMotion"
	motion.text = "Reduced motion"
	motion.button_pressed = GameSettings.reduced_motion()
	motion.toggled.connect(func(on):
		GameSettings.set_reduced_motion(on)
		if on_motion.is_valid():
			on_motion.call(on))
	motion.add_theme_font_size_override("font_size", 20)
	box.add_child(motion)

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

## The slider runs 0–100; the bus, in decibels. 0 is the quietest step, not silence (Mute is).
static func percent_to_db(p: float) -> float:
	return lerpf(MIN_DB, MAX_DB, clampf(p, 0.0, 100.0) / 100.0)

static func db_to_percent(db: float) -> float:
	return clampf((db - MIN_DB) / (MAX_DB - MIN_DB) * 100.0, 0.0, 100.0)
