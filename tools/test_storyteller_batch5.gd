## Storyteller Phase 2, batch 5 (sim/storyteller.gd; Michael's Dec 7 rules for the evil lean):
## the Burdens' placement, the Chronicler, Confessor, Psychologist, Executor and Revenant, and the
## Confessor's and Martyr's Marked checks on the per-lean rates. The good lean stays neutral.
## Calls the hooks on a dealt 10-NPC case with the Storyteller's mode set by hand.
extends SceneTree

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Mind = preload("res://sim/mind.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Storyteller = preload("res://sim/storyteller.gd")
const Deal = preload("res://sim/storyteller_deal.gd")

var checks: int = 0
var fails: int = 0


func _check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + msg)


func _lean(w, mode: String) -> void:
	w.storyteller.mode = mode
	var d: int = w.day
	w.day = 1
	w.storyteller.read_town(w)
	w.day = d


func _rate(n: int, f: Callable) -> float:
	var hits: int = 0
	for i in n:
		if f.call():
			hits += 1
	return float(hits) / float(n)


func _init() -> void:
	Storyteller.mode_override = ""
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var w = g.w
		var goods: Array = w.npcs.filter(func(m): return not m.is_evil())
		return {"ok": true} if goods.size() >= 7 and w.evil_team().size() >= 2 else {}, 10)
	_check(not found.is_empty(), "found a 10-NPC deal with seven good souls and two evil")
	if found.is_empty():
		printerr("test_storyteller_batch5: no fixture deal found")
		quit(1)
		return
	var w = found.g.w
	var st = w.storyteller
	w.day = 2
	var goods: Array = w.npcs.filter(func(m): return not m.is_evil())
	var evils: Array = w.evil_team()
	var dm = w.by_id[w.demon_id]

	# ---- 1. evil_pick: only the evil lean steers; otherwise the caller's own draw.
	var opts: Array = [1, 2, 3]
	var sc := func(x): return float(x)
	for mode in ["off", "neutral", "good"]:
		_lean(w, mode)
		var same: bool = true
		for i in 200:
			if st.evil_pick(w, "test_pick", opts, sc, 1) != 1:
				same = false
		_check(same, "%s: evil_pick returns the caller's own draw" % mode)
	_lean(w, "evil")
	var best: float = _rate(1000, func(): return st.evil_pick(w, "test_pick", opts, sc, 1) == 3)
	_check(best == 1.0, "leaning evil (the evil setting): always the best (%.3f)" % best)
	st.mode = "auto"
	st.lean = "evil"
	var auto_best: float = _rate(2000, func(): return st.evil_pick(w, "test_pick", opts, sc, 1, {}, true) == 3)
	_check(absf(auto_best - Tuning.Storyteller.SETUP_LEAN_SHARE) < 0.04, "auto, leaning evil, a setup choice: the best at the setup share (%.3f)" % auto_best)

	# ---- 2. Burden holders (Michael, Dec 7).
	var role_of := func(r: String):
		for m in w.npcs:
			if str(m.role) == r:
				return m
		return null
	var probe = goods[0]
	var saved_role: String = probe.role
	probe.role = "veteran"
	_check(Deal.burden_holder_score(w, "delusional", probe) < 0.0, "Delusional avoids the Veteran")
	probe.role = "seer"
	var seer_s: float = Deal.burden_holder_score(w, "delusional", probe)
	probe.role = "warden"
	var warden_s: float = Deal.burden_holder_score(w, "delusional", probe)
	probe.role = "martyr"
	var martyr_s: float = Deal.burden_holder_score(w, "delusional", probe)
	probe.role = "clerk"
	var clerk_s: float = Deal.burden_holder_score(w, "delusional", probe)
	_check(seer_s > 0.0 and seer_s == warden_s and warden_s == martyr_s and martyr_s == clerk_s, "Delusional: an ongoing gift, a first-night one, the Warden and the Martyr alike")
	probe.role = "lamplighter"
	var walker_s: float = Deal.burden_holder_score(w, "ill_omened", probe)
	probe.role = "sexton"
	var no_read_s: float = Deal.burden_holder_score(w, "ill_omened", probe)
	probe.role = "seer"
	var info_s: float = Deal.burden_holder_score(w, "ill_omened", probe)
	_check(walker_s > no_read_s and no_read_s > info_s, "Ill-Omened: a night walker first, then a gift with no readings")
	probe.role = saved_role
	var crowd: Dictionary = {}
	for m in w.npcs:
		crowd[m.home_block] = int(crowd.get(m.home_block, 0)) + 1
	_check(Deal.burden_holder_score(w, "unrequited", probe) == float(crowd[probe.home_block]), "Unrequited: scored by how crowded the holder's block is")

	# ---- 3. Chronicler, leaning evil: three good souls with no Burden, the most suspected first.
	var CH = C.role_def("chronicler")
	var chr = goods[0]
	var pools: Dictionary = CH._case_start_pools(w, chr)
	_lean(w, "evil")
	var rank: Array = st.town_rank(w)
	var trio: Array = CH.evil_reading(w, chr, pools, st)
	var plain_ids: Array = pools["townsfolk"].map(func(m): return m.id)
	var trusted_demon: bool = st.is_trusted(rank, dm.id)
	_check(trio.size() == 3, "a trio of three")
	if not trusted_demon:
		_check(trio.all(func(id): return id in plain_ids), "every one a good soul who held no Burden")
		var ranked_plain: Array = rank.filter(func(id): return id in plain_ids and id != chr.id)
		_check(ranked_plain.size() < 3 or trio.all(func(id): return id in ranked_plain.slice(0, 3)), "the town's three most suspected of them")
	_check(not CH._fits(trio, pools), "never a true trio")
	# The audibles: a trusted Demon, and an evil soul bluffing a Burden.
	for m in w.npcs:
		m.suspicion[dm.id] = 0.0
	var saved_claims: Dictionary = w.burden_claims.duplicate(true)
	var bluffer = evils.filter(func(e): return e != dm)[0]
	w.burden_claims["marked:public"] = [bluffer.id]
	rank = st.town_rank(w)
	trio = CH.evil_reading(w, chr, pools, st)
	_check(st.is_trusted(rank, dm.id) and dm.id in trio, "a trusted Demon is named")
	_check(bluffer.id in trio, "an evil soul bluffing a Burden is named")
	_check(trio.size() == 3 and not CH._fits(trio, pools), "still three, and still not a true trio")
	# A true Burden holder turned evil isn't a bluffer (Codex on #860), and no trio is ever true.
	var holder = pools["secrets"][0] if not pools["secrets"].is_empty() else null
	if holder != null and holder != chr:
		var saved_align: String = holder.alignment
		holder.alignment = "evil"
		w.burden_claims["marked:public"] = [bluffer.id, holder.id]
		trio = CH.evil_reading(w, chr, pools, st)
		_check(not (holder.id in trio), "a turned Burden holder isn't named as a bluffer")
		_check(trio.is_empty() or not CH._fits(trio, pools), "still never a true trio")
		holder.alignment = saved_align
	else:
		print("NOTE: no case-start secret holder in this deal for the turned-holder case")
	w.burden_claims = saved_claims

	# ---- 4. Confessor, broken: leaning evil, an evil soul is remembered as good; a good one always
	# forgotten. Otherwise an evil soul is remembered at 0.6, claimed or not (Michael, Dec 25).
	var CF = C.role_def("confessor")
	var conf = goods[1]
	conf.poisoned = true
	var ev = bluffer
	var saved_claim: String = ev.claimed_role
	ev.claimed_role = "seer"
	var remembered := func(t):
		var e: Dictionary = CF.generate_reading(w, conf, {"confessor_t": t.id}, Mind)
		return not bool(e.data.get("forgot", false))
	_lean(w, "evil")
	_check(_rate(300, func(): return remembered.call(ev)) == 1.0, "leaning evil: a broken Confessor remembers an evil soul as good")
	_check(_rate(300, func(): return remembered.call(goods[2])) == 0.0, "leaning evil: a good soul is forgotten")
	_lean(w, "neutral")
	var r_n: float = _rate(2000, func(): return remembered.call(ev))
	_check(absf(r_n - 0.6) < 0.04, "neutral: an evil soul with a claim remembered as good at 0.6 (%.3f)" % r_n)
	_lean(w, "good")
	var r_g: float = _rate(2000, func(): return remembered.call(ev))
	_check(absf(r_g - 0.6) < 0.04, "leaning good: as neutral (%.3f)" % r_g)
	# Someone evil who hasn't claimed: the same (Michael, Dec 25; it used to forget them always, which was the truth).
	ev.claimed_role = ""
	for how in ["neutral", "good", "off"]:
		if how == "off":
			st.mode = "off"
		else:
			_lean(w, how)
		var r_u: float = _rate(2000, func(): return remembered.call(ev))
		_check(absf(r_u - 0.6) < 0.04, "%s: an evil soul with no claim remembered as good at 0.6 (%.3f)" % [how, r_u])
		_check(_rate(300, func(): return remembered.call(goods[2])) == 0.0, "%s: a good soul is still forgotten" % how)
	_lean(w, "evil")
	_check(_rate(300, func(): return remembered.call(ev)) == 1.0, "leaning evil: an evil soul with no claim is remembered too")
	ev.claimed_role = saved_claim
	conf.poisoned = false
	# A healthy Confessor's Marked soul: the per-lean rate.
	var mk = goods[3]
	var saved_mod: String = mk.secret_mod
	mk.secret_mod = "marked"
	for pair in [["neutral", Tuning.Setup.MARKED_CHECK_CHANCE], ["evil", Tuning.Storyteller.MARKED_CHECK_EVIL]]:
		_lean(w, pair[0])
		var forgot_r: float = 1.0 - _rate(2000, func(): return remembered.call(mk))
		_check(absf(forgot_r - float(pair[1])) < 0.04, "%s: a Marked soul leaves the Confessor no memory at %.2f (%.3f)" % [pair[0], float(pair[1]), forgot_r])
	st.mode = "off"
	var off_r: float = 1.0 - _rate(2000, func(): return remembered.call(mk))
	_check(absf(off_r - Tuning.Setup.MARKED_EVIL_CHANCE) < 0.04, "off: the world's own MARKED_EVIL_CHANCE (%.3f)" % off_r)
	mk.secret_mod = saved_mod

	# ---- 5. Psychologist: the two weightiest true statements; a reading naming evil first.
	var PS = C.role_def("psychologist")
	var g_a = goods[4]
	var g_b = goods[5]
	var stmts: Array = [
		{"public_stmt": {"kind": "alibi", "source": g_a.id, "subject": [g_a.id]}, "card_fact": {}},
		{"public_stmt": {"kind": "sighting", "source": g_a.id, "subject": [g_b.id]}, "card_fact": {}},
		{"public_stmt": {"kind": "sighting", "source": g_b.id, "subject": [ev.id]}, "card_fact": {}},
		{"public_stmt": {"kind": "alibi", "source": g_b.id, "subject": [g_b.id]}, "card_fact": {}},
	]
	var pair: Array = PS.weightiest(w, stmts, st)
	_check(pair[0] == stmts[2] and pair[1] == stmts[1], "a sighting of an evil soul, then a sighting, before any alibi")

	# ---- 6. Executor, broken: one the Demon killed never reads as evil.
	var EX = C.role_def("executor")
	var exe = goods[5]
	var dead = goods[6]
	var ex_saved_role: String = exe.role
	exe.role = "executor"
	exe.poisoned = true
	dead.alive = false
	dead.death_cause = "demon"
	var evil_roles: Array = w.case_script.demons + w.case_script.minions
	w.phase = C.MORNING
	var bad: int = 0
	var shown_good: int = 0
	for mode in ["evil", "neutral"]:
		_lean(w, mode)
		for i in 300:
			exe.executor_target = dead.id
			exe.executor_resolved = false
			EX.run_morning_gift(w, exe)
			var e: Dictionary = exe.info_log[-1]
			var r: String = str(e.data.get("role", ""))
			if r in evil_roles or r == str(dead.role):
				bad += 1
			else:
				shown_good += 1
			exe.info_log.pop_back()
	_check(bad == 0 and shown_good == 600, "a broken Executor never shows the Demon's victim as evil, nor as its true role (%d bad)" % bad)
	# Hanged instead, leaning evil: the Gravedigger's plausible Minion most of the time.
	dead.death_cause = "executed"
	_lean(w, "evil")
	var minion_r: float = _rate(300, func():
		exe.executor_target = dead.id
		exe.executor_resolved = false
		EX.run_morning_gift(w, exe)
		var r: String = str(exe.info_log.pop_back().data.get("role", ""))
		return r in w.case_script.minions)
	_check(minion_r > Tuning.Storyteller.LEAN_SHARE - 0.08, "a hanged good soul reads as a Minion leaning evil, as the Gravedigger (%.3f)" % minion_r)
	dead.alive = true
	dead.death_cause = ""
	exe.poisoned = false
	exe.role = ex_saved_role

	# ---- 7. Revenant: leaning evil, the yes-voter with the weightiest info claim, unless strongly
	# distrusted.
	var RV = C.role_def("revenant")
	var v1 = goods[1]
	var v2 = goods[2]
	var v3 = goods[3]
	var saved_c: Array = [[v1.claimed_role, v1.claim_public], [v2.claimed_role, v2.claim_public], [v3.claimed_role, v3.claim_public]]
	v1.claimed_role = "seer"
	v1.claim_public = true
	v2.claim_public = false
	v3.claim_public = false
	for g in w.living_good():
		for m in w.npcs:
			g.suspicion[m.id] = 0.3
	_lean(w, "evil")
	var hit: float = _rate(400, func(): return RV.curse_target(w, evils[0], [v1, v2, v3]) == v1)
	_check(hit > Tuning.Storyteller.LEAN_SHARE - 0.06, "leaning evil: the curse takes the Seer claimant (%.3f)" % hit)
	for g in w.living_good():
		if g != v1:
			g.suspicion[v1.id] = 0.95
	rank = st.town_rank(w)
	_check(st.is_suspected(rank, v1.id), "the Seer claimant is now among the town's top suspects")
	var hit2: float = _rate(400, func(): return RV.curse_target(w, evils[0], [v1, v2, v3]) == v1)
	_check(hit2 < 0.25, "a strongly distrusted claimant is passed over (%.3f)" % hit2)
	for i in 3:
		var vv = [v1, v2, v3][i]
		vv.claimed_role = saved_c[i][0]
		vv.claim_public = saved_c[i][1]

	if fails == 0:
		print("test_storyteller_batch5: ALL %d CHECKS PASSED" % checks)
		quit(0)
	else:
		printerr("test_storyteller_batch5: %d/%d FAILED" % [fails, checks])
		quit(1)
