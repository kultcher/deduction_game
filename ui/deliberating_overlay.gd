## Small floating progress card shown centred above the text log before a command that is
## expected to take longer than SHOW_DELAY seconds runs on the main thread (Michael, Dec 1).
extends PanelContainer

const UITheme = preload("res://ui/theme.gd")

const SHOW_DELAY := 1.5
const THREAD_SHOW_DELAY := 0.4
const RING_SIZE := 56.0
const RING_THICKNESS := 4.5

class _CircularRing extends Control:
	var ratio: float = 0.0
	var indeterminate: bool = false
	var spin_angle: float = 0.0
	var track_color: Color = Color(0.66, 0.65, 0.68, 0.28)
	var fill_color: Color = Color(0.95, 0.83, 0.52)

	func _draw() -> void:
		var center: Vector2 = size * 0.5
		var radius: float = minf(size.x, size.y) * 0.5 - 5.0
		if radius <= 1.0:
			return
		draw_arc(center, radius, 0.0, TAU, 48, track_color, RING_THICKNESS, true)
		if indeterminate:
			draw_arc(center, radius, spin_angle, spin_angle + 0.6 * PI, 24, fill_color, RING_THICKNESS, true)
		elif ratio > 0.001:
			draw_arc(center, radius, -PI * 0.5, -PI * 0.5 + clampf(ratio, 0.0, 1.0) * TAU, 48, fill_color, RING_THICKNESS, true)

var title_label: Label
var ring: _CircularRing
var pct_label: Label
var progress: float = 0.0

func _init() -> void:
	name = "DeliberatingOverlay"
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(168, 0)
	add_theme_stylebox_override("panel", UITheme.flat(UITheme.color("popup"), UITheme.color("border"), 2, 18, 14))

	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 8)
	add_child(box)

	title_label = Label.new()
	title_label.text = "Deliberating..."
	title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_color_override("font_color", UITheme.color("accent"))
	title_label.add_theme_font_size_override("font_size", 16)
	box.add_child(title_label)

	ring = _CircularRing.new()
	ring.custom_minimum_size = Vector2(RING_SIZE, RING_SIZE)
	ring.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.track_color = Color(UITheme.color("muted"), 0.28)
	ring.fill_color = UITheme.color("accent")
	box.add_child(ring)

	pct_label = Label.new()
	pct_label.text = "0%"
	pct_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pct_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pct_label.add_theme_color_override("font_color", UITheme.color("text"))
	pct_label.add_theme_font_size_override("font_size", 15)
	box.add_child(pct_label)

func _process(delta: float) -> void:
	if visible and ring != null and ring.indeterminate:
		ring.spin_angle = fmod(ring.spin_angle + delta * TAU * 0.9, TAU)
		ring.queue_redraw()

func show_indeterminate() -> void:
	progress = 0.0
	ring.ratio = 0.0
	ring.indeterminate = true
	ring.visible = true
	pct_label.text = ""
	pct_label.visible = false
	visible = true
	ring.queue_redraw()

func show_progress(ratio: float = 0.0) -> void:
	ring.indeterminate = false
	ring.visible = true
	pct_label.visible = true
	progress = clampf(ratio, 0.0, 1.0)
	ring.ratio = progress
	pct_label.text = "%d%%" % roundi(progress * 100.0)
	visible = true
	ring.queue_redraw()

func finish() -> void:
	visible = false
	progress = 0.0
	ring.ratio = 0.0
	ring.indeterminate = false
	ring.spin_angle = 0.0
	ring.visible = true
	pct_label.text = "0%"
	pct_label.visible = true
