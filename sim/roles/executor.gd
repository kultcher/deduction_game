## Executor role definition and simulation hooks.
##
## Shape: EXECUTOR ({target, assigned} on night 0; {target, role} the morning after that
## person dies). Marked registers as an evil role 30% of the time on the death reading;
## Delusional or Morning-active Poison corrupts the learned role on the death reading.
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "executor"
	display_name = "Executor"
	align = "good"
	kind = "info"
	tags = ["ongoing_info", "evil_id", "role_id", "targeted_role_id"]
	desc = "At case start, learns one person. Should they die, learns their role the next morning."
	shape = "EXECUTOR"
	marked_registers = true


func is_valid_gift_time(observed_at: Dictionary) -> bool:
	var d: int = int(observed_at.get("day", -1))
	var ph: String = str(observed_at.get("phase", ""))
	return (d == 0 and ph == "night") or (d >= 1 and ph == "morning")


func is_ongoing_info() -> bool:
	return true


## Its assigned person has died, or the reading is in (Michael, Nov 20: spent one-shots
## score nothing).
func kill_claim_spent(w, n) -> bool:
	return n.executor_resolved or (n.executor_target != "" and not (w.by_id.has(n.executor_target) and w.by_id[n.executor_target].alive))


func gift_live_tonight(w, n) -> bool:
	if n.executor_resolved:
		return false
	if n.executor_target == "":
		return true
	return w.by_id.has(n.executor_target) and w.by_id[n.executor_target].alive


## While the death reading is still to come: the base day-tapered ongoing-info terms;
## once it has resolved, the gift is spent.
func score_public_claim(w, n, parts: Dictionary) -> void:
	if n.executor_resolved:
		parts["one_shot_gift"] = Tuning.Roles.ONE_SHOT_GIFT_CLAIM
	else:
		var ongoing: float = ongoing_info_claim_term(w.day)
		if ongoing != 0.0:
			parts["gift_keeps_giving"] = ongoing


func score_reveal_cost(w, n, parts: Dictionary) -> void:
	if not n.executor_resolved:
		var ongoing: float = ongoing_info_claim_term(w.day)
		if ongoing != 0.0:
			parts["gift_keeps_giving"] = -ongoing


func implicated(d: Dictionary) -> Array:
	if not d.has("role"):
		return []
	var r_align: String = content().ROLES.get(str(d.get("role", "")), {}).get("align", "good")
	var tgt: String = str(d.get("target", ""))
	return [tgt] if (tgt != "" and r_align == "evil") else []


func clears(d: Dictionary) -> Array:
	if not d.has("role"):
		return []
	var r_align: String = content().ROLES.get(str(d.get("role", "")), {}).get("align", "good")
	var tgt: String = str(d.get("target", ""))
	return [tgt] if (tgt != "" and r_align == "good") else []


func short_text(d: Dictionary, _src: String, nm: Callable) -> String:
	var who: String = nm.call(str(d.get("target", "")))
	if d.has("role"):
		return "%s = %s" % [who, content().role_name(str(d.get("role", "")))]
	return "Sworn to %s" % who


func _assigned_text(tgt_name: String) -> String:
	return "I was named Executor for %s; if they die, I will learn what they were" % tgt_name


func _role_text(tgt_name: String, role_id: String) -> String:
	return "As Executor for %s, I learned upon their death that they were the %s" % [tgt_name, content().role_name(role_id)]


func generate_reading(w, n, _ctx: Dictionary, _mind) -> Dictionary:
	if w.day != 0:
		return {}
	var others: Array = w.npcs.filter(func(m): return m != n)
	if others.is_empty():
		return {}
	var tgt = w.pick(others)
	n.executor_target = tgt.id
	n.executor_resolved = false
	return {
		"data": {"target": tgt.id, "assigned": true},
		"true": true,
		"text": _assigned_text(tgt.name),
	}


