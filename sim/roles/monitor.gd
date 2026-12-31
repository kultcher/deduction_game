## Monitor role definition and simulation hooks.
##
## Shape: MONITOR (each night from Night 1, learns the role of one person who walked
## abroad on their home block, or that no one walked by their house). Home-block only
## (night_walk: false). Never receives window street sightings.
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "monitor"
	display_name = "Monitor"
	align = "good"
	kind = "info"
	tags = ["ongoing_info", "role_id"]
	min_gift_day = 1
	night_walk = false
	marked_registers = true
	desc = "Each night (not the night before you arrived), learns the role of one person who walked abroad on their home block, or that no one walked by their house. Never receives window night sightings."
	shape = "MONITOR"


func is_valid_gift_time(observed_at: Dictionary) -> bool:
	return int(observed_at.get("day", -1)) >= min_gift_day and str(observed_at.get("phase", "")) == "night"


func is_ongoing_info() -> bool:
	return true


func short_text(d: Dictionary, _src: String, _nm: Callable) -> String:
	var C = content()
	var bname: String = C.block_name(str(d.get("block", ""))).trim_prefix("the ")
	if bool(d.get("walked", false)):
		return "%s: a %s walked" % [bname, C.role_name(str(d.get("role", "")))]
	return "%s: nobody walked" % bname


func _spoken_text(block: String, walked: bool, role: String) -> String:
	var C = content()
	var bname: String = C.block_name(block)
	if walked:
		return "I learned that a %s was abroad on %s" % [C.role_name(role), bname]
	return "no one walked by my house"


func generate_reading(w, n, _ctx: Dictionary, _mind) -> Dictionary:
	if w.day < min_gift_day:
		return {}
	var C = content()
	var blk: String = n.home_block
	var broken: bool = n.gift_broken()
	var active_script_roles: Array = (w.case_script.town + w.case_script.minions + w.case_script.demons) if (w.case_script != null and not w.case_script.town.is_empty()) else (C.GOOD_ROLES + C.EVIL_ROLES)

	# Living night walkers whose path crossed Monitor's home block (excluding self)
	var walkers: Array = []
	for wk in w.night_walkers:
		if wk["id"] != n.id and blk in wk.get("path", [wk["block"]]):
			var wn = w.by_id.get(wk["id"])
			if wn != null and wn.alive:
				walkers.append(wn)

	var true_walked: bool = not walkers.is_empty()
	var true_role: String = ""      # what the gift reads (a Marked soul may read as evil)
	var real_role: String = ""      # who actually walked by
	var marked_triggered: bool = false
	var st = w.storyteller
	var chosen = null
	if true_walked:
		# Batch 3 (Michael, Dec 6): which walker is read is the Storyteller's. Leaning evil, a good
		# walker (an evil one's real role would expose it); leaning good, an evil one.
		chosen = st.choose(w, "monitor_walker", walkers, func(m): return -1.0 if m.is_evil() else 1.0, {"for": n.id}) if st != null else w.pick(walkers)
		# Then, on that side, someone whose gift normally stays home comes first: the town can check later why they were out (Michael, Dec 28).
		if st != null and st.is_active() and not _stays_home(str(chosen.role)):
			var odd: Array = walkers.filter(func(m): return m.is_evil() == chosen.is_evil() and _stays_home(str(m.role)))
			if not odd.is_empty():
				chosen = st.choose(w, "monitor_stays_home", odd, Callable(), {"for": n.id})
		true_role = chosen.role
		real_role = chosen.role
		# One roll, as everywhere else: a Marked soul registers at the Storyteller's per-lean rate
		# (MARKED_EVIL_CHANCE with it off, World.registers_evil's).
		var reg: bool = false
		if chosen.secret_mod == "marked" and not chosen.is_evil():
			reg = st.marked_check(w, n, chosen, "evil", Tuning.Setup.MARKED_EVIL_CHANCE) if st != null else w.registers_evil(chosen)
		if reg:
			var evil_script: Array = (w.case_script.demons + w.case_script.minions) if (w.case_script != null and not w.case_script.minions.is_empty()) else C.EVIL_ROLES
			true_role = str(w.pick(evil_script))
			marked_triggered = true

	var walked: bool = true_walked
	var role: String = true_role
	var why: String = ""

	if broken and st != null and st.is_active():
		why = "poisoned" if n.poisoned else "delusional"
		var got: Array = _broken_reading(w, n, walkers, true_role, active_script_roles, st)
		walked = bool(got[0])
		role = str(got[1])
		st.note_reading(w, st.broken_cause(n), n, [chosen.id] if chosen != null else [], role if walked else "nobody", real_role if true_walked else "nobody")
	elif broken:
		var b_why: String = "poisoned" if n.poisoned else "delusional"
		why = b_why
		if not true_walked:
			walked = true
			role = str(w.pick(active_script_roles))
		else:
			if w.chance(1.0 - Tuning.Roles.MONITOR_BROKEN_WALKED_CHANCE):
				walked = false
				role = ""
			else:
				walked = true
				var other_roles: Array = active_script_roles.filter(func(r): return r != true_role)
				role = str(w.pick(other_roles)) if not other_roles.is_empty() else str(w.pick(active_script_roles))
	elif marked_triggered:
		why = "a Marked soul reads as evil"
		if st != null:
			st.note_reading(w, "marked", n, [chosen.id], true_role, real_role)

	var data: Dictionary = {"block": blk, "walked": walked}
	if walked and role != "":
		data["role"] = role

	# Measured against who really walked by: a Marked misreading is false (as the Dowser's is).
	var is_true: bool = (walked == true_walked) and (not walked or role == real_role)
	var entry: Dictionary = {
		"data": data,
		"true": is_true,
		"text": _spoken_text(blk, walked, role),
	}
	if why != "":
		entry["why"] = why
	return entry


