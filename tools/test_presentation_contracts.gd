## Presentation contracts: bounded and reversible suspicion totals, blocked submissions
## (blocked presentations cost nothing and say why), case revisions, and free repeats.
## (Was test_legacy_migration; renamed 2026-11-04.)
extends SceneTree
const CaseWords = preload("res://game/case_words.gd")
const GamePresentation = preload("res://game/game_presentation.gd")
const GameBoard = preload("res://game/game_board.gd")
const Game = preload("res://game/game.gd")
const Mind = preload("res://sim/mind.gd")
const Shared = preload("res://workshop/shared_ledger.gd")
const Canvas = preload("res://workshop/canvas_model.gd")
const LiveCanvas = preload("res://game/workshop_canvas.gd")
const Profiler = preload("res://workshop/profiler.gd")
const WP = preload("res://game/workshop_presentation.gd")
var checks = 0
var fails = 0

func _init() -> void:
	_reversible_totals()
	_blocked_submission()
	_revisions_and_repeats()
	_bounded_stance()
	print("Presentation contracts: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _clean():
	var g = Game.new()
	g.log_dir = "res://logs/migration/tests"
	g.detailed_logging = true
	g.new_case(54875, 10)
	for real in g.w.npcs:
		var n = real.shadow if real.is_evil() else real
		if n == null:
			continue
		n.workshop_state = {}
		n.ledger = {}
		n.info_log = []
		n.known_claims = {}
		n.beliefs = []
		n.role = "warden"
		for id in n.suspicion:
			n.suspicion[id] = 0.3
		Mind.refresh_beliefs(g.w, n, " (clean)")
	return g

func _reversible_totals() -> void:
	var g = _clean()
	var n = g.w.living_good()[0]
	var source = g.w.npcs.filter(func(p): return p != n)[0]
	var target = g.w.npcs.filter(func(p): return p != n and p != source)[0]
	for delta in [3.0, -6.0]:
		var before: float = n.suspicion[target.id]
		Mind.adjust(g.w, n, target.id, delta, "reversible", "", false)
		check(is_equal_approx(n.suspicion[target.id], before + delta), "outside baseline retains the whole contribution beyond a display bound")
		check(Mind.susp(n, target.id) == clampf(before + delta, 0.0, 1.5), "consumers see bounded suspicion")
		Mind.adjust(g.w, n, target.id, -delta, "withdraw reversible", "", false)
		check(is_equal_approx(n.suspicion[target.id], before), "withdrawing a saturated adjustment restores the exact baseline")
	n.suspicion[target.id] = 0.02
	n.workshop_state.outside[target.id] = 0.02
	Mind.apply_info(g.w, n, source, {"role": "confessor", "day": 1, "phase": 3, "data": {"target": target.id, "good": true}}, 1.0)
	check(n.suspicion[target.id] < 0.02 and Mind.susp(n, target.id) >= 0.0, "a clearing reading lowers shared suspicion cleanly")
	check(n.workshop_state.active and not n.workshop_state.owned.is_empty(), "a clearing reading acquires shared ownership")
	target.alive = false
	target.death_cause = "demon"
	Mind.refresh_beliefs(g.w, n, "demon-victim reading")
	check(n.workshop_state.active, "a reading naming a demon victim does not prevent migration")
	var total: float = n.suspicion[target.id]
	Mind.adjust(g.w, n, target.id, 0.1, "counterevidence", "", false)
	check(is_equal_approx(n.suspicion[target.id], total + 0.1), "demon victims remain open to counterevidence")

func _blocked_submission() -> void:
	var g = _clean()
	var target = g.w.living_good()[0]
	var totem = GameBoard.add_card(g, {"kind": "totem", "source": "evidence", "subject": [target.id], "block": "unknown", "day": 1, "phase": 0, "text": "An incomplete totem receipt."})
	var ded = GameBoard.file_deduction(g, {"type": "evil", "a": target.id}, [totem])
	var check = GamePresentation.workshop_readiness(g, g.board[ded - 1], g.w.living(), [], "deduction", "meeting")
	check(not check.ready and check.listeners.size() == g.w.living().size(), "readiness checks the entire real audience")
	check(check.issues.any(func(s): return "totem" in s), "unsupported reason names the totem card")
	var before = _state(g)
	g.state = "meeting"
	g.presented_today = false
	var reply = g.command("present %d" % ded)
	check("Cannot present" in reply and CaseWords.CARD in reply, "a meeting submission explains the unsupported card")
	check(not g.presented_today and _state(g) == before, "blocked meeting spends no floor, RNG, trust or belief")
	g.state = "talk"
	g.talk_with = target
	g.questions_left = 3
	g.command("convince %d" % ded)
	check(g.questions_left == 3 and _state(g) == before, "blocked private presentation spends no question or social effect")
	g.state = "nomination"
	g.w.meeting = {"pending": {"nominee": target.id, "by": "player"}}
	g.statement_used = false
	var vote_reply = g.command("case %d" % ded)
	check("Cannot present" in vote_reply and not g.statement_used and _state(g) == before, "blocked nomination does not spend the statement or disclose evidence")
	g.state = "talk"
	g.questions_left = 3
	var ordinary = g.command("convince %d" % ded)
	# No legacy route for presentations (Oct 25): ordinary play blocks it too, with the reason.
	check("Cannot present" in ordinary and CaseWords.CARD in ordinary and g.questions_left == 3, "ordinary play blocks an unsupported presentation with its reason (a refusal, not an unprepared refresh)")

func _state(g) -> String:
	return JSON.stringify([g.w.rng.state, g.w.npcs.map(func(n): return [n.trust, n.pressure, n.suspicion, n.ledger, n.secret_spread, n.workshop_state, n.shadow.suspicion if n.shadow != null else {}])])

func _revision_fixture():
	var g = _clean()
	var n = g.w.living_good()[0]
	n.workshop_state.reasoning_mode = "full"
	n.workshop_state.confidence_mode = "scale"
	var people: Array = g.w.npcs.filter(func(p): return p != n)
	var source = people[0]
	var target = people[1]
	var other = people[2]
	var a = GameBoard.add_card(g, {"kind": "info", "source": source.id, "role": "dowser", "day": 1, "phase": 0,
		"data": {"group": [target.id, other.id], "yes": true, "block": "market"}, "text": "One registration in the pair."})
	var b = GameBoard.add_card(g, {"kind": "info", "source": people[3].id, "role": "confessor", "day": 2, "phase": 3,
		"data": {"target": other.id, "good": true}, "text": "The other person registered clean."})
	var canvas = Canvas.new(LiveCanvas.view(g))
	canvas.nodes[canvas.selected].conclusion.target = target.id
	return {"g": g, "n": n, "target": target, "canvas": canvas,
		"a": "e:" + Shared.Evidence.normalize_card(g.board[a - 1]).id,
		"b": "e:" + Shared.Evidence.normalize_card(g.board[b - 1]).id}

func _revisions_and_repeats() -> void:
	var fixture = _revision_fixture()
	var g = fixture.g
	var n = fixture.n
	var canvas = fixture.canvas
	canvas.connect_cards(fixture.a, canvas.selected)
	var original = LiveCanvas.file(g, canvas.compile(canvas.selected))
	GamePresentation._evaluate_deduction(g, n, g.board[original - 1], 1.0, true)
	var effect: float = n.workshop_state.requested.get(fixture.target.id, 0.0)
	var beliefs: Dictionary = n.suspicion.duplicate(true)
	canvas.connect_cards(fixture.b, canvas.selected)
	var revised = LiveCanvas.file(g, canvas.compile(canvas.selected), original)
	check(revised > original and g.board[original - 1].superseded_by == revised and g.board[revised - 1].revises == original, "revisions preserve both historical card numbers")
	check(n.suspicion == beliefs and n.workshop_state.presentations.has(str(original)), "filing alone leaves the listener on the version actually heard")
	GamePresentation._evaluate_deduction(g, n, g.board[revised - 1], 1.0, true)
	check(_without_town(g, n.workshop_state.facts).size() == 2 and n.workshop_state.requested.get(fixture.target.id, 0.0) >= effect, "new corroboration counts in full without demoting the old support")
	var control = _revision_fixture()
	control.canvas.connect_cards(control.a, control.canvas.selected)
	control.canvas.connect_cards(control.b, control.canvas.selected)
	var fresh = LiveCanvas.file(control.g, control.canvas.compile(control.canvas.selected))
	GamePresentation._evaluate_deduction(control.g, control.n, control.g.board[fresh - 1], 1.0, true)
	for pair in [[g, n], [control.g, control.n]]:
		pair[1].trust = 0.7
		Mind.refresh_beliefs(pair[0].w, pair[1], "fixed trust parity")
	var equal = true
	for id in n.workshop_state.requested:
		equal = equal and absf(n.workshop_state.requested[id] - control.n.workshop_state.requested.get(id, 0.0)) < 0.000001
	check(equal, "a revised case has the same evidence effect as first hearing its complete support")
	GamePresentation._evaluate_deduction(g, n, g.board[revised - 1], 0.6, true, "meeting")
	g.state = "talk"
	g.talk_with = n
	g.questions_left = 3
	g.free_repeats = 0
	var unchanged = _state(g)
	Profiler.start()
	var reply = g.command("convince %d" % revised)
	var profile = Profiler.finish()
	check("at the meeting" in reply and "No question used" in reply and g.questions_left == 3 and g.free_repeats == 1, "a meeting repeat is acknowledged and free once per conversation")
	check(profile.counters.values().count(1) > 0 and profile.rows.all(func(row): return row.stage != "joint_effects" and row.stage != "jury"), "an unchanged repeat does not run the evaluator again")
	check(unchanged == _state(g), "the free repeat changes no beliefs, pressure, trust or RNG")
	g.command("convince %d" % revised)
	check(g.questions_left == 2, "a second repeat still costs a question")

## The voiced stance reads suspicion bounded, as every consumer does (agency narrative check B5,
## Dec 15). The stored vector is an exact, reversible sum and can sit below 0 once a case's earlier
## effect is taken back (workshop/jury.gd); the controlled input sets such a stored value directly.
func _bounded_stance() -> void:
	var g = _clean()
	var n = g.w.living_good()[0]
	var t: String = g.w.living().filter(func(p): return p != n)[0].id
	n.suspicion[t] = -0.11
	check(WP.bounded_suspicion(n, t) == 0.0, "a stored suspicion below 0 reads as 0")
	var before: float = WP.bounded_suspicion(n, t)
	n.suspicion[t] = -0.05
	var after: float = WP.bounded_suspicion(n, t)
	check(WP.belief_stance("evil", -0.11, -0.05) == "accept", "read raw, -0.11 to -0.05 would voice agreement (the bug)")
	check(WP.belief_stance("evil", before, after) == "reject", "bounded, a move that stays below 0 is no move toward the case")
	n.suspicion[t] = 0.4
	check(is_equal_approx(WP.bounded_suspicion(n, t), 0.4), "a suspicion in range reads unchanged")
	n.suspicion[t] = 2.0
	check(is_equal_approx(WP.bounded_suspicion(n, t), 1.5), "above the cap it reads at the cap, as Mind.susp")

## Every mind holds the town's home and work cards as common knowledge (Michael, Dec 15: NPCs
## know common knowledge from the start). The fact counts here are of the case's evidence, so
## leave those out.
func _without_town(g, ids: Array) -> Array:
	var town: Dictionary = {}
	for p in g.w.npcs:
		for c in GameBoard.town_profile_cards(g, p):
			town[Shared.Evidence.normalize_card(c).id] = true
	return ids.filter(func(id): return not town.has(id))

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + label)
