## Small UI fixes from Michael's playtest (Nov 22): Exit Game in the More menu; the Workshop's
## "Add readings from/about" lists open in the workshop's viewport, sized to the whole cast;
## the roster tints a card by your guess (blue good, red evil) with no "good" stamp; and
## "Present a case about them" at a nomination stays live when no case is filed: since Dec 9 it
## opens the picker with a note (Michael; the Workshop shortcut left nothing to present from).
##   godot --headless --path . --script res://tools/test_playtest_ui_nov22.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Game = preload("res://game/game.gd")
const GameMeeting = preload("res://game/game_meeting.gd")
const MainActions = preload("res://ui/main_actions.gd")
const UITheme = preload("res://ui/theme.gd")
const CastList = preload("res://ui/cast_list.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene = load("res://ui/main.tscn").instantiate()
	root.add_child(scene)
	scene.show_script_at_start = false
	scene.seed_box.value = 692
	scene.size_opt.select(1)
	scene._new_case()
	scene.roles_win.hide()
	await process_frame

	# 0. The first person in town is chosen at the start of a case (Michael, Dec 20, undoing
	# Nov 29's empty profile), and a new case starts from them again, not from the last pick.
	var opener: String = scene.g.w.living()[0].id
	check(scene.profile.current() == opener and scene.profile._page.visible, "a new case opens on the first person in town")
	var first: String = scene.g.w.npcs[1].id
	scene._on_town_person_clicked(first)
	check(scene.profile.current() == first and scene.profile._page.visible, "a click shows someone else")
	scene._new_case()
	scene.roles_win.hide()
	await process_frame
	check(scene.profile.current() == scene.g.w.living()[0].id and scene._day_pick == "", "a second case starts on its first person again")
	check(not scene.actions.get_children().any(func(b): return b is Button and b.text.begins_with("Talk to")), "and offers no Talk from the town view (Find comes first, Michael, Dec 20)")

	# 1. Exit Game, last in the More menu.
	var more: MenuButton = scene.find_children("*", "MenuButton", true, false).filter(func(b): return b.text == "More ▾")[0]
	var mp: PopupMenu = more.get_popup()
	check(mp.get_item_text(mp.item_count - 1) == scene.EXIT_GAME and mp.get_item_id(mp.item_count - 1) == scene.MoreItem.EXIT, "the More menu ends with Exit Game")

	# 2. The readings lists open in the workshop's viewport, sized for everyone.
	scene.case_view.open_workshop()
	for _i in range(4):
		await process_frame
	var ed = scene.case_view.workshop.editor
	ed._background_menu(Vector2.ZERO)
	await process_frame
	check(ed.bg_about.get_parent() != ed.bg_menu and ed.bg_from.get_parent() != ed.bg_menu, "the name lists aren't embedded in the small menu (they were clipped to it)")
	ed.bg_menu.hide()
	ed._open_bg_list(ed.bg_about)
	await process_frame
	var need: Vector2 = ed.bg_about.get_contents_minimum_size()
	check(ed.bg_about.item_count == scene.g.w.npcs.size() and ed.bg_about.size.y >= mini(int(need.y), ed.bg_about.max_size.y), "the list is tall enough for the whole cast, or scrolls (%s vs %s)" % [ed.bg_about.size, need])
	ed.bg_about.hide()

	# 3. The roster's guess: the border's colour, and none for the dead (Michael, Nov 22 and Jan 1).
	for art in ["cream_good", "cream_evil", "gold_good", "gold_evil"]:
		check(UITheme.tex("ui/plaque_" + art) != null, "a %s plaque" % art)
	var faded: StyleBox = UITheme.grey_nine("ui/plaque_cream", 58, [12, 10, 12, 10])
	var px: Color = faded.texture.get_image().get_pixel(40, 29)
	check(px.s < 0.02 and UITheme.nine("ui/plaque_cream", 58, [12, 10, 12, 10]).texture.get_image().get_pixel(40, 29).s > 0.1, "the dead's plaque has no colour, and the living's keeps its own")
	# The dead keep your mark's border round it: "Keep alignment color even when dead" (Michael, Jan 2; playtest 11604).
	for art in ["cream_good", "cream_evil", "gold_good", "gold_evil"]:
		var alive_px: Image = UITheme.nine("ui/plaque_" + art, 58, [12, 10, 12, 10]).texture.get_image()
		var dead_px: Image = UITheme.nine("ui/plaque_" + art + "_dead", 58, [12, 10, 12, 10]).texture.get_image()
		var vivid := func(y: int) -> float: return alive_px.get_pixel(40, y).s * alive_px.get_pixel(40, y).v
		var edge: int = range(5, 9).reduce(func(best, y): return y if vivid.call(y) > vivid.call(best) else best, 5)
		check(absf(dead_px.get_pixel(40, edge).h - alive_px.get_pixel(40, edge).h) < 0.03 and dead_px.get_pixel(40, edge).s > 0.3 and dead_px.get_pixel(40, 29).s < 0.02, "a dead %s plaque: the border's colour, and none inside it" % art)
	check(CastList.guess_lean("good") == "good" and CastList.guess_lean("evil") == "evil" and CastList.guess_lean("?") == "", "a good or evil guess leans its way; no guess, no tint")
	var gift: String = C.GOOD_ROLES[0]
	check(CastList.guess_lean(gift) == "good" and CastList.guess_lean("demon") == "evil", "a gift guess counts as good, a Demon guess as evil")

	# 4. Present a case about them, with none filed: the button is live and says what to do.
	var g = scene.g
	if g.state == "approach":
		g.command("decline")
	g.w.day = 2
	g.w.phase = C.EVENING
	g.stream_meeting = false
	GameMeeting._start_meeting(g)
	var t = g.w.living_good()[0]
	g.command("nominate %s raw" % t.name.to_lower())
	if g.state == "nomination":
		g.w.meeting["pending"]["supporters_done"] = true
		MainActions.refresh(scene)
		await process_frame
		var put: Button = null
		for b in scene.actions.find_children("*", "Button", true, false):
			if b.text == "Present a case about them…":
				put = b
		check(put != null and not put.disabled, "with no case filed, Present a case about them is live (it was greyed out)")
		var vote_labels: Array = scene.actions.get_children().filter(func(b): return b is Button).map(func(b): return b.text)
		check(not vote_labels.has("Vote to execute") and not vote_labels.has("Vote to spare"), "the vote buttons still wait until Proceed")
		if put != null:
			scene.case_view.visible = false
			# Past the moment when the row ignores a stray second click (playtest 70821).
			scene._vote_row_built_ms = Time.get_ticks_msec() - MainActions.VOTE_SETTLE_MS - 1
			put.pressed.emit()
			await process_frame
			check(not scene.case_view.visible, "it stays on the meeting, not the Workshop")
			var note = scene.popup.find_child("PickerNote", true, false)
			var nominee_name: String = g.w.by_id[g.w.meeting["pending"]["nominee"]].name
			check(note != null and note.text == "No case names %s yet. Build one in the Case Workshop, then present it here." % nominee_name, "and the picker says to build one, naming them (playtest 35941, U10)")
			# ...with a button straight to the Workshop (playtest 35941, U10).
			var ws = scene.popup.find_child("PickerWorkshop", true, false)
			check(ws != null, "the picker carries a button to the Case Workshop")
			if ws != null:
				ws.pressed.emit()
				await process_frame
				check(scene.case_view.visible, "which opens the Workshop")
				scene.case_view.visible = false
	else:
		check(false, "the nomination opens (state %s)" % g.state)

	# A ward or scorched sigil isn't shown from a button: the warded one announces it (#639, Nov 29).
	var gw = scene.g
	var saved = gw.w.living()[0]
	preload("res://game/game_board.gd").add_card(gw, {"kind": "scorched_sigil", "source": "evidence", "subject": [saved.id], "target": saved.id,
		"loc": "home_" + saved.id, "block": saved.home_block, "night": gw.w.day, "day": gw.w.day, "phase": C.NIGHT, "private": true, "text": "A scorched sigil."})
	gw.state = "meeting"
	MainActions.refresh(scene)
	await process_frame
	check(not scene.actions.get_children().any(func(b): return b is Button and b.text.begins_with("Show the town")), "no 'Show the town' button for a ward or sigil at the meeting")
	print("Playtest UI (Nov 22): %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
