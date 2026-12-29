## Chronicler role definition and simulation hooks.
##
## On night 2, learns 3 other people (living or dead). By how the case began, one was an
## ordinary townsfolk (good with no secret modifier), one carried a secret modifier
## (Marked always reads in this slot), and one was a minion.
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "chronicler"
	display_name = "Chronicler"
	align = "good"
	kind = "info"
	tags = ["ongoing_info", "evil_id"]
	desc = "On night 2, learns three other people (living or dead): at case start, one was an ordinary townsfolk, one carried a secret, and one was a minion."
	shape = "CHRONICLER_TRIO"
	min_gift_day = 2
	cannot_hold_solo_secret = true


func is_valid_gift_time(observed_at: Dictionary) -> bool:
	return int(observed_at.get("day", -1)) == 2 and str(observed_at.get("phase", "")) == "night"


func is_ongoing_info() -> bool:
	return true


func gift_live_tonight(w, _n) -> bool:
	return w.day == 2


## After night 2 its one reading is in (Michael, Nov 20 & Nov 29: spent one-shots score nothing).
func kill_claim_spent(w, _n) -> bool:
	return w.day > 2


## Public: its one reading is in after night 2, by the rules everyone knows (Codex on #1012).
func public_claim_spent(night: int) -> bool:
	return night > 2


## Before night 2 has fired, hide strongly so it doesn't claim empty-handed and draw a Demon
## kill (Michael, Nov 29); once the reading is in (Day 3+), claim freely like a one-shot gift.
func score_public_claim(w, n, parts: Dictionary) -> void:
	var has_reading: bool = n != null and n.info_log.any(func(e): return str(e.get("role", "")) == "chronicler")
	if w.day <= 2 and not has_reading:
		var ongoing: float = ongoing_info_claim_term(w.day)
		if ongoing != 0.0:
			parts["gift_keeps_giving"] = ongoing
		parts["chronicler_pre_fire"] = Tuning.Roles.CHRONICLER_PRE_FIRE_HIDE
	else:
		parts["one_shot_gift"] = Tuning.Roles.ONE_SHOT_GIFT_CLAIM


func score_reveal_cost(w, n, parts: Dictionary) -> void:
	var has_reading: bool = n != null and n.info_log.any(func(e): return str(e.get("role", "")) == "chronicler")
	if w.day <= 2 and not has_reading:
		var ongoing: float = ongoing_info_claim_term(w.day)
		if ongoing != 0.0:
			parts["gift_keeps_giving"] = -ongoing
		parts["chronicler_pre_fire"] = -Tuning.Roles.CHRONICLER_PRE_FIRE_HIDE


## Private disclosure matches ongoing-info roles (like Seer) before night 2 so a Chronicler
## stays guarded with strangers yet can still confide in a trusted friend (NPC-to-NPC gossip
## never relays `role_claim`, and player gossip hides its source via `hides_source`). Once the
## night-2 reading is in, disclose freely like a spent one-shot gift.
func score_disclosure_tier(w, n, gift_terms: Dictionary) -> void:
	var has_reading: bool = n != null and n.info_log.any(func(e): return str(e.get("role", "")) == "chronicler")
	if w.day <= 2 and not has_reading:
		var ongoing: float = ongoing_info_claim_term(w.day)
		if ongoing != 0.0:
			gift_terms["gift_keeps_giving"] = ongoing
	else:
		gift_terms["one_shot_gift"] = Tuning.Roles.ONE_SHOT_GIFT_CLAIM


## Before night 2, bystanders still value protecting the Chronicler's upcoming reading;
## from day 3 on its single reading is spent, like a first-night gift.
func score_protect_value(w, holder, parts: Dictionary) -> void:
	if w.day > 2:
		parts["gift_spent"] = load("res://sim/tuning.gd").Meeting.PROTECT_VALUE_SPENT
	else:
		super.score_protect_value(w, holder, parts)


func implicated(d: Dictionary) -> Array:
	return d.get("trio", []).duplicate()


func short_text(d: Dictionary, _src: String, nm: Callable) -> String:
	return "%s: plain, secret, minion" % _names(d.get("trio", []), nm)


