## What a case takes for granted, and what it still needs from the player (Michael, Dec 23, Workshop cleanup).
## Data for the Workshop's UI, read off the canvas: nothing here changes how a case is judged.
extends RefCounted
const WatchReports = preload("res://workshop/watch_reports.gd")
const Solver = preload("res://workshop/solver.gd")
const PublicEvidence = preload("res://workshop/public_evidence.gd")
const RC = preload("res://workshop/reading_challenges.gd")
const Profiles = preload("res://workshop/live_activity_profiles.gd")

## The things the judge weighs about the people in a case whether or not the player cites them, for the
## assumption cards: someone the Demon killed (or came for), someone proven innocent in public, and the
## public role claims the case leans on. Each is {"id" (stable for the person and kind), "kind", "person",
## "node" (the canvas card that brought it in), "also" (the others that would have: any kind of canvas card,
## premises included), "via", "card_kind",
## "day", "role"}:
## - kind: "demon_kill", "demon_came" (warded), "proven_innocent" or "public_claim";
## - via: "teller" (the card is their word), "passed_on" (they passed on someone else's), "named" (the card is
##   about them) or "premise" (only the premise names them; card_kind is then "premise");
## - card_kind: the kind of card that brought it in ("report" for a reading, "sighting", ...);
## - day: the night the Demon came, or the day of the proof or claim;
## - role: the gift claimed ("" unless kind is "public_claim").
## Someone proven innocent isn't listed as a Demon's victim too: the proof settles it. What the case already
## shows as a card of its own (that claim, that death) isn't assumed as well.
static func of_case(model, root: String) -> Array:
	var view: Dictionary = model.view
	var ids: Array = view.get("people", []).map(func(p): return str(p.id))
	var events: Array = view.get("timeline", {}).get("events", [])
	var innocent: Array = PublicEvidence.known_good(events, ids)
	var victims: Array = PublicEvidence.demon_victims(events, ids)
	var in_case: Array = model.ancestors(root)
	# The linked cards, since a premise with nothing claimed yet compiles to none, and the claims the case cites
	# through an answer ("out on their gift"), which only compiling it finds.
	# Known gap: on a premise with nobody chosen yet, a claim cited only through an answer still shows as assumed.
	var cited_ids: Array = model._evidence(in_case)
	var auto_cards: Array = model.auto_cards
	for id in model.compile(root, false).cards:
		if id not in cited_ids:
			cited_ids.append(id)
	model.auto_cards = auto_cards   # compiling notes them on the canvas: leave its own note as it was
	var cited: Array = cited_ids.map(func(id): return Solver.card_by_id(view, id))
	var claims: Dictionary = {}   # by person, less those the case cites itself (PublicEvidence.claim_cards)
	for c in PublicEvidence.claim_cards(view, cited):
		claims[c.source] = c
	# "kind:person" for each public fact the case holds a card of its own about ("attack" is a scorched sigil).
	var shown: Array = []
	for node_id in in_case:
		if model.nodes[node_id].kind == "evidence":
			var card: Dictionary = Solver.card_by_id(view, model.nodes[node_id].card)
			var fact: String = {"death": "demon_kill", "attack": "demon_came", "martyr": "proven_innocent"}.get(
				str(card.get("context_kind", card.get("event", card.get("kind", "")))), "")
			if fact != "":
				for p in card.get("subjects", [card.get("subject", "")]):
					shown.append(fact + ":" + str(p))
	var found: Dictionary = {}
	var order: Array = []
	var add := func(kind: String, person: String, node_id: String, via: String, card_kind: String, day: int, role: String = "") -> void:
		var key: String = kind + ":" + person
		if key in shown:
			return
		if found.has(key):
			if node_id != found[key].node and node_id not in found[key].also:
				found[key].also.append(node_id)
			return
		found[key] = {"id": "assumed:" + key, "kind": kind, "person": person, "node": node_id, "also": [],
			"via": via, "card_kind": card_kind, "day": day, "role": role}
		order.append(key)
	var standing := func(person: String, node_id: String, via: String, card_kind: String) -> void:
		if person in innocent:
			add.call("proven_innocent", person, node_id, via, card_kind, _day(events, "martyr", person))
		elif person in victims:
			var killed: int = _day(events, "demon_death", person)
			if killed >= 0:
				add.call("demon_kill", person, node_id, via, card_kind, killed)
			else:
				add.call("demon_came", person, node_id, via, card_kind, _day(events, PublicEvidence.WARD_ANNOUNCED, person))
	for node_id in in_case:
		for card in _cards(model, node_id):
			var kind: String = str(card.get("kind", ""))
			for person in _people(card, ids):
				standing.call(person, node_id, _via(card, person), kind)
				if claims.has(person) and _leans_on_gift(card, person):
					add.call("public_claim", person, node_id, _via(card, person), kind, int(claims[person].observed_at.get("day", -1)), str(claims[person].role))
		# The Whereabouts of a killing is about its victim, whom none of its records need name.
		if model.nodes[node_id].kind == "whereabouts":
			var victim: String = str(model.nodes[node_id].get("question", {}).get("victim", ""))
			if victim in ids:
				standing.call(victim, node_id, "named", "whereabouts")
	# The people the premises are about, last: a card that names them says more about why it's here.
	if not cited.is_empty():
		for node_id in in_case:
			if model.nodes[node_id].kind == "premise":
				var about: String = str(model.nodes[node_id].get("conclusion", {}).get("target", ""))
				if about in ids:
					standing.call(about, node_id, "premise", "premise")
	return order.map(func(k): return found[k])


