## What a case takes for granted (workshop/case_assumptions.gd; Michael, Dec 23): the data behind the
## Workshop's assumption cards. On playtest 84166 as it stood on Day 4 (tools/fixtures/frozen_town.gd):
## the Demon had killed Isolde, Jory and Fenwick, and Kiran's reading said Agnes or Jory was the Scion.
##   godot --headless --path . --script res://tools/test_case_assumptions.gd
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Canvas = preload("res://workshop/canvas_model.gd")
const Assumptions = preload("res://workshop/case_assumptions.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day4.town")).g
	var view: Dictionary = Live.view(g)
	var model = Canvas.new(view)
	var scion: Array = view.cards.filter(func(c): return c.source == "kiran" and c.role == "archivist" and c.kind == "report")
	var lists: Array = view.cards.filter(func(c): return c.source == "jory" and c.role == "nightwatch" and c.kind == "report")
	check(scion.size() == 1 and lists.size() == 2, "the board holds Kiran's reading and Jory's two lists (%d, %d)" % [scion.size(), lists.size()])
	if scion.is_empty() or lists.size() < 2:
		_done()
		return
	var root: String = model.add_premise("agnes", "evil", Vector2.ZERO)
	check(Assumptions.of_case(model, root).is_empty(), "a premise with no cards takes nothing for granted")
	_link(model, scion[0].id, root)
	var found: Array = Assumptions.of_case(model, root)
	print("  ", found)
	var kill: Dictionary = _one(found, "demon_kill", "jory")
	check(not kill.is_empty() and kill.node == "e:" + scion[0].id and kill.via == "named" and kill.day == 2 and kill.card_kind == "report",
		"a reading that names Jory brings in the Demon's killing of Jory on the second night (%s)" % kill)
	check(_one(found, "demon_kill", "agnes").is_empty() and _one(found, "demon_kill", "isolde").is_empty(), "nobody else's: Agnes lives, and Isolde isn't in the case")
	check(_one(found, "public_claim", "kiran").get("role", "") == "archivist", "and the gift Kiran claimed before the town, which the reading leans on")
	for c in lists:
		_link(model, c.id, root)
	found = Assumptions.of_case(model, root)
	check(found.filter(func(a): return a.kind == "demon_kill" and a.person == "jory").size() == 1, "Jory's killing is listed once, however many cards lean on it")
	kill = _one(found, "demon_kill", "jory")
	check(1 + kill.also.size() == 3 and kill.node not in kill.also, "with the other cards that would bring it in (%s)" % [kill.also])
	check(_one(found, "public_claim", "jory").get("role", "") == "nightwatch", "Jory's own claim comes in with Jory's lists")
	check(found.map(func(a): return a.id) == Assumptions.of_case(model, root).map(func(a): return a.id), "the ids are stable")
	# A claim the player cites is a card of its own, so it isn't assumed as well (PublicEvidence.claim_cards).
	var claim: Array = view.cards.filter(func(c): return c.kind == "claim" and c.source == "jory")
	check(not claim.is_empty(), "the board holds Jory's claim")
	if not claim.is_empty():
		_link(model, claim[0].id, root)
		check(_one(Assumptions.of_case(model, root), "public_claim", "jory").is_empty(), "a claim cited in the case isn't assumed too")
	_kinds_of_card(view)
	# Proof of innocence settles it, so the killing isn't listed beside it. No Martyr is on this script: the
	# event is put in by hand, to read the rule off a real board.
	view.timeline.events.append({"kind": "martyr", "subjects": ["jory", "lian"], "by": "jory", "at": {"day": 3, "phase": "evening"}})
	found = Assumptions.of_case(model, root)
	check(not _one(found, "proven_innocent", "jory").is_empty() and _one(found, "demon_kill", "jory").is_empty(), "someone proven innocent is listed as that, not as a victim")
	# The judge weighs these already: listing them leaves the case as it was.
	check(model.compile(root).cards.size() == 4, "listing them adds no card to the case (%d)" % model.compile(root).cards.size())
	_done()