static func _known_role_of(w, n, target) -> String:
	if target == null:
		return ""
	if target.claim_public and str(target.claimed_role) != "":
		return str(target.claimed_role)
	if n != null and n.known_claims.has(target.id):
		var kr: String = str(n.known_claims[target.id].get("role", ""))
		if kr != "":
			return kr
	if n != null:
		var Evil = load("res://sim/evil.gd")
		for it in n.intel.values():
			if str(it.get("kind", "")) in ["heard_claim", "heard_reading"] and not bool(it.get("anon", false)) \
					and str(it.get("about", "")) == target.id and Evil.plausibly_heard(n, it):
				var ir: String = str(it.get("role", ""))
				if ir != "":
					return ir
	return ""


static func _known_walker(w, n, target) -> bool:
	if n == null or target == null:
		return false
	for b in n.beliefs:
		if str(b.get("kind", "")) == "saw" and int(b.get("phase", -1)) == content().NIGHT \
				and str(b.get("who", "")) == target.id:
			return true
	var Evil = load("res://sim/evil.gd")
	for it in n.intel.values():
		if str(it.get("kind", "")) == "walker" and str(it.get("about", "")) == target.id \
				and Evil.plausibly_heard(n, it):
			return true
	return false


## The gifts claimed by people who, by their claim, would have crossed `blk` tonight, so that a real Monitor there would have learned of one
## (Michael, Dec 27; playtest 76676, for the Lamplighter; Dec 28 for every gift that walks, a teammate's claim included). Not someone evil
## frames, whom "nobody walked" would catch out, nor a gift the dead claimed. A teammate's agreed bluff counts before it's claimed too, once the two have
## talked (Michael, Dec 30: "Go with option A on Monitor"; playtest 97629, note 9: Constance said nobody had walked by, the night before Desmond claimed to
## be the Lamplighter, and that was the most of what turned the town on Desmond). A pair who never talked can still clash.
static func _claimed_past(w, n, s: String, blk: String) -> Array:
	var Frames = load("res://sim/evil_frames.gd")
	var dead: Dictionary = _dead_claims(w)
	var out: Array = []
	for m in w.living():
		if m == n or m.id == s or Frames.is_frame(w, m.id):
			continue
		var r: String = ""
		if not m.is_evil():
			r = _known_role_of(w, n, m)
		elif m.claim_public:
			r = str(m.claimed_role)
		elif n.talked_with.has(m.id):
			r = str(w.evil_plan.get("bluffs", {}).get(m.id, ""))
		if r != "" and r != "monitor" and not dead.has(r) and not r in out and _would_cross(w, m, r, blk):
			out.append(r)
	return out


## Whether `m`, claiming `r`, would have been on `blk` tonight: a Lamplighter passes every house, and any other gift that walks sets out from
## its own door. A Medium has somewhere to go only after the Demon's first kill, and with one victim, everyone knows where. A teammate's own
## made-up report says where it was. Where anyone else went isn't known yet tonight.
static func _would_cross(w, m, r: String, blk: String) -> bool:
	if r == "lamplighter":
		return true
	if not bool(content().ROLES.get(r, {}).get("night_walk", false)):
		return false
	if r == "medium":
		var victims: Array = w.npcs.filter(func(x): return not x.alive and str(x.death_cause) == "demon" and int(x.death_day) < w.day)
		return not victims.is_empty() and (str(m.home_block) == blk or (victims.size() == 1 and str(victims[0].home_block) == blk))
	return str(m.home_block) == blk or (m.is_evil() and m.info_log.any(func(e): return e.get("fake", false) and str(e.get("role", "")) == r \
		and int(e.get("day", -1)) == w.day and str(e.get("data", {}).get("block", "")) == blk))


