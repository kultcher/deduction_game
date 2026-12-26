## One script on Script Select, as a large card (Michael, Dec 26): its name and a line or two about it. A Button, so the mouse and the keyboard both
## work; ui/fx/lift_card.gd (Limner) brings it up toward the screen with coloured light behind it. A script that isn't ready is greyed, stays down
## and can't be picked.
extends Button

const UITheme = preload("res://ui/theme.gd")
const LiftCard = preload("res://ui/fx/lift_card.gd")

func setup(title: String, words: String, light: Color, ready: bool = true) -> void:
	name = "Card_" + title.replace(" ", "")
	disabled = not ready
	focus_mode = Control.FOCUS_ALL if ready else Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if ready else Control.CURSOR_ARROW
	var paper: StyleBoxFlat = UITheme.flat(UITheme.color("paper"), UITheme.color("border"), 2, 12, 24)
	var unready: StyleBoxFlat = UITheme.flat(Color("25262e"), Color("474a57"), 2, 12, 24)
	for state in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		add_theme_stylebox_override(state, paper if state != "focus" else StyleBoxEmpty.new())
	add_theme_stylebox_override("disabled", unready)
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 24)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 20)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(v)
	for part in [[title, UITheme.headline_font(), 42, "red"], [words, UITheme.serif(), 19, "ink"]]:
		var l := Label.new()
		l.text = part[0]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.add_theme_font_override("font", part[1])
		l.add_theme_font_size_override("font_size", part[2])
		l.add_theme_color_override("font_color", UITheme.color(part[3]) if ready else Color("8b8f9e"))
		v.add_child(l)
	if ready:
		LiftCard.attach(self, light)
