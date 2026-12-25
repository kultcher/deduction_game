## Coroner role definition and simulation hooks (docs/roles/coroner.md; Michael, Dec 25). It replaced the Executor.
##
## Once a game, just before a meeting, it secretly chooses someone. The morning after they die it learns their side, and every role
## whose working ability chose them (AbilityLog.roles_on). One that never dies tells it nothing.
##
## The reading: {"target", "chosen": the day it chose them, "align": "good" | "evil", "roles": [ids, sorted, each once]}. No roles is a
## real answer: nothing chose them. "partial": true when some are held back.
## Before that it keeps its choice to itself. It may tell one person it trusts, as a card of its own dated when it's told:
## {"target", "chosen", "assigned": true}. That says what the Coroner did, so a broken gift never changes it (Lantern, Dec 25).
extends "res://sim/role_def.gd"

const AbilityLog = preload("res://sim/ability_log.gd")
## By this day's meeting it chooses whether or not anyone tempting has come forward: waiting longer risks dying first.
const LAST_DAY = 2


func _init() -> void:
	id = "coroner"
	display_name = "Coroner"
	align = "good"
	kind = "info"
	tags = ["evil_id", "role_id"]
	desc = "Once per case, before a meeting, secretly chooses someone. The morning after they die, learns their alignment, and every role whose ability chose them."
	shape = "CORONER"
	marked_registers = true


func is_valid_gift_time(observed_at: Dictionary) -> bool:
	# The reading comes in the morning. Whom it chose is told whenever it confides that.
	return int(observed_at.get("day", -1)) >= 1


## Its person has died, or the reading is in (Michael, Nov 20: spent one-shots
## score nothing).
func kill_claim_spent(w, n) -> bool:
	return n.coroner_resolved or (n.coroner_target != "" and not (w.by_id.has(n.coroner_target) and w.by_id[n.coroner_target].alive))


func gift_live_tonight(w, n) -> bool:
	if n.coroner_resolved:
		return false
	if n.coroner_target == "":
		return true
	return w.by_id.has(n.coroner_target) and w.by_id[n.coroner_target].alive


## Until its list is in, it hides as a gift still to come does. With the list, the gift is spent, so it tells the town.
func score_public_claim(w, n, parts: Dictionary) -> void:
	if n.coroner_resolved:
		parts["one_shot_gift"] = Tuning.Roles.ONE_SHOT_GIFT_CLAIM
	else:
		parts["gift_keeps_giving"] = _still_to_come(w)


func score_reveal_cost(w, n, parts: Dictionary) -> void:
	if not n.coroner_resolved:
		parts["gift_keeps_giving"] = -_still_to_come(w)


func score_disclosure_tier(w, n, gift_terms: Dictionary) -> void:
	if not n.coroner_resolved:
		gift_terms["gift_keeps_giving"] = _still_to_come(w)


func _still_to_come(w) -> float:
	return Tuning.Roles.ONGOING_INFO_EARLY_CLAIM if w.day <= 1 else Tuning.Roles.ONGOING_INFO_CLAIM_D2


func implicated(d: Dictionary) -> Array:
	return [str(d.target)] if str(d.get("align", "")) == "evil" else []


func clears(d: Dictionary) -> Array:
	return [str(d.target)] if str(d.get("align", "")) == "good" else []


func short_text(d: Dictionary, _src: String, nm: Callable) -> String:
	var who: String = nm.call(str(d.get("target", "")))
	if d.get("assigned", false):
		return "Chose %s" % who
	var roles: Array = d.get("roles", [])
	# In full for one or two; more won't fit a small card, so those are the bare names (Michael, Dec 25).
	var by: String = listed(roles) if roles.size() <= 2 else ", ".join(PackedStringArray(roles.map(func(r): return content().role_name(r))))
	if not d.has("align"):
		return "%s: %s" % [who, "chosen by " + by if by != "" else "nothing chose them"]
	# Their side first, and the list in small type below ("\n"). Wording approved by Michael, Dec 25.
	return "%s was %s,\n%s" % [who, str(d.align), "chosen by " + by if by != "" else "and nothing chose them"]


