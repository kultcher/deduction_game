## Editable presentation graph. Layout never supplies evidence or increases its weight.
extends RefCounted
const WatchReports = preload("res://workshop/watch_reports.gd")
const Solver = preload("res://workshop/solver.gd")
const BurdenCase = preload("res://workshop/burden_case.gd")
const Graph = preload("res://workshop/case_graph.gd")
const C = preload("res://sim/content.gd")
const LampAnswer = preload("res://workshop/lamp_answer.gd")
const TraceSolver = preload("res://workshop/trace_solver.gd")
const LocationSolver = preload("res://workshop/location_solver.gd")
const PROFILE_FACETS = ["home_work", "haunts", "personality", "bonds"]
const PROFILE_FACET_NAMES = {"home_work": "Home & Work", "haunts": "Haunts", "personality": "Personality", "bonds": "Bonds"}
var view: Dictionary
var nodes: Dictionary = {}
var links: Array = []
var selected = ""
var version = 1
var serial = 0
## Whether answers can say "registered as Marked" (premises step 2: the live editor says
## Marked with a secret premise instead, and turns this off).
var marked_answers: bool = true

## Whether Marked is on the case's script (the view's world options; unknown keeps it), so a
## "registered as Marked" answer is never offered when it can't be true (reading_interpretation.md §2.1).
func marked_possible() -> bool:
	return "marked" in view.get("world_options", {}).get("modifiers", ["marked"])

## Marked answers, where the board allows them and the script has Marked.
func marked_answers_open() -> bool:
	return marked_answers and marked_possible()
## Claim cards the last compile() brought in by itself (premises step 2).
var auto_cards: Array = []
## Whether two contradicting cards stay separate, joined by a "contradicts" link (the live
## editor, premises step 2), instead of merging into one contradiction card (the fixture
## workshop).
var contradiction_links: bool = false
## One premise to a canvas (Workshop tabs; Michael, Dec 23). The editor turns it on once it has tabs. Then a second
## premise is refused, so premises can't support each other and no card is "given" one.
var one_premise: bool = false
const CARD_KINDS = ["evidence", "profile_info", "trace_chain", "whereabouts"]

## Whether another premise may go on this canvas.
func can_add_premise() -> bool:
	return not one_premise or not nodes.values().any(func(n): return n.kind == "premise")

func _init(public_view: Dictionary) -> void:
	view = public_view
	reset()

func reset() -> void:
	nodes.clear()
	links.clear()
	serial = 0
	version += 1
	var idx = 0
	for i in range(view.cards.size()):
		var card: Dictionary = view.cards[i]
		if card.get("profile_receipt", false):
			continue
		nodes["e:" + card.id] = {"id": "e:" + card.id, "kind": "evidence", "card": card.id,
			"at": [60.0 + (idx % 4) * 320.0, 400.0 + (idx / 4) * 300.0], "answers": {}, "reasons": {}, "citations": {}}
		idx += 1
	selected = add_premise(_default_target(), "evil", Vector2(540, 50))

func _default_target() -> String:
	return "constance" if view.people.any(func(p): return p.id == "constance") else view.people[0].id

## A premise with no person or claim yet: the player fills it in on the card.
## Premise types retired on Nov 20 (#416), as a board saved before then now reads them:
## "is a Minion" becomes "is evil" (the same person, a weaker claim the cards still argue),
## and "holds their claimed gift" becomes "is good" (Michael's merge). "These reports
## conflict" had no subject: it becomes an unclaimed premise, its cards and links kept, so
## the player picks the claim again. Filed cases on the board are history and stay as filed.
const RETIRED_PREMISES = {"minion": "evil", "role": "good"}

## Brings a saved board's retired premise types up to date (RETIRED_PREMISES). Returns how
## many premises changed. Run on every board read back from a save or an undo.
func migrate_retired_premises() -> int:
	var changed: int = 0
	for id in nodes:
		var n = nodes[id]
		if not n is Dictionary or n.get("kind") != "premise" or not n.get("conclusion") is Dictionary:
			continue
		var c: Dictionary = n.conclusion
		var t: String = str(c.get("type", ""))
		if RETIRED_PREMISES.has(t):
			c["type"] = RETIRED_PREMISES[t]
			c.erase("role")
			changed += 1
		elif t == "conflict":
			n["conclusion"] = {}
			n["draft"] = true
			n.erase("pick")
			changed += 1
	if changed > 0:
		version += 1
	return changed

func add_blank_premise(at: Vector2) -> String:
	var id: String = add_premise("", "support", at)
	if id == "":
		return ""
	nodes[id]["draft"] = true
	return id

## "" where the canvas already has its one premise (`one_premise`).
func add_premise(target: String, type: String, at: Vector2) -> String:
	if not can_add_premise():
		return ""
	serial += 1
	var id = "p:%d" % serial
	while nodes.has(id):
		serial += 1
		id = "p:%d" % serial
	nodes[id] = {"id": id, "kind": "premise", "at": [at.x, at.y], "positions": {},
		"conclusion": {} if type == "support" else new_conclusion(type, target, view.alignment_epoch)}
	version += 1
	return id

func _unlocked_facets(person: String) -> Dictionary:
	return view.get("profile_facets", {}).get(person, {})

func _resolve_profile_receipts(person: String, facets: Array) -> Array:
	var info: Dictionary = _unlocked_facets(person)
	var out: Array = []
	for f in PROFILE_FACETS:
		if f in facets and info.get(f, {}).get("unlocked", false):
			for rid in info[f].get("receipt_ids", []):
				if rid not in out:
					out.append(rid)
	return out

func add_profile_info(person: String, initial_facets: Array = ["home_work"], at: Vector2 = Vector2(200, 360)) -> String:
	if person == "" or not view.people.any(func(p): return p.id == person):
		person = _default_target()
	var info: Dictionary = _unlocked_facets(person)
	for key in nodes:
		var existing: Dictionary = nodes[key]
		if existing.kind == "profile_info" and existing.get("person", "") == person and not existing.has("merged"):
			var merged_facets: Array = existing.get("facets", []).duplicate()
			for f in initial_facets:
				if f in PROFILE_FACETS and (info.is_empty() or info.get(f, {}).get("unlocked", false)) and f not in merged_facets:
					merged_facets.append(f)
			if merged_facets.is_empty() and (info.is_empty() or info.get("home_work", {}).get("unlocked", false)):
				merged_facets.append("home_work")
			existing["facets"] = merged_facets
			existing["receipt_ids"] = _resolve_profile_receipts(person, merged_facets)
			selected = key
			version += 1
			return key
	var clean_facets: Array = []
	for f in initial_facets:
		if f in PROFILE_FACETS and (info.is_empty() or info.get(f, {}).get("unlocked", false)) and f not in clean_facets:
			clean_facets.append(f)
	if clean_facets.is_empty() and (info.is_empty() or info.get("home_work", {}).get("unlocked", false)):
		clean_facets.append("home_work")
	serial += 1
	var id = "pi:%d" % serial
	while nodes.has(id):
		serial += 1
		id = "pi:%d" % serial
	nodes[id] = {"id": id, "kind": "profile_info", "person": person, "facets": clean_facets,
		"receipt_ids": _resolve_profile_receipts(person, clean_facets), "at": [at.x, at.y]}
	selected = id
	version += 1
	return id

func set_profile_person(id: String, person: String) -> void:
	if not nodes.has(id) or nodes[id].kind != "profile_info" or not view.people.any(func(p): return p.id == person):
		return
	var node: Dictionary = nodes[id]
	node["person"] = person
	var info: Dictionary = _unlocked_facets(person)
	var kept: Array = node.get("facets", []).filter(func(f): return info.is_empty() or info.get(f, {}).get("unlocked", false))
	if kept.is_empty() and (info.is_empty() or info.get("home_work", {}).get("unlocked", false)):
		kept = ["home_work"]
	node["facets"] = kept
	node["receipt_ids"] = _resolve_profile_receipts(person, kept)
	selected = id
	version += 1

func toggle_profile_facet(id: String, facet: String) -> void:
	if not nodes.has(id) or nodes[id].kind != "profile_info" or facet not in PROFILE_FACETS:
		return
	var node: Dictionary = nodes[id]
	var info: Dictionary = _unlocked_facets(node.get("person", ""))
	if not info.is_empty() and not info.get(facet, {}).get("unlocked", false):
		return
	var facets: Array = node.get("facets", []).duplicate()
	if facet in facets:
		if facets.size() > 1:
			facets.erase(facet)
	else:
		facets.append(facet)
	node["facets"] = facets
	node["receipt_ids"] = _resolve_profile_receipts(node.get("person", ""), facets)
	selected = id
	version += 1

