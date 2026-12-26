## The playtest release (Michael, Nov 29): the name, the title screen, Settings, the quit
## question, the tester's log, and the spoiler tools a release build hides.
##   godot --headless --path . --script res://tools/test_playtest_release.gd
extends SceneTree

const GameSettings = preload("res://ui/game_settings.gd")
const SettingsPanel = preload("res://ui/settings_panel.gd")
const QuitConfirm = preload("res://ui/quit_confirm.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	call_deferred("_run")

func _frames(n: int = 4) -> void:
	for i in range(n):
		await process_frame

func _run() -> void:
	check(str(ProjectSettings.get_setting("application/config/name")) == "No Saints at Sundown", "the window is titled No Saints at Sundown")
	var scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	scene.pacing_enabled = false
	root.add_child(scene)
	await _frames()
	var g = scene.g
	g.log_dir = "user://test_logs"
	check(g != null, "a headless run skips the title screen and deals a case")
	var header_ok: bool = false
	for n in scene.find_children("*", "Label", true, false):
		if n.text == "No Saints at Sundown":
			header_ok = true
	check(header_ok, "the header bar reads No Saints at Sundown")
	check(scene.out.get_parsed_text().contains("NO SAINTS AT SUNDOWN  (case #"), "the log opens with the new name")

	# The title screen: built, hidden in a headless run, and New case leads to the New Case screen.
	var title = scene.title_screen
	check(title != null and not title.visible, "the title screen is built and stays hidden headless")
	var names: Array = title.buttons.get_children().map(func(b): return b.text)
	# Credits joined the list before Quit (release readiness, Dec 19).
	check(names == ["New case", "How to play", "Tutorial", "Past cases", "Settings", "Credits", "Quit"], "it offers New case / How to play / Tutorial / Past cases / Settings / Credits / Quit (%s)" % ", ".join(PackedStringArray(names)))
	check(title.logo.texture != null, "the logo is loaded")
	var vig = title.get_node_or_null("Vignette")
	check(vig != null and vig.texture != null and title.BG_EDGE.get_luminance() < 0.05 and title.BG_EDGE.r > title.BG_EDGE.b,
		"the logo sits on a warm near-black with an ember glow (Michael, Nov 29)")
	title.open()
	title.new_case_requested.emit()
	await _frames()
	check(not title.visible and scene.new_case_screen.visible, "New case opens the New Case screen")
	check(scene.new_case_screen.select.back_btn.is_visible_in_tree() and scene.new_case_screen.select.back_btn.text == "Back" and not scene.new_case_screen.warn_label.visible,
		"from the title it offers Back, with no abandoned-case warning")
	scene.new_case_screen.hide()
	title.how_to_play_requested.emit()
	await _frames()
	var manual = scene.get_node_or_null("FieldManual")
	check(manual != null and manual.visible and manual.current_id == "", "How to play opens the Diabologue's landing page, with no case dealt yet")
	if manual != null:
		manual.queue_free()
		await _frames()
	# The tutorial is a title option (Michael, Dec 6), recommended until played or skipped.
	title.open()
	check(title.tutorial_button.text == title.TUTORIAL_LABEL, "the Tutorial button (headless counts it as played, so not marked recommended)")
	title.tutorial_requested.emit()
	await _frames()
	check(not title.visible and scene.tutorial != null and scene.tutorial.active(), "Tutorial on the title starts the tutorial")
	# Main Menu in More: mid-case it asks first, then shows the title and ends the tutorial.
	scene._open_notes()
	await _frames()
	var notes_open: bool = scene.notes_win != null and scene.notes_win.visible
	scene._on_more(scene.MoreItem.MAIN_MENU)
	await _frames()
	var ask = scene.get_node_or_null("QuitConfirm")
	var yes: Button = ask.find_child("Quit", true, false) if ask != null else null
	check(yes != null and yes.text == "Main Menu", "Main Menu asks first mid-case")
	if yes != null:
		yes.pressed.emit()
		await _frames()
	check(title.visible and (scene.tutorial == null or not scene.tutorial.active()), "and then shows the title, the tutorial ended")
	check(notes_open and not scene.notes_win.visible, "the case's windows (here Case notes) close on the way to the title")
	# New case from that title offers a fresh seed, not the case just played (Codex on #809).
	var played_seed: int = scene._case_seed
	title.new_case_requested.emit()
	await _frames()
	check(scene.new_case_screen.case_seed != played_seed, "New case from the title doesn't deal the same case again (%d)" % played_seed)
	scene.new_case_screen.hide()
	scene.new_case_screen.cancelled.emit()
	await _frames()
	# New case from that title, then Back: the title again, not the case left behind it (Codex on #809).
	title.new_case_requested.emit()
	await _frames()
	scene.new_case_screen.hide()
	scene.new_case_screen.cancelled.emit()
	await _frames()
	check(title.visible, "Back from a New case opened on the title returns to the title, with a case behind it")
	title.hide()
	# Not while the town is busy (testimony streaming, a case being put): nothing opens (Codex on #809).
	scene._cmd_busy = true
	scene._request_main_menu()
	await _frames()
	check(scene.get_node_or_null("QuitConfirm") == null or not scene.get_node("QuitConfirm").visible, "Main Menu waits while the town is busy")
	scene._cmd_busy = false
	scene._new_case()
	await _frames()
	title.hide()
	g = scene.g   # a fresh case after the trip to the title
	g.log_dir = "user://test_logs"

	# Replay tutorial, from the Diabologue (Michael, Dec 21; maintenance report A-H1).
	scene.open_field_manual()
	await _frames()
	scene.get_node("FieldManual").find_child("ReplayTutorial", true, false).pressed.emit()
	await _frames()
	var replay_ask = scene.get_node_or_null("QuitConfirm")
	check(replay_ask != null and replay_ask.visible and scene.g == g and scene.tutorial == null, "mid-case, Replay tutorial asks before the case is lost")
	if replay_ask != null:
		check(replay_ask.find_children("*", "Label", true, false)[0].text == "Start the tutorial? This case isn't saved.", "it says the case isn't saved")
		replay_ask.hide()   # Stay
		await _frames()
		check(scene.g == g and scene.tutorial == null, "Stay keeps the case")
	scene._replay_tutorial()
	await _frames()
	scene.get_node("QuitConfirm").find_child("Quit", true, false).pressed.emit()
	await _frames()
	check(scene.tutorial != null and scene.g != g, "saying yes starts the tutorial")
	scene.show_main_menu()
	await _frames()
	check(title.visible and scene.tutorial == null, "back at the title")
	scene._replay_tutorial()
	await _frames()
	check(not title.visible and scene.tutorial != null and scene.get_node_or_null("QuitConfirm") == null, "from the title, it closes the title and starts without asking")
	scene._end_tutorial()
	scene._new_case()
	await _frames()
	g = scene.g
	g.log_dir = "user://test_logs"

	# The More menu.
	var mp: PopupMenu = scene.more_popup
	var items: Array = []
	for i in mp.item_count:
		items.append(mp.get_item_text(i))
	check("Settings…" in items and "Save my case log" in items and "Diabologue" in items,
		"More offers Settings, Save my case log and the Diabologue")
	check(not ("Write dev log" in items) and not ("Case Workshop" in items) and not ("Replay tutorial" in items) and not ("Reduced motion" in items),
		"More no longer offers the dev log, the Workshop, the tutorial or reduced motion (Michael, Dec 20)")
	check(mp.get_meta("column_footnote", "") == GameSettings.version_label() and not (GameSettings.version_label() in items) if GameSettings.version_label() != "" else true,
		"the build is a footnote, not an entry")
	check(scene.debug_check.visible == not GameSettings.release_ui(), "so does the Debug toggle")
	check(scene.input.is_visible_in_tree() == not GameSettings.release_ui(), "and the command line")

	# Settings.
	var panel = SettingsPanel.open(scene)
	await _frames()
	var full_cb: CheckBox = panel.find_child("Fullscreen", true, false)
	var res_opt: OptionButton = panel.find_child("Resolution", true, false)
	var scale_opt: OptionButton = panel.find_child("UIScale", true, false)
	check(full_cb != null and res_opt != null and scale_opt != null
		and panel.find_child("MusicVolume", true, false) != null
		and panel.find_child("MuteMusic", true, false) != null and panel.find_child("ReducedMotion", true, false) != null,
		"Settings has fullscreen, resolution, UI scale, music volume, mute and reduced motion")
	check(res_opt.disabled == full_cb.button_pressed, "windowed resolution is disabled while fullscreen is checked")
	check(GameSettings.clamp_window_size(Vector2i.ZERO, Vector2i(1920, 1040)) == Vector2i(1632, 884), "auto resolution sizes to 85% of the usable screen")
	check(GameSettings.clamp_window_size(Vector2i(2560, 1440), Vector2i(1920, 1040)) == Vector2i(1920, 1040), "oversized resolution presets clamp to the usable screen")
	check(is_equal_approx(GameSettings.normalize_ui_scale(0.91), 0.90), "UI scale snaps to supported presets")
	var layout_root: Control = scene.get_children().filter(func(c): return c is VBoxContainer)[0]
	# The layout's floor: the profile column at its shortest (it scrolls below that).
	var pscroll: ScrollContainer = scene.profile.get_parent()
	var min_sz: Vector2 = layout_root.get_combined_minimum_size() + Vector2(16, 16)
	min_sz.y -= pscroll.custom_minimum_size.y - preload("res://ui/main_layout.gd").PROFILE_MIN_HEIGHT
	var all_scales_fit: bool = true
	for entry in GameSettings.UI_SCALES:
		var s: float = float(entry.value)
		if min_sz.x > 1920.0 / s or min_sz.y > 1080.0 / s:
			all_scales_fit = false
	check(all_scales_fit, "every offered UI scale keeps the town layout inside 1920x1080 (min=%.0fx%.0f)" % [min_sz.x, min_sz.y])
	check(GameSettings.UI_SCALES.any(func(e): return is_equal_approx(float(e.value), 1.25)), "125% is offered now the layout gives way (Michael, Dec 11)")
	# The profile scrolls only when the screen is short: full-height at 100% on 1920x1080,
	# shorter (and scrolling) on the 1536x864 a 125% scale leaves.
	var prev_size: Vector2i = root.size
	var prev_csize: Vector2i = root.content_scale_size
	root.content_scale_size = Vector2i.ZERO
	var heights := {}
	for sz in [Vector2i(1920, 1080), Vector2i(1536, 864)]:
		root.size = sz
		for i in 4:
			await process_frame
		heights[sz.y] = pscroll.size.y
	check(pscroll.name == "ProfileScroll" and is_equal_approx(heights[1080], scene.profile.get_combined_minimum_size().y),
		"at 100%% on 1920x1080 the profile shows whole (%.0f of %.0f)" % [heights[1080], scene.profile.get_combined_minimum_size().y])
	check(heights[864] < heights[1080] and heights[864] >= 300.0, "on a 1536x864 logical screen the profile gives way and scrolls (%.0f)" % heights[864])
	root.size = prev_size
	root.content_scale_size = prev_csize
	for i in 2:
		await process_frame
	var test_cfg := "user://test_settings_release.cfg"
	GameSettings._test_settings_path = test_cfg
	var prev_scale: float = root.content_scale_factor
	GameSettings.set_resolution("1280x800")
	GameSettings.set_ui_scale(0.90, root)
	check(GameSettings.resolution_key() == "1280x800" and GameSettings.resolution_size() == Vector2i(1280, 800), "chosen resolution persists in settings")
	check(is_equal_approx(GameSettings.ui_scale(), 0.90) and is_equal_approx(root.content_scale_factor, 0.90), "UI scale persists and applies to the window")
	# A first run on a short screen starts at 125%, until the player picks a scale (Michael, Dec 19).
	check(GameSettings.default_ui_scale(800) == 1.25 and GameSettings.default_ui_scale(720) == 1.25 and GameSettings.default_ui_scale(801) == 1.0 and GameSettings.default_ui_scale(1080) == 1.0,
		"the default UI scale is 125% on a screen 800 px tall or less, else 100%")
	if FileAccess.file_exists(test_cfg):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_cfg))
	GameSettings._test_screen_height = 800
	check(is_equal_approx(GameSettings.ui_scale(), 1.25), "a first run on a 1280x800 screen (the Steam Deck) starts at 125%")
	GameSettings.set_ui_scale(1.0, root)
	check(is_equal_approx(GameSettings.ui_scale(), 1.0), "and a scale the player picks is kept")
	GameSettings._test_screen_height = 0
	root.content_scale_factor = prev_scale
	GameSettings._test_settings_path = ""
	if FileAccess.file_exists(test_cfg):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_cfg))
	check(absf(SettingsPanel.percent_to_db(SettingsPanel.db_to_percent(-10.0)) + 10.0) < 0.01, "the volume slider maps to the music's decibels and back")
	var motion: CheckBox = panel.find_child("ReducedMotion", true, false)
	var was: bool = scene.reduced_motion
	panel.hide()
	scene._set_reduced_motion(not was)
	check(scene.reduced_motion != was and scene.map.reduced_motion != was and scene.headlines.reduced_motion != was,
		"reduced motion reaches the map and the headlines")
	scene._set_reduced_motion(was)
	check(motion != null, "the reduced-motion box is there")

	# End-of-case dev-log OS path is hidden in release logs; manual Save my case log remains.
	var LogTextScript = preload("res://ui/log_text.gd")
	var lt = LogTextScript.new()
	check(lt.for_release("Dev log written: C:/Users/example/case_42.txt, C:/Users/example/case_42.jsonl") == null, "release log hides automatic dev-log OS paths")
	var manual_msg: String = scene.tester_log_message("C:/Users/example", 42)
	check(lt.for_release(manual_msg) == manual_msg, "manual Save my case log message stays visible in release logs")

	# Case notes persist per case (number, town size and script; Michael, Dec 11) and clear when emptied.
	var NotesStore = preload("res://ui/case_notes_store.gd")
	var test_notes_dir := "user://test_notes_release"
	scene.notes_dir = test_notes_dir
	var note_seed: int = g.w.seed_value
	var note_key: String = NotesStore.case_key(g.w)
	scene.notes_edit.text = "Check Bart's night 1 story"
	scene.notes_edit.text_changed.emit()
	check(NotesStore.load_notes(note_key, test_notes_dir) == "Check Bart's night 1 story", "typing case notes saves them for the case")
	scene.seed_box.value = note_seed
	scene._new_case()
	await _frames()
	g = scene.g
	g.log_dir = "user://test_logs"
	check(g.case_notes == "Check Bart's night 1 story" and scene.notes_edit.text == "Check Bart's night 1 story", "starting the same case seed restores saved notes")
	scene.notes_edit.text = ""
	scene.notes_edit.text_changed.emit()
	check(not FileAccess.file_exists(NotesStore.path_for(note_key, test_notes_dir)), "clearing notes removes the saved file")
	# The same number in the other town size is another case, with no notes carried over.
	scene.notes_edit.text = "Notes for the first town"
	scene.notes_edit.text_changed.emit()
	var other_size: int = 1 - scene.size_opt.selected
	scene.size_opt.select(other_size)
	scene.seed_box.value = note_seed
	scene._new_case()
	await _frames()
	g = scene.g
	g.log_dir = "user://test_logs"
	check(NotesStore.case_key(g.w) != note_key and g.case_notes == "" and scene.notes_edit.text == "", "the same number in another town size starts with empty notes (%s)" % NotesStore.case_key(g.w))
	check(NotesStore.load_notes(note_key, test_notes_dir) == "Notes for the first town", "and the first town's notes are still kept")
	NotesStore.save_notes(note_key, "", test_notes_dir)
	# Notes saved under the old name (case number only) move to the first case opened with that
	# number, and only to it (Codex on #924).
	var legacy := FileAccess.open(NotesStore.legacy_path_for(4242, test_notes_dir), FileAccess.WRITE)
	legacy.store_string("Old notes")
	legacy = null
	check(NotesStore.load_notes("case_4242_10_aaaaaaaa", test_notes_dir, 4242) == "Old notes"
		and not FileAccess.file_exists(NotesStore.legacy_path_for(4242, test_notes_dir)), "older notes move to the first case opened with their number")
	check(NotesStore.load_notes("case_4242_7_bbbbbbbb", test_notes_dir, 4242) == "", "and aren't handed to another case with the same number")
	NotesStore.save_notes("case_4242_10_aaaaaaaa", "", test_notes_dir)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_notes_dir))
	scene.notes_dir = NotesStore.NOTES_DIR

	# Quit asks first.
	check(QuitConfirm.message(true) == "Leave Vesper's Cross? This case isn't saved." and QuitConfirm.message(false) == "Quit No Saints at Sundown?", "the quit question, mid-case and from the title")
	scene._request_quit()
	await _frames()
	var q = scene.get_node_or_null("QuitConfirm")
	check(q != null and q.visible, "Exit Game asks before quitting")
	scene._request_quit()
	check(scene.find_children("QuitConfirm", "", false, false).size() == 1, "asking twice opens one question")
	if q != null:
		q.hide()
	await _frames()

	# A Seer's pair needs no typing: after the first person, the picker offers a second.
	var people: Array = g.w.living()
	var was_talking = g.talk_with
	g.talk_with = people[0]
	preload("res://ui/main_pickers.gd").seer_second(scene, null, "check", people[1])
	await _frames()
	var labels: Array = scene.popup.find_children("*", "Button", true, false).map(func(b): return b.text)
	check(("Just %s" % people[1].name) in labels and ("%s and %s" % [people[1].name, people[2].name]) in labels,
		"the Seer's picker offers one person or a pair")
	scene.popup.hide()
	g.talk_with = was_talking

	# Esc on the title screen leaves the (hidden-behind) command line alone (Codex on #624).
	title.open()
	scene.input.release_focus()
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	scene._input(esc)
	check(not scene.input.has_focus(), "Esc on the title screen doesn't focus the command line")
	title.hide()

	# The version, with the commit when there is one (Michael, Nov 29).
	var vl: String = GameSettings.version_label()
	var sha: String = preload("res://sim/build_info.gd").short_commit()
	check(vl.begins_with("Playtest build 0.1") and (sha == "" or vl.ends_with("(%s)" % sha)), "the version label names the build (%s)" % vl)
	check(title.version_label.text == vl and mp.get_meta("column_footnote", "") == vl, "on the title screen, and as More's footnote (Michael, Dec 20)")

	# Plaque menus size each entry to its text (Michael, Nov 29: "7 townsfolk (5 gifts" was cut).
	var cm = preload("res://ui/column_menus.gd")
	var sz: PopupMenu = scene.new_case_screen.size_opt.get_popup()
	var longest: String = ""
	for i in sz.item_count:
		if sz.get_item_text(i).length() > longest.length():
			longest = sz.get_item_text(i)
	check(cm._text_width(sz, longest) + 40.0 <= cm.MAX_ENTRY_WIDTH, "the town-size options fit under the cap, so none is clipped (%s)" % longest)

	# Tab stays on the title screen's own buttons (Codex on #624).
	title.open()
	await _frames()
	var last: Button = title.buttons.get_child(title.buttons.get_child_count() - 1)
	var first_b: Button = title.buttons.get_child(0)
	check(last.get_node(last.focus_next) == first_b and first_b.get_node(first_b.focus_previous) == last, "Tab past Quit wraps to New case, and back")
	title.hide()

	# The case log names its commit, not just "0.1" (Coroner, playtest 94541).
	var BI = preload("res://sim/build_info.gd")
	var start_e: Dictionary = {}
	for e in g.w.dlog.entries:
		if str(e.get("type", "")) == "case_start":
			start_e = e.get("data", {})
			break
	check(str(start_e.get("build", "")) == (BI.commit() if BI.commit() != "" else BI.version()) and str(start_e.get("version", "")) == BI.version(),
		"case_start logs the commit as its build, and the version beside it (%s, %s)" % [start_e.get("build", ""), start_e.get("version", "")])

	# The tester's log.
	scene._save_tester_log()
	var base: String = "user://test_logs/case_%d" % g.w.seed_value
	check(FileAccess.file_exists(base + ".txt") and FileAccess.file_exists(base + ".jsonl"), "Save my case log writes both files")
	check(scene.out.get_parsed_text().contains("Your case log is saved in"), "and says where")
	print("Playtest release: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