## Who each kind of card brings in (the stand-in review of #1352). The cards are the board's own.
func _kinds_of_card(view: Dictionary) -> void:
	var trace: Array = view.cards.filter(func(c): return c.kind == "trace" and c.data.victim == "isolde")
	var hit: Dictionary = _one(_only(view, trace, "kiran"), "demon_kill", "isolde")
	check(hit.get("via", "") == "named" and hit.get("day", -1) == 1, "a trace at Isolde's brings in the killing it was left by (%s)" % hit)
	# A killing's Whereabouts: none of its records need name the victim.
	var model = Canvas.new(view)
	var root: String = model.add_premise("agnes", "evil", Vector2.ZERO)
	var where: String = model.add_whereabouts({"kind": "kill", "victim": "jory", "day": 2, "night": 2})
	check(where != "", "the board can ask who was about when Jory was killed")
	if where != "":
		model.connect_cards(where, root)
		hit = _one(Assumptions.of_case(model, root), "demon_kill", "jory")
		check(hit.get("node", "") == where or where in hit.get("also", []), "its Whereabouts brings in Jory's killing (%s)" % hit)
	# Night cards, and the gifts that can explain them.
	var seen: Array = view.cards.filter(func(c): return c.kind == "sighting" and c.source == "kiran" and c.subject == "jory" and c.night == 0)
	var found: Array = _only(view, seen, "agnes")
	check(not _one(found, "public_claim", "jory").is_empty() and not _one(found, "public_claim", "kiran").is_empty(), "a night sighting leans on the gifts both it and its teller claimed")
	var met: Array = view.cards.filter(func(c): return c.kind == "report" and c.role == "confessor" and c.data.target == "fenwick")
	check(_one(_only(view, met, "agnes"), "public_claim", "fenwick").get("role", "") == "clerk", "a Confessor's meeting leans on the gift of the soul it met")
	# A vote rests on who was nominated and by whom, not on every voter.
	var vote: Array = view.cards.filter(func(c): return c.get("context_kind", "") == "vote" and "jory" in c.data.yes and c.data.nominee != "jory")
	check(_one(_only(view, vote, "agnes"), "demon_kill", "jory").is_empty(), "a vote Jory only cast doesn't bring Jory in")
	# The person the premise is about.
	var about: Dictionary = _one(_only(view, met, "jory"), "demon_kill", "jory")
	check(about.get("via", "") == "premise", "a case about Jory takes Jory's killing for granted, though no card names Jory (%s)" % about)
	# A death the case shows as its own card isn't assumed as well.
	var death: Array = view.cards.filter(func(c): return c.get("context_kind", "") == "death" and c.subject == "isolde")
	check(_one(_only(view, trace + death, "kiran"), "demon_kill", "isolde").is_empty(), "nor is a death the case already cites")
	# A premise with nothing claimed yet: the claim linked to it is still the player's own card.
	var lists: Array = view.cards.filter(func(c): return c.kind == "report" and c.source == "jory")
	var claim: Array = view.cards.filter(func(c): return c.kind == "claim" and c.source == "jory")
	model = Canvas.new(view)
	var blank: String = model.add_blank_premise(Vector2.ZERO)
	for c in lists + claim:
		_link(model, c.id, blank)
	found = Assumptions.of_case(model, blank)
	check(_one(found, "public_claim", "jory").is_empty() and not _one(found, "demon_kill", "jory").is_empty(), "a blank premise knows which claims it cites")
	# Not on this board, so made from its cards: a reading Lian passes on without knowing whose it was, and a ward.
	var told: Dictionary = _with(view, lists[0], {"source": "lian", "testimony_only": true})
	found = _only(told.view, [told.card], "agnes")
	check(_one(found, "public_claim", "lian").is_empty(), "someone passing on a reading that isn't theirs claims no gift by it")
	# No Medium is in this town, so Lian stands in for one, passing on what the dead Jory saw.
	var relayed: Dictionary = _with(view, seen[0], {"source": "jory", "subject": "nisha", "subjects": ["nisha"], "relay_source": "lian", "relay_role": "medium"})
	found = _only(relayed.view, [relayed.card], "agnes")
	hit = _one(found, "public_claim", "lian")
	check(hit.get("via", "") == "passed_on", "a sighting passed on from the dead leans on the Medium's claimed gift (%s)" % hit)
	check(_one(found, "public_claim", "jory").is_empty(), "but doesn't place the dead soul who saw it")
	check(_one(found, "demon_kill", "jory").get("via", "") == "teller", "whose killing it still brings in")
	# "Out on their gift", answered on a sighting, cites their claim without a card of its own on the canvas.
	model = Canvas.new(view)
	root = model.add_premise("agnes", "evil", Vector2.ZERO)
	_link(model, seen[0].id, root)
	model.nodes["e:" + seen[0].id].reasons["jory:0"] = "gift"
	check(claim[0].id in model.compile(root).cards, "answered \"out on their gift\", the case cites Jory's claim")
	model.auto_cards = ["a note of its own"]
	found = Assumptions.of_case(model, root)
	check(_one(found, "public_claim", "jory").is_empty() and not _one(found, "public_claim", "kiran").is_empty(), "so it isn't assumed as well, though Kiran's is")
	check(model.auto_cards == ["a note of its own"], "and the canvas keeps its own note of what it cited")
	var warded: Dictionary = view.duplicate(true)
	warded.timeline.events.append({"kind": "ward_announced", "subjects": ["kiran"], "by": "kiran", "at": {"day": 4, "phase": "unknown"}, "data": {"night": 3}})
	hit = _one(_only(warded, seen, "agnes"), "demon_came", "kiran")
	check(hit.get("day", -1) == 3, "a ward is dated by the night the Demon came, not the morning it was told (%s)" % hit)
	var sigil: Dictionary = _with(warded, seen[0], {"kind": "attack", "source": "evidence", "subject": "kiran", "subjects": ["kiran"], "night": 3, "data": {"target": "kiran"}})
	check(_one(_only(sigil.view, [seen[0], sigil.card], "agnes"), "demon_came", "kiran").is_empty(), "nor is it assumed beside the scorched sigil that shows it")
	var proof: Dictionary = _with(view, seen[0], {"kind": "event", "event": "martyr", "source": "player", "subject": "jory", "subjects": ["jory", "lian"], "data": {"martyr": "jory", "saved": "lian"}})
	proof.view["timeline"] = view.timeline.duplicate(true)
	proof.view.timeline.events.append({"kind": "martyr", "subjects": ["jory", "lian"], "by": "jory", "at": {"day": 3, "phase": "evening"}})
	check(_one(_only(proof.view, [seen[0], proof.card], "agnes"), "proven_innocent", "jory").is_empty(), "nor is an innocence the case proves with its own card")


