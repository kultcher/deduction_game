## Workshop tabs: splitting a canvas into one premise each, and rebuilding a filed case's canvas (Michael, Dec 23;
## workshop/canvas_tabs.gd). On playtest 84166 as it stood on Day 4 (tools/fixtures/frozen_town.gd).
##   godot --headless --path . --script res://tools/test_canvas_tabs.gd
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Canvas = preload("res://workshop/canvas_model.gd")
const Tabs = preload("res://workshop/canvas_tabs.gd")
const Session = preload("res://workshop/session.gd")

## What makes a case, apart from how its premises were nested.
const FIELDS = ["cards", "conclusion", "answers", "reasons", "citations", "reading_challenges", "disputes", "trace_assessments"]

var checks := 0
var fails := 0
var view: Dictionary
var g

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day4.town")).g
	view = Live.view(g)
	_split()
	_edges()
	_rebuild()
	_one_premise()
	print("Canvas tabs: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _find(test: Callable) -> Dictionary:
	var hit: Array = view.cards.filter(test)
	check(not hit.is_empty(), "the board holds the card the test needs")
	return hit[0] if not hit.is_empty() else {}

## An empty live canvas, as the editor makes one.
func _blank():
	var model = Tabs._model(view, {})
	return model

func _put(model, card: Dictionary) -> String:
	var id: String = "e:" + str(card.id)
	model.nodes[id] = {"id": id, "kind": "evidence", "card": card.id, "at": [0.0, 0.0], "answers": {}, "reasons": {}, "citations": {}}
	return id

func _open(tab: Dictionary):
	return Tabs._model(view, tab.canvas)

func _same(a: Dictionary, b: Dictionary, fields: Array = FIELDS) -> Array:
	return fields.filter(func(f): return JSON.stringify(a.get(f)) != JSON.stringify(b.get(f)))

func _split() -> void:
	var scion: Dictionary = _find(func(c): return c.source == "kiran" and c.role == "archivist" and c.kind == "report")
	var list: Dictionary = _find(func(c): return c.source == "jory" and c.role == "nightwatch" and c.kind == "report")
	var seen: Dictionary = _find(func(c): return c.kind == "sighting" and c.source == "player" and "nisha" in c.subjects)
	var claim: Dictionary = _find(func(c): return c.kind == "claim" and c.source == "jory")
	var spare: Dictionary = _find(func(c): return c.kind == "sighting" and c.source == "odette" and c.subject == "jory")
	var m = _blank()
	var main: String = m.add_premise("agnes", "evil", Vector2.ZERO)
	var backing: String = m.add_premise("jory", "good", Vector2.ZERO)
	var other: String = m.add_premise("nisha", "evil", Vector2.ZERO)
	var blank: String = m.add_blank_premise(Vector2.ZERO)
	var s_id: String = _put(m, scion)
	var l_id: String = _put(m, list)
	for pair in [[s_id, main], [l_id, backing], [_put(m, claim), backing], [backing, main], [_put(m, seen), other], [s_id, other]]:
		check(m.connect_cards(pair[0], pair[1]) == "", "the canvas takes the link")
	check(m.add_modifier(l_id, "lying") == "", "and a challenge on Jory's list")
	var loose: String = _put(m, spare)
	m.nodes["e:" + seen.id].reasons["nisha:1"] = "evil"
	var canvas: Dictionary = m.export_data()
	var was: String = JSON.stringify(canvas)
	var tabs: Array = Tabs.split(view, canvas)
	check(JSON.stringify(canvas) == was, "splitting leaves the old canvas as it was")
	check(tabs.map(func(t): return t.root) == [main, backing, other], "one tab for each premise, in order, and none for the blank one (%s)" % [tabs.map(func(t): return t.root)])
	check(tabs.all(func(t): return t.canvas.nodes.values().filter(func(n): return n.kind == "premise").size() == 1 and t.canvas.selected == t.root), "exactly one premise in each, selected")
	check(tabs.filter(func(t): return t.canvas.nodes.has(s_id)).size() == 2, "a card linked to two premises is in both")
	check(tabs[0].canvas.nodes.has(loose) and not tabs[1].canvas.nodes.has(loose) and not tabs[2].canvas.nodes.has(loose), "a card linked to nothing is in the first tab only")
	for t in tabs:
		var before: Dictionary = m.compile(t.root)
		var after: Dictionary = _open(t).compile(t.root)
		check(_same(before, after).is_empty(), "%s: the same case as before (%s)" % [m.title(t.root), _same(before, after)])
	var one: Dictionary = _open(tabs[0]).compile(main)
	check(one.arguments.size() == 1 and list.id in one.cards, "the supporting premise's cards argue the main one directly")
	check(_restores(tabs), "and every tab loads as a saved canvas does")
	# The badge: the supporting premise's cards count the same linked straight in.
	var a: Dictionary = Live.test_juror(g, m.compile(main))
	var b: Dictionary = Live.test_juror(g, one)
	check(a.ready and b.ready and a.category == b.category and absf(float(a.lr) - float(b.lr)) < 1e-6, "the badge is the same (%s x%.2f, %s x%.2f)" % [a.get("category"), a.get("lr", 0.0), b.get("category"), b.get("lr", 0.0)])

func _restores(tabs: Array) -> bool:
	var why: Array = []
	for t in tabs:
		var into = _blank()
		var session = Session.new(692)
		session.scenario.public_view = view
		var said: String = into.restore(t.canvas, session)
		if said != "":
			why.append(said)
	if not why.is_empty():
		print("  ", why)
	return why.is_empty()

func _edges() -> void:
	# Nothing but the blank premise a fresh Workshop starts with.
	var m = _blank()
	var blank: String = m.add_blank_premise(Vector2.ZERO)
	var tabs: Array = Tabs.split(view, m.export_data())
	check(tabs.size() == 1 and tabs[0].root == blank, "a fresh Workshop is one tab")
	check(Tabs.split(view, {"nodes": {}, "links": [], "selected": "", "version": 1, "serial": 0}).size() == 1, "and so is an empty one")
	# One premise: the canvas as it stands.
	m = _blank()
	var root: String = m.add_premise("agnes", "evil", Vector2.ZERO)
	var card: Dictionary = _find(func(c): return c.source == "kiran" and c.role == "archivist" and c.kind == "report")
	m.connect_cards(_put(m, card), root)
	tabs = Tabs.split(view, m.export_data())
	check(tabs.size() == 1 and JSON.stringify(tabs[0].canvas.nodes) == JSON.stringify(m.nodes) and JSON.stringify(tabs[0].canvas.links) == JSON.stringify(m.links), "a canvas of one premise doesn't change")
	# A claimless group's cards go to the premise it fed.
	m = _blank()
	root = m.add_premise("agnes", "evil", Vector2.ZERO)
	var group: String = m.add_premise("", "support", Vector2.ZERO)
	var g_id: String = _put(m, card)
	m.connect_cards(g_id, group)
	m.connect_cards(group, root)
	tabs = Tabs.split(view, m.export_data())
	check(tabs.size() == 1 and _open(tabs[0]).compile(root).cards == [card.id], "a \"supporting evidence\" group's cards are linked in, with no tab of its own")
	# A circumstantial card argues against the person it was made for.
	m = _blank()
	root = m.add_premise("agnes", "evil", Vector2.ZERO)
	var backing: String = m.add_premise("nisha", "evil", Vector2.ZERO)
	var hub: String = m.add_circumstantial_set("nisha", "", [card.id])
	m.connect_cards(hub, backing)
	m.connect_cards(backing, root)
	tabs = Tabs.split(view, m.export_data())
	check(not tabs[0].canvas.nodes.has(hub) and tabs[1].canvas.nodes.has(hub), "a circumstantial card stays with the person it accuses")

	# A premise "given" to a challenge is its grounds: its cards still are (Codex on #1378).
	m = _blank()
	root = m.add_premise("jory", "evil", Vector2.ZERO)
	backing = m.add_premise("agnes", "good", Vector2.ZERO)
	var list: Dictionary = _find(func(c): return c.source == "jory" and c.role == "nightwatch" and c.kind == "report")
	var l_id: String = _put(m, list)
	m.connect_cards(l_id, root)
	m.add_modifier(l_id, "lying")
	var lie: String = m.selected
	m.connect_cards(_put(m, card), backing)
	check(m.connect_cards(backing, lie) == "" and m.links.any(func(e): return e.kind == "given"), "a premise is given to the challenge")
	var was: Dictionary = m.compile(root)
	check(was.reading_challenges[list.id].supports == [card.id], "so its card is the challenge's grounds")
	tabs = Tabs.split(view, m.export_data())
	var now: Dictionary = _open(tabs[0]).compile(root)
	check(_same(was, now).is_empty() and _restores(tabs), "and still is once they're split (%s)" % [_same(was, now)])


func _rebuild() -> void:
	var list: Dictionary = _find(func(c): return c.source == "jory" and c.role == "nightwatch" and c.kind == "report")
	var scion: Dictionary = _find(func(c): return c.source == "kiran" and c.role == "archivist" and c.kind == "report")
	var seen: Dictionary = _find(func(c): return c.kind == "sighting" and c.source == "player" and "nisha" in c.subjects)
	var trace: Dictionary = _find(func(c): return c.kind == "trace")
	var love: Array = view.cards.filter(func(c): return c.kind == "secret_claim" and c.source == "nisha")
	var m = _blank()
	var root: String = m.add_premise("agnes", "evil", Vector2.ZERO)
	var l_id: String = _put(m, list)
	for id in [l_id, _put(m, scion), _put(m, seen)]:
		m.connect_cards(id, root)
	m.add_modifier(l_id, "lying")
	m.connect_cards("e:" + scion.id, m.selected)
	if not love.is_empty():
		m.connect_cards(_put(m, love[0]), root)
		m.nodes["e:" + seen.id].reasons["nisha:1"] = "secret"
		m.nodes["e:" + seen.id].citations["nisha:1"] = love[0].id
	var chain: String = m.add_trace_chain({str(int(trace.night)): trace.id})
	check(chain != "" and m.connect_cards(chain, root) == "", "a Trace Chain is in the case")
	var filed: Dictionary = m.compile(root)
	var made: Dictionary = Tabs.rebuild(view, filed)
	var again: Dictionary = _open(made).compile(made.root)
	check(_same(filed, again).is_empty(), "a filed case rebuilds into the same case (%s)" % [_same(filed, again)])
	check(made.missing.is_empty() and _restores([made]), "with nothing missing, and it loads")
	check(filed.trace_assessments.size() == 1 and filed.reading_challenges.size() == 1, "its Trace Chain and its challenge are part of that")
	# A circumstantial card, which adds a little of its own.
	m = _blank()
	root = m.add_premise("agnes", "evil", Vector2.ZERO)
	m.connect_cards(_put(m, scion), root)
	m.connect_cards(m.add_circumstantial_set("agnes", "", [list.id, seen.id]), root)
	var circ: Dictionary = m.compile(root)
	made = Tabs.rebuild(view, circ)
	again = _open(made).compile(made.root)
	var gist := func(c: Dictionary) -> Array: return c.get("circumstantial", []).map(func(h): return [h.target, h.type, h.cards])
	check(_same(circ, again).is_empty() and gist.call(circ) == gist.call(again) and gist.call(circ).size() == 1, "a circumstantial card is put back with its cards (%s)" % [gist.call(again)])
	check(_restores([made]), "and it loads")
	var short: Dictionary = view.duplicate()
	short.cards = view.cards.filter(func(c): return c.id != scion.id)
	made = Tabs.rebuild(short, filed)
	check(made.missing == [scion.id] and not made.canvas.nodes.has("e:" + scion.id), "a card no longer on the board is named, not put back")

func _one_premise() -> void:
	var m = _blank()
	m.one_premise = true
	var root: String = m.add_blank_premise(Vector2.ZERO)
	check(root != "" and not m.can_add_premise() and m.add_blank_premise(Vector2.ZERO) == "" and m.add_premise("agnes", "evil", Vector2.ZERO) == "", "with one premise to a canvas, a second is refused")
	m.remove_premise(root)
	check(m.nodes.values().filter(func(n): return n.kind == "premise").size() == 1, "removing it leaves a blank one to fill in")
