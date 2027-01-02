## What evil's Medium says a dead person was: a gift, or a Burden, that they never told the town, as a real one can learn once nothing better is left
## (Michael, Dec 29: "Evil can bluff the same"; docs/roles/medium.md, Part 3, row 5).
##   - What evil knows of them it says truly, since they may have told others the same.
##   - Else, where its frame has claimed a gift or a Burden, it says the dead held that one, so the frame looks like a liar.
##   - Else it's a guess that crosses nobody evil knows of: harmless, as many a real one's is.
## Never one a teammate claims or means to, which it would give the lie to; nor anything the town knows of the dead already; nor "Delusional", which they
## never knew. What it has said once, no one of evil's says otherwise.
## `raw`: the Storyteller's broken Medium, whose message must be false.
extends RefCounted

const C = preload("res://sim/content.gd")
const Burdens = preload("res://sim/burdens.gd")
const TOLD: Array = ["marked", "ill_omened", "unrequited"]   # those their holder knows of

static func _evil():
	return load("res://sim/evil.gd")

## The gift evil has said a dead person held, or "".
static func gift_said(w, id: String) -> String:
	return str(w.evil_plan.get("dead_gift_said", {}).get(id, ""))

## The gifts evil has already given the dead other than `id`, in its Medium's words or as a reading they confided. Two people can't hold one gift, so giving it
## again would prove one of the two a lie (Codex on #1737).
static func gifts_elsewhere(w, id: String) -> Array:
	var out: Array = []
	var said: Dictionary = w.evil_plan.get("dead_gift_said", {})
	for who in said:
		if str(who) != id:
			out.append(str(said[who]))
	for key in w.evil_plan.get("dead_inventions", {}):
		var rec: Dictionary = w.evil_plan["dead_inventions"][key]
		if str(rec.get("dead", "")) != id and bool(rec.get("on", false)):
			out.append(str(rec.entry.get("role", "")))
	return out

## Whether a Burden for the dead `id` would be one more than the case has (usually one), counting what evil has already said: its Medium's word on
## others of the dead, and a teammate's own claim. Even a different Burden would prove one of them a lie (Beadle and Codex on #1737).
static func _burdens_spent(w, id: String) -> bool:
	var said: Dictionary = w.evil_plan.get("dead_burden_said", {})
	var bluffs: Dictionary = w.evil_plan.get("burden_bluffs", {})
	var spent: int = said.keys().filter(func(who): return str(who) != id).size() + bluffs.keys().filter(func(who): return str(bluffs[who]) != "").size()
	return spent >= int(w.case_script.secrets_in_play)

## One message of the kind, {"item", "why", "frames"}, or {}. `frame`: whom it would harm, "" when it's to harm nobody.
static func option(w, n, dd, frame: String, raw: bool = false) -> Dictionary:
	if dd.is_evil():
		return {}   # an evil person's hearth gives neither
	if frame != "" and not w.by_id[frame].alive:
		frame = ""
	var found: Array = [_gift(w, n, dd, frame, raw), _burden(w, n, dd, frame, raw)].filter(func(o): return not o.is_empty())
	return {} if found.is_empty() else (found[0] if found.size() == 1 else w.pick(found))

## Once said: evil keeps to it.
static func note(w, dd, item: Dictionary) -> void:
	if str(item.type) == "gift":
		w.evil_plan.get_or_add("dead_gift_said", {})[dd.id] = str(item.role)
	elif str(item.type) == "burden":
		w.evil_plan.get_or_add("dead_burden_said", {})[dd.id] = str(item.secret)

static func _team(w) -> Array:
	return w.npcs.filter(func(x): return x.is_evil())