func sync_profile_node(id: String) -> void:
	if not nodes.has(id) or nodes[id].kind != "profile_info":
		return
	var node: Dictionary = nodes[id]
	node["receipt_ids"] = _resolve_profile_receipts(node.get("person", ""), node.get("facets", []))
	version += 1

func remove_profile_info(id: String) -> void:
	if not nodes.has(id) or nodes[id].kind != "profile_info":
		return
	links = links.filter(func(edge): return edge.from != id and edge.to != id)
	for node in nodes.values():
		if node.kind in ["contradiction", "modifier"]:
			node.prior_links = node.get("prior_links", []).filter(func(edge): return edge.from != id and edge.to != id)
	nodes.erase(id)
	if selected == id or not nodes.has(selected):
		var premises: Array = nodes.keys().filter(func(key): return nodes[key].kind == "premise")
		selected = premises[0] if not premises.is_empty() else (nodes.keys()[0] if not nodes.is_empty() else "")
	version += 1

func add_circumstantial_hub(at: Vector2 = Vector2(360, 260)) -> String:
	serial += 1
	var id = "ch:%d" % serial
	while nodes.has(id):
		serial += 1
		id = "ch:%d" % serial
	nodes[id] = {"id": id, "kind": "circumstantial", "at": [at.x, at.y]}
	selected = id
	version += 1
	return id

## A circumstantial card that already holds its evidence: `person`'s behaviour, toward `toward` ("" for
## anyone), as the ids of the original cards (Michael, Dec 22; playtest 32927). It compiles to exactly what
## linking those cards to it by hand would. One card for each person and whom it's toward: adding
## again replaces its cards.
func add_circumstantial_set(person: String, toward: String, receipt_ids: Array, at: Vector2 = Vector2(360, 260)) -> String:
	if receipt_ids.is_empty():
		return ""
	var id: String = ""
	for nid in nodes:
		if nodes[nid].kind == "circumstantial" and nodes[nid].get("person", "") == person and nodes[nid].get("toward", "") == toward:
			id = nid
	if id == "":
		id = add_circumstantial_hub(at)
		nodes[id]["person"] = person
		nodes[id]["toward"] = toward
	nodes[id]["receipt_ids"] = receipt_ids.duplicate()
	selected = id
	version += 1
	return id

func remove_circumstantial(id: String) -> void:
	if not nodes.has(id) or nodes[id].kind != "circumstantial":
		return
	links = links.filter(func(edge): return edge.from != id and edge.to != id)
	for node in nodes.values():
		if node.kind in ["contradiction", "modifier"]:
			node.prior_links = node.get("prior_links", []).filter(func(edge): return edge.from != id and edge.to != id)
	nodes.erase(id)
	if selected == id or not nodes.has(selected):
		var premises: Array = nodes.keys().filter(func(key): return nodes[key].kind == "premise")
		selected = premises[0] if not premises.is_empty() else (nodes.keys()[0] if not nodes.is_empty() else "")
	version += 1

func add_trace_chain(selected_by_night: Dictionary, at: Vector2 = Vector2(240, 320)) -> String:
	var bundle: Dictionary = TraceSolver.bundle_for_workshop(view, selected_by_night)
	if bundle.trace_ids.is_empty():
		return ""
	for key in nodes:
		var existing: Dictionary = nodes[key]
		if existing.kind == "trace_chain" and existing.get("selected_by_night", {}) == bundle.selected_by_night:
			existing["trace_ids"] = bundle.trace_ids
			existing["sibling_trace_ids"] = bundle.sibling_trace_ids
			existing["death_ids"] = bundle.death_ids
			existing["receipt_ids"] = bundle.receipt_ids
			existing["assessment"] = bundle.get("assessment", {})
			selected = key
			version += 1
			return key
	serial += 1
	var id = "tc:%d" % serial
	while nodes.has(id):
		serial += 1
		id = "tc:%d" % serial
	nodes[id] = {
		"id": id,
		"kind": "trace_chain",
		"selected_by_night": bundle.selected_by_night,
		"trace_ids": bundle.trace_ids,
		"sibling_trace_ids": bundle.sibling_trace_ids,
		"death_ids": bundle.death_ids,
		"receipt_ids": bundle.receipt_ids,
		"assessment": bundle.get("assessment", {}),
		"at": [at.x, at.y],
	}
	selected = id
	version += 1
	return id

func sync_trace_chain(id: String) -> void:
	if not nodes.has(id) or nodes[id].kind != "trace_chain":
		return
	var bundle: Dictionary = TraceSolver.bundle_for_workshop(view, nodes[id].get("selected_by_night", {}))
	if not bundle.trace_ids.is_empty():
		nodes[id]["selected_by_night"] = bundle.selected_by_night
		nodes[id]["trace_ids"] = bundle.trace_ids
		nodes[id]["sibling_trace_ids"] = bundle.sibling_trace_ids
		nodes[id]["death_ids"] = bundle.death_ids
		nodes[id]["receipt_ids"] = bundle.receipt_ids
		nodes[id]["assessment"] = bundle.get("assessment", {})
		version += 1

func remove_trace_chain(id: String) -> void:
	if not nodes.has(id) or nodes[id].kind != "trace_chain":
		return
	links = links.filter(func(edge): return edge.from != id and edge.to != id)
	for node in nodes.values():
		if node.kind in ["contradiction", "modifier"]:
			node.prior_links = node.get("prior_links", []).filter(func(edge): return edge.from != id and edge.to != id)
	nodes.erase(id)
	if selected == id or not nodes.has(selected):
		var premises: Array = nodes.keys().filter(func(key): return nodes[key].kind == "premise")
		selected = premises[0] if not premises.is_empty() else (nodes.keys()[0] if not nodes.is_empty() else "")
	version += 1

## A Whereabouts node (workshop/location_solver.gd): one question's answer, citing the day's
## log and the NPC reports that bear on it.
func add_whereabouts(question: Dictionary, at: Vector2 = Vector2(240, 320)) -> String:
	var res: Dictionary = LocationSolver.evaluate(view, question)
	if res.log_ids.is_empty() and res.report_ids.is_empty():
		return ""
	var qk: String = LocationSolver.key(question)
	for key in nodes:
		if nodes[key].kind == "whereabouts" and LocationSolver.key(nodes[key].question) == qk:
			_fill_whereabouts(key, res)
			selected = key
			version += 1
			return key
	serial += 1
	var id = "wh:%d" % serial
	while nodes.has(id):
		serial += 1
		id = "wh:%d" % serial
	nodes[id] = {"id": id, "kind": "whereabouts", "question": res.question, "at": [at.x, at.y]}
	_fill_whereabouts(id, res)
	selected = id
	version += 1
	return id

func _fill_whereabouts(id: String, res: Dictionary) -> void:
	nodes[id]["log_ids"] = res.log_ids.duplicate()
	nodes[id]["report_ids"] = res.report_ids.duplicate()
	nodes[id]["summary"] = {"fits": res.fits.duplicate(), "unknown": res.unknown.duplicate(), "ruled_out": res.ruled_out.duplicate()}

## Re-read the question against today's record (a later watch grows the day's log).
func sync_whereabouts(id: String) -> void:
	if not nodes.has(id) or nodes[id].kind != "whereabouts":
		return
	var res: Dictionary = LocationSolver.evaluate(view, nodes[id].question)
	if not res.log_ids.is_empty() or not res.report_ids.is_empty():
		_fill_whereabouts(id, res)
		version += 1

func remove_whereabouts(id: String) -> void:
	if not nodes.has(id) or nodes[id].kind != "whereabouts":
		return
	remove_trace_chain_like(id)

func remove_trace_chain_like(id: String) -> void:
	links = links.filter(func(edge): return edge.from != id and edge.to != id)
	for node in nodes.values():
		if node.kind in ["contradiction", "modifier"]:
			node.prior_links = node.get("prior_links", []).filter(func(edge): return edge.from != id and edge.to != id)
	nodes.erase(id)
	if selected == id or not nodes.has(selected):
		var premises: Array = nodes.keys().filter(func(key): return nodes[key].kind == "premise")
		selected = premises[0] if not premises.is_empty() else (nodes.keys()[0] if not nodes.is_empty() else "")
	version += 1

func hub_premise_targets(id: String, seen: Array = []) -> Array:
	if id in seen or not nodes.has(id):
		return []
	var visited: Array = seen + [id]
	var out: Array = []
	for edge in links:
		if edge.from != id or not nodes.has(edge.to):
			continue
		var dest: Dictionary = nodes[edge.to]
		if dest.kind == "premise" and not dest.get("draft", false) and not dest.get("conclusion", {}).is_empty():
			if edge.to not in out:
				out.append(edge.to)
		elif dest.kind in ["circumstantial", "premise"]:
			for p_id in hub_premise_targets(edge.to, visited):
				if p_id not in out:
					out.append(p_id)
	return out

