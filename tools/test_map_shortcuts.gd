## Playtest 35941 (Michael, Dec 21): on a zoomed block, a building is picked before committing to
## the block, and the actions offer [Visit the block] > [what you'd do there] (U4); "Search here"
## names the place (U5).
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
	var crumb: Node = null
	for ch in main.actions.get_children():
		if ch is HFlowContainer and _buttons(ch).size() == 2:
			crumb = ch
	_check(crumb != null, "the actions show a two-step crumb")
	if crumb != null:
		var bs: Array = _buttons(crumb)
		_check(bs[0].text == "Visit %s" % C.block_name("square"), "first: visit the block (%s)" % bs[0].text)
		_check(bs[1].text == "Check the Town Hall records", "then the shortcut (%s)" % bs[1].text)
		# The tutorial greys the crumb's buttons too: a step that only allows visiting the block
		# must grey the shortcut before its travel can run (Codex on #1215). A one-step tutorial
		# stands in for a real step; the real ones need the tutorial's own deal.
		var tut = preload("res://ui/tutorial.gd").new([{"text": "Visit the block.", "buttons": ["Visit "]}])
		tut.m = main
		tut.index = 0
		tut.decorate(main)
		_check(bs[1].disabled and not bs[0].disabled, "a tutorial step that allows only Visit greys the shortcut, not the visit")
		tut.free()
	# The shortcut's commands walk there and act; a crime scene's is its search.
	var sc: Dictionary = MainActions.place_shortcut(main, "town_hall")
	_check(sc.cmds == ["go town_hall", "records"], "the records shortcut goes, then reads")
	_check(MainActions.place_shortcut(main, "") .is_empty(), "nothing picked, no shortcut")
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
	main.queue_free()
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
