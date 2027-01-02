## Registrar role definition and simulation hooks.
##
## Shape: REGISTRAR (Night 0 slate: {roles: [r0, r1, r2]} drawn from the current script,
## excluding Registrar and Demon, with at most 1 minion at 50% odds and >= 1 role guaranteed
## in play; Night 1+ checks: {roles, target, yes} on one other person, with Marked registering
## as a false Yes 50% of the time when a minion role is on the slate).
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "registrar"
	display_name = "Registrar"
	align = "good"
	kind = "info"
	tags = ["first_night_info", "ongoing_info", "role_id"]
	desc = "Starts knowing three roles on the script (at most one minion, never the Demon), at least one of which is in play. Each night from night 1, checks one person and learns if they hold one of those roles."
	shape = "REGISTRAR"
	names_a_gift = true
	marked_registers = true
	public_threat_bonus = Tuning.Roles.REGISTRAR.public_threat_bonus
	public_threat_key = "registrar"
	request_agree_line = "Very well. Tonight I'll check %s against my register."
	request_agree_slot = "target"


func is_valid_gift_time(observed_at: Dictionary) -> bool:
	return int(observed_at.get("day", -1)) >= 0 and str(observed_at.get("phase", "")) == "night"


func _roles_short_list(roles: Array) -> String:
	var C = content()
	return ", ".join(PackedStringArray(roles.map(func(r): return C.role_name(str(r)))))


func _roles_prose(roles: Array) -> String:
	var C = content()
	var named: Array = roles.map(func(r): return "the " + C.role_name(str(r)))
	if named.size() == 3:
		return "%s, %s, and %s" % [named[0], named[1], named[2]]
	return ", ".join(PackedStringArray(named))


## A register's three roles are said once in an answer: the readings after the first leave them out (Michael, Jan 1; playtest 79944).
## `text` as spoken, its own or passed on, with the lists already in `said` dropped; the ones it says are added. Spoken lines only:
## a reading's own text, and its card, always have all three.
static func list_once(text: String, said: Dictionary) -> String:
	if not "register" in text:
		return text
	var re := RegEx.create_from_string("(?i)\\b(?:my|their) register(?: listed three roles: ([^.:;()]+)| \\(([^()]+)\\))")
	var out: String = ""
	var from: int = 0
	for m in re.search_all(text):
		var bracketed: bool = m.get_start(2) >= 0
		var roles: Array = Array(m.get_string(2 if bracketed else 1).replace(" and ", " ").split(",")).map(func(r): return str(r).strip_edges().trim_prefix("the "))
		roles.sort()
		var key: String = "|".join(PackedStringArray(roles))
		if bracketed and said.has(key):
			out += text.substr(from, m.get_start(2) - 2 - from)   # up to the " ("
			from = m.get_end(2) + 1
		said[key] = true
	return out + text.substr(from)


func short_text(d: Dictionary, _src: String, nm: Callable) -> String:
	var C = content()
	var rlist: String = " / ".join(PackedStringArray(d.get("roles", []).map(func(r): return C.role_name(str(r)))))
	if d.has("target"):
		return "%s = %s? %s" % [nm.call(str(d.get("target", ""))), rlist, "YES" if bool(d.get("yes", false)) else "NO"]
	return "%s: one or more in play" % rlist


func implicated(d: Dictionary) -> Array:
	if not d.has("target") or not bool(d.get("yes", false)):
		return []
	var C = content()
	var has_minion: bool = d.get("roles", []).any(func(r): return C.is_minion(str(r)))
	var tgt: String = str(d.get("target", ""))
	return [tgt] if (has_minion and tgt != "") else []


func clears(d: Dictionary) -> Array:
	if not d.has("target") or not bool(d.get("yes", false)):
		return []
	var C = content()
	var has_minion: bool = d.get("roles", []).any(func(r): return C.is_minion(str(r)))
	var tgt: String = str(d.get("target", ""))
	return [tgt] if (not has_minion and tgt != "") else []


