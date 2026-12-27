## One card on the Script Select screen (Limner; Michael, Dec 26): a script's name and description on a dark card that
## comes up toward the player with coloured light behind it (ui/fx/lift_card.gd). ui/script_select.gd lays them out.
##   card.setup("Dynamic", "…", Color("2fb39c"), true)
##   card.pressed.connect(…)     # a click, Enter or Space
##   card.enabled = false        # (setup's last argument) a script still to come: a dashed outline, no lift, no light, and it can't be picked
##   card.badge = "Recommended"  # a small ribbon over the top edge; "" for none (Michael, Dec 26)
##   card.foot = {"sizes": "Townsfolk: 7 or 10", "roles": [["15 gifts", "good"], ["4 burdens", "secret"], ["1 demon", "evil"]]}
##                               # town sizes and role counts along the bottom (Michael, Dec 26), each count in its side's colour as in
##                               # the roles list (ui/main_roles.gd); {"sizes": …, "note": "…"} for a line of words in place of the counts; {} for none
##   card.art = texture          # optional; without it the card draws its own ornament, so no picture is needed
## Leave ROOM clear round each card for the lift; the light fades out past that, over whatever is there.
extends Button

const UITheme = preload("res://ui/theme.gd")
const LiftCard = preload("res://ui/fx/lift_card.gd")
const ROOM := Vector2(28, 40)      # px each side, and above, that a lifted card may cover
const FACE := Color(0.105, 0.125, 0.185)
const CORNER := 14
const ROLES_HEAD := "Possible roles:"
const FULL_COUNTS := [["15 gifts", "good"], ["4 burdens", "secret"], ["4 minions", "evil"], ["1 demon", "evil"]]   # a full set, to keep room for
const SIDE_COLOR := {"good": "role_good", "secret": "role_secret", "evil": "role_evil"}   # the roles list's colours, as they are on navy

var title := "":
	set(v):
		title = v
		_lay_out()
var description := "":
	set(v):
		description = v
		_lay_out()
var glow := Color("e0a83a"):
	set(v):
		glow = v
		if _lift != null:
			_lift.material.set_shader_parameter("tint", v)
		queue_redraw()
var art: Texture2D:
	set(v):
		art = v
		queue_redraw()
var badge := "":
	set(v):
		badge = v
		_lay_out()
var foot := {}:
	set(v):
		foot = v
		_lay_out()
var enabled := true:
	set(v):
		enabled = v
		disabled = not v
		focus_mode = Control.FOCUS_ALL if v else Control.FOCUS_NONE
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if v else Control.CURSOR_ARROW
		_lift.allowed = v
		_lay_out()

var _lift
var _name: Label
var _words: Label
var _ribbon: Control
var _ribbon_words: Label
var _foot_rows: Array = []        # what's drawn along the bottom: {"y": baseline, "size": px, "parts": [[words, colour, x], …], "marks": [x, …]}
var _foot_top := 0.0

func setup(card_title: String, card_description: String, light: Color, ready_to_play: bool = true) -> void:
	name = "Card_" + card_title.replace(" ", "")
	title = card_title
	description = card_description
	glow = light
	enabled = ready_to_play

func _init() -> void:
	custom_minimum_size = Vector2(160, 240)
	for state in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_name = _label(UITheme.headline_font())
	_words = _label(UITheme.serif())
	_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ribbon = Control.new()
	_ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ribbon.draw.connect(_draw_ribbon)
	add_child(_ribbon)
	_ribbon_words = _label(UITheme.plaque_font())   # after it, so the words lie on the ribbon
	_ribbon_words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_lift = LiftCard.attach(self, glow)
	resized.connect(_lay_out)
	ready.connect(_lay_out)   # a size given before it joins the tree sends no "resized"

func _label(font: Font) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", _sharp(font))
	add_child(l)
	return l

## A copy of the font drawn from outlines rather than pixels, so the words stay sharp while the card is lifted.
static var _sharp_fonts := {}
static func _sharp(font: Font) -> Font:
	if not _sharp_fonts.has(font):
		var f: Font = font.duplicate()
		if "multichannel_signed_distance_field" in f:
			f.multichannel_signed_distance_field = true
		_sharp_fonts[font] = f
	return _sharp_fonts[font]