## The choices on canvas card `node_id` the case can't be filed without, as the canvas's own field ids, or []
## once they're made. Those that can only change the case's strength are in game/case_choices.gd, which reads
## these too. A choice that starts to block filing joins it here and in WorkshopCanvas.status through one check.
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


## Everyone a card rests on: its teller and whoever passed it on, then whoever it names. A vote rests on who
## was nominated and by whom, not on each of the town's voters.
static func _people(card: Dictionary, ids: Array) -> Array:
	var out: Array = []
	var add := func(p) -> void:
		if str(p) in ids and str(p) not in out:
			out.append(str(p))
	add.call(card.get("source", ""))
	add.call(card.get("relay_source", ""))
	if str(card.get("context_kind", "")) not in ["vote", "nomination_struck"]:
		for p in card.get("subjects", [card.get("subject", "")]):
			add.call(p)
	var data: Dictionary = card.get("data", {}) if card.get("data", {}) is Dictionary else {}
	for field in ["pair", "group", "trio", "seen"]:
		if data.get(field) is Array:
			for p in data[field]:
				add.call(p)
	for field in ["target", "nominator", "nominee", "chosen", "victim", "who"]:
		add.call(data.get(field, ""))
	return out


## How a card brings `person` in. An account whose teller can't say whose reading it was (testimony_only) is
## passed on, as a Medium's is.
static func _via(card: Dictionary, person: String) -> String:
	if person == str(card.get("relay_source", "")) or (person == str(card.get("source", "")) and card.get("testimony_only", false)):
		return "passed_on"
	return "teller" if person == str(card.get("source", "")) else "named"


## Whether the gift `person` claimed matters to what a card says: they read it with that gift (a Medium
## passed it on with theirs), or it places them somewhere at night, where a gift can explain a walk.
static func _leans_on_gift(card: Dictionary, person: String) -> bool:
	var kind: String = str(card.get("kind", ""))
	if card.get("testimony_only", false):
		return person != str(card.get("source", "")) and _places(card, person)   # its teller doesn't claim that gift
	if person == str(card.get("relay_source", "")) or (kind == "report" and person == str(card.get("source", ""))):
		return true
	return _places(card, person)


## Whether a card says where `person` was at night. A sighting places its teller too, where the judge says it
## does (LiveActivityProfiles.teller_place_eligible): told firsthand, about someone else.
static func _places(card: Dictionary, person: String) -> bool:
	var kind: String = str(card.get("kind", ""))
	if int(card.get("night", -1)) < 0:
		return false
	if kind in ["sighting", "alibi", "own_face"]:
		return person in card.get("subjects", [card.get("subject", "")]) \
			or (person == str(card.get("source", "")) and Profiles.teller_place_eligible(card, [person]))
	if kind != "report":
		return false
	var data: Dictionary = card.get("data", {}) if card.get("data", {}) is Dictionary else {}
	return person in WatchReports.seen(card) \
		or (str(card.get("role", "")) == "confessor" and str(data.get("loc", "")) != "" and person == str(data.get("target", "")))


## The night the Demon came for them (a ward is announced the day after), or the day of another public event.
static func _day(events: Array, kind: String, person: String) -> int:
	for e in events:
		if str(e.get("kind", "")) == kind and person in e.get("subjects", []):
			return int(e.get("data", {}).get("night", e.get("at", {}).get("day", -1)))
	return -1
