## Location adapters retain actual observation times and do not manufacture guilt.
extends SceneTree
const GamePresentation = preload("res://game/game_presentation.gd")
const GameBoard = preload("res://game/game_board.gd")
const Game = preload("res://game/game.gd")
const Mind = preload("res://sim/mind.gd")
const Shared = preload("res://workshop/shared_ledger.gd")
const Assess = preload("res://workshop/live_assessment.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Solver = preload("res://workshop/solver.gd")
const Activity = preload("res://workshop/live_activity.gd")
var checks = 0
var fails = 0

func _init() -> void:
	_context()
	_evening_conversation()
	_invalid_payloads()
	_opinions_are_not_evidence()
	_totem()
	_public_deaths()
	print("Card adapters: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _game():
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(692, 7)
	for p in g.w.npcs:
		p.info_log = []
		p.known_claims = {}
		p.beliefs = []
		p.ledger = {}
		p.workshop_state = {"reasoning_mode": "full", "confidence_mode": "scale"}
		for id in p.suspicion:
			p.suspicion[id] = 0.3
		if not p.is_evil():
			Mind.refresh_beliefs(g.w, p, " (clean)")
	return g

func _context() -> void:
	var g = _game()
	var n = g.w.living_good()[0]
	var target = g.w.npcs.filter(func(p): return p != n)[0]
	var partner = g.w.npcs.filter(func(p): return p != n and p != target)[0]
	var raw = [
		{"kind": "home", "source": "town", "subject": [target.id], "block": target.home_block, "text": "Public home"},
		{"kind": "haunt", "source": n.id, "subject": [target.id], "locs": ["tavern", "well"], "text": "Reported haunts"},
		{"kind": "sighting", "source": "player", "subject": [target.id], "block": "market", "day": 1, "phase": 0, "text": "Morning sighting"},
		{"kind": "sighting", "source": "player", "subject": [target.id], "block": "market", "day": 1, "phase": 1, "text": "Afternoon sighting"},
		{"kind": "conversation", "source": "player", "subject": [target.id, partner.id], "block": "market", "loc": "bakery", "day": 1, "phase": 0, "text": "Morning conversation"}]
	for card in raw:
		var number = GameBoard.add_card(g, card)
		var normalized = Shared.Evidence.normalize_card(g.board[number - 1])
		check(Shared.supported(normalized), card.kind + " has a shared owner")
		var ded = GameBoard.file_deduction(g, {"type": "evil", "a": target.id}, [number])
		var prepared = Assess.prepare(GamePresentation.workshop_snapshot(g, [ded], n.id))
		check(prepared.ready and normalized.id in prepared.case.cards, card.kind + " remains an exact cited root")
		var result = GamePresentation._evaluate_deduction(g, n, g.board[ded - 1], 1.0, false)
		check(result.get("workshop", false) and n.workshop_state.active and normalized.id in n.workshop_state.facts, card.kind + " uses the shared presentation path and keeps ownership after parking")
		check(n.workshop_state.requested.values().all(func(v): return absf(v) < 0.000001), card.kind + " alone is context, not alignment evidence")
		if card.kind in ["sighting", "conversation"]:
			var adapted = prepared.view.cards.filter(func(c): return c.id == normalized.id)[0]
			check(adapted.kind == "location" and adapted.night == -1 and adapted.observed_at.phase in ["morning", "afternoon"], "daylight is never treated as a night outing")
	var a = Shared.Evidence.normalize_card({"kind": "haunt", "source": n.id, "subject": [target.id], "locs": ["tavern"]})
	var b = Shared.Evidence.normalize_card({"kind": "haunt", "source": n.id, "subject": [target.id], "locs": ["chapel"]})
	check(a.id != b.id, "distinct structured haunt claims retain distinct original identities")

func _evening_conversation() -> void:
	var g = _game()
	var n = g.w.living_good()[0]
	var others: Array = g.w.npcs.filter(func(p): return p != n)
	var target = others[0]
	var partner = others[1]
	var victim = others[2]
	GameBoard.add_card(g, {"kind": "death", "source": "player", "subject": [victim.id], "night": 1, "text": "Public death"})
	var trace = GameBoard.add_card(g, {"kind": "trace", "source": "evidence", "subject": [], "day": 1, "phase": 2,
		"trace_family": "locations", "trace_subtype": "token", "trace_slot": 0, "scene_trace_count": 1,
		"trace_key": "locations:bakery:tavern", "locs": ["bakery", "tavern"],
		"block": victim.home_block, "scene": "scene_" + victim.id, "scene_block": victim.home_block,
		"victim": victim.id, "crime_night": 1, "text": "Market scene trace"})
	var conversation = GameBoard.add_card(g, {"kind": "conversation", "source": "player", "subject": [target.id, partner.id],
		"day": 1, "phase": 2, "block": "market", "loc": "bakery", "text": "Evening conversation at the bakery"})
	var sighting = GameBoard.add_card(g, {"kind": "sighting", "source": "player", "subject": [target.id, partner.id],
		"day": 1, "phase": 2, "block": "market", "text": "Both seen on the Market that evening"})
	var results: Array = []
	for number in [conversation, sighting]:
		var ded = GameBoard.file_deduction(g, {"type": "evil", "a": target.id}, [trace, number])
		var prepared = Assess.prepare(GamePresentation.workshop_snapshot(g, [ded], n.id))
		check(prepared.ready, "evening location and trace share one supported assessment")
		if prepared.ready:
			results.append(CaseEval.evaluate(prepared.view, prepared.case, prepared.listener))
	check(results.size() == 2 and results[0].people == results[1].people, "an evening conversation has the same location likelihood as seeing the same people")

func _invalid_payloads() -> void:
	var g = _game()
	var target = g.w.npcs[0]
	var input = GamePresentation.workshop_snapshot(g, [])
	for raw in [
		{"kind": "home", "source": "town", "subject": [target.id], "block": "nowhere"},
		{"kind": "haunt", "source": "player", "subject": [target.id], "locs": ["invented-place"]},
		{"kind": "conversation", "source": "player", "subject": [target.id], "block": "market", "day": 1, "phase": 0},
		{"kind": "conversation", "source": "player", "subject": [g.w.npcs[0].id, g.w.npcs[1].id], "block": "docks", "loc": "bakery", "day": 1, "phase": 2}]:
		check(Assess.activity_card(Shared.Evidence.normalize_card(raw), input).is_empty(), "malformed " + raw.kind + " is rejected without guessing its meaning")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + label)

func _public_deaths() -> void:
	var g = _game()
	var listener = g.w.living_good()[0]
	var target = g.w.npcs.filter(func(p): return p != listener)[0]
	for raw in [
		{"kind": "death", "source": "player", "subject": [target.id], "night": 1, "block": target.home_block, "text": "Public Demon death"},
		{"kind": "execution", "source": "player", "subject": [target.id], "day": 2, "phase": 2, "text": "Public execution"}]:
		var number = GameBoard.add_card(g, raw)
		var value = Solver.empty_case()
		var fact: String = Shared.Evidence.normalize_card(g.board[number - 1]).id
		value.cards = [fact]
		value.conclusion = {"type": "good", "target": target.id, "at": "Original alignment"}
		var input = preload("res://game/workshop_canvas.gd").snapshot(g, value, listener.id)
		var prepared = Assess.prepare(input)
		check(prepared.ready and fact in prepared.case.cards, raw.kind + " is accepted as its original public receipt")
		check(Shared.supported(Shared.Evidence.normalize_card(g.board[number - 1])), raw.kind + " has a shared owner")
		if prepared.ready:
			check(prepared.view.timeline.deaths.has(target.id), raw.kind + " carries public death timing into the common model")
			var filed = preload("res://game/workshop_canvas.gd").file(g, value)
			var result = GamePresentation._evaluate_deduction(g, listener, g.board[filed - 1], 1.0, false)
			check(result.get("workshop", false) and fact in listener.workshop_state.facts, raw.kind + " stays a shared root in an actual presentation")
		if raw.kind == "death":
			var omitted = input.duplicate(true)
			omitted.public_events = []
			check(not Assess.prepare(omitted).ready, "a death receipt cannot manufacture a public death event")
			var bad = input.duplicate(true)
			bad.evidence.filter(func(e): return e.id == fact)[0].source = target.id
			check(not Assess.prepare(bad).ready, "a personal assertion of a death is not a public announcement")

func _opinions_are_not_evidence() -> void:
	var g = _game()
	var listener = g.w.living_good()[0]
	var target = g.w.npcs.filter(func(p): return p != listener)[0]
	for kind in ["opinion", "accusation"]:
		var number = GameBoard.add_card(g, {"kind": kind, "source": target.id, "subject": [target.id], "text": "Unsupported " + kind})
		var ded = GameBoard.file_deduction(g, {"type": "evil", "a": target.id}, [number])
		g.state = "talk"
		g.talk_with = listener
		g.questions_left = 3
		var before = [listener.suspicion.duplicate(true), listener.trust, g.w.rng.state]
		var reply = g.command("convince %d" % ded)
		check("is not evidence" in reply and g.questions_left == 3, kind + " is rejected in ordinary play with a semantic reason")
		check(before == [listener.suspicion, listener.trust, g.w.rng.state], kind + " cannot add suspicion, rewards or random draws")

func _totem() -> void:
	var g = _game()
	var block: String = g.w.npcs[0].home_block
	var number = GameBoard.add_card(g, {"kind": "totem", "source": "evidence", "subject": [], "block": block,
		"loc": "well", "day": 1, "phase": 0, "text": "A totem bearing its maker's home material"})
	var target = g.w.npcs[0]
	var listener = g.w.living_good().filter(func(p): return p != target)[0]
	var ded = GameBoard.file_deduction(g, {"type": "evil", "a": target.id}, [number])
	var prepared = Assess.prepare(GamePresentation.workshop_snapshot(g, [ded], listener.id))
	check(prepared.ready and prepared.view.world_options.identities, "a valid totem activates joint minion role assignments")
	if not prepared.ready:
		return
	var cards = Solver.selected(prepared.view, prepared.case)
	var worlds = Solver.solve(prepared.view, cards).worlds
	var candidates = 0
	for i in range(prepared.view.people.size()):
		if prepared.view.people[i].home == block:
			candidates |= 1 << i
	check(not worlds.is_empty() and worlds.all(func(w): return bool((w.evil & ~(1 << w.demon)) & candidates)), "the totem requires an actual minion on its material's home block, not a Demon or Marked registration")
	var id = Shared.Evidence.normalize_card(g.board[number - 1]).id
	check(cards.size() == 1 and cards[0].id == id and cards[0].data.candidates == prepared.view.people.filter(func(p): return p.home == block).map(func(p): return p.id), "totem candidates come only from the public roster")
	var result = GamePresentation._evaluate_deduction(g, listener, g.board[ded - 1], 1.0, false)
	check(result.get("workshop", false) and listener.workshop_state.active, "a totem case uses shared ownership through presentation")
