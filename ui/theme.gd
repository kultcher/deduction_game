## The UI's skin in one place: palette, fonts, and the art for frames, plaques and cards.
## The look is "dark papercraft": navy boards, cream paper, gold edges, red accents.
## Art comes from assets/ui (cut from the sheets in assets/ui/source by
## tools/slice_sheets.py). Every piece is optional: missing art falls back to flat colour.
extends RefCounted

const UI = "res://assets/ui/"

## Palette. Character colours stay in content.gd (C.npc_color); on paper use ink_of().
const COLORS = {
	"bg": Color(0.09, 0.11, 0.17),          # the board behind everything (navy)
	"panel": Color(0.07, 0.09, 0.14, 0.98), # inset panels
	"panel_alt": Color(0.11, 0.14, 0.21),   # alternate rows, raised strips
	"popup": Color(0.1, 0.12, 0.19),
	"border": Color(0.78, 0.6, 0.27),       # gold edging
	"paper": Color(0.94, 0.89, 0.77),
	"paper_dim": Color(0.82, 0.76, 0.63),
	"ink": Color(0.17, 0.13, 0.09),
	"ink_soft": Color(0.38, 0.31, 0.23),
	"red": Color(0.62, 0.2, 0.17),
	"accent": Color(0.95, 0.83, 0.52),      # headings and active filters, on navy
	"text": Color(0.93, 0.89, 0.8),         # body text on navy
	"muted": Color(0.66, 0.65, 0.68),
	"heard": Color(0.76, 0.74, 0.78),       # cards someone told you
	"role_good": Color(0.25, 0.60, 0.90),   # deeper blue than Nisha; reserved for role words
	"role_evil": Color(0.94, 0.28, 0.28),   # reserved red for evil role words
	"role_secret": Color(0.72, 0.55, 0.95), # violet for secret words, on navy
	# Team colours for role names and icons on paper (the script sheet), Clocktower-style.
	"role_good_ink": Color(0.12, 0.36, 0.68),
	"role_secret_ink": Color(0.42, 0.22, 0.6),
	"role_evil_ink": Color(0.66, 0.12, 0.12),
	"deduction": Color(0.95, 0.8, 0.45),
	"hidden": Color(0.45, 0.45, 0.5),
	"string": Color(0.78, 0.13, 0.12),      # red string on the board
	# Selection and presence marks (Limner, Nov 30): see selected_card_style() and ui/board_marks.gd.
	"selected": Color(0.62, 0.91, 0.95),    # light cyan: the Case Workshop's selected card
	"presence_visit": Color(0.95, 0.83, 0.52, 0.55),   # where you spent a day phase
	"presence_lookout": Color(0.7, 0.8, 1.0, 0.55),    # a night you kept a vigil
}

static func color(name: String) -> Color:
	return COLORS.get(name, Color.WHITE)

## The selected card's halo (Michael, Nov 30): a light cyan ring just outside the card with a
## soft glow. Draw it with the card's own rect *before* the card, so the ring sits on the canvas
## and reads on every paper while the card keeps its own edge. Cost: one style box with a
## shadow, on the one selected card.
static func selected_card_style(zoom: float = 1.0) -> StyleBoxFlat:
	var c: Color = color("selected")
	var halo = StyleBoxFlat.new()
	halo.draw_center = false
	halo.border_color = c
	halo.set_border_width_all(maxi(2, roundi(3 * zoom)))
	halo.set_corner_radius_all(8)
	halo.set_expand_margin_all(maxf(3.0, 4.0 * zoom))
	halo.shadow_color = Color(c, 0.45)
	halo.shadow_size = maxi(4, roundi(12 * zoom))
	return halo

const HIDDEN_CARD_ALPHA = 0.42
const DEPRECATED_CARD_ALPHA = 0.5

static func card_color(card: Dictionary, tint: Color = Color.WHITE) -> Color:
	var alpha: float = HIDDEN_CARD_ALPHA if card.get("hidden", false) else (DEPRECATED_CARD_ALPHA if card.get("withdrawn", false) else 1.0)
	return tint * Color(1, 1, 1, alpha)

## A character colour made dark enough to read on cream paper.
static func ink_of(c: Color) -> Color:
	return Color.from_hsv(c.h, minf(1.0, c.s * 1.1 + 0.25), 0.42)

static var _cache = {}

