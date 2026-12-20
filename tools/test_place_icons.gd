## Place icons (cast list and profile) and the building action markers on the map.
##   godot --headless --path . --script res://tools/test_place_icons.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Game = preload("res://game/game.gd")
const PlaceIcons = preload("res://ui/place_icons.gd")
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


func _run() -> void:
	for l in C.LOCATIONS:
		_check(PlaceIcons.icon(l) != null, "an icon for %s" % l)
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(54875, 7)
	var n = g.w.npcs[0]
	var s: Array = PlaceIcons.slots(g, n)
	_check(s.size() == 3 and s[0].kind == "work" and s[0].loc == n.work and s[0].known, "the workplace is known from the start")
	_check(not s[1].known and not s[2].known, "both haunts start unknown")
	g.known_haunts[n.id] = [n.haunts[1]]
	s = PlaceIcons.slots(g, n)
	_check(s[1].known and s[1].loc == n.haunts[1] and not s[2].known, "a learned haunt fills the first haunt slot")
	_check(n.haunts[1] in PlaceIcons.tooltip(g, n) or C.loc_name(n.haunts[1]) in PlaceIcons.tooltip(g, n), "the tooltip names it")

	var map = MapView.new()
	map.g = g
	g.state = "day"
	g.w.phase = C.MORNING
	_check(map._action_marker("town_hall") != "" and map._action_marker("tavern") == "", "morning: the records marker, no gossip")
	g.w.phase = C.EVENING
	_check(map._action_marker("tavern") != "" and map._action_marker("town_hall") == "", "evening: gossip, no records")
	g.w.phase = C.AFTERNOON
	g.w.town_hall_uses_left = 0
	_check(map._action_marker("town_hall") == "", "no records marker once the reads are used up")
	g.state = "night"
	g.w.phase = C.EVENING
	_check(map._action_marker("tavern") == "", "nothing at night")

	# Speech bubbles: one busy bubble for a talking pair, one free bubble over a
	# person who could talk, each with its hover tooltip.
	_check(ResourceLoader.exists("res://assets/ui/map_markers/speech_busy.png")
		and ResourceLoader.exists("res://assets/ui/map_markers/speech_free.png"),
		"both speech-bubble icons have their art")
	var busy_rect: Rect2 = MapView.speech_icon_rect(Vector2(100, 80), 60.0, true)
	var free_rect: Rect2 = MapView.speech_icon_rect(Vector2(100, 80), 60.0, false)
	_check(busy_rect.get_center() == Vector2(100, 80), "the busy bubble centres between the talkers")
	_check(free_rect.get_center().x == 100.0 and free_rect.end.y < 80.0, "the free bubble sits directly above the person")
	for person in g.w.npcs:
		person.loc = "home_" + person.id
		person.working = false
		person.busy_with = ""
		person.silenced = false
	var talker_a = g.w.npcs[0]
	var talker_b = g.w.npcs[1]
	var free_person = g.w.npcs[2]
	talker_a.loc = "tavern"
	talker_b.loc = "tavern"
	talker_a.busy_with = talker_b.id
	talker_b.busy_with = talker_a.id
	free_person.loc = "bakery"
	free_person.working = true
	g.state = "day"
	g.w.phase = C.MORNING
	g.moved = false
	map.size = Vector2(1000, 700)
	root.add_child(map)
	map.set_game(g)
	await process_frame
	await process_frame
	var busy_icons: Array = map._speech_icons.filter(func(icon): return icon.busy)
	var free_icons: Array = map._speech_icons.filter(func(icon): return not icon.busy)
	_check(busy_icons.size() == 1 and busy_icons[0].id == talker_a.id and busy_icons[0].partner == talker_b.id,
		"a talking pair gets one shared busy bubble")
	_check(free_icons.size() == 1 and free_icons[0].id == free_person.id,
		"a person free to talk gets a free bubble")
	if busy_icons.size() == 1:
		var hit: Dictionary = map._hit_at(busy_icons[0].rect.get_center())
		_check(hit.get("kind", "") == "speech" and hit.get("hint", "") == "busy talking with each other",
			"the busy bubble's tooltip says they are busy talking")
	if free_icons.size() == 1:
		var hit: Dictionary = map._hit_at(free_icons[0].rect.get_center())
		_check(hit.get("kind", "") == "speech" and hit.get("hint", "") == "free to talk",
			"the free bubble's tooltip says they are free to talk")
	# A click passes through a bubble to what lies under it (review of #889): in the
	# whole-town view, the block it sits on.
	if busy_icons.size() == 1:
		var at: Vector2 = busy_icons[0].rect.get_center()
		var under: Dictionary = map._hit_at(at, true)
		var got: Array = []
		map.clicked.connect(func(kind, id): got.append([kind, id]))
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = true
		ev.position = at
		map._gui_input(ev)
		_check(under.get("kind", "") == "block" and not got.is_empty() and got[0][0] == "block" and got[0][1] == under.get("id", ""),
			"clicking the bubble picks its block, not the bubble (%s)" % str(got))
	map.free()
	# A crowd's rows during a zoom (Michael, Dec 20: standees "jittered" as they re-sorted).
	# Worked out at each frame's scale, three at one spot change rows partway through a zoom;
	# the map takes the zoom's end scale while it animates, so the rows hold.
	var rows_seen: Dictionary = {}
	for i in range(21):
		var sc: float = lerpf(0.4, 4.0, i / 20.0)
		rows_seen[MapView.crowd_fit(60.0, 3, sc).per_row] = true
	_check(rows_seen.size() > 1, "frame by frame, a crowd's rows would change during a zoom (%s)" % str(rows_seen.keys()))
	var held: Dictionary = MapView.crowd_fit(60.0, 3, 4.0)
	_check(held.per_row >= 1 and held.shrink > 0.0 and held.shrink <= 1.0, "the end scale gives one fit to hold through the zoom (%s)" % str(held))
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
