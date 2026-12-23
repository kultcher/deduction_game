## What a case takes for granted, and what it still needs from the player (Michael, Dec 23, Workshop cleanup).
## Data for the Workshop's UI, read off the canvas: nothing here changes how a case is judged.
extends RefCounted
const Solver = preload("res://workshop/solver.gd")
const PublicEvidence = preload("res://workshop/public_evidence.gd")
const RC = preload("res://workshop/reading_challenges.gd")

## The things the judge weighs about the people in a case whether or not the player cites them, for the
## assumption cards: someone the Demon killed (or came for), someone proven innocent in public, and the
## public role claims the case leans on. Each is {"id" (stable for the person and kind), "kind", "person",
## "node" (the canvas card that brought it in), "also" (other canvas cards that would have), "via", "card_kind",
## "day", "role"}:
## - kind: "demon_kill", "demon_came" (warded), "proven_innocent" or "public_claim";
## - via: "teller" (the card is their word) or "named" (the card is about them);
## - card_kind: the kind of card that brought it in ("report" for a reading, "sighting", ...);
## - role: the gift claimed ("" unless kind is "public_claim").
## Someone proven innocent isn't listed as a Demon's victim too: the proof settles it.
static func of_case(model, root: String) -> Array:
	var view: Dictionary = model.view
	var ids: Array = view.get("people", []).map(func(p): return str(p.id))
	var events: Array = view.get("timeline", {}).get("events", [])
	var innocent: Array = PublicEvidence.known_good(events, ids)
	var victims: Array = PublicEvidence.demon_victims(events, ids)
	var found: Dictionary = {}
	var order: Array = []
	var cited: Array = model.compile(root).cards.map(func(id): return Solver.card_by_id(view, id))
	var claims: Dictionary = {}   # by person, less those the case cites itself (PublicEvidence.claim_cards)
	for c in PublicEvidence.claim_cards(view, cited):
		claims[c.source] = c
	for node_id in model.ancestors(root):
		for card in _cards(model, node_id):
			var teller: String = str(card.get("source", ""))
			for person in _people(card, ids):
				var via: String = "teller" if person == teller else "named"
				var add := func(kind: String, day: int, role: String = "") -> void:
					var key: String = kind + ":" + person
					if found.has(key):
						if node_id != found[key].node and node_id not in found[key].also:
							found[key].also.append(node_id)
						return
					found[key] = {"id": "assumed:" + key, "kind": kind, "person": person, "node": node_id, "also": [],
						"via": via, "card_kind": str(card.get("kind", "")), "day": day, "role": role}
					order.append(key)
				if person in innocent:
					add.call("proven_innocent", _day(events, ["martyr"], person))
				elif person in victims:
					var killed: int = _day(events, ["demon_death"], person)
					add.call("demon_kill" if killed >= 0 else "demon_came", killed if killed >= 0 else _day(events, [PublicEvidence.WARD_ANNOUNCED], person))
				# A claimed gift matters to a reading's teller and to someone's movements at night.
				if claims.has(person) and ((via == "teller" and card.get("kind", "") == "report") or _places(card, person)):
					add.call("public_claim", int(claims[person].observed_at.get("day", -1)), str(claims[person].role))
	return order.map(func(k): return found[k])


## The choices on canvas card `node_id` the case can't be filed without, as the canvas's own field ids, or []
## once they're made. One rule for every card, for the gold outline: unmade, and it blocks the case. A choice
## that starts to block filing joins it here and in WorkshopCanvas.status through the same check.
static func needed_fields(model, node_id: String) -> Array:
	var node: Dictionary = model.nodes.get(node_id, {})
	if node.get("kind", "") == "modifier" and challenge_unmade(node):
		var card: Dictionary = Solver.card_by_id(model.view, str(node.get("card", "")))
		return RC.TRANSMISSION_MODES.map(func(m): return RC.passing_on_mode(model.view, card, m)).filter(func(m): return m != "").map(func(m): return "mode:" + str(m))
	return []


## A challenge with nothing chosen (moved to a Medium's side; ReadingChallenges.passing_on_mode): filed, its
## reading would count as if the player trusted it (Claude review of #1256, Dec 22).
static func challenge_unmade(challenge: Dictionary) -> bool:
	return str(challenge.get("mode", "")) == ""


## The evidence cards one canvas card holds.
static func _cards(model, node_id: String) -> Array:
	return model._evidence([node_id]).map(func(id): return Solver.card_by_id(model.view, id)).filter(func(c): return not c.is_empty())


## Everyone a card rests on: its teller, then whoever it names.
static func _people(card: Dictionary, ids: Array) -> Array:
	var out: Array = []
	var add := func(p) -> void:
		if str(p) in ids and str(p) not in out:
			out.append(str(p))
	add.call(card.get("source", ""))
	for p in card.get("subjects", [card.get("subject", "")]):
		add.call(p)
	var data: Dictionary = card.get("data", {}) if card.get("data", {}) is Dictionary else {}
	for field in ["pair", "group", "trio", "seen"]:
		if data.get(field) is Array:
			for p in data[field]:
				add.call(p)
	for field in ["target", "nominator", "nominee", "chosen"]:
		add.call(data.get(field, ""))
	return out


## Whether a card says where `person` was at night.
static func _places(card: Dictionary, person: String) -> bool:
	if card.get("kind", "") in ["sighting", "alibi"]:
		return int(card.get("night", -1)) >= 0 and person in card.get("subjects", [card.get("subject", "")])
	return card.get("kind", "") == "report" and card.get("role", "") == "nightwatch" and person in card.get("data", {}).get("seen", [])


static func _day(events: Array, kinds: Array, person: String) -> int:
	for e in events:
		if str(e.get("kind", "")) in kinds and person in e.get("subjects", []):
			return int(e.get("at", {}).get("day", -1))
	return -1
