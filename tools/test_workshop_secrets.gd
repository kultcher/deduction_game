## A confessed private errand is a dated alternative, not an innocence guarantee.
extends SceneTree
const LiveWorkshopFields = preload("res://ui/live_workshop_fields.gd")
const GamePresentation = preload("res://game/game_presentation.gd")
const GameBoard = preload("res://game/game_board.gd")
const Game = preload("res://game/game.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Solver = preload("res://workshop/solver.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Activity = preload("res://workshop/live_activity.gd")
const Editor = preload("res://ui/live_case_workshop.gd")
var checks = 0
var fails = 0

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(692, 7)
	g.w.day = 2
	for real in g.w.npcs:
		for n in [real, real.shadow]:
			if n == null:
				continue
			n.info_log = []
			n.known_claims = {}
			n.ledger = {}
			n.beliefs = []
			n.workshop_state = {"reasoning_mode": "full", "confidence_mode": "scale"}
	var listener = g.w.living_good()[0]
	var target = g.w.npcs.filter(func(n): return n != listener)[0]
	var teller = g.w.npcs.filter(func(n): return n != target and n != listener)[0]
	var out = GameBoard.add_card(g, {"kind": "sighting", "source": "player", "subject": [target.id], "day": 1, "phase": 3, "block": "market", "text": "Seen out on night 1"})
	var confession = {"kind": "secret", "source": target.id, "subject": [target.id], "owner": target.id,
		"secret_kind": "unrequited", "day": 1, "phase": 3, "block": "market", "text": "A confessed night visit (Unrequited)"}
	var number = GameBoard.add_card(g, confession)
	var out_id: String = Live.Evidence.normalize_card(g.board[out - 1]).id
	var secret_id: String = Live.Evidence.normalize_card(g.board[number - 1]).id
	var value = Solver.empty_case()
	value.conclusion = {"type": "evil", "target": target.id, "at": "Original alignment"}
	value.cards = [out_id]
	var plain = Live.Assess.prepare(Live.snapshot(g, value, listener.id))
	var prior = CaseEval.evaluate(plain.view, plain.case, plain.listener)
	value.cards.append(secret_id)
	value.reasons[target.id + ":1"] = "secret"
	value.citations[target.id + ":1"] = secret_id
	var prepared = Live.Assess.prepare(Live.snapshot(g, value, listener.id))
	check(prepared.ready, "a dated secret can explain the matching person's outing: " + str(prepared.issues))
	var result = CaseEval.evaluate(prepared.view, prepared.case, prepared.listener)
	check(result.people[target.id].posterior < prior.people[target.id].posterior, "a private errand makes the same outing less incriminating")
	check(result.people[target.id].posterior > 0 and result.people[target.id].posterior < 1, "a confession does not establish innocence or guilt")
	var alone = value.duplicate(true)
	alone.cards = [secret_id]
	alone.citations = {}
	var context = Live.Assess.prepare(Live.snapshot(g, alone, listener.id))
	var neutral = CaseEval.evaluate(context.view, context.case, context.listener)
	check(neutral.people.values().all(func(p): return is_equal_approx(p.prior, p.posterior)), "a secret alone adds no alignment evidence")
	check(Activity.routes(context.view, context.view.cards).nights.is_empty(), "confessing an explanation does not assert a night outing")
	await _ui(g, out, number, target.id)
	var repeated = confession.duplicate(true)
	repeated.source = teller.id
	repeated.text = "Another teller repeats the same private explanation"
	var second = GameBoard.add_card(g, repeated)
	var duplicate = value.duplicate(true)
	duplicate.cards.append(Live.Evidence.normalize_card(g.board[second - 1]).id)
	var dupe = Live.Assess.prepare(Live.snapshot(g, duplicate, listener.id))
	check(CaseEval.evaluate(dupe.view, dupe.case, dupe.listener).people == result.people, "retellings do not create independent private-errand awards")
	# (The Lovers' errand alternative retired with the Lovers: burdens rework.)
	var new_out = GameBoard.add_card(g, {"kind": "sighting", "source": "player", "subject": [target.id], "day": 2, "phase": 3, "block": "market", "text": "Seen out on night 2"})
	var later = value.duplicate(true)
	later.cards = [Live.Evidence.normalize_card(g.board[new_out - 1]).id]
	later.citations = {}
	later.reasons = {}
	var later_plain = Live.Assess.prepare(Live.snapshot(g, later, listener.id))
	var later_effect = CaseEval.evaluate(later_plain.view, later_plain.case, later_plain.listener)
	later.cards.append(secret_id)
	var later_context = Live.Assess.prepare(Live.snapshot(g, later, listener.id))
	# Unrequited is a standing burden (burdens prototype, Michael, Nov 21): a good claimant holds
	# it, and a holder visits the beloved on most nights, so the confession explains a night-2
	# outing too (LiveActivityKernel.UnrequitedLikelihood), not only the night it was dated.
	var later_with: Dictionary = CaseEval.evaluate(later_context.view, later_context.case, later_context.listener).people
	check(later_with[target.id].posterior < later_effect.people[target.id].posterior,
		"an Unrequited confession explains a night-2 outing too (%.3f against %.3f)" % [later_with[target.id].posterior, later_effect.people[target.id].posterior])
	var wrong = value.duplicate(true)
	wrong.citations = {target.id + ":2": secret_id}
	check(not Live.Assess.prepare(Live.snapshot(g, wrong, listener.id)).ready, "an inapplicable night citation is rejected explicitly")
	wrong.citations = {teller.id + ":1": secret_id}
	check(not Live.Assess.prepare(Live.snapshot(g, wrong, listener.id)).ready, "another person's secret cannot explain this person's outing")
	var raw = GamePresentation.workshop_snapshot(g, [out], listener.id)
	for edit in [{"owner": teller.id}, {"secret_kind": "invented"}, {"block": "unknown"}]:
		var invalid = confession.duplicate(true)
		invalid.merge(edit, true)
		check(Live.Assess.activity_card(Live.Evidence.normalize_card(invalid), raw).is_empty(), "incomplete secret semantics receive no guessed explanation")
	var filed = Live.file(g, value)
	check(filed > 0, "the supported explanation files as an ordinary case")
	var heard = GamePresentation._evaluate_deduction(g, listener, g.board[filed - 1], 1.0, false)
	check(heard.get("workshop", false) and secret_id in listener.workshop_state.facts, "an actual strict presentation retains the secret's exact shared root")
	var before = listener.suspicion.duplicate(true)
	GamePresentation._evaluate_deduction(g, listener, g.board[filed - 1], 1.0, false)
	check(before == listener.suspicion, "repeating the explanation does not add another innocence award")
	print("Secret claims: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _ui(g, out: int, secret: int, person: String) -> void:
	var editor = Editor.new()
	editor.g = g
	root.add_child(editor)
	# A fresh Workshop starts blank; these checks argue the old preset premise.
	LiveWorkshopFields.set_premise_field(editor, editor.case_root, "type", "evil")
	LiveWorkshopFields.set_premise_field(editor, editor.case_root, "person", editor.board._default_target())
	await process_frame
	var root_id: String = editor.board.selected
	editor.add_evidence(out)
	var outing: String = editor.board.selected
	editor.board.connect_cards(outing, root_id)
	editor.add_evidence(secret)
	var explanation: String = editor.board.selected
	editor.board.connect_cards(explanation, root_id)
	editor.board.nodes[outing].reasons[person + ":1"] = "secret"
	check(editor.board.compile(root_id).citations.get(person + ":1", "") == editor.board.nodes[explanation].card, "with no claim chosen, it cites the errand claim on the board")
	# The card's own menu of reasons, clicked on their face.
	LiveWorkshopFields.set_evidence_field(editor, outing, "why:" + person)
	var reasons: Array = editor._field_target.values
	var love: int = reasons.find(["secret", editor.board.nodes[explanation].card])
	check(love >= 0 and editor.field_menu.get_item_text(love) == LiveWorkshopFields.UNREQUITED_REASON, "the card's menu offers their claim: %s" % [reasons])
	LiveWorkshopFields.field_chosen(editor, love)
	check(editor.board.compile(root_id).citations.get(person + ":1", "") == editor.board.nodes[explanation].card, "chosen, it cites that very claim")
	LiveWorkshopFields.set_evidence_field(editor, outing, "why:" + person)
	LiveWorkshopFields.field_chosen(editor, 0)
	check(not editor.board.compile(root_id).citations.has(person + ":1"), "and left unexplained, it cites nothing")
	editor.field_menu.hide()
	editor.queue_free()
	await process_frame

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + label)
