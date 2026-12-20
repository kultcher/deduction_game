## Known social traits show their continuous scores on an engraved scale, marked from the
## midpoint toward their value. Unlearned traits are a faint dashed scale with a question mark.
extends Control

signal workshop_requested(at_screen: Vector2i, context_menu: bool)

const UITheme = preload("res://ui/theme.gd")

## [trait, label, left extreme (0), right extreme (1), colour]
const ROWS = [
	["privacy", "Privacy", "Open Book", "Secretive", Color(0.86, 0.2, 0.2)],
	["discretion", "Discretion", "Busybody", "Discreet", Color(0.27, 0.32, 0.8)],   # Michael, Dec 18
	["confidence", "Confidence", "Pliable", "Unwavering", Color(0.16, 0.6, 0.3)],
	["composure", "Composure", "Skittish", "Coolheaded", Color(0.93, 0.5, 0.15)],
	["insight", "Insight", "Uncritical", "Discerning", Color(0.1, 0.6, 0.85)],
]
const ROW_H = 36.0

var revealed = {}   # learned trait -> score in [0, 1]
const FLASH_SECONDS = 1.0
var flashes: Dictionary = {} # trait -> seconds left; presentation time only.
var _person = ""
var _observed = false

func _init() -> void:
	custom_minimum_size = Vector2(0, ROW_H * ROWS.size() + 4)
	mouse_filter = Control.MOUSE_FILTER_PASS
	tooltip_text = "Revealed personality traits: double-click or right-click to add to Case Workshop."
	set_process(false)

func _gui_input(ev: InputEvent) -> void:
	if not (ev is InputEventMouseButton and ev.pressed) or revealed.is_empty():
		return
	var row_idx: int = int(floor(ev.position.y / ROW_H))
	if row_idx < 0 or row_idx >= ROWS.size() or not revealed.has(ROWS[row_idx][0]):
		return
	if ev.button_index == MOUSE_BUTTON_LEFT and ev.double_click:
		workshop_requested.emit(preload("res://ui/column_menus.gd").popup_point(self, ev.position), false)
		accept_event()
	elif ev.button_index == MOUSE_BUTTON_RIGHT:
		workshop_requested.emit(preload("res://ui/column_menus.gd").popup_point(self, ev.position), true)
		accept_event()

func reset_observations() -> void:
	revealed = {}
	flashes.clear()
	_person = ""
	_observed = false
	set_process(false)
	queue_redraw()

func show_traits(t: Dictionary, person: String = "") -> void:
	if person != _person:
		flashes.clear()
		_observed = false
		_person = person
	if _observed:
		for key in t:
			if not revealed.has(key): flashes[key] = FLASH_SECONDS
	for key in flashes.keys():
		if not t.has(key): flashes.erase(key)
	revealed = t.duplicate()
	_observed = true
	set_process(not flashes.is_empty())
	queue_redraw()

func _process(delta: float) -> void:
	for key in flashes.keys():
		flashes[key] -= delta
		if flashes[key] <= 0: flashes.erase(key)
	queue_redraw()
	set_process(not flashes.is_empty())

static func fill_rect(track: Rect2, value: float) -> Rect2:
	var middle = track.get_center().x
	var endpoint = track.position.x + track.size.x * clampf(value, 0.0, 1.0)
	if is_equal_approx(endpoint, middle):
		return Rect2(middle - 1, track.position.y, 2, track.size.y)
	return Rect2(minf(middle, endpoint), track.position.y, absf(endpoint - middle), track.size.y)

## The look (Michael, Dec 19, option B of Limner's mock-up): an engraved scale for each
## trait, a ruled line with quarter ticks, the learned reading marked by an inked diamond with
## a stroke from the middle. An unlearned trait is a faint dashed line with a "?" at the
## middle, as distinct as the old "?" track. Tuned by the constants below.
const SIDE_W = 92.0          # room for each extreme's word
const LINE_Y = 23.0          # the rule's height within a row
const INK = Color(0.32, 0.22, 0.14)   # the brown every trait colour leans toward
const INK_MIX = 0.35         # how far toward it (0 = the trait's own colour)
const DIAMOND = 7.0          # the marker's half-width
const STROKE = 4.0           # the stroke from the middle to the reading

static func ink(c: Color) -> Color:
	return c.lerp(INK, INK_MIX)

func _draw() -> void:
	var font = UITheme.serif()
	var fs = 13
	var soft: Color = UITheme.color("ink_soft")
	var x0 := SIDE_W
	var x1 := size.x - SIDE_W
	var mid := (x0 + x1) / 2.0
	for i in range(ROWS.size()):
		var r: Array = ROWS[i]
		var y0 = i * ROW_H
		var line_y = y0 + LINE_Y
		var col: Color = ink(r[4])
		var known = revealed.get(r[0]) is float or revealed.get(r[0]) is int
		draw_string(font, Vector2(x0, y0 + 11), r[1], HORIZONTAL_ALIGNMENT_CENTER, x1 - x0, fs, col if known else soft)
		draw_string(font, Vector2(0, line_y + 5), r[2], HORIZONTAL_ALIGNMENT_RIGHT, SIDE_W - 8, fs, soft)
		draw_string(font, Vector2(x1 + 8, line_y + 5), r[3], HORIZONTAL_ALIGNMENT_LEFT, SIDE_W - 8, fs, soft)
		var rule = Color(INK, 0.85 if known else 0.35)
		if known:
			draw_line(Vector2(x0, line_y), Vector2(x1, line_y), rule, 1.5)
		else:
			draw_dashed_line(Vector2(x0, line_y), Vector2(mid - 10, line_y), rule, 1.0, 4.0)
			draw_dashed_line(Vector2(mid + 10, line_y), Vector2(x1, line_y), rule, 1.0, 4.0)
		for k in range(5):
			if not known and k == 2:
				continue
			var x = lerpf(x0, x1, k / 4.0)
			var h = 7.0 if k == 2 else (5.0 if k in [0, 4] else 3.0)
			draw_line(Vector2(x, line_y - h), Vector2(x, line_y + h), rule, 1.0)
		if not known:
			draw_string(font, Vector2(mid - 10, line_y + 5), "?", HORIZONTAL_ALIGNMENT_CENTER, 20, fs, soft)
			continue
		var x = lerpf(x0, x1, clampf(float(revealed[r[0]]), 0.0, 1.0))
		draw_line(Vector2(mid, line_y), Vector2(x, line_y), col, STROKE)
		var d := DIAMOND
		var pts = PackedVector2Array([Vector2(x, line_y - d), Vector2(x + d, line_y), Vector2(x, line_y + d), Vector2(x - d, line_y)])
		draw_colored_polygon(pts, col)
		draw_polyline(pts + PackedVector2Array([pts[0]]), col.darkened(0.35), 1.2)
		if flashes.has(r[0]):
			var glow = Color(r[4], clampf(flashes[r[0]] / FLASH_SECONDS, 0.0, 1.0))
			draw_arc(Vector2(x, line_y), d + 5.0, 0.0, TAU, 24, glow, 2.5)
