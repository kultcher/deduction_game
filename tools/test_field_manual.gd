extends SceneTree

const C = preload("res://sim/content.gd")
const Pages = preload("res://ui/wiki/wiki_pages.gd")
const TextTerms = preload("res://ui/text_terms.gd")
const Manual = preload("res://ui/wiki/field_manual.gd")
const GuideDefs = preload("res://ui/wiki/guide_defs.gd")
const TRACE = "mechanic:trace"
const SEER = "role:seer"

var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var pages := Pages.new(["seer"], true)
	var terms := TextTerms.new()
	var missing: Array = []
	var drift: Array = []
	var broken: Array = []
	var public_ids := terms.ids(["role", "mechanic"])
	for burden_id in C.SECRET_MOD_LIST:
		public_ids.append("secret:" + burden_id)
	for id in public_ids:
		if pages.page(id).is_empty():
			missing.append(id)
		for match_result in pages.link_matches(pages.read_prose(id, true)):
			var target: String = match_result.get_string(2)
			if pages.page(target).is_empty():
				broken.append([id, target])
	var guide_missing: Array = []
	var guide_bad_category: Array = []
	for guide in GuideDefs.GUIDES:
		var gid: String = "guide:" + guide.id
		var gentry := pages.page(gid)
		if gentry.is_empty():
			guide_missing.append(gid)
			continue
		if not Manual.CATEGORY_NAMES.has(gentry.category):
			guide_bad_category.append(gid)
		for match_result in pages.link_matches(pages.read_prose(gid, true)):
			var target: String = match_result.get_string(2)
			if pages.page(target).is_empty():
				broken.append([gid, target])
	for role_id in C.ROLES:
		var entry := pages.page("role:" + role_id)
		var role = C.role_def(role_id)
		var team := "Townsfolk" if role.align == "good" else ("Minion" if role.minion else "Demon")
		if entry.get("title") != role.display_name or entry.get("description") != role.desc or entry.get("team") != team:
			drift.append(role_id)
	_check(missing.is_empty(), "Every public rules term has a page: %s" % [missing])
	_check(drift.is_empty(), "Every role page uses its definition's title, team and description: %s" % [drift])
	_check(broken.is_empty(), "Every prose link resolves: %s" % [broken])
	_check(guide_missing.is_empty(), "Every guide has a page: %s" % [guide_missing])
	_check(guide_bad_category.is_empty(), "Every guide category has a display name: %s" % [guide_bad_category])
	_check(pages.page(SEER).on_script and not pages.page("role:poisoner").on_script, "The role marker follows the public script list")
	_check(pages.page("person:agnes").is_empty(), "People have no manual page")
	var titles := {}
	var repeated: Array = []
	for id in pages.ids():
		var t: String = pages.page(id).title
		if titles.has(t):
			repeated.append(t)
		titles[t] = true
	_check(repeated.is_empty() and pages.page("mechanic:omen").title == "Ill-Omened", "No topic is listed twice; the omen marker's term still resolves (%s)" % [repeated])
	var unlabelled: Array = []
	for id in pages.ids():
		if not Manual.CATEGORY_NAMES.has(pages.page(id).get("category", "")):
			unlabelled.append(id)
	_check(unlabelled.is_empty(), "Every listed page has a labelled category: %s" % [unlabelled])
	for retired in ["lovers", "sleepwalker"]:
		var id: String = "secret:" + retired
		_check(id not in pages.ids() and pages.page(id).is_empty()
			and pages.search(C.SECRET_MODS[retired].name).is_empty(), "Retired burden is excluded: " + retired)
	_check(pages.search("tRaC").any(func(entry): return entry.id == TRACE) and pages.search("tRaC").front().id == TRACE, "Title prefixes rank first, regardless of case")
	_check(pages.search("nightwatch").any(func(entry): return entry.id == "role:nightwatch"), "Registered aliases are searchable")
	_check(pages.search("usual haun").any(func(entry): return entry.id == TRACE), "Prose is searchable by word prefix")
	_check(Pages.new().page(TRACE).prose.is_empty(), "Draft prose stays hidden in release mode")
	_check(pages.page(TRACE).prose.begins_with("DRAFT"), "The Trace draft is available for review")
	var usual: String = pages.page(TextTerms.MISTAKEN_ID).description
	TextTerms.set_honest_causes([])
	_check(pages.page(TextTerms.MISTAKEN_ID).description == terms.lookup(TextTerms.MISTAKEN_ID).tooltip
		and pages.page(TextTerms.MISTAKEN_ID).description != usual,
		"Mistaken uses the live case tooltip")
	TextTerms.set_honest_causes(null)

	var probe := Manual.new()
	probe._pages = pages
	probe._overview = ""
	root.add_child(probe)
	probe._article.clear()
	probe._append_links("**[Delusional](secret:delusional).** The holder does not know.")
	var rendered: String = probe._article.get_parsed_text()
	_check("Delusional." in rendered and "**" not in rendered,
		"Emphasis wrapped around a link renders bold, not literal markers: %s" % [rendered])
	probe.queue_free()
	_check("town notices" not in pages.read_prose("guide:player_abilities", true),
		"Player abilities never claims a private Demon guess is seen by the town")

	root.size = Vector2i(1280, 800)
	var scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	root.add_child(scene)
	await process_frame
	scene._show_help()
	var manual = scene.get_node_or_null("FieldManual")
	_check(manual != null and manual.visible and manual.current_id == "" and "How to play" in manual._article.get_parsed_text(),
		"Help opens the Field Manual overview")
	await process_frame
	_check_window_size(scene, manual, "1280 × 800")
	var topic_list: ItemList = manual._topics
	var topic_panel := topic_list.get_theme_stylebox("panel")
	var topic_font := topic_list.get_theme_font("font")
	var topic_font_size := topic_list.get_theme_font_size("font_size")
	var available_width := topic_list.size.x - topic_panel.get_minimum_size().x - topic_list.get_v_scroll_bar().size.x
	var clipped: Array[String] = []
	for i in range(topic_list.item_count):
		var title := topic_list.get_item_text(i)
		if topic_font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, topic_font_size).x > available_width:
			clipped.append(title)
	_check(clipped.is_empty(), "Topic titles fit inside the sidebar: %s" % [clipped])
	var ink := preload("res://ui/theme.gd").color("ink")
	_check(topic_list.get_theme_color("font_selected_color") == ink
		and topic_list.get_theme_color("font_hovered_selected_color") == ink,
		"Selected and hovered selections use dark ink")

	_check(scene.open_field_manual(TRACE) and manual.current_id == TRACE, "The tutorial can open Trace by ID")
	_check(not scene.open_field_manual("mechanic:missing") and manual.current_id == TRACE, "An unknown ID leaves the current page open")
	manual._article.meta_clicked.emit("mechanic:circumstantial")
	_check(manual.current_id == "mechanic:circumstantial", "Article links open the target in the same window")
	manual._go_back()
	_check(manual.current_id == TRACE, "Back returns to Trace")
	# The gifts of the dead read a Marked soul as an evil role 30% of the time (Michael, Dec 6).
	var pct: String = "%d%% of the time" % roundi(preload("res://sim/tuning.gd").Setup.GRAVEDIGGER_MARKED_EVIL_CHANCE * 100.0)
	var said: Array = []
	for page in ["role:gravedigger", "role:executor", "secret:marked"]:
		if manual.show_page(page) and pct in manual._article.get_parsed_text():
			said.append(page)
	_check(said.size() == 3, "the Gravedigger, Executor and Marked pages give the Marked chance (%s)" % ", ".join(PackedStringArray(said)))
	_check(manual.show_page(SEER) and not (pct in manual._article.get_parsed_text()), "other gifts don't")
	manual.show_page(TRACE)
	manual._search.text_changed.emit("seEr")
	_check(manual._topics.get_item_metadata(0) == SEER, "Search updates the topic list")
	manual.close_requested.emit()
	await process_frame
	_check(scene.get_node_or_null("FieldManual") == null, "Closing returns to the game")
	root.size = Vector2i(1920, 1080)
	await process_frame
	scene._show_help()
	manual = scene.get_node_or_null("FieldManual")
	await process_frame
	_check_window_size(scene, manual, "1920 × 1080")
	manual.queue_free()
	for i in range(4):
		await process_frame
	scene.free()
	quit(1 if failures else 0)

func _check_window_size(scene: Control, manual: Window, resolution: String) -> void:
	var viewport := scene.get_viewport_rect().size
	var fraction := Vector2(manual.size) / viewport
	_check(fraction.x >= 0.9 and fraction.y >= 0.9 and fraction.x < 1.0 and fraction.y < 1.0,
		"Manual fills its parent at %s (%s of %s)" % [resolution, manual.size, viewport])

func _check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1