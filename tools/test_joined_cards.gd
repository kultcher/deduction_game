## Two cards joined on the Workshop's canvas count whichever way the string was drawn, and the player's Lookout can contradict a
## sighting (Michael, Dec 31; playtest 54238). On playtest 54667's Day 5 board: Nisha says they saw Agnes out on a night the player's
## Lookout didn't see Agnes leave.
##   godot --headless --path . --script res://tools/test_joined_cards.gd
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Canvas = preload("res://workshop/canvas_model.gd")
const Graph = preload("res://workshop/case_graph.gd")
const GamePresentation = preload("res://game/game_presentation.gd")

var checks := 0
var fails := 0
var g
var view: Dictionary

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	g = _town()
	view = Live.view(g)
	_both_ways()
	_grounds()
	_outing()
	_no_circle()
	_lookout()
	print("Joined cards: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _town():
	return Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_54667_day5.town")).g

func _card(f: Callable) -> Dictionary:
	var found: Array = view.cards.filter(f)
	check(not found.is_empty(), "(fixture) the card is on the board")
	return found[0] if not found.is_empty() else {}

func _sighting() -> Dictionary:
	return _card(func(c): return c.kind == "sighting" and c.source == "nisha" and c.get("subject", "") == "agnes" and int(c.night) == 1)

func _watch() -> Dictionary:
	return _card(func(c): return c.source == "player" and int(c.get("night", -1)) == 1 and str(c.text).contains("lookout"))

## A canvas with `target` evil as its one premise, as in the live Workshop.
func _canvas(target: String = "nisha"):
	var m = Canvas.new(view)
	m.contradiction_links = true
	m.add_premise(target, "evil", Vector2(400, 40))
	m.one_premise = true
	return m

func _root(m) -> String:
	return m.nodes.keys().filter(func(id): return m.nodes[id].kind == "premise")[0]

## What the case says, with the order its cards came in set aside.
func _filed(m) -> Dictionary:
	var c: Dictionary = m.compile(_root(m))
	c.cards.sort()
	for id in c.reading_challenges:
		c.reading_challenges[id].supports.sort()
	return {"cards": c.cards, "reasons": c.reasons, "citations": c.citations, "challenges": c.reading_challenges, "disputes": c.disputes, "grade": Live.test_juror(g, c).get("lr", -1.0)}

func _both_ways() -> void:
	# A card that doesn't contradict the sighting, so the string is an ordinary one.
	var saw: Dictionary = _sighting()
	var reading: Dictionary = _card(func(c): return c.kind == "report" and c.role == "archivist" and not c.has("relay_source"))
	var kinds: Dictionary = {"a reading": func(m): return "e:" + reading.id, "a profile": func(m): return m.add_profile_info("agnes", ["home_work"])}
	for kind in kinds:
		var got: Array = []
		for out in [false, true]:
			var m = _canvas()
			var other: String = kinds[kind].call(m)
			m.connect_cards("e:" + saw.id, _root(m))
			var said: String = m.connect_cards("e:" + saw.id, other) if out else m.connect_cards(other, "e:" + saw.id)
			check(said == "" and other in m.ancestors(_root(m)), "%s drawn %s the card in the case is in it too %s" % [kind, "out of" if out else "into", said])
			check(m.connect_cards(other, "e:" + saw.id) == "These cards are already linked." and m.connect_cards("e:" + saw.id, other) == "These cards are already linked.", "and they're joined once, whichever way it's tried again")
			got.append(_filed(m))
		check(got[0] == got[1], "and the case and its grade are the same (x%.3f)" % got[0].grade)
	var loose = _canvas()
	loose.connect_cards("e:" + saw.id, "e:" + reading.id)
	check(loose.compile(_root(loose)).cards.is_empty(), "cards joined only to each other aren't in the case")

## A card joined to a challenge is its grounds, and another challenge's grounds stay its own.
func _grounds() -> void:
	var saw: Dictionary = _sighting()
	var readings: Array = view.cards.filter(func(c): return c.kind == "report" and c.role in ["archivist", "surveyor", "clerk"] and not c.has("relay_source"))
	check(readings.size() >= 2, "(fixture) two readings to challenge")
	var got: Array = []
	for out in [false, true]:
		var m = _canvas()
		check(m.add_modifier("e:" + readings[0].id, "lying") == "", "a reading is challenged")
		var lie: String = m.selected
		m.connect_cards(lie, _root(m))
		check((m.connect_cards(lie, "e:" + saw.id) if out else m.connect_cards("e:" + saw.id, lie)) == "", "a card is joined to the challenge")
		check(m.links.any(func(e): return e.from == "e:" + saw.id and e.to == lie), "the string leads into the challenge, whichever way it was drawn")
		got.append(_filed(m))
	check(got[0] == got[1] and got[0].challenges[readings[0].id].supports == [saw.id], "it's the challenge's grounds either way")
	# A draft from before, with the string out of the challenge.
	var old = _canvas()
	old.add_modifier("e:" + readings[0].id, "lying")
	old.connect_cards(old.selected, _root(old))
	old.links.append({"from": old.selected, "to": "e:" + saw.id, "kind": "supports"})
	check(_filed(old).challenges == got[0].challenges, "as in a draft from before this")
	# Both challenges stand on the sighting; neither stands on the other's reading.
	var two = _canvas()
	for r in readings.slice(0, 2):
		two.add_modifier("e:" + r.id, "lying")
		var lie: String = two.selected
		two.connect_cards(lie, _root(two))
		two.connect_cards("e:" + saw.id, lie)
	check(_filed(two).challenges.values().all(func(ch): return ch.supports == [saw.id]), "one card grounding two challenges doesn't make either the other's grounds")

func _outing() -> void:
	# Whoever claims a gift that walks, and a sighting of them by night that it covers.
	var pair: Array = []
	var m0 = _canvas()
	for c in view.cards.filter(func(x): return x.kind == "claim"):
		for s in view.cards.filter(func(x): return x.kind == "sighting"):
			if pair.is_empty() and m0._gift_link({"kind": "evidence", "card": c.id}, {"kind": "evidence", "card": s.id}):
				pair = [c, s]
	check(not pair.is_empty(), "(fixture) a walker's claim, and a sighting of them out")
	if pair.is_empty():
		return
	var got: Array = []
	for out in [false, true]:
		var m = _canvas(str(pair[0].subject))
		m.connect_cards("e:" + pair[1].id, _root(m))
		m.connect_cards("e:" + pair[1].id, "e:" + pair[0].id) if out else m.connect_cards("e:" + pair[0].id, "e:" + pair[1].id)
		check(m.links[-1].kind == "explains_outing" and m.links[-1].from == "e:" + pair[0].id, "the claim explains the outing")
		got.append(_filed(m))
	# With other strings already leading from the sighting to the claim (Codex on #1765).
	var between: Dictionary = _card(func(c): return c.kind == "report" and not c.has("relay_source"))
	var round_about = _canvas(str(pair[0].subject))
	round_about.connect_cards("e:" + pair[1].id, _root(round_about))
	round_about.connect_cards("e:" + pair[1].id, "e:" + between.id)
	round_about.connect_cards("e:" + between.id, "e:" + pair[0].id)
	check(round_about.connect_cards("e:" + pair[0].id, "e:" + pair[1].id) == "" and round_about.links[-1].kind == "explains_outing" and _filed(round_about).reasons == got[0].reasons and _filed(round_about).citations == got[0].citations,
		"and where the two were already joined by way of another card, it still explains it")
	check(got[0] == got[1] and "gift" in got[0].reasons.values(), "the same case, drawn either way (%s)" % got[0].reasons)

## Three cards joined in a ring: every string is taken.
func _no_circle() -> void:
	var three: Array = view.cards.filter(func(c): return c.kind == "report" and not c.has("relay_source")).slice(0, 3).map(func(c): return "e:" + c.id)
	var m = _canvas()
	m.connect_cards(three[0], _root(m))
	for pair in [[0, 1], [1, 2], [2, 0]]:
		check(m.connect_cards(three[pair[0]], three[pair[1]]) == "", "joined into a ring: string %d" % m.links.size())
	check(m.links.size() == 4 and m.links.all(func(e): return not m._reaches(e.to, e.from)) and _filed(m).cards.size() == 3, "all three are in the case, and no string runs in a circle")

## The Lookout against the sighting: a contradiction, the sighting the doubted card, and nobody weighs anything differently.
func _lookout() -> void:
	var saw: Dictionary = _sighting()
	var watch: Dictionary = _watch()
	for out in [false, true]:
		var m = _canvas()
		m.connect_cards("e:" + saw.id, _root(m))
		check((m.connect_cards("e:" + watch.id, "e:" + saw.id) if out else m.connect_cards("e:" + saw.id, "e:" + watch.id)) == "" and m.contradicted_by("e:" + saw.id) == "e:" + watch.id,
			"the Lookout contradicts the sighting, drawn either way")
		check(_filed(m).disputes.size() == 1 and watch.id in _filed(m).cards, "and both are in the case")
	# Not someone it did see leave, someone living elsewhere, another night, or the player's own sighting.
	check(not Graph.doubts_sighting(view, saw.merged({"subjects": ["greta"], "subject": "greta"}, true), watch) and not Graph.doubts_sighting(view, saw.merged({"night": 2}, true), watch)
		and not Graph.doubts_sighting(view, saw.merged({"source": "player"}, true), watch)
		and not Graph.doubts_sighting(view, saw, watch.merged({"kind": "sighting", "complete": true, "subjects": ["agnes"]}, true)), "only someone who lives there and wasn't seen to leave, that night")
	# The same case, with the two marked as contradicting and not: graded and answered alike.
	var heard: Array = []
	for marked in [false, true]:
		g = _town()
		var m = _canvas()
		for id in [saw.id, watch.id]:
			m.connect_cards("e:" + id, _root(m))
		if marked:
			m.connect_cards("e:" + watch.id, "e:" + saw.id)
		var c: Dictionary = m.compile(_root(m))
		check(c.disputes.size() == int(marked), "filed %s the contradiction" % ("with" if marked else "without"))
		var grade: float = Live.test_juror(g, c).lr
		var n: int = Live.file(g, c)
		check(n > 0, "the case is filed (%s)" % g.last_error)
		var said: Array = []
		for who in g.w.living().filter(func(x): return x.id != "nisha"):
			var d: Dictionary = GamePresentation._evaluate_deduction(g, who, g.board[n - 1], 0.6, true, "meeting").get("dialogue", {})
			said.append([who.id, d.stance, d.special, d.voiced_text, snappedf(who.suspicion.get("nisha", 0.0), 0.000001)])
		heard.append([grade, said])
	check(heard[0] == heard[1] and heard[0][1].size() >= 2, "the mark changes neither its grade (x%.3f) nor what anyone answers or comes to think (%s)" % [heard[0][0], "" if heard[0] == heard[1] else str(heard)])
