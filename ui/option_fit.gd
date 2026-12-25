## Keeps an option button inside the width it has: one too wide for it wraps its words (Michael, Dec 24: on the Steam
## Deck the longest option pushed the others off the panel). One that fits is left as it was.
extends RefCounted

const FreeTag = preload("res://ui/free_tag.gd")
const OWN_WIDTH := &"own_width"     # the width it asked for before any wrapping (a free tag widens it)
const STYLES := ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]


static func fit(b: Button, room: float) -> void:
	if not b.has_meta(OWN_WIDTH):
		b.set_meta(OWN_WIDTH, b.custom_minimum_size.x)
	b.autowrap_mode = TextServer.AUTOWRAP_OFF
	b.custom_minimum_size.x = b.get_meta(OWN_WIDTH)
	for s in STYLES:
		b.remove_theme_stylebox_override(s)
	if b.get_combined_minimum_size().x <= room:
		return
	var tag: Control = b.get_node_or_null(FreeTag.NAME)
	if tag != null:
		# The wrapped words stop short of the tag, as the unwrapped ones do.
		var kept: float = tag.get_combined_minimum_size().x + FreeTag.GAP
		for s in STYLES:
			var style: StyleBox = b.get_theme_stylebox(s).duplicate()
			style.content_margin_right = style.get_margin(SIDE_RIGHT) + kept
			b.add_theme_stylebox_override(s, style)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size.x = room
