## Does a reading confirm what the listener knows or strongly believes (workshop/reading_confirm.gd;
## Michael, Nov 19)? A reading clearing the listener itself is a known fact; one pointing at a
## person the listener strongly suspects confirms by belief, by tier; the listener's own reading,
## or one it barely believes, confirms nothing.
##   godot --headless --path . --script res://tools/test_reading_confirm.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const Mind = preload("res://sim/mind.gd")
const Bridge = preload("res://game/workshop_bridge.gd")
const Shared = preload("res://workshop/shared_ledger.gd")
const Jury = preload("res://workshop/jury.gd")
const Confirm = preload("res://workshop/reading_confirm.gd")
const Tuning = preload("res://sim/tuning.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.new_case(692, 7)
	var w = g.w
	var goods: Array = w.living_good()
	var listener = goods[0]
	var teller = goods[1]
	var other = w.npcs.filter(func(m): return m != listener and m != teller)[0]
	var third = w.npcs.filter(func(m): return not (m in [listener, teller, other]))[0]
	# 1. A Confessor who found the listener pure: it knows that.
	var known: Dictionary = _assess(g, listener, teller, {"target": listener.id, "good": true}, {}, "confessor")
	check(known.tier == "known" and known.source == "fact", "a reading clearing the listener itself is a known fact (%s)" % str(known))
	# 2. A Martyr whose declaration for `other` failed, so they were evil (the first Dowser's count did this until Dec 31): by belief, by how strongly the
	#    listener suspects them.
	#    The listener's own chances (its last refresh) are what it believes; passed directly here.
	var high: Dictionary = _assess(g, listener, teller, {"target": other.id, "evil": true}, {other.id: 0.9}, "martyr")
	var mid: Dictionary = _assess(g, listener, teller, {"target": other.id, "evil": true}, {other.id: 0.75}, "martyr")
	var low: Dictionary = _assess(g, listener, teller, {"target": other.id, "evil": true}, {other.id: 0.3}, "martyr")
	print("agreement at a chance of 0.9 / 0.75 / 0.3: %.3f / %.3f / %.3f" % [float(high.agreement), float(mid.agreement), float(low.agreement)])
	check(high.tier == "moderate" and mid.tier == "small", "a listener 90%% sure the person named is evil is moderately confirmed, 75%% sure slightly (%s / %s)" % [high.tier, mid.tier])
	check(float(high.agreement) > float(mid.agreement) and float(mid.agreement) > float(low.agreement), "the stronger the belief, the more the reading agrees with it")
	check(high.tier in ["moderate", "small"] and high.source == "belief", "pointing at someone strongly suspected confirms by belief (%s)" % str(high))
	check(low.tier == "none" and low.source == "", "pointing at someone barely suspected confirms nothing (%s)" % str(low))
	var tier_ok: bool = true
	for r in [high, mid, low]:
		var a: float = float(r.agreement)
		var want: String = "moderate" if a >= Tuning.Trust.READING_CONFIRM_MODERATE else ("small" if a >= Tuning.Trust.READING_CONFIRM_SMALL else "none")
		tier_ok = tier_ok and r.tier == want
	check(tier_ok, "tiers follow the cutoffs, not a scale")
	# 3. Its own reading confirms nothing about its teller.
	var own: Dictionary = _assess(g, listener, listener, {"group": [other.id, third.id], "yes": true, "block": "market"}, {other.id: 0.9})
	check(own.tier == "none", "the listener's own reading confirms nothing (%s)" % str(own))
	# 4. A Lamplighter's count of walkers: no world can fail it (the table doesn't check the
	#    count), so it confirms nothing by its content, however little the listener knows.
	var lamp: Dictionary = _assess(g, listener, teller, {"count": 2}, {}, "lamplighter")
	check(lamp.tier == "none", "a reading no world can fail confirms nothing (%s)" % str(lamp))
	# 5. The listener's own readings count (Shared.prepare keeps their ids as attention_reports):
	#    it dowsed `other` and a third person and found a Minion; `teller` says the same. Its own reading could have
	#    been poisoned, so this is strong belief rather than a known fact, but it agrees far more
	#    than the same reading heard by a listener without one.
	var g0 = Game.new()
	g0.log_dir = "user://test_logs"
	g0.new_case(692, 7)
	var bare: Dictionary = _assess(g0, g0.w.by_id[listener.id], g0.w.by_id[teller.id], {"group": [other.id, third.id], "yes": true, "block": "market"}, {})
	var g2 = Game.new()
	g2.log_dir = "user://test_logs"
	g2.new_case(692, 7)
	var l2 = g2.w.by_id[listener.id]
	var t2 = g2.w.by_id[teller.id]
	l2.info_log.append({"day": 1, "phase": 0, "role": "dowser", "shared": false, "true": true, "data": {"group": [other.id, third.id], "yes": true, "block": "market"}, "text": "dowsing"})
	var plan2: Dictionary = _prepare(g2, l2)
	var own_ids: Array = plan2.prepared.listener.knowledge.get("attention_reports", []) if plan2.get("ready", false) else []
	print("own report ids after prepare: %s" % str(own_ids))
	var corrob: Dictionary = _assess(g2, l2, t2, {"group": [other.id, third.id], "yes": true, "block": "market"}, {})
	print("agreement without / with its own matching reading: %.3f / %.3f" % [float(bare.agreement), float(corrob.agreement)])
	check(not own_ids.is_empty() and float(corrob.agreement) > float(bare.agreement) + 0.2 and corrob.tier in ["moderate", "known"], "another's reading matching the listener's own confirms it (%s, against %s without)" % [str(corrob), str(bare)])
	# 6. Role-naming good-info readings (Clerk, Registrar yes) do not confirm on coarse alignment
	#    alone: only when the listener knows the named role holds in the pair or target.
	var ScriptDef = preload("res://sim/script_def.gd")
	var role_script = ScriptDef.new()
	role_script.name = "Role confirm test"
	role_script.town = ["archivist", "seer", "warden", "clerk", "registrar", "gravedigger", "lamplighter"]
	role_script.minions = ["poisoner"]
	role_script.demons = ["demon"]
	role_script.secrets = []
	role_script.secrets_in_play = 0
	var make_role_game := func():
		var gr = Game.new()
		gr.log_dir = "user://test_logs"
		gr.new_case(692, 7, role_script)
		return gr
	var gr1 = make_role_game.call()
	var gr1_goods: Array = gr1.w.living_good()
	var rl1 = gr1_goods[0]
	var rt1 = gr1_goods[1]
	var r_other = gr1.w.npcs.filter(func(m): return m != rl1 and m != rt1)[0]
	var r_other2 = gr1.w.npcs.filter(func(m): return m != rl1 and m != rt1 and m != r_other)[0]
	var clerk_other: Dictionary = _assess(gr1, rl1, rt1, {"pair": [r_other.id, r_other2.id], "role": "seer"}, {}, "clerk")
	check(clerk_other.tier == "none", "a Clerk reading about others doesn't confirm on alignment alone (%s)" % str(clerk_other))
	var gr2 = make_role_game.call()
	var gr2_goods: Array = gr2.w.living_good()
	var clerk_self: Dictionary = _assess(gr2, gr2_goods[0], gr2_goods[1], {"pair": [gr2_goods[0].id, gr2_goods[2].id], "role": gr2_goods[0].role}, {}, "clerk")
	check(clerk_self.tier == "known" and clerk_self.source == "fact", "a Clerk reading naming the listener's own role confirms as fact (%s)" % str(clerk_self))
	var gr3 = make_role_game.call()
	gr3.w.day = 2
	var gd_l = gr3.w.living_good()[0]
	var gd_t = gr3.w.living_good()[1]
	var gd_dead = gr3.w.npcs.filter(func(m): return m != gd_l and m != gd_t)[0]
	var gd_other = gr3.w.npcs.filter(func(m): return m != gd_l and m != gd_t and m != gd_dead)[0]
	gd_l.role = "gravedigger"
	gd_dead.alive = false
	gd_dead.death_cause = "executed"
	gd_dead.death_day = 1
	gr3.w.public_event("execution", [gd_dead.id], "", {"role": "seer"})
	gd_l.info_log.append({"day": 1, "phase": 3, "role": "gravedigger", "shared": false, "true": true, "data": {"executed": gd_dead.id, "role": "seer"}, "text": "gd"})
	var clerk_gd: Dictionary = _assess(gr3, gd_l, gd_t, {"pair": [gd_dead.id, gd_other.id], "role": "seer"}, {}, "clerk")
	check(clerk_gd.tier == "moderate" and clerk_gd.source == "belief", "a Clerk reading backed by the listener's own Gravedigger reading confirms moderately (%s)" % str(clerk_gd))
	var gr4 = make_role_game.call()
	gr4.w.day = 2
	var gr4_g: Array = gr4.w.living_good()
	var reg_other: Dictionary = _assess(gr4, gr4_g[0], gr4_g[1], {"roles": ["seer", "warden", "lamplighter"], "target": gr4_g[2].id, "yes": true}, {}, "registrar")
	check(reg_other.tier == "none", "a Registrar yes on someone the listener has no view of confirms nothing (%s)" % str(reg_other))
	# About someone else it's a one-person reading, so it confirms by what the listener believes
	# of them (Michael, Nov 19; Lantern on #877): a listener sure the target is good is confirmed.
	var reg_believed: Dictionary = _assess(gr4, gr4_g[0], gr4_g[1], {"roles": ["seer", "warden", "lamplighter"], "target": gr4_g[2].id, "yes": true}, {gr4_g[2].id: 0.02}, "registrar")
	check(reg_believed.tier == "moderate" and reg_believed.source == "belief", "a Registrar yes on someone the listener firmly believes good confirms it (%s)" % str(reg_believed))
	var gr5 = make_role_game.call()
	gr5.w.day = 2
	var gr5_g: Array = gr5.w.living_good()
	var hit_roles: Array = [gr5_g[0].role]
	for r in ["seer", "warden", "lamplighter", "archivist"]:
		if not (r in hit_roles) and hit_roles.size() < 3:
			hit_roles.append(r)
	var reg_self_hit: Dictionary = _assess(gr5, gr5_g[0], gr5_g[1], {"roles": hit_roles, "target": gr5_g[0].id, "yes": true}, {}, "registrar")
	check(reg_self_hit.tier == "known" and reg_self_hit.source == "fact", "a Registrar yes putting the listener on the slate confirms its own role (%s)" % str(reg_self_hit))
	var gr6 = make_role_game.call()
	gr6.w.day = 2
	var gr6_g: Array = gr6.w.living_good()
	var non_self_roles: Array = ["seer", "warden", "lamplighter", "archivist", "clerk"].filter(func(r): return r != gr6_g[0].role).slice(0, 3)
	var reg_self_miss: Dictionary = _assess(gr6, gr6_g[0], gr6_g[1], {"roles": non_self_roles, "target": gr6_g[0].id, "yes": true}, {}, "registrar")
	check(reg_self_miss.tier == "none", "a Registrar yes omitting the listener's own role confirms nothing (%s)" % str(reg_self_miss))
	# 6c. An echo of the hanging (Michael, Dec 21; playtest 35941): naming a hanged soul, or one the
	#    listener voted to hang, as evil confirms only through its content, never its alignment,
	#    since the town (or the listener) already said it. Lian's "Merrin, whom we hanged, was the
	#    Revenant", with no curse, earned trust from every voter that way.
	_echo_checks()
	# 6b. A Martyr's save proves its role before the whole town (playtest 73881; Michael, Dec 10):
	#    a Clerk's pair naming it is a known fact, though it was heard, and judged, before the save.
	_martyr_proof()
	# 7. Tutorial regression: on day 1 of the tutorial deal, Agnes (Archivist) never confirms
	#    Hollis's bluffed Clerk reading ("one of Dorian or Greta is Magistrate").
	var TutorialCase = preload("res://sim/tutorial_case.gd")
	var gt = Game.new()
	gt.log_dir = "user://test_logs"
	gt.new_case(TutorialCase.SEED, 7, TutorialCase.case_script(), TutorialCase.scripted())
	gt.command("go agnes")
	gt.command("talk agnes")
	gt.command("ask gift")
	gt.command("ask night")
	gt.command("ask case")
	if not gt.pending_request.is_empty():
		gt.command("yes")
	for _i in range(4):
		if gt.w.phase == 2 or gt.state == "meeting":
			break
		gt.command("decline" if gt.state == "approach" else "wait")
	gt.command("go tavern")
	gt.command("gossip")
	for _i in range(10):
		if gt.state == "night":
			break
		if gt.state == "nomination":
			gt.command("vote no" if gt.w.meeting.pending.get("proceeded", false) else "hear")
		elif gt.town_quiet:
			gt.command("done")
		else:
			gt.command("wait")
	var agnes = gt.w.by_id["agnes"]
	check(not agnes.workshop_state.get("confirmed_readings", {}).has("hollis"), "tutorial day 1: Agnes does not confirm Howell's bluffed Clerk reading (%s)" % str(agnes.workshop_state.get("confirmed_readings", {})))
	print("Reading confirm: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## A dealt Martyr `m`, a Clerk's teller, a listener and a fourth soul, on day 2.
func _martyr_game() -> Dictionary:
	var make_script := func():
		var sc = preload("res://sim/script_def.gd").new()
		sc.name = "Martyr confirm test"
		sc.town = ["martyr", "seer", "warden", "clerk", "registrar", "gravedigger", "lamplighter"]
		sc.minions = ["poisoner"]
		sc.demons = ["demon"]
		sc.secrets = []
		sc.secrets_in_play = 0
		return sc
	var pick := func(g) -> Dictionary:
		var ms: Array = g.w.npcs.filter(func(n): return n.role == "martyr")
		var rest: Array = g.w.living_good().filter(func(n): return n.role != "martyr")
		if ms.is_empty() or rest.size() < 3:
			return {}
		return {"m": ms[0], "l": rest[0], "t": rest[1], "o": rest[2]}
	var found: Dictionary = FixtureSeeds.search_deal(pick, 7, FixtureSeeds.SEEDS_FROM, FixtureSeeds.SEEDS_COUNT, make_script)
	if not found.is_empty():
		found.g.w.day = 2
	return found


## 6c's checks, on deals found the way the game deals them (FixtureSeeds, setup only) with readings
## their tellers could really give: an evil soul's Gravedigger bluff, as Lian's in 35941, and a real
## Registrar's true "yes" on the Poisoner (Codex on #1224).
func _echo_checks() -> void:
	var ScriptDef = preload("res://sim/script_def.gd")
	var make_script := func():
		var sc = ScriptDef.new()
		sc.name = "Echo test"
		sc.town = ["dowser", "seer", "warden", "clerk", "archivist", "lamplighter", "gravedigger", "registrar"]
		sc.minions = ["poisoner"]
		sc.demons = ["demon"]
		sc.secrets = []
		sc.secrets_in_play = 0
		return sc
	# A good Registrar, a good listener and a good soul to hang; nobody holds the Gravedigger, so
	# evil can bluff it.
	var pick := func(g) -> Dictionary:
		if g.w.npcs.any(func(n): return n.role == "gravedigger"):
			return {}
		var regs: Array = g.w.living_good().filter(func(n): return n.role == "registrar")
		var pois: Array = g.w.npcs.filter(func(n): return n.role == "poisoner")
		var evil: Array = g.w.npcs.filter(func(n): return n.is_evil())
		if regs.is_empty() or pois.is_empty():
			return {}
		var rest: Array = g.w.living_good().filter(func(n): return n != regs[0])
		if rest.size() < 2:
			return {}
		return {"r": regs[0].id, "p": pois[0].id, "e1": evil[0].id, "l": rest[0].id, "h": rest[1].id}
	var found: Dictionary = FixtureSeeds.search_deal(pick, 7, FixtureSeeds.SEEDS_FROM, FixtureSeeds.SEEDS_COUNT, make_script)
	check(not found.is_empty(), "(fixture) a deal with a good Registrar and no Gravedigger in play")
	if found.is_empty():
		return
	var fresh := func():
		var gx = Game.new()
		gx.log_dir = "user://test_logs"
		gx.new_case(int(found.seed), 7, make_script.call())
		return gx
	# An evil soul bluffing the Gravedigger names a hanged good soul a Minion, to a listener 92% sure
	# that soul was evil: no confirmation.
	var g1 = fresh.call()
	g1.w.day = 2
	var hanged = g1.w.by_id[found.h]
	hanged.alive = false
	hanged.death_cause = "executed"
	hanged.death_day = 1
	g1.w.public_event("execution", [hanged.id], "", {"role": hanged.role})
	var echo_gd: Dictionary = _assess(g1, g1.w.by_id[found.l], g1.w.by_id[found.e1], {"executed": hanged.id, "role": "poisoner"}, {hanged.id: 0.92}, "gravedigger")
	check(echo_gd.tier == "none", "an evil Gravedigger bluff naming the hanged a Minion, against a listener sure they were evil, confirms nothing (%s)" % str(echo_gd))
	# The listener's own yes vote counts the same: the real Registrar's true "yes" on the Poisoner,
	# its register listing the Poisoner, where the listener voted to hang the Poisoner. Without the
	# vote it confirms by belief.
	var reg: Dictionary = {"roles": ["poisoner", "seer", "warden"], "target": found.p, "yes": true}
	var g2 = fresh.call()
	g2.w.public_event("vote_yes", [found.p], found.l)
	var echo_vote: Dictionary = _assess(g2, g2.w.by_id[found.l], g2.w.by_id[found.r], reg, {found.p: 0.92}, "registrar")
	var g3 = fresh.call()
	var no_vote: Dictionary = _assess(g3, g3.w.by_id[found.l], g3.w.by_id[found.r], reg, {found.p: 0.92}, "registrar")
	check(no_vote.tier in ["small", "moderate"] and no_vote.source == "belief", "(control) the same Registrar reading, no vote, confirms by belief (%s)" % str(no_vote))
	# Only its content counts now: CaseEval's "holds", which weighs worlds by the team prior and so
	# reads below the 92% the listener acts on (a step down, moderate to small, here).
	check(float(echo_vote.agreement) < float(no_vote.agreement) - 0.01 and echo_vote.tier != "moderate", "pointing at someone the listener voted to hang confirms only through its content, not the belief it echoes (%s; %s without the vote)" % [str(echo_vote), no_vote.tier])


## The public record of `m` hanging in `saved`'s place (roles/martyr.gd, on_substitute_execution).
func _save(w, m, saved) -> void:
	m.alive = false
	m.death_cause = "martyr"
	m.death_day = w.day
	w.public_event("martyr_declared", [m.id, saved.id], m.id, {"saved": true})
	w.public_event("martyr", [m.id, saved.id], m.id)


func _judge(g, l) -> void:
	var plan: Dictionary = _prepare(g, l)
	var who: Dictionary = Jury._eval_listener(plan.prepared.listener, plan.prepared.listener.knowledge.get("own_reports", []))
	preload("res://sim/social.gd").reading_confirm_trust(g.w, l, plan.prepared.view, who, {})


func _martyr_proof() -> void:
	var f: Dictionary = _martyr_game()
	check(not f.is_empty(), "found a 7-NPC deal with a Martyr")
	if f.is_empty():
		return
	var w = f.g.w
	var pair: Dictionary = {"pair": [f.m.id, f.o.id], "role": "martyr"}
	var early: Dictionary = _assess(f.g, f.l, f.t, pair, {}, "clerk")
	check(early.tier == "none", "before the save, a Clerk's pair naming the Martyr confirms nothing (%s)" % str(early))
	_judge(f.g, f.l)
	f.l.npc_trust[f.t.id] = 0.5
	_judge(f.g, f.l)
	check(is_equal_approx(f.l.npc_trust[f.t.id], 0.5), "judged once, it isn't judged again without proof")
	_save(w, f.m, f.o)
	_judge(f.g, f.l)
	check(is_equal_approx(f.l.npc_trust[f.t.id], 0.5 + Tuning.Trust.READING_TRUST_KNOWN), "after the save, the reading heard before it earns its teller trust (%.3f)" % f.l.npc_trust[f.t.id])
	check(str(f.l.workshop_state.get("confirmed_readings", {}).get(f.t.id, {}).get("tier", "")) == "known", "and is kept as a known fact to speak of")
	_judge(f.g, f.l)
	check(is_equal_approx(f.l.npc_trust[f.t.id], 0.5 + Tuning.Trust.READING_TRUST_KNOWN), "only once")
	# Heard only after the save; a pair naming another role, or without the Martyr, isn't proven.
	var f2: Dictionary = _martyr_game()
	var f3: Dictionary = _martyr_game()
	var f4: Dictionary = _martyr_game()
	var f5: Dictionary = _martyr_game()
	check(not (f2.is_empty() or f3.is_empty() or f4.is_empty() or f5.is_empty()), "(fixture) the same deal again for each case")
	if f2.is_empty() or f3.is_empty() or f4.is_empty() or f5.is_empty():
		return
	_save(f2.g.w, f2.m, f2.o)
	var wrong: Dictionary = _assess(f2.g, f2.l, f2.t, {"pair": [f2.m.id, f2.o.id], "role": "seer"}, {}, "clerk")
	check(wrong.tier == "none", "a pair with the Martyr in it naming another role isn't confirmed (%s)" % str(wrong))
	_save(f3.g.w, f3.m, f3.o)
	var reg: Dictionary = _assess(f3.g, f3.l, f3.t, {"roles": ["martyr", "seer", "warden"], "target": f3.m.id, "yes": true}, {}, "registrar")
	check(reg.tier == "known", "a Registrar's yes on the Martyr, the Martyr among its roles, is a known fact (%s)" % str(reg))
	# A declaration that failed proves nothing.
	f4.g.w.public_event("martyr_declared", [f4.m.id, f4.o.id], f4.m.id, {"saved": false})
	var failed: Dictionary = _assess(f4.g, f4.l, f4.t, {"pair": [f4.m.id, f4.o.id], "role": "martyr"}, {}, "clerk")
	check(failed.tier == "none", "a declaration that failed proves nothing (%s)" % str(failed))
	# A pair naming the Martyr's role without the Martyr in it isn't proven by the save.
	var lst: Dictionary = {"knowledge": {"public_roles": {f2.m.id: "martyr"}}}
	check(not Confirm.proved_in_public({"role": "clerk", "data": {"pair": [f2.o.id, f2.t.id], "role": "martyr"}}, lst), "a pair naming \"martyr\" without the Martyr in it isn't proven by the save")
	check(Confirm.proved_in_public({"role": "clerk", "data": {"pair": [f2.o.id, f2.m.id], "role": "martyr"}}, lst), "(fixture) with the Martyr in it, it is")
	# First heard only after the save: it repeats what the whole town knows, so it earns its
	# teller nothing (Lantern on #908).
	_save(f5.g.w, f5.m, f5.o)
	f5.g.w.day = 3
	_assess(f5.g, f5.l, f5.t, {"pair": [f5.m.id, f5.o.id], "role": "martyr"}, {}, "clerk")
	f5.l.npc_trust[f5.t.id] = 0.5
	_judge(f5.g, f5.l)
	check(f5.l.npc_trust[f5.t.id] < 0.5 + Tuning.Trust.READING_TRUST_KNOWN - 1e-6, "a Clerk's pair naming the Martyr, first heard after the save, isn't a known fact of its teller (%.3f)" % f5.l.npc_trust[f5.t.id])
	check(str(f5.l.workshop_state.get("confirmed_readings", {}).get(f5.t.id, {}).get("tier", "")) != "known", "nor kept as one to speak of")


## The listener hears `teller`'s Dowser reading `data`, then is asked whether it confirms what
## it holds, with its chances that some people are evil set to `chances`.
func _assess(g, listener, teller, data: Dictionary, chances: Dictionary, role := "dowser") -> Dictionary:
	var w = g.w
	var entry: Dictionary = {"day": 0 if role == "clerk" else 1, "phase": 3 if role in ["clerk", "gravedigger", "registrar", "confessor"] else 2, "role": role, "shared": true, "true": true, "data": data,
		"text": "dowsing %s" % str(data)}
	if teller == listener:
		listener.info_log.append(entry)
	else:
		teller.info_log.append(entry)
		Mind.apply_info(w, listener, teller, entry, 0.8)
	var plan: Dictionary = _prepare(g, listener)
	if not plan.get("ready", false):
		return {"tier": "unprepared", "agreement": 0.0, "source": "", "issues": plan.get("issues", [])}
	var view: Dictionary = plan.prepared.view
	var who: Dictionary = Jury._eval_listener(plan.prepared.listener, plan.prepared.listener.knowledge.get("own_reports", []))
	var cards: Array = view.cards.filter(func(c):
		if c.get("kind", "") != "report" or str(c.get("role", "")) != role or str(c.get("source", "")) != teller.id:
			return false
		for k in ["group", "pair", "target"]:
			if data.has(k) and c.get("data", {}).get(k) != data.get(k):
				return false
		return true)
	if cards.is_empty():
		return {"tier": "no card", "agreement": 0.0, "source": ""}
	return Confirm.assess(view, cards[-1], who, chances)


func _prepare(g, listener) -> Dictionary:
	var input: Dictionary = Bridge.capture(g, [], listener.id, "private", listener)
	var st: Dictionary = listener.workshop_state
	return Shared.prepare(input, st.get("presentations", {}), listener.ledger, st.get("withdrawn", {}), st.get("attention_focus", []))
