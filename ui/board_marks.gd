## Marks drawn on the case board's cells (Limner, Nov 30; Herald wires them in board_view):
##   - draw_presence_outline(canvas, rect, kind, zoom): a slight outline round a cell where the
##     player was, kind "visit" (a day phase spent on that block: you saw everyone at its public
##     places) or "lookout" (a night's vigil over it).
## Which cells are marked is board_view.presence() (Herald), from the player's watches and vigils.
## Presentation only. Cost: one unfilled style box per marked cell.
extends RefCounted

const UITheme = preload("res://ui/theme.gd")

const INSET = 3.0

static func draw_presence_outline(canvas: CanvasItem, rect: Rect2, kind: String, zoom: float = 1.0) -> void:
	var sb := StyleBoxFlat.new()
	sb.draw_center = false
	sb.border_color = UITheme.color("presence_lookout" if kind == "lookout" else "presence_visit")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(maxi(3, roundi(6 * minf(zoom, 1.0))))
	canvas.draw_style_box(sb, rect.grow(-INSET))
