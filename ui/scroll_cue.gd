## A small cue on a scroll container's top or bottom edge when there's more to see that way
## (Michael, Nov 29: the script window). Wrap a ScrollContainer with ScrollCue.wrap(): the
## returned holder takes the scroll's place in its parent, and two chevron tabs sit over its
## edges, each shown only while there's more past it. They ignore the mouse, so the wheel and
## clicks reach the content beneath.
extends Control

const UITheme = preload("res://ui/theme.gd")
const TAB_SIZE = Vector2(56, 20)

var scroll: ScrollContainer
var up: Control
var down: Control

## Puts `sc` inside a new holder with the cues, at sc's place in its parent (or bare, if it has
## none). Returns the holder.
static func wrap(sc: ScrollContainer) -> Control:
	var holder = new()
	holder.name = "ScrollCueHolder"
	holder.size_flags_horizontal = sc.size_flags_horizontal
	holder.size_flags_vertical = sc.size_flags_vertical
	holder.size_flags_stretch_ratio = sc.size_flags_stretch_ratio
	var parent = sc.get_parent()
	if parent != null:
		var at: int = sc.get_index()
		parent.remove_child(sc)
		parent.add_child(holder)
		parent.move_child(holder, at)
	holder.add_child(sc)
	sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.scroll = sc
	holder.up = holder._tab(true)
	holder.down = holder._tab(false)
	sc.get_v_scroll_bar().value_changed.connect(func(_v): holder.refresh())
	sc.get_v_scroll_bar().changed.connect(holder.refresh)
	sc.resized.connect(holder.refresh)
	holder.refresh.call_deferred()
	return holder

func _get_minimum_size() -> Vector2:
	return scroll.get_combined_minimum_size() if scroll != null else Vector2.ZERO

func _tab(is_up: bool) -> Control:
	var t = Control.new()
	t.name = "MoreAbove" if is_up else "MoreBelow"
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.custom_minimum_size = TAB_SIZE
	t.size = TAB_SIZE
	t.anchor_left = 0.5
	t.anchor_right = 0.5
	t.anchor_top = 0.0 if is_up else 1.0
	t.anchor_bottom = t.anchor_top
	t.offset_left = -TAB_SIZE.x / 2
	t.offset_right = TAB_SIZE.x / 2
	t.offset_top = 2.0 if is_up else -TAB_SIZE.y - 2.0
	t.offset_bottom = t.offset_top + TAB_SIZE.y
	t.visible = false
	t.draw.connect(func(): _draw_tab(t, is_up))
	add_child(t)
	return t

static func _draw_tab(t: Control, is_up: bool) -> void:
	var r = Rect2(Vector2.ZERO, t.size)
	var box = StyleBoxFlat.new()
	box.bg_color = UITheme.color("paper")
	box.border_color = UITheme.color("ink_soft")
	box.set_border_width_all(1)
	box.set_corner_radius_all(6)
	t.draw_style_box(box, r)
	var c = r.get_center()
	var dy: float = -3.0 if is_up else 3.0
	t.draw_polyline(PackedVector2Array([c + Vector2(-7, -dy), c + Vector2(0, dy), c + Vector2(7, -dy)]),
		UITheme.color("ink"), 2.0, true)

## Shows each cue only while there's more past its edge.
func refresh() -> void:
	if scroll == null or up == null:
		return
	var bar = scroll.get_v_scroll_bar()
	var hidden_above: float = bar.value - bar.min_value
	var hidden_below: float = bar.max_value - bar.page - bar.value
	up.visible = hidden_above > 1.0
	down.visible = hidden_below > 1.0