func _spoken_text(w, trio: Array) -> String:
	return "I pieced together from the town's earliest rolls that at the start of the case, among %s, one was an ordinary townsperson, one carried a secret, and one was a minion" % w._names(trio)


func _case_start_pools(w, exclude_npc) -> Dictionary:
	var init_minions: Array = w.initial_minion_ids if not w.initial_minion_ids.is_empty() else w.minion_ids
	var init_evil: Array = w.initial_evil_ids if not w.initial_evil_ids.is_empty() else ([w.first_demon_id if w.first_demon_id != "" else w.demon_id] + init_minions)
	var init_secrets: Array = w.initial_secret_holders
	var minions: Array = []
	var secrets: Array = []
	var townsfolk: Array = []
	for m in w.npcs:
		if m == exclude_npc:
			continue
		var was_minion: bool = m.id in init_minions
		var was_evil: bool = m.id in init_evil
		var had_secret: bool = (m.id in init_secrets) if not init_secrets.is_empty() else (not was_evil and m.secret_mod != "")
		if was_minion:
			minions.append(m)
		elif not was_evil and had_secret:
			secrets.append(m)
		elif not was_evil and not had_secret:
			townsfolk.append(m)
	return {"minions": minions, "secrets": secrets, "townsfolk": townsfolk}


func generate_reading(w, n, _ctx: Dictionary, _mind) -> Dictionary:
	if w.day != 2:
		return {}
	var broken: bool = n.gift_broken()
	var pools: Dictionary = _case_start_pools(w, n)
	var others: Array = w.npcs.filter(func(m): return m != n)
	if others.size() < 3:
		return {}
	var trio: Array = []
	var ok: bool = true
	var st = w.storyteller
	var evil_trio: Array = []
	# The Martyr, and anyone already proven good before the town, is rare in the trio, whole or
	# broken: each such name leaves fewer for the Minion (Michael, Dec 10).
	var rare := func(m): return st.soul_proves_itself(m) or w.proven_good(m.id)
	if broken and st != null and st.is_active():
		var opt = st.choose_mistaken(w, "chronicler_broken", ["evil"], ["as_before"], {"for": n.id})
		if str(opt) == "evil":
			evil_trio = evil_reading(w, n, pools, st)
	if not evil_trio.is_empty():
		trio = evil_trio
		ok = _fits(trio, pools)
		if not ok:
			st.note_reading(w, st.broken_cause(n), n, trio, trio, "")
	elif broken or pools["minions"].is_empty() or pools["secrets"].is_empty() or pools["townsfolk"].is_empty():
		var non_minions: Array = others.filter(func(m): return not (m in pools["minions"]))
		var pool_pick: Array = non_minions if non_minions.size() >= 3 else others
		if st != null and st.is_active():
			pool_pick = st.hold_back(pool_pick, rare, 3)
		trio = w.shuffled(pool_pick).slice(0, 3).map(func(m): return m.id)
		var has_m: bool = trio.any(func(pid): return pools["minions"].any(func(x): return x.id == pid))
		var has_s: bool = trio.any(func(pid): return pools["secrets"].any(func(x): return x.id == pid))
		var has_t: bool = trio.any(func(pid): return pools["townsfolk"].any(func(x): return x.id == pid))
		ok = has_m and has_s and has_t
	else:
		# Held back only here, for the true trio's picks (Argon on #908): the pools above stay whole,
		# so the other paths draw nothing for it and judge the trio against every case-start soul.
		var secrets: Array = pools["secrets"]
		var townsfolk: Array = pools["townsfolk"]
		if st != null and st.is_active():
			secrets = st.hold_back(secrets, rare)
			townsfolk = st.hold_back(townsfolk, rare)
		var m_pick = w.pick(pools["minions"])
		var s_pick = w.pick(secrets)
		var t_pick = w.pick(townsfolk)
		# The Storyteller chooses the Minion and the ordinary one, by its lean (Michael, Dec 28; docs/roles/chronicler.md). The Burden's holder has to
		# be there anyway. The world's draws above are still made, so the rest of the case runs on as it was.
		if st != null and st.is_active():
			var pairs: Array = []
			for m in pools["minions"]:
				for t in townsfolk:
					pairs.append([m.id, t.id])
			var rank: Array = st.town_rank(w)
			var chosen: Array = st.choose(w, "chronicler_trio", pairs, func(p): return minion_score(w, w.by_id[p[0]]) + plain_score(rank, p[1]), {"for": n.id})
			m_pick = w.by_id[chosen[0]]
			t_pick = w.by_id[chosen[1]]
		trio = w.shuffled([m_pick.id, s_pick.id, t_pick.id])
		ok = true
	return {
		"data": {"trio": trio},
		"true": ok,
		"text": _spoken_text(w, trio),
	}