## Everything that argues for `id`. `grounds`: for a challenge, only what backs it, so not by way of another challenge.
func ancestors(id: String, seen: Array = [], grounds: bool = false) -> Array:
	var result: Array = seen.duplicate()
	if id in result or not nodes.has(id) or (grounds and not seen.is_empty() and nodes[id].kind == "modifier"):
		return result
	result.append(id)
	for edge in links:
		if edge.kind == "contradicts" or _joins(edge):
			# A contradiction pulls in its other card, whichever one is in the case. So does the string
			# between a reading and its challenge: with the challenge's own string to the premise cut and the
			# reading linked there instead, the board still showed a suspected lie and the case filed it as
			# support (playtest 54667, case #174). And so does any string between two cards (_joins).
			if edge.to == id:
				result = ancestors(edge.from, result, grounds)
			elif edge.from == id:
				result = ancestors(edge.to, result, grounds)
		elif edge.to == id:
			result = ancestors(edge.from, result, grounds)
	for child in nodes[id].get("children", []):
		result = ancestors(child, result, grounds)
	return result

## Whether `edge` joins two cards, or a card and a challenge: each brings the other into the case, whichever way the string was drawn.
## Drawn out of the card tied to the premise, the other was silently left out (Michael, Dec 31; playtest 54238).
func _joins(edge: Dictionary) -> bool:
	return [edge.from, edge.to].all(func(id): return nodes.get(id, {}).get("kind", "") in CARD_KINDS + ["modifier"])

func _reaches(from: String, to: String, seen: Array = []) -> bool:
	if from == to:
		return true
	if from in seen:
		return false
	seen = seen + [from]
	return links.any(func(edge): return edge.kind != "contradicts" and edge.from == from and _reaches(edge.to, to, seen))

## Premises pass step 2: two contradicting cards stay on the canvas, joined by a
## "contradicts" link from the card that disproves to the card it contradicts (the
## dispute's preferred and challenged cards). The contradicted card is the one drawn red.
func contradiction_of(id: String) -> Dictionary:
	for edge in links:
		if edge.kind == "contradicts" and edge.to == id:
			return edge
	return {}

## The card that contradicts this one (or "").
func contradicted_by(id: String) -> String:
	return str(contradiction_of(id).get("from", ""))

func remove_contradiction(id: String) -> void:
	links = links.filter(func(edge): return not (edge.kind == "contradicts" and edge.to == id))
	version += 1

func connect_cards(from: String, to: String) -> String:
	if not nodes.has(from) or not nodes.has(to) or from == to or nodes[from].has("merged") or nodes[to].has("merged"):
		return "Choose two different visible cards."
	var given: bool = false
	if nodes[from].kind == "premise" and nodes[to].kind != "premise":
		# Premise -> card on a card that already argues another premise: "this card's line
		# runs through that premise" (triage 5.1, Michael Nov 13, the cheap version). The
		# premise and its evidence go into the root's evidence with the card, and the link
		# is drawn "given <premise>". On a card that argues nothing yet, the drag means the
		# card supports the premise, as before.
		var card_id: String = to
		var premise_id: String = from
		given = links.any(func(edge): return edge.from == card_id and edge.kind in ["supports", "given"] and nodes.has(edge.to) and nodes[edge.to].kind == "premise" and edge.to != premise_id)
		if not given:
			var swap = from
			from = to
			to = swap
	elif nodes[from].kind == "circumstantial" and nodes[to].kind in ["evidence", "profile_info", "trace_chain", "whereabouts", "contradiction", "modifier"]:
		var swap_c = from
		from = to
		to = swap_c
	elif nodes[from].kind == "modifier" and nodes[to].kind in CARD_KINDS:
		# Always the reading into its challenge, as add_modifier ties them, and any other card into it as its grounds (Michael, Dec 31).
		var swap_m = from
		from = to
		to = swap_m
	elif nodes[from].kind in CARD_KINDS and nodes[to].kind in CARD_KINDS:
		# Two cards are joined whichever way the string was drawn (Michael, Dec 31; playtest 54238). A walker's claim always explains the outing.
		# One that would close a circle is kept the other way round, which means the same.
		var turn: bool = _gift_link(nodes[to], nodes[from]) and not _gift_link(nodes[from], nodes[to])
		if turn and not _reaches(from, to) or not turn and _reaches(to, from):
			var swap_e = from
			from = to
			to = swap_e
	var a: Dictionary = nodes[from]
	var b: Dictionary = nodes[to]
	if a.kind == "evidence" and b.kind == "evidence":
		for pair in [[[a, from], [b, to]], [[b, to], [a, from]]]:
			var dispute = {"reports": [pair[0][0].card, pair[1][0].card], "challenged": pair[0][0].card, "preferred": pair[1][0].card}
			if Graph.valid_dispute(view, dispute) and not contradiction_links:
				_merge(from, to, dispute)
				return ""
			if Graph.valid_dispute(view, dispute):
				var challenged_id: String = pair[0][1]
				var preferred_id: String = pair[1][1]
				if links.any(func(edge): return edge.kind == "contradicts" and edge.to == challenged_id and edge.from == preferred_id):
					return "These cards are already linked."
				links.append({"from": preferred_id, "to": challenged_id, "kind": "contradicts", "dispute": dispute})
				selected = challenged_id
				version += 1
				return ""
	if links.any(func(edge): return edge.from == from and edge.to == to or _joins(edge) and edge.from == to and edge.to == from):
		return "These cards are already linked."
	if _reaches(to, from):
		return "That link would create a circular argument."
	var relation = "supports"
	if a.kind in CARD_KINDS and b.kind in CARD_KINDS:
		relation = "read_together"
	if not outing_ends({"from": from, "to": to}).is_empty():
		relation = "explains_outing"
	if given:
		relation = "given"
	links.append({"from": from, "to": to, "kind": relation})
	version += 1
	return ""

## The two sides of a Medium's relay, as the player reads them (Michael, Nov 17; without a
## closing full stop, like the other challenge entries). Keyed by
## ReadingChallenges.RELAY_ATTRIBUTIONS.
const RELAY_SIDE_TEXT = {"transmission": "The Medium lied or their gift failed", "original": "The dead person lied or was misled"}

## A challenge on a reading. A Medium's relay must also name its side (attribution:
## "transmission" or "original"; ReadingChallenges.RELAY_ATTRIBUTIONS), and the passing-on
## takes only a lie or a failed gift (TRANSMISSION_MODES).
func add_modifier(id: String, mode: String, attribution: String = "") -> String:
	if not nodes.has(id) or nodes[id].kind != "evidence":
		return "Select a reading card."
	var report = Solver.card_by_id(view, nodes[id].card)
	var RC = preload("res://workshop/reading_challenges.gd")
	if report.has("relay_source"):
		# No default side: an unnamed one would quietly blame a speaker (test_roles_dead).
		if attribution not in RC.RELAY_ATTRIBUTIONS or (attribution == "transmission" and mode not in RC.TRANSMISSION_MODES):
			return "Say which side of the relay you're challenging: the Medium's passing-on (a lie or a failed gift) or the dead person's original reading."
	else:
		attribution = ""
	if report.kind != "report" or report.get("testimony_only", false) or mode not in RC.MODES:
		return "This card can't be challenged that way."
	# Mistaken needs a cause the script allows that could have fooled this gift (Nov 18).
	if RC.canonical(mode) == RC.HONEST and not RC.honest_allowed(view, report, attribution):
		return "Nothing in this town could have fooled that gift."
	if mode == "delusional" and not RC.delusion_possible(view):
		return "No one in this town can be Delusional."
	if mode == "delusional" and not RC.delusional_allowed(view, report):
		return "Nothing in this town could have fooled that gift."
	for node in nodes.values():
		if node.kind == "modifier" and node.card == report.id:
			node.mode = mode
			if attribution != "":
				node["attribution"] = attribution
			# Challenging the reading again ties a challenge that had been cut loose back to it.
			if not links.any(func(e): return e.from in [id, node.id] and e.to in [id, node.id]) and not _reaches(node.id, id):
				links.append({"from": id, "to": node.id, "kind": "supports"})
			selected = node.id
			version += 1
			return ""
	serial += 1
	var key = "m:%d" % serial
	while nodes.has(key):
		serial += 1
		key = "m:%d" % serial
	var prior: Array = links.filter(func(e): return e.from == id).duplicate(true)
	for edge in links:
		if edge.from == id:
			edge.from = key
	nodes[key] = {"id": key, "kind": "modifier", "card": report.id, "mode": mode,
		"at": [nodes[id].at[0] + 320, nodes[id].at[1]], "prior_links": prior}
	if attribution != "":
		nodes[key]["attribution"] = attribution
	links.append({"from": id, "to": key, "kind": "supports"})
	selected = key
	version += 1
	return ""

