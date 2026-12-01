## Small floating progress card shown centred above the text log when a command takes longer
## than SHOW_DELAY seconds on a worker thread (Michael, Dec 1).
extends PanelContainer

const UITheme = preload("res://ui/theme.gd")

const SHOW_DELAY := 1.5
const RING_SIZE := 56.0
const RING_THICKNESS := 4.5

class _CircularRing extends Control:
	var ratio: float = 0.0
	var track_color: Color = Color(0.66, 0.65, 0.68, 0.28)
	var fill_color: Color = Color(0.95, 0.83, 0.52)

	func _draw() -> void:
		var center: Vector2 = size * 0.5
		var radius: float = minf(size.x, size.y) * 0.5 - 5.0
		if radius <= 1.0:
			return
		draw_arc(center, radius, 0.0, TAU, 48, track_color, RING_THICKNESS, true)
		if ratio > 0.001:
			draw_arc(center, radius, -PI * 0.5, -PI * 0.5 + clampf(ratio, 0.0, 1.0) * TAU, 48, fill_color, RING_THICKNESS, true)

var title_label: Label
var ring: _CircularRing
var pct_label: Label

var active: bool = false
var elapsed: float = 0.0
var step_elapsed: float = 0.0
var done_steps: int = 0
var expected_steps: int = 1
var progress: float = 0.0

var _mutex := Mutex.new()
var _thread_done: int = 0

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

func begin(expected: int = 1) -> void:
	_mutex.lock()
	_thread_done = 0
	_mutex.unlock()
	active = true
	visible = false
	elapsed = 0.0
	step_elapsed = 0.0
	done_steps = 0
	expected_steps = maxi(1, expected)
	progress = 0.0
	ring.ratio = 0.0
	pct_label.text = "0%"

## Thread-safe step counter bumped after each NPC belief refresh on the worker thread.
func note_step() -> void:
	_mutex.lock()
	_thread_done += 1
	_mutex.unlock()

func finish() -> void:
	active = false
	visible = false
	elapsed = 0.0
	step_elapsed = 0.0
	done_steps = 0
	progress = 0.0
	ring.ratio = 0.0
	pct_label.text = "0%"

func tick(delta: float) -> void:
	if not active:
		return
	var step_delta: float = maxf(0.0, delta)
	elapsed += step_delta
	step_elapsed += step_delta
	_mutex.lock()
	var td: int = _thread_done
	_mutex.unlock()
	if td > done_steps:
		done_steps = td
		step_elapsed = 0.0
		if done_steps >= expected_steps:
			expected_steps = done_steps + 1
	var base: float = float(done_steps) / float(expected_steps)
	var within_step: float = 0.85 * (1.0 - exp(-step_elapsed / 0.9))
	var raw: float = clampf(base + within_step / float(expected_steps), 0.0, 0.99)
	progress = maxf(progress, raw)
	if elapsed >= SHOW_DELAY:
		visible = true
		ring.ratio = progress
		pct_label.text = "%d%%" % roundi(progress * 100.0)
		ring.queue_redraw()
