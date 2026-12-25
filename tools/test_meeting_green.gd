## The town meets on the hanging green (Michael, Dec 25; ui/meeting_green.gd): the nominee stands on the gallows in the
## middle of the ring, the dark closes in as a vote is counted, and the torches flare when someone goes on the block.
extends SceneTree

const Game = preload("res://game/game.gd")
const MeetingView = preload("res://ui/meeting_view.gd")

var _checks := 0
var _fails := 0

func _check(cond: bool, msg: String) -> void:
	_checks += 1
	if not cond:
		_fails += 1
		print("FAIL: " + msg)

func _init() -> void:
	call_deferred("_run")

func _drawn(v) -> void:
	v.queue_redraw()
	await process_frame
	await process_frame

func _head(v, id: String) -> Rect2:
	var found: Array = v._hits.filter(func(h): return h["id"] == id)
	_check(found.size() == 1, "%s is drawn once, and can be clicked (%d)" % [id, found.size()])
	return found[0]["rect"] if not found.is_empty() else Rect2()

func _run() -> void:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(42, 10)
	var v = MeetingView.new()
	v.size = Vector2(974, 721)
	root.add_child(v)
	v.set_game(g)
	var green = v.green
	# The ballot below is made up: only the drawing is under test, not how anyone votes.
	var nominee: String = g.w.npcs[3].id
	var by: String = g.w.npcs[5].id
	await _drawn(v)
	var seat: Rect2 = _head(v, nominee)
	_check(not green.gallows_rect().intersects(seat), "before a nomination they stand in the ring")

	g.w.meeting["pending"] = {"nominee": nominee, "by": by}
	for stage in [Vector2(974, 721), Vector2(1900, 721), Vector2(620, 640)]:
		v.size = stage
		await _drawn(v)
		var up: Rect2 = _head(v, nominee)
		var gallows: Rect2 = green.gallows_rect()
		_check(gallows.encloses(up), "the nominee stands on the gallows at %s" % stage)
		_check(absf(up.end.y - green.trapdoor().y) < up.size.y * 0.1, "with their feet on the platform at %s" % stage)
		_check(up.position.y > gallows.position.y + gallows.size.y * 0.2, "and the noose showing above them at %s" % stage)
		_check(Rect2(Vector2.ZERO, stage).encloses(gallows), "the gallows is all on the stage at %s" % stage)
		var ring: Vector2 = v._radii()
		_check(gallows.end.y < v._center().y + ring.y * 0.6, "and stands back from the near path at %s" % stage)

	# The dark closes in with the count, and the torches flare for a new name on the block.
	v.size = Vector2(974, 721)
	green.reduced_motion = false
	var seats: Array = g.w.seats()
	var at: int = seats.find(nominee)
	var order: Array = seats.slice(at + 1) + seats.slice(0, at + 1)
	var res := {"order": order, "yes": order.filter(func(x): return x != nominee and x != "player"), "player_yes": true,
		"threshold": 6, "outcome": "on_block", "nominee": nominee, "by": by}
	v._start(res)
	_check(green._dread_to == 0.0, "a count starts in the evening light")
	for i in range(5):
		v._count_next()
	_check(is_equal_approx(green._dread_to, 5.0 / order.size()), "the dark closes in as votes land")
	v.finish()
	_check(green._dread_to == 1.0 and green.flare == 1.0, "a finished count is darkest, and the torches flare")
	green._process(5.0)
	_check(green.flare == 0.0 and green.dread == 1.0 and not green.is_processing(), "the flare passes and it settles")
	res["outcome"] = "fails"
	v._start(res)
	_check(green._dread_to == 0.0, "the next count starts light again")
	v.finish()
	_check(green.flare == 0.0, "no flare when a nomination fails")
	green.reduced_motion = true
	green.leap()
	_check(green.flare == 0.0 and green._flames.material.get_shader_parameter("still") == 1.0, "reduced motion: still flames, and no flare")
	v.queue_free()
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
