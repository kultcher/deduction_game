## Clerk role definition and simulation hooks.
##
## Shape: ROLE_IN_GROUP ({pair, role}) — starts knowing that one of two people holds a
## particular good gift.
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "clerk"
	display_name = "Clerk"
	align = "good"
	kind = "info"
	tags = ["first_night_info"]
	first_night = true
	desc = "Starts knowing that one of two people holds a particular gift."
	shape = "ROLE_IN_GROUP"
	names_a_gift = true
	role_group_key = "pair"
	role_target_pool = "good"


func short_text(d: Dictionary, _src: String, nm: Callable) -> String:
	return "%s = %s?" % [content().role_name(d.get("role", "")), _names(d.get("pair", []), nm)]


func generate_reading(w, n, _ctx: Dictionary, _mind) -> Dictionary:
	var broken: bool = n.gift_broken()
	var st = w.storyteller
	if st != null and st.is_active():
		return _storyteller_reading(w, n, broken, st)
	var targets: Array = w.npcs.filter(func(m): return m != n and not m.is_evil())
	var t = w.pick(targets)
	var other = w.pick(w.npcs.filter(func(m): return m != n and m != t))
	var role: String = t.role
	var ok = true
	if broken:
		role = w.pick(w.case_script.town.filter(func(x): return x != t.role and x != other.role and x != "clerk"))
		ok = false
	var pair: Array = w.shuffled([t.id, other.id])
	return {
		"data": {"pair": pair, "role": role},
		"true": ok,
		"text": "I learned that one of %s is the %s" % [w._names(pair), content().role_name(role)],
	}


## How reluctant a holder of `role` is to claim on the first day (higher: more reluctant). A
## Clerk pair on such a role is slow to confirm, which helps evil (Michael, Dec 6).
static func claim_reluctance(role: String) -> float:
	var rd = content().role_def(role)
	if rd == null:
		return 0.0
	return -(rd.hides_from_demon_claim_term(1) + rd.ongoing_info_claim_term(1))


# ---------------------------------------------------------------- the pair first

## "A cautious or sharp Clerk holds back in public when the role named is one that hides, and speaks to the pair first. A careless one tells the
## town" (Michael, Dec 26; docs/roles/clerk.md): telling the town gives the Demon two leads. How careful `n` is, 0 to 1: by its Privacy or its
## Insight, whichever is higher, above the middle.
static func care(n) -> float:
	return clampf((maxf(float(n.traits.get("privacy", 0.5)), float(n.traits.get("insight", 0.5))) - 0.5) * 2.0, 0.0, 1.0)

## Its reading, honest or made up, that the town hasn't heard. {} if none.
static func _untold(n) -> Dictionary:
	for e in n.info_log:
		if str(e.get("role", "")) == "clerk" and not e.get("shared", false) and not e.get("disowned", false) and not e.get("quiet", false):
			return e
	return {}

## Whom of the pair a careful Clerk still means to speak to before it tells the town. Nobody once the named gift is claimed, few are left, or the
## gift isn't one that hides. A bluffer keeps to the same, so its timing gives nothing away; its teammate already knows.
static func to_tell(w, n) -> Array:
	if n.claim_public or care(n) <= 0.0 or w.living().size() <= 4 or not w.scripted.is_empty():
		return []
	if str(w.evil_plan.get("bluffs", {}).get(n.id, "") if n.is_evil() else n.role) != "clerk":
		return []
	var e: Dictionary = _untold(n)
	if e.is_empty() or claim_reluctance(str(e.data.get("role", ""))) <= 0.0 or w.standing_claims().any(func(pc): return str(pc["role"]) == str(e.data.role)):
		return []
	var key: String = load("res://sim/gifts.gd").telling_key(e)
	return e.data.get("pair", []).filter(func(p): return p != n.id and w.by_id.has(p) and w.by_id[p].alive and not n.told_to.has("%s|%s" % [p, key]) \
		and not (n.is_evil() and w.by_id[p].is_evil()))