static func _seen_on_block_tonight(w, n, blk: String) -> Array:
	var out: Array = []
	if n == null or blk == "":
		return out
	var Evil = load("res://sim/evil.gd")
	for b in n.beliefs:
		if str(b.get("kind", "")) != "saw" or int(b.get("phase", -1)) != content().NIGHT \
				or int(b.get("day", -1)) != w.day or str(b.get("block", "")) != blk:
			continue
		var who_id: String = str(b.get("who", ""))
		if who_id == "" or who_id == n.id or Evil.is_teammate(w, n, who_id):
			continue
		var who = w.by_id.get(who_id)
		if who != null and who.alive and not (who in out):
			out.append(who)
	return out


## The gifts claimed by people who died before today: they can't have been out.
static func _dead_claims(w) -> Dictionary:
	var out: Dictionary = {}
	for m in w.npcs:
		if not m.alive and int(m.death_day) < w.day and m.claim_public and str(m.claimed_role) != "":
			out[str(m.claimed_role)] = true
	return out


static func _forbidden_bluff_roles(w, n, plan: Dictionary, blk: String = "") -> Dictionary:
	var forbid: Dictionary = _dead_claims(w)
	forbid["monitor"] = true
	var bluffs: Dictionary = plan.get("bluffs", {})
	for m in w.evil_team():
		if m != n:
			var br: String = str(bluffs.get(m.id, ""))
			if br != "":
				forbid[br] = true
			# Never name a living teammate's real evil role on their own block (comes close to outing them).
			if blk != "" and m.alive and str(m.home_block) == blk and str(m.role) != "":
				forbid[str(m.role)] = true
	return forbid


## The evil role a lie names to point at `s`, who lives on `blk`: for the Demon frame, the Demon this town has, if it walked to a kill that
## night; otherwise a Minion that fits (FalseMinion). Never one at random (Michael, Dec 28).
static func _framing_roles(w, s: String, fits: Array, forbid: Dictionary, night: int) -> Array:
	var d = w.demon()
	if d != null and s != "" and s == load("res://sim/evil_frames.gd").frame(w, "demon") and not content().is_day_demon(str(d.role)) and not forbid.has(str(d.role)) \
			and not w.evil_team().any(func(m): return m.role == "maniac") and load("res://sim/evil.gd").strike_block(w, night) != "":
		return [str(d.role)]
	return fits


