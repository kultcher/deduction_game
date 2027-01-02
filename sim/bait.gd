## Baiting the Demon (docs/design/good_lies.md, sections 8 and 14; Michael, Jan 1): a confident Veteran claims a gift the Demon wants, unpressed, so that it
## spends a kill on the one person who survives it. And the Demon's side: how wary it is of an early strong claim. Only with "Good townsfolk may lie"
## on (World.good_lies). It's a good person's lie like one told to stay safe, and kept in the same record (SafetyLie.standing), with "bait" set.
extends RefCounted

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")

## Off until the judge allows that a claim of one of these may be bait (Lantern's workshop/good_liars.gd), as SafetyLie.with_readings is.
static var on: bool = false
## What it claims to be: gifts that read night after night and can find the Demon.
const GIFTS: Array = ["seer", "dowser", "augur"]
## Tried, not decided: somebody else claiming the gift doesn't end the bait until the next meeting, so the Demon has two to choose from that night.
static var stands_a_night: bool = false

static func _lie(): return load("res://sim/safety_lie.gd")
static func _back(): return load("res://sim/take_back.gd")
static func _evil(): return load("res://sim/evil.gd")

## Whether `n` stands by a claim it made as bait.
static func baiting(n) -> bool:
	return _lie().standing(n) != "" and bool(n.dialogue_memory.safety_lie.get("bait", false))

# ---------------------------------------------------------------- the Veteran

## The gift `n` claims as bait at its turn in the meeting, or "": on the first or second day, with six or more alive and nobody pressing it.
## Whether it's the sort to try is drawn once a game.
static func gift(w, n) -> String:
	if not on or not w.good_lies or n.is_evil() or str(n.role) != "veteran" or n.claim_public or n.vet_used or n.dialogue_memory.has("safety_lie") or w.day > 2 or w.living().size() < 6 \
			or float(n.traits.get("confidence", 0.5)) < Tuning.Social.BAIT_CONFIDENCE_MIN or w.case_script == null or load("res://sim/scripted_case.gd").on(w) \
			or _lie().pressed(w, n) or not w.standing_claims().filter(func(pc): return str(pc.role) == "veteran").is_empty():
		return ""
	# One on the script that nobody it knows of claims, that no Town Hall record it has heard rules out, and that explains any night it was seen out.
	var fits: Array = GIFTS.filter(func(r): return r in w.case_script.town and _lie()._rivals(w, n, r).is_empty() and load("res://sim/heard_records.gd").ruled_out(w, n, r, [n.id]) == "" \
		and _back().seen_out(w, n).keys().all(func(nd): return _back().would_cover(w, n, r, nd)))
	if fits.is_empty():
		return ""
	if not n.dialogue_memory.has("may_bait"):
		n.dialogue_memory["may_bait"] = w.decision_roll(n, "bait", Tuning.Social.BAIT_CHANCE, {"fits": fits})
	return str(w.decision_pick(n, "bait_as", fits)) if n.dialogue_memory.may_bait else ""

static func tell(w, n, role: String, lines: Array, facts: Array) -> void:
	n.dialogue_memory["safety_lie"] = {"role": role, "day": w.day, "telling": true, "told_player": n.max_tier >= 3, "bait": true}
	load("res://sim/mind_meeting.gd")._go_public(w, n, lines, facts, false, false)
	n.dialogue_memory["safety_lie"].erase("telling")
	# Unasked, it gives what readings it can make up that harm nobody, as a real one would.
	load("res://sim/mind_meeting.gd")._go_public(w, n, lines, facts, true, false, true)
	w.dlog.add("bait", n.id, "", {"as": role}, "%s claims to be the %s, to draw the Demon onto the Veteran." % [n.name, C.role_name(role)])
	w.dlog.think(n.id, "lie", "Claimed to be the %s, as bait: the Demon may come for it, and the Veteran survives the first attack." % C.role_name(role), {"lie": true, "good": true, "as": role, "true_role": n.role, "why": "bait for the Demon"})

