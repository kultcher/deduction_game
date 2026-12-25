## The Trace Solver's extra pieces for a script with the Maniac (docs/design/maniac_traces.md; Michael, Dec 24). The Maniac
## kills in the Demon's place and leaves two traces, so the player may light two a night, each person has a mark for the
## Maniac's nights and one for the Demon's, and a hanging can be clicked to say it was the Maniac who hanged.
## The panel never says which traces belong together, nor that three mean the Maniac was there.
extends RefCounted

const UITheme = preload("res://ui/theme.gd")

const PANEL_W = 1050.0     # four nights without scrolling sideways, and it fits a Steam Deck (1280x800 at 125%)
const CELL_H = 70.0        # a little shorter than usual, for a third row
const LANE_W = 10.0        # the bracket's lane, left of a night's traces
const DIVIDER_W = 88.0
const GOLD = Color("f0cf82")
const WRONG = Color("d0675a")
const FIT_COLOURS = {"matches": Color("2e8548"), "unknown": Color("b87d2b"), "contradicts": Color("b53d35")}
const FIT_GLYPHS = {"matches": "✓", "unknown": "?", "contradicts": "✕"}

# DRAFT wording throughout, for Michael.
const INTRO = "Light the traces you think the killer left. Light two and that night is the Maniac's; light one and it's the Demon's. Anyone passing by may have left a trace too. If you think the Maniac was hanged, click that hanging."
const LEGEND = "M = the Maniac's nights  ·  D = the Demon's  ·  ✓ fits  ·  ? could fit  ·  ✕ doesn't fit  ·  Color = all 3 spots known  ·  Grayscale = missing haunt(s)"
const BELL = "Someone claims to have rung the Sexton's bell this night. If it held, the Demon hunted and not the Maniac."
const BROKEN = "The Maniac was already hanged by this night, so two traces can't be its work."


## The traces lit for a night after clicking `card_id`: at most two, and a third puts out the first one lit.
static func toggled(lit: Array, card_id: String) -> Array:
	var out: Array = lit.duplicate()
	if card_id in out:
		out.erase(card_id)
		return out
	out.append(card_id)
	return out.slice(-2)


static func scene_line(count: int) -> String:
	return "%d traces at this cottage." % count if count >= 2 else "Single trace found at this cottage."


static func whose(lit: int) -> String:
	return ["", " · Demon", " · Maniac"][clampi(lit, 0, 2)]


## A night's heading with a small bell before it: someone has claimed the Sexton's toll for that night, and on a night
## the bell holds, the Demon hunts.
static func with_bell(head: Label) -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 5)
	var plate := PanelContainer.new()   # the icon is dark ink, so it needs paper behind it
	plate.add_theme_stylebox_override("panel", UITheme.flat(UITheme.color("paper"), UITheme.color("border"), 1, 9, 1))
	plate.tooltip_text = BELL
	var bell := TextureRect.new()
	bell.texture = UITheme.tex("ui/roles/sexton", 0.1)
	bell.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bell.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bell.custom_minimum_size = Vector2(16, 16)
	bell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_child(bell)
	row.add_child(plate)
	row.add_child(head)
	return row


## Joins a night's two lit traces down their left side, past an unlit one between them.
class Bracket extends Control:
	var cells: Array = []      # the lit traces' buttons
	var broken: bool = false

	func _init() -> void:
		custom_minimum_size.x = LANE_W
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func join(cell: Control) -> void:
		cells.append(cell)
		cell.item_rect_changed.connect(queue_redraw)   # drawn once the column has placed them

	func _draw() -> void:
		if cells.size() < 2:
			return
		var ys: Array = cells.map(func(c): return c.global_position.y - global_position.y + c.size.y * 0.5)
		var col: Color = WRONG if broken else GOLD
		draw_line(Vector2(2, ys.min()), Vector2(2, ys.max()), col, 3.0)
		for y in ys:
			draw_line(Vector2(0.5, y), Vector2(LANE_W, y), col, 3.0)


