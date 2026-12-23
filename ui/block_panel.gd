## MOCKUP (Herald, Dec 22): who's on the block, as a small section of the meeting view.
extends Control
const UITheme = preload("res://ui/theme.gd")
const PortraitBadge = preload("res://ui/portrait_badge.gd")
const GOLD = Color("d9b45b")
const CREAM = Color("f3e4c2")
var who := ""
var person := ""
var votes := 0
var boxed := true
var face

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	face = PortraitBadge.new()
	add_child(face)

func show_block(id: String, nm: String, count: int, in_box: bool) -> void:
	who = id; person = nm; votes = count; boxed = in_box
	face.visible = id != ""
	face.position = Vector2(8, 26)
	face.size = Vector2(43, 43)
	if id != "": face.show_person(id, true)
	queue_redraw()

func _draw() -> void:
	var f := UITheme.serif()
	if boxed:
		draw_style_box(UITheme.flat(Color(0.07, 0.09, 0.14, 0.88), Color("bd8748"), 1, 12, 0), Rect2(Vector2.ZERO, size))
	var icon: Texture2D = UITheme.tex("art/decor/gallows", 0.2)
	draw_texture_rect(icon, Rect2(10, 5, 19, 20), false)
	draw_string(f, Vector2(35, 21), "On the block:", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, GOLD)
	if who == "":
		draw_arc(Vector2(29, 47), 17.0, 0.0, TAU, 48, Color(GOLD, 0.6), 2.0, true)
	draw_string(f, Vector2(56, 53), person if who != "" else "Nobody", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, CREAM if who != "" else Color(CREAM, 0.65))
	if votes > 0:
		var x: float = 56 + f.get_string_size(person if who != "" else "Nobody", HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 8
		draw_string(f, Vector2(x, 53), ("%d votes" if who != "" else "tied at %d") % votes, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(CREAM, 0.7))
