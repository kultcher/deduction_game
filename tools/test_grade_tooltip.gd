## The Workshop's grade tooltip (Michael, Dec 27; playtest 54667): the grade in words, the cards that pull it hardest each
## way, and one of each warning. Which cards those are is test_case_pulls'. On playtest 84166's Day 4 board.
##   godot --headless --path . --script res://tools/test_grade_tooltip.gd
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Editor = preload("res://ui/live_case_workshop.gd")
const Fields = preload("res://ui/live_workshop_fields.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Tip = preload("res://ui/workshop_grade_tip.gd")
const CaseNews = preload("res://game/case_news.gd")
var checks := 0
var fails := 0
var ed

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	_words()
	await _editor()
	await _revising()
	await _believed()
	print("Grade tooltip: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _said(badge: Dictionary, elsewhere: String = "") -> Array:
	return Tip.lines(badge, "The grade.", func(id): return id.capitalize(), elsewhere)

func _words() -> void:
	var a := {"n": 105, "text": "A pin."}
	var b := {"n": 75, "text": "A reading."}
	check(_said({"category": "weak"}) == ["The grade."], "with nothing more to say, it's the grade alone")
	check(_said({"category": "weak", "pulls": {"for": [a], "against": [b]}}) == ["The grade.", "", Tip.FOR, "#105  A pin.", "", Tip.AGAINST, "#75  A reading."], "the card that pulls hardest each way")
	check(_said({"category": "weak", "pulls": {"for": [], "against": [b]}}) == ["The grade.", "", Tip.AGAINST, "#75  A reading."], "a side with nothing that matters is left out")
	check(_said({"category": "weak", "pulls": {"for": [a, {"n": 0, "text": "A profile."}], "against": []}}) == ["The grade.", "", Tip.FOR, "#105  A pin.", "A profile.", Tip.TOGETHER], "two that only count together, one with no number")
	var gone := {"category": "strong", "reason": "It rests on one card.", "raises_text": "If presented, this mostly raises suspicion of Isobel.", "change": "x", "town_note": "Mostly heard."}
	check(_said(gone, "Elsewhere.") == ["The grade.", "", "Elsewhere.", "Mostly heard."], "the lines worked out another way are gone, and the warnings come last")
	check(_said({"category": "contradicts", "against": "x", "raises_text": "These cards make Xan look more suspicious, not less."}).size() == 3, "a defence that backfires still says so")
	var clash: Array = _said({"category": "contradicts", "headline": "These cards can't all be true together; something here is false.", "reason": "These cards can't all be true together; something here is false."})
	check(clash.size() == 2 and "outlined in red" in clash[0], "cards that clash say so once")
	var called := func(who: Array): return Tip.lines({"category": "weak", "if_believed": {"category": "strong", "tellers": who}}, "The grade.", func(id): return id.capitalize(), "", "Strong")
	check(called.call(["isobel"]) == ["The grade.", "If the town believes Isobel lied: Strong"], "a case that calls someone a liar says how it would stand if the town believed it")
	check(called.call(["isobel", "jory"])[1] == "If the town believes Isobel and Jory lied: Strong" and called.call(["isobel", "jory", "xan"])[1] == "If the town believes Isobel, Jory and Xan lied: Strong", "or more than one")
	check(_said({"category": "empty", "reason": "Link cards."}) == ["The grade.", "Link cards."], "an empty case says what to do")
	var l: RichTextLabel = Tip.build("The [grade].\n\n%s\n#105  A pin." % Tip.FOR)
	check(l.get_parsed_text() == "The [grade].\n\n%s\n#105  A pin." % Tip.FOR, "coloured, it reads the same")
	l.free()

func _editor() -> void:
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day4.town")).g
	ed = Editor.new()
	ed.g = g
	root.add_child(ed)
	for i in 3:
		await process_frame
	ed.juror_timer.wait_time = 1000.0
	var cards: Array = Live.view(g).cards
	var ids: Array = []
	for pick in [func(c): return c.source == "kiran" and c.role == "archivist" and c.kind == "report", func(c): return c.source == "jory" and c.role == "nightwatch" and c.kind == "report"]:
		var card: Dictionary = cards.filter(pick)[0]
		ed.add_evidence(int(g.board.filter(func(b): return Live.card_is(b, card.id))[0].n), false)
		ids.append("e:" + card.id)
	Fields.prefill_premise(ed, "agnes", "evil")
	for id in ids:
		ed.board.connect_cards(id, ed.case_root)
	ed._session_changed()
	ed._last_touch = Time.get_ticks_msec() + 100000   # the player's hands are moving
	ed._run_test_juror()
	await process_frame
	await process_frame
	var before: String = _tip()
	check(before.begins_with("To an average townsperson, this case ") and not Tip.FOR in before and ed._pulls.size() == 1, "the grade comes first: %s" % before)
	# The tooltip up while the cards are worked out: it takes them in.
	var at: Vector2 = ed.canvas.tips.filter(func(t): return t.has("case"))[0].rect.get_center()
	var shown = ed.canvas._make_custom_tooltip(ed.canvas._get_tooltip(at))
	check(shown is RichTextLabel and shown.get_parsed_text() == before, "it opens as it is")
	for i in 5:
		await process_frame
	check(not ed._pulls.values()[0].news.has("run"), "nothing's worked out while the player's hands are moving")
	# Nor while a command may be running the solver on another thread (Bailiff on #1562).
	ed._last_touch = -100000
	ed.busy = func(): return true
	for i in 5:
		await process_frame
	check(not ed._pulls.values()[0].news.has("run"), "nor while a command is running")
	ed.busy = Callable()
	g.workshop_presenting = true
	for i in 5:
		await process_frame
	check(not ed._pulls.values()[0].news.has("run"), "nor while a case is being put")
	g.workshop_presenting = false
	await process_frame
	await process_frame
	check(ed._pulls.is_empty() or ed._pulls.values()[0].news.has("run"), "it goes on once that's over")
	check(not "old news" in _chip(), "how much is old news isn't worked out yet (%s)" % _chip())
	while not ed._pulls.is_empty():
		ed.step_pulls()
	await process_frame
	await process_frame
	check(Tip.FOR in _tip() and "#" in _tip() and "Kiran" in _tip(), "then the cards: %s" % _tip().replace("\n", " | "))
	check(shown.get_parsed_text() == _tip(), "in the tooltip already up too")
	# How much of it is old news (Michael, Dec 28), on the badge and explained in the tooltip.
	var id: String = ed.canvas.badges.keys()[0]
	var old: int = ed.canvas.badges[id].old_news
	check(old == CaseNews.percent(g, Live.revising(g, ed.board.compile(id), 0)) and old > 0, "the badge has the figure (%d%%)" % old)
	check(_chip().ends_with(" · " + CaseNews.SHOWN % old) and CaseNews.TIP in _tip(), "and says so: \"%s\"" % _chip())
	ed.canvas.badges[id]["old_news"] = 0
	ed.canvas.queue_redraw()
	await process_frame
	await process_frame
	check(not "old news" in _chip() and not CaseNews.TIP in _tip(), "all new, and it says nothing of it (\"%s\")" % _chip())
	shown.free()
	# A change drops what's half worked out.
	ed._run_test_juror()
	ed._last_touch = 0
	ed.board.version += 1
	await process_frame
	check(ed._pulls.is_empty(), "the case changed: the old work is dropped")
	ed.queue_free()
	await process_frame

## An edit of a case the town has heard: the cards are worked out from the same case as the grade (Quill, #1560). Case #76 of
## playtest 84166, without its card #22.
func _revising() -> void:
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day3.town")).g
	ed = Editor.new()
	ed.g = g
	root.add_child(ed)
	for i in 3:
		await process_frame
	ed.juror_timer.wait_time = 1000.0
	ed._last_touch = Time.get_ticks_msec() + 100000
	ed.tabs.open_filed(76)
	var out: Array = ed.board.nodes.keys().filter(func(id): return id.begins_with("e:") and Live.card_is(g.board[21], id.trim_prefix("e:")))
	check(out.size() == 1, "the heard case is open, with the card in it")
	ed.remove_node(out[0])
	ed._run_test_juror()
	var id: String = ed._pulls.keys()[0] if not ed._pulls.is_empty() else ""
	check(id != "", "the edited case has a grade, and its cards are to be worked out")
	if id != "":
		while ed._pulls.has(id) and not ed._pulls[id].has("full"):
			ed.step_pulls()
		var grade: float = ed.canvas.badges[id].lr
		var from: float = exp(ed._pulls[id].full)
		check(absf(from - grade) < 0.001, "from the same case as the grade (x%.2f, x%.2f)" % [from, grade])
	if id != "":
		await _slips(id)
	ed.queue_free()
	await process_frame

## Playtest 54667's case #174 with Isobel's reading (#75) called a lie, the case Michael asked about.
func _believed() -> void:
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_54667_day5.town")).g
	ed = Editor.new()
	ed.g = g
	root.add_child(ed)
	for i in 3:
		await process_frame
	ed.juror_timer.wait_time = 1000.0
	ed._last_touch = Time.get_ticks_msec() + 100000
	ed.tabs.open_filed(174)
	ed._run_test_juror()
	await process_frame
	await process_frame
	check(not "If the town believes" in _tip(), "with nobody called a liar, there's one grade")
	var reading: String = ed.board.nodes.keys().filter(func(id): return id.begins_with("e:") and Live.card_is(g.board[74], id.trim_prefix("e:")))[0]
	check(ed.board.add_modifier(reading, "lying") == "", "her reading is called a lie")
	ed._session_changed()
	ed._run_test_juror()
	await process_frame
	await process_frame
	var said: PackedStringArray = _tip().split("\n")
	# Damning, where it was Strong, since the town knows the Demon must be alive (Michael, Dec 29; as in test_lie_word).
	check(said.size() > 1 and said[1] == "If the town believes Isobel lied: Damning", "then there are two: %s" % " | ".join(said))
	var id: String = ed.board.nodes.keys().filter(func(n): return ed.canvas.badges.get(n, {}).has("if_believed"))[0]
	check(ed.canvas.believed_word(id, {"if_believed": {"category": "damning", "lr": 50.0}}) == "Damning", "the top grade is the chip's word for it")
	ed.queue_free()
	await process_frame

func _chip() -> String:
	return str(ed.canvas.tips.filter(func(x): return x.has("case"))[0].chip)

## The badge never covers the case's number or leaves its card: what doesn't fit goes on a slip above (Herald, Dec 28).
func _slips(id: String) -> void:
	var said: Dictionary = ed.canvas.badges[id].duplicate(true)
	for b in [["strong", 82, false, "Strong · 82% old news", ""], ["contradicts", 82, false, "Argues against", "82% old news"], ["contradicts", 100, true, "Argues against", "points elsewhere · 100% old news"]]:
		ed.canvas.badges[id] = {"ready": true, "category": b[0], "lr": 1.0, "old_news": b[1], "points_elsewhere": b[2]}
		ed.canvas.queue_redraw()
		await process_frame
		await process_frame
		var chips: Array = ed.canvas.tips.filter(func(t): return t.get("case", "") == id)
		var card: Rect2 = ed.canvas.hit[id]
		check(chips[0].chip == b[3] and (chips[1].slip if chips.size() > 1 else "") == b[4], "%s%s" % [b[3], ", and above it: " + b[4] if b[4] != "" else ", all in one"])
		check(chips.all(func(t): return t.rect.position.x >= card.position.x and t.rect.end.x <= card.end.x) and chips[0].rect.position.x > card.position.x + 90.0 * ed.canvas.zoom, "it stays on the card, clear of its number")
	ed.canvas.badges[id] = said

func _tip() -> String:
	return str(ed.canvas.tips.filter(func(t): return t.has("case"))[0].text)