## How many entries each texture cache keeps before dropping the oldest. Map zoom asks for a new
## size every frame, so unbounded caches grew without limit (release audit, Nov 27).
const TEX_CACHE_MAX = 256
const NINE_CACHE_MAX = 96

## Stores `value` under `key`, first dropping the oldest entries if the cache is full (a
## Dictionary keeps insertion order).
static func _remember(cache: Dictionary, key, value, cap: int) -> void:
	while cache.size() >= cap:
		cache.erase(cache.keys()[0])
	cache[key] = value

## A texture from assets (path relative to res://assets/, no extension), or null. Loads the
## imported resource when there is one, else the PNG directly (headless runs, fresh art).
## `box`: when given, the image is fitted inside that box (never enlarged) and padded with
## transparency to exactly the box, so every icon in a PopupMenu is the same size and its
## rows come out even (workshop dropdowns, Dec 1).
const PORTRAIT_MENU_BOX = Vector2i(40, 40)
const ROLE_MENU_BOX = Vector2i(24, 24)
static func tex(rel: String, scale: float = 1.0, box: Vector2i = Vector2i.ZERO):
	var key = "%s@%.3f@%dx%d" % [rel, scale, box.x, box.y]
	if _cache.has(key):
		return _cache[key]
	var path = "res://assets/" + rel + ".png"
	var t = null
	if scale == 1.0 and box == Vector2i.ZERO and ResourceLoader.exists(path):
		t = load(path)
	if t == null:
		var img: Image = _source_image(rel)
		if img != null:
			t = ImageTexture.new()
			_fill(t, img, scale, box)
			if scale < 1.0 or box != Vector2i.ZERO:
				if _shrunk.size() >= TEX_CACHE_MAX * 2:   # a map zoom makes and drops hundreds
					_shrunk = _shrunk.filter(func(made): return made[0].get_ref() != null)
				_shrunk.append([weakref(t), rel, scale, box])
	_remember(_cache, key, t, TEX_CACHE_MAX)
	return t

## The whole picture `rel`, as its own copy to work on, or null.
static func _source_image(rel: String) -> Image:
	var path = "res://assets/" + rel + ".png"
	var img: Image = null
	if ResourceLoader.exists(path):
		var r = load(path)
		if r is Texture2D:
			img = r.get_image()
	if img == null and FileAccess.file_exists(path):
		img = Image.load_from_file(ProjectSettings.globalize_path(path))
	if img == null and not ResourceLoader.exists(path):
		img = load("res://ui/stand_in.gd").image(rel)   # a build without the art
	if img == null or img.is_empty():
		return null
	img = img.duplicate()   # without a screen, get_image hands over the art's own picture, and shrinking that would shrink the art
	if img.is_compressed():
		img.decompress()
	return img

## Sharp on big screens (Michael, Nov 27 and Dec 29). Shrunk art used to be stretched back up by the window's scale on
## 1440p and 4K, and blurred. Now it's made with as many pixels as this screen shows it at, up to what the art has, and tells
## the layout its size at 1080p. At 1080p and below it's made exactly as before.
static var _density: float = 1.0
static var _shrunk: Array = []   # [weakref to the texture, rel, scale, box]: what a change of window has to make again

## Matches the shrunk art to the window: call when its size or the UI scale changes. Steps of a third fit 1440p (4/3) and
## 4K (2) exactly, and keep a window being dragged from making the art again at every pixel.
static func fit_window(window: Window) -> void:
	set_density(window.get_final_transform().get_scale().x)

static func set_density(screen_scale: float) -> void:
	var want: float = clampf(ceilf(screen_scale * 3.0 - 0.02) / 3.0, 1.0, 4.0)
	if is_equal_approx(want, _density):
		return
	_density = want
	var alive: Array = []
	for made in _shrunk:
		var t = made[0].get_ref()
		if t == null:
			continue
		alive.append(made)
		var img: Image = _source_image(made[1])
		if img != null:
			_fill(t, img, made[2], made[3])
	_shrunk = alive
	# The grey copies are made again from the new pixels when next drawn.
	_grey_cache.clear()
	for key in _nine_cache.keys():
		if str(key).begins_with("grey|"):
			_nine_cache.erase(key)

