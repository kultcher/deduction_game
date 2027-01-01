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
	desc = "Each night, walks every block in town and learns how many other people were out that night."
	shape = "GROUP_COUNT"
	count_mode = "walkers"


func short_text(d: Dictionary, _src: String, _nm: Callable) -> String:
	var count: int = int(d.get("count", 0))
	return "%d other%s out" % [count, "" if count == 1 else "s"]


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
##
## Without an evil count, plausible is the claim baseline (claim_baseline) -1, 0 or +1, never the
## truth, as an evil Lamplighter bluff counts (Michael, Dec 21; Quill). Its offset is drawn once per
## broken Lamplighter and kept while it still gives a count that isn't the truth, so a broken gift
## doesn't swing night to night where a bluffer wouldn't. The note keeps the baseline and offset.
func _broken_count(w, n, truth: int, top: int, st) -> int:
	var plausible: Array = []
	var ec: int = evil_count(w, n, truth, top)
	var base: int = claim_baseline(w, n, w.evil_plan)
	if ec >= 0:
		plausible.append(ec)
	else:
		var kept = st.lamp_offsets.get(n.id, null)
		if kept != null and base + int(kept) != truth and base + int(kept) >= 0 and base + int(kept) <= top:
			st.note(w, "lamplighter_count", {"reader": n.id, "baseline": base, "offset": int(kept), "truth": truth, "kept": true})
			return base + int(kept)
		for c in [base - 1, base, base + 1]:
			if c != truth and c >= 0 and c <= top and not (c in plausible):
				plausible.append(c)
	var arbitrary: Array = []
	for c in range(0, top + 1):
		if c != truth and not (c in plausible):
			arbitrary.append(c)
	var picked = st.choose_mistaken(w, "lamplighter_broken", plausible, arbitrary, {"for": n.id, "truth": truth, "baseline": base})
	if picked == null:
		return truth
	if ec < 0 and absi(int(picked) - base) <= 1:
		st.lamp_offsets[n.id] = int(picked) - base
	st.note(w, "lamplighter_count", {"reader": n.id, "baseline": base, "offset": int(picked) - base, "truth": truth, "kept": false})
	return int(picked)


## An evil Lamplighter bluff's count (Michael, Dec 21; playtest 73956: Bartholomew's counts were all
## over the place). The baseline is who evil can say was out: every living good soul with a
## claimed walking gift or a claimed Unrequited, the Demon if it walked to kill, and teammates whose
## bluff walks. So it drops as claimed walkers die. Then an offset of -1, 0 or +1, its direction
## chosen once and kept (bluff_offset).
func generate_bluff_reading(w, n, plan: Dictionary, _s: String, _mate, _asked: Array) -> Dictionary:
	w.pick([-1, 0, 1])  # the old count's draw, still taken so the world's stream doesn't shift (as Warden.first_guard_night's pick)
	var base: int = claim_baseline(w, n, plan)
	var off: Dictionary = bluff_offset(w, n, plan)
	var cnt: int = clampi(base + int(off["offset"]), 0, maxi(0, w.living().size() - 1))
	var why: String = "counted the walkers evil can vouch for (%d%s)%s" % [base, ", with the killer it would have met" if n == w.demon() and _killer_walked(w) else "", ("" if int(off["offset"]) == 0 else ", %+d to %s" % [int(off["offset"]), str(off["why"])])]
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


