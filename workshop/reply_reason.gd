## Why a case moved the listener who heard it, for their reply (Michael, Dec 23): the main cause, or the two that count
## together, and nothing when there's nothing clear to name. Read from what the judge kept of the two belief
## refreshes either side of the case (Connections.refresh): no judgement is run.
##
## A refresh weighs cards in groups: a plain card, one night's accounts, a teller's readings. A cause is a group's
## change between the two, or what the cards said together beyond their own weights: beside what the listener knows
## for itself (the core), or among the case's own cards. Only cards the case brought are ever named, so a reply
## gives away nothing the case didn't.
extends RefCounted
const Solver = preload("res://workshop/solver.gd")
const Tuning = preload("res://sim/tuning.gd")

## `before`, `after`: the listener's connections results either side. `moved`: how far its suspicion of `target` went.
## `fresh`: the case's cards that were new to it. Returns {} for no reason to give, else {"kind", "cards", "up"}:
##   "cards"      one or two of the case's cards did it (`cards`, the strongest cause's first)
##   "movement"   who was where that night, with no one account to point to
##   "beside_own" the case beside something they know for themselves
##   "together"   the case's own cards, taken together
## "up": whether it raised their suspicion. "about": the cards themselves, to word them from.
static func of(before: Dictionary, after: Dictionary, view: Dictionary, target: String, moved: float, fresh: Array) -> Dictionary:
	if absf(moved) < Tuning.Workshop.STANCE_MOVE.partial:
		return {}
	return _pick(before, after, view, target, signf(moved), fresh, ["core", "cases"])


## What in the case could have moved this listener that way, whether or not it did: for an evil soul saying something
## its good self didn't think, from its good self's weights (Beadle, Dec 24). By the same rule, so it's silent as
## often as an honest listener; never "something I already knew", which would be made up.
static func toward(before: Dictionary, after: Dictionary, view: Dictionary, target: String, up: bool, fresh: Array) -> Dictionary:
	return _pick(before, after, view, target, 1.0 if up else -1.0, fresh, ["cases"])


static func _pick(before: Dictionary, after: Dictionary, view: Dictionary, target: String, way: float, fresh: Array, joint: Array) -> Dictionary:
	if after.is_empty() or target == "":
		return {}
	var causes: Array = groups(before.get("items", []), after.get("items", []), target)
	for part in joint:
		causes.append({"part": part, "cards": [], "movement": false,
			"push": _lean(after, part, target) - _lean(before, part, target)})
	causes = causes.filter(func(c): return c.push * way > 0.0)
	causes.sort_custom(func(a, b): return absf(a.push) > absf(b.push))
	if causes.is_empty():
		return {}
	var whole: float = causes.reduce(func(t, c): return t + absf(c.push), 0.0)
	var bar: float = Tuning.Workshop.REPLY_MAIN_CAUSE * whole
	var main: Array = [causes[0]]
	if absf(causes[0].push) < bar:
		if causes.size() < 2 or absf(causes[0].push) + absf(causes[1].push) < bar:
			return {}
		main.append(causes[1])
	var out: Dictionary = _named(main, view, fresh, way > 0.0)
	if not out.is_empty():
		out["about"] = out.cards.map(func(id): return Solver.card_by_id(view, id))
	return out


static func _lean(conn: Dictionary, part: String, target: String) -> float:
	return float(conn.get(part, {}).get("lean", {}).get(target, 0.0))


## Each group's change on `target`: {"part": "group", "cards", "movement", "push"}. Groups that share a card on either
## side are one, so a teller's second reading, or a night that gained a sighting, counts only for what it added.
static func groups(before: Array, after: Array, target: String) -> Array:
	var sets: Array = []   # [{"cards": {id: true}, "push", "movement"}]
	for side in [[before, -1.0], [after, 1.0]]:
		for it in side[0]:
			var into: Dictionary = {"cards": {}, "push": side[1] * float(it.lean.get(target, 0.0)),
				"movement": str(it.kind) == "movement" or str(it.key).begins_with("night:") or str(it.key).begins_with("trace:")}
			for id in it.cards:
				into.cards[id] = true
			for i in range(sets.size() - 1, -1, -1):
				if it.cards.any(func(id): return sets[i].cards.has(id)):
					into.cards.merge(sets[i].cards)
					into.push += sets[i].push
					into.movement = into.movement or sets[i].movement
					sets.remove_at(i)
			sets.append(into)
	return sets.map(func(s): return {"part": "group", "cards": s.cards.keys(), "movement": s.movement, "push": s.push})


## The main causes as something to say. A group is named by the case's own card in it; a night's by that card too, or
## as movements when the case brought several accounts of it. A group the case brought nothing new to isn't named.
static func _named(main: Array, view: Dictionary, fresh: Array, up: bool) -> Dictionary:
	var cards: Array = []
	for cause in main:
		if cause.part == "core":
			return {"kind": "beside_own", "cards": [], "up": up}
		if cause.part == "cases":
			return {"kind": "together", "cards": fresh.duplicate() if fresh.size() == 2 else [], "up": up}
		var brought: Array = cause.cards.filter(func(id): return id in fresh and _can_name(Solver.card_by_id(view, id)))
		brought.sort()
		if brought.is_empty() or (brought.size() > 1 and not cause.movement and not _one_teller(view, brought)):
			return {}
		if brought.size() > 1 and cause.movement:
			return {"kind": "movement", "cards": [], "up": up}
		cards.append(brought[0])
	return {"kind": "cards", "cards": cards, "up": up}


static func _one_teller(view: Dictionary, ids: Array) -> bool:
	var tellers: Dictionary = {}
	for id in ids:
		tellers[str(Solver.card_by_id(view, id).get("source", ""))] = true
	return tellers.size() == 1


const NAMED_KINDS = ["report", "sighting", "alibi", "claim", "secret_claim", "trace"]

static func _can_name(card: Dictionary) -> bool:
	return str(card.get("kind", "")) in NAMED_KINDS and not card.get("player_word", false)