func on_reading_heard(listener, source, entry: Dictionary, fresh: bool) -> void:
	if listener != source or not fresh:
		return
	var d: Dictionary = entry.get("data", {})
	if not d.has("target") or not bool(d.get("yes", false)):
		return
	var C = content()
	var has_minion: bool = d.get("roles", []).any(func(r): return C.is_minion(str(r)))
	var tgt: String = str(d.get("target", ""))
	if not has_minion and tgt != "" and tgt != listener.id:
		listener.cleared[tgt] = true


func draw_slate(w, _broken: bool = false) -> Array:
	var sc = w.case_script
	var town_pool: Array = sc.town.filter(func(r): return r != "registrar")
	var minion_pool: Array = sc.minions.duplicate()
	var in_good: Array = w.initial_good_roles.filter(func(r): return r != "registrar" and r in town_pool)
	var init_mins: Array = w.initial_minion_ids if not w.initial_minion_ids.is_empty() else w.minion_ids
	var in_minions: Array = []
	for mid in init_mins:
		if w.by_id.has(mid):
			var mr: String = "scion" if mid == w.scion_rose else str(w.by_id[mid].role)
			if mr in minion_pool and not (mr in in_minions):
				in_minions.append(mr)
	var use_minion: bool = not minion_pool.is_empty() and town_pool.size() >= 2 and w.chance(0.5)
	var roles: Array = []
	if use_minion:
		var m_pick: String = w.pick(minion_pool)
		roles.append(m_pick)
		if m_pick in in_minions or in_good.is_empty():
			roles.append_array(w.shuffled(town_pool).slice(0, 2))
		else:
			var g0: String = w.pick(in_good)
			roles.append(g0)
			var rest_g: Array = town_pool.filter(func(r): return r != g0)
			if not rest_g.is_empty():
				roles.append(w.pick(rest_g))
	else:
		if not in_good.is_empty():
			var g0: String = w.pick(in_good)
			roles.append(g0)
			var rest_g2: Array = town_pool.filter(func(r): return r != g0)
			roles.append_array(w.shuffled(rest_g2).slice(0, 2))
		else:
			roles.append_array(w.shuffled(town_pool).slice(0, 3))
	return w.shuffled(roles)


func _ensure_slate(w, n) -> Array:
	if n.registrar_roles.size() == 3:
		return n.registrar_roles
	n.registrar_roles = draw_slate(w)
	return n.registrar_roles


func pick_targets(w, n, mind):
	var asked: Array = mind.requested_targets(w, n, "registrar")
	if not asked.is_empty() and w.by_id.has(asked[0]) and w.by_id[asked[0]].alive and asked[0] != n.id:
		w.dlog.think(n.id, "registrar_pick", "Registrar: checks whom the Demonologist asked.", {"pick": asked[0]})
		return asked[0]
	var roles: Array = _ensure_slate(w, n)
	var checked = {}
	for e in n.info_log:
		if e.get("role", "") == "registrar" and e.get("data", {}).has("target"):
			checked[str(e["data"]["target"])] = true
	var ranked: Array = mind.ranked_suspects(w, n)
	var unchecked: Array = ranked.filter(func(m): return not checked.has(m.id))
	var pool: Array = unchecked if not unchecked.is_empty() else ranked
	if pool.is_empty():
		return ""
	# "It should actively check claims it's heard before checking random suspicions" (Michael, Dec 26): an unchecked living claimant of one of its
	# three roles, whether they claimed it before the town or it was told in private. The one it suspects most comes first.
	var claimants: Array = unchecked.filter(func(m): return _heard_claim(n, m) in roles)
	if not claimants.is_empty():
		var pick_c: String = claimants[0].id
		w.dlog.think(n.id, "registrar_pick", "Registrar: tests a claim it has heard to a listed role.", {"pick": pick_c, "role": _heard_claim(n, claimants[0]), "public": claimants[0].claim_public})
		return pick_c
	var C = content()
	var has_minion: bool = roles.any(func(r): return C.is_minion(str(r)))
	var ins: float = mind.trait_of(n, "insight")
	var chosen = pool[0] if (has_minion and ins >= 0.45) else w.decision_pick(n, "registrar_target", pool.slice(0, mini(3, pool.size())), {"insight": ins})
	w.dlog.think(n.id, "registrar_pick", "Registrar: checks %s against %s." % [chosen.id, str(roles)], {"pick": chosen.id})
	return chosen.id


