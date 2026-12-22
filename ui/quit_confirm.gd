## Asking before the game closes (playtest release, Michael, Nov 29): Exit Game, the title
## screen's Quit and the window's close button. A case isn't saved, so mid-case it says so.
extends RefCounted

const UITheme = preload("res://ui/theme.gd")

static func message(in_case: bool, kind: String = "quit") -> String:
	if kind == "main_menu":
		return "Return to the main menu? This case isn't saved."   # DRAFT (Michael, Dec 6)
	if kind == "tutorial":
		return "Start the tutorial? This case isn't saved."   # DRAFT for Michael (Dec 21, after main_menu's)
	return "Leave Hollowmere? This case isn't saved." if in_case else "Quit No Saints at Sundown?"

## Opens the question over `host`. Asking again while it's open does nothing. `kind` is "quit"
## (the game closes); with "main_menu" (back to the title screen) or "tutorial" (it starts
## afresh), `on_yes` runs instead.
static func request(host: Control, in_case: bool, kind: String = "quit", on_yes: Callable = Callable()) -> void:
	if host.get_node_or_null("QuitConfirm") != null:
		return
	var popup := PopupPanel.new()
	popup.name = "QuitConfirm"
	popup.theme = host.theme
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.custom_minimum_size.x = 380
	popup.add_child(box)
	var text := Label.new()
	text.text = message(in_case, kind)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = 380   # a set width, or the wrapped label measures one word per line
	text.add_theme_font_size_override("font_size", 22)
	box.add_child(text)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	var stay := Button.new()
	stay.text = "Stay"
	stay.add_theme_font_size_override("font_size", 20)
	row.add_child(stay)
	var quit := Button.new()
	quit.name = "Quit"
	quit.text = {"main_menu": "Main Menu", "tutorial": "Start tutorial"}.get(kind, "Quit")   # "Start tutorial": DRAFT
	quit.add_theme_font_size_override("font_size", 20)
	row.add_child(quit)
	host.add_child(popup)
	stay.pressed.connect(func(): popup.hide())
	if kind != "quit" and on_yes.is_valid():
		quit.pressed.connect(func():
			popup.hide()
			on_yes.call())
	else:
		quit.pressed.connect(func(): host.get_tree().quit())
	popup.popup_hide.connect(popup.queue_free, CONNECT_ONE_SHOT)
	popup.popup_centered()
	stay.grab_focus()