func remove_modifier(id: String) -> void:
	if not nodes.has(id) or nodes[id].kind != "modifier":
		return
	var reading: String = "e:" + nodes[id].card
	var incoming: Array = links.filter(func(e): return e.to == id).map(func(e): return e.from)
	var outgoing: Array = links.filter(func(e): return e.from == id)
	if reading not in incoming:   # its own string was cut, or tied the other way round
		incoming.append(reading)
	links = links.filter(func(e): return e.from != id and e.to != id)
	nodes.erase(id)
	for source in incoming:
		for edge in outgoing:
			# The reading gets its own strings back as they were: a contradiction is still one, and only the
			# reading's (its grounds never disputed that card).
			var disputes: bool = edge.kind == "contradicts"
			if source == edge.to or (disputes and source != reading) or links.any(func(e): return e.from == source and e.to == edge.to and (e.kind == "contradicts") == disputes):
				continue
			if not disputes and _reaches(edge.to, source):
				continue
			var back: Dictionary = edge.duplicate(true) if source == reading else {"to": edge.to, "kind": "supports"}
			back["from"] = source
			links.append(back)
	selected = reading
	version += 1

## Premises pass step 2: an outing explained by a gift (or a private errand) needs the
## person's claim in the case. When no claim is chosen, use the one on the board that
## covers that night, and bring its card into the case: no hunting for it. The citation
## "none" means the player declined that claim (the answer window's "No supporting claim").
## Added cards are listed in the model's `auto_cards` (not the case: the assessment
## rejects keys it doesn't know) so the editor can say so.
func _auto_citations(result: Dictionary) -> void:
	auto_cards = []
	for key in result.reasons.keys():
		var reason: String = str(result.reasons[key])
		if reason not in ["gift", "secret"]:
			continue
		var parts: PackedStringArray = str(key).split(":")
		if parts.size() != 2 or not parts[1].is_valid_int():
			continue
		var person: String = parts[0]
		var night: int = int(parts[1])
		var chosen: String = str(result.citations.get(key, ""))
		if chosen == "none":
			result.citations.erase(key)
			continue
		if chosen == "":
			for card in view.get("cards", []):
				if reason == "gift" and card.get("kind", "") == "claim":
					var probe: Dictionary = {"citations": {key: card.id}}
					if not Graph.valid_citation(view, probe, person, night).is_empty():
						chosen = card.id
						break
				elif reason == "secret" and card.get("kind", "") == "secret_claim" and card.get("subject", "") == person and str(card.get("data", {}).get("secret_kind", "")) == "unrequited":
					var applies: Dictionary = card.get("applies", {})
					if night >= int(applies.get("from", 0)) and night <= int(applies.get("through", 99)):
						chosen = card.id
						break
			if chosen == "":
				continue
			result.citations[key] = chosen
		if chosen not in result.cards:
			result.cards.append(chosen)
			auto_cards.append(chosen)

func _gift_link(a: Dictionary, b: Dictionary) -> bool:
	return not _gift_observations(a, b).is_empty()

## The two ends of a string between a walker's claim and an outing it could explain, the claim first, or []. It's kept the other way round where
## other strings already lead from the sighting to the claim, and explains it just the same (Codex on #1765).
func outing_ends(edge: Dictionary) -> Array:
	for ends in [[edge.from, edge.to], [edge.to, edge.from]]:
		if _gift_link(nodes[ends[0]], nodes[ends[1]]):
			return ends
	return []

## A composite keeps the original sighting's identity for gift explanations.
## The same resolution is used when connecting, compiling and restoring its edge.
func _gift_observations(a: Dictionary, b: Dictionary) -> Array:
	if a.kind != "evidence":
		return []
	var claim = Solver.card_by_id(view, a.card)
	if claim.get("kind", "") != "claim":
		return []
	var candidates: Array = b.children.map(func(id): return nodes[id]) if b.kind == "contradiction" else [b]
	var result: Array = []
	for node in candidates:
		if node.kind != "evidence":
			continue
		var observation = Solver.card_by_id(view, node.card)
		var night: int = observation.get("night", -1)
		if night < 1 or not (observation.kind == "sighting" or WatchReports.is_watch(observation)):
			continue
		var choices = {"citations": {"%s:%d" % [claim.subject, night]: claim.id}}
		if claim.subject in (WatchReports.seen(observation) if WatchReports.is_watch(observation) else observation.get("subjects", [observation.get("subject", "")])) and not Graph.valid_citation(view, choices, claim.subject, night).is_empty():
			result.append(observation)
	return result


func _merge(a: String, b: String, dispute: Dictionary) -> void:
	serial += 1
	var id = "c:%d" % serial
	while nodes.has(id):
		serial += 1
		id = "c:%d" % serial
	var x = (float(nodes[a].at[0]) + float(nodes[b].at[0])) / 2.0
	var y = (float(nodes[a].at[1]) + float(nodes[b].at[1])) / 2.0
	var prior: Array = links.filter(func(edge): return edge.from in [a, b] or edge.to in [a, b]).duplicate(true)
	links = links.filter(func(edge): return edge.from not in [a, b] and edge.to not in [a, b])
	nodes[id] = {"id": id, "kind": "contradiction", "at": [x, y], "children": [a, b], "dispute": dispute, "prior_links": prior}
	nodes[a]["merged"] = id
	nodes[b]["merged"] = id
	var linked_premise = ""
	for edge in prior:
		var source: String = id if edge.from in [a, b] else edge.from
		var destination: String = id if edge.to in [a, b] else edge.to
		if source == destination:
			continue
		# A "given" link (premise -> card, triage 5.1) keeps its direction and kind onto the
		# merged card; any other premise -> card edge is read as the card supporting it.
		var given: bool = edge.get("kind", "") == "given"
		if not given and nodes.get(source, {}).get("kind", "") == "premise" and nodes.get(destination, {}).get("kind", "") != "premise":
			var swap = source
			source = destination
			destination = swap
		var kind: String = "given" if given else ("supports" if (source == id or destination == id) and (nodes.get(source, {}).get("kind", "") == "premise" or nodes.get(destination, {}).get("kind", "") == "premise") else edge.kind)
		if not _reaches(destination, source) and not links.any(func(e): return e.from == source and e.to == destination):
			links.append({"from": source, "to": destination, "kind": kind})
			if source == id and nodes.get(destination, {}).get("kind", "") == "premise" and linked_premise == "":
				linked_premise = destination
	selected = linked_premise if linked_premise != "" else id
	version += 1

func unmerge(id: String) -> void:
	if not nodes.has(id) or nodes[id].kind != "contradiction":
		return
	var group: Dictionary = nodes[id]
	var incoming: Array = links.filter(func(edge): return edge.to == id)
	var outgoing: Array = links.filter(func(edge): return edge.from == id)
	links = links.filter(func(edge): return edge.from != id and edge.to != id)
	for child in group.children:
		nodes[child].erase("merged")
	nodes.erase(id)
	for edge in group.prior_links:
		if nodes.has(edge.from) and nodes.has(edge.to) and not links.has(edge):
			links.append(edge)
	# Retain incoming links added after the merge as well as the original links.
	for edge in incoming:
		for child in group.children:
			if edge.kind == "explains_outing" and outing_ends({"from": edge.from, "to": child}).is_empty():
				continue
			if not _reaches(child, edge.from) and not links.any(func(e): return e.from == edge.from and e.to == child):
				links.append({"from": edge.from, "to": child, "kind": edge.kind})
	for edge in outgoing:
		for child in group.children:
			if not links.any(func(e): return e.from == child and e.to == edge.to):
				links.append({"from": child, "to": edge.to, "kind": "supports"})
	selected = group.children[0]
	version += 1

## A contradiction whose observation is a gift report (a claim, not something you saw)
## can be read the other way: the report is the false one. True when that's on offer.
## `id` is the contradicted card (premises step 2) or, for drafts from before, the merged
## contradiction node.
func report_doubtable(id: String) -> bool:
	if not nodes.has(id):
		return false
	var dispute: Dictionary = nodes[id].get("dispute", {}) if nodes[id].kind == "contradiction" else contradiction_of(id).get("dispute", {})
	if dispute.is_empty():
		return false
	var report = Solver.card_by_id(view, dispute.preferred)
	return report.get("kind", "") == "report" and not report.has("relay_source") and not report.get("testimony_only", false)

