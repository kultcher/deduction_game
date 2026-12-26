## The town in mourning (Michael, Dec 25; ui/map_mourning.gd): with each death more trees go bare, the grass dulls and
## another crow comes, and the dead have ribbon on their doors.
extends SceneTree

const Game = preload("res://game/game.gd")
const MapView = preload("res://ui/map_view.gd")
const MapMourning = preload("res://ui/map_mourning.gd")

var _checks := 0
var _fails := 0

func _check(cond: bool, msg: String) -> void:
	_checks += 1
	if not cond:
		_fails += 1
		print("FAIL: " + msg)

func _init() -> void:
	call_deferred("_run")

func _bare(levels: PackedFloat32Array) -> Array:
	return range(256).filter(func(i): return levels[i] > 0.0)

func _run() -> void:
	# The turning order: every plant once, none before another it stands in front of, fixed by the case.
	var plants: Array = JSON.parse_string(FileAccess.get_file_as_string(MapMourning.BARE % "order.json"))
	_check(plants.size() > 50, "the order file has the town's plants (%d)" % plants.size())
	_check(plants.size() == MapMourning.PLANTS.size() and plants.all(func(p): return MapMourning.PLANTS.get(int(p["value"]), [-1]) == p["after"].map(func(v): return int(v))), "the script's list is the art's order file")
	for s in [1, 42, 73881]:
		var order: Array = MapMourning.turning_order(s)
		var once := {}
		for v in order:
			once[v] = true
		_check(order.size() == plants.size() and once.size() == plants.size(), "every plant turns once (case %d)" % s)
		_check(plants.all(func(p): return p["after"].all(func(v): return order.find(int(v)) < order.find(int(p["value"])))), "none before one it stands in front of (case %d)" % s)
	_check(MapMourning.turning_order(42) == MapMourning.turning_order(42), "the same case turns the same way")
	_check(MapMourning.turning_order(42) != MapMourning.turning_order(43), "another case turns another way")
	# The mask holds exactly the values the order file names, unblended.
	var mask: Image = load(MapMourning.BARE % "mask.png").get_image()
	var seen := {}
	for y in range(0, mask.get_height(), 3):
		for x in range(0, mask.get_width(), 3):
			seen[roundi(mask.get_pixel(x, y).r * 255.0)] = true
	seen.erase(0)
	_check(seen.keys().all(func(v): return plants.any(func(p): return int(p["value"]) == v)), "every mask value is a plant")

	for n in [[0, 7, 0.0], [4, 7, 1.0], [6, 10, 1.0], [9, 10, 1.0]]:
		_check(is_equal_approx(MapMourning.bleakness(n[0], n[1]), n[2]), "%d dead of %d is %.1f" % n)

	var g = Game.new()
	g.detailed_logging = false
	g.new_case(42, 10)
	for n in g.w.npcs:
		_check(MapMourning.DOORS.has(String(n.name).to_lower()), "%s's door is placed" % n.name)
	var mv := MapView.new()
	mv.size = Vector2(1000, 700)
	root.add_child(mv)
	mv.set_game(g)
	await process_frame
	await process_frame
	var m = mv._mourning
	_check(_bare(m._levels).is_empty() and m.dull == 0.0 and m.crow_poses(0.0).is_empty(), "a town with no dead is green, with no crows")

	# A death fades in: here only who is alive matters, as it does for the headstones, not how they died.
	g.w.npcs[2].alive = false
	mv.set_lighting_deferred(true)
	mv.queue_redraw()
	await process_frame
	await process_frame
	_check(_bare(m._aim).size() > 5 and _bare(m._levels).is_empty(), "a death waits behind a headline or meeting")
	mv.set_lighting_deferred(false)
	m._process(1.0)
	_check(m.dull > 0.0 and m._levels.count(1.0) == 0, "then the leaves go gradually")
	m._process(MapMourning.FADE_SECONDS)
	var first: Array = _bare(m._levels)
	_check(m._levels == m._aim and is_equal_approx(m.dull, m.bleak), "and settle")
	_check(m.crow_poses(5.0).size() == 1, "one crow for one death")
	mv.reduced_motion = true
	g.w.npcs[5].alive = false
	mv.queue_redraw()
	await process_frame
	await process_frame
	var second: Array = _bare(m._levels)
	_check(m._levels == m._aim and second.size() > first.size(), "reduced motion: the change is made at once")
	_check(first.all(func(v): return v in second), "a bare tree stays bare")
	_check(m._poses.all(func(p): return p == "perched"), "and the crows keep still")
	# A new case starts green again.
	g = Game.new()
	g.detailed_logging = false
	g.new_case(43, 10)
	mv.set_game(g)
	await process_frame
	await process_frame
	_check(_bare(m._levels).is_empty() and m.crow_poses(0.0).is_empty(), "a new case starts green")
	mv.queue_free()
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
