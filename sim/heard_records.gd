## What a Town Hall record somebody has heard ("the Martyr or the Monitor, not both") rules out, once a person has claimed its other gift. Playtest 79944: with
## Constance claiming the Martyr and the record read to the town, Isobel, evil, still claimed the Monitor, and Greta then made up that she had been it.
## Michael, Jan 1, "We can go ahead with building evil's evil improvements":
##   - evil that has told nobody its bluff leans toward another, the more the town trusts whoever claims the record's other gift (weigh_bluff);
##   - evil never makes up a reading that names a gift so ruled out, its own side's included (contradicts).
## Only a record this person has heard counts, in a case or told in private: never one the Demonologist has kept to themself.
extends RefCounted

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")

## Gifts whose readings name somebody's gift, in `data.role`.
const NOTE: String = "the Town Hall's record and somebody's claim ruled out the gift it named, so it told another"
const NAMES_GIFT: Array = ["gravedigger", "clerk", "coroner", "monitor"]


## `n` hears a case, before the town or in private: the records on it, those of the cases it cites included, are ones it has heard from now on.
static func note_case(n, ded: Dictionary, board: Array, seen: Array = []) -> void:
	for num in ded.get("supports", []):
		if int(num) in seen or int(num) < 1 or int(num) > board.size():
			continue
		seen.append(int(num))
		var card: Dictionary = board[int(num) - 1]
		if str(card.get("kind", "")) == "deduction":
			note_case(n, card, board, seen)
		elif str(card.get("kind", "")) == "town_hall":
			var heard: Array = n.dialogue_memory.get_or_add("records_heard", [])
			if not _roles(card) in heard:
				heard.append(_roles(card).duplicate())


static func _roles(card: Dictionary) -> Array:
	return card.get("roles", card.get("content", {}).get("roles", []))


## The records `n` has heard: [[gift, gift]], on a case (note_case) or as a card of its own, which an evil soul's good self keeps.
static func pairs(n) -> Array:
	var out: Array = n.dialogue_memory.get("records_heard", []).duplicate()
	var ledger: Dictionary = (n.shadow if n.shadow != null else n).ledger
	for l in ledger.values():
		var meta: Dictionary = l.get("meta", {}) if l is Dictionary else {}
		for card in [meta.get("workshop_card", {})] + meta.get("workshop_receipts", {}).values():
			if card is Dictionary and str(card.get("kind", "")) == "town_hall":
				var roles: Array = _roles(card)
				if roles.size() == 2 and not roles in out:
					out.append(roles)
	return out


## Who claims the other gift of a record `n` has heard with `role` in it, so that nobody can be `role` if they're believed; or "". Claims before the town, and
## any `n` was told of. `but`: whose own claims don't count.
static func ruled_out(w, n, role: String, but: Array = []) -> String:
	if role == "":
		return ""
	for p in pairs(n):
		if not role in p:
			continue
		var other: String = str(p[0] if str(p[1]) == role else p[1])
		for pc in w.standing_claims():
			if str(pc.get("role", "")) == other and not str(pc.who) in but:
				return str(pc.who)
		for id in n.known_claims:
			if str(n.known_claims[id].get("role", "")) == other and not str(id) in but:
				return str(id)
	return ""


## Whether a reading evil soul `n` would make up names a gift that a record it has heard and somebody's claim rule out. `of_dead`: it's told as a dead person's own
## reading, which names their gift too.
static func contradicts(w, n, e: Dictionary, of_dead: String = "") -> bool:
	if n == null or pairs(n).is_empty():
		return false
	var role: String = str(e.get("role", ""))
	var d: Dictionary = e.get("data", {})
	if of_dead != "" and ruled_out(w, n, role, [of_dead]) != "":
		return true
	if role == "medium":
		var item: Dictionary = d.get("item", {})
		var dead: String = str(d.get("dead", ""))
		if str(item.get("type", "")) == "gift":
			return ruled_out(w, n, str(item.get("role", "")), [dead]) != ""
		return str(item.get("type", "")) == "reading" and item.get("entry") is Dictionary and contradicts(w, n, item.entry, dead)
	if role == "coroner" and d.get("roles", []).any(func(r): return ruled_out(w, n, str(r)) != ""):
		return true   # its list names every gift used on the dead (Codex on #1816)
	if not role in NAMES_GIFT:
		return false
	# Calling the claimant themself that gift says they lied about it: no contradiction.
	var named: Array = d.get("pair", []) + [str(d.get("executed", "")), str(d.get("target", "")), str(d.get("dead", ""))]
	return ruled_out(w, n, str(d.get("role", "")), named) != ""


