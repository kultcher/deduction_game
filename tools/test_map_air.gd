## Weather and air on the town map (Michael, Dec 25; ui/map_air.gd): chimney smoke, dawn mist, cloud shadows, rain.
extends SceneTree

const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const MapView = preload("res://ui/map_view.gd")
const MapAir = preload("res://ui/map_air.gd")

var _checks := 0
var _fails := 0

func _check(cond: bool, msg: String) -> void:
	_checks += 1
	if not cond:
		_fails += 1
		print("FAIL: " + msg)

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var mv := MapView.new()
	mv.size = Vector2(1000, 700)
	root.add_child(mv)
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(42, 10)
	mv.set_game(g)
	await process_frame
	await process_frame
	var air = mv._air
	var smoking = func() -> Array: return mv._smoking.map(func(s): return s[2])

	# Smoke: every living townsperson's cottage and the buildings with chimneys, whoever's home.
	_check(g.w.npcs.all(func(n): return n.id in smoking.call()), "every living townsperson's chimney smokes")
	_check(["bakery", "smithy", "tavern", "mill", "town_hall"].all(func(l): return l in smoking.call()), "the town's own chimneys smoke")
	for n in g.w.npcs:
		_check(MapAir.CHIMNEYS.has(MapView.cottage_art(n)), "%s's cottage has its chimney placed" % n.name)
	var before: int = air._spots.size()
	var dead = g.w.npcs[2]
	dead.alive = false   # presentation only: the map reads who is alive, not how they died
	mv.queue_redraw()
	await process_frame
	await process_frame
	_check(not dead.id in smoking.call() and air._spots.size() == before - 1, "a dead person's chimney goes cold, and only theirs")

	# Each phase's air, dry.
	_check(air._now["mist"] == 1.0 and air._mist.visible, "mist at dawn")
	mv.set_phase_lighting(C.AFTERNOON, false)
	_check(air._now["mist"] == 0.0 and not air._mist.visible, "the mist is gone by afternoon")
	_check(air._sky.visible and air._now["shadows"] == 1.0 and air._now["rain"] == 0.0, "cloud shadows on a dry afternoon")
	mv.set_phase_lighting(C.NIGHT, false)
	_check(not air._sky.visible, "no cloud shadows at night, and nothing drawn for them")

	# Rain: fixed by the case and the day, on some days, never the first.
	var wet := 0
	_check(range(400).all(func(s): return not MapAir.is_wet(s, 1)), "the first day is always dry")
	for s in range(400):
		wet += 1 if MapAir.is_wet(s, 2) else 0
	_check(wet > 60 and wet < 140, "about a day in four is wet (%d of 400)" % wet)
	var day := 2
	while not MapAir.is_wet(int(g.w.seed_value), day):
		day += 1
	g.w.day = day
	mv.set_phase_lighting(C.MORNING, true)
	_check(air._now["rain"] == 0.0 and air._aim["rain"] == 1.0 and air.is_processing(), "rain comes on gradually")
	air._process(MapAir.EASE_SECONDS + 0.1)
	_check(air._now["rain"] == 1.0 and air._now["shadows"] == 0.0 and not air.is_processing(), "then it's raining, with no cloud shadows")

	# Behind a cutscene the map keeps its phase, and so its weather.
	mv.set_lighting_deferred(true)
	g.w.day = 1
	mv.set_phase_lighting(C.AFTERNOON, true)
	_check(air._aim["rain"] == 1.0, "the weather waits with the light")
	mv.set_lighting_deferred(false)
	_check(air._aim["rain"] == 0.0, "and changes when it's let go")

	# Reduced motion: everything holds still, with no drifting shadows.
	mv.reduced_motion = true
	_check(air._smoke.material.get_shader_parameter("still") == 1.0 and air._sky.material.get_shader_parameter("shadows") == 0.0, "reduced motion holds the smoke and drops the shadows")
	mv.set_phase_lighting(C.EVENING, true)
	_check(air._now == air._aim, "and the weather changes at once")
	_check(air.get_children().all(func(c): return c.mouse_filter == Control.MOUSE_FILTER_IGNORE), "the weather never takes a click")
	mv.queue_free()
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