func generate_bluff_reading(w, n, plan: Dictionary, s: String, mate, _asked: Array) -> Dictionary:
	if w.day < min_gift_day:
		return {}
	var C = content()
	var blk: String = n.home_block
	var forbid: Dictionary = _forbidden_bluff_roles(w, n, plan, blk)
	var fits: Array = load("res://sim/false_minion.gd").for_night(w, n, blk, w.day).filter(func(r): return not forbid.has(r))
	var past: Array = _claimed_past(w, n, s, blk)

	var seen_tonight: Array = _seen_on_block_tonight(w, n, blk)
	var seen_claimed: Array = []
	for who in seen_tonight:
		var wr: String = _known_role_of(w, n, who)
		if wr != "" and not forbid.has(wr) and not (wr in seen_claimed):
			seen_claimed.append(wr)

	var sg = w.by_id.get(s)
	var sg_on_blk: bool = sg != null and sg.alive and str(sg.home_block) == blk
	var sg_role: String = ""
	if sg_on_blk:
		var kr: String = _known_role_of(w, n, sg)
		if kr != "" and not forbid.has(kr) and (bool(C.ROLES.get(kr, {}).get("night_walk", false)) or _known_walker(w, n, sg)):
			sg_role = kr

	var framing: Array = _framing_roles(w, s, fits, forbid, w.day) if sg_on_blk else []

	# Prior fake Monitor readings: prefer staying consistent with an earlier named Minion while it still fits.
	var prior_valid: Array = []
	for e in n.info_log:
		if e.get("fake", false) and str(e.get("role", "")) == "monitor":
			var pr: String = str(e.get("data", {}).get("role", ""))
			if pr != "" and pr in fits and not (pr in prior_valid):
				prior_valid.append(pr)

	var why: String = ""
	var walked: bool = false
	var role: String = ""

	if not seen_tonight.is_empty():
		if not seen_claimed.is_empty():
			walked = true
			role = str(w.pick(seen_claimed))
			why = "claimed a %s was abroad on %s, matching a walker seen there" % [C.role_name(role), C.block_name(blk)]
		elif sg_role != "":
			walked = true
			role = sg_role
			why = "claimed a %s was abroad on %s, pointing at %s's claimed gift" % [C.role_name(role), C.block_name(blk), s]
		elif not past.is_empty():
			walked = true
			role = str(w.pick(past))
			why = "claimed a %s was abroad on %s, as someone who claims to be one would have passed" % [C.role_name(role), C.block_name(blk)]
		elif not fits.is_empty():
			walked = true
			role = str(w.pick(fits))
			why = "claimed a %s was abroad on %s (someone was seen there)" % [C.role_name(role), C.block_name(blk)]
		else:
			walked = false
			why = "claimed nobody walked on %s (no role it could safely name)" % C.block_name(blk)
	elif sg_on_blk and (sg_role != "" or not framing.is_empty()) and w.chance(0.6):
		walked = true
		if sg_role != "":
			role = sg_role
			why = "claimed a %s was abroad on %s, matching %s's claimed gift" % [C.role_name(role), C.block_name(blk), s]
		else:
			if not prior_valid.is_empty() and w.chance(0.4):
				role = str(w.pick(prior_valid))
			else:
				role = str(w.pick(framing))
			why = "claimed a %s was abroad on %s, to point at %s, evil's scapegoat" % [C.role_name(role), C.block_name(blk), s]
	elif not past.is_empty():
		# Its cover: a real Monitor would have learned of whoever passed (_claimed_past). This is instead of "nobody", whichever way it came to that.
		walked = true
		role = str(w.pick(past))
		why = "claimed a %s was abroad on %s, as someone who claims to be one would have passed" % [C.role_name(role), C.block_name(blk)]
	elif mate != null and mate != n and mate.alive and w.chance(0.4):
		walked = false
		why = "claimed nobody walked on %s, to cover %s, a fellow evil" % [C.block_name(blk), mate.id]
	else:
		# Nobody to account for and nobody to frame: nobody walked, or a Minion that isn't in play and fits the night, never any role at random
		# (Michael, Dec 28).
		walked = (not fits.is_empty()) and w.chance(0.5)
		if walked:
			role = str(w.pick(prior_valid)) if (not prior_valid.is_empty() and w.chance(0.4)) else str(w.pick(fits))
			why = "claimed a %s was abroad on %s, a Minion that isn't in play" % [C.role_name(role), C.block_name(blk)]
		else:
			why = "claimed nobody walked on %s" % C.block_name(blk)

	var data: Dictionary = {"block": blk, "walked": walked}
	if walked and role != "":
		data["role"] = role
	var entry: Dictionary = {
		"data": data,
		"text": _spoken_text(blk, walked, role),
	}
	return {"entry": entry, "why": why}


func fake_medium_reading(w, n, dd, s: String, sg, _d, _goods: Array, _other: Callable, e: Dictionary, _demon_implicated: bool) -> Dictionary:
	var C = content()
	var blk: String = dd.home_block
	var forbid: Dictionary = _forbidden_bluff_roles(w, n, w.evil_plan, blk)
	var night: int = int(e.get("day", w.day))
	var fits: Array = load("res://sim/false_minion.gd").for_night(w, n, blk, night).filter(func(r): return not forbid.has(r))
	if sg != null and str(sg.home_block) == blk:
		fits = _framing_roles(w, s, fits, forbid, night)
	var sg_known: String = _known_role_of(w, n, sg) if (sg != null and str(sg.home_block) == blk) else ""
	var sg_ok: bool = sg_known != "" and not forbid.has(sg_known) and (bool(C.ROLES.get(sg_known, {}).get("night_walk", false)) or _known_walker(w, n, sg))
	var role: String = ""
	if sg_ok and (fits.is_empty() or w.chance(0.6)):
		role = sg_known
	elif not fits.is_empty():
		role = str(w.pick(fits))
	else:
		return {}
	e["data"] = {"block": blk, "walked": true, "role": role}
	e["text"] = _spoken_text(blk, true, role)
	return {"entry": e, "why": "made up a reading from the late Monitor %s that a %s was abroad on %s, to point at %s" % [dd.id, C.role_name(role), C.block_name(blk), s], "frames": true}