func run_morning_gift(w, n) -> bool:
	if w.day < 1 or w.phase != content().MORNING or n == null or not n.alive or n.is_evil():
		return false
	if n.executor_resolved or n.executor_target == "" or not w.by_id.has(n.executor_target):
		return false
	var ex = w.by_id[n.executor_target]
	if ex.alive:
		return false
	n.executor_resolved = true
	var C = content()
	var broken: bool = n.gift_broken()
	var true_role: String = "scion" if ex.id == w.scion_rose and ex.death_cause != "executed" else ex.role
	# Note: if `ex` was the promoted Scion killed later (impossible while Demon lives unless
	# executed ending the game), `ex.role` is `"demon"`; if `ex` was the original Demon who
	# hung when Scion promoted, `ex.role` is `"demon"`.
	true_role = ex.role
	var role: String = true_role
	var entry: Dictionary = {}
	var st = w.storyteller
	# Whether a Marked soul registers is the Storyteller's call (Phase 2), at the judge's rate
	# under a neutral lean, as for the Gravedigger. The rest of the Executor joins in a later batch.
	var reg: bool = false
	if ex.secret_mod == "marked":
		reg = st.marked_check(w, n, ex, "evil", Tuning.Roles.GRAVEDIGGER.marked_evil_chance) if st != null else w.chance(Tuning.Roles.GRAVEDIGGER.marked_evil_chance)
	var GD = C.role_def("gravedigger")
	if reg:
		var evil_roles: Array = w.case_script.demons + w.case_script.minions
		# As the Gravedigger (batch 5): leaning evil, a Minion role really in play.
		role = st.choose(w, "executor_marked_role", evil_roles, func(r): return 1.0 if r in GD.minion_roles_in_play(w) else 0.0,
			{"for": n.id, "subject": ex.id}) if st != null else w.pick(evil_roles)
		entry["why"] = "a Marked soul reads as evil"
		if not broken and st != null:
			st.note_reading(w, "marked", n, [ex.id], role, true_role)  # the reading heard is the Marked one
	if broken:
		var pool: Array = (w.case_script.town + w.case_script.demons + w.case_script.minions).filter(
			func(x): return x != true_role and x != "executor" and x != "hearthwitch"
		)
		# Never evil for one the Demon killed or the town saw proven good (Michael, Dec 11), whatever
		# the Storyteller.
		var good_only: bool = GD.never_reads_evil(w, ex)
		if good_only:
			pool = pool.filter(func(x): return not (x in evil_roles_of(w)))
		var picked = null
		# A Martyr who died in someone's place reads as the Martyr, mostly (Michael, Dec 11).
		if GD.proven_martyr(ex) and not GD.martyr_reads_wrong(w, n, ex):
			picked = true_role
			pool = []
		elif st != null and st.is_active():
			# As the Gravedigger's mistaken reading (batch 5; Michael, Dec 7), but one the Demon
			# killed never reads as evil (the Demon doesn't kill its own), nor one the town saw
			# proven good (Michael, Dec 11).
			var opts: Dictionary = GD.mistaken_options(w, ex)
			var keep := func(r): return r != "executor" and (not good_only or not (r in evil_roles_of(w)))
			var plaus: Array = opts.plausible.filter(keep)
			var arb: Array = opts.arbitrary.filter(keep)
			if good_only:
				for r in w.case_script.town:
					if r != true_role and keep.call(r) and r != "hearthwitch" and not (r in plaus) and not (r in arb):
						arb.append(r)
			picked = st.choose_mistaken(w, "executor_mistaken", plaus, arb, {"for": n.id, "subject": ex.id})
		if picked != null:
			role = str(picked)
			if st != null and role != true_role:
				st.note_reading(w, st.broken_cause(n), n, [ex.id], role, true_role)
		elif not pool.is_empty():
			role = w.pick(pool)
	entry["data"] = {"target": ex.id, "role": role}
	entry["true"] = (role == true_role)
	entry["text"] = _role_text(ex.name, role)
	w._add_info(n, entry)
	return true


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
	plan["executor_bluff_target_" + n.id] = tgt.id
	plan["executor_bluff_resolved_" + n.id] = false
	var entry: Dictionary = {
		"data": {"target": tgt.id, "assigned": true},
		"text": _assigned_text(tgt.name),
	}
	return {"entry": entry, "why": "named %s as their charge" % tgt.id}


