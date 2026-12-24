@tool
## A street lamp on the map layout: the node sits at the foot of its post. Drag it to move the
## lamp, or duplicate one (Ctrl+D) to add another; its glow at dusk and night follows it.
extends Node2D
const Geo = preload("res://ui/map_layout/map_geometry.gd")

func _draw() -> void:
	if not Geo.previewing():
		return
	var root = owner if owner != null else get_parent()
	var art = Geo.art(Geo.LAMP_ART, 0.5) if root.get("show_art") else null
	if art != null:
		draw_texture_rect(art, Geo.contain(art, Geo.lamp_box(Vector2.ZERO)), false)
	draw_circle(Vector2.ZERO, 3, Color(1, 0.8, 0.3))