## The gift `n` has heard `m` claims: before the town, else in private; "" for none.
static func _heard_claim(n, m) -> String:
	return str(m.claimed_role) if m.claim_public else str(n.known_claims.get(m.id, {}).get("role", ""))


func score_gift_request(_w, n, targets: Array, top: String, parts: Dictionary, _mind) -> void:
	if targets.is_empty():
		return
	var t: String = str(targets[0])
	if t == top:
		parts["already_wondering"] = Tuning.Roles.SEER.req_already_wondering
	if n.npc_trust.get(t, 0.5) >= 0.7:
		parts["doubting_a_friend"] = Tuning.Roles.SEER.req_doubting_friend
	var already: bool = n.info_log.any(func(e): return e.get("role", "") == "registrar" and str(e.get("data", {}).get("target", "")) == t)
	if already:
		parts["already_looked"] = Tuning.Roles.SEER.req_already_looked


func counter_gift_request(w, _n, _targets: Array, top: String) -> String:
	return "I'd sooner check %s against my register." % w.by_id[top].name


func _slate_has_in_play(w, roles: Array) -> bool:
	var init_mins: Array = w.initial_minion_ids if not w.initial_minion_ids.is_empty() else w.minion_ids
	for r in roles:
		if r in w.initial_good_roles:
			return true
		for mid in init_mins:
			if w.by_id.has(mid):
				var mr: String = "scion" if mid == w.scion_rose else str(w.by_id[mid].role)
				if mr == r:
					return true
	return false


## A broken Registrar's answer leaning evil (Michael, Dec 7): incriminate a good claimant whenever
## a reading can. A good soul whose public claim is on the register reads "no" (the claim looks
## false); one whose claim isn't on it reads "yes" (a listed role, so not the one claimed, or a
## Minion when one is listed); a good soul with no public claim reads "yes" only when a Minion is
## listed. An evil soul whose bluff is on the register reads "yes" (its cover holds), even beside
## its true Minion role; anyone else "no".
func evil_answer(w, tgt, roles: Array, has_minion: bool) -> bool:
	if not tgt.is_evil():
		var claim: String = str(tgt.claimed_role) if tgt.claim_public else ""
		if claim in ["", "none"]:
			return has_minion
		return not (claim in roles)
	var bluff: String = str(w.evil_plan.get("bluffs", {}).get(tgt.id, ""))
	if bluff == "" and tgt.claim_public:
		bluff = str(tgt.claimed_role)
	return bluff in roles