## "the Demon and the Seer", "the Demon, the Poisoner and the Seer"; "" for none.
static func listed(roles: Array) -> String:
	var names: Array = roles.map(func(r): return "the " + load("res://sim/content.gd").role_name(str(r)))
	if names.size() < 2:
		return "" if names.is_empty() else names[0]
	return "%s and %s" % [", ".join(PackedStringArray(names.slice(0, -1))), names[-1]]


func _chosen_text(tgt_name: String, chosen: int) -> String:
	return "I chose %s, before the meeting on day %d. If they die, I'll learn what was done to them" % [tgt_name, chosen]


## The reading in plain words (a draft: the spoken lines are Herald's and Michael's).
func _reading_text(tgt_name: String, d: Dictionary) -> String:
	var parts: Array = []
	if d.has("align"):
		parts.append("%s was %s" % [tgt_name, d.align])
	var by: String = listed(d.get("roles", []))
	if by == "":
		parts.append("no ability had ever chosen them" if d.has("align") else "no ability had ever chosen %s" % tgt_name)
	else:
		parts.append("%s had chosen %s" % [by, "them" if d.has("align") else tgt_name])
	return "I learned that " + ", and that ".join(PackedStringArray(parts))


## As its teller says it (Michael, Dec 25; docs/design/coroner_lines.md), or "" for the plain words: a reading without a side, or in the
## Executor's shape, which evil's bluff still has.
func voiced_reading(w, n, e: Dictionary, _audience: String) -> String:
	var d: Dictionary = e.get("data", {})
	if not w.by_id.has(str(d.get("target", ""))):
		return ""
	var roles: Array = d.get("roles", [])
	var slots: Dictionary = {"target": w.by_id[str(d.target)].name, "roles": ", ".join(PackedStringArray(roles.map(func(r): return content().role_name(r))))}
	if d.get("assigned", false):
		return _voice(n, "coroner_chose", slots) if d.has("chosen") else ""
	if not str(d.get("align", "")) in ["good", "evil"] or not d.has("roles"):
		return ""
	var side: String = _voice(n, "coroner_" + str(d.align), slots)
	var list: String = _voice(n, "coroner_none" if roles.is_empty() else "coroner_list", slots)
	return side + " " + list if side != "" and list != "" else ""


static func _voice(n, key: String, slots: Dictionary) -> String:
	return load("res://sim/dialogue.gd").voice_line(n.id, key, "", slots)


# ---------------------------------------------------------------- choosing

## Just before a meeting (World.open_meeting). It chooses once it knows of someone claiming a gift worth taking from the town, before the
## town or to it in private; by the second day's meeting, someone anyway (Michael, Dec 25).
func choose_before_meeting(w, n) -> void:
	if n == null or not n.alive or n.is_evil() or n.coroner_target != "" or w.day < 1:
		return
	var why: String = "claims a gift the town can't spare"
	var pick: String = _tempting(w, n)
	if pick == "" and w.day < LAST_DAY:
		w.dlog.think(n.id, "coroner_choice", "Knows of nobody the Demon would want yet: waits to choose.")
		return
	if pick == "":
		pick = _trusted(w, n)
		why = "someone it trusts, before it's too late to choose"
	if pick == "":
		return
	n.coroner_target = pick
	n.coroner_day = w.day
	w.dlog.add("coroner_choice", n.id, pick, {"day": w.day, "why": why}, "%s (Coroner) secretly chooses %s: %s." % [n.name, w.by_id[pick].name, why])


## Whoever claims the gift worth most to the town, as the town itself reckons it (MindSupport.protect_value, not the Demon's own list), that it
## believes; the more trusted of two alike. Only a gift with work still to do. "" for nobody.
func _tempting(w, n) -> String:
	var Support = load("res://sim/mind_support.gd")
	var best: String = ""
	var best_s: Array = []
	for m in w.living():
		if m == n or load("res://sim/mind.gd").susp(n, m.id) >= Tuning.Meeting.VOUCH_MAX_SUSP:
			continue
		var parts: Dictionary = Support.protect_value(w, n, m)
		if not (parts.has("readings_to_come") or parts.has("protects_the_town")):
			continue
		var s: Array = [parts.values().reduce(func(a, b): return a + b, 0.0), float(n.npc_trust.get(m.id, 0.5)), m.id]
		if best == "" or best_s < s:
			best = m.id
			best_s = s
	return best