func check_public_sighting_pregate(_w, _n, b: Dictionary, _mind) -> int:
	if str(b.get("how", "")) == "window":
		return -1
	return 0


func override_night_sightings(_w, n, nd: int, reported: Array = []) -> Dictionary:
	if not n.is_evil():
		return {}
	# Evil bluffing Monitor: the night asked about only, already cleared of teammates and
	# of anything seen from where they say they weren't; and never a window sighting.
	var filtered: Array = reported.filter(func(b): return b.get("kind") == "saw" and int(b.get("day", -1)) == nd and str(b.get("how", "")) != "window")
	return {"handled": true, "reported": filtered}


## Whether whoever has `role` normally stays home: a gift that doesn't walk, or a Demon that kills from where it sleeps (Codex on #1668).
static func _stays_home(role: String) -> bool:
	return not _walks(role) and (not content().is_demon(role) or content().is_day_demon(role))


static func _walks(role: String) -> bool:
	return bool(content().ROLES.get(role, {}).get("night_walk", false))


## A broken Monitor's reading, [walked, role] (Michael, Dec 28; docs/roles/monitor.md, Part 1). `passers`: everyone who crossed its street. Never "a
## Monitor", nor the role of anyone who passed, nor `read`, which its gift would have shown. Every false reading has a purpose:
##   - an evil passer bluffing a gift that walks is backed up: it names that gift;
##   - it names a Minion that isn't in play and fits the night, by the rules evil's bluff keeps (FalseMinion.for_night);
##   - or it casts doubt on a good person (_doubts). Leaning evil, only on one the town already suspects.
func _broken_reading(w, n, passers: Array, read: String, roles: Array, st) -> Array:
	var ctx: Dictionary = {"for": n.id, "truth": read if not passers.is_empty() else "nobody"}
	var pools: Dictionary = broken_pools(w, n, passers, read, st)
	var picked = st.choose_mistaken(w, "monitor_broken", pools.plausible, pools.arbitrary, ctx)
	if picked == null:
		# Nothing with a purpose fits: "nobody" if someone passed, else a role that walks.
		var left: Array = roles.filter(func(r): return not r in _never(passers, read))
		var walking: Array = left.filter(func(r): return _walks(str(r)))
		picked = NOBODY if not passers.is_empty() else st.choose_mistaken(w, "monitor_broken", walking if not walking.is_empty() else left, [], ctx)
	return [false, ""] if picked == null or str(picked) == NOBODY else [true, str(picked)]


const NOBODY = "~nobody"

## What it draws from: {plausible, arbitrary}, as Storyteller.choose_mistaken takes them. Leaning evil it's a plausible one.
static func broken_pools(w, n, passers: Array, read: String, st) -> Dictionary:
	var never: Array = _never(passers, read)
	var backed: Array = []
	for m in passers.filter(func(x): return x.is_evil()):
		var bluff: String = str(m.claimed_role) if m.claim_public else str(w.evil_plan.get("bluffs", {}).get(m.id, ""))
		if _walks(bluff) and not bluff in never and not bluff in backed:
			backed.append(bluff)
	if not backed.is_empty():
		return {"plausible": backed, "arbitrary": []}
	var minions: Array = load("res://sim/false_minion.gd").for_night(w, n, n.home_block, w.day).filter(func(r): return not r in never)
	var rank: Array = st.town_rank(w)
	var doubts: Array = _doubts(w, n, passers, never, func(_m): return true)
	return {"plausible": minions + _doubts(w, n, passers, never, func(m): return st.is_suspected(rank, m.id)), "arbitrary": doubts if not doubts.is_empty() else minions}

static func _never(passers: Array, read: String) -> Array:
	return ["monitor", read] + passers.map(func(m): return str(m.role))

## What would cast doubt on a good person `on` picks (Michael, Dec 28): "nobody", when one whose gift walks did pass, so that they look like a liar; or
## the walking gift of one who was elsewhere, so that their account of the night looks wrong. Not a gift that stays home, which only an Unrequited
## would explain, so the story would soon fall apart; nor of someone the town has seen proven good.
static func _doubts(w, n, passers: Array, never: Array, on: Callable) -> Array:
	var able: Callable = func(m): return m != n and not m.is_evil() and _walks(str(m.role)) and not w.proven_good(m.id) and on.call(m)
	var out: Array = []
	if passers.any(able):
		out.append(NOBODY)
	for m in w.living():
		if not m in passers and able.call(m) and not str(m.role) in never and not str(m.role) in out:
			out.append(str(m.role))
	return out
