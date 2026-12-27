## The interface sounds (ui/sfx.gd; sfx catalog §2, clips chosen by Michael, Dec 19): which kind
## each control plays, that a window's page replaces the tick of the button that opened it, that
## a choice closing its menu is heard once, that a greyed-out button refuses, and the settings.
## Runs headless, so it arms the player itself; the audio driver is the dummy one.
extends SceneTree

const Sfx = preload("res://ui/sfx.gd")
const SettingsPanel = preload("res://ui/settings_panel.gd")

var fails := 0

func check(ok: bool, what: String) -> void:
	if ok:
		print("PASS: ", what)
	else:
		fails += 1
		print("FAIL: ", what)

func _initialize() -> void:
	for kind in Sfx.STREAMS:
		var paths: Array = Sfx.STREAMS[kind] if Sfx.STREAMS[kind] is Array else [Sfx.STREAMS[kind]]
		check(paths.all(func(pth): return ResourceLoader.exists(pth)), "the %s clip is in the project" % kind)
	check(float(Sfx.GAIN_DB.close) < float(Sfx.GAIN_DB.open), "the closing page is quieter than the opening one (Michael, Dec 19)")
	check(ProjectSettings.get_setting("autoload/UISounds", "") == "*res://ui/sfx.gd", "the player is an autoload, so every scene gets it")

	var host := Control.new()
	root.add_child(host)
	await process_frame
	# The autoload, when the run has one (its headless _ready leaves it unarmed), so that
	# Sfx.cue finds the player under its own name; otherwise one made here under that name.
	var sfx: Node = root.get_node_or_null("UISounds")
	if sfx == null:
		sfx = Sfx.new()
		sfx.name = "UISounds"
		root.add_child(sfx)
		await process_frame
	sfx.arm()
	# Each case below waits out the cooldown and the overlap window first.
	var gap := func(): OS.delay_msec(Sfx.OVERLAP_MS + 20)

	# Kinds: a plain button taps, a marked one plays its mark, a button inside a marked
	# container plays the container's, and its own mark still wins.
	var plain := Button.new()
	host.add_child(plain)
	check(Sfx.kind_for(plain) == "tap", "an ordinary button taps")
	var box := VBoxContainer.new()
	Sfx.mark_children(box, "choose")
	host.add_child(box)
	var inner := Button.new()
	box.add_child(inner)
	var commit := Sfx.mark(Button.new(), "commit")
	box.add_child(commit)
	check(Sfx.kind_for(inner) == "choose", "a button in a picker chooses")
	check(Sfx.kind_for(commit) == "commit", "a marked button keeps its own kind inside it")
	sfx.played.clear()
	plain.pressed.emit()
	check(sfx.played == ["tap"], "pressing it plays the tap (%s)" % str(sfx.played))
	gap.call()
	sfx.played.clear()
	commit.pressed.emit()
	check(sfx.played == ["commit"], "pressing a commit plays the commit (%s)" % str(sfx.played))

	# Cooldown: a double press plays once.
	gap.call()
	sfx.played.clear()
	plain.pressed.emit()
	plain.pressed.emit()
	check(sfx.played == ["tap"], "a double press plays once (%s)" % str(sfx.played))

	# Refuse: a greyed-out button's click.
	gap.call()
	sfx.played.clear()
	var off := Button.new()
	off.disabled = true
	host.add_child(off)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	off.gui_input.emit(click)
	check(sfx.played == ["refuse"], "clicking a greyed-out button refuses (%s)" % str(sfx.played))

	# A window: opening it from a button plays the page, not tick-and-page, whichever handler
	# runs first; a choice that closes it is heard once; closing it alone plays the closing page.
	var popup := PopupPanel.new()
	Sfx.mark_children(popup, "choose")
	host.add_child(popup)
	var item := Button.new()
	popup.add_child(item)
	var opener := Button.new()
	opener.pressed.connect(func(): popup.popup_centered())   # connected before the hook, as call sites do
	host.add_child(opener)
	await process_frame
	gap.call()
	sfx.played.clear()
	opener.pressed.emit()
	await process_frame
	check(sfx.played == ["open"], "opening a window from a button plays only the page (%s)" % str(sfx.played))
	gap.call()
	sfx.played.clear()
	item.pressed.connect(func(): popup.hide())
	item.pressed.emit()
	await process_frame
	await process_frame
	check(sfx.played == ["choose"], "a choice that closes its menu is heard once (%s)" % str(sfx.played))
	gap.call()
	popup.popup_centered()
	await process_frame
	gap.call()
	sfx.played.clear()
	popup.hide()
	await process_frame
	await process_frame
	check(sfx.played == ["close"], "closing a window alone plays the closing page (%s)" % str(sfx.played))

	# Dropdown menus and silenced windows don't play pages; tooltips never do.
	check(not Sfx.window_sounds(PopupMenu.new()), "a dropdown menu plays no page")
	var quiet := PopupPanel.new()
	quiet.set_meta(Sfx.META_WINDOW, "none")
	check(not Sfx.window_sounds(quiet), "a window marked silent plays no page")
	check(Sfx.window_sounds(PopupPanel.new()), "an ordinary popup does")
	# The panel that stands in for a populated dropdown (ui/column_menus.gd) is a dropdown too
	# (Codex on #1124).
	var opt := OptionButton.new()
	for i in 3:
		opt.add_item("Choice %d" % i)
	host.add_child(opt)
	await process_frame
	preload("res://ui/column_menus.gd").show_columns(opt.get_popup())
	var stand_in = opt.get_popup().get_meta("column_popup", null)
	check(stand_in is PopupPanel and not Sfx.window_sounds(stand_in), "the panel standing in for a dropdown plays no page")
	if stand_in is Window:
		stand_in.hide()

	# The case board (catalog §3; Michael, Dec 19): the board and the Workshop cue their sounds
	# by name; a card dragged plays the pick-up and, let go, the drop, unless the Workshop's
	# slide has just played for it.
	for kind in ["pin", "pickup", "drop", "workshop", "link", "cut", "file"]:
		check(Sfx.STREAMS.has(kind), "the board has a %s sound" % kind)
	check(float(Sfx.GAIN_DB.drop) < float(Sfx.GAIN_DB.pin), "the drop is softer than the pin")
	gap.call()
	sfx.played.clear()
	Sfx.cue(host, "link")
	check(sfx.played == ["link"], "a cue from anywhere in the tree plays (%s)" % str(sfx.played))
	check(Sfx.is_card_drag({"cards": [3]}) and Sfx.is_card_drag({"pin": 4}) and not Sfx.is_card_drag({"text": "x"}), "board cards and pinned deductions count as card drags; other drags don't")
	gap.call()
	sfx.played.clear()
	var preview := Label.new()
	host.force_drag({"cards": [1]}, preview)
	await process_frame
	check(sfx.played == ["pickup"], "picking up a card plays the pick-up (%s)" % str(sfx.played))
	gap.call()
	sfx.played.clear()
	sfx._notification(Node.NOTIFICATION_DRAG_END)
	check(sfx.played == ["drop"], "letting it go plays the drop (%s)" % str(sfx.played))
	gap.call()
	sfx._card_drag = true
	sfx.played.clear()
	Sfx.cue(host, "workshop")
	sfx._notification(Node.NOTIFICATION_DRAG_END)
	check(sfx.played == ["workshop"], "dropped into the Workshop, only its slide plays (%s)" % str(sfx.played))

	# New evidence on the board plays the pin once per refresh that brings it, and dealing a
	# case is silent. The main screen deals a real case; the extra card is appended by hand
	# (the game adds cards as play goes on, which a test can't schedule cheaply), and only the
	# count is read, so its contents don't matter.
	var scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	scene.pacing_enabled = false
	root.add_child(scene)
	for i in 4:
		await process_frame
	scene._refresh_all()
	gap.call()
	sfx.played.clear()
	scene._cue_new_cards()
	check(not sfx.played.has("pin"), "a dealt case's opening cards play no pin (%s)" % str(sfx.played))
	scene.g.board.append({"n": scene.g.board.size() + 1, "kind": "info", "text": "(test card)"})
	scene.g.board.append({"n": scene.g.board.size() + 1, "kind": "info", "text": "(test card 2)"})
	scene._cue_new_cards()
	check(sfx.played == ["pin"], "two new cards play one pin (%s)" % str(sfx.played))
	gap.call()
	sfx.played.clear()
	scene._cue_new_cards()
	check(sfx.played.is_empty(), "and nothing more until another lands")
	scene.g.board.pop_back()
	scene.g.board.pop_back()
	# The town (catalog §4; Michael, Dec 20): footsteps on the block's own ground as you walk there.
	check(Sfx.GROUND.square == "walk_stone" and Sfx.GROUND.docks == "walk_wood" and Sfx.GROUND.hill == "walk_dirt" and Sfx.GROUND.market == "walk_dirt", "stone for the Square, wood for the Docks, dirt for the Hill and the Market")
	if scene.g.state == "approach":
		scene._run("decline")
	# Committing to talk to someone walks you to them first: that walk is heard too (Michael,
	# Dec 20: "make sure the commit and talk to person flow counts as a go").
	var who = null
	for n in scene.g.w.npcs:
		if n.alive and n.busy_with == "" and scene.g.can_see(n):
			who = n
			break
	if who != null and not scene.g.moved and scene.g.state == "day":
		gap.call()
		sfx.played.clear()
		preload("res://ui/main_actions.gd").talk_to_person(scene, who.id)
		for i in 10:
			await process_frame
		var ground: String = Sfx.GROUND.get(scene.g.w.loc_block(str(scene.g.loc)), "")
		check(ground != "" and sfx.played.has(ground), "talking to %s walks you there, and the walk is heard (%s)" % [who.name, str(sfx.played)])
		if scene.g.state == "talk":
			scene._run("bye")
			for i in 5:
				await process_frame
	var here: String = scene.g.w.loc_block(str(scene.g.loc))
	var there: String = "docks" if here != "docks" else "square"
	# One walk a phase: the talk flow above took it, so a second walk is refused, and silent.
	gap.call()
	sfx.played.clear()
	scene._run("go " + there)
	for i in 5:
		await process_frame
	check(not sfx.played.has(Sfx.GROUND[there]), "a refused walk is silent (%s)" % str(sfx.played))
	# The night's choices (Michael, Dec 20): a lookout's shutter and exhale, sleep's candle. Here
	# the command is taken as accepted (no error in its events) to hear what plays after it.
	var kept_events: Array = scene.g.last_events
	scene.g.last_events = []
	gap.call()
	sfx.played.clear()
	scene._cue_town("lookout square")
	gap.call()
	scene._cue_town("sleep")
	check(sfx.played == ["lookout", "sleep"], "keeping a lookout and sleeping each have their sound (%s)" % str(sfx.played))
	scene.g.last_events = kept_events
	# The grimoire (catalog §7; Michael, Dec 20): thumped open, a page for the first person, their
	# role cards dealt and the seal stamped, a page for the next. The reveal is built from this
	# case as it stands; only its sounds are checked here (test_grim_reveal checks its content).
	const RevealOverlay = preload("res://ui/reveal/reveal_overlay.gd")
	gap.call()
	sfx.played.clear()
	var rv = RevealOverlay.open(host, scene.g, preload("res://ui/daily_guess.gd").verdict(scene.g))
	check(sfx.played.slice(0, 2) == ["grim_open", "grim_page"], "the grimoire thumps open, then turns the first page (%s)" % str(sfx.played))
	gap.call()
	sfx.played.clear()
	rv.card.skip_to_end()
	check(sfx.played.has("grim_deal") and sfx.played.has("grim_stamp"), "the role cards are dealt and the seal stamps (%s)" % str(sfx.played))
	gap.call()
	sfx.played.clear()
	rv.next()
	check(sfx.played == ["grim_page"], "the next person turns a page (%s)" % str(sfx.played))
	rv.queue_free()
	# The crowd stops when an execution's sequence takes the screen (Codex on #1132).
	Sfx.set_loop(host, "crowd", true)
	scene.pacing_open = true
	scene._refresh_all()
	check(sfx._loop_kind == "", "the crowd fades when the execution's sequence begins")
	scene.pacing_open = false
	scene.queue_free()
	await process_frame

	# The phase bells (catalog §5; Michael, Dec 19) ring as their headline appears, on a player
	# of their own, so the clicks that follow don't cut them off.
	const Headlines = preload("res://ui/headline_overlay.gd")
	check(Headlines.bell_for({"kind": "dawn", "text": "Day 2 Dawns"}) == "dawn", "Dawn's headline rings the dawn bell")
	check(Headlines.bell_for({"kind": "nightfall", "text": "Night 2 Falls"}) == "nightfall", "Nightfall's rings the night bell")
	check(Headlines.bell_for({"kind": "phase", "text": "Day 2: the town meeting"}) == "meeting", "the town meeting's rings the meeting bell")
	check(Headlines.bell_for({"kind": "phase", "text": "Day 2, Afternoon"}) == "afternoon", "the afternoon's heading plays the birdsong")
	check(Headlines.bell_for({"kind": "phase", "text": "Day 2, Evening"}) == "evening", "the evening's plays the crickets and the crow")
	check(float(Sfx.GAIN_DB.afternoon) < float(Sfx.GAIN_DB.dawn), "the birdsong sits under the bells (Michael, Dec 19)")
	check("afternoon" in Sfx.BELLS and "evening" in Sfx.BELLS, "and both play on the long player, so clicks don't cut them off")
	check(Headlines.bell_for({"kind": "death", "text": "Ada was found dead"}) == "", "nor does other news")
	gap.call()
	sfx.played.clear()
	var overlay = Headlines.new()
	host.add_child(overlay)
	overlay.enqueue({"kind": "nightfall", "text": "Night 1 Falls"})
	check(sfx.played == ["nightfall"], "showing Nightfall's headline rings it (%s)" % str(sfx.played))
	for i in 6:
		gap.call()
		plain.pressed.emit()
	check(sfx._bell.stream == sfx._streams.nightfall, "six clicks later the bell's player still holds the bell")
	overlay.queue_free()
	# Muting mid-bell stops the bell at once (Codex on #1129).
	sfx.play("dawn")
	sfx.set_enabled(false)
	check(not sfx._bell.playing, "muting sound effects stops a ringing bell")
	sfx.set_enabled(true)
	gap.call()
	sfx.played.clear()
	Sfx.cue(host, "ward")
	check(sfx.played == ["ward"], "warding a door plays the chalk (%s)" % str(sfx.played))

	# The town meeting (catalog §6; Michael, Dec 20): the staff for a nomination and the block,
	# a coin for each vote to execute, a bell for Clemency, and a crowd looping very quietly.
	check(Headlines.bell_for({"kind": "nomination", "text": "Ada nominates Bram"}) == "nominate", "a nomination strikes the staff once")
	check(Headlines.bell_for({"kind": "block", "text": "Bram is now on the block"}) == "block", "the block strikes it twice")
	for kind in ["staff", "nominate", "block", "vote", "clemency", "crowd"]:
		check(Sfx.STREAMS.has(kind), "the meeting has a %s sound" % kind)
	check(float(Sfx.GAIN_DB.crowd) <= -20.0, "the crowd sits very low (Michael, Dec 20)")
	gap.call()
	sfx.played.clear()
	Sfx.set_loop(host, "crowd", true)
	Sfx.set_loop(host, "crowd", true)
	check(sfx.played == ["crowd"] and sfx._loop.playing, "the crowd starts once, however often the meeting refreshes (%s)" % str(sfx.played))
	check(sfx._streams.crowd.loop, "and it loops")
	Sfx.set_loop(host, "crowd", false)
	check(sfx._loop_kind == "", "leaving the meeting fades it out")
	sfx.set_enabled(false)
	check(not sfx._loop.playing, "muting stops it at once")
	sfx.set_enabled(true)
	# Every way into the meeting strikes the staff once the town has gathered (Codex on #1132).
	var mv = preload("res://ui/meeting_view.gd").new()
	host.add_child(mv)
	gap.call()
	sfx.played.clear()
	mv.arrive()
	await create_timer(mv.DUSK_ARRIVAL + 0.2).timeout
	check(sfx.played == ["staff"], "arriving at the meeting strikes the staff after the gathering (%s)" % str(sfx.played))
	# Leaving before it strikes keeps it silent (maintenance report A-H3, Dec 21).
	gap.call()
	sfx.played.clear()
	mv.arrive()
	mv.cancel_arrival()
	await create_timer(mv.DUSK_ARRIVAL + 0.2).timeout
	check(sfx.played == [], "leaving the meeting first cancels the staff (%s)" % str(sfx.played))
	mv.queue_free()

	# The execution and the night's reveal (catalog §7; Michael, Dec 20).
	const CutsceneSounds = preload("res://ui/pacing/cutscene_sounds.gd")
	check(sfx._streams.tear is Array and sfx._streams.tear.size() == 5, "the tears are a pool of five")
	# The execution: the rope and trapdoor as the portrait comes up, the toll at the closing line.
	var exec_beats: Array = [{"type": "fade"}, {"type": "portrait", "id": "x"}, {"type": "headline", "pos": "above"},
		{"type": "mark", "id": "x"}, {"type": "headline", "pos": "below"}]
	var cs = CutsceneSounds.new(host, exec_beats)
	gap.call()
	sfx.played.clear()
	for b in exec_beats:
		cs.beat(b)
	check(sfx.played == ["hang_drop", "toll"], "the hanging plays the drop, then the toll after the tear (%s)" % str(sfx.played))
	# The night's reveal has no rope and no toll.
	var night = CutsceneSounds.new(host, [{"type": "fade"}, {"type": "headline", "pos": "above"}, {"type": "wheel"}, {"type": "headline", "pos": "below"}])
	gap.call()
	sfx.played.clear()
	for b in [{"type": "headline", "pos": "above"}, {"type": "wheel"}, {"type": "headline", "pos": "below"}]:
		night.beat(b)
	check(sfx.played.is_empty(), "the night's beats alone play nothing (%s)" % str(sfx.played))
	# A real wheel: ticks as slices pass, the whoosh at the wind-up, the kill at the strike, and
	# one tear per tear across the portrait.
	const KillWheel = preload("res://ui/fx/kill_wheel.gd")
	var wheel = KillWheel.new()
	wheel.size = Vector2(600, 600)
	host.add_child(wheel)
	var folk: Array = []
	for i in 8:
		folk.append({"id": "p%d" % i, "name": "P%d" % i, "portrait": null})
	wheel.play({"people": folk, "victim": "p3", "kill": true})
	sfx.played.clear()
	sfx.cooldown_ms = 0   # frames run faster than real time here: let every tick through
	var ticks := 0
	while wheel.playing:
		wheel.advance(1.0 / 60.0)
		night.tick(wheel)
		ticks += 1
		if ticks > 1200:
			break
	var heard: Array = sfx.played
	check(heard.count("wheel_click") >= 5, "the wheel ticks as it spins (%d ticks heard)" % heard.count("wheel_click"))
	check(heard.has("wheel_stop") and heard.has("whoosh") and heard.has("kill"), "then it lands, the pitchfork winds up and strikes (%s)" % str(heard.filter(func(k): return k != "wheel_click")))
	check(heard.find("whoosh") < heard.find("kill"), "the whoosh comes before the strike")
	check(heard.count("wheel_click") >= 12, "a tick for most slices passing: 8 people, three turns (%d)" % heard.count("wheel_click"))
	wheel.queue_free()
	sfx.cooldown_ms = Sfx.COOLDOWN_MS
	# Tears close together each sound, with the cooldown in force (Codex on #1136: reduced
	# motion halves the kill's gaps to 25-50 ms); several due in one frame sound as one.
	var tearing = preload("res://ui/fx/paper_tear.gd").new()
	tearing.mode = "demon"
	tearing._tears = [{"from": 0.10}, {"from": 0.13}, {"from": 0.16}, {"from": 0.16}]
	host.add_child(tearing)
	var ts = CutsceneSounds.new(host, [])
	gap.call()
	sfx.played.clear()
	for at in [0.10, 0.13, 0.16]:
		tearing.t = at
		ts._tick_tear(tearing)
	check(sfx.played == ["tear_fast", "tear_fast", "tear_fast"], "tears 30 ms apart each sound; two due at once sound as one (%s)" % str(sfx.played))
	tearing.queue_free()
	# A click that skips the wheel still sounds the strike and the remaining tears, once each,
	# and no whoosh after the blow (Codex on #1136). Real portraits, so the kill tears.
	const PacingOverlay = preload("res://ui/pacing/pacing_overlay.gd")
	var cast: Array = []
	for id in ["agnes", "bart", "constance", "dorian", "edda"]:
		cast.append({"id": id, "name": id.capitalize()})
	var ov = PacingOverlay.open(host, null, [{"type": "wheel", "people": cast, "victim": "constance", "kill": true}], false)
	await process_frame
	gap.call()
	sfx.played.clear()
	ov.click()
	check(sfx.played.has("kill") and sfx.played.count("tear_fast") == 1, "skipping the wheel plays the strike and one tear for the rest (%s)" % str(sfx.played))
	check(not sfx.played.has("whoosh"), "and no whoosh after the blow")
	ov.finish()
	# A held ward rings glass off the strike; a quiet night keeps the plain bump (Michael, Dec 20).
	for warded in [true, false]:
		var wcs = CutsceneSounds.new(host, [])
		wcs.beat({"type": "wheel", "kill": false, "warded": warded})
		var nw = KillWheel.new()
		nw.size = Vector2(400, 400)
		host.add_child(nw)
		nw.play({"people": folk, "victim": "p2", "kill": false})
		wcs.tick(nw)
		gap.call()
		sfx.played.clear()
		nw.skip_to_end()
		check(sfx.played.has("rebuff" if warded else "nokill") and not sfx.played.has("nokill" if warded else "rebuff"), ("a held ward rings glass" if warded else "a quiet night bumps plainly") + " (%s)" % str(sfx.played))
		nw.queue_free()
	# The toll stands in for the nightfall bell that follows an execution.
	gap.call()
	sfx.played.clear()
	sfx.play("toll")
	gap.call()
	sfx.play("nightfall")
	check(sfx.played == ["toll"], "after the toll, nightfall doesn't ring the same bell again (%s)" % str(sfx.played))
	gap.call()
	sfx.play("dawn")
	gap.call()
	sfx.play("nightfall")
	check(sfx.played.back() == "nightfall", "an ordinary nightfall still rings")

	# The end of a case (catalog §7; Michael, Dec 20).
	check(Headlines.bell_for({"kind": "ending", "text": "Victory"}) == "won", "Victory rings the bell over the cheer")
	check(Headlines.bell_for({"kind": "ending", "text": "Defeat"}) == "lost", "Defeat plays the wind, the crow and the far bell")
	for kind in ["won", "lost", "grim_open", "grim_page", "grim_deal", "grim_stamp"]:
		check(Sfx.STREAMS.has(kind), "the ending has a %s sound" % kind)

	# Muted: nothing plays.
	gap.call()
	sfx.enabled = false
	sfx.played.clear()
	plain.pressed.emit()
	check(sfx.played.is_empty(), "muted, a press is silent")
	sfx.enabled = true

	# The Settings panel carries the sound-effect volume and mute beside the music's.
	var panel = SettingsPanel.open(host)
	check(panel.find_child("SfxVolume", true, false) is HSlider, "Settings has a sound-effects volume slider")
	check(panel.find_child("MuteSfx", true, false) is CheckBox, "and a mute for them")
	panel.hide()

	print("%d failures" % fails)
	quit(1 if fails > 0 else 0)
