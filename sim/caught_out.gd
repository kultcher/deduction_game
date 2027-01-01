## Evil that has been shown it was out at night, and has claimed nothing yet (Michael, Dec 27; playtest 70821: Kiran, the
## Demon, shown a sighting of its own night out, hinted at the Magistrate, a gift that stays home, then claimed it before
## the town). A stay-home gift doesn't explain the night, so before it gives one away it thinks of a spare gift that does:
##   - asked about its gift in private, on the chances it has when pressed twice about a night (a Minion bolder than the
##     Demon). If it doesn't switch, it won't hint at the stay-home gift or name it: it refuses.
##   - about to claim before the town, on its Insight, as when it takes a claim back (sim/take_back.gd). If it doesn't, it
##     claims the stay-home gift: a dull liar can still be caught so.
## What it has said binds it: a gift named or hinted at, a made-up reading told, or "I was home" said to the town all rule
## the switch out. "I was home" said to one or two people doesn't: honest walkers tell that lie too.
extends RefCounted

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Gifts = preload("res://sim/gifts.gd")

static func _press(): return load("res://sim/mind_press.gd")

static func _really_out(w, n, night: int) -> bool:
	return str(n.history.get(w.time_key(night, C.NIGHT), "")).begins_with("night:")

## `n` is shown a card that has it out on a night: a sighting, a Night Watch's report, or a case built on one. Pressed with it,
## or hearing it put to the town as part of a case (Bailiff on #1540).
static func note_shown(w, n, card: Dictionary) -> void:
	_note_sighting(n, card)
	if not n.is_evil():
		return
	var night: int = -1
	var kind: String = str(card.get("kind", ""))
	if kind == "sighting" and n.id in card.get("subject", []) and int(card.get("phase", -1)) == C.NIGHT:
		night = int(card.get("day", -1))
	elif kind in ["info", "report"] and n.id in Gifts.seen_out(card):
		night = int(card.get("day", -1))
	elif kind == "deduction" and not card.get("contradiction", {}).get("ruled_out_home_by", []).is_empty():
		night = int(card.contradiction.get("night", -1))
	if night >= 0 and night < w.day and _really_out(w, n, night):
		n.dialogue_memory.get_or_add("shown_out", {})[str(night)] = true

## Anyone, good or evil, shown a named witness's sighting of them at night knows of it from then on, by itself or in a case built on it: up for hanging,
## they may answer it though the witness has told nobody else (MindDefence._sighting_known_to_defender; Michael, Dec 27).
static func _note_sighting(n, card: Dictionary) -> void:
	for x in [card] + card.get("support_cards", []):
		if str(x.get("kind", "")) == "sighting" and int(x.get("phase", -1)) == C.NIGHT and n.id in x.get("subject", []) and not x.get("anonymous", false):
			n.dialogue_memory.get_or_add("sightings_shown", {})["sighting:%s:%s:%d:%s" % [str(x.get("source", "")), n.id, int(x.get("day", -1)), str(x.get("block", ""))]] = true

## The nights `n` was out and knows it has been caught at: shown to it, owned by it, or told the town.
static func nights(w, n) -> Array:
	var out: Array = []
	var shown: Dictionary = n.dialogue_memory.get("shown_out", {})
	var town: Dictionary = load("res://sim/take_back.gd").seen_out(w, n)
	for nd in range(w.day):
		var acct: Dictionary = n.dialogue_memory.get("night_accounts", {}).get(str(nd), {})
		var owned: bool = str(acct.get("kind", "")) == "alibi" and not acct.get("home", true)
		if (shown.has(str(nd)) or owned or town.has(nd)) and _really_out(w, n, nd):
			out.append(nd)
	return out

## Whether what `n` has said, or is, rules out taking another gift as its bluff. A Revenant-turned townsperson's real gift is
## its cover, and whoever it named a gift to holds the claim, not the speaker (Codex on #560).
static func committed(w, n) -> bool:
	return n.turned or n.claim_public or n.max_tier >= 2 or n.claimed_role != "" \
		or w.npcs.any(func(o): return o != n and str(o.known_claims.get(n.id, {}).get("role", "")) != "") \
		or n.info_log.any(func(e): return e.get("fake", false) and e.get("shared", false))

