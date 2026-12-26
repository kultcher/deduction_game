## One script on Script Select, as a large card (Michael, Dec 26). A plain stand-in: Limner's card, with its lift toward the screen and the coloured
## light behind it, takes this file's place and keeps this interface.
extends PanelContainer

signal chosen

const UITheme = preload("res://ui/theme.gd")

var enabled := true
var glow := Color("e0a84a")
var _lit := false

func setup(title: String, words: String, light: Color, on: bool = true) -> void:
	enabled = on
	glow = light
	name = "Card_" + title.replace(" ", "")
	custom_minimum_size = Vector2(250, 380)
	focus_mode = Control.FOCUS_ALL if on else Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if on else Control.CURSOR_ARROW
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 18)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(v)
	for part in [[title, UITheme.headline_font(), 40, "red"], [words, UITheme.serif(), 18, "ink"]]:
		var l := Label.new()
		l.text = part[0]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.add_theme_font_override("font", part[1])
		l.add_theme_font_size_override("font_size", part[2])
		l.add_theme_color_override("font_color", UITheme.color(part[3]) if on else UITheme.color("ink_soft"))
		v.add_child(l)
	modulate = Color.WHITE if on else Color(0.55, 0.55, 0.6, 0.75)
	for s in [mouse_entered, focus_entered]:
		s.connect(func(): _light(true))
	for s in [mouse_exited, focus_exited]:
		s.connect(func(): _light(has_focus() or get_global_rect().has_point(get_global_mouse_position())))
	_light(false)

func _light(on: bool) -> void:
	_lit = on and enabled
	var box: StyleBoxFlat = UITheme.flat(UITheme.color("paper"), glow if _lit else UITheme.color("border"), 3 if _lit else 2, 12, 24)
	if _lit:
		box.shadow_color = Color(glow, 0.55)
		box.shadow_size = 38
	add_theme_stylebox_override("panel", box)
	pivot_offset = size / 2.0
	scale = Vector2.ONE * (1.06 if _lit else 1.0)
	z_index = 1 if _lit else 0

func _gui_input(ev: InputEvent) -> void:
	if enabled and ((ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT) or ev.is_action_pressed("ui_accept")):
		accept_event()
		chosen.emit()