## How much a Minion helps evil as the one in a true trio: one the town may take for the Burden's holder, which leaves the ordinary one looking
## like the Minion. One already claiming a Burden most, then one who still could.
static func minion_score(w, m) -> float:
	if not m.alive or not m.is_evil():
		return 0.0
	var Burdens = load("res://sim/burdens.gd")
	if Burdens.claimed_by(w, m) != "":
		return 2.0
	return 1.0 if w.case_script != null and w.case_script.secrets.any(func(k): return Burdens.could_claim(w, m, k)) else 0.0


## How much an ordinary person helps evil there: from 1 for the town's top suspect down to -1 for its most trusted. The dead count for neither.
static func plain_score(rank: Array, id: String) -> float:
	var at: int = rank.find(id)
	return 1.0 - 2.0 * at / maxf(1.0, rank.size() - 1.0) if at >= 0 else 0.0


## Whether a trio holds one of each: a case-start minion, a secret's holder and plain townsfolk.
static func _fits(trio: Array, pools: Dictionary) -> bool:
	var has := func(k: String): return trio.any(func(pid): return pools[k].any(func(x): return x.id == pid))
	return has.call("minions") and has.call("secrets") and has.call("townsfolk")


## A broken Chronicler's trio leaning evil (Storyteller batch 5; Michael, Dec 7): three good souls
## who held no Burden, the town's most suspected first (the dead after the living), so the
## "minion" among them is a good soul. Two audibles, each taking the last seat: a trusted Demon
## (its name among innocents), and an evil soul bluffing a Burden (its "secret" seems borne out).
## [] when fewer than three would do.
func evil_reading(w, n, pools: Dictionary, st) -> Array:
	var rank: Array = st.town_rank(w)
	var plain: Array = pools["townsfolk"].filter(func(m): return m != n and not m.is_evil())
	plain.sort_custom(func(a, b):
		var ia: int = rank.find(a.id)
		var ib: int = rank.find(b.id)
		ia = ia if ia >= 0 else 999
		ib = ib if ib >= 0 else 999
		return ia < ib if ia != ib else a.id < b.id)
	# No floor (Argon on #908): with too few left the reading falls back to the arbitrary trio, which
	# holds them back across everyone, rather than naming the Martyr for want of anyone else.
	plain = st.hold_back(plain, func(m): return st.soul_proves_itself(m) or w.proven_good(m.id), 0)
	var picks: Array = plain.slice(0, 3).map(func(m): return m.id)
	var audibles: Array = []
	var dm = w.by_id.get(w.demon_id, null)
	if dm != null and dm != n and dm.alive and st.is_trusted(rank, dm.id):
		audibles.append(dm.id)
	for e in w.evil_team():
		# A true Burden holder the Revenant turned isn't bluffing it (Codex on #860).
		if e == n or e.id in audibles or pools["secrets"].any(func(x): return x.id == e.id):
			continue
		for k in w.burden_claims:
			if e.id in w.burden_claims[k]:
				audibles.append(e.id)
				break
	for a in audibles:
		if a in picks:
			continue
		if picks.size() >= 3:
			# The audible takes the last seat not already taken by another audible.
			for i in range(picks.size() - 1, -1, -1):
				if not (picks[i] in audibles):
					picks[i] = a
					break
		else:
			picks.append(a)
	# Never a true trio, whatever the audibles brought in: then the old reading instead.
	if picks.size() < 3 or _fits(picks, pools):
		return []
	return st_shuffle(picks, st)


static func st_shuffle(arr: Array, st) -> Array:
	var out: Array = arr.duplicate()
	for i in range(out.size() - 1, 0, -1):
		var j: int = st.rng.randi_range(0, i)
		var t = out[i]
		out[i] = out[j]
		out[j] = t
	return out


