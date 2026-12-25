extends RefCounted
## The conversation's card tag being placed and filed away (Michael, Dec 20; ui/day_conversation_view.gd
## builds the tag, Herald's #1160).
##   - land: the card is set down on the paper's corner, a quick settle from a touch larger.
##   - file: when the line moves on, a copy of the card lifts, then flies to the Case board
##     button: out to the right, a tight turn up, then a long, nearly straight run (Michael,
##     Dec 20). It shrinks and squares up as it goes, and the button glows as it arrives. Each
##     flight's path varies a little, and the cards of a fan each take their own. The copy flies on its own canvas layer, so it finishes even if the
##     conversation closes under it.
## Reduced motion: no settle and no flight. The card fades where it is, and the button still glows.
## Presentation only. Cost: one tween while a card lands or files (about 0.7 s), and one copy of
## the tag (a few textured rects and two labels) for the flight.

const LAND_TIME = 0.18
const LIFT_TIME = 0.12
const FLY_TIME = 0.5
const FADE_TIME = 0.2        # the copy fades over the flight's last stretch
const ARRIVE_SCALE = 0.22    # about the size of a card on the button
const STAGGER = 0.07         # a card behind in the fan leaves this long after the one before
## The flight's path (Michael, Dec 20): lengths are shares of the distance flown, angles degrees.
const SWING = 0.42           # how far out to the right it swings
const SWING_VARY = 0.08
const SWING_FAN = 0.12       # each card behind in the fan swings this much wider
const LEAVE_ANGLE = 18.0     # the angle it leaves at, above the horizontal
const LEAVE_VARY = 10.0
const TURN_AT = 0.62         # where along the straight line the second control point sits
const TURN_VARY = 0.08
const STRAIGHT_VARY = 0.03   # how far the long run may stray from straight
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


## Files the card: one copy of `tag` per card it holds (the fan, up to three) flies to `target`
## on `layer`, or fades in place with reduced motion; then `target` glows. `rng` varies each
## flight's path (presentation only, never the game's random stream); pass a seeded one for a
## repeatable flight. Returns the copies; each frees itself when done.
static func file(tag: Control, target: Control, layer: CanvasLayer, reduced: bool, rng: RandomNumberGenerator = null) -> Array:
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var sheets: Array = []
	for child in tag.get_children():
		if child.name.begins_with("Sheet") and child.visible:
			sheets.append(int(child.name.trim_prefix("Sheet")))
	sheets.sort()
	if sheets.is_empty():
		sheets = [0]
	var from: Vector2 = tag.get_global_transform() * (tag.size / 2.0)
	var flying: bool = not reduced and target != null and target.is_visible_in_tree()
	var to: Vector2 = target.get_global_rect().get_center() if flying else from
	var ghosts: Array = []
	for k in sheets.size():
		var ghost := _copy(tag, sheets[k], layer, from)
		ghosts.append(ghost)
		var last: bool = k == sheets.size() - 1
		var tw := ghost.create_tween()
		if not flying:
			tw.tween_property(ghost, "modulate:a", 0.0, FADE_TIME)
			tw.tween_callback(func():
				if last:
					glow(target)
				ghost.queue_free())
			continue
		var path: Array = flight_path(from, to, rng, k)
		var start_scale: Vector2 = ghost.scale
		# The cards behind leave a moment after the front one, each on its own path.
		if k > 0:
			tw.tween_interval(STAGGER * k)
		# Lift: a touch larger, as if picked up.
		tw.tween_property(ghost, "scale", start_scale * 1.08, LIFT_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		# Fly: out to the right, a tight turn up, then a long, nearly straight run to the button,
		# shrinking and squaring up as it goes.
		tw.tween_method(func(t: float):
			ghost.position = pose_at(path, t) - ghost.size / 2.0, 0.0, 1.0, FLY_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.parallel().tween_property(ghost, "scale", Vector2.ONE * ARRIVE_SCALE, FLY_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		tw.parallel().tween_property(ghost, "rotation", 0.0, FLY_TIME * 0.6)
		tw.parallel().tween_property(ghost, "modulate:a", 0.0, FADE_TIME).set_delay(FLY_TIME - FADE_TIME)
		tw.tween_callback(func():
			if last:
				glow(target)
			ghost.queue_free())
	# The front card rides on top of the ones behind it.
	if ghosts.size() > 1:
		layer.move_child(ghosts[0], -1)
	return ghosts


## One card of the tag's fan, copied onto `layer` with its centre at `at`: the front card (sheet 0)
## keeps its number and kind; a card behind is bare paper. No shadow: it's lifted off the page.
static func _copy(tag: Control, sheet: int, layer: CanvasLayer, at: Vector2) -> Control:
	var ghost: Control = tag.duplicate(0)
	ghost.name = "FiledCard%d" % sheet
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ghost.tooltip_text = ""
	ghost.set_anchors_preset(Control.PRESET_TOP_LEFT)
	ghost.size = tag.size
	ghost.pivot_offset = tag.size / 2.0
	ghost.rotation = tag.get_global_transform().get_rotation()
	ghost.scale = tag.get_global_transform().get_scale()
	ghost.modulate = Color.WHITE
	ghost.visible = true
	for child in ghost.get_children():
		if child.name.begins_with("Sheet"):
			child.visible = child.name == "Sheet%d" % sheet
			child.position = Vector2.ZERO
			child.rotation = 0.0
		elif child.name == "Shadow":
			child.visible = false
		else:
			child.visible = sheet == 0   # the number and kind ride on the front card
	layer.add_child(ghost)
	ghost.position = at - ghost.size / 2.0
	return ghost


## A flight's path, as a cubic curve [from, c1, c2, to] (Michael, Dec 20, drawing it): it swings
## out to the right, turns up fairly tightly, then runs long and nearly straight to the button.
## The first control point sits well out to the right of the start, the second close to the
## straight line near the end, so the bend comes early. Each flight varies a little: how far it
## swings out, where the turn sits, and the angle it leaves at. A card behind in the fan (`k`)
## swings wider, so the cards don't share a path.
static func flight_path(from: Vector2, to: Vector2, rng: RandomNumberGenerator, k: int = 0) -> Array:
	var span: float = maxf(from.distance_to(to), 1.0)
	var swing: float = span * (SWING + rng.randf_range(-SWING_VARY, SWING_VARY) + SWING_FAN * k)
	var leave: float = deg_to_rad(LEAVE_ANGLE + rng.randf_range(-LEAVE_VARY, LEAVE_VARY))
	# Out to the right, tipped a little upward (screen y grows downward).
	var c1: Vector2 = from + Vector2(cos(leave), -sin(leave)) * swing
	var along: float = TURN_AT + rng.randf_range(-TURN_VARY, TURN_VARY)
	var line: Vector2 = from.lerp(to, along)
	var side: Vector2 = (to - from).normalized().orthogonal()
	var c2: Vector2 = line + side * span * rng.randf_range(-STRAIGHT_VARY, STRAIGHT_VARY)
	return [from, c1, c2, to]


## A point on a flight's path at `t` (0 at the card, 1 at the button).
static func pose_at(path: Array, t: float) -> Vector2:
	var u: float = 1.0 - t
	return u * u * u * path[0] + 3.0 * u * u * t * path[1] + 3.0 * u * t * t * path[2] + t * t * t * path[3]


## The button glows warm for a moment as the card arrives: the card is on the board now.
static func glow(target: Control) -> void:
	if target == null or not is_instance_valid(target):
		return
	var tw := target.create_tween()
	tw.tween_property(target, "modulate", GLOW, 0.1)
	tw.tween_property(target, "modulate", Color.WHITE, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
