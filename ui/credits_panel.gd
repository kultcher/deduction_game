## The credits (release readiness, audit P1 item 9; Michael, Nov 27, direction Dec 19): who made
## the game, the fonts and the engine, then every licence the build must carry, in full. Opened
## from the title screen and from More ▸ Credits. The font licences are read from the files that
## ship beside the fonts (export_presets.cfg includes fonts/*.txt); Godot's comes from the engine.
extends RefCounted

const UITheme = preload("res://ui/theme.gd")

## Each line of the credits proper: [heading, text]. The wording and the people are Michael's
## (player-facing text). PLACEHOLDER lines hold the places he still owes (Michael, Dec 20, via
## Seneschal): the art and music sources, whether to credit AI tools, and the inspiration line.
## They're shown as they are so a missing line can't slip through; nothing here is invented.
const PLACEHOLDER := "PLACEHOLDER"
const LINES = [
	["", "No Saints at Sundown"],
	["", "A game by Michael Smith"],   # Michael, Dec 20
	["Art", PLACEHOLDER + ": art sources to come from Michael"],
	["Music", PLACEHOLDER + ": music sources to come from Michael"],
	# The CC-BY 4.0 sounds, which must be credited: the tack (266894), the dawn bell (863045), the
	# nightfall bell and toll (59535) and the lookout's exhale (718615). The other sounds are CC0
	# or public domain (docs/audio/remaining_sounds.md keeps this list current).
	["Sounds", "Tacking paper to a cork board, by pfranzen\nChurch Bell, by freekit\nBell2, by juskiddink\nInhale and Exhale, by Metris\n(freesound.org, CC BY 4.0)"],
	["Fonts", "Berenika, by Bill Roach\nAlmendra, by Ana Sanfelippo\nPirata One, by Rodrigo Fuenzalida and Nicolas Massi"],
	["Engine", "Made with the Godot Engine"],
	["AI tools", PLACEHOLDER + ": whether and how to credit AI tools, to come from Michael"],
	["", PLACEHOLDER + ": the inspiration line, to come from Michael"],
]

## The licences shown in full, in order: [title, path or "godot"].
const LICENCES = [
	["Godot Engine", "godot"],
	["The Godot Engine's components", "godot_parts"],
	["Berenika (SIL Open Font License 1.1)", "res://fonts/berenika/OFL.txt"],
	["Almendra (SIL Open Font License 1.1)", "res://fonts/almendra/OFL.txt"],
	["Pirata One (SIL Open Font License 1.1)", "res://fonts/pirata_one/OFL.txt"],
]

static func open(host: Control) -> PopupPanel:
	var popup := PopupPanel.new()
	popup.name = "Credits"
	popup.theme = host.theme
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	popup.add_child(box)
	var head := Label.new()
	head.text = "Credits"
	head.add_theme_color_override("font_color", UITheme.color("accent"))
	head.add_theme_font_size_override("font_size", 26)
	box.add_child(head)
	var scroll := ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(scroll)
	var body := VBoxContainer.new()
	body.name = "Body"
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 14)
	scroll.add_child(body)
	for line in LINES:
		body.add_child(_entry(line[0], line[1]))
	var lic_head := Label.new()
	lic_head.text = "Licences"
	lic_head.add_theme_color_override("font_color", UITheme.color("accent"))
	lic_head.add_theme_font_size_override("font_size", 22)
	body.add_child(lic_head)
	for lic in LICENCES:
		var text: String = licence_text(lic[1])
		if text == "":
			continue
		body.add_child(_licence(lic[0], text))

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	box.add_child(row)
	var close := Button.new()
	close.name = "Close"
	close.text = "Close"
	close.add_theme_font_size_override("font_size", 20)
	close.pressed.connect(func(): popup.hide())
	row.add_child(close)
	host.add_child(popup)
	popup.popup_hide.connect(popup.queue_free, CONNECT_ONE_SHOT)
	# Most of the logical screen, never more than it holds (1280×800 and 125% included).
	var screen: Vector2 = host.get_viewport_rect().size
	var want := Vector2(minf(900.0, screen.x - 80.0), minf(760.0, screen.y - 80.0))
	box.custom_minimum_size = want - Vector2(16, 16)
	popup.popup_centered(Vector2i(want))
	close.grab_focus()
	return popup

## A licence's full text: the engine's for "godot", else the file's; "" if it can't be read.
static func licence_text(source: String) -> String:
	if source == "godot":
		return Engine.get_license_text()
	if source == "godot_parts":
		return godot_parts_text()
	if not FileAccess.file_exists(source):
		return ""
	return FileAccess.get_file_as_string(source).strip_edges()

## The engine's third-party parts, as Godot's licence compliance guide asks: each part's copyright
## lines and licence names, then each licence's text once.
static func godot_parts_text() -> String:
	var out: PackedStringArray = []
	for part in Engine.get_copyright_info():
		var lines: PackedStringArray = [str(part.get("name", ""))]
		for piece in part.get("parts", []):
			for c in piece.get("copyright", []):
				lines.append("  © " + str(c))
			lines.append("  License: " + str(piece.get("license", "")))
		out.append("\n".join(lines))
	var lic: Dictionary = Engine.get_license_info()
	for name in lic:
		out.append("License: %s\n%s" % [name, str(lic[name]).strip_edges()])
	return "\n\n".join(out)

static func _entry(heading: String, text: String) -> Control:
	var v := VBoxContainer.new()
	if heading != "":
		var h := Label.new()
		h.text = heading
		h.add_theme_color_override("font_color", UITheme.color("muted"))
		h.add_theme_font_size_override("font_size", 16)
		v.add_child(h)
	var t := Label.new()
	t.text = text
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.add_theme_font_size_override("font_size", 20)
	v.add_child(t)
	return v

static func _licence(title: String, text: String) -> Control:
	var v := VBoxContainer.new()
	v.name = "Licence_" + title.get_slice(" (", 0).replace(" ", "")
	var h := Label.new()
	h.text = title
	h.add_theme_font_size_override("font_size", 18)
	v.add_child(h)
	var t := Label.new()
	t.text = text
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.add_theme_font_size_override("font_size", 14)
	t.add_theme_color_override("font_color", UITheme.color("muted"))
	v.add_child(t)
	return v