## The other explanation for an alibi against a gift report: the report is false. The
## contradiction turns around: the link goes, the report gets a "suspected lie" with the
## alibi as its grounds, and the report is now the challenged card. Returns "" or why not.
func doubt_report(id: String) -> String:
	if not report_doubtable(id):
		return "Only a gift report can be doubted this way."
	if nodes[id].kind != "contradiction":
		var report_node: String = contradicted_by(id)
		# The contradiction may have been the report's only way into the case (only the
		# alibi was linked to the premise). Give the report the alibi's links before the
		# challenge takes them over, so compiling the premise still brings the report and
		# its suspected lie (Codex review of PR #93).
		# The string between the report and its own challenge leads nowhere (stand-in review of #1538).
		var both: Array = nodes.keys().filter(func(k): return nodes[k].get("card", "") == nodes[report_node].card and nodes[k].kind in ["evidence", "modifier"])
		var report_in_case: bool = links.any(func(edge): return edge.kind != "contradicts" and edge.from in both and edge.to not in both)
		var alibi_out: Array = links.filter(func(edge): return edge.kind != "contradicts" and edge.from == id).duplicate(true)
		remove_contradiction(id)
		if not report_in_case:
			for edge in alibi_out:
				if edge.to not in both and not links.any(func(e): return e.from == report_node and e.to == edge.to):
					links.append({"from": report_node, "to": edge.to, "kind": edge.kind})
		if nodes[report_node].kind == "modifier":   # already challenged: the contradiction hangs off the challenge
			report_node = "e:" + nodes[report_node].card
		var why: String = add_modifier(report_node, "lying")
		if why == "":
			var challenge: String = selected
			if not links.any(func(edge): return edge.from == id and edge.to == challenge):
				links.append({"from": id, "to": challenge, "kind": "supports"})
		return why
	var preferred: String = nodes[id].dispute.preferred
	var report_node = ""
	for child in nodes[id].children:
		if nodes[child].card == preferred:
			report_node = child
	unmerge(id)
	return add_modifier(report_node, "lying")

func unlink(from: String, to: String) -> void:
	links = links.filter(func(edge): return edge.from != from or edge.to != to)
	version += 1

## Take an evidence card off the canvas, with its modifiers and links. The original
## card stays on the case board; only this canvas copy goes.
func remove_evidence(id: String) -> void:
	if not nodes.has(id) or nodes[id].kind != "evidence" or nodes[id].has("merged"):
		return
	for key in nodes.keys().filter(func(k): return nodes[k].kind == "modifier" and nodes[k].card == nodes[id].card):
		remove_modifier(key)
	links = links.filter(func(edge): return edge.from != id and edge.to != id)
	for node in nodes.values():
		if node.kind in ["contradiction", "modifier"]:
			node.prior_links = node.get("prior_links", []).filter(func(edge): return edge.from != id and edge.to != id)
	nodes.erase(id)
	if selected == id or not nodes.has(selected):
		var premises: Array = nodes.keys().filter(func(key): return nodes[key].kind == "premise")
		selected = premises[0] if not premises.is_empty() else (nodes.keys()[0] if not nodes.is_empty() else "")
	version += 1

func remove_premise(id: String) -> void:
	if not nodes.has(id) or nodes[id].kind != "premise":
		return
	links = links.filter(func(edge): return edge.from != id and edge.to != id)
	nodes.erase(id)
	for node in nodes.values():
		if node.kind == "contradiction":
			node.prior_links = node.prior_links.filter(func(edge): return edge.from != id and edge.to != id)
	var remaining: Array = nodes.keys().filter(func(key): return nodes[key].kind == "premise" and not nodes[key].conclusion.is_empty())
	selected = add_blank_premise(Vector2(540, 50)) if remaining.is_empty() else remaining[0]
	version += 1

func compile(root: String, include_arguments: bool = true) -> Dictionary:
	var result = Solver.empty_case()
	result.version = version
	if not nodes.has(root) or nodes[root].kind != "premise" or nodes[root].conclusion.is_empty():
		return result
	result.conclusion = nodes[root].conclusion.duplicate(true)
	result.faults = nodes[root].get("faults", {}).duplicate(true)
	var all = ancestors(root)
	var direct: Array = []
	for edge in links:
		if edge.to != root:
			continue
		if nodes[edge.from].kind == "premise":
			var branch = ancestors(edge.from)
			var line = {"id": edge.from, "label": title(edge.from), "relation": "supports", "cards": _evidence(branch), "positions": {}, "answers": {}}
			if not nodes[edge.from].conclusion.is_empty():
				line["conclusion"] = nodes[edge.from].conclusion.duplicate(true)
			result.lines.append(line)
		else:
			direct.append_array(ancestors(edge.from))
	if not direct.is_empty():
		var direct_line: Dictionary = {"id": "direct", "label": "Direct supporting evidence", "relation": "supports", "cards": _evidence(direct), "positions": {}, "answers": {}}
		result.lines.append(direct_line)
	result.cards = _evidence(all)
	for id in all:
		var node: Dictionary = nodes[id]
		if node.kind == "evidence":
			_add_choices(result, node)
		elif node.kind == "contradiction":
			result.disputes.append(node.dispute.duplicate(true))  # drafts from before step 2
		elif node.kind == "modifier":  # mode "" (nothing chosen) is kept: it blocks filing (WorkshopCanvas.status)
			result.reading_challenges[node.card] = {"mode": node.mode, "supports": _evidence(ancestors(id, [], true)).filter(func(card): return card != node.card)}
			if node.has("attribution"):
				result.reading_challenges[node.card]["attribution"] = node.attribution
			if "e:" + node.card not in all and nodes.has("e:" + node.card):
				_add_choices(result, nodes["e:" + node.card])   # its string is cut, but the challenge brings the reading
	for edge in links:
		if edge.kind == "contradicts" and edge.from in all and edge.to in all and not result.disputes.has(edge.dispute):
			result.disputes.append(edge.dispute.duplicate(true))
	for edge in links:
		if edge.kind == "explains_outing" and edge.from in all and edge.to in all:
			var ends: Array = outing_ends(edge)
			if ends.is_empty():
				continue
			var claim = Solver.card_by_id(view, nodes[ends[0]].card)
			for observation in _gift_observations(nodes[ends[0]], nodes[ends[1]]):
				var key = "%s:%d" % [claim.subject, observation.night]
				if not result.reasons.has(key):
					result.reasons[key] = "gift"
					result.citations[key] = claim.id
	_auto_citations(result)
	var hub_entries: Array = []
	for id in all:
		if nodes[id].kind == "circumstantial":
			var hub_cards: Array = _evidence(ancestors(id))
			var prem_ids: Array = hub_premise_targets(id).filter(func(pid): return pid in all)
			if prem_ids.is_empty():
				prem_ids = [root]
			for pid in prem_ids:
				var pconc: Dictionary = nodes[pid].get("conclusion", {})
				hub_entries.append({
					"id": id,
					"premise": pid,
					"target": pconc.get("target", ""),
					"type": pconc.get("type", ""),
					"cards": hub_cards.duplicate(),
				})
	if not hub_entries.is_empty():
		hub_entries.sort_custom(func(a, b): return str(a.id) + ":" + str(a.premise) < str(b.id) + ":" + str(b.premise))
		result["circumstantial"] = hub_entries
	var trace_assessments: Array = []
	var seen_digests: Dictionary = {}
	for id in all:
		if nodes[id].kind == "trace_chain":
			var compiled_tc: Dictionary = TraceSolver.compile_assessment(view, nodes[id].get("selected_by_night", {}))
			var dig: String = str(compiled_tc.get("digest", ""))
			if dig != "" and not seen_digests.has(dig):
				seen_digests[dig] = true
				trace_assessments.append(compiled_tc)
	if not trace_assessments.is_empty():
		result["trace_assessments"] = trace_assessments
	if include_arguments:
		result["argument_root"] = root
		result["arguments"] = []
		for id in all:
			if nodes[id].kind != "premise" or nodes[id].conclusion.is_empty():
				continue
			var parents: Array = _argument_parents(id, all)
			parents.sort()
			var without = {}
			for parent in parents:
				without[parent] = _evidence(_ancestors_without(parent, id))
			result.arguments.append({"id": id, "label": title(id), "parents": parents, "without": without, "case": compile(id, false)})
		result.arguments.sort_custom(func(a, b): return a.id < b.id)
	return result

func _argument_parents(id: String, included: Array, seen: Array = []) -> Array:
	if id in seen:
		return []
	var visited = seen + [id]
	var result: Array = []
	for edge in _outward(id):
		if edge.to not in included:
			continue
		if nodes[edge.to].kind == "premise" and not nodes[edge.to].conclusion.is_empty():
			if edge.to not in result:
				result.append(edge.to)
		else:
			for parent in _argument_parents(edge.to, included, visited):
				if parent not in result:
					result.append(parent)
	return result

