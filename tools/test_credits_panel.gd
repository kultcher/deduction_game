## The credits and licences (release readiness, Dec 19): the panel opens from the title screen
## and from More, and carries every licence the build must ship, in full.
extends SceneTree

const CreditsPanel = preload("res://ui/credits_panel.gd")
const TitleScreen = preload("res://ui/title_screen.gd")

var fails := 0

func check(ok: bool, what: String) -> void:
	if ok:
		print("PASS: ", what)
	else:
		fails += 1
		print("FAIL: ", what)

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var host := Control.new()
	host.size = Vector2(1920, 1080)
	root.add_child(host)
	var popup = CreditsPanel.open(host)
	await process_frame
	check(popup != null and popup.name == "Credits", "the credits open")
	for lic in CreditsPanel.LICENCES:
		check(CreditsPanel.licence_text(lic[1]).length() > 200, "%s: the licence is there in full" % lic[0])
	check("MIT" in Engine.get_license_text() or "Permission is hereby granted" in Engine.get_license_text(), "Godot's licence is its MIT notice")
	check("FreeType" in CreditsPanel.godot_parts_text(), "the engine's components are credited (FreeType among them)")
	# Michael, Dec 20: credited by name; the lines he still owes are marked, not invented.
	var all_lines: String = "\n".join(PackedStringArray(CreditsPanel.LINES.map(func(l): return str(l[1]))))
	check("A game by Michael Smith" in all_lines, "Michael is credited by name")
	check(not "DRAFT" in all_lines, "no draft lines are left")
	for owed in ["art sources", "music sources", "AI tools", "inspiration line"]:
		check(CreditsPanel.LINES.any(func(l): return str(l[1]).begins_with(CreditsPanel.PLACEHOLDER) and owed in str(l[1])), "the %s still owed are marked as a placeholder" % owed)
	# Every CC-BY sound in the build is credited.
	for who in ["pfranzen", "freekit", "juskiddink", "Metris"]:
		check(who in all_lines, "%s's CC-BY sound is credited" % who)
	var body: Node = popup.find_child("Body", true, false)
	check(body != null and body.find_child("Licence_GodotEngine", true, false) != null, "the licences are shown, not only read")
	# Every font licence shown ships: the export filter carries fonts/*.txt.
	var presets := FileAccess.get_file_as_string("res://export_presets.cfg")
	check(presets.count('include_filter="fonts/*.txt') >= 1, "the export includes the font licence files")
	for lic in CreditsPanel.LICENCES:
		if str(lic[1]).begins_with("res://"):
			check(str(lic[1]).begins_with("res://fonts/") and str(lic[1]).ends_with(".txt"), "%s's licence file is one the export carries" % lic[0])
	popup.hide()
	# The title screen offers it.
	var title = TitleScreen.new()
	root.add_child(title)
	var asked := [false]
	title.credits_requested.connect(func(): asked[0] = true)
	var btn: Button = title.find_child("Credits", true, false)
	check(btn != null, "the title screen has a Credits button")
	if btn != null:
		btn.pressed.emit()
	check(asked[0], "and it asks for the credits")
	title.queue_free()
	# More ▸ Credits.
	var main = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var mp: PopupMenu = main.more_popup
	check(mp.get_item_index(main.MoreItem.CREDITS) >= 0, "More has a Credits entry")
	main._on_more(main.MoreItem.CREDITS)
	await process_frame
	check(main.get_node_or_null("Credits") != null, "and it opens the credits")
	print("%d failures" % fails)
	quit(1 if fails > 0 else 0)
