## The meeting ring keeps its shape on an ultrawide screen (Herald, Dec 19: release readiness, the
## ultrawide centre stage). Its half-width follows the stage's width up to RING_WIDEST times its
## half-height, so a 16:9 stage draws as before and a wider one draws the same ring, centred.
## Presentation only: the view is measured without a game.
extends SceneTree

const MeetingView = preload("res://ui/meeting_view.gd")

var fails := 0

func check(ok: bool, what: String) -> void:
	if ok:
		print("PASS: ", what)
	else:
		fails += 1
		print("FAIL: ", what)

func _init() -> void:
	var mv = MeetingView.new()
	# The stage a 1920×1080 window gives at 100% (measured by screenshot, Dec 19).
	mv.size = Vector2(974, 721)
	var r: Vector2 = mv._radii()
	check(is_equal_approx(r.x, 974 * 0.4) and is_equal_approx(r.y, 721 * 0.31), "a 1080p stage's ring is as it was (%s)" % str(r))
	# The stage a 2560×1080 window gives: as tall, two-thirds wider.
	mv.size = Vector2(1614, 721)
	var w: Vector2 = mv._radii()
	check(is_equal_approx(w.y, r.y) and w.x <= w.y * MeetingView.RING_WIDEST + 0.01, "an ultrawide stage's ring keeps its shape (%s)" % str(w))
	check(absf(w.x - r.x) < 3.0, "and is the 1080p ring's size, not stretched across the stage")
	check(is_equal_approx(mv._center().x, 1614 / 2.0), "the ring stays centred in the wider stage")
	# A taller (16:10) stage is never capped.
	mv.size = Vector2(974, 840)
	check(is_equal_approx(mv._radii().x, 974 * 0.4), "a 16:10 stage's ring follows its width as before")
	mv.free()
	print("%d failures" % fails)
	quit(1 if fails > 0 else 0)
