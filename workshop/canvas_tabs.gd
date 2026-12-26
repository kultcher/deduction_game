## Workshop tabs (Michael, Dec 23): one case per tab, one premise in each. Two pure functions over the canvas's saved
## form (CanvasModel.export_data), for the editor to open tabs from:
##   split    a canvas from before tabs, which could hold several premises, as one canvas each
##   rebuild  a plain canvas for a filed case whose own canvas wasn't kept
## Neither touches the canvas or case it's given.
extends RefCounted
const CanvasModel = preload("res://workshop/canvas_model.gd")
const Solver = preload("res://workshop/solver.gd")
const TraceSolver = preload("res://workshop/trace_solver.gd")

const ACCUSING = ["evil", "demon", "suspicious"]   # what a circumstantial card can argue (LiveAssessment.canvas_issues)


## One {"root": premise id, "canvas": saved canvas} for each premise of `canvas`, in the order they were made. Card
## and premise ids stay as they were, so whatever is kept by them (filed numbers, minimised cards) still applies.
## - A card linked to two premises is in both tabs.
## - A premise that supported another gets its own tab, and its cards are linked straight into the main one: the
##   badge and the town took the case the same either way (Quill, Dec 23).
## - Cards linked to no premise go in the first tab.
## - A claimless "supporting evidence" group makes no tab, and a blank premise only when something is on it.
static func split(view: Dictionary, canvas: Dictionary) -> Array:
	var model = _model(view, canvas)
	var premises: Array = model.nodes.keys().filter(func(id): return model.nodes[id].kind == "premise")
	var roots: Array = premises.filter(func(id): return _has_claim(model.nodes[id]))
	roots.append_array(premises.filter(func(id): return not _has_claim(model.nodes[id]) and model.nodes[id].get("draft", false) \
		and (not model.nodes[id].get("pick", {}).is_empty() or model.links.any(func(e): return e.to == id))))
	if roots.is_empty():
		roots = premises.filter(func(id): return model.nodes[id].get("draft", false)).slice(0, 1)
	if roots.is_empty():
		roots = [model.add_blank_premise(Vector2(540, 50))]
	roots.sort_custom(func(a, b): return model.nodes.keys().find(a) < model.nodes.keys().find(b))
	var placed: Dictionary = {}
	for root in roots:
		for id in model.ancestors(root):
			placed[id] = true
	var out: Array = []
	for root in roots:
		var ids: Array = model.ancestors(root)
		if root == roots[0]:
			ids.append_array(model.nodes.keys().filter(func(id): return not placed.has(id) and model.nodes[id].kind != "premise"))
		out.append({"root": root, "canvas": _tab(model, root, ids)})
	return out


## The canvas of one tab: the cards in `ids`, with every other premise among them taken out and what was linked to
## it linked to `root`.
static func _tab(model, root: String, ids: Array) -> Dictionary:
	var gone: Array = ids.filter(func(id): return id != root and model.nodes[id].kind == "premise")
	var links: Array = model.links.filter(func(e): return e.from in ids and e.to in ids and not (e.from in gone) and not (e.to in gone)).duplicate(true)
	for e in model.links:
		if not (e.to in gone) or not (e.from in ids) or e.from in gone:
			continue
		var hub: bool = model.nodes[e.from].kind == "circumstantial"
		if hub and not _hub_fits(model, e.to, root):
			continue   # it argues against someone else, so it stays with the premise it was made for
		for to in [root] if hub else _fed(model, e.to, root, ids, gone):
			if not links.any(func(x): return x.from == e.from and x.to == to):
				links.append({"from": e.from, "to": to, "kind": "supports" if to == root or model.nodes[to].kind == "modifier" or model.nodes[e.from].kind == "modifier" else "read_together"})
	# A card that argued only for the premise it was made for has nothing left to argue here.
	var kept: Array = ids.filter(func(id): return not (id in gone) and not (model.nodes[id].kind == "circumstantial" \
		and model.links.any(func(e): return e.from == id) and not links.any(func(e): return e.from == id)))
	links = links.filter(func(e): return e.from in kept and e.to in kept)
	var nodes: Dictionary = {}
	for id in model.nodes:   # in their first order
		if id in kept:
			nodes[id] = model.nodes[id].duplicate(true)
			if nodes[id].has("prior_links"):
				nodes[id].prior_links = nodes[id].prior_links.filter(func(e): return e.from in kept and e.to in kept)
	return {"nodes": nodes, "links": links, "selected": root, "version": model.version, "serial": model.serial}


