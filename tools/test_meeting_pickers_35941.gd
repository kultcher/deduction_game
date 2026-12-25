## Meeting fixes from playtest 35941:
## - U7: while the town takes stock of a hanging, the meeting shows only the answers and
##   "Let the town speak (wait)"; its other options wait.
## - U12: a filed case the player hid still shows in the case pickers, marked "[hidden]",
##   while other hidden cards stay out of them.
##   godot --headless --path . --script res://tools/test_meeting_pickers_35941.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const GameMeeting = preload("res://game/game_meeting.gd")
const GameBoard = preload("res://game/game_board.gd")
const MainActions = preload("res://ui/main_actions.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	call_deferred("_run")

func _labels(scene) -> Array:
	return scene.actions.find_children("*", "Button", true, false).map(func(b): return b.text)

func _button(scene, text: String) -> Button:
	for b in scene.actions.find_children("*", "Button", true, false):
		if b.text == text:
			return b
	return null

func _picker_lines(scene) -> Array:
	var out: Array = []
	var tree: Tree = scene.popup.find_children("*", "Tree", true, false)[0]
	var item: TreeItem = tree.get_root().get_first_child() if tree.get_root() != null else null
	while item != null:
		out.append(item.get_text(0))
		item = item.get_next()
	return out

func _run() -> void:
	# Any deal will do: the suite needs a 10-person town and a meeting.
	var scene = load("res://ui/main.tscn").instantiate()
	root.add_child(scene)
	scene.show_script_at_start = false
	scene.seed_box.value = int(FixtureSeeds.search_deal(func(_g): return {"any": true}, 10)["seed"])
	scene.size_opt.select(1)
	scene._new_case()
	scene.roles_win.hide()
	await process_frame
	var g = scene.g
	if g.state == "approach":
		g.command("decline")
	g.w.day = 2
	g.w.phase = C.EVENING
	g.stream_meeting = false
	GameMeeting._start_meeting(g)
	MainActions.refresh(scene)
	await process_frame

	# U7. The game sets stock_beat from yesterday's hanging (GameMeeting._stock_beat); staging a
	# real hanging takes a whole day, so the beat is set here the way that function sets it.
	var t = g.w.living()[0]
	g.stock_beat = {"target": t.id, "day": int(g.w.day)}
	MainActions.refresh(scene)
	await process_frame
	var labels: Array = _labels(scene)
	check(labels.has("Say %s was one of them" % t.name) and labels.has("Say %s was innocent" % t.name), "taking stock offers the two answers (%s)" % str(labels))
	check(labels.has("Let the town speak (wait)"), "and keeping quiet")
	check(not labels.has("Present a case…") and not labels.has("Nominate…") and not labels.has("Call on…") and not labels.has("Close the meeting"), "and nothing else until it's answered (playtest 35941, U7)")
	g.stock_beat = {}
	MainActions.refresh(scene)
	await process_frame
	labels = _labels(scene)
	check(labels.has("Present a case…") and labels.has("Nominate…"), "once answered, the meeting's options come back")

	# U10. With nothing filed, the floor's picker says to build a case, and offers the Workshop.
	var empty_present: Button = _button(scene, "Present a case…")
	if empty_present != null:
		empty_present.pressed.emit()
		await process_frame
		var note = scene.popup.find_child("PickerNote", true, false)
		check(note != null and note.text == MainActions.NO_CASES_NOTE, "with no case filed, the floor's picker says to build one")
		check(scene.popup.find_child("PickerWorkshop", true, false) != null, "and offers the Workshop")
		scene.popup.hide()

	# U12. A hidden filed case stays in the case picker; a hidden card that isn't a case doesn't.
	# Filed the way the Workshop files one, accusing someone the player could nominate.
	var suspect = g.w.living()[1]
	var case_n: int = GameBoard.add_card(g, {"kind": "deduction", "source": "player", "subject": [suspect.id],
		"conclusion": {"a": suspect.id, "type": "evil"}, "day": g.w.day, "phase": C.EVENING, "text": "Case: %s is evil." % suspect.name})
	var other_n: int = -1
	for c in g.board:
		if c["kind"] != "deduction" and not c.get("deleted", false):
			other_n = int(c["n"])
			break
	g.hide_card(case_n, true)
	if other_n > 0:
		g.hide_card(other_n, true)
	g.show_hidden = false
	var present: Button = _button(scene, "Present a case…")
	check(present != null, "the floor's Present a case is offered")
	if present != null:
		present.pressed.emit()
		await process_frame
		var lines: Array = _picker_lines(scene)
		check(lines.any(func(l): return l.begins_with("[hidden] ") and ("#%d" % case_n) in l), "the hidden case is still listed, marked hidden (%s)" % str(lines))
		check(scene.popup.find_child("PickerWorkshop", true, false) != null, "and the picker opens the Workshop too (U10)")
		scene.popup.hide()
	check(not g.show_hidden, "listing it leaves the board's Show hidden switch as it was")
	# A card picker that isn't for cases keeps hidden cards out.
	var any_card: Callable = func(c): return true
	preload("res://ui/main_pickers.gd").card(scene, "Pick a card", any_card, func(_n, _x): pass, false)
	await process_frame
	var all_lines: Array = _picker_lines(scene)
	if other_n > 0:
		check(not all_lines.any(func(l): return ("#%d " % other_n) in l or l.ends_with("#%d" % other_n)), "a hidden card that isn't a case stays out")
	scene.popup.hide()
	# A card about them that can't be used now is listed greyed out, with why, and can't be picked (Michael, Dec 23).
	var picks: Array = []
	preload("res://ui/main_pickers.gd").card(scene, "Pick a card", func(c): return int(c.n) == case_n, func(n, _x): picks.append(n), false, false, "", false, func(_c): return "They've just answered this reading.")
	await process_frame
	var tree: Tree = scene.popup.find_children("*", "Tree", true, false)[0]
	var row: TreeItem = tree.get_root().get_first_child()
	check(row != null and row.get_text(0).ends_with("They've just answered this reading.") and not row.is_selectable(0), "greyed out with its reason, and not selectable (%s)" % (row.get_text(0) if row != null else "no row"))
	scene.popup.hide()

	print("%d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)
