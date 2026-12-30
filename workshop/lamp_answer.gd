## Who a Lamplighter counted, answered by role (Michael, Dec 27; playtest 54667, where Greta counted one other out and the Demon, the
## Poisoner and the Changeling all were). The player says which walkers fill the count, not which people.
##
## A choice is {"key", "group": "evil" / "gift" / "burden", "role", "who"} (`role` is CONFESSED for someone a Confessor called out). One with a `who` names that person as out, in the answer's
## `positive`, as picking their face did. One without only takes a place in the count: the judge doesn't follow which unnamed person
## holds which role. Like any answer, it's the player's theory: checked against the count, and it moves no one's beliefs. The answer keeps the chosen keys, in `out`. It's never scored.
extends RefCounted
const C = preload("res://sim/content.gd")
const Solver = preload("res://workshop/solver.gd")
const Withdrawn = preload("res://workshop/withdrawn_claims.gd")
const History = preload("res://workshop/live_history.gd")


## The key of someone a Confessor called out that night: "confessed:fenwick", or "confessed" when the Confessor can't name them.
const CONFESSED := "confessed"


static func asks(card: Dictionary) -> bool:
	return str(card.get("kind", "")) == "report" and str(card.get("role", "")) == "lamplighter" and card.get("data", {}).has("count") and not card.get("duty_only", false)


## Everyone who could have been the walkers it counted, in the order they're shown: the Demon and the script's walking Minions, its
## walking gifts (once for each person who has claimed one, or once with nobody), whoever a Confessor called out, and an Unrequited soul. Never the reader, a role that
## had no work that night, or someone already dead.
static func choices(view: Dictionary, card: Dictionary) -> Array:
	var night: int = int(card.get("night", -1))
	# Nobody hunts on the first night, unless the script's Demon could strike then; a Maniac never does (Codex on #1554).
	var hunted: bool = night >= int(view.get("first_guard_night", 1))
	var out: Array = [_choice("evil", "demon")] if hunted and view.get("demon_walks", true) else []
	for role in view.get("script_minions", []):
		if walks(role) and (night >= 1 or role != "maniac"):
			out.append(_choice("evil", role))
	# Someone who has given up their love before the town doesn't go to the door from that night on (Codex on #1554).
	var over_it: Array = view.get("cards", []).filter(func(c): return bool(c.get("data", {}).get("spell_broken", false)) and night >= int(c.get("observed_at", {}).get("day", 0))).map(func(c): return str(c.get("subject", "")))
	var claims: Dictionary = {}
	for c in view.get("cards", []):
		var role: String = str(c.get("role", "")) if c.get("kind", "") == "claim" else "unrequited" if c.get("kind", "") == "secret_claim" and str(c.get("data", {}).get("secret_kind", "")) == "unrequited" else ""
		var who: String = str(c.get("subject", ""))
		if role == "" or c.get("quoted", false) or Withdrawn.taken_back(view, who, role, c) or (role == "unrequited" and who in over_it) or who == str(card.get("source", "")) or not History.alive_at_night(view, who, night):
			continue
		if not claims.has(role):
			claims[role] = []
		if who not in claims[role]:
			claims[role].append(who)
	for role in view.get("script_walkers", []):
		if _out_on(view, role, night):
			for who in claims.get(role, [] if role == "lamplighter" else [""]):   # the reader is the Lamplighter, unless someone else says they are
				# A Sexton who has told which night they tolled was home on the others.
				var tolls: Array = view.cards.filter(func(c): return role == "sexton" and c.get("kind", "") == "report" and c.get("role", "") == role and str(c.get("source", "")) == who and c.get("data", {}).has("night"))
				if not tolls.is_empty() and not tolls.any(func(c): return int(c.data.night) == night):
					continue
				out.append(_choice("gift", role, who))
	var called: Array = _confessed(view, card, night)
	# A Confessor is never out alone: with no word from them of whom they summoned that night, someone they called is offered unnamed
	# (Michael, Dec 30: "it counts for 2, both the confessor and the person it summons").
	if out.any(func(c): return c.role == "confessor" and "" in summoned_by(view, card, c.who)) and "" not in called:
		called.append("")
	for who in called:
		out.append(_choice("gift", CONFESSED, who))
	if "unrequited" in view.get("world_options", {}).get("modifiers", []):
		for who in claims.get("unrequited", [""]):
			out.append(_choice("burden", "unrequited", who))
	return out


