## The headline's paper clouds (Michael, Dec 20; ui/fx/cloud_veil.gd, ui/headline_overlay.gd):
##   - the clouds fade in clustered and drift only slowly while the text shows;
##   - the text fades in, holds about a second, and fades before the clouds part;
##   - the clouds then speed apart and fade before they've gone far; 2-3 s in all;
##   - reduced motion: the clouds fade where they are;
##   - only time transitions get clouds; the rest are the plain headline (Michael, Dec 20, playtest);
##   - the clouds hold back while another layer covers the map (Michael, Dec 20, playtest).
##   godot --headless --path . --script res://tools/test_headline_clouds.gd
extends SceneTree

const Overlay = preload("res://ui/headline_overlay.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	call_deferred("_run")

func _centres(o) -> Array:
	return o.veil.get_children().map(func(c): return c.position + c.size / 2.0)

func _spread(a: Array, b: Array) -> float:
	var most := 0.0
	for i in range(a.size()):
		most = maxf(most, a[i].distance_to(b[i]))
	return most

func _run() -> void:
	var o = Overlay.new()
	o.size = Vector2(1600, 900)
	root.add_child(o)
	await process_frame
	o.set_process(false)
	o.load_styles("user://no-such-headline-settings.cfg")
	o.enqueue({"kind": "dawn", "text": "Day 2 Dawns"})
	var total: float = o.styles.dawn.duration
	check(total >= 2.0 and total <= 3.0, "a headline runs 2-3 s (%.1f s)" % total)
	o._process(0.4)
	var early: Array = _centres(o)
	check(o.veil.visible and o.veil.get_child(0).modulate.a > 0.99 and o.box.modulate.a > 0.99, "the clouds and the text are in by 0.4 s")
	o._process(1.0)
	var late_hold: Array = _centres(o)
	check(o.box.modulate.a > 0.99, "the text holds a second")
	check(_spread(early, late_hold) < 0.03 * 1100.0, "while it holds the clouds barely move (%.0f px)" % _spread(early, late_hold))
	o._process(o.part_at() - o.elapsed)
	check(o.box.modulate.a < 0.01, "the text has gone before the clouds part")
	var at_part: Array = _centres(o)
	o._process(0.45)
	var mid: Array = _centres(o)
	check(_spread(at_part, mid) > 3.0 * _spread(early, late_hold), "then they speed apart (%.0f px in 0.45 s)" % _spread(at_part, mid))
	var left: Control = o.veil.get_child(0)
	check(left.modulate.a < 0.7, "and fade as they go (%.2f)" % left.modulate.a)
	o._process(0.4)
	check(_spread(at_part, _centres(o)) < 0.7 * 1100.0 and o.veil.get_children().all(func(c): return c.modulate.a < 0.05), "mostly faded before they've gone far")

	# Reduced motion: no drift.
	o.clear()
	o.reduced_motion = true
	o.enqueue({"kind": "dawn", "text": "Day 3 Dawns"})
	o._process(0.4)
	var still: Array = _centres(o)
	o._process(1.8)
	check(_spread(still, _centres(o)) < 0.5, "reduced motion: the clouds fade where they are")

	# Time transitions only (Michael, Dec 20, from his playtest).
	o.clear()
	o.reduced_motion = false
	check(Overlay.clouded({"kind": "dawn"}) and Overlay.clouded({"kind": "nightfall"}) and Overlay.clouded({"kind": "phase", "text": "Day 2, Afternoon"}),
		"dawn, nightfall and the day's phases come in on clouds")
	for kind in ["block", "nomination", "death", "quiet", "execution", "ending"]:
		check(not Overlay.clouded({"kind": kind}), "a %s headline doesn't" % kind)
	o.enqueue({"kind": "block", "text": "Agnes is now on the block"})
	o._process(0.05)
	check(o.box.modulate.a > 0.99 and not o.veil.visible, "a plain headline shows its text at once, with no clouds")
	check(is_equal_approx(o.styles.block.duration, 5.0), "and holds its plain 5 s (%.1f)" % o.styles.block.duration)
	o._process(3.0)
	check(o.box.modulate.a > 0.99 and not o.veil.visible and not o.current.is_empty(), "still showing at 3 s, still no clouds")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	o._input(click)
	check(o.current.is_empty(), "a click moves a plain headline on at once")

	# Something else over the map: the clouds hold back, the text still shows.
	var covered := [true]
	o.clouds_allowed = func(): return not covered[0]
	o.enqueue({"kind": "dawn", "text": "Day 4 Dawns"})
	o._process(0.4)
	check(not o.veil.visible and o.box.modulate.a > 0.99, "with the map covered (an NPC approaching), the text shows without clouds")
	covered[0] = false
	o._process(0.1)
	check(o.veil.visible, "and once the map is clear again, the clouds come back for the rest of it")
	o.free()
	print("Headline clouds: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
