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
	for guide in GuideDefs.GUIDES:
		var gid: String = "guide:" + guide.id
		var gentry := pages.page(gid)
		if gentry.is_empty():
			guide_missing.append(gid)
			continue
		for match_result in pages.link_matches(pages.read_prose(gid, true)):
			var target: String = match_result.get_string(2)
			if pages.page(target).is_empty():
				broken.append([gid, target])
	for role_id in C.ROLES:
		var entry := pages.page("role:" + role_id)
		var role = C.role_def(role_id)
		var team := "Townsfolk" if role.align == "good" else ("Minion" if role.minion else "Demon")
		if entry.get("title") != role.display_name or entry.get("description") != preload("res://sim/script_def.gd").rules_text(role_id) or entry.get("team") != team:
			drift.append(role_id)
	_check(missing.is_empty(), "Every public rules term has a page: %s" % [missing])
	_check(drift.is_empty(), "Every role page uses its definition's title, team and description: %s" % [drift])
	_check(broken.is_empty(), "Every prose link resolves: %s" % [broken])
	_check(guide_missing.is_empty(), "Every guide has a page: %s" % [guide_missing])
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
		if not id.begins_with("guide:") and not Manual.CATEGORY_NAMES.has(pages.page(id).get("category", "")):
			unlabelled.append(id)
	_check(unlabelled.is_empty(), "Every listed term page has a labelled category: %s" % [unlabelled])
	for retired in ["lovers", "sleepwalker"]:
		var id: String = "secret:" + retired
		_check(id not in pages.ids() and pages.page(id).is_empty()
			and pages.search(C.SECRET_MODS[retired].name).is_empty(), "Retired burden is excluded: " + retired)
	_check(pages.search("tRaC").any(func(entry): return entry.id == TRACE) and pages.search("tRaC").front().id == TRACE, "Title prefixes rank first, regardless of case")
	_check(pages.search("nightwatch").any(func(entry): return entry.id == "role:nightwatch"), "Registered aliases are searchable")
	_check(pages.search("usual haun").any(func(entry): return entry.id == TRACE), "Prose is searchable by word prefix")
	_check(Pages.shown("DRAFT\nWords.", false) == "" and Pages.shown("DRAFT\nWords.", true) == "DRAFT\nWords." and Pages.shown("Words.", false) == "Words.", "Draft prose stays hidden in release mode, and shows for review")
	_check(Pages.new().page(TRACE).prose.begins_with("# Searching places"), "Trace's own words are in a release (approved by Michael, Dec 28)")
	var usual: String = pages.page(TextTerms.MISTAKEN_ID).description
	TextTerms.set_honest_causes([])
	_check(pages.page(TextTerms.MISTAKEN_ID).description == terms.lookup(TextTerms.MISTAKEN_ID).tooltip
		and pages.page(TextTerms.MISTAKEN_ID).description != usual,
		"Mistaken uses the live case tooltip")
	TextTerms.set_honest_causes(null)

	var probe := Manual.new()
	probe._pages = pages
	root.add_child(probe)
	probe._article.clear()
	probe._append_links("**[Delusional](secret:delusional).** The holder does not know.")
	var rendered: String = probe._article.get_parsed_text()
	_check("Delusional." in rendered and "**" not in rendered,
		"Emphasis wrapped around a link renders bold, not literal markers: %s" % [rendered])
	probe.queue_free()
	_check("town notices" not in pages.read_prose("guide:guessing_the_demon", true),
		"Guessing the Demon never claims a private Demon guess is seen by the town")

	# The contents: every listed page appears exactly once, and sections have thumbnails.
	var counts := {}
	var count_nodes := func(node, recurse):
		counts[node.id] = counts.get(node.id, 0) + 1
		for child in node.children:
			recurse.call(child, recurse)
	for section in pages.toc():
		count_nodes.call(section, count_nodes)
		_check(not section.landing or ResourceLoader.exists(section.thumb), "Landing section has a thumbnail: " + section.id)
	var unlisted: Array = []
	for id in pages.ids():
		if counts.get(id, 0) != 1:
			unlisted.append([id, counts.get(id, 0)])
	var unknown: Array = []
	for id in counts:
		if pages.page(id).is_empty() or id not in pages.ids():
			unknown.append(id)
	_check(unlisted.is_empty(), "Every listed page sits once in the contents: %s" % [unlisted])
	_check(unknown.is_empty(), "The contents names only real pages: %s" % [unknown])
	var trail: Array = pages.trail("guide:voting")
	_check(trail.size() == 2 and trail[0].id == "guide:game_flow" and trail[1].id == "guide:meeting_phase",
		"A page knows the sections above it")
	_check(pages.trail("role:seer").back().id == "guide:gifted" and pages.trail("role:poisoner").back().id == "guide:minions"
		and pages.trail("role:daykiller").back().id == "guide:demons" and pages.trail("secret:marked").back().id == "guide:burdens",
		"Role and Burden pages file themselves under the right section")
	var images := RegEx.create_from_string("[{][{]image:([^}]*)[}][}]")
	var missing_images: Array = []
	var image_count := 0
	for guide in GuideDefs.GUIDES:
		for found in images.search_all(pages.read_prose("guide:" + guide.id, true)):
			image_count += 1
			if not ResourceLoader.exists(found.get_string(1)):
				missing_images.append([guide.id, found.get_string(1)])
	_check(image_count > 0 and missing_images.is_empty(), "Every article image exists: %s" % [missing_images])
	for fragment in ["<List of", "%%", "⟦"]:
		var stray: Array = []
		for guide in GuideDefs.GUIDES:
			if fragment in pages.read_prose("guide:" + guide.id, true):
				stray.append(guide.id)
		_check(stray.is_empty(), "No drafting marks left in the articles (%s): %s" % [fragment, stray])

	root.size = Vector2i(1280, 800)
	var scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	root.add_child(scene)
	await process_frame
	scene._show_help()
	var manual = scene.get_node_or_null("FieldManual")
	_check(manual != null and manual.visible and manual.current_id == "" and manual._landing.visible and not manual._article.visible,
		"Help opens the Diabologue's landing page")
	var card_ids: Array = manual._landing_cards.map(func(card): return card.get_meta("page_id"))
	_check(card_ids.size() == 7 and "guide:concepts" in card_ids and "guide:scoring_progression" not in card_ids,
		"The landing page shows the main sections: %s" % [card_ids])
	await process_frame
	_check_window_size(scene, manual, "1280 × 800")
	var topics: Tree = manual._topics
	var ink := preload("res://ui/theme.gd").color("ink")
	_check(topics.get_theme_color("font_selected_color") == ink
		and topics.get_theme_color("font_hovered_selected_color") == ink,
		"Selected and hovered selections use dark ink")
	var top: Array = topics.get_root().get_children()
	_check(top.size() == pages.toc().size() and top.all(func(item): return item.collapsed),
		"The contents opens with its sections folded")
	manual._landing_cards[1].pressed.emit()
	_check(manual.current_id == "guide:game_flow" and manual._article.visible and not manual._landing.visible,
		"A landing card opens its section")
	_check("In this section" in manual._article.get_parsed_text() and "Voting" not in manual._article.get_parsed_text(),
		"A section page lists its direct children")
	_check(manual.show_page("guide:voting") and "Game Flow" in manual._article.get_parsed_text(), "An article shows its breadcrumb")
	var row: TreeItem = topics.get_selected()
	_check(row != null and row.get_metadata(0) == "guide:voting" and not row.get_parent().collapsed and not row.get_parent().get_parent().collapsed,
		"The contents opens down to the current page and selects it")
	var map_row: TreeItem = manual._find_topic(topics.get_root(), "guide:the_map")
	map_row.select(0)
	_check(manual.current_id == "guide:the_map", "Choosing a row in the contents opens its page")
	manual._article.meta_clicked.emit("home")
	_check(manual.current_id == "" and manual._landing.visible, "The breadcrumb leads home")

	_check(scene.open_field_manual(TRACE) and manual.current_id == TRACE, "The tutorial can open Trace by ID")
	_check(not scene.open_field_manual("mechanic:missing") and manual.current_id == TRACE, "An unknown ID leaves the current page open")
	manual._article.meta_clicked.emit("mechanic:circumstantial")
	_check(manual.current_id == "mechanic:circumstantial", "Article links open the target in the same window")
	manual._go_back()
	_check(manual.current_id == TRACE, "Back returns to Trace")
	manual._search.text_changed.emit("seEr")
	_check(manual._topics.get_root().get_first_child().get_metadata(0) == SEER, "Search updates the topic list")
	manual._search.text_changed.emit("")
	_check(manual._topics.get_root().get_child_count() == pages.toc().size(), "Clearing the search restores the contents")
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