## Puts `img` in `t` at `scale` (and inside `box`), at this screen's density.
static func _fill(t: ImageTexture, img: Image, scale: float, box: Vector2i) -> void:
	var size := Vector2i(maxi(1, int(img.get_width() * scale)), maxi(1, int(img.get_height() * scale))) if scale != 1.0 else img.get_size()
	var fit: float = 1.0
	if box.x > 0 and box.y > 0:
		fit = minf(minf(float(box.x) / size.x, float(box.y) / size.y), 1.0)
	var k: float = minf(_density, float(img.get_height()) / (size.y * fit))   # never more pixels than the art has
	if k <= 1.0:
		if scale != 1.0:
			img.resize(size.x, size.y, Image.INTERPOLATE_LANCZOS)
		if box.x > 0 and box.y > 0:
			img = _fit_in_box(img, box)
		t.set_image(img)
		return
	img.resize(maxi(1, roundi(size.x * fit * k)), maxi(1, roundi(size.y * fit * k)), Image.INTERPOLATE_LANCZOS)
	if box.x > 0 and box.y > 0:
		size = box
		img = _fit_in_box(img, Vector2i((Vector2(box) * k).ceil()))
	t.set_image(img)
	t.set_size_override(size)

## Fit `img` inside `box` (never enlarging), centred on a transparent pad of exactly
## `box`. The returned image is always the box size, whatever the source art was.
static func _fit_in_box(img: Image, box: Vector2i) -> Image:
	var fit: float = minf(minf(float(box.x) / float(img.get_width()), float(box.y) / float(img.get_height())), 1.0)
	if fit < 1.0:
		img.resize(maxi(1, int(img.get_width() * fit)), maxi(1, int(img.get_height() * fit)), Image.INTERPOLATE_LANCZOS)
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	var padded: Image = Image.create(box.x, box.y, false, Image.FORMAT_RGBA8)
	padded.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i((box.x - img.get_width()) / 2, (box.y - img.get_height()) / 2))
	return padded

## A nine-slice box from a piece of art, scaled so it's `height` pixels tall (0 = native),
## with corner margins given in pixels of the scaled art. Null if the art is missing.
static var _nine_cache = {}

static func nine(rel: String, height: float, margins: Array, content: Array = []):
	# Whole pixels, for the key and the resize alike, so two heights that share a key can't make
	# different art (Limner) and a zoom's fractional heights don't each make a new texture.
	if height > 0:
		height = maxf(1.0, roundf(height))
	# Margins scale with a zooming height too (map_view.gd), so round them as well.
	margins = margins.map(func(x): return roundf(float(x)))
	content = content.map(func(x): return roundf(float(x)))
	var ck = "%s|%s|%s|%s" % [rel, height, str(margins), str(content)]
	if _nine_cache.has(ck):
		return _nine_cache[ck]
	var sb = _make_nine(rel, height, margins, content)
	_remember(_nine_cache, ck, sb, NINE_CACHE_MAX)
	return sb

## `t` with its colour gone, for the dead (Michael, Jan 1; playtest 79944), or null for null.
static var _grey_cache: Dictionary = {}
static func greyed(t: Texture2D) -> Texture2D:
	if t == null:
		return null
	var key: int = t.get_instance_id()
	if _grey_cache.has(key) and _grey_cache[key][0].get_ref() == t:
		return _grey_cache[key][1]
	var img: Image = t.get_image()
	if img == null:
		return t
	img = img.duplicate()   # with no display, get_image hands back the texture's own
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	img.adjust_bcs(1.0, 1.0, 0.0)
	var out := ImageTexture.create_from_image(img)
	out.set_size_override(Vector2i(t.get_size()))   # it may hold more pixels than it's shown at (_fill; Codex on #1791)
	_remember(_grey_cache, key, [weakref(t), out], TEX_CACHE_MAX)
	return out

static func grey_color(c: Color) -> Color:
	var l: float = c.get_luminance()
	return Color(l, l, l, c.a)

## nine(), with its colour gone.
static func grey_nine(rel: String, height: float, margins: Array):
	var ck := "grey|%s|%s|%s" % [rel, height, str(margins)]
	if _nine_cache.has(ck):
		return _nine_cache[ck]
	var sb = nine(rel, height, margins)
	if sb == null:
		return null
	sb = sb.duplicate()
	if sb is StyleBoxTexture:
		sb.texture = greyed(sb.texture)
	elif sb is StyleBoxFlat:
		sb.bg_color = grey_color(sb.bg_color)
		sb.border_color = grey_color(sb.border_color)
	_remember(_nine_cache, ck, sb, NINE_CACHE_MAX)
	return sb