## What the player chose on evidence card `node`, into case `result`.
func _add_choices(result: Dictionary, node: Dictionary) -> void:
	# An answer picked and cleared again keeps empty lists; it's no answer, so the case is the same as
	# if the card were never touched. Counted as one, a listener could grant "your extra choices", and
	# the juror blame "your chosen explanation" (playtest 32927, case #92; Herald, Dec 23).
	for card_id in node.answers:
		if not answer_parts(node.answers[card_id]).is_empty():
			result.answers[card_id] = node.answers[card_id].duplicate(true)
	if not node.has("merged"):
		result.reasons.merge(node.reasons.duplicate(true), true)
		result.citations.merge(node.citations.duplicate(true), true)
	else:
		for key in node.reasons:
			var reason: String = node.reasons[key]
			var cited: String = node.citations.get(key, "")
			if reason == "evil" or (reason in ["gift", "secret"] and cited in result.cards):
				result.reasons[key] = reason
				if cited != "":
					result.citations[key] = cited
	result.faults = Graph.combine_faults(result.faults, node.get("faults", {}))

## The strings out of `id`, with what it's joined to leading back to it as well (see `ancestors`).
func _outward(id: String) -> Array:
	var out: Array = links.filter(func(edge): return edge.from == id)
	for edge in links:
		if edge.to == id and _joins(edge):
			out.append({"from": id, "to": edge.from, "kind": edge.kind})
	return out

func _ancestors_without(id: String, excluded: String, seen: Array = []) -> Array:
	if id == excluded or id in seen:
		return seen
	var result = seen + [id]
	for edge in links:
		if edge.to == id:
			result = _ancestors_without(edge.from, excluded, result)
		elif edge.from == id and _joins(edge):
			result = _ancestors_without(edge.to, excluded, result)
	for child in nodes[id].get("children", []):
		result = _ancestors_without(child, excluded, result)
	return result

func _evidence(ids: Array) -> Array:
	var result: Array = []
	for id in ids:
		# A challenge has its reading printed on it, so it brings that card even with the string between them cut:
		# a case that challenged a card it didn't hold couldn't be judged.
		if nodes[id].kind in ["evidence", "modifier"]:
			if nodes[id].card not in result:
				result.append(nodes[id].card)
		elif nodes[id].kind == "profile_info":
			for rid in nodes[id].get("receipt_ids", []):
				if rid not in result:
					result.append(rid)
		elif nodes[id].kind == "trace_chain":
			# Profile `receipt_ids` stay on the node for UI explanation/sync while the compiled
			# shared assessment supplies exact profile weights without 38-card case bloat.
			for field in ["trace_ids", "sibling_trace_ids", "death_ids"]:
				for tid in nodes[id].get(field, []):
					if tid not in result:
						result.append(tid)
		elif nodes[id].kind == "circumstantial":
			for cid in nodes[id].get("receipt_ids", []):
				if cid not in result:
					result.append(cid)
		elif nodes[id].kind == "whereabouts":
			for field in ["log_ids", "report_ids"]:
				for wid in nodes[id].get(field, []):
					if wid not in result:
						result.append(wid)
	result.sort()
	return result

## How each premise type reads after the person's name (the Workshop's claim menu).
## A hanged person's Demon premise (Michael, Nov 19): "was the Demon when hanged", offered
## only where a Scion is possible on the script, and never in the negative (a player who
## argued someone else was the Demon withdraws that case instead). The judge's rule is
## Solver.hanged_demon.
const HANGED_DEMON_TEXT = "was the Demon when hanged"
const HANGED_DEMON_HINT = "Argue they were the Demon when the town hanged them. A Scion may have risen in their place."

## The premise's words for this target: the past tense for a hanged person's Demon premise.
func premise_text(type: String, target: String) -> String:
	if type == "demon" and target != "" and not Solver.hanged_context(view, target).is_empty():
		return HANGED_DEMON_TEXT
	return PREMISE_TEXT.get(type, "is " + type)

## The menu's name for a premise: its type, or "holds" for "holds a Burden" (Michael, Dec 23), which is a
## "secret_mod" premise with "holds" set (workshop/burden_case.gd).
static func menu_type(conclusion: Dictionary) -> String:
	return "holds" if BurdenCase.is_holds(conclusion) else str(conclusion.get("type", ""))

## The conclusion a menu type makes about `target`.
static func new_conclusion(type: String, target: String, at: String) -> Dictionary:
	if type == "holds":
		return {"type": "secret_mod", "holds": true, "target": target, "at": at}
	return {"type": type, "target": target, "at": at}

## The burdens this town's script could deal, in the game's order.
func script_burdens() -> Array:
	var dealt: Array = view.get("world_options", {}).get("modifiers", [])
	return Solver.C.SECRET_MOD_LIST.filter(func(m): return m in dealt)

## Whether the type menu offers this premise for this target.
func premise_offered(type: String, target: String) -> bool:
	if type not in ["demon", "notdemon"] or target == "" or Solver.hanged_context(view, target).is_empty():
		return true
	if type == "notdemon":
		return false
	var minions: Array = view.get("script_minions", [])
	return minions.is_empty() or "scion" in minions

const PREMISE_TEXT = {"evil": "is evil", "suspicious": "is suspicious", "good": "is good", "marked": "is Marked",
	"demon": "is the Demon",
	"notdemon": "is not the Demon", "secret_mod": "carries a hidden burden", "holds": "holds a Burden", "turned": "was turned by the Revenant's curse",
	"notrole": "is bluffing their claimed gift", "lied": "lied about a reading", "truthful": "told the truth about a reading",
	"misled": "was misled by a reading", "unreliable": "gave an unreliable reading", "inconsistent": "has readings that don't fit together"}

func title(id: String) -> String:
	var node: Dictionary = nodes[id]
	if node.kind == "premise":
		if node.get("draft", false):
			return "New premise"
		if node.conclusion.is_empty():
			return "Supporting evidence"
		return "%s %s" % [Solver.person_name(view, node.conclusion.target), premise_text(menu_type(node.conclusion), str(node.conclusion.get("target", "")))]
	if node.kind == "contradiction":
		return "Contradicted home alibi"
	if node.kind == "modifier":
		var mode_title: String = {"misled": preload("res://workshop/reading_challenges.gd").HONEST_LABEL + " reading", "lying": "Suspected lie", "impaired": preload("res://workshop/reading_challenges.gd").HONEST_LABEL + " reading", "delusional": preload("res://workshop/reading_challenges.gd").HONEST_LABEL + ": " + preload("res://workshop/reading_challenges.gd").DELUSION_ALL_ALONG_LABEL.to_lower()}.get(node.mode, "")
		var side_title: String = RELAY_SIDE_TEXT.get(node.attribution, "") if node.has("attribution") else ""
		return " · ".join(PackedStringArray([mode_title, side_title].filter(func(s): return s != "")))
	if node.kind == "profile_info":
		return "%s's Profile" % Solver.person_name(view, node.get("person", ""))
	if node.kind == "circumstantial":
		if node.get("person", "") != "":
			var whose: String = Solver.person_name(view, node.person)
			return "%s · toward %s" % [whose, Solver.person_name(view, node.toward)] if node.get("toward", "") != "" else "%s's behaviour" % whose
		return "Circumstantial Evidence"
	if node.kind == "whereabouts":
		return "Whereabouts · " + LocationSolver.label(view, node.get("question", {}))
	if node.kind == "trace_chain":
		var n_cnt: int = node.get("selected_by_night", {}).keys().filter(func(k): return str(k) != TraceSolver.MARK).size()
		return "Trace Chain (%d night%s)" % [n_cnt, "" if n_cnt == 1 else "s"]
	var card = Solver.card_by_id(view, node.card)
	if card.has("medium_learned"):
		return C.role_name("medium")
	if card.has("relay_source"):
		return "Medium relay · " + (C.role_name(card.role) if card.get("role", "") != "" else card.kind.capitalize())
	if card.kind == "event":
		return "Public Martyr substitution" if card.get("event") == "martyr" else "Public death knell"
	return {"alibi": "Home alibi", "sighting": "Sighting", "claim": "Role claim"}.get(card.kind, C.role_name(card.role) if card.get("role", "") != "" else card.kind.capitalize())

func mockup() -> void:
	reset()
	var main: String = selected
	nodes[main].at = [600.0, 30.0]
	var hollis = add_premise("hollis", "evil", Vector2(250, 300))
	var suspicious = add_premise("constance", "suspicious", Vector2(1000, 300))
	for spec in [["survey", 80, 600], ["dowse", 420, 600], ["rumor", 250, 940], ["vigil1", 920, 620], ["alibi1", 1250, 620]]:
		nodes["e:" + spec[0]].at = [float(spec[1]), float(spec[2])]
	var spare = 0
	for id in nodes:
		if nodes[id].kind == "evidence" and nodes[id].card not in ["survey", "dowse", "rumor", "vigil1", "alibi1"]:
			nodes[id].at = [60.0 + (spare % 4) * 340.0, 1320.0 + (spare / 4) * 300.0]
			spare += 1
	for pair in [["e:rumor", "e:survey"], ["e:rumor", "e:dowse"], ["e:survey", hollis], ["e:dowse", hollis], [hollis, main], [suspicious, main]]:
		connect_cards(pair[0], pair[1])
	connect_cards("e:vigil1", "e:alibi1")
	var contradiction = selected
	nodes[contradiction].at = [1000.0, 650.0]
	connect_cards(contradiction, suspicious)
	selected = main

