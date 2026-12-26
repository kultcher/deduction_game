## The Poisoner and the Demon working together (Michael, Dec 24; the values approved by him, Dec 25).
##   - Evening meetings: when there's something to plan, they go to the same place in the evening on purpose and talk.
##     With a Hexer, that's until the Poisoner has heard where today's hex was laid. With any other Demon, it's any evening someone good claims a gift
##     worth acting on, even if both know of it already: they talk again to plan the night (Michael, Dec 25). It goes through the ordinary conversations (World._pre_pair, _post_pair), so it's one the player can see, or one anyone
##     else there can report; and it's their one private talk of the day.
##   - Targets: "Since we're already talking about Evil sharing info, we should let a poisoner and demon who talk collaborate on
##     targets. The Demon can kill the Warden to take them off the board, while the Poisoner poisons an info role, or if they want to
##     kill the Seer first, they can poison the warden to ensure they don't interfere with that kill." Only on a day they've talked;
##     otherwise each acts for itself (Evil.choose_poison_target, choose_kill_target).
##   - Veterans: "they should prioritize the poison + kill combo, as they don't want the Veteran to make it into the final 3/4".
extends RefCounted

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")

static func _evil():
	return load("res://sim/evil.gd")

static func _pair(w) -> Array:
	var d = w.demon()
	var m = w.living_with_role("poisoner")
	if w.evil_plan.is_empty() or w.day < 1 or d == null or not d.alive or m == null or not m.is_evil() or load("res://sim/scripted_case.gd").on(w):
		return []
	return [d, m]


# ---------------------------------------------------------------- evening meetings

## What they have to plan tonight, in words, or "": where the Hexer's curse is, unless the Poisoner has heard; or someone's gift worth planning
## around, whether or not both know of it.
static func needs(w, d, m) -> String:
	var Evil = _evil()
	if C.is_day_demon(str(d.role)):
		return "where today's hex is" if Evil.laid_and_told(w, m) == "" else ""
	for n in w.living_good():
		if Evil.claim_threat(w, n, d) > 0.0 or Evil.claim_threat(w, n, m) > 0.0:
			return "whom to kill and whom to poison"
	return ""

## At the start of the evening, before anyone pairs off: they make for the same public place. Not when either is silenced, or has had
## its talk today. The Hexer keeps to the place it chose, so its curse isn't stopped; otherwise wherever one of them was going.
static func evening(w) -> void:
	w.evil_plan.erase("evening_meeting")
	var pr: Array = _pair(w)
	if pr.is_empty() or w.phase != C.EVENING:
		return
	var d = pr[0]
	var m = pr[1]
	for x in pr:
		if x.silenced or x.working or x.busy_with != "" or x.pair_day == w.day:
			return
	var why: String = needs(w, d, m)
	if why == "" or not w.decision_roll(d, "evil_evening_meeting", Tuning.Evil.EVENING_MEETING_CHANCE, {"why": why}, m.id):
		return
	var public: Array = C.role_def("daykiller").PUBLIC
	var place: String = "tavern"
	for x in pr:
		if str(x.loc) in public:
			place = str(x.loc)
			break
	if C.is_day_demon(str(d.role)) and place != str(d.loc):
		return
	d.loc = place
	m.loc = place
	w.evil_plan["evening_meeting"] = {"day": w.day, "place": place, "with": [d.id, m.id]}
	w.dlog.add("evil_evening_meeting", d.id, m.id, {"loc": place, "why": why}, "%s and %s make for %s to talk: %s." % [d.name, m.name, C.loc_name(place), why])

## The two still to meet this evening, or [].
static func waiting(w) -> Array:
	var mt: Dictionary = w.evil_plan.get("evening_meeting", {})
	if int(mt.get("day", -1)) != w.day or w.phase != C.EVENING:
		return []
	var out: Array = mt["with"].map(func(id): return w.by_id[id])
	return out if out.all(func(x): return x.available() and not x.silenced and x.pair_day != w.day) and out[0].loc == out[1].loc else []


# ---------------------------------------------------------------- targets

## Whether the plan needs its poison to have landed: a Veteran's gift, or the Warden who could save the one to die.
static func rests_on_poison(plan: Dictionary) -> bool:
	return str(plan.get("why", "")) in ["veteran", "the Warden can't save them"]

## Tonight's kill and poison as they agreed them, {night, kill, poison, why}, or {}. Settled once a night, before the Poisoner strikes.
static func agreed(w) -> Dictionary:
	var had: Dictionary = w.evil_plan.get("agreed", {})
	if int(had.get("night", -1)) == w.day:
		return had
	w.evil_plan["agreed"] = _agree(w)
	w.evil_plan["agreed"]["night"] = w.day
	return w.evil_plan["agreed"]

