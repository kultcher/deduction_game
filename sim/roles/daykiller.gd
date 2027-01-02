## The Hexer: a demon that kills without walking (docs/demon_types_plan.md, step 3).
## By day it hexes a public place it's standing in; that night a random good regular of the
## place (someone who works there or haunts it) dies at home, wards and the Warden checked as
## usual. The draw ignores wards. It never night-walks; the kill still leaves a trace.
extends "res://sim/role_def.gd"

func _init() -> void:
	id = "daykiller"
	display_name = "Hexer"
	align = "evil"
	kind = "evil"
	day = true
	status = "experimental"
	desc = "Once per day, may lay a hex at its current location. Each night, the hex is consumed, and one good person who works or haunts the hexed location dies."
	shape = "NONE"


## The good regulars of a place: living good NPCs who work there or haunt it.
static func regulars(w, loc: String) -> Array:
	return w.living_good().filter(func(n): return n.work == loc or loc in n.haunts)


const PUBLIC: Array = ["tavern", "well", "chapel", "bakery", "wharf", "smithy", "mill", "graveyard"]


## The good townsperson the Hexer most wants dead, by the list every Demon weighs its victims by (Evil.kill_parts;
## Michael, Dec 23), or null when nobody is worth going out of its way for. Someone who can only be the Augur that
## read it Hot comes first (Evil.augur_target).
static func preferred_target(w, dk, evil):
	var augur: String = evil.augur_target(w)
	if augur != "":
		return w.by_id[augur]
	var best = null
	var best_s: float = 0.0
	for n in w.living_good():
		var s: float = evil.hex_worth(w, dk, n)
		if s > best_s:
			best_s = s
			best = n
	return best


## Where the Hexer spends a free phase (world.start_phase; `idle` is its ordinary choice).
## It may go where its preferred target is working; and on an evening it hasn't hexed yet it
## goes out to a public place with good regulars rather than staying home (Nov 10).
func free_location(w, dk, idle: String, evil) -> String:
	var C = content()
	if dk.role != id or not dk.alive or dk.hex_day == w.day or w.day < 1:
		return idle
	# Someone who can only be the Augur that read it Hot comes before any plan it has named (Michael, Dec 23).
	var target = preferred_target(w, dk, evil)
	var seek: bool = target != null and w.phase in target.work_phases and target.work in PUBLIC \
		and w.decision_roll(dk, "hex_seek_target", Tuning.Roles.HEXER.seek_target_chance, {"target": target.id}, target.work)
	if seek and target.id == evil.augur_target(w):
		return target.work
	# It leans towards the place it told its own it would hex today (Michael, Dec 24: "it doesn't 100% have to hold to those
	# plans, but they can give a lean").
	var planned: String = plan_for(w, dk, w.day)
	if planned != "" and not regulars(w, planned).is_empty() and w.decision_roll(dk, "hex_keep_plan", Tuning.Roles.HEXER.plan_keep_chance, {}, planned):
		w.dlog.think(dk.id, "hex_go_out", "Goes to %s, where it told the others it would lay today's hex." % C.loc_name(planned))
		return planned
	if seek:
		return target.work
	if w.phase == C.EVENING and (not idle in PUBLIC or regulars(w, idle).is_empty()):
		var best: String = busiest(w, target)
		if best != "":
			w.dlog.think(dk.id, "hex_go_out", "Hasn't hexed today: goes out to %s for the evening." % C.loc_name(best))
			return best
	return idle


## The public place with the most good regulars, one its preferred target frequents counting for two more; "" with none.
static func busiest(w, target, but: String = "") -> String:
	var best: String = ""
	var best_n: int = 0
	var prefer: Array = ([target.work] + target.haunts) if target != null else []
	for l in prefer + PUBLIC:
		if not l in PUBLIC or l == but:
			continue
		var n_regs: int = regulars(w, l).size() + (2 if l in prefer else 0)
		if regulars(w, l).size() > 0 and n_regs > best_n:
			best_n = n_regs
			best = l
	return best


## Talking with its own, the Hexer says where it means to lay the next day's hex (Michael, Dec 24: "have the Hexer share its plans
## for the *next* day"), so the Poisoner can leave that place's people alone that night (Evil.told_of_hex). Named once for each day,
## and passed on like any of evil's notes (Evil.share_intel). Not its own workplace, unless there's nowhere else.
func name_plan(w, dk, evil) -> void:
	# In the evening, with today's still to lay: where it's about to (Michael, Dec 24).
	if dk.role == id and dk.alive and dk.is_evil() and w.day >= 1 and w.phase == content().EVENING and dk.hex_day != w.day and str(dk.loc) in PUBLIC \
			and not regulars(w, dk.loc).is_empty() and plan_for(w, dk, w.day) != str(dk.loc):
		evil.add_intel(w, dk, "hex_plan", "", 0.0, "is about to hex %s, on day %d" % [content().loc_name(dk.loc), w.day], {"loc": dk.loc, "for_day": w.day})
	if dk.role != id or not dk.alive or not dk.is_evil() or plan_for(w, dk, w.day + 1) != "":
		return
	var target = preferred_target(w, dk, evil)
	var loc: String = busiest(w, target, str(dk.work))
	if loc == "":
		loc = busiest(w, target)
	if loc == "":
		return
	evil.add_intel(w, dk, "hex_plan", "", 0.0, "means to hex %s on day %d" % [content().loc_name(loc), w.day + 1], {"loc": loc, "for_day": w.day + 1})