func generate_reading(w, n, _ctx: Dictionary, mind) -> Dictionary:
	var broken: bool = n.gift_broken()
	if w.day == 0:
		# Neither Poison nor Delusion corrupts the Registrar's permanent Night 0 slate:
		# it always contains >= 1 in-play role, and only Night 1+ checks can be mistaken.
		var roles: Array = draw_slate(w)
		if roles.size() != 3:
			return {}
		n.registrar_roles = roles.duplicate()
		var ok: bool = _slate_has_in_play(w, roles)
		return {
			"data": {"roles": roles.duplicate()},
			"true": ok,
			"text": "my register listed three roles: %s" % _roles_prose(roles),
		}
	var roles_n: Array = _ensure_slate(w, n)
	if roles_n.size() != 3:
		return {}
	var tid: String = pick_targets(w, n, mind)
	if tid == "" or not w.by_id.has(tid):
		return {}
	var tgt = w.by_id[tid]
	var C = content()
	var tgt_true_role: String = "scion" if tgt.id == w.scion_rose else str(tgt.role)
	var true_yes: bool = tgt_true_role in roles_n
	var has_minion: bool = roles_n.any(func(r): return C.is_minion(str(r)))
	var yes: bool = true_yes
	var swhy: String = ""
	# Batch 3 (Michael, Dec 6): a Marked soul registers at the Storyteller's per-lean rate (0.5,
	# MARKED_EVIL_CHANCE, with it off, as before).
	var st = w.storyteller
	var marked_yes: bool = false
	if not yes and has_minion and tgt.secret_mod == "marked":
		var reg: bool = st.marked_check(w, n, tgt, "a Minion", Tuning.Setup.MARKED_EVIL_CHANCE) if st != null else w.chance(Tuning.Setup.MARKED_EVIL_CHANCE)
		if reg:
			yes = true
			marked_yes = true
	var reported_yes: bool = yes
	if broken and st != null and st.is_active():
		# Wrong three times in four (Michael, Dec 7), and leaning evil, evil_answer: incriminate a
		# good claimant whenever a reading can. Off: the old coin.
		var ev_ans: bool = evil_answer(w, tgt, roles_n, has_minion)
		reported_yes = st.broken_yes_no(w, "registrar_broken", n, true_yes, ev_ans, [tid], {"target": tid}, false)
		# No broken reading clears evil's Demon frame (Michael, Dec 12): a "yes" on a register with
		# no Minion speaks for its target, so on the frame a broken one reads "no" (which may be the
		# truth: the fallback, as A1). The note is kept once the answer is final
		# (Codex on #987).
		if reported_yes and not has_minion and tid == load("res://sim/evil_frames.gd").frame(w, "demon"):
			reported_yes = false
		if reported_yes != true_yes:
			st.note_reading(w, st.broken_cause(n), n, [tid], reported_yes, true_yes)
	elif broken:
		reported_yes = w.chance(0.5)
	elif marked_yes:
		# Only a reading heard as the Marked one is the Mark's: a broken gift's answer replaces it,
		# and its note is the broken one (Codex on #849).
		swhy = "a Marked soul reads as a Minion on the register"
		if st != null:
			st.note_reading(w, "marked", n, [tid], true, true_yes)
	return {
		"data": {"roles": roles_n.duplicate(), "target": tid, "yes": reported_yes},
		"true": (reported_yes == true_yes) and _slate_has_in_play(w, roles_n),
		"why": swhy,
		"text": "I checked %s against my register (%s): %s" % [
			tgt.name,
			_roles_short_list(roles_n),
			"they hold one of those roles" if reported_yes else "they hold none of those roles",
		],
	}


func _ensure_bluff_slate(w, n, plan: Dictionary, mate) -> Array:
	var key: String = "registrar_bluff_roles_" + n.id
	if plan.has(key) and plan[key] is Array and plan[key].size() == 3:
		return plan[key]
	var sc = w.case_script
	var town_pool: Array = sc.town.filter(func(r): return r != "registrar")
	var minion_pool: Array = sc.minions.filter(func(m): return m != "breathstealer" or w.living_with_role("breathstealer") != null)
	if minion_pool.is_empty():
		minion_pool = sc.minions.duplicate()
	var roles: Array = []
	var use_min: bool = not minion_pool.is_empty() and town_pool.size() >= 2 and w.chance(0.6)
	if use_min:
		roles.append(w.pick(minion_pool))
	if mate != null and mate != n:
		var m_bluff: String = str(plan.get("bluffs", {}).get(mate.id, ""))
		if m_bluff in town_pool and not (m_bluff in roles):
			roles.append(m_bluff)
	for g in w.shuffled(town_pool):
		if roles.size() >= 3:
			break
		if not (g in roles):
			roles.append(g)
	roles = w.shuffled(roles)
	plan[key] = roles
	return roles