## Someone it trusts who has claimed nothing that it knows of; failing that, whoever it trusts most.
func _trusted(w, n) -> String:
	var others: Array = w.living().filter(func(m): return m != n)
	var quiet: Array = others.filter(func(m): return not m.claim_public and str(n.known_claims.get(m.id, {}).get("role", "")) == "")
	var pool: Array = quiet if not quiet.is_empty() else others
	pool.sort_custom(func(a, b):
		var ta: float = float(n.npc_trust.get(a.id, 0.5)) - load("res://sim/mind.gd").susp(n, a.id)
		var tb: float = float(n.npc_trust.get(b.id, 0.5)) - load("res://sim/mind.gd").susp(n, b.id)
		return ta > tb if ta != tb else a.id < b.id)
	return pool[0].id if not pool.is_empty() else ""


# ---------------------------------------------------------------- confiding

## In a private talk, it may tell one person it trusts whom it chose, so that somebody can back up its word later (Michael, Dec 25). The
## trust and the chance are those of passing a reading through a friend (SocialSeed).
func maybe_confide(w, n, l) -> bool:
	if n.is_evil() or str(n.role) != id or n.coroner_target in ["", l.id] or n.coroner_resolved or not w.by_id[n.coroner_target].alive or n.dialogue_memory.has("coroner_confided"):
		return false
	if float(n.npc_trust.get(l.id, 0.5)) < Tuning.Social.SEED_TRUST_MIN or n.dialogue_memory.get("coroner_weighed", {}).has(l.id):
		return false
	var weighed: Dictionary = n.dialogue_memory.get("coroner_weighed", {})
	weighed[l.id] = w.day   # once each, as a seed is
	n.dialogue_memory["coroner_weighed"] = weighed
	var draw: float = load("res://sim/social_seed.gd")._roll(w, [w.day, n.id, l.id, "coroner_confide"])
	w.dlog.decision(n.id, "coroner_confide", "tell", draw < Tuning.Social.SEED_CHANCE, {"p": Tuning.Social.SEED_CHANCE, "draw": draw, "to": l.id})
	if draw >= Tuning.Social.SEED_CHANCE:
		return false
	var e: Dictionary = _confide_to(w, n, l.id)
	load("res://sim/social.gd")._deliver(w, n, l, {"kind": "reading", "entry": e, "about": "", "from": n.id, "key": "coroner_choice:" + n.id})
	w.dlog.think(n.id, "coroner_confide", "Tells %s, whom it trusts, that it chose %s." % [l.name, w.by_id[n.coroner_target].name], {"to": l.id})
	return true


## The card of its choice, dated now, and its one telling used up.
func _confide_to(w, n, to: String) -> Dictionary:
	var e: Dictionary = {"role": id, "day": w.day, "phase": w.phase, "shared": false, "true": true,
		"data": {"target": n.coroner_target, "chosen": n.coroner_day, "assigned": true}, "text": _chosen_text(w.by_id[n.coroner_target].name, n.coroner_day)}
	n.dialogue_memory["coroner_confided"] = {"to": to, "day": w.day, "entry": e}
	return e


## Asked by the Demonologist about its gift while its person lives (docs/design/coroner_lines.md, a and b; Michael, Dec 25). They can be the one
## it tells, trusted as much as a friend would have to be. Otherwise it says it has chosen, and why it won't say whom.
func answer_gift_custom(w, n, _first_time: bool, tier: int, lines: Array, facts: Array, mind, _night_name: Callable, _block_name: Callable) -> Dictionary:
	if n.is_evil() or n.coroner_target == "" or n.coroner_resolved or not w.by_id[n.coroner_target].alive:
		return {}
	var told: Dictionary = n.dialogue_memory.get("coroner_confided", {})
	if told.is_empty() and tier >= 4 and n.trust >= Tuning.Social.SEED_TRUST_MIN:
		told = {"to": "player", "entry": _confide_to(w, n, "player")}
		w.dlog.think(n.id, "coroner_confide", "Tells the Demonologist, whom it trusts, that it chose %s." % w.by_id[n.coroner_target].name, {"to": "player"})
	if str(told.get("to", "")) == "player":
		lines.append_array(mind.info_lines(w, n, [told.entry], "player", true))
		facts.append(mind.info_fact(w, n, told.entry))
	else:
		lines.append(mind.say_voiced(n, "coroner_wont_say", "I've chosen someone, but I'll not say who. If the Demon knew, it would leave them be, and I'd learn nothing."))
	n.max_tier = maxi(n.max_tier, tier)
	return {"lines": lines, "facts": facts}