## How far the town believes `id`, by what it has said: "trusted", "middling" or "suspected".
static func standing(w, id: String) -> String:
	var heat: float = load("res://sim/evil.gd").town_view(w, w.by_id[id])
	if heat < Tuning.Evil.RECORD_TRUSTED_BELOW:
		return "trusted"
	return "suspected" if heat >= Tuning.Evil.RECORD_SUSPECTED_FROM else "middling"


## Evil soul `n`, its bluff ruled out and told to nobody, may take a spare one instead. Weighed once, and again only when the town's view of whoever claims
## the other gift changes. Having told anyone, it keeps to its word (Michael, Jan 1: private and public claims wait for his answers).
static func weigh_bluff(w, n) -> void:
	if not n.is_evil() or pairs(n).is_empty() or load("res://sim/caught_out.gd").committed(w, n):
		return
	var bluff: String = str(w.evil_plan.get("bluffs", {}).get(n.id, ""))
	if bluff == "" or str(n.dialogue_memory.get("double_claim", {}).get("role", "")) == bluff:
		return   # a double claim it chose: the rival is the point
	var who: String = ruled_out(w, n, bluff, [n.id])
	if who == "":
		return
	var view: String = standing(w, who)
	var weighed: Dictionary = n.dialogue_memory.get_or_add("record_weighed", {})
	if str(weighed.get(bluff + ":" + who, "")) == view:
		return
	weighed[bluff + ":" + who] = view
	var spare: Array = spares(w, n)
	var p: float = {"trusted": Tuning.Evil.RECORD_SWITCH_TRUSTED, "middling": Tuning.Evil.RECORD_SWITCH_MIDDLING, "suspected": Tuning.Evil.RECORD_SWITCH_SUSPECTED}[view]
	var why: String = "A record it has heard has the %s or the %s here, and %s (%s by the town) claims the other" % [C.role_name(bluff), C.role_name(_other(n, bluff, w, who)), w.by_id[who].name, view]
	if spare.is_empty() or not w.decision_roll(n, "record_bluff", p, {"standing": view, "claimant": who}):
		w.dlog.think(n.id, "record_bluff", "%s: keeps its %s bluff%s." % [why, C.role_name(bluff), ", having no spare" if spare.is_empty() else ""], {"claimant": who, "standing": view, "switched": false, "spare": spare.size()})
		return
	load("res://sim/mind_meeting.gd")._change_bluff(w, n, bluff, str(spare[0]))
	w.dlog.think(n.id, "record_bluff", "%s: takes the %s as its bluff instead." % [why, C.role_name(str(spare[0]))], {"claimant": who, "standing": view, "switched": true, "from": bluff, "to": spare[0]})


static func _other(n, role: String, w, who: String) -> String:
	for p in pairs(n):
		if role in p:
			var other: String = str(p[0] if str(p[1]) == role else p[1])
			if w.standing_claims().any(func(pc): return str(pc.who) == who and str(pc.get("role", "")) == other) or str(n.known_claims.get(who, {}).get("role", "")) == other:
				return other
	return ""


## The spare bluffs `n` could take: unused, unclaimed, and not ruled out themselves. Ones that explain a night it was caught out come first.
static func spares(w, n) -> Array:
	var used: Array = w.evil_plan["bluffs"].values()
	var M = load("res://sim/mind_meeting.gd")
	var told_window: bool = load("res://sim/evil.gd").has_shared_window_sighting(w, n)
	var out: Array = w.bluffs.filter(func(r): return not r in used and M.rival_claimants(w, n, r).is_empty() and not (r == "monitor" and told_window) and ruled_out(w, n, str(r), [n.id]) == "")
	var Caught = load("res://sim/caught_out.gd")
	var nights: Array = Caught.nights(w, n)
	if nights.is_empty():
		return out
	var explains: Array = Caught.spares(w, n, nights)
	return out.filter(func(r): return r in explains) + out.filter(func(r): return not r in explains)
