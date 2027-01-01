## A challenge on the Workshop's canvas and its strings (playtest 54667, case #174): however they're cut, tied
## again, undone, copied or opened again, what the canvas shows is what the case files. A reading strung to its
## challenge must never be filed as plain support.
## Driven through the editor, on playtest 84166's Day 4 board.
##   godot --headless --path . --script res://tools/test_challenge_strings.gd
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Editor = preload("res://ui/live_case_workshop.gd")
const Fields = preload("res://ui/live_workshop_fields.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Canvas = preload("res://workshop/canvas_model.gd")
const Tabs = preload("res://ui/workshop_tabs.gd")
const CanvasTabs = preload("res://workshop/canvas_tabs.gd")
const Session = preload("res://workshop/session.gd")
const STEPS = 40

var checks := 0
var fails := 0
var ed
var g
var prem := ""
var read := ""   # the reading
var other := ""  # a card of something else
var chal := ""
var made: Dictionary = {}

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day4.town")).g
	ed = Editor.new()
	ed.g = g
	root.add_child(ed)
	for i in 3:
		await process_frame
	ed.juror_timer.wait_time = 1000.0   # no grading while this runs
	_routes()
	_marked_first()
	await _contradiction()
	_choices()
	_from_before()
	_filed()
	_anything()
	print("Challenge strings: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _add(card: Dictionary) -> String:
	ed.add_evidence(int(card.get("n", _number(card))), false)
	return "e:" + str(card.id)

func _number(card: Dictionary) -> int:
	for c in g.board:
		if Live.card_is(c, card.id):
			return int(c.n)
	return -1

## A blank tab with a case against Agnes: Jory's list called a lie, and a sighting.
func _fresh() -> void:
	if not made.is_empty():   # laid out once, then copied: each step in the editor checks the case, which takes time
		ed.tabs.add_tab(made.duplicate(true))
		prem = ed.case_root
		chal = _challenge()
		return
	ed.tabs.new_tab()
	var cards: Array = Live.view(g).cards
	read = _add(cards.filter(func(c): return c.source == "jory" and c.role == "nightwatch" and c.kind == "report")[0])
	other = _add(cards.filter(func(c): return c.kind == "sighting" and c.source == "player" and int(c.night) >= 1)[0])
	Fields.prefill_premise(ed, "agnes", "evil")
	prem = ed.case_root
	_link(read, prem)
	_link(other, prem)
	_menu(read, 201)
	chal = _challenge()
	made = {"root": prem, "canvas": ed.board.export_data()}

func _challenge() -> String:
	for id in ed.board.nodes:
		if ed.board.nodes[id].kind == "modifier":
			return id
	return ""

func _link(from: String, to: String) -> void:
	ed._begin_link(from)
	ed._select_card(to)

func _menu(id: String, action: int) -> void:
	ed.context_id = id
	ed._context_action(action)

func _cut(a: String, b: String) -> void:
	for e in ed.board.links.duplicate():
		if e.from in [a, b] and e.to in [a, b]:
			ed.cut_string(e, Vector2.ZERO)

func _undo() -> void:
	ed._undo_remove()

func _card() -> String:
	return read.trim_prefix("e:")

## How the case files the reading: "a lie", "support" or "left out" (or "a lie about a card it doesn't hold").
func _files(case_data: Dictionary = {}) -> String:
	var c: Dictionary = case_data if not case_data.is_empty() else ed.board.compile(prem)
	if c.reading_challenges.has(_card()):
		return "a lie" if _card() in c.cards else "a lie about a card it doesn't hold"
	return "support" if _card() in c.cards else "left out"

func _routes() -> void:
	var routes: Array = [
		["made", [], "a lie"],
		["the challenge's string cut", [["cut", "chal", "prem"]], "left out"],
		["that, and the reading linked to the premise (54667)", [["cut", "chal", "prem"], ["link", "read", "prem"]], "a lie"],
		["the same, drawn from the premise", [["cut", "chal", "prem"], ["link", "prem", "read"]], "a lie"],
		["the same, by way of another card", [["cut", "chal", "prem"], ["link", "read", "other"]], "a lie"],
		["the string between them cut", [["cut", "read", "chal"]], "a lie"],
		["and tied again", [["cut", "read", "chal"], ["link", "read", "chal"]], "a lie"],
		["and tied again from the challenge", [["cut", "read", "chal"], ["link", "chal", "read"]], "a lie"],
		["both cut, then the reading, then the challenge", [["cut", "chal", "prem"], ["cut", "read", "chal"], ["link", "read", "prem"], ["link", "read", "chal"]], "a lie"],
		["both cut, then the challenge to the reading, then the premise", [["cut", "chal", "prem"], ["cut", "read", "chal"], ["link", "chal", "read"], ["link", "chal", "prem"]], "a lie"],
		["both cut, the challenge alone tied to the premise", [["cut", "chal", "prem"], ["cut", "read", "chal"], ["link", "chal", "prem"]], "a lie"],
		["both cut, the reading alone tied to the premise", [["cut", "chal", "prem"], ["cut", "read", "chal"], ["link", "read", "prem"]], "support"],
		["and then challenged again", [["cut", "chal", "prem"], ["cut", "read", "chal"], ["link", "read", "prem"], ["menu", "read", 201]], "a lie"],
		["the challenge removed from its menu", [["menu", "chal", 203]], "support"],
		["the challenge dragged out", [["remove", "chal"]], "support"],
		["removed with the string to its reading cut", [["cut", "read", "chal"], ["menu", "chal", 203]], "support"],
		["removed after being tied back to front", [["cut", "read", "chal"], ["link", "chal", "read"], ["menu", "chal", 203]], "support"],
		["dragged out, then undone", [["remove", "chal"], ["undo"]], "a lie"],
		["the reading removed", [["remove", "read"]], "left out"],
		["the reading removed, then undone", [["remove", "read"], ["undo"]], "a lie"],
		["its string cut, then undone", [["cut", "chal", "prem"], ["undo"]], "a lie"],
		["its string cut, the reading linked, then undone", [["cut", "chal", "prem"], ["link", "read", "prem"], ["undo"]], "a lie"],
		["\"Unlink all\" on the challenge, then the reading and it tied again", [["menu", "chal", 4], ["link", "read", "prem"], ["link", "chal", "read"]], "a lie"],
	]
	for route in routes:
		_fresh()
		var ids: Dictionary = {"read": read, "prem": prem, "other": other, "chal": chal}
		for step in route[1]:
			match step[0]:
				"cut": _cut(ids[step[1]], ids[step[2]])
				"link": _link(ids[step[1]], ids[step[2]])
				"remove": ed.remove_node(ids[step[1]])
				"menu": _menu(ids[step[1]], step[2])
				"undo": _undo()
		check(_files() == route[2], "%s: filed as %s (%s)" % [route[0], route[2], _files()])
		_close()

func _close() -> void:
	ed.tabs._close(ed.tabs.open)

## No cutting needed: a reading marked a lie before it's linked to anything, then linked to the premise itself
## (Quill's recreation of 54667).
func _marked_first() -> void:
	ed.tabs.new_tab()
	read = _add(Live.view(g).cards.filter(func(c): return c.source == "jory" and c.role == "nightwatch" and c.kind == "report")[0])
	Fields.prefill_premise(ed, "agnes", "evil")
	prem = ed.case_root
	_menu(read, 201)
	_link(read, prem)
	check(_files() == "a lie", "marked first and linked after: filed as a lie (%s)" % _files())
	_close()

## Taking a challenge off gives the reading its contradiction back as one, not as support.
func _contradiction() -> void:
	var view: Dictionary = Live.view(g)
	var pair: Array = []
	for r in view.cards:
		if pair.is_empty() and r.kind == "report" and not r.has("relay_source") and not r.get("testimony_only", false):
			for a in view.cards:
				var d: Dictionary = {"reports": [a.id, r.id], "challenged": a.id, "preferred": r.id}
				if pair.is_empty() and a.id != r.id and Canvas.Graph.valid_dispute(view, d):
					pair = [r, a]
	check(not pair.is_empty(), "the board has a reading that contradicts an alibi")
	if pair.is_empty():
		return
	ed.tabs.new_tab()
	var r_id: String = _add(pair[0])
	var a_id: String = _add(pair[1])
	Fields.prefill_premise(ed, "agnes", "evil")
	prem = ed.case_root
	_link(a_id, prem)
	_link(r_id, a_id)
	var was: Array = ed.board.compile(prem).disputes
	check(was.size() == 1, "the two are contradicting")
	# The alibi's tag offers to doubt the other card only where it can be: a reading, not something the player saw (Quill on #1765).
	for kind in ["report", "sighting"]:
		var other: Dictionary = preload("res://workshop/solver.gd").card_by_id(ed.board.view, ed.board.nodes[r_id].card)
		var was_kind: String = other.kind
		other["kind"] = kind   # set by hand: only the words are looked at
		ed.canvas.queue_redraw()
		await process_frame
		await process_frame
		var tag: Array = ed.canvas.tips.filter(func(t): return str(t.text).begins_with("Contradicted by"))
		check(tag.size() == 1 and ("doubt the other instead" in str(tag[0].text)) == (kind == "report") and "remove the contradiction" in str(tag[0].text), "contradicted by a %s: %s" % [kind, tag[0].text if not tag.is_empty() else "no tag"])
		other["kind"] = was_kind
	_menu(r_id, 201)
	_menu(_challenge(), 203)
	check(ed.board.compile(prem).disputes == was and ed.board.contradicted_by(a_id) == r_id, "challenged and unchallenged, they still are")
	_menu(r_id, 201)
	check(ed.board.doubt_report(a_id) == "" and ed.board.compile(prem).reading_challenges.has(pair[0].id), "doubting a report that's already challenged keeps it in the case, as a lie")
	_close()
	# Challenged first, then the contradiction (stand-in review of #1538).
	_pair(pair)
	_menu(r_id, 201)
	_link(r_id, a_id)
	check(ed.board.contradicted_by(a_id) == r_id and ed.board.doubt_report(a_id) == "" and ed.board.compile(prem).reading_challenges.has(pair[0].id), "nor is it lost when the challenge came before the contradiction")
	_close()
	# Undoing the challenge's removal gives the one contradiction back, not two.
	_pair(pair)
	_link(r_id, a_id)
	_menu(r_id, 201)
	ed.remove_node(_challenge())
	_undo()
	var strings: Array = ed.board.links.filter(func(e): return e.kind == "contradicts")
	check(strings.size() == 1, "undone, there's one contradiction string (%d)" % strings.size())
	_cut(strings[0].from, strings[0].to)
	check(ed.board.compile(prem).disputes.is_empty(), "and cutting it takes the dispute out")
	_close()

## A blank tab with an alibi linked to a premise, and a reading that contradicts it beside them.
func _pair(pair: Array) -> void:
	ed.tabs.new_tab()
	_add(pair[0])
	var a_id: String = _add(pair[1])
	Fields.prefill_premise(ed, "agnes", "evil")
	prem = ed.case_root
	_link(a_id, prem)

## What's chosen on a reading goes with its challenge, with the string between them cut.
func _choices() -> void:
	_fresh()
	var card: Dictionary = Live.view(g).cards.filter(func(c): return c.id == _card())[0]
	var key: String = "%s:%d" % [preload("res://workshop/watch_reports.gd").seen(card)[0], int(card.night)]
	ed.board.nodes[read].reasons[key] = "evil"
	var whole: Dictionary = ed.board.compile(prem)
	_cut(read, chal)
	check(whole.reasons.has(key) and Tabs.same_case(ed.board.compile(prem), whole), "with the string to the reading cut, the case keeps why each was out (%s)" % [ed.board.compile(prem).reasons])
	_close()

## A canvas saved before this with the string between them drawn from the challenge.
func _from_before() -> void:
	_fresh()
	ed.board.links = [{"from": chal, "to": read, "kind": "supports"}, {"from": chal, "to": prem, "kind": "supports"}]
	check(_files() == "a lie", "an old canvas with the string back to front files a lie")
	ed.board.remove_modifier(chal)
	check(_files() == "support", "and keeps the reading when the challenge goes")
	_close()

## Filed, copied, closed and opened again, from the state 54667 was left in.
func _filed() -> void:
	_fresh()
	_cut(chal, prem)
	_link(read, prem)
	ed.file_premise(prem)
	var n: int = ed.tabs.number_of(ed.tabs.open)
	check(n > 0, "it files (%s)" % ed.status.text)
	if n <= 0:
		return
	var filed: Dictionary = g.board[n - 1].workshop_case
	check(_files(filed) == "a lie", "case #%d holds the reading as a lie" % n)
	ed.tabs.duplicate_tab(ed.tabs.open)
	prem = ed.case_root
	check(Tabs.same_case(ed.board.compile(prem), filed), "a copy of it is the same case")
	_close()
	ed.tabs._close(ed.tabs.tab_with(n))
	ed.tabs.open_filed(n)
	prem = ed.case_root
	check(Tabs.same_case(ed.board.compile(prem), filed), "and so is the case closed and opened again")
	_close()
	var made: Dictionary = CanvasTabs.rebuild(Live.view(g), filed)
	check(_files(CanvasTabs._model(Live.view(g), made.canvas).compile(made.root)) == "a lie", "and one rebuilt from the filed case alone")

## Whether the canvas shows the reading in the case, and whether it shows it challenged there: walking the strings
## from the premise, and any between two cards, or a card and a challenge, both ways (Michael, Dec 31).
func _shown() -> String:
	var b = ed.board
	var seen: Array = [prem]
	var at: int = 0
	while at < seen.size():
		for e in b.links:
			var pair: bool = prem not in [e.from, e.to]
			if e.to == seen[at] and e.from not in seen:
				seen.append(e.from)
			elif pair and e.from == seen[at] and e.to not in seen:
				seen.append(e.to)
		at += 1
	return "a lie" if chal != "" and chal in seen else ("support" if read in seen else "left out")

## Any order of cuts, links, challenges, removals and undos.
func _anything() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 54667   # fixed, so a failure can be run again
	_fresh()
	var wrong: Array = []
	var trail: Array = []
	var seen: Dictionary = {}
	var session = Session.new(692)   # what restoring a saved canvas checks it against (as test_canvas_tabs)
	session.scenario.public_view = ed.board.view
	for i in STEPS:
		if not ed.board.nodes.has(read) or not ed.board.nodes.has(other) or i % 12 == 0:
			_close()
			_fresh()
			trail = []
		chal = _challenge()
		var ids: Array = [read, other, prem] + ([chal, chal] if chal != "" else [])
		var a: String = ids[rng.randi() % ids.size()]
		var b: String = ids[rng.randi() % ids.size()]
		var before: Dictionary = ed.board.compile(prem)
		var step: int = rng.randi() % 10
		if step < 4 and a != b:
			trail.append(["link", a, b])
			_link(a, b)
		elif step < 7 and not ed.board.links.is_empty():
			var e: Dictionary = ed.board.links[rng.randi() % ed.board.links.size()]
			trail.append(["cut", e.from, e.to])
			ed.cut_string(e, Vector2.ZERO)
			if rng.randi() % 3 == 0:
				trail.append(["undo"])
				_undo()
				if not Tabs.same_case(ed.board.compile(prem), before):
					wrong.append(["undoing a cut changed the case", trail.duplicate()])
		elif step == 7:
			trail.append(["challenge"])
			_menu(read, 201)
		elif step == 8 and chal != "":
			trail.append(["remove", chal])
			ed.remove_node(chal)
		elif step == 9:
			trail.append(["undo"])
			_undo()
		chal = _challenge()
		var shown: String = _shown()
		seen[shown] = int(seen.get(shown, 0)) + 1
		if _files() != shown:
			wrong.append(["shows %s, files %s" % [shown, _files()], trail.duplicate()])
		var again = CanvasTabs._model(ed.board.view, {})
		var said: String = again.restore(ed.board.export_data(), session)
		if said != "":
			wrong.append([said, trail.duplicate()])
	check(seen.size() == 3, "%d random steps show it each way (%s)" % [STEPS, seen])
	check(wrong.is_empty(), "and what's shown is what's filed at every one (%d wrong; first: %s)" % [wrong.size(), wrong.slice(0, 1)])
