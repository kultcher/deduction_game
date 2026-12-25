## A small gold dot on a dialogue option that's only there because something happened: an
## apology owed, a hint given at the meeting, a gift now claimed. It also goes on the option
## that opens a menu holding one, so the player knows new options exist even when they're
## nested (Michael, Dec 18). It's a mark, not words, so it carries no wording of its own.
extends RefCounted

const NAME := "ContextBadge"
const COLOR := Color(0.86, 0.66, 0.18)
const SIZE := 16.0
const EDGE := Color(0.35, 0.2, 0.08)  # a dark rim, so it reads on paper and on the dark board


## Mark button `b` (idempotent). The dot sits on the button's top-right corner, like a notice
## pinned there, above the label and the ▸ arrow (which are centred on the row).
static func mark(b: Control) -> void:
	if b == null or b.has_node(NAME):
		return
	var dot := Panel.new()
	dot.name = NAME
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = COLOR
	sb.set_corner_radius_all(int(SIZE))
	sb.border_color = EDGE
	sb.set_border_width_all(2)
	dot.add_theme_stylebox_override("panel", sb)
	dot.anchor_left = 1.0
	dot.anchor_right = 1.0
	dot.anchor_top = 0.0
	dot.anchor_bottom = 0.0
	dot.offset_left = -SIZE + 2.0
	dot.offset_right = 2.0
	dot.offset_top = -2.0
	dot.offset_bottom = SIZE - 2.0
	b.add_child(dot)


static func marked(b: Control) -> bool:
	return b != null and b.has_node(NAME)