## Telling the town its list, it remarks on whoever has told the town a reading of the dead person in a gift that isn't on it, the first
## of them (coroner_lines.md, f). It never says they lied: either gift may have been broken. Nothing is weighed here; that's the judge's.
func after_public_reading(w, n, e: Dictionary, lines: Array, mind) -> void:
	var d: Dictionary = e.get("data", {})
	if not d.has("roles") or d.get("partial", false):
		return
	for m in w.npcs:
		if m == n or not m.claim_public:
			continue
		var role: String = str(m.claimed_role)
		if role in d.roles or not (AbilityLog.READS.has(role) or role == "confessor"):
			continue
		for o in m.info_log:
			var named = o.get("data", {}).get(AbilityLog.READS.get(role, "target"), [])
			if str(o.get("role", "")) == role and o.get("shared", false) and not o.get("disowned", false) and str(d.target) in (named if named is Array else [str(named)]):
				var rn: String = content().role_name(role)
				var a_role: String = ("an " if rn.left(1) in ["A", "E", "I", "O", "U"] else "a ") + rn
				lines.append(mind.say_voiced(n, "coroner_off_list", "%s says they read %s, but no working %s ever chose them." % [m.name, w.by_id[str(d.target)].name, rn],
					{"claimant": m.name, "target": w.by_id[str(d.target)].name, "role": rn, "a_role": a_role}))
				w.dlog.think(n.id, "coroner_off_list", "%s's %s reading of %s isn't on the list." % [m.name, rn, w.by_id[str(d.target)].name], {"claimant": m.id, "role": role})
				return


## Whoever it told keeps it to themselves while the person lives, so evil can't play around the choice.
func may_pass_on(w, e: Dictionary) -> bool:
	var d: Dictionary = e.get("data", {})
	return not d.get("assigned", false) or not w.by_id.has(str(d.get("target", ""))) or not w.by_id[str(d.target)].alive


# ---------------------------------------------------------------- the reading

func run_morning_gift(w, n) -> bool:
	if w.day < 1 or w.phase != content().MORNING or n == null or not n.alive or n.is_evil():
		return false
	if n.coroner_resolved or n.coroner_target == "" or not w.by_id.has(n.coroner_target):
		return false
	var ex = w.by_id[n.coroner_target]
	if ex.alive:
		return false
	n.coroner_resolved = true
	var st = w.storyteller
	var align_true: String = "evil" if ex.is_evil() else "good"
	var d: Dictionary = {"target": ex.id, "chosen": n.coroner_day, "align": align_true, "roles": AbilityLog.roles_on(w, ex.id)}
	var entry: Dictionary = {}
	# Whether a Marked soul reads as evil is the Storyteller's call, at the judge's rate under a neutral lean, as for the Gravedigger. The
	# list reads abilities, not people, so the Mark never touches it.
	if ex.secret_mod == "marked" and (st.marked_check(w, n, ex, "evil", Tuning.Roles.GRAVEDIGGER.marked_evil_chance) if st != null else w.chance(Tuning.Roles.GRAVEDIGGER.marked_evil_chance)):
		d.align = "evil"
		entry["why"] = "a Marked soul reads as evil"
		if st != null:
			st.note_reading(w, "marked", n, [ex.id], "evil", align_true)
	entry["data"] = d
	entry["true"] = d.align == align_true
	entry["text"] = _reading_text(ex.name, d)
	w._add_info(n, entry)
	return true