func _lay_out() -> void:
	if _words == null or size.x <= 0.0:
		return
	var w: float = size.x
	var pad: float = w * 0.08
	# The name on one line, as large as fits.
	var font: Font = _name.get_theme_font("font")
	var fs: int = clampi(roundi(w * 0.14), 16, 48)
	while fs > 11 and font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w - pad * 2.0:
		fs -= 1
	_name.text = title
	_name.add_theme_font_size_override("font_size", fs)
	_name.add_theme_color_override("font_color", UITheme.color("accent") if enabled else UITheme.color("muted").darkened(0.15))
	var top: float = _name_top()
	var floor_y: float = _lay_out_foot(pad)
	_name.position = Vector2(pad, top)
	_name.size = Vector2(w - pad * 2.0, fs * 1.4)
	_words.text = description
	_words.add_theme_color_override("font_color", UITheme.color("text").darkened(0.08) if enabled else UITheme.color("muted").darkened(0.3))
	_words.position = Vector2(pad, top + fs * 1.4 + size.y * (0.055 if foot.is_empty() else (0.045 if size.y > 330.0 else 0.035)))
	# The words as large as fit under the name. The size is set last: a label won't be made smaller than its text.
	var room := Vector2(w - pad * 2.0, floor_y - _words.position.y)
	var face: Font = _words.get_theme_font("font")
	var ws: int = clampi(roundi(w * 0.058), 13, 21)
	while ws > 9 and _tall(face, ws, room.x) > room.y:
		ws -= 1
	_words.add_theme_font_size_override("font_size", ws)
	_words.size = room
	_lay_out_ribbon()
	queue_redraw()

## Where the name goes: higher on a small card, and on one with a foot, to leave the words more room.
func _name_top() -> float:
	if foot.is_empty():
		return size.y * (0.47 if size.y > 330.0 else 0.43)
	return size.y * (0.40 if size.y > 330.0 else 0.30)

## The town sizes, then the counts, on as few lines as they fit. It starts at the same height on every card of a size, whatever it
## says, so the row of cards lines up. Returns where the description has to stop.
func _lay_out_foot(pad: float) -> float:
	_foot_rows = []
	if foot.is_empty():
		return size.y - pad
	var font: Font = _words.get_theme_font("font")
	var wide: float = size.x - pad * 2.0
	var fs: int = clampi(roundi(size.x * 0.048), 11, 17)
	var line: float = fs * 1.4
	var counts: Array = foot.get("roles", [])
	var cs: int = fs
	while cs > maxi(10, fs - 2) and _count_lines(font, FULL_COUNTS, cs, wide).size() > 1:
		cs -= 1
	if _count_lines(font, FULL_COUNTS, cs, wide).size() > 1:
		cs = fs   # it wraps all the same, so there's no call to be small
	var lines: Array = _count_lines(font, FULL_COUNTS if counts.is_empty() else counts, cs, wide)
	_foot_top = size.y - pad * 0.9 - line * (2 + maxi(lines.size(), _count_lines(font, FULL_COUNTS, cs, wide).size()))
	var plain: Color = UITheme.color("text").darkened(0.08) if enabled else UITheme.color("muted").darkened(0.3)
	var y: float = _foot_top + line * 0.95
	for words in [foot.get("sizes", ""), ROLES_HEAD if not counts.is_empty() else foot.get("note", "")]:
		if words != "":
			var s: int = fs
			while s > 8 and _wide(font, words, s) > wide:
				s -= 1
			_foot_rows.append({"y": y, "size": s, "parts": [[words, plain, (size.x - _wide(font, words, s)) / 2.0]], "marks": []})
		y += line
	if not counts.is_empty():
		for l in lines:
			var row := {"y": y, "size": cs, "parts": [], "marks": []}
			var x: float = (size.x - _line_wide(font, l, cs)) / 2.0
			for i in range(l.size()):
				if i > 0:
					row.marks.append(x + cs * 0.75)
					x += cs * 1.5
				row.parts.append([l[i][0], UITheme.color(SIDE_COLOR[l[i][1]]) if enabled else plain, x])
				x += _wide(font, l[i][0], cs)
			_foot_rows.append(row)
			y += line
	return _foot_top - line * 0.8

