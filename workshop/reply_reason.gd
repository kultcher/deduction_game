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
## `cited`: the case's cards. Returns {} for no reason to give, else {"kind", "cards", "up"}:
##   "cards"      one or two of the case's cards did it (`cards`, the strongest cause's first)
##   "movement"   who was where that night, with no one account to point to
##   "beside_own" the case beside something they know for themselves
##   "together"   the case's own cards, taken together
## "clash": the two cards taken together contradict each other. "up": whether it raised their suspicion. "about": the cards themselves, to word them from.
static func of(before: Dictionary, after: Dictionary, view: Dictionary, target: String, moved: float, cited: Array) -> Dictionary:
	if absf(moved) < Tuning.Workshop.STANCE_MOVE.partial:
		return {}
	return _pick(before, after, view, target, signf(moved), cited, ["core", "cases"])


## What in the case could have moved this listener that way, whether or not it did: for an evil soul saying something
## its good self didn't think, from its good self's weights (Beadle, Dec 24). By the same rule, so it's silent as
## often as an honest listener; never "something I already knew", which would be made up.
static func toward(before: Dictionary, after: Dictionary, view: Dictionary, target: String, up: bool, cited: Array) -> Dictionary:
	return _pick(before, after, view, target, 1.0 if up else -1.0, cited, ["cases"])


## The same for a case its good self had already counted, so nothing changed for `toward` to find: the case's card that
## is the main weight of everything its good self believes that way now. Measured against everything it holds, not the
## case's cards alone, which gave evil a reason nearly every time: this way, in bot games, it has one on a case put again
## about as often as a good listener who half-agrees (Beadle and Seneschal, Dec 24).
static func held(after: Dictionary, view: Dictionary, target: String, up: bool, cited: Array) -> Dictionary:
	# Against the same cards weighing nothing, so none counts as new: a night's accounts are named as movements.
	var nothing: Dictionary = {"items": after.get("items", []).map(func(it): return it.merged({"lean": {}}, true))}
	return _pick(nothing, after, view, target, 1.0 if up else -1.0, cited, ["cases"])


static func _pick(before: Dictionary, after: Dictionary, view: Dictionary, target: String, way: float, cited: Array, joint: Array) -> Dictionary:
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
	var out: Dictionary = _named(main, view, cited, _new_to(before, cited), way > 0.0)
	if not out.is_empty():
		out["about"] = out.cards.map(func(id): return Solver.card_by_id(view, id))
		if out.kind == "together" and _clash(out.about, before, after, absf(main[0].push)):
			out["clash"] = true
	return out


## Whether two cards count together because they contradict each other (Lantern, Dec 30): two that back each other up make their tellers
## look better, and two that clash make one of them look worse, since one must be wrong. A teller the other card is about could look worse
## for that alone, so that isn't a clash. The listener's own word never looks worse to them. No judgement is run.
static func _clash(cards: Array, before: Dictionary, after: Dictionary, push: float) -> bool:
	if cards.size() != 2 or str(cards[0].get("source", "")) == str(cards[1].get("source", "")):
		return false
	for i in 2:
		var teller: String = str(cards[i].get("source", ""))
		if not _is_about(cards[1 - i], teller) and _lean(after, "cases", teller) - _lean(before, "cases", teller) >= CLASH_SHARE * push:
			return true
	return false

const CLASH_SHARE := 0.5   # of what the pair moved the case's subject: how much worse a teller has to look

static func _is_about(card: Dictionary, who: String) -> bool:
	return who in card.get("subjects", []) or who in ["subject", "target", "who"].map(func(k): return str(card.get(k, ""))) or card.get("data", {}).values().any(func(v): return v is String and v == who or v is Array and who in v)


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


## The cited cards the listener wasn't weighing yet.
static func _new_to(before: Dictionary, cited: Array) -> Array:
	var held: Dictionary = {}
	for it in before.get("items", []):
		for id in it.cards:
			held[id] = true
	return cited.filter(func(id): return not held.has(id))


## The main causes as something to say. A group is named by the case's own cards in it: the ones new to them, or if
## they knew them all, the ones it made them weigh more. Two cards the judge weighs as one thing are named together,
## one teller's several readings as one, and a night's accounts as movements unless a single new one did it.
## When it took two causes, the reason never names one as if it did it alone (Codex on #1400): beside something of
## their own is said as that, and movements or the cards' joint weight beside another cause as the case taken together.
static func _named(main: Array, view: Dictionary, cited: Array, fresh: Array, up: bool) -> Dictionary:
	var cards: Array = []
	var together: Dictionary = {"kind": "together", "cards": [], "up": up}
	if main.any(func(c): return c.part == "core"):
		return {"kind": "beside_own", "cards": [], "up": up}
	var joint: bool = false
	for cause in main:
		if cause.part == "cases":
			if main.size() > 1:
				joint = true
				continue
			return {"kind": "together", "cards": cited.duplicate() if cited.size() == 2 and cited.all(func(id): return _can_name(Solver.card_by_id(view, id))) else [], "up": up}
		var ours: Array = cause.cards.filter(func(id): return id in cited and _can_name(Solver.card_by_id(view, id)))
		var brought: Array = ours.filter(func(id): return id in fresh)
		if cause.movement and brought.size() != 1 and not ours.is_empty():
			if main.size() > 1:
				joint = true
				continue
			return {"kind": "movement", "cards": [], "up": up}
		if brought.is_empty():
			brought = ours
		brought.sort()
		if brought.is_empty():
			return {}
		if brought.size() > 1 and _one_teller(view, brought):
			brought = brought.slice(0, 1)
		if brought.size() > 2 or cards.size() + brought.size() > 2:
			joint = true
			continue
		cards.append_array(brought)
	return together if joint else {"kind": "cards", "cards": cards, "up": up}


static func _one_teller(view: Dictionary, ids: Array) -> bool:
	var tellers: Dictionary = {}
	for id in ids:
		tellers[str(Solver.card_by_id(view, id).get("source", ""))] = true
	return tellers.size() == 1


## A Town Hall record is one (Michael, Jan 1; playtest 54238: it turned Odette on Greta, and she named her own reading instead), and so is a
## Lookout that saw nobody go out ("coverage").
const NAMED_KINDS = ["report", "sighting", "alibi", "claim", "secret_claim", "trace", "town_hall", "coverage"]

static func _can_name(card: Dictionary) -> bool:
	return str(card.get("kind", "")) in NAMED_KINDS and not card.get("player_word", false)