# ---------------------------------------------------------------- evil's bluff
# STILL THE EXECUTOR'S (one person named on the first night, then their role): how a bluffer uses a list waits for Michael (Vicar, Dec 25). So
# does a broken gift's reading, which is true for now.

func _assigned_text(tgt_name: String) -> String:
	return "I was named Coroner for %s; if they die, I will learn what they were" % tgt_name


func _role_text(tgt_name: String, role_id: String) -> String:
	return "As Coroner for %s, I learned upon their death that they were the %s" % [tgt_name, content().role_name(role_id)]


static func C_GD():
	return load("res://sim/content.gd").role_def("gravedigger")


## The script's evil roles: its Demons and Minions.
static func evil_roles_of(w) -> Array:
	return w.case_script.demons + w.case_script.minions


func generate_bluff_reading(w, n, plan: Dictionary, s: String, mate, _asked: Array) -> Dictionary:
	if w.day != 0:
		return {}
	var others: Array = w.npcs.filter(func(m): return m != n)
	if others.is_empty():
		return {}
	var goods: Array = others.filter(func(m): return not m.is_evil() and m.id != s)
	var tgt = mate if (mate != null and mate != n and w.chance(0.35)) else w.pick(goods if not goods.is_empty() else others)
	plan["coroner_bluff_target_" + n.id] = tgt.id
	plan["coroner_bluff_resolved_" + n.id] = false
	var entry: Dictionary = {
		"data": {"target": tgt.id, "assigned": true},
		"text": _assigned_text(tgt.name),
	}
	return {"entry": entry, "why": "named %s as their charge" % tgt.id}


func run_morning_bluff(w, n) -> bool:
	if w.day < 1 or w.phase != content().MORNING or n == null or not n.alive or not n.is_evil():
		return false
	var plan: Dictionary = w.evil_plan
	if str(plan.get("bluffs", {}).get(n.id, "")) != "coroner":
		return false
	if bool(plan.get("coroner_bluff_resolved_" + n.id, false)):
		return false
	var shared_assign: bool = n.info_log.any(
		func(e): return e.get("role", "") == "coroner" and bool(e.get("data", {}).get("assigned", false)) and bool(e.get("shared", false))
	)
	var cur_t: String = str(plan.get("coroner_bluff_target_" + n.id, ""))
	var fresh_dead: Array = w.npcs.filter(func(m): return m != n and not m.alive and int(m.death_day) == w.day - 1)
	if fresh_dead.is_empty():
		return false
	var ex = null
	if cur_t != "" and w.by_id.has(cur_t) and w.by_id[cur_t] in fresh_dead:
		ex = w.by_id[cur_t]
	elif not shared_assign and w.chance(0.65):
		ex = w.pick(fresh_dead)
		# Keep any unshared Night 0 bluff charge consistent with the corpse they now claim.
		for prev in n.info_log:
			if prev.get("fake", false) and prev.get("role", "") == "coroner" and bool(prev.get("data", {}).get("assigned", false)) and not bool(prev.get("shared", false)):
				prev["data"]["target"] = ex.id
				prev["text"] = _assigned_text(ex.name)
	if ex == null:
		return false
	plan["coroner_bluff_target_" + n.id] = ex.id
	plan["coroner_bluff_resolved_" + n.id] = true
	var role: String = ""
	var why: String = ""
	# A dead teammate: blending in or disruption (Michael, Nov 18; Evil.blend_chance), as the
	# Gravedigger; its one result is always its first. Blending names the teammate's true
	# role; disruption covers its false claim. A dead good soul is read as before.
	if ex.is_evil() and w.chance(load("res://sim/evil.gd").blend_chance(w, n, true)):
		role = ex.role
		why = "named %s, a dead fellow evil, as the %s, to pass as an honest Coroner" % [ex.id, content().role_name(role)]
	elif ex.is_evil():
		role = str(plan.get("bluffs", {}).get(ex.id, ""))
		if role == "":
			role = w.pick(w.case_script.town.filter(func(r): return r != "coroner"))
		why = "covered for %s, a dead fellow evil, as the %s they had claimed" % [ex.id, content().role_name(role)]
	elif C_GD().proven_martyr(ex):
		# A Martyr who died in someone's place: every evil reader names it truly (Michael, Dec 11).
		role = str(ex.role)
		why = "named the late %s the Martyr, as the whole town saw" % ex.id
	elif ex.death_cause == "executed" and not C_GD().never_reads_evil(w, ex) and w.chance(0.5):
		var mpool: Array = w.case_script.minions.filter(func(m): return m != "breathstealer" or w.living_with_role("breathstealer") != null)
		role = w.pick(mpool) if not mpool.is_empty() else w.pick(w.case_script.town)
		why = "named %s, hanged and good, as the %s" % [ex.id, content().role_name(role)]
	elif ex.claimed_role != "" and ex.claimed_role != "none" and ex.claimed_role != "coroner":
		role = ex.claimed_role
		why = "confirmed the late %s's own claim to be the %s" % [ex.id, content().role_name(role)]
	else:
		var tpool: Array = w.case_script.town.filter(func(r): return r != "coroner")
		role = w.pick(tpool) if not tpool.is_empty() else "clerk"
		why = "guessed that the late %s was the %s" % [ex.id, content().role_name(role)]
	var entry: Dictionary = {
		"day": w.day,
		"phase": content().MORNING,
		"role": "coroner",
		"shared": false,
		"true": false,
		"fake": true,
		"why": "evil fabrication: " + load("res://sim/evil.gd").named(w, why),
		"data": {"target": ex.id, "role": role},
		"text": _role_text(ex.name, role),
	}
	n.info_log.append(entry)
	w.dlog.add("fake_info", n.id, "", entry, "%s (evil, bluffing coroner) prepares: %s [%s]" % [n.name, entry["text"], why])
	return true