func run_morning_bluff(w, n) -> bool:
	if w.day < 1 or w.phase != content().MORNING or n == null or not n.alive or not n.is_evil():
		return false
	var plan: Dictionary = w.evil_plan
	if str(plan.get("bluffs", {}).get(n.id, "")) != "executor":
		return false
	if bool(plan.get("executor_bluff_resolved_" + n.id, false)):
		return false
	var shared_assign: bool = n.info_log.any(
		func(e): return e.get("role", "") == "executor" and bool(e.get("data", {}).get("assigned", false)) and bool(e.get("shared", false))
	)
	var cur_t: String = str(plan.get("executor_bluff_target_" + n.id, ""))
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
			if prev.get("fake", false) and prev.get("role", "") == "executor" and bool(prev.get("data", {}).get("assigned", false)) and not bool(prev.get("shared", false)):
				prev["data"]["target"] = ex.id
				prev["text"] = _assigned_text(ex.name)
	if ex == null:
		return false
	plan["executor_bluff_target_" + n.id] = ex.id
	plan["executor_bluff_resolved_" + n.id] = true
	var role: String = ""
	var why: String = ""
	# A dead teammate: blending in or disruption (Michael, Nov 18; Evil.blend_chance), as the
	# Gravedigger; its one result is always its first. Blending names the teammate's true
	# role; disruption covers its false claim. A dead good soul is read as before.
	if ex.is_evil() and w.chance(load("res://sim/evil.gd").blend_chance(w, n, true)):
		role = ex.role
		why = "named %s, a dead fellow evil, as the %s, to pass as an honest Executor" % [ex.id, content().role_name(role)]
	elif ex.is_evil():
		role = str(plan.get("bluffs", {}).get(ex.id, ""))
		if role == "":
			role = w.pick(w.case_script.town.filter(func(r): return r != "executor"))
		why = "covered for %s, a dead fellow evil, as the %s they had claimed" % [ex.id, content().role_name(role)]
	elif C_GD().proven_martyr(ex):
		# A Martyr who died in someone's place: every evil reader names it truly (Michael, Dec 11).
		role = str(ex.role)
		why = "named the late %s the Martyr, as the whole town saw" % ex.id
	elif ex.death_cause == "executed" and not C_GD().never_reads_evil(w, ex) and w.chance(0.5):
		var mpool: Array = w.case_script.minions.filter(func(m): return m != "breathstealer" or w.living_with_role("breathstealer") != null)
		role = w.pick(mpool) if not mpool.is_empty() else w.pick(w.case_script.town)
		why = "named %s, hanged and good, as the %s" % [ex.id, content().role_name(role)]
	elif ex.claimed_role != "" and ex.claimed_role != "none" and ex.claimed_role != "executor":
		role = ex.claimed_role
		why = "confirmed the late %s's own claim to be the %s" % [ex.id, content().role_name(role)]
	else:
		var tpool: Array = w.case_script.town.filter(func(r): return r != "executor")
		role = w.pick(tpool) if not tpool.is_empty() else "clerk"
		why = "guessed that the late %s was the %s" % [ex.id, content().role_name(role)]
	var entry: Dictionary = {
		"day": w.day,
		"phase": content().MORNING,
		"role": "executor",
		"shared": false,
		"true": false,
		"fake": true,
		"why": "evil fabrication: " + load("res://sim/evil.gd").named(w, why),
		"data": {"target": ex.id, "role": role},
		"text": _role_text(ex.name, role),
	}
	n.info_log.append(entry)
	w.dlog.add("fake_info", n.id, "", entry, "%s (evil, bluffing executor) prepares: %s [%s]" % [n.name, entry["text"], why])
	return true


func fake_medium_reading(w, _n, dd, s: String, _sg, _d, _goods: Array, _other: Callable, e: Dictionary, _demon_implicated: bool) -> Dictionary:
	var C = content()
	# An Executor has one charge: if the dead had named theirs, it can only be about them, and only until they told what
	# that charge was (Michael, Dec 27; playtest 54667).
	var charge: String = ""
	for pe in dd.info_log:
		if pe.get("shared", false) and str(pe.get("role", "")) == "executor":
			charge = str(pe["data"].get("target", ""))
			if pe["data"].has("role"):
				return {}
	var prior_dead: Array = w.npcs.filter(func(x): return x != dd and not x.alive and int(x.death_day) >= 0 and int(x.death_day) < int(dd.death_day) and charge in ["", x.id])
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
		return {"entry": e, "why": "made up a reading from the late Executor %s that %s was the %s" % [dd.id, ex.id, content().role_name(rl)], "frames": not ex.is_evil()}
	var cands: Array = w.npcs.filter(func(x): return x != dd)
	if cands.is_empty() or charge != "":
		return {}
	var pick_t = w.by_id[s] if (s != "" and s != dd.id and w.by_id.has(s)) else w.pick(cands)
	e["day"] = 0
	e.erase("phase")
	e["data"] = {"target": pick_t.id, "assigned": true}
	e["text"] = _assigned_text(pick_t.name)
	return {"entry": e, "why": "made up a reading from the late Executor %s naming %s as their charge" % [dd.id, pick_t.id], "frames": false}


## Named Executor for a bystander instead (FabricationCheck: a better lie).
func bluff_alternatives(w, n, _plan: Dictionary, _s: String, _mate, entry: Dictionary) -> Array:
	var cur: String = str(entry.get("data", {}).get("target", ""))
	var out: Array = []
	for b in bluff_bystanders(w, n):
		if b == cur:
			continue
		out.append({"entry": {"data": {"target": b, "assigned": true}, "text": _assigned_text(w.by_id[b].name)}, "why": "says it was named Executor for %s instead" % b})
	return cap_alternatives(w, out)