## `choices`, and after each group's the script's walkers that never go out on such a night, with why: they're shown greyed, so a player
## sees they weren't forgotten (Michael, Dec 30; playtest 80217, where the Medium was missing from a count of the night before anyone had died).
## The reason is the rule, never a fact about the town: it would read as word of a real Warden.
static func with_resting(view: Dictionary, card: Dictionary) -> Array:
	var night: int = int(card.get("night", -1))
	var offered: Array = choices(view, card)
	var out: Array = offered.filter(func(c): return c.group == "evil")
	var hunters: Array = (["demon"] if view.get("demon_walks", true) else []) + view.get("script_minions", []).filter(func(r): return r == "maniac")
	for role in hunters:
		if not out.any(func(c): return c.role == role):
			out.append(_choice("evil", role).merged({"why": RESTS[role]}))
	out.append_array(offered.filter(func(c): return c.group == "gift"))
	for role in view.get("script_walkers", []):
		if not _out_on(view, role, night):
			out.append(_choice("gift", role).merged({"why": RESTS.get(role, RESTS_FIRST % C.role_name(role))}))
	return out + offered.filter(func(c): return c.group == "burden")

const RESTS_FIRST := "The %s doesn't go out on Night 0."   # for a role with no line below; none needs it today
const RESTS := {   # wording: Michael, Dec 30
	"medium": "The Medium only goes out once the Demon has killed.",
	"demon": "The Demon doesn't hunt on Night 0.",
	"maniac": "The Maniac doesn't hunt on Night 0.",
	"warden": "A Warden has no one to guard before the Demon can strike.",
	"confessor": "A Confessor hears no confessions on Night 0.",
	"sexton": "A Sexton can't toll the bell on Night 0.",
}


## Whoever a Confessor says they heard that night: called from their bed, they were out, though they'd swear they were home (Michael, Dec 27).
## "" is someone the Confessor heard but can't name: one more person out (Michael, Dec 27). Not on a claim since taken back.
static func _confessed(view: Dictionary, card: Dictionary, night: int) -> Array:
	var out: Array = []
	for c in view.get("cards", []):
		if c.get("kind", "") != "report" or str(c.get("role", "")) != "confessor" or int(c.get("night", -1)) != night or str(c.get("data", {}).get("loc", "")) == "":
			continue
		var who: String = "" if c.data.get("forgot", false) else str(c.data.get("target", ""))
		if who in out or (who == "" and not c.data.get("forgot", false)) or c.get("quoted", false) or Withdrawn.taken_back(view, str(c.get("source", "")), "confessor", c):
			continue
		if who != "" and (who == str(card.get("source", "")) or not History.alive_at_night(view, who, night)):
			continue
		out.append(who)
	return out


## Whom the Confessor `who` ("" for one nobody has claimed to be) called out that night, as the player can know it: the person they named,
## or "" for someone unnamed. Empty when it was the Lamplighter, who counts only others.
static func summoned_by(view: Dictionary, card: Dictionary, who: String) -> Array:
	var night: int = int(card.get("night", -1))
	for c in view.get("cards", []):
		if who == "" or c.get("kind", "") != "report" or str(c.get("role", "")) != "confessor" or int(c.get("night", -1)) != night or str(c.get("source", "")) != who \
				or c.get("quoted", false) or c.get("data", {}).get("forgot", false) or str(c.get("data", {}).get("target", "")) == "":
			continue
		var named: String = str(c.data.target)
		if named == str(card.get("source", "")):
			return []
		if named in _confessed(view, card, night):
			return [named]
	return [""]


