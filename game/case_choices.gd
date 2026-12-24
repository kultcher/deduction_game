## The choices on a case's cards that would count if the player made them, for the Workshop's gold outline
## (Michael, Dec 23: "whenever an unmade choice would count", and only when making it would really change that
## case, so night sightings don't all turn gold). One rule, not a list of cards: try each unmade choice, and
## grade the case with it. A choice that comes to count later lights up by itself, once `_unmade` offers it.
extends RefCounted
const Canvas = preload("res://game/workshop_canvas.gd")
const Needs = preload("res://workshop/case_assumptions.gd")
const Graph = preload("res://workshop/case_graph.gd")
const Solver = preload("res://workshop/solver.gd")
const PublicEvidence = preload("res://workshop/public_evidence.gd")
const Why = preload("res://workshop/case_why.gd")

## {canvas card id: [the canvas's field ids still to choose]} for the case under premise `root`: the choices it
## can't be filed without (CaseAssumptions.needed_fields), then those that would change its grade. Cards with
## none are left out. `graded`: the case's own badge (WorkshopCanvas.test_juror), to save grading it twice.
## Costs one grading for each option that brings the judge something new, usually none; the rest are ruled out
## without one. Meant for the pause after an edit, as the badge is, not for every redraw.
static func that_count(g, model, root: String, graded: Dictionary = {}) -> Dictionary:
	var out: Dictionary = {}
	var noted: Array = model.auto_cards   # compiling writes the canvas's note of what it cited: put it back
	var plain: Dictionary = model.compile(root)
	for node_id in model.ancestors(root):
		var fields: Array = Needs.needed_fields(model, node_id)
		for choice in _unmade(model, node_id):
			for option in choice.options:
				var tried: Dictionary = _with(model, root, node_id, option)
				if not _reaches_judge(model.view, plain, tried):
					continue
				if graded.is_empty():
					graded = Canvas.test_juror(g, plain)
				if _changes(graded, Canvas.test_juror(g, tried)):
					fields.append_array(choice.fields)
					break
		if not fields.is_empty():
			out[node_id] = fields
	model.auto_cards = noted
	return out


## The claims that can say why `person` was out on `night`, from everything on the player's board: their claim
## of a gift that walks, or of an Unrequited love covering that night. The menu offers these alone: any other
## claim left the case ungradable ("Activity citations need an included walking-role…").
static func outing_claims(view: Dictionary, person: String, night: int) -> Array:
	return view.get("cards", []).filter(func(c):
		if c.get("kind", "") == "claim":
			return not Graph.valid_citation(view, {"citations": {"%s:%d" % [person, night]: c.id}}, person, night).is_empty()
		if c.get("kind", "") != "secret_claim" or str(c.get("subject", "")) != person or str(c.get("data", {}).get("secret_kind", "")) != "unrequited":
			return false
		var applies: Dictionary = c.get("applies", {})
		return bool(view.get("live_activity", false)) and night >= int(applies.get("from", 0)) and night <= int(applies.get("through", 99)))


## The choices open on one canvas card, each {"fields": its field ids, "options": what each would write on the
## card ({"answers"|"reasons"|"citations": {key: value}})}. The picks that only record the player's theory (who
## a reading means, which role is in play) aren't here: the judge doesn't read them.
static func _unmade(model, node_id: String) -> Array:
	var node: Dictionary = model.nodes.get(node_id, {})
	if node.get("kind", "") != "evidence":
		return []
	var card: Dictionary = Solver.card_by_id(model.view, str(node.get("card", "")))
	var out: Array = []
	var night: int = int(card.get("night", -1))
	var role: String = str(card.get("role", ""))
	var kind: String = str(card.get("kind", ""))
	# Why was this person out?
	var seen: Array = []
	if kind == "sighting" and night >= 0:
		seen = card.get("subjects", [card.get("subject", "")])
	elif kind == "report" and role == "nightwatch" and not card.get("duty_only", false):
		seen = card.get("data", {}).get("seen", [])
	for person in seen:
		var key: String = "%s:%d" % [person, night]
		if str(node.get("reasons", {}).get(key, "unexplained")) != "unexplained":
			continue
		var options: Array = outing_claims(model.view, str(person), night).map(func(c):
			return {"reasons": {key: "gift" if c.kind == "claim" else "secret"}, "citations": {key: c.id}})
		if not options.is_empty():
			out.append({"fields": ["why:" + str(person)], "options": options})
	# Which of the Psychologist's two statements was false, then why.
	if kind == "report" and role == "psychologist" and str(card.get("data", {}).get("mode", "")) == "pair":
		var answer: Dictionary = node.get("answers", {}).get(card.id, {})
		var slot: String = str(answer.get("false_slot", ""))
		var write := func(changes: Dictionary) -> Dictionary: return {"answers": {card.id: answer.merged(changes, true)}}
		if slot == "":
			var picks: Array = [write.call({"false_slot": "both"})]
			for s in ["0", "1"]:
				for why in ["", "lying", "misled"]:
					picks.append(write.call({"false_slot": s} if why == "" else {"false_slot": s, "false_reason": why}))
			out.append({"fields": ["psych_pick:0", "psych_pick:1", "psych_pick:both"], "options": picks})
		elif slot != "both" and str(answer.get("false_reason", "")) == "":
			var whys: Array = ["lying", "misled"]
			if str(card.data.statements[int(slot)].get("kind", "")) == "sighting":
				whys = ["lying"]   # the card greys "misled" on a sighting
			out.append({"fields": whys.map(func(w): return "psych_why:" + w), "options": whys.map(func(w): return write.call({"false_reason": w}))})
	return out


## The case as it would compile with `option` written on the card. The canvas is left as it was.
static func _with(model, root: String, node_id: String, option: Dictionary) -> Dictionary:
	var node: Dictionary = model.nodes[node_id]
	var kept: Dictionary = {}
	for field in option:
		kept[field] = node.get(field, {})
		node[field] = kept[field].merged(option[field], true)
	var tried: Dictionary = model.compile(root)
	for field in kept:
		node[field] = kept[field]
	return tried


## Whether the judge would read anything new in `tried`: a card, a challenge, a statement set aside or a test.
## A claim made in public is weighed whether or not it's cited (PublicEvidence.claim_cards), so it isn't new.
static func _reaches_judge(view: Dictionary, plain: Dictionary, tried: Dictionary) -> bool:
	var a: Dictionary = Graph.compile_case(view, plain)
	var b: Dictionary = Graph.compile_case(view, tried)
	for field in ["reading_challenges", "quoted_cards", "test_factors"]:
		if a.get(field) != b.get(field):
			return true
	var cited: Array = a.cards.map(func(id): return Solver.card_by_id(view, id))
	var public: Array = PublicEvidence.claim_cards(view, cited).map(func(c): return "%s:%s" % [c.source, c.role])
	return b.cards.any(func(id):
		var card: Dictionary = Solver.card_by_id(view, id)
		return id not in a.cards and not (card.get("kind", "") == "claim" and "%s:%s" % [card.source, card.role] in public))


## Whether a grade really moved: another tier, or a tenth stronger or weaker (CaseWhy.SLIGHT_RATIO, below which a
## card counts as saying next to nothing).
static func _changes(before: Dictionary, after: Dictionary) -> bool:
	if not before.get("ready", false) or not after.get("ready", false):
		return false
	if before.get("category", "") != after.get("category", ""):
		return true
	return absf(log(maxf(float(after.get("lr", 1.0)), 1e-6) / maxf(float(before.get("lr", 1.0)), 1e-6))) >= log(Why.SLIGHT_RATIO)