## The view with a copy of `card` changed by `changes` on it, and that copy.
func _with(view: Dictionary, card: Dictionary, changes: Dictionary) -> Dictionary:
	var copy: Dictionary = card.duplicate(true)
	copy.merge(changes, true)
	copy["id"] = "made:" + str(changes.hash())
	copy["fact_id"] = copy.id
	var out: Dictionary = view.duplicate()
	out["cards"] = view.cards + [copy]
	return {"view": out, "card": copy}


## The assumptions of a case holding just `cards`, that `target` is evil.
func _only(view: Dictionary, cards: Array, target: String) -> Array:
	check(not cards.is_empty(), "the board holds that card")
	var model = Canvas.new(view)
	var root: String = model.add_premise(target, "evil", Vector2.ZERO)
	for c in cards:
		_link(model, c.id, root)
	return Assumptions.of_case(model, root)


func _link(model, card_id: String, root: String) -> void:
	var why: String = model.connect_cards("e:" + card_id, root)
	if why != "":
		print("  not linked: ", why)

func _one(found: Array, kind: String, person: String) -> Dictionary:
	var hits: Array = found.filter(func(a): return a.kind == kind and a.person == person)
	return hits[0] if not hits.is_empty() else {}

func _done() -> void:
	print("Case assumptions: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
