## Marks drawn on the case board's cells (Limner, Nov 30; Herald wires them in board_view):
##   - draw_presence_outline(canvas, rect, kind, zoom): a slight outline round a cell where the
##     player was, kind "visit" (a day phase spent on that block: you saw everyone at its public
##     places) or "lookout" (a night's vigil over it);
##   - presence_cells(game): "block|day:phase" -> "visit" or "lookout", from the player's
##     watches (g.watched) and their own vigil cards. Read only. Herald may use it or replace it.
## Presentation only. Cost: one unfilled style box per marked cell.
extends RefCounted

const UITheme = preload("res://ui/theme.gd")
const C = preload("res://sim/content.gd")

const INSET = 3.0

static func draw_presence_outline(canvas: CanvasItem, rect: Rect2, kind: String, zoom: float = 1.0) -> void:
	var sb := StyleBoxFlat.new()
	sb.draw_center = false
	sb.border_color = UITheme.color("presence_lookout" if kind == "lookout" else "presence_visit")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(maxi(3, roundi(6 * minf(zoom, 1.0))))
	canvas.draw_style_box(sb, rect.grow(-INSET))

static func presence_cells(game) -> Dictionary:
	var out: Dictionary = {}
	var phases: Array = C.PHASES.map(func(ph): return ph.to_lower())
	for e in game.watched:
		var ph: int = phases.find(str(e.get("phase", "")))
		if ph >= 0:
			out["%s|%d:%d" % [e.block, int(e.day), ph]] = "visit"
	for c in game.board:
		if c.get("source", "") == "player" and int(c.get("phase", -1)) == C.NIGHT and c.get("block", "") != "" \
				and (c.get("kind", "") == "vigil" or c.get("vigil", false)):
			out["%s|%d:%d" % [c.block, int(c.day), C.NIGHT]] = "lookout"
	return out