## Who could be said to be out tonight, as evil's Lamplighter bluff and the Storyteller's broken count
## both read it (Quill, Dec 21: one helper for both): living
## good souls with a claimed walking gift or a claimed Unrequited, the Demon if it walked to kill
## (not a day-killing Demon, nor before the first kill night), and teammates whose bluff walks.
## The reader itself never counts, but the town's Demon does when the reader is that Demon.
func claim_baseline(w, n, plan: Dictionary) -> int:
	var C = content()
	var Burdens = load("res://sim/burdens.gd")
	var unrequited: Array = Burdens.public_claimants(w, "unrequited")
	var c: int = 0
	for m in w.living_good():
		if m == n:
			continue
		if (m.claim_public and _walks(str(m.claimed_role))) or m.id in unrequited:
			c += 1
	var d = w.demon()
	for e in w.evil_team():
		if not e.alive or e == n or e == d:
			continue
		var bluff: String = str(plan.get("bluffs", {}).get(e.id, ""))
		if bluff == "" and e.claim_public:
			bluff = str(e.claimed_role)
		if _walks(bluff):
			c += 1
	if d != null and d.alive:
		# From the Demon's first walking night: night 0 for a delayed Demon (the Breathstealer picks
		# its victim then), else night 1; never a day-killing Demon (Codex on #1198).
		# The Demon bluffing the Lamplighter counts one too: an honest one would have met whoever killed, and leaving itself
		# out told the town nobody had (Michael, Dec 27; playtest 69657).
		if _killer_walked(w) or (d != n and _walks(str(plan.get("bluffs", {}).get(d.id, "")))):
			c += 1
	return c

func _killer_walked(w) -> bool:
	return w.day >= load("res://sim/evil.gd").first_walk_night(w) and w.demon() != null and not content().is_day_demon(str(w.demon().role))

## The offset's direction, chosen once per bluffer and kept while its reason holds (Michael, Dec 21;
## small calls Beadle's, listed in the PR):
## - -1 to frame a claimed walker (somebody good, whom evil is framing, who has claimed a gift that walks or an Unrequited love: the count
##   leaves them short), and only then ("lean high", Michael, Dec 28; docs/roles/lamplighter.md, Part 3);
## - +1 to imply a walking Minion the script lists but isn't in play (the Poisoner or the
##   Changeling), or to back a teammate's Confessor bluff;
## - 0 when none applies.
## Framing comes first, then implying or backing a Confessor. A teammate who walks unclaimed needs no hiding: the baseline already leaves them
## out, and one less again could say nobody was out on a night the Demon killed (maintenance report, Dec 28).
func bluff_offset(w, n, plan: Dictionary) -> Dictionary:
	if not plan.has("lamp_offset"):
		plan["lamp_offset"] = {}
	var cur: Dictionary = plan["lamp_offset"].get(n.id, {})
	if not cur.is_empty() and _offset_reason_holds(w, n, plan, str(cur.get("reason", ""))):
		return cur
	var pick: Dictionary = {"offset": 0, "why": "", "reason": ""}
	for reason in ["frame", "imply", "confessor"]:
		if _offset_reason_holds(w, n, plan, reason):
			pick = {"offset": -1 if reason == "frame" else 1, "reason": reason,
				"why": {"frame": "frame a claimed walker", "imply": "suggest a walking Minion that isn't there",
					"confessor": "back a Confessor's outing"}[reason]}
			break
	plan["lamp_offset"][n.id] = pick
	return pick

func _offset_reason_holds(w, n, plan: Dictionary, reason: String) -> bool:
	match reason:
		"frame":
			# Only whoever evil is framing (Michael, Dec 28): one low is easily caught by a sighting, one high hardly ever.
			var loves: Array = load("res://sim/burdens.gd").public_claimants(w, "unrequited")
			return w.living_good().any(func(m): return m != n and load("res://sim/evil_frames.gd").is_frame(w, m.id) and ((m.claim_public and _walks(str(m.claimed_role))) or m.id in loves))
		"imply":
			var sc = w.case_script
			if sc == null:
				return false
			for r in ["poisoner", "changeling"]:
				if r in sc.minions and not w.npcs.any(func(o): return str(o.role) == r):
					return true
			return false
		"confessor":
			return w.evil_team().any(func(e): return e.alive and e != n and str(plan.get("bluffs", {}).get(e.id, "")) == "confessor")
	return false