func score_public_claim(w, n, parts: Dictionary) -> void:
	super(w, n, parts)
	if not to_tell(w, n).is_empty():
		parts["pair_first"] = -Tuning.Roles.CLERK.pair_first_claim * care(n)


## In a private talk with one of the pair, it tells them.
func maybe_tell_pair(w, n, l) -> bool:
	if not l.id in to_tell(w, n):
		return false
	var e: Dictionary = _untold(n)
	load("res://sim/social.gd")._deliver(w, n, l, {"kind": "reading", "entry": e, "about": "", "from": n.id, "key": load("res://sim/gifts.gd").telling_key(e), "lie": n.is_evil()})
	w.dlog.think(n.id, "clerk_pair_first", "Tells %s, one of its pair, before it tells the town." % l.name, {"to": l.id, "role": str(e.data.role)})
	return true


## The Storyteller's Clerk reading (Phase 2). Healthy: whose role is named, and who stands
## beside them, are its choices; leaning evil, a role slow to claim early and a partner with a
## reason to hide, so the pair can't quickly confirm itself (Michael, Dec 6). Broken: a
## mistaken reading; leaning evil it names an evil soul's planned bluff with them in the pair.
## The Martyr is rare in either seat and as the role named, in a broken reading too: if only a
## broken one named it freely, a Martyr in the pair would mean poison (Michael, Dec 10).
func _storyteller_reading(w, n, broken: bool, st) -> Dictionary:
	var targets: Array = w.npcs.filter(func(m): return m != n and not m.is_evil())
	var rare := func(m): return st.soul_proves_itself(m)
	var rare_role := func(r): return st.role_proves_itself(str(r))
	var pair: Array
	var role: String
	if not broken:
		var t = st.choose(w, "clerk_named", st.hold_back(targets, rare), func(m): return claim_reluctance(str(m.role)), {"for": n.id}, true)
		var others: Array = w.npcs.filter(func(m): return m != n and m != t)
		var other = st.choose(w, "clerk_partner", st.hold_back(others, rare), func(m): return 0.0 if m.is_evil() else claim_reluctance(str(m.role)), {"for": n.id}, true)
		role = str(t.role)
		pair = [t.id, other.id]
	else:
		# No broken reading clears evil's Demon frame (Michael, Dec 12): a Clerk's word names a
		# good role, so a broken one never seats the Demon frame, unless nobody else is left.
		var df: String = load("res://sim/evil_frames.gd").frame(w, "demon")
		var not_df := func(arr: Array) -> Array:
			var kept: Array = arr.filter(func(m): return m.id != df)
			return kept if not kept.is_empty() else arr
		var plausible: Array = []
		var bluffs: Dictionary = w.evil_plan.get("bluffs", {})
		for eid in bluffs:
			var b: String = str(bluffs[eid])
			if w.by_id.has(eid) and eid != n.id and b in w.case_script.town and b != "clerk":
				plausible.append({"evil": eid, "role": b})
		# None left is fine: the arbitrary reading is always there.
		plausible = st.hold_back(plausible, func(o): return rare_role.call(o.role), 0)
		var pick = st.choose_mistaken(w, "clerk_mistaken", plausible, [{"arbitrary": true}], {"for": n.id})
		if pick.has("evil"):
			role = str(pick.role)
			var partners: Array = not_df.call(w.npcs.filter(func(m): return m != n and m.id != pick.evil and str(m.role) != role))
			var partner = st.choose(w, "clerk_mistaken_partner", st.hold_back(partners, rare), Callable(), {"for": n.id}, true)
			pair = [pick.evil, partner.id]
		else:
			var t = st.choose(w, "clerk_mistaken_named", st.hold_back(not_df.call(targets), rare), Callable(), {"for": n.id}, true)
			var other = st.choose(w, "clerk_mistaken_partner", st.hold_back(not_df.call(w.npcs.filter(func(m): return m != n and m != t)), rare), Callable(), {"for": n.id}, true)
			var roles: Array = w.case_script.town.filter(func(x): return x != t.role and x != other.role and x != "clerk")
			role = str(st.choose(w, "clerk_mistaken_role", st.hold_back(roles, rare_role), Callable(), {"for": n.id}, true)) if not roles.is_empty() else str(t.role)
			pair = [t.id, other.id]
		st.note_reading(w, st.broken_cause(n), n, pair, role, "neither holds it")
	pair = [pair[1], pair[0]] if st.rng.randf() < 0.5 else pair
	return {
		"data": {"pair": pair, "role": role},
		"true": not broken,
		"text": "I learned that one of %s is the %s" % [w._names(pair), content().role_name(role)],
	}


