## Eligible rich-text surfaces share a bounded, wrapping paper tooltip for role hints.
extends RichTextLabel

signal manual_requested(id: String)

var manual_under_pointer := false
var card_links_require_modifier := false
## Shown over a link to a card. A role or term in the link keeps its own tooltip: Godot asks
## _get_tooltip only where the text has no hint.
var card_link_tip := ""
var _over_card := false

func _init() -> void:
	meta_hover_started.connect(func(meta):
		manual_under_pointer = not manual_id(meta).is_empty()
		_over_card = int(meta.get("card", 0)) > 0 if meta is Dictionary else str(meta).begins_with("card:"))
	meta_hover_ended.connect(func(_meta): reset_hover())
	mouse_exited.connect(reset_hover)
	visibility_changed.connect(func():
		if not is_visible_in_tree():
			reset_hover())
	meta_clicked.connect(func(meta):
		var id := manual_id(meta)
		if opens_manual(meta):
			manual_requested.emit(id))

func reset_hover() -> void:
	manual_under_pointer = false
	_over_card = false

func _get_tooltip(_at: Vector2) -> String:
	return card_link_tip if _over_card and card_link_tip != "" else tooltip_text

func opens_manual(meta) -> bool:
	return not manual_id(meta).is_empty() and (
		not card_links_require_modifier or int(meta.get("card", 0)) == 0 or Input.is_key_pressed(KEY_CTRL))

static func manual_id(meta) -> String:
	return str(meta.get("manual_id", "")) if meta is Dictionary else ""

const UITheme = preload("res://ui/theme.gd")

func _make_custom_tooltip(for_text: String) -> Object:
	if for_text.strip_edges().is_empty():
		return null
	var tip = Label.new()
	tip.text = for_text
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var vw: float = get_viewport_rect().size.x
	tip.custom_minimum_size.x = minf(480, vw * 0.75) if vw > 0 else 480.0
	tip.add_theme_font_override("font", UITheme.serif())
	tip.add_theme_font_size_override("font_size", 16)
	tip.add_theme_color_override("font_color", UITheme.color("ink"))
	# Measure the wrapped height up front: Godot places the tooltip from its minimum size and
	# under-measures an autowrapped Label, so long tips ran off the bottom of the window.
	var font: Font = tip.get_theme_font("font")
	if font != null:
		tip.custom_minimum_size.y = font.get_multiline_string_size(for_text, HORIZONTAL_ALIGNMENT_LEFT, tip.custom_minimum_size.x, 16).y + 4
	return tip
