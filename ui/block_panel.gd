## Who's on the block, as a small section of the meeting view (Michael, Dec 22; mockup approved with the
## heading centred): a gallows and "On the block:" over the person's portrait, name and votes, or an
## empty ring and "Nobody". It sits at the left of the bar over the speech while someone speaks, and at
## the left of the bar under the circle otherwise. In a narrow view (a larger UI scale) it's one line
## across the bar. MeetingView says who, and never before a count ends.
extends Control

const UITheme = preload("res://ui/theme.gd")
const PortraitBadge = preload("res://ui/portrait_badge.gd")
const SIZE := Vector2(232, 74)
const LINE_HEIGHT := 30.0    # its height as one line
const FACE := 42.0
const LINE_FACE := 28.0
const HEAD := "On the block:"
const GOLD = Color("d9b45b")
const CREAM = Color("f3e4c2")

var one_line: bool = false
var person_id: String = ""
var person_name: String = "Nobody"
var note: String = ""        # "6 votes", or "tied at 6"
var face                     # ui/portrait_badge.gd

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = SIZE
	face = PortraitBadge.new()
	face.hide()
	add_child(face)

func _ready() -> void:
	_lay_face()

func show_block(id: String, nm: String, votes: int) -> void:
	person_id = id
	person_name = nm if id != "" else "Nobody"
	note = "" if votes < 1 else ("%d votes" % votes if id != "" else "tied at %d" % votes)
	face.visible = id != ""
	if id != "":
		face.show_person(id, true)
	_lay_face()
	queue_redraw()

## Take `width` as one line, or the usual section for 0.
func set_line(width: float) -> void:
	one_line = width > 0.0
	size = Vector2(width, LINE_HEIGHT) if one_line else SIZE
	_lay_face()
	queue_redraw()

func _lay_face() -> void:
	var side: float = LINE_FACE if one_line else FACE
	face.size = Vector2(side, side)
	face._layout()   # it lays its photo out only on a change of size inside the tree
	face.scale = Vector2.ONE * _fit()
	face.position = Vector2(_row_left() + (_head_width() + 8.0 if one_line else 0.0), 1 if one_line else 28) * _fit() + Vector2(0, _drop())

## How much the one line shrinks to stay inside the bar (a long name at a large UI scale).
func _fit() -> float:
	return minf(1.0, (size.x - 12.0) / (_head_width() + 8.0 + _row_width())) if one_line and size.x > 12.0 else 1.0

func _drop() -> float:
	return LINE_HEIGHT * (1.0 - _fit()) * 0.5

## The heading and the person are each centred, so one sits over the other.
func _row_left() -> float:
	return maxf(4.0, (size.x / _fit() - _row_width() - (_head_width() + 8.0 if one_line else 0.0)) * 0.5)

func _head_width() -> float:
	return 24.0 + UITheme.serif().get_string_size(HEAD, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x

func _row_width() -> float:
	var f: Font = UITheme.serif()
	return (LINE_FACE if one_line else FACE) + 7.0 + f.get_string_size(person_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x \
		+ (7.0 + f.get_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x if note != "" else 0.0)

func _draw() -> void:
	draw_set_transform(Vector2(0, _drop()), 0.0, Vector2.ONE * _fit())
	var f: Font = UITheme.serif()
	var side: float = LINE_FACE if one_line else FACE
	var top: float = 1.0 if one_line else 28.0
	var x: float = _row_left() if one_line else (size.x - _head_width()) * 0.5
	var gallows: Texture2D = UITheme.tex("art/decor/gallows", 0.2)
	if gallows != null:
		draw_texture_rect(gallows, Rect2(x, 5, 19, 20), false)
	draw_string(f, Vector2(x + 24, 21), HEAD, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, GOLD)
	x = _row_left() + (_head_width() + 8.0 if one_line else 0.0)
	if person_id == "":
		draw_arc(Vector2(x + side * 0.5, top + side * 0.5), side * 0.5 - 3.0, 0.0, TAU, 48, Color(GOLD, 0.6), 2.0, true)
	x += side + 7.0
	var base: float = top + side * 0.5 + 6.0
	draw_string(f, Vector2(x, base), person_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, CREAM if person_id != "" else Color(CREAM, 0.65))
	if note != "":
		x += f.get_string_size(person_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 7.0
		draw_string(f, Vector2(x, base), note, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(CREAM, 0.7))