static func _agree(w) -> Dictionary:
	var Evil = _evil()
	var pr: Array = _pair(w)
	if pr.is_empty() or int(pr[0].talked_with.get(pr[1].id, -1)) != w.day:
		return {}
	var d = pr[0]
	var m = pr[1]
	# A Hexer's victim is drawn, not chosen; and one the Demon can only be right about, the Augur that read it Hot, comes first.
	# Nor on a night a Maniac hunts in the Demon's place: it cares nothing for the plan (Michael, Dec 24).
	if C.is_day_demon(str(d.role)) or w.night_killer() != d or Evil.augur_target(w) != "":
		return {}
	Evil.ensure_scapegoat(w)   # this evening's hanging may have taken a frame: never agree to kill the next one (Bailiff on #1476)
	var pool: Array = w.living_good().filter(func(n): return n.breath_doom_night < 0)
	if pool.size() < 2:
		return {}
	# A Veteran it knows of. Not its Demon frame while the kill spares one, with more than four alive; nor someone the Demonologist has promised to ward.
	for n in pool:
		if Evil.known_role(d, n) == "veteran" and not (n.id in w.evil_plan["failed"]) and not (w.living().size() > 4 and n.id == str(w.evil_plan.get("demon_frame", ""))) \
				and not Evil._knows_promised_ward_tonight(d, n.id, w.day):
			w.dlog.add("evil_agree", d.id, m.id, {"kill": n.id, "poison": n.id, "why": "veteran"}, "%s and %s agree: break %s's gift and kill them, before a Veteran can reach the end." % [d.name, m.name, n.name])
			return {"kill": n.id, "poison": n.id, "why": "veteran"}
	var wardens: Array = Evil.likely_wardens(w, m)
	var warden_known: bool = Evil._warden_known(w, d)
	var scores := {}
	var poisons := {}
	var lead := ""
	for n in pool:
		var parts: Dictionary = Evil.kill_parts(w, d, n, warden_known)
		parts["noise"] = snappedf(w.rng.randf() * Tuning.Evil.KILL_NOISE, 0.01)
		scores[n.id] = {"total": snappedf(_sum(parts), 0.01), "parts": parts}
		if lead == "" or scores[n.id].total > scores[lead].total:
			lead = n.id
		var worth: float = _sum(Evil.poison_parts(w, m, n, wardens, "")) + w.rng.randf() * Tuning.Evil.POISON_NOISE
		poisons[n.id] = worth - (Tuning.Evil.TEAM_WASTED_POISON if Evil.poison_wasted_on(w, n, m) != "" else 0.0)
	# What each kill would prove counts here as it does when the Demon chooses alone (Michael, Dec 10 and 11; Bailiff on #1476).
	Evil._weigh_kill_proof(w, scores, {}, lead)
	var proves := {}   # what each lost for it, for the log
	for id in scores:
		if scores[id].parts.has("what_it_proves"):
			proves[id] = scores[id].parts.what_it_proves
	var kills := {}
	# Nobody it would expect to survive, while there's anyone else (Michael, Dec 24): a Veteran whose gift isn't being broken, or a promised ward.
	var open: Array = pool.filter(func(n): return not Evil._expects_to_survive(w, d, n))
	for n in (open if not open.is_empty() else pool):
		kills[n.id] = scores[n.id].total
	var best := {}
	var best_s := -INF
	for k in kills:
		for q in poisons:
			if k == q:
				continue
			var guards: bool = q in wardens and Evil.known_role(d, w.by_id[k]) in C.INFO_ROLES
			var s: float = kills[k] + poisons[q] + (Tuning.Evil.TEAM_WARDEN_BROKEN if guards else 0.0)
			if s > best_s:
				best_s = s
				best = {"kill": k, "poison": q, "why": "the Warden can't save them" if guards else ("the Warden is out of the way" if k in wardens else "one each")}
	w.dlog.add("evil_agree", d.id, m.id, best.merged({"kills": kills, "poisons": poisons, "proves": proves}), "%s and %s agree: kill %s, poison %s (%s)." % [d.name, m.name, w.by_id[best.kill].name, w.by_id[best.poison].name, best.why])
	return best

static func _sum(parts: Dictionary) -> float:
	var t: float = 0.0
	for k in parts:
		t += float(parts[k])
	return t