static func _gift(w, n, dd, frame: String, raw: bool) -> Dictionary:
	if gift_said(w, dd.id) != "" and not raw:
		return {}
	# The town has heard what they were, or claimed to be.
	if dd.claim_public or w.public_claims.any(func(c): return str(c.who) == dd.id) or dd.info_log.any(func(e): return e.get("shared", false)) \
			or dd.told_to.keys().any(func(k): return str(k) == "medium|gift" or str(k).begins_with("medium|guard:")):
		return {}
	# Only a gift the Workshop's card takes (C.GOOD_ROLES), or the card would give it away (Herald, Dec 31).
	var ours: Array = []
	for x in _team(w):
		ours.append_array([str(x.claimed_role), str(w.evil_plan.get("bluffs", {}).get(x.id, ""))])
	var elsewhere: Array = [] if raw else gifts_elsewhere(w, dd.id)
	var fits := func(r: String) -> bool: return r != "" and not r in ours and not r in elsewhere and r in C.GOOD_ROLES and not (raw and r == str(dd.role))
	var why: String = ""
	var role: String = "" if raw else _evil().known_role(n, dd)
	if role == "" and not raw:
		role = _invented(w, dd)   # a teammate has given a reading in it already
	var frames: bool = false
	if role != "":
		why = "named the late %s's gift, the %s, which evil knew of" % [dd.id, role]
	elif frame != "" and w.by_id[frame].claim_public and fits.call(str(w.by_id[frame].claimed_role)):
		role = str(w.by_id[frame].claimed_role)
		frames = true
		why = "gave the late %s the gift %s claims, the %s, so that %s looks like a liar" % [dd.id, frame, role, frame]
	else:
		var open: Array = _evil().fitting_dead_gifts(w, n).filter(fits)
		if open.is_empty():
			return {}
		role = w.pick(open)
		why = "guessed at the late %s's gift, the %s, which nobody claims" % [dd.id, role]
	return {} if not fits.call(role) else {"item": {"type": "gift", "role": role, "lie": role != str(dd.role)}, "why": why, "frames": frames}

## The gift of a reading evil has already said they confided (Evil.dead_invention), or "".
static func _invented(w, dd) -> String:
	for key in w.evil_plan.get("dead_inventions", {}):
		var rec: Dictionary = w.evil_plan["dead_inventions"][key]
		if str(rec.get("dead", "")) == dd.id and bool(rec.get("on", false)):
			return str(rec.entry.get("role", ""))
	return ""

static func _burden(w, n, dd, frame: String, raw: bool) -> Dictionary:
	if w.case_script == null or dd.secret_public or dd.told_to.has("medium|burden") or (not raw and str(w.evil_plan.get("dead_burden_said", {}).get(dd.id, "")) != ""):
		return {}
	var ours: Array = _team(w).map(func(x): return str(w.evil_plan.get("burden_bluffs", {}).get(x.id, "")))
	if not raw and _burdens_spent(w, dd.id):
		return {}
	var omen: String = str(w.evil_plan.get("omen_holder", ""))   # evil knows who that is
	var open: Array = TOLD.filter(func(k): return Burdens.on_script(w, k) and not k in ours and not (raw and k == str(dd.secret_mod)) and (raw or k != "ill_omened" or omen in ["", dd.id]))
	var known: Array = open.filter(func(k): return not raw and dd.id in Burdens.known_claimants(w, n, k))
	var kind: String = ""
	var why: String = ""
	var frames: bool = false
	if not known.is_empty():
		kind = known[0]
		why = "named the late %s's Burden, %s, which evil knew of" % [dd.id, kind]
	else:
		var theirs: Array = open.filter(func(k): return frame in Burdens.public_claimants(w, k)) if frame != "" else []
		if not theirs.is_empty():
			kind = theirs[0]
			frames = true
			why = "gave the late %s the Burden %s claims, %s, so that %s looks like a liar" % [dd.id, frame, kind, frame]
		else:
			open = open.filter(func(k): return Burdens.known_claimants(w, n, k).is_empty() and not Burdens.ruled_out_by_proof(w, n, k))
			if open.is_empty():
				return {}
			kind = w.pick(open)
			why = "guessed at a Burden for the late %s, %s, which nobody claims" % [dd.id, kind]
	var item: Dictionary = {"type": "burden", "secret": kind, "lie": kind != str(dd.secret_mod)}
	if kind == "unrequited":
		var knows: bool = not known.is_empty() and w.by_id.has(str(dd.beloved))
		var loved: Array = w.living_good().filter(func(x): return x != n and x != dd)
		if not knows and loved.is_empty():
			return {}
		item["beloved"] = str(dd.beloved) if knows else w.pick(loved).id
	return {"item": item, "why": why, "frames": frames}