func export_data() -> Dictionary:
	return {"nodes": nodes.duplicate(true), "links": links.duplicate(true), "selected": selected, "version": version, "serial": serial}

func restore(value, session) -> String:
	if not value is Dictionary or not value.get("nodes") is Dictionary or value.nodes.size() > 48 or not value.get("links") is Array or value.links.size() > 160 or not value.get("selected") is String:
		return "Invalid canvas."
	for field in ["version", "serial"]:
		if not value.get(field) is float and not value.get(field) is int:
			return "Invalid canvas version."
		if not is_finite(float(value[field])) or float(value[field]) != float(int(value[field])) or value[field] < 1 or value[field] > 1000000:
			return "Invalid canvas version."
	var candidate = get_script().new(view)
	candidate.nodes = value.nodes.duplicate(true)
	candidate.links = []
	candidate.version = int(value.version)
	candidate.serial = int(value.serial)
	candidate.selected = value.selected
	candidate.migrate_retired_premises()
	var evidence: Array = []
	for id in candidate.nodes:
		var n = candidate.nodes[id]
		if not id is String or not n is Dictionary or n.get("id") != id or n.get("kind") not in ["evidence", "profile_info", "trace_chain", "whereabouts", "circumstantial", "premise", "contradiction", "modifier"] or not n.get("at") is Array or n.at.size() != 2 or not n.at.all(func(x): return (x is float or x is int) and is_finite(float(x)) and absf(float(x)) <= 100000):
			return "Invalid canvas card or position."
		if n.kind == "evidence":
			if not n.get("card") is String or n.card in evidence or Solver.card_by_id(view, n.card).is_empty() or not n.get("answers") is Dictionary or not n.get("reasons") is Dictionary or not n.get("citations") is Dictionary:
				return "Invalid evidence copy."
			evidence.append(n.card)
			var choices = Solver.empty_case()
			choices.conclusion = {"type": "evil", "target": candidate._default_target(), "at": view.alignment_epoch}
			choices.cards = [n.card]
			choices.answers = n.answers
			choices.reasons = n.reasons
			choices.citations = n.citations
			choices.faults = n.get("faults", {})
			if session.validate_case(choices) != "" or not n.answers.keys().all(func(key): return key == n.card):
				return "Invalid canvas answers."
		elif n.kind == "premise":
			if not n.get("conclusion") is Dictionary or not n.get("positions") is Dictionary:
				return "Invalid premise."
			var choices = Solver.empty_case()
			choices.conclusion = {"type": "evil", "target": candidate._default_target(), "at": view.alignment_epoch}
			choices.positions = n.positions
			if not n.conclusion.is_empty():
				choices.conclusion = n.conclusion
			if session.validate_case(choices) != "":
				return "Invalid premise choices."
		elif n.kind == "profile_info":
			if not n.get("person") is String or not view.people.any(func(p): return p.id == n.person) or not n.get("facets") is Array or not n.facets.all(func(f): return f in PROFILE_FACETS) or not n.get("receipt_ids") is Array or not n.receipt_ids.all(func(rid): return rid is String and not Solver.card_by_id(view, rid).is_empty()):
				return "Invalid profile info card."
		elif n.kind == "circumstantial":
			if n.keys().any(func(k): return k not in ["id", "kind", "at", "person", "toward", "receipt_ids"]):
				return "Invalid circumstantial hub."
			if n.has("person") and (not n.get("receipt_ids") is Array or not n.receipt_ids.all(func(cid): return cid is String and not Solver.card_by_id(view, cid).is_empty()) \
					or not [n.person, n.get("toward", "")].all(func(p): return p is String and (p == "" or view.people.any(func(q): return q.id == p)))):
				return "Invalid circumstantial set."
		elif n.kind == "trace_chain":
			if not n.get("selected_by_night") is Dictionary or not n.get("trace_ids") is Array or n.trace_ids.is_empty() or not n.get("sibling_trace_ids") is Array or not n.get("death_ids") is Array or not n.get("receipt_ids") is Array:
				return "Invalid trace chain."
			for arr_name in ["trace_ids", "sibling_trace_ids", "death_ids", "receipt_ids"]:
				if not n[arr_name].all(func(cid): return cid is String and not Solver.card_by_id(view, cid).is_empty()):
					return "Invalid trace chain receipt."
			if not n.get("assessment") is Dictionary or n.get("assessment", {}).is_empty():
				n["assessment"] = TraceSolver.compile_assessment(view, n.get("selected_by_night", {}))
		elif n.kind == "whereabouts":
			var q = n.get("question")
			if not q is Dictionary or str(q.get("kind", "")) not in ["kill", "silence", "place"] or not n.get("log_ids") is Array or not n.get("report_ids") is Array:
				return "Invalid whereabouts card."
			for arr_name in ["log_ids", "report_ids"]:
				if not n[arr_name].all(func(cid): return cid is String and not Solver.card_by_id(view, cid).is_empty()):
					return "Invalid whereabouts receipt."
		elif n.kind == "modifier":
			var RC = preload("res://workshop/reading_challenges.gd")
			var passed_on: Dictionary = Solver.card_by_id(view, str(n.get("card", "")))
			if passed_on.has("relay_source") and str(n.get("attribution", "")) == "transmission" and n.get("mode") is String and n.mode == "":
				continue  # moved to the Medium's side, nothing chosen yet
			var probe: Dictionary = {"mode": n.get("mode"), "supports": []}
			if n.has("attribution"):
				probe["attribution"] = n.attribution
			if not RC.valid(view, n.get("card", ""), probe):
				return "Invalid reading modifier."
		elif not Graph.valid_dispute(view, n.get("dispute")) or not n.get("children") is Array or n.children.size() != 2 or not n.get("prior_links") is Array or n.prior_links.size() > 160:
			return "Invalid contradiction provenance."
	for id in candidate.nodes:
		var n: Dictionary = candidate.nodes[id]
		if n.has("merged") and (not candidate.nodes.has(n.merged) or candidate.nodes[n.merged].kind != "contradiction" or id not in candidate.nodes[n.merged].children):
			return "Invalid merged card."
		if n.kind == "contradiction":
			if n.children[0] == n.children[1] or not n.children.all(func(child): return candidate.nodes.has(child) and candidate.nodes[child].kind == "evidence" and candidate.nodes[child].get("merged") == id) or n.children.map(func(child): return candidate.nodes[child].card).any(func(card): return card not in n.dispute.reports):
				return "Invalid contradiction roots."
			for edge in n.prior_links:
				if not edge is Dictionary or not candidate.nodes.has(edge.get("from")) or not candidate.nodes.has(edge.get("to")) or edge.get("kind") not in ["supports", "read_together", "explains_outing", "given"] or (edge.from not in n.children and edge.to not in n.children) or edge.from == edge.to:
					return "Invalid original contradiction links."
	for edge in value.links:
		if not edge is Dictionary or not candidate.nodes.has(edge.get("from")) or not candidate.nodes.has(edge.get("to")) or edge.get("kind") not in ["supports", "read_together", "explains_outing", "contradicts", "given"] or candidate.nodes[edge.from].has("merged") or candidate.nodes[edge.to].has("merged") or candidate._reaches(edge.to, edge.from):
			return "Invalid or circular canvas link."
		if edge.kind == "contradicts":
			var cd = edge.get("dispute")
			if not cd is Dictionary or not Graph.valid_dispute(candidate.view, cd) or candidate.nodes[edge.to].get("card", "") != cd.get("challenged", "") or candidate.nodes[edge.from].get("card", "") != cd.get("preferred", ""):
				return "Invalid contradiction link."
		if edge.kind == "explains_outing":
			if candidate.outing_ends(edge).is_empty():
				return "Invalid gift explanation."
		if edge.kind == "given" and (candidate.nodes[edge.from].kind != "premise" or candidate.nodes[edge.to].kind == "premise"):
			return "Invalid given link."  # premise -> card only (triage 5.1)
		candidate.links.append(edge.duplicate(true))
	if not candidate.nodes.has(candidate.selected):
		return "Invalid selected card."
	nodes = candidate.nodes
	links = candidate.links
	selected = candidate.selected
	version = candidate.version
	serial = candidate.serial
	return ""