func generate_bluff_reading(w, n, plan: Dictionary, _s: String, mate, _asked: Array) -> Dictionary:
	if w.day != 0:
		return {}
	var C = content()
	# Michael, Nov 18: a Scion or Demon may blend in instead, by "confirming" a good
	# townsperson who claimed early. Nobody has claimed yet on the first night, so it is told
	# as a cover now and changed, if still untold, once a good townsperson has claimed
	# (Evil.blend_clerk_readings). Its telling isn't held back for it.
	# It rolls BLUFF_BLEND_PROB as the exception, not Evil.blend_chance: a Demon or Scion's Clerk leans
	# toward covering a teammate and confirms an early claimer only 35% of the time, where other gifts'
	# blend leans the other way on a first reading (Michael, Nov 18, on #264; kept Dec 18).
	if load("res://sim/evil.gd").blends_in(w, n) and w.chance(Tuning.Evil.BLUFF_BLEND_PROB):
		plan["clerk_blend_" + n.id] = true
	var other = w.pick(w.living_good())
	var role: String = plan["bluffs"].get(mate.id, w.pick(w.case_script.town))
	var pair: Array = w.shuffled([mate.id, other.id])
	var why = "vouched for %s, a fellow evil, as the %s" % [mate.id, content().role_name(role)]
	var entry: Dictionary = {
		"data": {"pair": pair, "role": role},
		"text": "I learned that one of %s is the %s" % [w._names(pair), C.role_name(role)],
	}
	return {"entry": entry, "why": why}


func fake_medium_reading(w, n, dd, _s: String, _sg, _d, _goods: Array, other: Callable, e: Dictionary, _demon_implicated: bool) -> Dictionary:
	# Back a teammate's bluff.
	var C = content()
	var team_mates: Array = w.evil_team().filter(func(x): return x != n and x.alive)
	var claimed: Array = team_mates.filter(func(x): return x.claim_public and C.ROLES.get(x.claimed_role, {}).get("align", "") == "good")
	if claimed.is_empty():
		return {}
	var m = w.pick(claimed)
	var o3 = other.call([])
	if o3 == null:
		return {}
	var pair: Array = w.shuffled([m.id, o3.id])
	e["data"] = {"pair": pair, "role": m.claimed_role}
	e["text"] = "I learned that one of %s is the %s" % [w._names(pair), C.role_name(m.claimed_role)]
	return {"entry": e, "why": "made up a reading from the late Clerk %s that backed the claim of %s, a fellow evil" % [dd.id, m.id], "frames": false}


## The same role on a pair with a bystander in one place (FabricationCheck: a better lie).
func bluff_alternatives(w, n, _plan: Dictionary, _s: String, _mate, entry: Dictionary) -> Array:
	var d: Dictionary = entry.get("data", {})
	var pair: Array = d.get("pair", [])
	var out: Array = []
	for i in range(pair.size()):
		for b in bluff_bystanders(w, n):
			if b in pair:
				continue
			var p2: Array = pair.duplicate()
			p2[i] = b
			out.append({"entry": {"data": {"pair": p2, "role": d.get("role", "")}, "text": "I learned that one of %s is the %s" % [w._names(p2), content().role_name(str(d.get("role", "")))]}, "why": "names %s instead" % str(p2)})
	return cap_alternatives(w, out)
