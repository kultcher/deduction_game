## What stands in for a picture that isn't in this build (Michael, Dec 26: a version of the game with none of the AI art in it, for players who
## object to it). People are their initial in a circle, in their own colour; a map marker that means something on its own is a plain word. Anything
## else gets nothing, and its place falls back to the flat colours and text the theme already has.
## Drawn here from the bundled font, never loaded. In the normal build nothing is missing, so nothing here runs.
extends RefCounted

const C = preload("res://sim/content.gd")
const FONT := "res://fonts/berenika/Berenika-Book.ttf"
## The size of the picture each one stands in for, so every screen frames it as it would the art.
const PEOPLE := {"art/portraits/": Vector2i(372, 440), "art/standees/": Vector2i(416, 520)}
const LARGE := Vector2i(778, 921)
## A marker's word (approved by Michael, Dec 26), and the size of the picture it stands in for.
const WORDS := {"ui/map_markers/speech_free": ["Free", Vector2i(415, 320)], "ui/map_markers/speech_busy": ["Busy", Vector2i(401, 320)],
	"ui/map_markers/tavern_gossip": ["Gossip", Vector2i(480, 320)], "ui/map_markers/town_hall_records": ["Records", Vector2i(520, 320)],
	"ui/map_markers/scene_unsearched": ["?", Vector2i(320, 320)], "ui/map_markers/scene_searched": ["Done", Vector2i(320, 320)]}
const PAPER := Color(0.94, 0.89, 0.77)
const INK := Color(0.17, 0.13, 0.09)

## Whether this build came without its art.
static func needed() -> bool:
	return not ResourceLoader.exists("res://assets/art/portraits/agnes.png")

## A flat plaque in the missing one's colour (its writing is chosen to be read on that colour), or null for any other frame.
const PLAQUES := {"ui/plaque_cream": Color("f1e4c4"), "ui/plaque_gold": Color("e6c36a"), "ui/plaque_red": Color("9e2f28"), "ui/plaque_grey": Color("b9b09c")}
## Your good or evil mark is the border's colour (ui/cast_list.gd).
const MARKS := {"_good": Color("3f63ad"), "_evil": Color("b3262b")}
static func plaque(rel: String, content: Array) -> StyleBoxFlat:
	if rel.ends_with("_dead"):
		var faded: StyleBoxFlat = plaque(rel.trim_suffix("_dead"), content)
		if faded != null:
			var grey: float = faded.bg_color.get_luminance()
			faded.bg_color = Color(grey, grey, grey)
		return faded
	for mark in MARKS:
		if rel.ends_with(mark):
			var marked: StyleBoxFlat = plaque(rel.trim_suffix(mark), content)
			if marked != null:
				marked.border_color = MARKS[mark]
				marked.set_border_width_all(3)
			return marked
	if not PLAQUES.has(rel):
		return null
	var out := StyleBoxFlat.new()
	out.bg_color = PLAQUES[rel]
	out.border_color = PLAQUES[rel].darkened(0.4)
	out.set_border_width_all(1)
	out.set_corner_radius_all(4)
	for i in 4:
		out.set_content_margin([SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM][i], content[i])
	return out

## An image for the missing `rel` (as UITheme.tex names it), or null where its place should fall back.
static func image(rel: String) -> Image:
	for dir in PEOPLE:
		if rel.begins_with(dir):
			return person(rel.trim_prefix(dir), PEOPLE[dir], dir == "art/standees/")
	if rel.begins_with("ui/checkbox_"):
		return _checkbox("_on" in rel, "disabled" in rel)
	if WORDS.has(rel):
		return word(WORDS[rel][0], WORDS[rel][1])
	return null

## The picture at `path`, or a clear one of `size` where it's missing, for a screen that measures its picture to lay itself out.
static func or_clear(path: String, size: Vector2i) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path)
	return ImageTexture.create_from_image(Image.create(size.x, size.y, false, Image.FORMAT_RGBA8))