func generate_bluff_reading(w, n, plan: Dictionary, s: String, mate, asked: Array) -> Dictionary:
	var roles: Array = _ensure_bluff_slate(w, n, plan, mate)
	if roles.size() != 3:
		return {}
	if w.day == 0:
		var entry0: Dictionary = {
			"data": {"roles": roles.duplicate()},
			"text": "my register listed three roles: %s" % _roles_prose(roles),
		}
		return {"entry": entry0, "why": "made up the register's three roles"}
	var C = content()
	var has_minion: bool = roles.any(func(r): return C.is_minion(str(r)))
	var checked = {}
	for e in n.info_log:
		if e.get("role", "") == "registrar" and e.get("data", {}).has("target"):
			checked[str(e["data"]["target"])] = true
	var clean_asked: Array = asked.filter(func(x): return x != n.id and w.by_id.has(x) and w.by_id[x].alive)
	var tid: String = ""
	var yes: bool = false
	var why: String = ""
	if not clean_asked.is_empty():
		tid = str(clean_asked[0])
		var t_npc = w.by_id[tid]
		if tid == s and t_npc.claim_public and t_npc.claimed_role in roles:
			# Even with a Minion listed: a "yes" would back their claim as much as it framed them (Michael, Dec 26).
			yes = false
			why = "contradicted the %s claimed by %s, evil's scapegoat, when asked" % [content().role_name(t_npc.claimed_role), s]
		elif tid == s and has_minion:
			yes = true
			why = "checked %s when asked, and framed them with a Minion on the register" % s
		elif mate != null and mate != n and tid == mate.id and str(plan.get("bluffs", {}).get(mate.id, "")) in roles:
			yes = true
			why = "backed the false claim of %s, a fellow evil, when asked to" % mate.id
		elif not t_npc.is_evil() and t_npc.claim_public and t_npc.claimed_role in roles and tid != s:
			var inc: Dictionary = incriminate_case(w, n, t_npc)
			yes = not inc["incriminate"]
			why = ("called %s's claim to be the %s a lie when asked (%s)" if inc["incriminate"] else "confirmed %s's public claim to be the %s when asked (%s)") % [tid, content().role_name(t_npc.claimed_role), inc["why"]]
		else:
			yes = false
			why = "cleared %s when asked to look at them" % tid
	elif s != "" and w.by_id.has(s) and w.by_id[s].alive and s != n.id and not checked.has(s) and (has_minion or (w.by_id[s].claim_public and w.by_id[s].claimed_role in roles)):
		tid = s
		if w.by_id[s].claim_public and w.by_id[s].claimed_role in roles:
			yes = false
			why = "contradicted the %s claimed by %s, evil's scapegoat" % [content().role_name(w.by_id[s].claimed_role), s]
		else:
			yes = true
			why = "named %s, evil's scapegoat, among the register's roles" % s
	elif not _best_incrimination(w, n, roles, checked, s).is_empty():
		# The aggressive option (Michael, Dec 7): a claimant on the register worth discrediting.
		var best: Dictionary = _best_incrimination(w, n, roles, checked, s)
		tid = best["id"]
		yes = false
		why = "called %s's claim to be the %s a lie (%s)" % [tid, content().role_name(w.by_id[tid].claimed_role), best["why"]]
	elif mate != null and mate != n and mate.alive and not checked.has(mate.id) and str(plan.get("bluffs", {}).get(mate.id, "")) in roles and w.chance(0.45):
		tid = mate.id
		yes = true
		why = "backed the false claim of %s, a fellow evil, from the register" % mate.id
	else:
		var others: Array = w.living().filter(func(m): return m != n and not checked.has(m.id) and m.id != (mate.id if mate != null else ""))
		if others.is_empty():
			others = w.living().filter(func(m): return m != n)
		if others.is_empty():
			return {}
		var pick_m = w.pick(others)
		tid = pick_m.id
		yes = not pick_m.is_evil() and pick_m.claim_public and pick_m.claimed_role in roles and tid != s
		why = "made up a reading that harmed nobody"
		if yes and incriminate_case(w, n, pick_m)["incriminate"]:
			yes = false
			why = "called %s's claim a lie (%s)" % [tid, incriminate_case(w, n, pick_m)["why"]]
	var tgt_name: String = w.by_id[tid].name
	var entry: Dictionary = {
		"data": {"roles": roles.duplicate(), "target": tid, "yes": yes},
		"text": "I checked %s against my register (%s): %s" % [
			tgt_name,
			_roles_short_list(roles),
			"they hold one of those roles" if yes else "they hold none of those roles",
		],
	}
	return {"entry": entry, "why": why}


