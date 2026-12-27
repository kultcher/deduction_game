## Who a Lamplighter counted, answered by role (Michael, Dec 27; playtest 54667, where Greta counted one other out and the Demon, the
## Poisoner and the Changeling all were). The player says which walkers fill the count, not which people.
##
## A choice is {"key", "group": "evil" / "gift" / "burden", "role", "who"}. One with a `who` names that person as out, in the answer's
## `positive`, as picking their face did. One without only takes a place in the count: the judge doesn't follow which unnamed person
## holds which role. Like any answer, it's the player's theory: checked against the count, and it moves no one's beliefs. The answer keeps the chosen keys, in `out`. It's never scored.
extends RefCounted
const C = preload("res://sim/content.gd")
const Solver = preload("res://workshop/solver.gd")
const History = preload("res://workshop/live_history.gd")


static func asks(card: Dictionary) -> bool:
	return str(card.get("kind", "")) == "report" and str(card.get("role", "")) == "lamplighter" and card.get("data", {}).has("count") and not card.get("duty_only", false)


## Everyone who could have been the walkers it counted, in the order they're shown: the Demon and the script's walking Minions, its
## walking gifts (once for each person who has claimed one, or once with nobody), and an Unrequited soul. Never the reader, a role that
## had no work that night, or someone already dead.
static func choices(view: Dictionary, card: Dictionary) -> Array:
	var night: int = int(card.get("night", -1))
	var out: Array = [_choice("evil", "demon")]
	for role in view.get("script_minions", []):
		if _walks(role):
			out.append(_choice("evil", role))
	var claims: Dictionary = {}
	for c in view.get("cards", []):
		var role: String = str(c.get("role", "")) if c.get("kind", "") == "claim" else "unrequited" if c.get("kind", "") == "secret_claim" and str(c.get("data", {}).get("secret_kind", "")) == "unrequited" else ""
		var who: String = str(c.get("subject", ""))
		if role == "" or c.get("quoted", false) or who == str(card.get("source", "")) or not History.alive_at_night(view, who, night):
			continue
		if not claims.has(role):
			claims[role] = []
		if who not in claims[role]:
			claims[role].append(who)
	for role in view.get("script_walkers", []):
		if C.role_def(role).is_valid_gift_time({"day": night, "phase": "night"}):
			for who in claims.get(role, [] if role == "lamplighter" else [""]):   # the reader is the Lamplighter, unless someone else says they are
				out.append(_choice("gift", role, who))
	if "unrequited" in view.get("world_options", {}).get("modifiers", []):
		for who in claims.get("unrequited", [""]):
			out.append(_choice("burden", "unrequited", who))
	return out


static func _walks(role: String) -> bool:
	return bool(C.ROLES.get(role, {}).get("night_walk", false))


static func _choice(group: String, role: String, who: String = "") -> Dictionary:
	return {"key": role + (":" + who if who != "" else ""), "group": group, "role": role, "who": who}


## A choice in a few words: "the Demon", "the Warden (Bartholomew)", "an Unrequited".
static func text(view: Dictionary, key: String) -> String:
	var role: String = key.get_slice(":", 0)
	var who: String = key.get_slice(":", 1) if ":" in key else ""
	var named: String = "the Demon" if role == "demon" else "an Unrequited" if role == "unrequited" else "the " + C.role_name(role)
	return named + (" (%s)" % Solver.person_name(view, who) if who != "" else "")


## How the chosen roles stand against the count: {"count", "picked", "unplaced" (someone the player can't place), "over"}. Choosing too
## many is allowed: it's how a player finds that the count is wrong.
static func check(card: Dictionary, answer: Dictionary) -> Dictionary:
	var count: int = int(card.get("data", {}).get("count", 0))
	var picked: int = answer.get("out", []).size()
	return {"count": count, "picked": picked, "unplaced": maxi(0, count - picked), "over": picked > count}


## `answer` with one choice put in, or taken out again.
static func toggled(view: Dictionary, card: Dictionary, answer: Dictionary, key: String) -> Dictionary:
	var next: Dictionary = answer.duplicate(true)
	var offered: Dictionary = {}
	for c in choices(view, card):
		offered[c.key] = c
	var out: Array = next.get("out", []).filter(func(k): return k != key and offered.has(k))
	if offered.has(key) and key not in answer.get("out", []):
		out.append(key)
	next["out"] = out
	# Someone named twice (two gifts claimed, or a gift and a Burden) is one person out. More of them than were counted can't all have
	# been, so then none are passed on: the clash is the player's to act on.
	var named: Array = []
	for k in out:
		if offered[k].who != "" and offered[k].who not in named:
			named.append(offered[k].who)
	next["positive"] = named if named.size() <= int(card.get("data", {}).get("count", 0)) else []
	next["slots"] = next.positive.duplicate()
	return next