## One click on an evidence card's answer, as a pure update of that card's answer:
## kind "pick" (a face), "block" / "resident" (Surveyor), "reg" (Seer registration).
## Dowser and Surveyor faces cycle ? -> registered -> registered as Marked -> ?.
func apply_answer(card: Dictionary, previous: Dictionary, kind: String, value: String) -> Dictionary:
	var answer: Dictionary = previous.duplicate(true)
	var positive: Array = answer.get("positive", []).duplicate()
	var marked: Array = answer.get("marked", []).duplicate()
	var role: String = card.get("role", "")
	var cdata: Dictionary = card.get("data", {}) if card.get("data", {}) is Dictionary else {}
	var is_parity_surv: bool = card.kind == "report" and role == "surveyor" and cdata.has("block")
	var count: int = 1
	if card.kind == "report":
		if is_parity_surv:
			var res_cnt: int = view.people.filter(func(p): return p.home == cdata.get("block", "")).size()
			count = 0 if bool(cdata.get("same", false)) else maxi(1, res_cnt - 1)
		elif role in ["dowser", "lamplighter", "surveyor"]:
			count = int(cdata.get("count", 0))
		elif role == "diviner":
			count = cdata.get("group", []).size() if bool(cdata.get("yes", false)) else 0
		elif role == "magistrate":
			count = 0 if bool(cdata.get("same", false)) else 1
		elif role == "augur":
			count = 1 if str(cdata.get("level", "")) == "hot" else 0
	match kind:
		"out":   # whom a Lamplighter counted, by role (LampAnswer)
			return LampAnswer.toggled(view, card, previous, value) if LampAnswer.asks(card) else answer
		"psych_pick":
			if card.kind == "report" and role == "psychologist" and str(cdata.get("mode", "")) == "pair":
				var cur_ps: String = str(answer.get("false_slot", ""))
				var next_ps: String = "" if (value == "" or cur_ps == value) else value
				if next_ps == "":
					answer.erase("false_slot")
					answer.erase("false_reason")
				else:
					answer["false_slot"] = next_ps
					if next_ps == "both":
						answer.erase("false_reason")
					elif str(answer.get("false_reason", "")) == "misled" and cdata.get("statements") is Array and cdata.statements.size() == 2:
						if str(cdata.statements[int(next_ps)].get("kind", "")) == "sighting":
							answer.erase("false_reason")
		"psych_why":
			if card.kind == "report" and role == "psychologist" and str(cdata.get("mode", "")) == "pair":
				var cur_slot_w: String = str(answer.get("false_slot", ""))
				if cur_slot_w in ["0", "1"]:
					var st_w: Dictionary = cdata.get("statements", [{}, {}])[int(cur_slot_w)]
					if not (value == "misled" and str(st_w.get("kind", "")) == "sighting"):
						if value == "" or str(answer.get("false_reason", "")) == value:
							answer.erase("false_reason")
						else:
							answer["false_reason"] = value
		"th_role":
			if card.kind == "town_hall" and value in card.get("data", {}).get("roles", []):
				if str(answer.get("in_play_role", "")) == value:
					answer.erase("in_play_role")
				else:
					answer["in_play_role"] = value
		"reg":
			if value != "marked" or marked_answers_open():
				answer["registration"] = value
		"pick":
			if (role in ["diviner", "dowser", "magistrate"] or is_parity_surv) and not marked_answers:
				if value in positive:
					positive.erase(value)
				elif positive.size() < count:
					positive.append(value)
				answer["slots"] = positive.duplicate()
			elif role in ["diviner", "dowser", "magistrate"] or is_parity_surv:
				# ? -> registered (evil or Marked) -> registered as Marked -> ?
				if value not in positive:
					if positive.size() < count:
						positive.append(value)
				elif value not in marked:
					marked = [value]
				else:
					positive.erase(value)
					marked.erase(value)
			elif value in positive:
				positive.erase(value)
			elif positive.size() < count:
				positive.append(value)
			elif count == 1:
				positive = [value]
			answer["slots"] = positive.duplicate()
		"block", "resident":
			var blocks: Array = answer.get("blocks", []).duplicate()
			var block: String = value
			if kind == "resident":
				for person in view.people:
					if person.id == value:
						block = person.home
			var residents: Array = view.people.filter(func(p): return p.home == block).map(func(p): return p.id)
			var used: int = blocks.size() + positive.size()
			if kind == "block":
				if block in blocks:
					blocks.erase(block)
				elif residents.any(func(p): return p in positive):
					for p in residents:
						positive.erase(p)
						marked.erase(p)
				elif used < count:
					blocks.append(block)
			elif value in positive:
				if value not in marked and marked_answers:
					marked = [value]
				else:
					positive.erase(value)
					marked.erase(value)
			else:
				var had_block: bool = block in blocks or residents.any(func(p): return p in positive)
				blocks.erase(block)
				for p in residents:
					positive.erase(p)
					marked.erase(p)
				if had_block or blocks.size() + positive.size() < count:
					positive.append(value)
			answer["blocks"] = blocks
			var keys: Array = C.BLOCKS.keys()
			if count == 4:
				answer["slots"] = keys.map(func(b): return ("block:" + b) if b in blocks else _first_of(positive, view.people.filter(func(p): return p.home == b).map(func(p): return p.id)))
			else:
				answer["slots"] = blocks.map(func(b): return "block:" + b) + positive
	marked = marked.filter(func(p): return p in positive)
	answer["positive"] = positive
	if marked.is_empty():
		answer.erase("marked")
	else:
		answer["marked"] = marked
	return answer


func _first_of(values: Array, candidates: Array) -> String:
	for v in values:
		if v in candidates:
			return v
	return ""


## Answers a case being filed reuses from an earlier filed case: an answer picked on a card
## stays on it, so the next case citing that card carries it (playtest 23973: a Dowser
## answer picked for case #38 rode along into #78). `filed` maps a case number (as a
## string) to the answers it was filed with; `same_case` lists the numbers that are this
## case (it and its earlier revisions), which never count. An answer counts only when it
## still chooses something. Returns [{card, answer, from}] with `from` the earliest other
## case filed with the same answer, in card order.
func carried_answers(answers: Dictionary, filed: Dictionary, same_case: Array) -> Array:
	var out: Array = []
	var earlier: Array = filed.keys().filter(func(k): return int(k) not in same_case)
	earlier.sort_custom(func(a, b): return int(a) < int(b))
	for card_id in answers:
		var answer = answers[card_id]
		if not (answer is Dictionary) or answer_parts(answer).is_empty():
			continue
		for k in earlier:
			if filed[k].get(card_id, {}) == answer:
				out.append({"card": card_id, "answer": answer, "from": int(k)})
				break
	return out


## What an answer chooses, in a few words each: people picked (and Marked), streets, a
## Seer registration, a role in play, a Psychologist statement and why. Empty when the
## answer chooses nothing (a cleared selection keeps empty lists).
func answer_parts(answer: Dictionary) -> Array:
	var parts: Array = []
	if not answer.get("out", []).is_empty():
		return [", ".join(PackedStringArray(answer.out.map(func(key): return LampAnswer.text(view, key))))]
	var people: Array = answer.get("positive", []).filter(func(p): return str(p) != "")
	if not people.is_empty():
		parts.append(", ".join(PackedStringArray(people.map(func(p): return Solver.person_name(view, str(p)) + (" (Marked)" if p in answer.get("marked", []) else "")))))
	var blocks: Array = answer.get("blocks", []).filter(func(b): return str(b) != "")
	if not blocks.is_empty():
		parts.append(", ".join(PackedStringArray(blocks.map(func(b): return C.block_name(str(b))))))
	var reg: String = str(answer.get("registration", ""))
	if reg != "":
		parts.append({"demon": "the Demon", "red_herring": "the Red Herring", "marked": "Marked"}.get(reg, reg.capitalize()))
	var in_play: String = str(answer.get("in_play_role", ""))
	if in_play != "":
		parts.append("the %s in play" % C.role_name(in_play))
	var slot: String = str(answer.get("false_slot", ""))
	if slot != "":
		var which: String = {"0": "the first statement false", "1": "the second statement false", "both": "both statements false"}.get(slot, "a statement false")
		# The reason in the chips' words, not its id (Steward, Nov 19).
		var why: String = {"lying": "source lied", "misled": "source misled"}.get(str(answer.get("false_reason", "")), "")
		parts.append(which + (" (%s)" % why if why != "" else ""))
	return parts


## A carried answer in a few words: "Kiran's Dowser reading (Bartholomew)".
func carried_answer_text(item: Dictionary) -> String:
	var card: Dictionary = Solver.card_by_id(view, item.card)
	var src: String = str(card.get("source", ""))
	var what: String = (C.role_name(card.role) + " reading") if card.get("role", "") != "" else {"alibi": "home alibi", "sighting": "sighting", "claim": "role claim"}.get(card.get("kind", ""), "card")
	var label: String = ("%s's %s" % [Solver.person_name(view, src), what]) if src != "" else what.capitalize()
	var parts: Array = answer_parts(item.answer)
	return label + (" (%s)" % "; ".join(PackedStringArray(parts)) if not parts.is_empty() else "")