static func _make_nine(rel: String, height: float, margins: Array, content: Array):
	var full = tex(rel)
	if full == null:
		return load("res://ui/stand_in.gd").plaque(rel, content if not content.is_empty() else margins)
	var s = 1.0 if height <= 0 else height / float(full.get_height())
	var t = tex(rel, s)
	var sb = StyleBoxTexture.new()
	sb.texture = t
	sb.texture_margin_left = margins[0]
	sb.texture_margin_top = margins[1]
	sb.texture_margin_right = margins[2]
	sb.texture_margin_bottom = margins[3]
	var cm: Array = content if not content.is_empty() else margins
	sb.content_margin_left = cm[0]
	sb.content_margin_top = cm[1]
	sb.content_margin_right = cm[2]
	sb.content_margin_bottom = cm[3]
	return sb

static func flat(bg: Color, border: Color = Color(0, 0, 0, 0), width: int = 0, radius: int = 4, margin: int = 8) -> StyleBoxFlat:
	var sb = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(width)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	return sb

## Panel styles by role.
static func panel(name: String = "panel") -> StyleBox:
	match name:
		"popup":
			return flat(color("popup"), color("border"), 1, 4, 10)
		"paper":
			# A framed sheet of paper (profile, notes): the ornate frame if we have it.
			# The corners take in the whole leaf clusters and the inner border's stepped corner
			# (about 112, 96, 98 and 80 px of the 595x318 art; Limner, Nov 29). With 34 px corners
			# the leaves fell into the edges and were stretched into streaks along every side.
			var f = nine("ui/frame_wide", 200, [70, 60, 62, 50], [30, 28, 30, 34])
			return f if f != null else flat(color("paper"), color("border"), 2, 6, 14)
		"titled":
			var t = nine("ui/frame_titled", 320, [30, 46, 30, 30], [20, 42, 20, 18])
			return t if t != null else flat(color("paper"), color("border"), 2, 6, 14)
		"inset":
			return flat(color("panel"), color("border").darkened(0.35), 1, 6, 8)
		"header":
			var h = nine("ui/plaque_red", 34, [12, 10, 12, 10], [16, 4, 16, 4])
			return h if h != null else flat(color("red"), color("border"), 1, 4, 6)
		_:
			return flat(color("panel"), Color(0, 0, 0, 0), 0, 0, 10)

## Round a confirmation window: its edge, with room above for the title.
static func _dialog_frame() -> StyleBox:
	var sb = flat(color("popup"), color("border"), 2, 6, 0)
	sb.expand_margin_left = 4
	sb.expand_margin_right = 4
	sb.expand_margin_bottom = 4
	sb.expand_margin_top = 36
	return sb

static var _serif: Font = null

static func serif() -> Font:
	if _serif != null:
		return _serif
	var f = SystemFont.new()
	f.font_names = PackedStringArray(["Georgia", "Palatino Linotype", "Book Antiqua", "Garamond", "Times New Roman", "DejaVu Serif", "serif"])
	_serif = f
	return f

## The display faces (Michael, Nov 29), with their licences beside them in fonts/:
## Berenika for buttons and plaques, Almendra for the case board's cards (Michael, Dec 19: in place
## of Dumbledor, whose licence barred a product), and Pirata One for headlines with room to
## breathe (Michael, Dec 19: in place of Elementary Gothic Bookhand). Each falls back to the
## serif for any glyph it lacks (the ▾ and ◀ on buttons).
const PLAQUE_FONT = "res://fonts/berenika/Berenika-Book.ttf"
const CARD_FONT = "res://fonts/almendra/Almendra-Regular.ttf"
const HEADLINE_FONT = "res://fonts/pirata_one/PirataOne-Regular.ttf"
static var _faces: Dictionary = {}

static func _face(path: String) -> Font:
	if _faces.has(path):
		return _faces[path]
	var f: Font = load(path) if ResourceLoader.exists(path) else null
	if f == null:
		f = serif()
	else:
		f = f.duplicate()
		f.fallbacks = [serif()]
	_faces[path] = f
	return f

static func plaque_font() -> Font:
	return _face(PLAQUE_FONT)

## The card face with its standard ligatures off: Almendra joins "st" into a long-s "ſt" by
## default, which read as "Conſtance" (Limner; Michael, Dec 19). It drops "fi" too.
static var _card_face: Font = null

