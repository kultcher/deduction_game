## Evil drops a planned Lamplighter bluff once it learns a Night Watch is in play (Michael, Dec 22).
## The two gifts both watch the night, so a real Night Watch can show a made-up count wrong.
##   - What counts as learning it: a good soul's claim, public or heard in private; a Night Watch
##     reading, passed on or not; or a reading that puts a Night Watch in play (a Clerk's naming two
##     people is enough). Not one evil made up, nor one its Poisoner broke, unless it's the Night
##     Watch's own: that still shows the gift is held. A Registrar's list only says one of its three
##     is in play, so it isn't enough.
##   - Only before evil has claimed, or told anyone a reading of the bluff: after that it's committed.
##   - It takes a spare from evil's bluff list, one that stays home at night first, otherwise the
##     next on the list. With no spare it guesses at a gift on the script that nobody it knows of
##     holds, so an accidental double claim is unlikely (`guess`).
## Only what this evil soul could know is used: never the deal itself.
extends RefCounted

const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")

const OLD: String = "lamplighter"
const RIVAL: String = "nightwatch"


static func _meeting():
	return load("res://sim/mind_meeting.gd")


## The drop itself, for evil soul n. Returns whether it switched.
static func drop(w, n) -> bool:
	if w.evil_plan.is_empty() or not n.is_evil() or not n.alive or n.turned or n.claim_public or str(n.claimed_role) != "":
		return false
	if str(w.evil_plan.get("bluffs", {}).get(n.id, "")) != OLD:
		return false
	if str(n.dialogue_memory.get("double_claim", {}).get("role", "")) == OLD:
		return false  # a double claim it chose (MindMeeting.choose_double_claim)
	if _committed(w, n):
		return false
	var why: String = learned_of(w, n, RIVAL)
	if why == "":
		return false
	var used: Array = w.evil_plan["bluffs"].values()
	var told_window: bool = Evil.has_shared_window_sighting(w, n)
	var spares: Array = w.bluffs.filter(func(r): return r != OLD and r not in used and learned_of(w, n, str(r)) == "" and not (r == "monitor" and told_window))
	var new: String = ""
	var how: String = "a spare"
	if not spares.is_empty():
		var home: Array = spares.filter(func(r): return not Evil._walks(str(r)))
		new = str(home[0] if not home.is_empty() else spares[0])
	else:
		new = guess(w, n, told_window)
		how = "a guess, with no spare left"
	if new == "":
		return false
	_meeting()._change_bluff(w, n, OLD, new)
	w.dlog.think(n.id, "bluff_switch", "A Night Watch is in play (%s), so the Lamplighter is a poor bluff; switched to the %s (%s)." % [why, C.role_name(new), how],
		{"from": OLD, "to": new, "why": "a Night Watch is in play: %s" % why, "how": how})
	return true


## Whether n has told anyone it holds the Lamplighter, or a reading of it.
static func _committed(w, n) -> bool:
	if n.info_log.any(func(e): return e.get("fake", false) and str(e.get("role", "")) == OLD and e.get("shared", false)):
		return true
	for k in n.told_to:
		var key: String = str(k)
		if key.contains("|reading:") and key.ends_with(":" + OLD):
			return true
	return w.npcs.any(func(o): return o != n and str(o.known_claims.get(n.id, {}).get("role", "")) == OLD)


## How n knows gift `role` is in play, in words for the log, or "" if it doesn't.
static func learned_of(w, n, role: String) -> String:
	for pc in w.standing_claims():
		if str(pc.get("role", "")) == role and _good(w, str(pc.get("who", ""))):
			return "%s claimed it" % w.by_id[pc["who"]].name
	for id in n.known_claims:
		if str(n.known_claims[id].get("role", "")) == role and _good(w, str(id)):
			return "it heard %s holds it" % w.by_id[id].name
	for k in n.intel:
		var it: Dictionary = n.intel[k]
		var about: String = str(it.get("about", ""))
		match str(it.get("kind", "")):
			"heard_claim":
				if str(it.get("role", "")) == role and _good(w, about):
					return "word of %s's claim" % w.by_id[about].name
			"heard_reading":
				if it.get("entry") is Dictionary and _good(w, about) and _shows(w, about, it["entry"], role):
					return "a %s reading it heard" % C.role_name(str(it["entry"].get("role", "")))
	# Told before the town, by its reader or passed on for a dead one (Evil.note_told_town).
	for o in w.npcs:
		if o.is_evil():
			continue
		for e in o.info_log:
			if Evil.told_town(w, o.id, int(e.get("day", -1)), str(e.get("role", "")), bool(e.get("late", false))) and _shows(w, o.id, e, role):
				return "a %s reading told to the town" % C.role_name(str(e.get("role", "")))
	return ""


static func _good(w, id: String) -> bool:
	return w.by_id.has(id) and not w.by_id[id].is_evil()


## Whether good soul `holder`'s reading e shows that someone holds `role`: its own gift, or the gift
## it names. A named gift counts for nothing in a reading evil made up or broke.
static func _shows(w, holder: String, e: Dictionary, role: String) -> bool:
	if e.get("fake", false):
		return false
	if str(e.get("role", "")) == role:
		return true
	return str(e.get("data", {}).get("role", "")) == role and not Evil.evil_poisoned_reading(w, holder, e)


## With no spare: a gift on the script that n has no sign anyone holds, and that no teammate bluffs.
## Gifts it has reason to think likelier held go last: one of a family someone hinted at, or on a
## Registrar's list. Then one that stays home at night comes first; the seed settles what's left.
## "" if there's none.
static func guess(w, n, told_window: bool) -> String:
	var sc = w.case_script
	if sc == null:
		return ""
	var used: Array = w.evil_plan["bluffs"].values()
	var hinted: Array = _hinted(w, n)
	var tiers: Array = [[], [], [], []]
	for r0 in sc.town:
		var r: String = str(r0)
		if r in [OLD, RIVAL] or r in used or str(C.ROLES.get(r, {}).get("align", "")) != "good":
			continue
		if (r == "monitor" and told_window) or learned_of(w, n, r) != "":
			continue
		tiers[(2 if r in hinted else 0) + (1 if Evil._walks(r) else 0)].append(r)
	for t in tiers:
		if not t.is_empty():
			return str(w.decision_pick(n, "lamp_bluff_guess", t, {"hinted": hinted}))
	return ""


## The gifts n has a hint of: a family a good soul said its gift belongs to, or a Registrar's list.
static func _hinted(w, n) -> Array:
	var out: Array = []
	for k in n.intel:
		var it: Dictionary = n.intel[k]
		if str(it.get("package", "")) != "" and _good(w, str(it.get("about", ""))):
			for r in C.HINT_PACKAGES.get(str(it["package"]), {}).get("roles", []):
				out.append(str(r))
	var lists: Array = []
	for k in n.intel:
		var it: Dictionary = n.intel[k]
		if str(it.get("kind", "")) == "heard_reading" and it.get("entry") is Dictionary and _good(w, str(it.get("about", ""))):
			lists.append(it["entry"])
	for o in w.npcs:
		if not o.is_evil():
			for e in o.info_log:
				if Evil.told_town(w, o.id, int(e.get("day", -1)), str(e.get("role", "")), bool(e.get("late", false))):
					lists.append(e)
	for e in lists:
		if not e.get("fake", false) and e.get("data", {}).get("roles") is Array:
			for r in e["data"]["roles"]:
				out.append(str(r))
	return out
