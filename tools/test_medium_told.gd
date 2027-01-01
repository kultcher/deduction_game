## How a listener weighs a Medium's word on what a dead person was: their real gift, or a Burden they never told (Michael, Dec 29 and 30;
## docs/roles/medium.md, Part 3, row 5; workshop/medium_told.gd). From a good Medium whose gift worked it's true, and says the dead person was good. An evil
## one's says nothing.
##   - on a small board built by hand, for the weights;
##   - from a real Medium's message, in a deal found with FixtureSeeds, for the card the judge reads.
##   godot --headless --path . --script res://tools/test_medium_told.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Connections = preload("res://workshop/connections.gd")
const Solver = preload("res://workshop/solver.gd")
const Ghost = preload("res://workshop/ghost_juror.gd")
const MediumTold = preload("res://workshop/medium_told.gd")
const Cards = preload("res://workshop/live_assessment_cards.gd")
const Evidence = preload("res://workshop/live_evidence.gd")
const C = preload("res://sim/content.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS " if ok else "FAIL ") + label)


func _init() -> void:
	_weights()
	_from_the_game()
	print("What a Medium learned the dead were: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## a was killed on night 1. b, a Medium, went to their hearth on night 2. g is listening.
func _view(cards: Array) -> Dictionary:
	var people: Array = []
	var homes: Array = ["square", "market", "docks", "hill", "square", "market", "docks"]
	for i in 7:
		people.append({"id": "abcdefg"[i], "name": "abcdefg"[i], "home": homes[i]})
	return {"people": people, "cards": cards, "day": 3, "evil_count": 2, "alignment_epoch": "Original alignment", "live_activity": true,
		"timeline": {"events": [{"kind": "demon_death", "subjects": ["a"], "at": {"day": 1, "phase": "night"}}], "deaths": {"a": 2}, "death_ticks": {"a": 7}, "executions": {}},
		"world_options": {"roles": true, "identities": true, "modifiers": ["marked", "delusional", "ill_omened", "unrequited"]}}


func _claim(who: String, role: String) -> Dictionary:
	return {"id": "claim:" + who, "fact_id": "claim:" + who, "kind": "claim", "source": who, "subject": who, "role": role, "data": {}, "observed_at": {"day": 1, "phase": "evening"}}


func _burden(who: String, kind: String) -> Dictionary:
	return {"id": "burden:" + who, "fact_id": "burden:" + who, "kind": "secret_claim", "source": who, "subject": who, "subjects": [who], "night": -1, "data": {"secret_kind": kind},
		"applies": {"from": 0, "through": 3}, "observed_at": {"day": 2, "phase": "evening"}}


func _told(data: Dictionary) -> Dictionary:
	return {"id": "told", "fact_id": "told", "kind": "report", "source": "b", "role": "medium", "night": 2, "subject": "", "subjects": ["a"],
		"data": {"dead": "a", "block": "square"}.merged(data), "observed_at": {"day": 2, "phase": "night"}, "reported_at": {"day": 3, "phase": "evening"}}


## Everyone's chance of being evil to g, from these cards.
func _chances(cards: Array, knows: Dictionary = {}) -> Dictionary:
	var view: Dictionary = _view(cards)
	var listener: Dictionary = Ghost.profile(view.people)
	listener["id"] = "g"
	listener["knowledge"] = {"self": "g", "own_role": "clerk", "good": ["g"], "evil": []}.merged(knows, true)
	return Connections.refresh(view, Solver.empty_case(), listener, cards.map(func(c): return c.id), {}).posterior


## Whether b's word leaves every town where b is evil as fitting as it was.
func _ignored_from_evil(cards: Array, word: Dictionary) -> bool:
	var view: Dictionary = _view(cards + [word])
	var same := true
	var sound: PackedByteArray = Solver.valid_table(view, word)   # where what they say is held to the town at all
	var worlds: Array = Solver.universe(view)
	for i in worlds.size():
		var world: Dictionary = worlds[i]
		var fits: Array = [cards, cards + [word]].map(func(cs): return Solver.Roles.fit_weight(view, world, cs, {}, {}, true))
		if int(world.evil) & 2:   # b
			same = same and is_equal_approx(fits[0], fits[1]) and sound[i] == 0
	return same and sound.count(1) > 0


func _weights() -> void:
	var gift: Dictionary = _told({"gift": "seer"})
	check(MediumTold.gift(gift) == "seer" and MediumTold.burden(gift) == "" and MediumTold.told(gift), "the card says which gift")
	var alone: Dictionary = _chances([_claim("c", "seer")])
	var both: Dictionary = _chances([_claim("c", "seer"), gift])
	print("  c claims the Seer: %.3f; b learns a was the Seer: %.3f (b %.3f, a %.3f -> %.3f)" % [alone.c, both.c, both.b, alone.a, both.a])
	check(both.c > alone.c + 0.1, "somebody living who claims that gift looks like a liar")
	check(both.c < 0.99 and both.b > alone.b, "or the Medium does")
	check(both.a < alone.a or alone.a < 0.01, "the dead person looks good")
	var other: Dictionary = _chances([_claim("c", "surveyor"), gift])
	check(absf(other.c - _chances([_claim("c", "surveyor")]).c) < 0.05, "someone with another gift isn't touched")
	check(_ignored_from_evil([_claim("c", "seer")], gift), "an evil Medium's word says nothing, in every town where they're evil")
	var trusts: Dictionary = {"good": ["g", "b"]}
	var sure: float = _chances([_claim("c", "seer"), gift], trusts).c
	check(sure > both.c and sure > 0.8, "from a Medium known to be good, it all but proves the lie (%.3f)" % sure)
	check(sure < 0.999, "but their gift may have been broken")

	for kind in ["marked", "ill_omened", "unrequited"]:
		var said: Dictionary = _told({"secret": kind})
		check(MediumTold.burden(said) == kind and MediumTold.gift(said) == "", "the card says which Burden: %s" % kind)
		var before: Dictionary = _chances([_burden("c", kind)])
		var after: Dictionary = _chances([_burden("c", kind), said])
		print("  c claims %s: %.3f; b learns a was: %.3f (b %.3f -> %.3f)" % [kind, before.c, after.c, before.b, after.b])
		check(after.c > before.c + 0.05, "somebody living who claims it looks like a liar, as only one is dealt")
		check(_ignored_from_evil([_burden("c", kind)], said), "an evil Medium's word says nothing of it")


## A Medium's own message, as the board keeps it and the judge reads it. The dead person's untold gift is set by hand, to be sure it's what is left.
func _from_the_game() -> void:
	var f: Dictionary = Seeds.search_deal(func(g):
		for n in g.w.npcs:
			if n.role == "medium" and not n.is_evil():
				return {"med": n, "dead": g.w.npcs.filter(func(x): return x != n and not x.is_evil())[0]}
		return {})
	check(not f.is_empty(), "a deal with a Medium")
	if f.is_empty():
		return
	var dead = f.dead
	var ids: Array = f.g.w.npcs.map(func(n): return {"id": n.id, "home": n.home_block})
	var snapshot: Dictionary = {"people": ids, "public_events": [{"kind": "demon_death", "subjects": [dead.id], "at": {"day": 1, "phase": "night"}}], "rules": {"modifier_options": []}}
	for item in [{"type": "gift", "role": dead.role, "lie": false}, {"type": "burden", "secret": "unrequited", "beloved": f.med.id, "lie": false}]:
		var e: Dictionary = Evidence.normalize_card({"kind": "info", "source": f.med.id, "role": "medium", "day": 2, "phase": C.NIGHT, "subject": [dead.id], "text": "", "data": {"dead": dead.id, "item": item}})
		var card: Dictionary = Cards.medium_card(e, snapshot)
		check(MediumTold.told(card) and card.source == f.med.id and not card.has("relay_source") and card.data.block == dead.home_block, "the board's message reads as the Medium's own (%s)" % str(card.get("data", {})))
	var evil: Dictionary = Evidence.normalize_card({"kind": "info", "source": f.med.id, "role": "medium", "day": 2, "phase": C.NIGHT, "subject": [dead.id], "text": "", "data": {"dead": dead.id, "item": {"type": "gift", "role": "poisoner"}}})
	check(Cards.medium_card(evil, snapshot).is_empty(), "an evil gift isn't one a Medium can learn")