## What removed premise `id` fed, for its cards to feed instead: the main premise, or the card or challenge it was
## "given" to, whose grounds they are (Codex on #1378). Through any other removed premise on the way.
static func _fed(model, id: String, root: String, ids: Array, gone: Array, seen: Array = []) -> Array:
	var out: Array = []
	for e in model.links:
		if e.from != id or not (e.to in ids) or e.to in seen:
			continue
		for to in _fed(model, e.to, root, ids, gone, seen + [id]) if e.to in gone else [e.to]:
			if to not in out:
				out.append(to)
	return out if not out.is_empty() else [root]


static func _has_claim(node: Dictionary) -> bool:
	return not node.get("draft", false) and not node.get("conclusion", {}).is_empty()


## Whether a circumstantial card made for premise `from` can argue `root` instead: the same person, accused.
static func _hub_fits(model, from: String, root: String) -> bool:
	var a: Dictionary = model.nodes[from].get("conclusion", {})
	var b: Dictionary = model.nodes[root].get("conclusion", {})
	return str(b.get("type", "")) in ACCUSING and (a.is_empty() or str(a.get("target", "")) == str(b.get("target", "")))


## {"root", "canvas", "missing": card ids no longer in `view`} for filed case `value` (a card's "workshop_case"): its
## premise, with its cards linked straight in. The answers, challenges, contradictions, Trace Chains and
## circumstantial cards are put back. What isn't kept with a filed case isn't: where things lay, which cards were
## grouped, and whom a circumstantial card was toward. A supporting premise's cards are linked in too.
static func rebuild(view: Dictionary, value: Dictionary) -> Dictionary:
	var model = _model(view, {})
	var conclusion: Dictionary = value.get("conclusion", {})
	var root: String = model.add_premise(str(conclusion.get("target", "")), str(conclusion.get("type", "evil")), Vector2(540, 50))
	model.nodes[root].conclusion = conclusion.duplicate(true)
	var chained: Array = []
	for chain in value.get("trace_assessments", []):
		var picked: Dictionary = {}
		for scene in chain.get("scenes", []):
			picked[str(int(scene.get("night", -1)))] = scene.get("lit", str(scene.get("selected_trace_id", "")))   # `lit`: both, where the player gave the Maniac a pair
		if str(chain.get("marked_maniac", "")) != "":
			picked[TraceSolver.MARK] = str(chain.marked_maniac)
		var id: String = model.add_trace_chain(picked, Vector2(120, 60 + 220 * chained.size()))
		if id != "":
			model.connect_cards(id, root)
			for field in ["trace_ids", "sibling_trace_ids", "death_ids"]:
				chained.append_array(model.nodes[id].get(field, []))
	# A circumstantial card adds a little of its own beside its evidence (Jury; Codex on #1378).
	var hubs: Array = []
	for entry in value.get("circumstantial", []):
		var ids: Array = entry.get("cards", []).filter(func(c): return not Solver.card_by_id(view, c).is_empty())
		if entry.get("id", "") in hubs or ids.is_empty() or str(entry.get("target", "")) != str(conclusion.get("target", "")) or str(conclusion.get("type", "")) not in ACCUSING:
			continue
		var hub: String = model.add_circumstantial_hub(Vector2(960, 60 + 160 * hubs.size()))
		model.nodes[hub].merge({"person": str(entry.target), "toward": "", "receipt_ids": ids})
		model.connect_cards(hub, root)
		hubs.append(entry.get("id", ""))
		chained.append_array(ids)
	# Not laid out again on their own, unless something was chosen on them.
	var chosen: Array = value.get("answers", {}).keys() + value.get("reading_challenges", {}).keys()
	for ch in value.get("reading_challenges", {}).values():
		chosen.append_array(ch.get("supports", []))
	for dispute in value.get("disputes", []):
		chosen.append_array([dispute.get("preferred", ""), dispute.get("challenged", "")])
	var missing: Array = []
	var laid: int = 0
	for card_id in value.get("cards", []):
		if Solver.card_by_id(view, card_id).is_empty():
			missing.append(card_id)
			continue
		if card_id in chained and card_id not in chosen and not value.get("reasons", {}).keys().any(func(k): return _saw(Solver.card_by_id(view, card_id), str(k))):
			continue
		var node: Dictionary = {"id": "e:" + card_id, "kind": "evidence", "card": card_id,
			"at": [60.0 + (laid % 4) * 320.0, 400.0 + (laid / 4) * 300.0], "answers": {}, "reasons": {}, "citations": {}}
		if value.get("answers", {}).has(card_id):
			node.answers[card_id] = value.answers[card_id].duplicate(true)
		for key in value.get("reasons", {}):   # "<person>:<night>", on each card that saw them out
			if _saw(Solver.card_by_id(view, card_id), str(key)):
				node.reasons[key] = value.reasons[key]
				if value.get("citations", {}).has(key):
					node.citations[key] = value.citations[key]
		model.nodes[node.id] = node
		laid += 1
	for card_id in value.get("reading_challenges", {}):
		var ch: Dictionary = value.reading_challenges[card_id]
		if not model.nodes.has("e:" + card_id):
			continue
		var refused: String = model.add_modifier("e:" + card_id, str(ch.get("mode", "")), str(ch.get("attribution", "")))
		if refused != "":
			continue
		var challenge: String = model.selected
		model.connect_cards(challenge, root)
		for ground in ch.get("supports", []):
			if model.nodes.has("e:" + ground):
				model.connect_cards("e:" + ground, challenge)
	for dispute in value.get("disputes", []):
		var from: String = "e:" + str(dispute.get("preferred", ""))
		var to: String = "e:" + str(dispute.get("challenged", ""))
		if model.nodes.has(from) and model.nodes.has(to):
			model.links.append({"from": from, "to": to, "kind": "contradicts", "dispute": dispute.duplicate(true)})
	# Straight in, unless the case already reaches it through a challenge.
	for id in model.nodes.keys():
		if model.nodes[id].kind == "evidence" and not (id in model.ancestors(root)):
			model.connect_cards(id, root)
	model.selected = root
	return {"root": root, "canvas": model.export_data(), "missing": missing}


## Whether `card` is a sighting or watch list of the person and night in `key` ("nisha:1").
static func _saw(card: Dictionary, key: String) -> bool:
	var parts: PackedStringArray = key.split(":")
	if parts.size() != 2 or int(card.get("night", -1)) != int(parts[1]):
		return false
	if card.get("kind", "") == "sighting":
		return parts[0] in card.get("subjects", [card.get("subject", "")])
	return parts[0] in preload("res://workshop/watch_reports.gd").seen(card)


## A live canvas (its cards only by transfer, contradicting cards linked) holding `canvas`, or empty.
static func _model(view: Dictionary, canvas: Dictionary):
	var bare: Dictionary = view.duplicate()
	bare.cards = []
	var model = CanvasModel.new(bare)
	model.view = view
	model.marked_answers = false
	model.contradiction_links = true
	model.nodes = canvas.get("nodes", {}).duplicate(true)
	model.links = canvas.get("links", []).duplicate(true)
	model.serial = int(canvas.get("serial", 0))
	model.version = int(canvas.get("version", 1))
	model.selected = str(canvas.get("selected", ""))
	model.migrate_retired_premises()
	return model
