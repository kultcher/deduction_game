## A small pale-green "free" tag at the right end of an answer that doesn't use one of the
## player's questions, in place of the "(free)" that ended its label (Michael, Dec 21; playtest
## 35941, U8: option A of the mockup, with its tooltip). The gold dot (ui/option_badge.gd) is
## a different mark: it says an option is new, not that it costs nothing.
extends RefCounted

const NAME := "FreeTag"
const TEXT := "free"
const TIP := "Answering doesn't use one of your questions."
const INK := Color(0.18, 0.36, 0.22)
const FILL := Color(0.80, 0.88, 0.74)
const EDGE := Color(0.30, 0.48, 0.32)
const GAP := 10.0   # between the label and the tag
const INSET := 8.0  # from the button's right edge


## Tag button `b` (idempotent) and give it the tooltip, under any line of its own the button
## already has (a promise's; Michael, Dec 22). The button widens to fit its label and
## the tag, so the tag never covers the words.
static func mark(b: Button) -> void:
	if b == null or b.has_node(NAME):
		return
	var tag := Label.new()
	tag.name = NAME
	tag.text = TEXT
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_theme_font_size_override("font_size", 13)
	tag.add_theme_color_override("font_color", INK)
	var sb := StyleBoxFlat.new()
	sb.bg_color = FILL
	sb.border_color = EDGE
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 7
	sb.content_margin_right = 7
	sb.content_margin_bottom = 1
	tag.add_theme_stylebox_override("normal", sb)
	tag.anchor_left = 1.0
	tag.anchor_right = 1.0
	tag.anchor_top = 0.5
	tag.anchor_bottom = 0.5
	tag.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	tag.grow_vertical = Control.GROW_DIRECTION_BOTH
	tag.offset_right = -INSET
	b.add_child(tag)
	b.tooltip_text = TIP if b.tooltip_text == "" else b.tooltip_text + "\n" + TIP
	_fit(b, tag)
	# The label's width depends on the theme's font, known once the button is in the tree.
	if not b.is_inside_tree():
		b.tree_entered.connect(func(): _fit(b, tag), CONNECT_ONE_SHOT)


static func tagged(b: Control) -> bool:
	return b != null and b.has_node(NAME)


static func _fit(b: Button, tag: Label) -> void:
	var font: Font = b.get_theme_font("font")
	var size: int = b.get_theme_font_size("font_size")
	var text_w: float = font.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x if font != null else 0.0
	var pad: float = 0.0
	var style: StyleBox = b.get_theme_stylebox("normal")
	if style != null:
		pad = style.get_margin(SIDE_LEFT) + style.get_margin(SIDE_RIGHT)
	b.custom_minimum_size.x = maxf(b.custom_minimum_size.x, text_w + pad + GAP + tag.get_combined_minimum_size().x + INSET)
