## The player's own abilities, in a window of their own (Michael, Dec 6): for now the Ward and
## Clemency, with what's left of each this case, and the nightly Lookout (Michael, Dec 7). Its
## own button sits between Case board and Notes. The window's name is a working title, drafts
## below for Michael.
extends RefCounted

const UITheme = preload("res://ui/theme.gd")

## The button and window name (Michael, Dec 7: Apparatus for now, Sacramentals the backup).
const TITLE := "Apparatus"
## Each ability: id (icon in assets/ui/abilities), name, what it does (the Diabologue's words),
## and the world's tool count it spends.
const ABILITIES := [
	{"id": "ward", "name": "Ward", "tool": "ward",
		"text": "Once per case, at night, chalk a warding sigil at someone's door. If anyone tries to kill them that night, the kill fails, and you learn that an attack came to that door."},
	{"id": "clemency", "name": "Clemency", "tool": "clemency",
		"text": "Once per case, cancel a nomination as it's made. The one you spare trusts you more; the rest judge you by what they think of them."},
	## Approved (Michael, Dec 7). The night panel says Ward and Lookout exclude each other.
	{"id": "lookout", "name": "Lookout", "tool": "",
		"text": "Keep a lookout on one block: you learn whether the people who live there left home. You don't see anyone arriving from elsewhere."},
]
const ICON := 64

## The Apparatus button: a second click while the window is open puts it away again.
static func toggle(m) -> void:
	if m.toolkit_win != null and m.toolkit_win.visible:
		m.toolkit_win.hide()
	else:
		open(m)

static func open(m) -> void:
	if m.toolkit_win == null:
		var built: Array = load("res://ui/main_layout.gd").make_window(m, TITLE, Vector2i(560, 120 + ABILITIES.size() * 104), [22, 14, 22, 14])
		m.toolkit_win = built[0]
		m.toolkit_box = built[1]
	fill(m)
	load("res://ui/main_layout.gd").popup_fitted(m.toolkit_win)

## The rows, rebuilt each time it opens so what's left stays current.
static func fill(m) -> void:
	var box: VBoxContainer = m.toolkit_box
	for ch in box.get_children():
		box.remove_child(ch)
		ch.queue_free()
	box.add_theme_constant_override("separation", 14)
	for a in ABILITIES:
		var row := HBoxContainer.new()
		row.name = "Ability_" + str(a.id)
		row.add_theme_constant_override("separation", 14)
		box.add_child(row)
		var ic := TextureRect.new()
		ic.texture = UITheme.tex("ui/abilities/" + str(a.id))
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.custom_minimum_size = Vector2(ICON, ICON)
		ic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(ic)
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation", 2)
		row.add_child(col)
		var head := Label.new()
		head.text = "%s  ·  %s" % [a.name, status(m, a)]
		head.add_theme_font_size_override("font_size", 20)
		head.add_theme_color_override("font_color", UITheme.color("ink"))
		col.add_child(head)
		var body := Label.new()
		body.text = str(a.text)
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.custom_minimum_size = Vector2(400, 0)
		body.add_theme_font_size_override("font_size", 15)
		body.add_theme_color_override("font_color", UITheme.color("ink"))
		col.add_child(body)

## "Ready" or "Used" (DRAFT), from what's left this case; "Each night" for one with no limit.
static func status(m, a: Dictionary) -> String:
	if str(a.tool) == "":
		return "Each night"
	if m.g == null:
		return "Ready"
	return "Ready" if int(m.g.w.tools.get(str(a.tool), 0)) > 0 else "Used"