## Someone's initial in a circle, in a picture of `size`: where a portrait's face is, so a circular crop takes the whole of it, or on the
## ground for a `standing` figure.
static func person(id: String, size: Vector2i, standing: bool = false) -> Image:
	var who: Array = C.CAST.filter(func(c): return c.id == id)
	if who.is_empty():
		return null
	var out := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var r: float = size.x / 2.0
	var at := Vector2(r, size.y - r if standing else size.x * 0.58)
	_disc(out, at, r, C.npc_color(id).darkened(0.35))
	_disc(out, at, r * 0.94, C.npc_color(id).lerp(Color.WHITE, 0.1))
	_write(out, str(who[0].name).substr(0, 1), at, int(size.x * 0.62), INK)
	return out

## A word on a slip of paper, across the middle of a picture of `size`.
static func word(text: String, size: Vector2i) -> Image:
	var px := int(minf(size.y * 0.5, 100.0 * (size.x - 50.0) / _measure(text, 100)))
	var tall: int = mini(size.y, int(px * 1.35))
	var slip := Rect2i(0, (size.y - tall) / 2, size.x, tall)
	var out := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	out.fill_rect(slip, INK)
	out.fill_rect(slip.grow(-8), PAPER)
	_write(out, text, slip.get_center(), px, INK)
	return out

## A plain box, with a cross in it when it's ticked.
static func _checkbox(ticked: bool, off: bool) -> Image:
	var out := Image.create(22, 22, false, Image.FORMAT_RGBA8)
	out.fill_rect(Rect2i(2, 2, 18, 18), INK)
	out.fill_rect(Rect2i(3, 3, 16, 16), PAPER)
	if ticked:
		for i in 10:
			for wide in 3:
				out.set_pixel(5 + i + wide, 6 + i, Color("7d211b"))
				out.set_pixel(5 + i + wide, 15 - i, Color("7d211b"))
	if off:
		for x in 22:
			for y in 22:
				var c: Color = out.get_pixel(x, y)
				out.set_pixel(x, y, Color(c, c.a * 0.45))
	return out

static func _disc(img: Image, at: Vector2, r: float, color: Color) -> void:
	for y in range(maxi(0, int(at.y - r)), mini(img.get_height(), int(at.y + r) + 1)):
		var half: float = sqrt(maxf(0.0, r * r - (y + 0.5 - at.y) * (y + 0.5 - at.y)))
		for x in range(maxi(0, int(at.x - half)), mini(img.get_width(), int(at.x + half) + 1)):
			var edge: float = clampf(r - Vector2(x + 0.5, y + 0.5).distance_to(at) + 0.5, 0.0, 1.0)
			if edge > 0.0:
				img.set_pixel(x, y, img.get_pixel(x, y).lerp(Color(color, 1.0), edge) if img.get_pixel(x, y).a > 0.0 else Color(color, edge))

static func _measure(text: String, px: int) -> float:
	return (load(FONT) as Font).get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x

## `text` centred on `at` by its own ink, copied glyph by glyph from the font, so it needs no screen.
static func _write(img: Image, text: String, at: Vector2, px: int, color: Color) -> void:
	var font: FontFile = load(FONT)
	var size := Vector2i(px, 0)
	var glyphs: Array = []
	var pen := 0.0
	var box := Rect2()
	for i in text.length():
		var g: int = font.get_glyph_index(px, text.unicode_at(i), 0)
		font.render_glyph(0, size, g)
		var page: int = font.get_glyph_texture_idx(0, size, g)
		if page >= 0:
			var place := Rect2(font.get_glyph_offset(0, size, g) + Vector2(pen, 0), font.get_glyph_size(0, size, g))
			glyphs.append([font.get_texture_image(0, size, page), font.get_glyph_uv_rect(0, size, g), place])
			box = place if box.size == Vector2.ZERO else box.merge(place)
		pen += font.get_glyph_advance(0, px, g).x
	var shift: Vector2 = at - box.get_center()
	for g in glyphs:
		var src: Image = g[0]
		for y in int(g[1].size.y):
			for x in int(g[1].size.x):
				var ink: float = src.get_pixel(int(g[1].position.x) + x, int(g[1].position.y) + y).a
				var to := Vector2i((g[2].position + shift).round()) + Vector2i(x, y)
				if ink > 0.0 and Rect2i(Vector2i.ZERO, img.get_size()).has_point(to):
					img.set_pixelv(to, img.get_pixelv(to).lerp(Color(color, 1.0), ink))