## The counts split over the fewest lines that fit, as evenly as they go; a count is never broken.
func _count_lines(font: Font, counts: Array, fs: int, wide: float) -> Array:
	for n in range(1, counts.size()):
		var each: int = ceili(counts.size() / float(n))
		var lines: Array = []
		for i in range(0, counts.size(), each):
			lines.append(counts.slice(i, i + each))
		if lines.all(func(l): return _line_wide(font, l, fs) <= wide):
			return lines
	return counts.map(func(c): return [c])

func _line_wide(font: Font, counts: Array, fs: int) -> float:
	var sum: float = (counts.size() - 1) * fs * 1.5
	for c in counts:
		sum += _wide(font, c[0], fs)
	return sum

static func _wide(font: Font, words: String, fs: int) -> float:
	return font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x

## The ribbon sits across the middle of the top edge, half on the card, so it's clear of the name and the ornament.
func _lay_out_ribbon() -> void:
	_ribbon.visible = badge != ""
	_ribbon_words.visible = badge != ""
	_ribbon_words.text = badge
	var fs: int = clampi(roundi(size.x * 0.056), 12, 18)
	_ribbon_words.add_theme_font_size_override("font_size", fs)
	_ribbon_words.add_theme_color_override("font_color", UITheme.color("ink"))
	var wide: float = _ribbon_words.get_theme_font("font").get_string_size(badge, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + fs * 2.6
	var tall: float = fs * 1.75
	_ribbon.position = Vector2((size.x - wide) / 2.0, -tall * 0.52)
	_ribbon.size = Vector2(wide, tall)
	_ribbon_words.position = _ribbon.position
	_ribbon_words.size = _ribbon.size
	_ribbon.queue_redraw()

## A paper ribbon with folded, notched ends.
func _draw_ribbon() -> void:
	var z: Vector2 = _ribbon.size
	var paper: Color = UITheme.color("accent")
	var tail: float = z.y * 0.62
	var drop: float = z.y * 0.20
	for s in [-1.0, 1.0]:
		var edge: float = 0.0 if s < 0.0 else z.x
		var inner: float = edge - s * tail * 0.35
		var outer: float = edge + s * tail
		# The end, a step lower and darker, then the fold it turns behind.
		_ribbon.draw_colored_polygon(PackedVector2Array([Vector2(inner, drop), Vector2(outer, drop), Vector2(outer - s * tail * 0.45, drop + z.y / 2.0),
			Vector2(outer, drop + z.y), Vector2(inner, drop + z.y)]), paper.darkened(0.34))
		_ribbon.draw_colored_polygon(PackedVector2Array([Vector2(inner, z.y), Vector2(edge, z.y), Vector2(inner, z.y + drop)]), paper.darkened(0.62))
	_ribbon.draw_rect(Rect2(Vector2.ZERO, z), paper)
	_ribbon.draw_rect(Rect2(Vector2(0, 1.5), Vector2(z.x, 1.0)), Color(1, 1, 1, 0.35))
	_ribbon.draw_rect(Rect2(Vector2(0, z.y - 2.5), Vector2(z.x, 1.0)), Color(0.3, 0.18, 0.05, 0.35))

## How tall the words stand at a size, with the gaps between their lines.
func _tall(face: Font, ws: int, wide: float) -> float:
	var tall: float = face.get_multiline_string_size(description, HORIZONTAL_ALIGNMENT_CENTER, wide, ws).y
	return tall + tall / maxf(face.get_height(ws), 1.0) * _words.get_theme_constant("line_spacing")

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var gold: Color = UITheme.color("border")
	if not enabled:
		draw_style_box(UITheme.flat(Color(FACE.darkened(0.35), 0.65), Color.TRANSPARENT, 0, CORNER, 0), r)
		_dashes(r.grow(-1.0), Color(UITheme.color("muted"), 0.45))
		_ornament(Color(UITheme.color("muted"), 0.35), false)
		_draw_foot(Color(UITheme.color("muted"), 0.35))
		return
	draw_style_box(UITheme.flat(FACE, gold.darkened(0.1), 2, CORNER, 0), r)
	draw_style_box(UITheme.flat(Color.TRANSPARENT, Color(gold, 0.28), 1, CORNER - 6, 0), r.grow(-8.0))
	if art != null:
		var room := Rect2(size.x * 0.1, size.y * 0.06, size.x * 0.8, _name_top() - size.y * 0.08)
		var k: float = minf(room.size.x / art.get_width(), room.size.y / art.get_height())
		var sz := Vector2(art.get_size()) * k
		draw_texture_rect(art, Rect2(room.get_center() - sz / 2.0, sz), false)
	else:
		_ornament(glow, true)
	# A rule between the name and the words.
	var y: float = _words.position.y - size.y * 0.028
	var mid: float = size.x / 2.0
	for s in [-1.0, 1.0]:
		draw_line(Vector2(mid + s * 9.0, y), Vector2(mid + s * size.x * 0.32, y), Color(gold, 0.55), 1.0, true)
	_diamond(Vector2(mid, y), 4.0, Color(gold, 0.8))
	_draw_foot(gold)

func _draw_foot(mark: Color) -> void:
	if _foot_rows.is_empty():
		return
	draw_line(Vector2(size.x * 0.12, _foot_top - 3.0), Vector2(size.x * 0.88, _foot_top - 3.0), Color(mark, mark.a * 0.35), 1.0, true)
	var font: Font = _words.get_theme_font("font")
	for row in _foot_rows:
		for p in row.parts:
			draw_string(font, Vector2(p[2], row.y), p[0], HORIZONTAL_ALIGNMENT_LEFT, -1, row.size, p[1])
		for x in row.marks:
			_diamond(Vector2(x, row.y - row.size * 0.3), row.size * 0.2, Color(mark, mark.a * 0.8))

## A lamp of the card's own colour: a diamond in a ring, with short rays.
func _ornament(color: Color, lit: bool) -> void:
	var at := Vector2(size.x / 2.0, size.y * (0.25 if size.y > 330.0 else 0.225))
	var r: float = minf(size.x, size.y * 0.7) * 0.15
	if not foot.is_empty():   # the name sits higher
		at.y = _name_top() * 0.53
		r = minf(r, _name_top() * 0.265)
	if lit:
		for i in range(6):
			draw_circle(at, r * (2.0 - i * 0.2), Color(color, 0.028))
	for i in range(16):
		var d := Vector2.from_angle(i * TAU / 16.0)
		draw_line(at + d * r * 1.22, at + d * r * (1.62 if i % 2 == 0 else 1.4), Color(color, color.a * 0.7), 1.5, true)
	draw_arc(at, r, 0.0, TAU, 64, color, 2.0, true)
	draw_arc(at, r * 0.86, 0.0, TAU, 64, Color(color, color.a * 0.45), 1.0, true)
	_diamond(at, r * 0.5, color)
	if lit:
		_diamond(at, r * 0.26, color.lightened(0.55))

func _diamond(at: Vector2, r: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([at + Vector2(0, -r * 1.25), at + Vector2(r, 0), at + Vector2(0, r * 1.25), at + Vector2(-r, 0)]), color)

func _dashes(r: Rect2, color: Color) -> void:
	var c := float(CORNER)
	for side in [[Vector2(c, 0), Vector2(r.size.x - c, 0)], [Vector2(r.size.x, c), Vector2(r.size.x, r.size.y - c)],
			[Vector2(r.size.x - c, r.size.y), Vector2(c, r.size.y)], [Vector2(0, r.size.y - c), Vector2(0, c)]]:
		draw_dashed_line(r.position + side[0], r.position + side[1], color, 1.5, 9.0, true, true)
	for k in [[Vector2(c, c), PI], [Vector2(r.size.x - c, c), PI * 1.5], [r.size - Vector2(c, c), 0.0], [Vector2(c, r.size.y - c), PI * 0.5]]:
		draw_arc(r.position + k[0], c, k[1] + 0.2, k[1] + PI / 2.0 - 0.2, 8, color, 1.5, true)