## A hanging between two nights, clicked to say the Maniac was the one hanged.
static func divider(div: Dictionary, on: bool, fit: String) -> Button:
	var b := Button.new()
	b.name = "Hanging%d" % int(div.exec_day)
	b.toggle_mode = true
	b.set_pressed_no_signal(on)
	b.custom_minimum_size = Vector2(DIVIDER_W, 0)
	b.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var who: String = str(div.executed_name)
	b.text = "Day %d\nHung:\n%s\n\n%s" % [int(div.exec_day), who, "the\nManiac?" if not on else "was the\nManiac"]
	if on and FIT_GLYPHS.has(fit):
		b.text += "\n%s %s" % [FIT_GLYPHS[fit], {"matches": "fits", "unknown": "could fit", "contradicts": "doesn't fit"}[fit]]
	b.tooltip_text = ("You think %s was the Maniac. Every killing after this hanging is the Demon's. Click to take it back." if on
		else "Click if you think %s was the Maniac. Every killing after this hanging is then the Demon's.") % who
	b.add_theme_font_override("font", UITheme.serif())
	b.add_theme_font_size_override("font_size", 12)
	var bg: Color = Color(0.45, 0.27, 0.14, 0.9) if on else Color(0.28, 0.18, 0.13, 0.55)
	b.add_theme_stylebox_override("normal", UITheme.flat(bg, Color("c98a3d"), 1, 6, 4))
	b.add_theme_stylebox_override("hover", UITheme.flat(bg.lightened(0.08), GOLD, 2, 6, 4))
	b.add_theme_stylebox_override("pressed", UITheme.flat(bg, GOLD, 2, 6, 4))
	b.add_theme_stylebox_override("hover_pressed", UITheme.flat(bg.lightened(0.08), GOLD, 2, 6, 4))
	for state in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(state, Color("f2ca85"))
	return b


## A person's two marks, over the portrait's top corners: "M ✓" on the left, "D ✕" on the right.
static func draw_marks(tile: Control, font: Font, entry: Dictionary) -> void:
	for side in [["M", "maniac_fit", 2.0], ["D", "demon_fit", tile.size.x - 36.0]]:
		var fit: String = str(entry.get(side[1], "idle"))
		if not FIT_GLYPHS.has(fit):
			continue
		var r := Rect2(side[2], 3.0, 34.0, 19.0)
		tile.draw_style_box(UITheme.flat(FIT_COLOURS[fit], Color(0.08, 0.08, 0.09, 0.92), 2, 9, 0), r)
		tile.draw_string(font, r.position + Vector2(5.0, 14.0), side[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("fbf6ea"))
		tile.draw_string(font, r.position + Vector2(19.0, 14.0), FIT_GLYPHS[fit], HORIZONTAL_ALIGNMENT_CENTER, 11.0, 12, Color("fbf6ea"))


## The tile's frame, from both marks together: whoever fits both sets of nights is worth a second look, since nobody is both.
static func tile_fit(entry: Dictionary) -> String:
	var both: Array = [str(entry.get("maniac_fit", "idle")), str(entry.get("demon_fit", "idle"))].filter(func(f): return f != "idle")
	if both.is_empty():
		return "idle"
	if both == ["matches", "matches"]:
		return "both"
	return "matches" if "matches" in both else ("unknown" if "unknown" in both else "contradicts")


static func reasons(entry: Dictionary) -> Array:
	var out: Array = []
	for part in [["Maniac's nights", "maniac_reason"], ["Demon's nights", "demon_reason"]]:
		if str(entry.get(part[1], "")) != "":
			out.append("%s: %s" % [part[0], entry[part[1]]])
	return out


static func summary(ev: Dictionary) -> String:
	var parts: Array = []
	for kind in [["Maniac", 2, "maniac_fit"], ["Demon", 1, "demon_fit"]]:
		var nights: int = ev.selected_by_night.values().filter(func(ids): return ids is Array and ids.size() == kind[1]).size()
		if nights == 0:
			continue
		var fits: Array = ev.all_entries.map(func(e): return str(e.get(kind[2], "idle")))
		parts.append("%s: %d night%s, %d ✓ fit, %d ? could" % [kind[0], nights, "" if nights == 1 else "s", fits.count("matches"), fits.count("unknown")])
	if not ev.get("broken_nights", []).is_empty():
		parts.append("two traces lit after the Maniac's hanging")
	return "  ·  ".join(PackedStringArray(parts))