## `n` tells the town it was home on `night`. Kept apart from its account of the night, which owning up in private replaces: the
## town still heard it (Bailiff on #1540).
static func note_home_told(w, n, night: int) -> void:
	if not n.is_evil():
		return
	n.dialogue_memory.get_or_add("home_told_town", {})[str(night)] = true
	var bluff: String = str(w.evil_plan.get("bluffs", {}).get(n.id, ""))
	if C.has_role_def(bluff):
		C.role_def(bluff).on_home_told(w, n, night)

static func _home_told_town(n, night: int) -> bool:
	return n.dialogue_memory.get("home_told_town", {}).has(str(night))

## The nights a caught liar's stay-home bluff leaves unexplained, or []. None once it has claimed a beloved to explain them.
static func unexplained(w, n) -> Array:
	if not n.is_evil() or n.turned or n.claim_public or w.evil_plan.get("unrequited_beloved", {}).has(n.id):
		return []
	var bluff: String = str(w.evil_plan.get("bluffs", {}).get(n.id, ""))
	if str(n.dialogue_memory.get("double_claim", {}).get("role", "")) == bluff and bluff != "":
		return []   # a double claim it chose: the rival is the point, in private too (Bailiff on #1540)
	return nights(w, n) if C.ROLES.has(bluff) and not C.ROLES[bluff].get("night_walk", false) else []

## Spare walking gifts that would explain every one of `caught`.
static func spares(w, n, caught: Array) -> Array:
	var out: Array = _press().spare_walking_gifts(w, n, caught[0])
	return out.filter(func(r): return caught.all(func(nd): return _press().bluff_duty_covers(w, n, r, nd)))

static func careful(w, n) -> bool:
	return n.id == w.demon_id or n.role == "scion" or C.is_demon(n.role)

static func chance(w, n) -> float:
	return Tuning.Dialogue.PRESSED_AGAIN_BACKUP_CAREFUL if careful(w, n) else Tuning.Dialogue.PRESSED_AGAIN_BACKUP_MINION

## Asked about its gift in private. {} when nothing it was caught at needs explaining; else {"to": the gift it takes, or ""
## when it keeps its bluff and so keeps quiet}. Weighed once a day, however often it's asked.
static func asked_gift(w, n) -> Dictionary:
	if n.max_tier >= 2:
		return {}   # it has hinted at a gift or named one: it stands by that
	var caught: Array = unexplained(w, n)
	if caught.is_empty():
		return {}
	if int(n.dialogue_memory.get("caught_gift_weighed", -1)) == w.day:
		return {"to": ""}
	n.dialogue_memory["caught_gift_weighed"] = w.day
	return {"to": _weigh(w, n, caught, "caught_out_gift", chance(w, n), "Asked about its gift, having been caught out")}

## About to claim before the town: the gift it takes instead, or "".
static func before_claim(w, n) -> String:
	var caught: Array = unexplained(w, n)
	if caught.is_empty():
		return ""
	return _weigh(w, n, caught, "caught_out_claim", clampf(float(n.traits.get("insight", 0.5)), 0.0, 1.0), "About to claim before the town, having been caught out")

static func _weigh(w, n, caught: Array, topic: String, p: float, when: String) -> String:
	if committed(w, n) or caught.any(func(nd): return _home_told_town(n, nd)):
		return ""
	var spare: Array = spares(w, n, caught)
	if spare.is_empty() or not w.decision_roll(n, topic, p, {"nights": caught, "spare": spare.size()}):
		w.dlog.think(n.id, topic, "%s on night(s) %s: keeps to its %s bluff." % [when, str(caught), C.role_name(str(w.evil_plan["bluffs"][n.id]))], {"spare": spare.size()})
		return ""
	take(w, n, spare[0], caught, when)
	return spare[0]

## `n` makes `pick` its bluff, to explain the nights `caught`.
static func take(w, n, pick: String, caught: Array, when: String) -> void:
	var old: String = str(w.evil_plan.get("bluffs", {}).get(n.id, ""))
	load("res://sim/mind_meeting.gd")._change_bluff(w, n, old, pick)
	w.dlog.think(n.id, "lie", "%s about night(s) %s: backs into the %s, a walking gift no one has claimed (was bluffing %s)." % [when, str(caught), C.role_name(pick), C.role_name(old) if old != "" else "nothing"],
		{"lie": true, "why": "explain a night out it was caught in", "from": old, "to": pick})
	var soft: Dictionary = n.dialogue_memory.get_or_add("caught_soft", {})
	for nd in caught:
		if nd not in n.lied_nights:
			n.lied_nights.append(nd)
		soft[str(nd)] = w.day