func fake_medium_reading(w, _n, dd, s: String, _sg, _d, _goods: Array, _other: Callable, e: Dictionary, _demon_implicated: bool) -> Dictionary:
	var roles: Array = []
	for pe in dd.info_log:
		if pe.get("role", "") == "registrar" and pe.get("data", {}).get("roles", []).size() == 3:
			roles = pe["data"]["roles"].duplicate()
			break
	var C = content()
	if roles.size() != 3:
		var sc = w.case_script
		var mpool: Array = sc.minions.filter(func(m): return m != "breathstealer" or w.living_with_role("breathstealer") != null)
		var tpool: Array = sc.town.filter(func(r): return r != "registrar")
		if mpool.is_empty() or tpool.size() < 2:
			return {}
		roles = w.shuffled([w.pick(mpool)] + w.shuffled(tpool).slice(0, 2))
	if s == "" or s == dd.id or not w.by_id.has(s) or not w.by_id[s].alive:
		return {}
	var has_minion: bool = roles.any(func(r): return C.is_minion(str(r)))
	var s_npc = w.by_id[s]
	var yes: bool = true
	if s_npc.claim_public and s_npc.claimed_role in roles:
		yes = false
	elif not has_minion:
		return {}
	e["day"] = maxi(1, mini(int(dd.death_day), int(e.get("day", 1))))
	e.erase("phase")
	e["data"] = {"roles": roles.duplicate(), "target": s, "yes": yes}
	e["text"] = "I checked %s against my register (%s): %s" % [
		s_npc.name,
		_roles_short_list(roles),
		"they hold one of those roles" if yes else "they hold none of those roles",
	]
	return {"entry": e, "why": "made up a reading from the late Registrar %s that framed %s" % [dd.id, s], "frames": true}


## Whether a bluffing Registrar, checking good `t` whose claimed gift is on its register, calls
## the claim a lie rather than confirming it (Michael, Dec 7; Tuning.Roles.REGISTRAR
## bluff_incriminate_min). {"incriminate": bool, "score": float, "why": String}.
func incriminate_case(w, n, t) -> Dictionary:
	var Evil = load("res://sim/evil.gd")
	# Another claimed Registrar could check the claim and expose the lie.
	for m in w.living():
		if m != n and m.claim_public and m.claimed_role == "registrar":
			return {"incriminate": false, "score": 0.0, "why": "another Registrar could check it"}
	var known: float = Evil.intel_threat(n, t.id)
	var names_us: float = 1.0 if _shared_reading_names(w, t, w.evil_team().map(func(x): return x.id)) else 0.0
	var doubt: float = Evil.room_heat(w, t)
	var bold: float = float(n.traits.get("confidence", 0.5)) - 0.5
	var own: float = Evil.room_heat(w, n)
	var score: float = known + names_us + doubt + bold - own
	var parts: String = "score %.2f: threat %.2f, reading names us %.0f, town's doubt %.2f, boldness %+.2f, own heat %.2f" % [known + names_us + doubt + bold - own, known, names_us, doubt, bold, own]
	return {"incriminate": score >= float(Tuning.Roles.REGISTRAR["bluff_incriminate_min"]), "score": score, "why": parts}


## The good claimant on the register most worth calling a liar, if any clears the bar: {} or
## {"id", "why"}. Skips the scapegoat (handled above) and anyone already checked.
func _best_incrimination(w, n, roles: Array, checked: Dictionary, s: String) -> Dictionary:
	var best: Dictionary = {}
	var best_s: float = -INF
	for m in w.living_good():
		if m == n or m.id == s or checked.has(m.id) or not m.claim_public or not (m.claimed_role in roles):
			continue
		var c: Dictionary = incriminate_case(w, n, m)
		if c["incriminate"] and (c["score"] > best_s or (is_equal_approx(c["score"], best_s) and m.id < str(best.get("id", "~")))):
			best_s = c["score"]
			best = {"id": m.id, "why": c["why"]}
	return best


## Whether `t` has shared a reading whose data names any of `ids`.
static func _shared_reading_names(_w, t, ids: Array) -> bool:
	for e in t.info_log:
		if not e.get("shared", false):
			continue
		if _data_names(e.get("data", {}), ids, 0):
			return true
	return false


static func _data_names(v, ids: Array, depth: int) -> bool:
	if depth > 6:
		return false
	if v is String:
		return v in ids
	if v is Array:
		return v.any(func(x): return _data_names(x, ids, depth + 1))
	if v is Dictionary:
		return v.values().any(func(x): return _data_names(x, ids, depth + 1))
	return false
