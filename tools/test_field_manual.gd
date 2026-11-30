extends SceneTree

const C = preload("res://sim/content.gd")
const Pages = preload("res://ui/wiki/wiki_pages.gd")
const TextTerms = preload("res://ui/text_terms.gd")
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
	for id in terms.ids(["role", "secret", "mechanic"]):
		if pages.page(id).is_empty():
			missing.append(id)
		for match_result in pages.link_matches(pages.read_prose(id, true)):
			var target: String = match_result.get_string(2)
			if pages.page(target).is_empty():
				broken.append([id, target])
	for role_id in C.ROLES:
		var entry := pages.page("role:" + role_id)
		var role = C.role_def(role_id)
		var team := "Townsfolk" if role.align == "good" else ("Minion" if role.minion else "Demon")
		if entry.get("title") != role.display_name or entry.get("description") != role.desc or entry.get("team") != team:
			drift.append(role_id)
	_check(missing.is_empty(), "Every public rules term has a page: %s" % [missing])
	_check(drift.is_empty(), "Every role page uses its definition's title, team and description: %s" % [drift])
	_check(broken.is_empty(), "Every prose link resolves: %s" % [broken])
	_check(pages.page(SEER).on_script and not pages.page("role:poisoner").on_script, "The role marker follows the public script list")
	_check(pages.page("person:agnes").is_empty(), "People have no manual page")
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

	root.size = Vector2i(1280, 800)
	var scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	root.add_child(scene)
	await process_frame
	scene._show_help()
	var manual = scene.get_node_or_null("FieldManual")
	_check(manual != null and manual.visible and manual.current_id == "" and "How to play" in manual._article.get_parsed_text(),
		"Help opens the Field Manual overview")
	_check(scene.open_field_manual(TRACE) and manual.current_id == TRACE, "The tutorial can open Trace by ID")
	_check(not scene.open_field_manual("mechanic:missing") and manual.current_id == TRACE, "An unknown ID leaves the current page open")
	manual._article.meta_clicked.emit("mechanic:circumstantial")
	_check(manual.current_id == "mechanic:circumstantial", "Article links open the target in the same window")
	manual._go_back()
	_check(manual.current_id == TRACE, "Back returns to Trace")
	manual._search.text_changed.emit("seEr")
	_check(manual._topics.get_item_metadata(0) == SEER, "Search updates the topic list")
	manual.close_requested.emit()
	await process_frame
	_check(scene.get_node_or_null("FieldManual") == null, "Closing returns to the game")
	for i in range(4):
		await process_frame
	scene.free()
	quit(1 if failures else 0)

func _check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1