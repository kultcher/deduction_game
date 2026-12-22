## Godot draws a plain tooltip on one line, however long: a role's description ran the width of
## the screen (Dec 22, with the tooltips for every button). This wraps each one at the width the
## rich-text tooltips use (ui/formatted_text_label.gd). Presentation only.
extends RefCounted

const WIDTH := 480.0


## Wrap every tooltip the tree shows from now on. Safe to call again.
static func watch(node: Node) -> void:
	var tree := node.get_tree()
	if tree == null or tree.has_meta("tooltip_wrap_installed"):
		return
	tree.set_meta("tooltip_wrap_installed", true)
	tree.node_added.connect(func(n: Node):
		if n is Label and n.theme_type_variation == &"TooltipLabel":
			fit(n))


## Wrap one tooltip's label if it's wider than WIDTH; a short one keeps its own size.
static func fit(tip: Label) -> void:
	var font: Font = tip.get_theme_font("font")
	var px: int = tip.get_theme_font_size("font_size")
	if font == null:
		return
	# The main window's width, not the tooltip's own: its popup isn't open yet, and reports a
	# small default size (review of #1253).
	var window_w: float = tip.get_tree().root.get_visible_rect().size.x if tip.is_inside_tree() else 0.0
	var width: float = minf(WIDTH, window_w * 0.75) if window_w > 0.0 else WIDTH
	var widest: float = 0.0
	for line in tip.text.split("\n"):
		widest = maxf(widest, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x)
	if widest <= width:
		return
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# The wrapped height, measured up front: Godot sizes the tooltip from its minimum size and
	# under-measures a wrapped label.
	tip.custom_minimum_size = Vector2(width, font.get_multiline_string_size(tip.text, HORIZONTAL_ALIGNMENT_LEFT, width, px).y + 4.0)
