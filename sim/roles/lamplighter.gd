## Lamplighter role definition and simulation hooks.
##
## Shape: GROUP_COUNT (walkers mode: each night, walks the lamp route through every
## block and learns how many other people were out).
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "lamplighter"
	display_name = "Lamplighter"
	align = "good"
	kind = "info"
	tags = ["ongoing_info", "night_walker"]
	night_walk = true
	desc = "Each night, walks the lamp route and learns how many other people were out."
	shape = "GROUP_COUNT"
	count_mode = "walkers"


func short_text(d: Dictionary, _src: String, _nm: Callable) -> String:
	return "%d others out" % d.get("count", 0)


func generate_reading(w, n, ctx: Dictionary, _mind) -> Dictionary:
	if ctx.get("lamp", null) != n:
		return {}
	var broken: bool = n.gift_broken()
	var count: int = w.night_walkers.filter(func(wk): return wk["id"] != n.id).size()
	var truth: int = count
	var st = w.storyteller
	if broken and st != null and st.is_active():
		count = _broken_count(w, n, truth, maxi(3, w.living().size() - 1), st)
		if count != truth:
			st.note_reading(w, st.broken_cause(n), n, [], count, truth)
	elif broken:
		count = w._other_than(truth, 0, maxi(3, w.living().size() - 1))
	return {
		"data": {"count": count},
		"true": count == truth,
		"text": "walking the lamps, I counted %d other%s out" % [count, "" if count == 1 else "s"],
	}


## Whether `role` is a gift that takes its holder out at night (a walking claim).
func _walks(role: String) -> bool:
	var C = content()
	return role != "" and C.has_role_def(role) and C.role_def(role).night_walk


## What an evil Storyteller would have a broken lamp count (Storyteller batch 4; Michael,
## Dec 7), or -1 for none:
## - evil has several walking bluffs: a count that backs every walking claim (as many as the
##   town's walking claims, or one over the truth if that's more);
## - evil has one walking bluff and the good have at least two walking claims: one under, so a
##   claimant's outing doesn't add up (one under the walking claims, or the truth if that's lower).
## The walking claims are the living others' public ones (and evil's planned bluffs).
func evil_count(w, n, truth: int, top: int) -> int:
	var evil_walk: int = 0
	for e in w.evil_team():
		if not e.alive or e == n:
			continue
		var bluff: String = str(w.evil_plan.get("bluffs", {}).get(e.id, ""))
		if bluff == "" and e.claim_public:
			bluff = str(e.claimed_role)
		if _walks(bluff):
			evil_walk += 1
	var good_walk: int = w.living_good().filter(func(m): return m != n and m.claim_public and _walks(str(m.claimed_role))).size()
	var claims: int = evil_walk + good_walk
	var c: int = -1
	if evil_walk >= 2:
		c = maxi(claims, truth + 1)
	elif evil_walk == 1 and good_walk >= 2:
		c = mini(truth, claims) - 1
	if c < 0 or c > top or c == truth:
		return -1
	return c


## A broken lamp count: never the truth. Plausible is evil's count where it has one, else one off
## the truth; arbitrary the other counts the gift could give.
func _broken_count(w, n, truth: int, top: int, st) -> int:
	var plausible: Array = []
	var ec: int = evil_count(w, n, truth, top)
	if ec >= 0:
		plausible.append(ec)
	else:
		for c in [truth + 1, truth - 1]:
			if c >= 0 and c <= top:
				plausible.append(c)
	var arbitrary: Array = []
	for c in range(0, top + 1):
		if c != truth and not (c in plausible):
			arbitrary.append(c)
	var picked = st.choose_mistaken(w, "lamplighter_broken", plausible, arbitrary, {"for": n.id, "truth": truth})
	return int(picked) if picked != null else truth


func generate_bluff_reading(w, _n, _plan: Dictionary, _s: String, _mate, _asked: Array) -> Dictionary:
	var cnt: int = clampi(w.night_walkers.size() + w.pick([-1, 0, 1]), 0, w.living().size() - 1)
	var why: String = "made up a plausible count of walkers"
	var entry: Dictionary = {
		"data": {"count": cnt},
		"text": "walking the lamps, I counted %d other%s out" % [cnt, "" if cnt == 1 else "s"],
	}
	return {"entry": entry, "why": why}


func public_sighting_allowed(w, n, b: Dictionary) -> bool:
	var where: String = n.history.get(w.time_key(b.day, 3), "home:" + n.home_block)
	return b.block == (where.trim_prefix("night:") if where.begins_with("night:") else n.home_block)


func uses_night_duty_alibi(_w, n, _nd: int, was_out: bool) -> bool:
	return (n.claim_public or n.max_tier >= 3) and ((n.role == "lamplighter" and was_out) or n.is_evil())


func night_duty_alibi(w, n, nd: int, was_out: bool, block: String, mind, block_name_fn: Callable) -> Dictionary:
	if not uses_night_duty_alibi(w, n, nd, was_out):
		return {}
	if n.is_evil():
		block = block if was_out else n.home_block
		w.dlog.think(n.id, "lie", "Claimed their gift as the %s took them out %s." % [content().role_name(n.claimed_role), content().spoken_when(nd, -1)], {"lie": true})
	return {
		"handled": true,
		"line": mind.say_voiced(n, "duty_lamplighter", "Walking the lamp route, as I do every night."),
		"fact": {
			"kind": "sighting",
			"subject": [n.id],
			"block": block,
			"day": nd,
			"phase": 3,
			"source": n.id,
			"duty_claim": true,
			"duty": "lamplighter",
			"text": "%s says they were out on %s on night %d (the lamp route)." % [n.name, block_name_fn.call(block), nd],
		},
		"vantage": block,
		"how": "street",
	}


func pressed_night_line(_w, _n, _fact: Dictionary, _night: int, when: String, alternate: bool, _block_name_fn: Callable) -> String:
	return ("My lamp route still accounts for my being out %s." if alternate else "I was out on my lamp route %s. I haven't changed that account.") % when


func pressed_night_slots(_w, _n, _fact: Dictionary, _night: int, when: String, _block_name_fn: Callable) -> Dictionary:
	return {"when": when}


## A count one higher or lower (FabricationCheck: a better lie).
func bluff_alternatives(w, _n, _plan: Dictionary, _s: String, _mate, entry: Dictionary) -> Array:
	var cur: int = int(entry.get("data", {}).get("count", 0))
	var out: Array = []
	for c in [cur - 1, cur + 1]:
		if c < 0 or c > w.living().size() - 1:
			continue
		out.append({"entry": {"data": {"count": c}, "text": "walking the lamps, I counted %d other%s out" % [c, "" if c == 1 else "s"]}, "why": "counts %d out instead" % c})
	return out
