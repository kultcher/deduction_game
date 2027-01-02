## Playtest 35941 (Michael, Dec 21): on a zoomed block, a building is picked before committing to
## the block, and the map's foot offers [Travel to the block] > [what you'd do there] (U4; on the
## map, Michael, Dec 22); "Search here" names the place (U5).
##   godot --headless --path . --script res://tools/test_map_shortcuts.gd
extends SceneTree

const MainActions = preload("res://ui/main_actions.gd")
const C = preload("res://sim/content.gd")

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

func _buttons(node: Node) -> Array:
	return node.find_children("*", "Button", true, false).filter(func(b): return b.visible and not b.is_queued_for_deletion())

func _run() -> void:
	var main = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	for _i in range(4):
		await process_frame
	if main.title_screen != null:
		main.title_screen.hide()
	main.seed_box.value = 7
	main._new_case()
	for _i in range(6):
		await process_frame
	var g = main.g
	if g.state == "approach":
		main._run("decline")
		for _i in range(4):
			await process_frame
	_check(g.state == "day" and not g.moved, "a fresh morning, not yet committed")
	# Zoom into the Square, then click the Town Hall on it.
	main._on_map_clicked("block", "square")
	main.map.zoom_to("square", false)
	MainActions.refresh(main)
	main._on_map_clicked("location", "town_hall")
	await process_frame
	_check(main._loc_pick == "town_hall" and not g.moved, "clicking the Town Hall picks it, committing nothing")
	var bs: Array = [main.travel_button, main.shortcut_button]
	_check(bs.all(func(b): return b.is_visible_in_tree()) and main.map_stage.is_ancestor_of(bs[1]), "the map's foot shows both steps")
	_check(bs[0].text == "Travel to %s" % C.block_name("square"), "first: travel to the block (%s)" % bs[0].text)
	_check(bs[1].text == "Check the Town Hall records" and not bs[1].disabled, "then the shortcut (%s)" % bs[1].text)
	var left: Array = _buttons(main.actions).map(func(b): return b.text)
	_check(left.count("Visit %s" % C.block_name("square")) == 1 and not left.has(bs[1].text), "the actions column keeps its single Visit (%s)" % str(left))
	# Both stay inside the map when it's narrow: the second step wraps to its own line.
	var stage: Control = main.map_stage
	for w in [900.0, 330.0]:
		stage.size.x = w
		for _i in range(3):
			main.travel_row.queue_sort()
			await process_frame
		var bounds: Rect2 = stage.get_global_rect()
		_check(bs.all(func(b): return bounds.encloses(b.get_global_rect())), "both steps fit a map %d wide" % int(stage.size.x))
	# The tutorial greys the shortcut too: a step that only allows visiting the block must stop it
	# before its travel can run (Codex on #1215). A one-step tutorial stands in for a real step;
	# the real ones need the tutorial's own deal.
	var tut = preload("res://ui/tutorial.gd").new([{"text": "Visit the block.", "buttons": ["Visit ", "Travel "]}])
	var before = main.tutorial
	main.tutorial = tut
	tut.m = main
	tut.index = 0
	main._sync_travel_button()
	_check(tut.active() and bs[1].disabled and not bs[0].disabled, "a tutorial step that allows only the visit greys the shortcut")
	main.tutorial = before
	tut.free()
	main._loc_pick = ""
	main._sync_travel_button()
	_check(bs[0].is_visible_in_tree() and not bs[1].is_visible_in_tree(), "nothing picked: only Travel")
	# A person picked on the block: "Talk to <name>" (Michael, Jan 2; playtest 11604).
	var out: Array = g.w.living().filter(func(n): return g.can_see_ui(n) and g.w.loc_block(n.loc) != "")
	_check(not out.is_empty(), "somebody's out where the player can see them")
	if not out.is_empty():
		var who = out[0]
		var blk: String = g.w.loc_block(who.loc)
		var was_busy: String = str(who.busy_with)
		who.busy_with = ""
		main.map.zoom_to(blk, false)
		main._loc_pick = g.w.player_locations_on(blk)[0]
		main._on_map_clicked("npc", who.id)
		main._sync_travel_button()
		_check(bs[1].is_visible_in_tree() and bs[1].text == "Talk to %s" % who.name and not bs[1].disabled, "picking somebody offers talking to them, in place of a building picked before (%s)" % bs[1].text)
		who.busy_with = "somebody"
		_check(MainActions.person_shortcut(main, who.id, blk).disabled, "greyed while they're busy")
		who.busy_with = was_busy
		_check(MainActions.person_shortcut(main, who.id, "docks" if blk != "docks" else "hill").is_empty(), "not on another block")
		var hidden: Array = g.w.living().filter(func(n): return not g.can_see_ui(n))
		_check(not hidden.is_empty() and hidden.all(func(n): return C.BLOCKS.keys().all(func(b): return MainActions.person_shortcut(main, n.id, b).is_empty())), "nor for anyone the player can't make out, on any block")
		main._on_map_clicked("location", main.g.w.player_locations_on(blk)[0])
		main._sync_travel_button()
		_check(bs[1].text != "Talk to %s" % who.name, "a building picked after them takes its place")
		main._pick_person("")
		main.map.zoom_to("square", false)
	# The shortcut's commands walk there and act; a crime scene's is its search.
	var sc: Dictionary = MainActions.place_shortcut(main, "town_hall")
	_check(sc.cmds == ["go town_hall", "records"], "the records shortcut goes, then reads")
	_check(MainActions.place_shortcut(main, "") .is_empty(), "nothing picked, no shortcut")
	# Greyed for the right reason (review of #1253): today's visit used, then none left.
	var was_day: int = g.w.town_hall_day
	var was_left: int = g.w.town_hall_uses_left
	g.w.town_hall_day = g.w.day
	_check(MainActions.place_shortcut(main, "town_hall").tip == main.TOWN_HALL_READ_TODAY, "read today: the shortcut says so")
	g.w.town_hall_uses_left = 0
	_check(MainActions.place_shortcut(main, "town_hall").tip.ends_with("while visits are left."), "none left: it says that")
	g.w.town_hall_day = was_day
	g.w.town_hall_uses_left = was_left
	var tav: Dictionary = MainActions.place_shortcut(main, "tavern")
	_check(tav.label == "Listen to the gossip" and tav.disabled == (g.w.phase != C.EVENING), "the tavern's is the gossip, evenings only")
	# U5: once there, the search names the place.
	var spot: String = ""
	for l in g.w.locations_on("square"):
		if not l.begins_with("home_") and not C.is_player_building(l):
			spot = l
	_check(spot != "", "the Square has a spot to search")
	main._run("go " + spot)
	for _i in range(4):
		await process_frame
	if g.state == "day":
		MainActions.refresh(main)
		var labels: Array = _buttons(main.actions).map(func(b): return b.text)
		_check(labels.has("Search %s" % g.w.loc_name(spot)) and not labels.has("Search here"), "the search names the place (%s)" % str(labels.filter(func(t): return t.begins_with("Search"))))
	# Pressed: it asks first, then walks there and reads (review of #1253). The same deal again.
	var Travel = preload("res://ui/travel_confirm.gd")
	var skipped: bool = Travel.skip_confirm()
	Travel.set_skip_confirm(false)
	main._new_case()
	for _i in range(6):
		await process_frame
	g = main.g
	if g.state == "approach":
		main._run("decline")
		for _i in range(4):
			await process_frame
	main.map.zoom_to("square", false)
	main._on_map_clicked("location", "town_hall")
	main._sync_travel_button()
	main.shortcut_button.pressed.emit()
	await process_frame
	var ask = main.get_node_or_null("TravelConfirm")
	_check(ask != null and ask.visible and not g.moved and g.w.town_hall_uses_left == 3, "pressing the shortcut asks first, and nothing moves")
	if ask != null:
		_buttons(ask).filter(func(b): return b.text == "Travel")[0].pressed.emit()
		for _i in range(12):
			await process_frame
	_check(g.w.town_hall_uses_left == 2 and g.board.any(func(c): return c.get("kind", "") == "town_hall"), "Travel walks there and reads the records")
	Travel.set_skip_confirm(skipped)
	# Talking to somebody picked asks first too, by the talk's own question, then walks there and starts the talk. The same deal again.
	var Talk = preload("res://ui/talk_confirm.gd")
	var talk_skipped: bool = Talk.skip_confirm()
	Talk.set_skip_confirm(false)
	main._new_case()
	for _i in range(6):
		await process_frame
	g = main.g
	if g.state == "approach":
		main._run("decline")
		for _i in range(4):
			await process_frame
	var free: Array = g.w.living().filter(func(n): return g.can_see_ui(n) and g.w.loc_block(n.loc) != "" and str(n.busy_with) == "")
	_check(not free.is_empty(), "somebody's free to talk")
	if not free.is_empty():
		main.map.zoom_to(g.w.loc_block(free[0].loc), false)
		main._on_map_clicked("npc", free[0].id)
		main._sync_travel_button()
		main.shortcut_button.pressed.emit()
		await process_frame
		var asks = main.get_node_or_null("TalkConfirm")
		_check(asks != null and asks.visible and not g.moved, "pressing it asks first, and nothing moves")
		if asks != null:
			_buttons(asks).filter(func(b): return b.text == "Talk")[0].pressed.emit()
			for _i in range(12):
				await process_frame
		_check(g.moved and g.state == "talk" and g.talk_with == free[0], "Talk walks there and starts the conversation")
	Talk.set_skip_confirm(talk_skipped)
	main.queue_free()
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
