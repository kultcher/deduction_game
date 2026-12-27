## How the judge reads a Coroner's list (docs/roles/coroner.md; Michael, Dec 25). It sees only what a Coroner told: never the game's own
## record (sim/ability_log.gd).
##
## The reading, {"target", "chosen", "align", "roles"}, says two things. The dead person's side is weighed as a Gravedigger's is. The roles
## say which working abilities chose them, so a role on it is in play, and one missing from it counts against anyone who says they read them:
## they lied, or their gift was broken. "partial": true means some are held back, so a missing role proves nothing.
## The early word, {"target", "chosen", "assigned": true}, says only whom the Coroner chose.
extends RefCounted
const C = preload("res://sim/content.gd")
const History = preload("res://workshop/live_history.gd")
const Chronology = preload("res://workshop/chronology.gd")

## The gifts that choose people, and where each one's reading says whom: the rules' own list, which every player may know. A Confessor that
## forgot names nobody.
const NAMES: Dictionary = {
	"seer": "pair", "archivist": "pair", "clerk": "pair", "rumormonger": "pair", "chronicler": "trio",
	"registrar": "target", "gainsayer": "person", "warden": "target", "martyr": "target", "confessor": "target",
}


## A Coroner's reading of its dead person, not its early word.
static func told(card: Dictionary) -> bool:
	return str(card.get("kind", "")) == "report" and str(card.get("role", "")) == "coroner" and reads(card.get("data", {}))


static func reads(data) -> bool:
	return data is Dictionary and str(data.get("target", "")) != "" and not bool(data.get("assigned", false)) and (data.has("align") or data.has("roles"))


## How far `me` goes by a list: as far as they trust its Coroner, and whoever it came through, who may have made it up (Codex on #1517). A Medium
## relays a dead Coroner's; one heard only second-hand is real if any one of those who passed it on is honest (SharedLedger.passers).
static func trusted(card: Dictionary, me: String, npc_trust: Dictionary) -> float:
	var of := func(id: String) -> float: return 1.0 if id == me and id != "" else clampf(float(npc_trust.get(id, 0.5)), 0.0, 1.0)
	var t: float = of.call(str(card.get("source", "")))
	if str(card.get("relay_source", "")) != "":
		t *= of.call(str(card.relay_source))
	if not card.get("passed_by", {}).is_empty():
		var none: float = 1.0
		for id in card.passed_by:
			none *= 1.0 - of.call(str(id))
		t *= 1.0 - none
	return t


## Every role that chose them: a missing one means something.
static func whole(data: Dictionary) -> bool:
	return data.get("roles") is Array and not bool(data.get("partial", false))


## The side a reading gives a dead person, from a Gravedigger or a Coroner: {"who", "align", "role"}, "role" being "" from a Coroner. {} from
## anything else.
static func verdict(card: Dictionary) -> Dictionary:
	var d = card.get("data", {})
	if str(card.get("kind", "")) != "report" or not d is Dictionary:
		return {}
	if str(card.get("role", "")) == "gravedigger":
		var r: String = str(d.get("role", ""))
		return {"who": str(d.get("executed", "")), "align": str(C.ROLES[r].align), "role": r} if C.ROLES.has(r) else {}
	if told(card) and d.has("align"):
		return {"who": str(d.target), "align": str(d.align), "role": ""}
	return {}


## Whom this reading's gift chose; [] for a gift that chooses nobody.
static func named(card: Dictionary) -> Array:
	var d = card.get("data", {})
	var key: String = str(NAMES.get(str(card.get("role", "")), ""))
	if key == "" or not d is Dictionary or not d.has(key):
		return []
	return (d[key] if d[key] is Array else [d[key]]).map(func(p): return str(p)).filter(func(p): return p != "")


## Whom each Coroner had told that they'd chosen the person their list is about, as [[Coroner, [friend, ...]], ...]: whoever passed the early
## word on, or `me`, who heard it from the Coroner. Told beforehand, it could hardly have been made up to fit whoever died (Beadle, Dec 26).
static func vouched(cards: Array, me: String) -> Array:
	var out: Array = []
	for list in cards:
		if list.get("quoted", false) or list.get("testimony_only", false) or not told(list):
			continue
		var friends: Array = []
		for c in cards:
			if str(c.get("source", "")) != str(list.source) or str(c.get("kind", "")) != "report" or str(c.get("role", "")) != "coroner" or c.get("quoted", false) \
					or not c.get("data") is Dictionary or not c.data.get("assigned", false) or str(c.data.get("target", "")) != str(list.data.target):
				continue
			# Heard from the Coroner, it counts only if it came before the list did.
			if not c.has("passed_by") and Chronology.tick(Chronology.statement_time(c)) >= Chronology.tick(Chronology.statement_time(list)):
				continue
			for f in (c.passed_by.keys() if c.has("passed_by") else [me]):
				if str(f) != "" and str(f) != str(list.source) and not str(f) in friends:
					friends.append(str(f))
		if not friends.is_empty() and not out.any(func(v): return v[0] == str(list.source)):
			out.append([str(list.source), friends])
	return out


## Whether `who` says they read the person this whole list is about, by a gift that isn't on it.
static func missing(view: Dictionary, list: Dictionary, who: String) -> bool:
	return whole(list.data) and view.get("cards", []).any(func(c): return str(c.get("source", "")) == who and not c.get("quoted", false) \
		and not str(c.get("role", "")) in list.data.roles and str(list.data.target) in chose(view, c))


## Those of them it chose while they lived.
static func chose(view: Dictionary, card: Dictionary) -> Array:
	if str(card.get("kind", "")) != "report":
		return []
	var at: Dictionary = card.get("observed_at", {})
	var night: int = int(at.get("day", card.get("night", -1)))
	if str(at.get("phase", "night")) != "night":
		night -= 1   # by day, they were alive if they had lived through the night before
	return named(card).filter(func(p): return History.alive_at_night(view, p, night))
