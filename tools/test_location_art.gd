## Papercraft art for places and homes (Nov 8, with Michael):
##   - every town building and the Town Hall has an interior that daytime talks sit in;
##   - homes and crime scenes have none, so those talks keep the blurred map;
##   - every townsperson in the cast has their own cottage on the map.
##   godot --headless --path . --script res://tools/test_location_art.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const UITheme = preload("res://ui/theme.gd")
const ConversationView = preload("res://ui/day_conversation_view.gd")
const MapView = preload("res://ui/map_view.gd")

var _checks: int = 0
var _fails: int = 0


func _check(ok: bool, label: String) -> void:
	_checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		_fails += 1
		push_error("FAIL: " + label)


func _initialize() -> void:
	call_deferred("_run")


func _exists(rel: String) -> bool:
	return ResourceLoader.exists("res://assets/" + rel + ".png")


func _run() -> void:
	var places: Array = C.LOCATIONS.keys() + C.PLAYER_BUILDINGS.keys()
	for l in places:
		var rel: String = ConversationView.scenery_path(l)
		_check(rel != "" and _exists(rel), "%s has an interior (%s)" % [l, rel])
	_check(ConversationView.scenery_path("home_agnes") == "", "a home has no interior")
	_check(ConversationView.scenery_path("scene_agnes") == "", "a crime scene has no interior")
	_check(ConversationView.scenery_path("") == "", "nowhere has no interior")

	for p in C.CAST:
		var rel: String = MapView.cottage_art(p)
		_check(_exists("art/" + rel), "%s has a cottage (%s)" % [p["name"], rel])

	# People out on a block's street stand inside that block: the street sits in the block
	# with room above it for a standee (about 90 image px), so zooming in doesn't dim them.
	for b in MapView.MAP_STREETS:
		var street: Rect2 = MapView.MAP_STREETS[b]
		var block: Rect2 = MapView.MAP_BLOCKS[b]
		_check(block.encloses(street) and street.end.y - 90.0 >= block.position.y,
			"%s street standees fit inside the %s block" % [b, b])

	# The map layout scene (ui/map_layout/map_layout.tscn, edited by hand in the editor):
	# every block keeps a cottage spot per resident of the biggest town (10 people: 3 a
	# block), inside the block; every place on the map has a lot.
	for b in MapView.MAP_BLOCKS:
		var spots: Array = MapView.MAP_COTTAGES.get(b, [])
		_check(spots.size() >= 3, "%s has a cottage spot for each of its residents (%d)" % [b, spots.size()])
		_check(spots.all(func(c): return MapView.MAP_BLOCKS[b].has_point(Vector2(c[0], c[1]))), "%s's cottage spots are inside the block" % b)
		_check(MapView.MAP_SIGNS.has(b) and MapView.MAP_STREETS.has(b), "%s has a sign and a street" % b)
	for l in MapView.PAPER_ART:
		_check(MapView.MAP_PADS.has(l), "%s has a lot on the map layout" % l)

	# Zoomed in on a block, its sign sits whole in the lit part, at the usual size and on the Steam Deck
	# (Michael, Dec 23), and only the blocks' own signs are gold.
	var game = preload("res://game/game.gd").new()
	game.detailed_logging = false
	game.new_case(54875, 10)
	var map = MapView.new()
	map.g = game
	root.add_child(map)
	for view_size in [Vector2(974, 721), Vector2(488, 522)]:
		map.size = view_size
		for b in MapView.MAP_BLOCKS:
			map.zoom_to(b, false)
			map.queue_redraw()
			await process_frame
			await process_frame
			var signs: Array = map._ui_commands.filter(func(c): return c["kind"] == "sign")
			var own: Array = signs.filter(func(c): return c["block"] and c["text"] == C.block_name(b).trim_prefix("the "))
			_check(own.size() == 1 and map._r(MapView._block_rect(b)).encloses(own[0]["rect"]), "%s's sign isn't dimmed when it's zoomed in, at %s" % [b, view_size])
			_check(signs.filter(func(c): return c["block"]).size() == MapView.MAP_BLOCKS.size(), "the block signs are the gold ones, and no building's is")
	map.queue_free()

	# The view swaps between the room and the blurred map.
	var view = ConversationView.new()
	root.add_child(view)
	await process_frame
	view.set_location("tavern")
	_check(view.scenery.visible and view.scenery.texture != null, "a talk in the tavern shows the tavern")
	_check(not view.map_blur.visible, "the map blur is off in a room")
	view.set_location("home_agnes")
	_check(not view.scenery.visible, "a talk at someone's home has no room")
	_check(view.map_blur.visible, "a talk at someone's home keeps the map blur")
	view.set_location("town_hall")
	_check(view.scenery.visible, "the Town Hall has its room")

	# Firelight (Michael, Dec 24): the bakery, forge and tavern have a fire that flickers and warms the
	# speaker; other rooms and objects don't; reduced motion keeps the light and stops the flicker.
	const Firelight = preload("res://ui/firelight.gd")
	var fires = func() -> Array: return view.scenery.material.get_shader_parameter("fires")
	_check(fires.call().all(func(f): return f == Vector4.ZERO), "the Town Hall has no fire")
	for l in Firelight.FIRES:
		_check(ConversationView.scenery_path(l) != "" and Firelight.FIRES[l].size() <= Firelight.MAX_LIGHTS, "%s has a room, and no more lights than the shader takes" % l)
		view.set_reduced_motion(false)
		view.set_location(l)
		view.begin("jory", "Jory")
		_check(fires.call()[0].w > 0.0 and view.portrait.material != null, "%s: the fire lights the room and the speaker" % l)
		var levels: Array = []
		for i in range(40):
			view._flicker(0.1)
			levels.append(view.scenery.material.get_shader_parameter("flicker"))
		_check(levels.max() - levels.min() > 0.05 and levels.max() < 1.25 and levels.min() > 0.75, "%s: it flickers, gently (%.2f to %.2f)" % [l, levels.min(), levels.max()])
		view.set_reduced_motion(true)
		view._flicker(0.1)
		var still: float = view.scenery.material.get_shader_parameter("flicker")
		view._flicker(0.7)
		_check(still == 1.0 and view.scenery.material.get_shader_parameter("flicker") == 1.0, "%s: reduced motion holds the light steady" % l)
	view.show_item("A torn glove", null, "Found by the hearth.")
	_check(view.portrait.material == null, "an object isn't lit as a speaker")
	view.begin("jory", "Jory")
	view.set_location("chapel")
	_check(view.portrait.material == null and fires.call()[0] == Vector4.ZERO, "leaving for a room without a fire puts the light out")
	view.queue_free()

	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