static func card_font() -> Font:
	if _card_face == null:
		var base: Font = _face(CARD_FONT)
		var fv := FontVariation.new()
		fv.base_font = base
		fv.opentype_features = {TextServerManager.get_primary_interface().name_to_tag("liga"): 0}
		fv.fallbacks = [serif()]
		_card_face = fv
	return _card_face

static func headline_font() -> Font:
	return _face(HEADLINE_FONT)

## The card face's size for a serif size: its capitals stand as tall as the serif's would.
static func card_size(serif_size: float) -> int:
	var f: Font = card_font()
	var got: float = f.get_ascent(100)
	return int(round(serif_size * serif().get_ascent(100) / got)) if got > 0.0 else int(serif_size)

## The headline face's size for a serif size: a line runs about as wide as the serif's would,
## so a title keeps its place in the layout.
static func headline_size(serif_size: float) -> int:
	var sample: String = "Case Board Vesper's Cross"
	var got: float = headline_font().get_string_size(sample, HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x
	var want: float = serif().get_string_size(sample, HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x
	return int(round(serif_size * want / got)) if got > 0.0 else int(serif_size)

## A label set as a headline at about the room a serif `serif_size` would take.
static func set_headline(label: Control, serif_size: float) -> void:
	label.add_theme_font_override("font", headline_font())
	label.add_theme_font_size_override("font_size", headline_size(serif_size))

## Native rich text needs matching bold/italic faces when its normal font is overridden.
static func font_face(font: Font, bold: bool = false, italic: bool = false) -> Font:
	if font is SystemFont:
		var face = font.duplicate() as SystemFont
		face.font_weight = 700 if bold else 400
		face.font_italic = italic
		return face
	return font

static func rich_text_fonts(label: RichTextLabel, font: Font) -> void:
	label.add_theme_font_override("normal_font", font)
	label.add_theme_font_override("bold_font", font_face(font, true))
	label.add_theme_font_override("italics_font", font_face(font, false, true))
	label.add_theme_font_override("bold_italics_font", font_face(font, true, true))

## The Theme set on the root of each screen.
static func make(mono: Font = null) -> Theme:
	var th = Theme.new()
	th.default_font = serif()
	th.default_font_size = 17
	for t in ["Button", "MenuButton", "OptionButton"]:
		th.set_font("font", t, plaque_font())   # buttons are plaques (Michael, Nov 29)
	if mono != null:
		th.set_font("font", "Tree", mono)
	var ink = color("ink")
	var text = color("text")
	# Buttons are cream paper plaques with ink lettering; pressed ones turn red.
	var normal = nine("ui/plaque_cream", 34, [11, 9, 11, 9], [14, 5, 14, 5])
	var hover = nine("ui/plaque_gold", 34, [11, 9, 11, 9], [14, 5, 14, 5])
	var pressed = nine("ui/plaque_red", 34, [11, 9, 11, 9], [14, 5, 14, 5])
	var disabled = nine("ui/plaque_grey", 34, [11, 9, 11, 9], [14, 5, 14, 5])
	if normal == null:
		normal = flat(color("paper"), color("border"), 1, 4, 6)
		hover = flat(color("paper").lightened(0.1), color("border"), 2, 4, 6)
		pressed = flat(color("red"), color("border"), 1, 4, 6)
		disabled = flat(color("paper_dim"), color("muted"), 1, 4, 6)
	for type in ["Button", "OptionButton", "MenuButton"]:
		th.set_stylebox("normal", type, normal)
		th.set_stylebox("hover", type, hover)
		th.set_stylebox("pressed", type, pressed)
		th.set_stylebox("hover_pressed", type, pressed)
		th.set_stylebox("disabled", type, disabled)
		th.set_stylebox("focus", type, StyleBoxEmpty.new())
		th.set_color("font_color", type, ink)
		th.set_color("font_hover_color", type, ink)
		th.set_color("font_focus_color", type, ink)
		th.set_color("font_pressed_color", type, color("paper"))
		th.set_color("font_hover_pressed_color", type, color("paper"))
		th.set_color("font_disabled_color", type, color("ink_soft"))
		th.set_constant("h_separation", type, 6)
	# Checkboxes and plain labels sit on the navy board.
	th.set_color("font_color", "CheckBox", text)
	th.set_color("font_hover_color", "CheckBox", color("accent"))
	th.set_color("font_pressed_color", "CheckBox", color("accent"))
	th.set_color("font_hover_pressed_color", "CheckBox", color("accent"))
	th.set_color("font_disabled_color", "CheckBox", color("muted"))
	for st in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		th.set_stylebox(st, "CheckBox", StyleBoxEmpty.new())
	# A cream paper square with a gold edge, ticked in red ink (Limner, Nov 28; drawn by
	# tools/art/draw_checkbox_icons.py). Before this, checkboxes drew no box at all.
	for pair in [["unchecked", "checkbox_off"], ["checked", "checkbox_on"],
			["unchecked_disabled", "checkbox_off_disabled"], ["checked_disabled", "checkbox_on_disabled"]]:
		var icon = tex("ui/" + pair[1])
		if icon != null:
			th.set_icon(pair[0], "CheckBox", icon)
	th.set_constant("h_separation", "CheckBox", 8)
	th.set_color("font_color", "Label", text)
	# Text fields: cream with a gold edge.
	var field = flat(color("paper"), color("border"), 1, 3, 6)
	for type in ["LineEdit", "TextEdit"]:
		th.set_stylebox("normal", type, field)
		# The focus box is drawn over the field, so it's an edge only: filled, it covered a
		# read-only field's text in paper the moment it was clicked (Michael, Nov 30).
		var focus = flat(Color(0, 0, 0, 0), color("accent"), 2, 3, 6)
		focus.draw_center = false
		th.set_stylebox("focus", type, focus)
		th.set_color("font_color", type, ink)
		th.set_color("font_placeholder_color", type, color("ink_soft"))
		th.set_color("caret_color", type, ink)
		th.set_color("selection_color", type, Color(0.78, 0.6, 0.27, 0.45))
	# Read-only text (the end-of-game grimoire, lies and talk tabs): light on an inset navy
	# panel, so selecting it reads like the rest of the board.
	th.set_stylebox("read_only", "TextEdit", flat(color("panel"), color("border"), 1, 3, 8))
	th.set_color("font_readonly_color", "TextEdit", color("text"))
	th.set_stylebox("normal", "SpinBox", field)
	# Popups and menus: navy with gold edging.
	th.set_stylebox("panel", "PopupPanel", panel("popup"))
	th.set_stylebox("panel", "PopupMenu", panel("popup"))
	# The confirmation windows ("This spends your only ward…"): the same navy and gold, round the title bar too
	# (Michael, Dec 29; playtest 97629). They were the engine's plain grey, with no edge.
	th.set_stylebox("panel", "AcceptDialog", flat(color("popup"), Color(0, 0, 0, 0), 0, 0, 14))
	th.set_stylebox("embedded_border", "AcceptDialog", _dialog_frame())
	th.set_stylebox("embedded_unfocused_border", "AcceptDialog", _dialog_frame())
	th.set_color("title_color", "AcceptDialog", color("accent"))
	th.set_color("font_color", "PopupMenu", text)
	th.set_color("font_hover_color", "PopupMenu", color("accent"))
	th.set_stylebox("hover", "PopupMenu", flat(color("panel_alt"), color("border"), 1, 3, 4))
	th.set_stylebox("panel", "PanelContainer", panel("panel"))
	# Lists (the card library): an inset navy well.
	th.set_stylebox("panel", "Tree", panel("inset"))
	th.set_stylebox("focus", "Tree", StyleBoxEmpty.new())
	th.set_color("font_color", "Tree", text)
	th.set_color("font_selected_color", "Tree", color("ink"))
	th.set_stylebox("selected", "Tree", flat(color("accent"), Color(0, 0, 0, 0), 0, 3, 2))
	th.set_stylebox("selected_focus", "Tree", flat(color("accent"), Color(0, 0, 0, 0), 0, 3, 2))
	th.set_color("guide_color", "Tree", Color(1, 1, 1, 0.06))
	th.set_stylebox("normal", "RichTextLabel", StyleBoxEmpty.new())
	th.set_color("default_color", "RichTextLabel", text)
	# Tooltips: a slip of paper.
	th.set_stylebox("panel", "TooltipPanel", flat(color("paper"), color("border"), 1, 3, 8))
	th.set_color("font_color", "TooltipLabel", ink)
	th.set_stylebox("grabber_area", "HSlider", flat(color("border")))
	return th
