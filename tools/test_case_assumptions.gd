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
	# Proof of innocence settles it, so the killing isn't listed beside it. No Martyr is on this script: the
	# event is put in by hand, to read the rule off a real board.
	view.timeline.events.append({"kind": "martyr", "subjects": ["jory", "lian"], "by": "jory", "at": {"day": 3, "phase": "evening"}})
	found = Assumptions.of_case(model, root)
	check(not _one(found, "proven_innocent", "jory").is_empty() and _one(found, "demon_kill", "jory").is_empty(), "someone proven innocent is listed as that, not as a victim")
	# The judge weighs these already: listing them leaves the case as it was.
	check(model.compile(root).cards.size() == 4, "listing them adds no card to the case (%d)" % model.compile(root).cards.size())
	_done()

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