## A role that goes out at night: every night, or some (a Sexton walks the night it tolls; Codex on #1554).
static func walks(role: String) -> bool:
	var def = C.role_def(role)
	return def != null and (def.night_walk or def.walks_some_nights)


## Whether a gift could have taken its holder out that night, as the town knows it (BorrowedFace.walks_on is the sim's own): a Warden guards
## from the first night only where the script's Demon could strike then (Codex on #1554), and a Medium goes out once the Demon has killed.
static func _out_on(view: Dictionary, role: String, night: int) -> bool:
	match role:
		"warden":
			return night >= int(view.get("first_guard_night", 1))
		"medium":
			return view.get("demon_kill_days", []).any(func(day): return int(day) < night)
	return C.role_def(role).is_valid_gift_time({"day": night, "phase": "night"})


static func _choice(group: String, role: String, who: String = "") -> Dictionary:
	return {"key": role + (":" + who if who != "" else ""), "group": group, "role": role, "who": who}


## A choice in a few words: "the Demon", "the Warden (Bartholomew)", "an Unrequited".
static func text(view: Dictionary, key: String) -> String:
	var role: String = key.get_slice(":", 0)
	var who: String = key.get_slice(":", 1) if ":" in key else ""
	if role == CONFESSED:
		return "Called to confess" + (" (%s)" % Solver.person_name(view, who) if who != "" else "")   # the words are Michael's (Dec 27)
	var named: String = "the Demon" if role == "demon" else "an Unrequited" if role == "unrequited" else "the " + C.role_name(role)
	return named + (" (%s)" % Solver.person_name(view, who) if who != "" else "")


## How the chosen roles stand against the count: {"count", "picked", "unplaced" (someone the player can't place), "over"}. Choosing too
## many is allowed: it's how a player finds that the count is wrong.
static func check(card: Dictionary, answer: Dictionary) -> Dictionary:
	var count: int = int(card.get("data", {}).get("count", 0))
	# Someone chosen twice (their gift, and their Burden) is one person out (Codex on #1554).
	var people: Dictionary = {}
	for key in answer.get("out", []):
		people[key.get_slice(":", 1) if ":" in key else "role:" + key] = true
	var picked: int = people.size()
	return {"count": count, "picked": picked, "unplaced": maxi(0, count - picked), "over": picked > count}


## `answer` with one choice put in, or taken out again.
static func toggled(view: Dictionary, card: Dictionary, answer: Dictionary, key: String) -> Dictionary:
	var next: Dictionary = answer.duplicate(true)
	var offered: Dictionary = {}
	for c in choices(view, card):
		offered[c.key] = c
	var out: Array = next.get("out", []).filter(func(k): return k != key and offered.has(k))
	var adding: bool = offered.has(key) and key not in answer.get("out", [])
	if adding:
		out.append(key)
	# A Confessor brings whoever they called, and takes them away again unless another chosen Confessor called them too. The player can still
	# take that one out alone: whoever was called may have been out anyway, and then they're counted once (Seneschal, Dec 30).
	if offered.has(key) and offered[key].role == "confessor":
		for who in summoned_by(view, card, offered[key].who):
			var brought: String = _choice("gift", CONFESSED, who).key
			if adding and offered.has(brought) and brought not in out:
				out.append(brought)
			elif not adding and not out.any(func(k): return offered[k].role == "confessor" and who in summoned_by(view, card, offered[k].who)):
				out.erase(brought)
	next["out"] = out
	# Too many roles can't all have been out, so then nobody is passed on: the clash is the player's to act on.
	var named: Array = []
	for k in out:
		if offered[k].who != "" and offered[k].who not in named:
			named.append(offered[k].who)
	next["positive"] = named if not check(card, next).over else []
	next["slots"] = next.positive.duplicate()
	return next