## Where `m` has heard the Hexer means to lay its hex on this day, or "": the Hexer's own plan, or one passed on. A hanged Hexer's
## plans die with it: a Scion that rises names its own (Bailiff on #1473).
static func plan_for(w, m, day: int) -> String:
	var loc: String = ""
	for k in m.intel:
		var it: Dictionary = m.intel[k]
		if str(it.get("kind", "")) == "hex_plan" and int(it.get("for_day", -1)) == day and str(it.get("from", "")) == w.demon_id:
			loc = str(it.get("loc", ""))   # the last it heard
	return loc


## The Hexer's day gift runs at the end of each day phase (hex_decision), once the
## Demonologist's place is known; nothing happens at the start.
func run_day_gift(_w, _dk, _mind, _evil) -> void:
	pass


## Once a day, in a public place, the Hexer may hex where it stands. Likelier as the day goes
## on (it marks by the evening if it can), keener on a busy place with threats in it, and
## wary of its own workplace, and of the Demonologist watching with too few others about.
func hex_decision(w, dk, evil) -> void:
	var C = content()
	if dk.role != id or not dk.alive or not dk.is_evil() or dk.hex_day == w.day or w.day < 1:
		return
	if dk.at_home() or not C.LOCATIONS.has(dk.loc):
		return
	var regs: Array = regulars(w, dk.loc)
	if regs.is_empty():
		return
	var threat: float = 0.0
	for n in regs:
		threat += evil.hex_worth(w, dk, n)
	threat /= float(regs.size())
	var p: float = Tuning.Roles.HEXER.phase_probs[w.phase]
	p += Tuning.Roles.HEXER.threat_slope * threat + Tuning.Roles.HEXER.busy_slope * float(regs.size() - 1)
	if dk.loc == dk.work:
		p -= Tuning.Roles.HEXER.own_work_penalty
	var cover: int = w.living().filter(func(m): return m.id != dk.id and m.loc == dk.loc).size()
	var watched: bool = w.phase != C.EVENING and w.phase_player_loc == dk.loc and cover < int(Tuning.Roles.HEXER.cover_needed)
	if watched:
		p -= Tuning.Roles.HEXER.watched_penalty
	# At the place it named it's likelier to lay it, and elsewhere it's likelier to wait, until the evening.
	var planned: String = plan_for(w, dk, w.day)
	if planned != "" and not regulars(w, planned).is_empty():
		p += Tuning.Roles.HEXER.plan_lean * (1.0 if dk.loc == planned else -1.0)
	if w.phase == C.EVENING:
		p = maxf(p, Tuning.Roles.HEXER.evening_floor)
	if not w.decision_roll(dk, "hex_this_phase", clampf(p, 0.0, 1.0), {"regulars": regs.size(), "threat": threat, "watched": watched, "cover": cover}, dk.loc):
		return
	dk.hex_day = w.day
	dk.hex_loc = dk.loc
	w.dlog.add("hex", dk.id, "", {"loc": dk.loc, "regulars": regs.map(func(n): return n.id), "threat": snappedf(threat, 0.01), "planned": planned},
		"%s hexes %s: tonight one of its good regulars dies." % [dk.name, C.loc_name(dk.loc)])
	# A note it passes on when it next talks with its own (Evil.share_intel), so the Poisoner can leave that place's people
	# alone (Michael, Dec 24). If they don't talk again before night, the Poisoner never hears of it.
	evil.add_intel(w, dk, "hex", "", 0.0, "hexed %s on day %d" % [C.loc_name(dk.loc), w.day], {"loc": dk.loc})


## Tonight's victim: a random good regular of today's hexed place, wards ignored. "" when
## nothing was hexed today or nobody's left to draw.
func night_victim(w, dk) -> String:
	var C = content()
	if dk == null or not dk.alive or dk.hex_day != w.day or dk.hex_loc == "":
		return ""
	var regs: Array = regulars(w, dk.hex_loc)
	if regs.is_empty():
		w.dlog.add("hex_empty", dk.id, "", {"loc": dk.hex_loc}, "The hex on %s finds no one." % C.loc_name(dk.hex_loc))
		return ""
	var v = w.pick(regs)
	w.dlog.add("hex_victim", dk.id, v.id, {"loc": dk.hex_loc, "drawn_from": regs.map(func(n): return n.id)},
		"The hex on %s falls on %s." % [C.loc_name(dk.hex_loc), v.name])
	return v.id