func fake_medium_reading(w, _n, dd, s: String, _sg, _d, _goods: Array, _other: Callable, e: Dictionary, _demon_implicated: bool) -> Dictionary:
	var C = content()
	var prior_dead: Array = w.npcs.filter(func(x): return x != dd and not x.alive and int(x.death_day) >= 0 and int(x.death_day) < int(dd.death_day))
	if not prior_dead.is_empty():
		var ex = prior_dead[0]
		var rl: String = ""
		if ex.is_evil():
			rl = str(w.evil_plan.get("bluffs", {}).get(ex.id, ""))
			if rl == "":
				return {}
		else:
			var pool: Array = w.case_script.minions.filter(func(m): return m != "breathstealer" or w.living_with_role("breathstealer") != null)
			if pool.is_empty():
				return {}
			rl = w.pick(pool)
		e["day"] = int(ex.death_day) + 1
		e["phase"] = C.MORNING
		e["data"] = {"target": ex.id, "role": rl}
		e["text"] = _role_text(ex.name, rl)
		return {"entry": e, "why": "made up a reading from the late Coroner %s that %s was the %s" % [dd.id, ex.id, content().role_name(rl)], "frames": not ex.is_evil()}
	var cands: Array = w.npcs.filter(func(x): return x != dd)
	if cands.is_empty():
		return {}
	var pick_t = w.by_id[s] if (s != "" and s != dd.id and w.by_id.has(s)) else w.pick(cands)
	e["day"] = 0
	e.erase("phase")
	e["data"] = {"target": pick_t.id, "assigned": true}
	e["text"] = _assigned_text(pick_t.name)
	return {"entry": e, "why": "made up a reading from the late Coroner %s naming %s as their charge" % [dd.id, pick_t.id], "frames": false}


## Named Coroner for a bystander instead (FabricationCheck: a better lie).
func bluff_alternatives(w, n, _plan: Dictionary, _s: String, _mate, entry: Dictionary) -> Array:
	var cur: String = str(entry.get("data", {}).get("target", ""))
	var out: Array = []
	for b in bluff_bystanders(w, n):
		if b == cur:
			continue
		out.append({"entry": {"data": {"target": b, "assigned": true}, "text": _assigned_text(w.by_id[b].name)}, "why": "says it was named Coroner for %s instead" % b})
	return cap_alternatives(w, out)
