extends RefCounted
## The conversation's card tag being placed and filed away (Michael, Dec 20; ui/day_conversation_view.gd
## builds the tag, Herald's #1160).
##   - land: the card is set down on the paper's corner, a quick settle from a touch larger.
##   - file: when the line moves on, a copy of the card lifts, then flies on a gentle arc to the
##     Case board button, shrinking and turning square as it goes, and the button glows as it
##     arrives. The copy flies on its own canvas layer, so it finishes even if the
##     conversation closes under it.
## Reduced motion: no settle and no flight. The card fades where it is, and the button still glows.
## Presentation only. Cost: one tween while a card lands or files (about 0.7 s), and one copy of
## the tag (a few textured rects and two labels) for the flight.

const LAND_TIME = 0.18
const LIFT_TIME = 0.12
const FLY_TIME = 0.5
const FADE_TIME = 0.2        # the copy fades over the flight's last stretch
const ARRIVE_SCALE = 0.22    # about the size of a card on the button
const ARC = 0.18             # the arc's lift, as a share of the distance flown
const GLOW = Color(1.45, 1.25, 0.85)


## Sets the card down: a small settle from a touch larger (or a fade, with reduced motion).
static func land(tag: Control, reduced: bool) -> Tween:
	var tw := tag.create_tween()
	tag.modulate.a = 0.0
	if reduced:
		tw.tween_property(tag, "modulate:a", 1.0, LAND_TIME)
		return tw
	tag.scale = Vector2.ONE * 1.12
	tw.set_parallel(true)
	tw.tween_property(tag, "modulate:a", 1.0, LAND_TIME * 0.6)
	tw.tween_property(tag, "scale", Vector2.ONE, LAND_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return tw


## Files the card: a copy of `tag` flies to `target` on `layer` (or fades in place, with reduced
## motion), then `target` glows. Returns the copy; it frees itself when done.
static func file(tag: Control, target: Control, layer: CanvasLayer, reduced: bool) -> Control:
	var ghost: Control = tag.duplicate(0)
	ghost.name = "FiledCard"
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ghost.tooltip_text = ""
	ghost.set_anchors_preset(Control.PRESET_TOP_LEFT)
	ghost.size = tag.size
	ghost.pivot_offset = tag.size / 2.0
	ghost.rotation = tag.get_global_transform().get_rotation()
	ghost.scale = tag.get_global_transform().get_scale()
	ghost.modulate = Color.WHITE
	ghost.visible = true
	layer.add_child(ghost)
	# The tag's centre on screen, and the copy placed so its centre is there.
	var from: Vector2 = tag.get_global_transform() * (tag.size / 2.0)
	ghost.position = from - ghost.size / 2.0
	var tw := ghost.create_tween()
	if reduced or target == null or not target.is_visible_in_tree():
		tw.tween_property(ghost, "modulate:a", 0.0, FADE_TIME)
		tw.tween_callback(func():
			glow(target)
			ghost.queue_free())
		return ghost
	var to: Vector2 = target.get_global_rect().get_center()
	var start_scale: Vector2 = ghost.scale
	# Lift: a touch larger, as if picked up.
	tw.tween_property(ghost, "scale", start_scale * 1.08, LIFT_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	# Fly: along a gentle arc (a quadratic curve bowed upward), shrinking and squaring up.
	var mid: Vector2 = (from + to) / 2.0 + Vector2(0.0, -from.distance_to(to) * ARC)
	tw.tween_method(func(t: float):
		ghost.position = pose_at(from, mid, to, t) - ghost.size / 2.0, 0.0, 1.0, FLY_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(ghost, "scale", Vector2.ONE * ARRIVE_SCALE, FLY_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(ghost, "rotation", 0.0, FLY_TIME)
	tw.parallel().tween_property(ghost, "modulate:a", 0.0, FADE_TIME).set_delay(FLY_TIME - FADE_TIME)
	tw.tween_callback(func():
		glow(target)
		ghost.queue_free())
	return ghost


## A point on the flight's arc at `t` (0 at the card, 1 at the button).
static func pose_at(from: Vector2, mid: Vector2, to: Vector2, t: float) -> Vector2:
	var u: float = 1.0 - t
	return u * u * from + 2.0 * u * t * mid + t * t * to


## The button glows warm for a moment as the card arrives: the card is on the board now.
static func glow(target: Control) -> void:
	if target == null or not is_instance_valid(target):
		return
	var tw := target.create_tween()
	tw.tween_property(target, "modulate", GLOW, 0.1)
	tw.tween_property(target, "modulate", Color.WHITE, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