## The days and nights whose reading the bait's gift would have by now.
static func nights(w, n, role: String) -> Array:
	var g = C.role_def(role)
	match role:
		"dowser":   # by day, where everyone saw it stand
			return range(g.min_gift_day, w.day + 1).filter(func(d): return not g.crowd_that_day(w, n, d).is_empty())
		"augur":
			return range(g.min_gift_day, w.day).filter(func(d): return not g.first_free(w, n, d).is_empty())
	return range(g.min_gift_day, w.day)

## What the gift could have shown on `nd` that only says people `good` holds are good. `good`: whom the teller already believes in.
static func harmless(w, n, role: String, nd: int, good: Array) -> Array:
	var g = C.role_def(role)
	match role:
		"seer":
			var told: Array = n.info_log.filter(func(e): return _lie().is_made_up(e)).map(func(e): return e.data.get("pair", []))
			var out: Array = []
			for i in good.size():
				for j in range(i + 1, good.size()):
					var pair: Array = [good[i], good[j]]
					if not pair in told and pair.all(func(id): return _alive_on(w, id, nd)):
						out.append({"data": {"pair": pair, "yes": false}, "text": "I looked at %s: neither is the Demon" % w._names(pair)})
			return out
		"dowser":
			var crowd: Dictionary = g.crowd_that_day(w, n, nd)
			if not crowd.is_empty() and crowd.ids.all(func(id): return id in good):
				return [{"data": {"group": crowd.ids, "count": 0, "block": crowd.block}, "phase": crowd.phase, "text": "on %s I sensed 0 evil among %s" % [C.block_name(crowd.block), w._names(crowd.ids)]}]
		"augur":   # Cold says it of everyone on the street
			var at: Dictionary = g.first_free(w, n, nd)
			if at.is_empty():
				return []
			var street: String = w.loc_block(str(at.loc))
			var near: Array = w.npcs.filter(func(m): return m != n and C.LOCATIONS.has(str(m.history.get(w.time_key(nd, int(at.phase)), ""))) and w.loc_block(str(m.history.get(w.time_key(nd, int(at.phase)), ""))) == street)
			if near.all(func(m): return m.id in good):
				return [{"data": {"level": "cold", "phase": int(at.phase), "loc": str(at.loc)}, "phase": C.EVENING, "text": g._spoken_text("cold", nd, int(at.phase), str(at.loc))}]
	return []

static func _alive_on(w, id: String, nd: int) -> bool:
	return w.by_id[id].alive or int(w.by_id[id].death_day) > nd

## Why the bait is over, besides what ends any good lie: the Demon came, or two nights brought a kill and it didn't. {cause, why}, or {}.
static func over(w, n) -> Dictionary:
	if not baiting(n):
		return {}
	if n.vet_used:
		return {"cause": "attacked", "why": "the Demon came for it, and it lived"}
	var since: int = int(n.dialogue_memory.safety_lie.day)
	var kills: Dictionary = {}
	for ev in w.public_log:
		if str(ev.kind) == "demon_death" and int(ev.day) >= since:
			kills[int(ev.day)] = true
	return {"cause": "no_bite", "why": "the Demon has killed on two nights and left it alone"} if kills.size() >= 2 else {}

# ---------------------------------------------------------------- the real holder

## Someone claims `n`'s gift. A calm, discreet holder may keep quiet before the town, and the Demonologist can hear it from them in private: they can't tell
## bait from evil's lie (Michael, Jan 1). Drawn once; pressed, or with few left, they speak up as anyone would.
static func holds_back(w, n, rivals: Array) -> bool:
	if not on or not w.good_lies or n.is_evil() or not str(n.role) in GIFTS or _lie().pressed(w, n) or w.living().size() <= 4:
		return false
	if not n.dialogue_memory.has("lets_rival_be"):
		var p: float = float(n.traits.get("composure", 0.5)) * float(n.traits.get("privacy", 0.5))
		n.dialogue_memory["lets_rival_be"] = w.decision_roll(n, "lets_rival_be", p, {"rivals": rivals})
		if n.dialogue_memory.lets_rival_be:
			w.dlog.think(n.id, "counterclaim", "%s claimed my gift (the %s). I keep it to myself before the town: they may be lying for a reason." % [w._names(rivals), C.role_name(str(n.role))], {"rivals": rivals, "held": true})
	return n.dialogue_memory.lets_rival_be