## Whom evil puts among its three as the "Minion": its Minion frame, whichever frame it's pushing. None of a Chronicler's three can have been the Demon,
## so the Demon frame is never one of them (Michael, Dec 12 and 28; docs/roles/chronicler.md, Part 3). A scripted case has one frame for both.
static func _frame_to_name(w, s: String) -> String:
	var Frames = load("res://sim/evil_frames.gd")
	return Frames.frame(w, "minion") if s == Frames.frame(w, "demon") else s


## Three for a made-up reading by `n`, of a Chronicler `teller` (itself, or somebody dead): evil's frame, a good person known to hold a Burden (Michael,
## Dec 28), then anyone good. The Demon frame only where too few are left to make three.
static func _made_up_trio(w, n, s: String, teller: String, goods: Array, others: Array) -> Array:
	var df: String = load("res://sim/evil_frames.gd").frame(w, "demon")
	var chosen: Array = []
	if s != "" and s != teller and w.by_id.has(s):
		chosen.append(s)
	var holder: String = _burden_to_name(w, n, chosen + [teller, df])
	if holder != "":
		chosen.append(holder)
	for m in w.shuffled(goods) + w.shuffled(others):
		if chosen.size() < 3 and m.id != teller and m.id != df and not m.id in chosen:
			chosen.append(m.id)
	if chosen.size() < 3 and df != "" and df != teller and not df in chosen:
		chosen.append(df)
	return chosen


## The good person a made-up trio should have for its Burden: the Ill-Omened, whom evil always knows, or somebody good who has claimed one before the
## town. A true reading would have its real holder. "" with nobody to name, or where a dull liar doesn't think of it.
static func _burden_to_name(w, n, not_ids: Array) -> String:
	var Burdens = load("res://sim/burdens.gd")
	var known: Array = [str(w.evil_plan.get("omen_holder", ""))]
	if known[0] == "":
		known = []
		for kind in w.case_script.secrets:
			known.append_array(Burdens.public_claimants(w, kind))
	known = known.filter(func(id): return w.by_id.has(id) and not w.by_id[id].is_evil() and not id in not_ids)
	if known.is_empty():
		return ""
	var insight: float = float(n.traits.get("insight", 0.5))
	if not w.decision_roll(n, "chronicler_burden", Tuning.Evil.FABRICATION_NOTICE_BASE + Tuning.Evil.FABRICATION_NOTICE_INSIGHT * insight, {"insight": insight}):
		w.dlog.think(n.id, "lie", "Evil: its made-up three leave out %s, known for a Burden; doesn't notice." % w.by_id[known[0]].name, {"lie": true})
		return ""
	return str(w.pick(known))


func generate_bluff_reading(w, n, _plan: Dictionary, s: String, _mate, _asked: Array) -> Dictionary:
	if w.day != 2:
		return {}
	var goods: Array = w.npcs.filter(func(m): return m != n and not m.is_evil())
	var others: Array = w.npcs.filter(func(m): return m != n)
	if others.size() < 3:
		return {}
	s = _frame_to_name(w, s)
	var chosen: Array = _made_up_trio(w, n, s, n.id, goods, others)
	if chosen.size() < 3:
		return {}
	var trio: Array = w.shuffled(chosen)
	return {
		"entry": {"data": {"trio": trio}, "text": _spoken_text(w, trio)},
		"why": ("named %s, whom evil frames as a Minion, alongside two others" % s) if s != "" else "named three people, with nobody to frame as a Minion",
	}


func fake_medium_reading(w, n, dd, s: String, _sg, _d, goods: Array, _other: Callable, e: Dictionary, _demon_implicated: bool) -> Dictionary:
	if int(e.get("day", -1)) < 2:
		return {}
	e["day"] = 2
	s = _frame_to_name(w, s)
	var chosen: Array = _made_up_trio(w, n, s, dd.id, goods, w.npcs)
	if chosen.size() < 3:
		return {}
	var trio: Array = w.shuffled(chosen)
	e["data"] = {"trio": trio}
	e["text"] = _spoken_text(w, trio)
	return {"entry": e, "why": "made up a reading from the late Chronicler %s placing %s among three with a Minion" % [dd.id, s if s != "" else "nobody evil frames"], "frames": true}
