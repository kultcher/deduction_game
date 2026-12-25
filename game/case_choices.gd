## The choices on a case's cards that can matter and aren't made yet, for the Workshop's gold outline. Shown wherever
## a choice can matter, without checking that it would change this case (Michael, Dec 23, replacing "only where it
## would really change that case": trying each one froze the Workshop for seconds, and an outline that turns out not
## to matter asks little of the player). A choice no case's strength reads (who a reading means, which role is in
## play, which of the Psychologist's statements was false) isn't here: add it to `open_fields` when it comes to count.
extends RefCounted
const WatchReports = preload("res://workshop/watch_reports.gd")
const Needs = preload("res://workshop/case_assumptions.gd")
const Graph = preload("res://workshop/case_graph.gd")
const Solver = preload("res://workshop/solver.gd")

## {canvas card id: [the canvas's field ids still to choose]} for the case under premise `root`; cards with none
## are left out. Reads the canvas only, with no grading, so it's cheap enough for every edit.
static func that_count(model, root: String) -> Dictionary:
	var out: Dictionary = {}
	for node_id in model.ancestors(root):
		var fields: Array = open_fields(model, node_id)
		if not fields.is_empty():
			out[node_id] = fields
	return out


## One card's unmade choices: those the case can't be filed without (CaseAssumptions.needed_fields), and why each
## person seen out was out, where a claim on the player's board could explain that night (`outing_claims`).
static func open_fields(model, node_id: String) -> Array:
	var out: Array = Needs.needed_fields(model, node_id)
	var node: Dictionary = model.nodes.get(node_id, {})
	if node.get("kind", "") != "evidence":
		return out
	var card: Dictionary = Solver.card_by_id(model.view, str(node.get("card", "")))
	var night: int = int(card.get("night", -1))
	var seen: Array = []
	if card.get("kind", "") == "sighting" and night >= 0:
		seen = card.get("subjects", [card.get("subject", "")])
	elif WatchReports.is_watch(card) and not card.get("duty_only", false):
		seen = WatchReports.seen(card)
	for person in seen:
		if str(node.get("reasons", {}).get("%s:%d" % [person, night], "unexplained")) == "unexplained" and not outing_claims(model.view, str(person), night).is_empty():
			out.append("why:" + str(person))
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