## Whether `n`, keeping quiet, leaves `id` alone: accusing or nominating them would mean saying whose gift it is.
static func spares(w, n, id: String) -> bool:
	return on and w.good_lies and not n.claim_public and n.dialogue_memory.get("lets_rival_be", false) and not _lie().pressed(w, n) and w.living().size() > 4 \
		and id in load("res://sim/mind_meeting.gd").rival_claimants(w, n, str(n.role))

# ---------------------------------------------------------------- the Demon

## How much less the Demon wants `n` tonight because its claim may be bait: 0 or less. One judgement for each claim, from what evil knows; then it wears
## off by the fourth night. `worth`: what the claim is worth to it.
static func wariness(w, d, n, role: String, worth: float) -> float:
	if not on or not w.good_lies or not n.claim_public or str(n.claimed_role) != role or not role in Tuning.Evil.KILL_IDENTIFIER_ROLES or worth <= 0.0:
		return 0.0
	var about: Dictionary = w.evil_plan.get_or_add("claims_judged", {})
	var key: String = n.id + ":" + role
	if not about.has(key):
		about[key] = _judge(w, n, role)
		w.dlog.think(d.id, "claim_judged", "%s's claim to be the %s: %s." % [n.name, C.role_name(role), about[key].why], {"about": n.id, "role": role, "thinks": about[key].thinks})
	match str(about[key].thinks):
		"false":
			return -worth
		"maybe":
			return -minf(worth, float(Tuning.Evil.WARY_BY_NIGHT.get(w.day, 0.0)) * (0.5 + clampf(float(d.traits.get("insight", 0.5)), 0.0, 1.0)))
	return 0.0

## {thinks: "true" | "maybe" | "false", why}. Only from what evil knows: never whether the claim is true.
static func _judge(w, n, role: String) -> Dictionary:
	if role in w.bluffs:
		return {"thinks": "false", "why": "nobody good was dealt it, so it's likely bait"}
	var made: Array = w.standing_claims().filter(func(pc): return str(pc.who) == n.id and str(pc.role) == role).map(func(pc): return int(pc.day))
	if made.is_empty() or made.min() > 2:
		return {"thinks": "true", "why": "it came too late to be bait"}
	if w.public_log.any(func(ev): return str(ev.kind) in ["accusation", "nomination"] and n.id in ev.subjects and int(ev.day) in [made.min() - 1, made.min()]):
		return {"thinks": "true", "why": "they were pressed into it, and bait is offered freely"}
	if n.info_log.any(func(e): return e.get("shared", false) and _evil().info_implicates(w, e)):
		return {"thinks": "true", "why": "their reading points at us"}
	return {"thinks": "maybe", "why": "they offered it early, and it could be bait"}

# ---------------------------------------------------------------- evil's version

## Caught in a false claim, a Minion may say it was bait, if nobody has claimed the Veteran: rarely, drawn once a game.
static func excuse(w, n) -> Dictionary:
	if not on or not w.good_lies or not n.is_evil() or n.id == w.demon_id or not str(n.claimed_role) in GIFTS or w.case_script == null or not "veteran" in w.case_script.town \
			or not load("res://sim/mind_meeting.gd").rival_claimants(w, n, "veteran").is_empty() or w.standing_claims().any(func(pc): return str(pc.role) == "veteran") \
			or not _back().seen_out(w, n).keys().all(func(nd): return _back().would_cover(w, n, "veteran", nd)):
		return {}
	if not w.evil_plan.has("bait_excuse"):
		w.evil_plan["bait_excuse"] = w.decision_roll(n, "bait_excuse", Tuning.Evil.BAIT_EXCUSE_CHANCE, {"was": n.claimed_role})
		return {"role": "veteran", "how": "bait"} if w.evil_plan.bait_excuse else {}
	return {}
