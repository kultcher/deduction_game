## Monitor judge likelihood (A1) and smarter evil Monitor bluffs (A2) tests:
##   1. Sum-to-1 invariant over all script roles + "nobody walked" (GD & C#).
##   2. C# kernel vs GDScript mirror parity (exact < 1e-12) across alignments, Marked, Hexer.
##   3. Crowded-night dilution (E[1/(1+K)] vs naive 1 - prod(1 - P)).
##   4. Marked matching: MARKED_CHECK_CHANCE / E for evil roles, (1 - MARKED_CHECK_CHANCE) * g for good.
##   5. End-to-end CaseEval: honest Monitor points at evil/Marked crosser; impossible claim catches liar.
##   6. Smarter evil Monitor bluffs: no sg.role leak, no dead/non-walking/teammate-bluff roles, seen-walker handling.
extends SceneTree

const C = preload("res://sim/content.gd")
const Game = preload("res://game/game.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Tuning = preload("res://sim/tuning.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")
const Oracles = preload("res://tools/live_activity_oracles.gd")
const Solver = preload("res://workshop/solver.gd")
const SolverBackend = preload("res://workshop/solver_backend.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Caches = preload("res://workshop/caches.gd")

var failures: Array[String] = []


func _check(cond: bool, msg: String) -> void:
	if not cond:
		failures.append(msg)
		print("  FAIL: " + msg)
	else:
		print("  PASS: " + msg)


func _init() -> void:
	_test_sum_to_one_and_parity()
	_test_broken_monitor_closed_form()
	_test_crowded_dilution_and_marked()
	_test_declared_demon_and_scion_split()
	_test_case_eval_end_to_end()
	_test_smarter_evil_bluffs()
	_test_keeps_its_cover()
	if failures.is_empty():
		print("ALL PASS (test_monitor_rework)")
		quit(0)
	else:
		print("FAILED %d checks" % failures.size())
		quit(1)


func _make_view(cards: Array, town: Array, minions: Array, demons: Array, modifiers: Array = ["marked", "delusional"]) -> Dictionary:
	var people: Array = []
	var homes: Array = ["square", "market", "docks", "hill", "square", "market", "docks"]
	for i in range(7):
		people.append({"id": C.CAST[i].id, "name": C.CAST[i].name, "home": homes[i], "alive": true})
	return {
		"seed": 7701,
		"day": 2,
		"people": people,
		"cards": cards,
		"evil_count": 2,
		"alignment_epoch": "Original alignment",
		"live_activity": true,
		"history": [],
		"script_town": town.duplicate(),
		"script_minions": minions.duplicate(),
		"script_demons": demons.duplicate(),
		"world_options": {"modifiers": modifiers.duplicate(), "roles": true, "identities": true},
		"timeline": {"deaths": {}, "death_ticks": {}, "executions": {}, "events": []},
	}


func _test_sum_to_one_and_parity() -> void:
	Caches.clear_all()
	var town: Array = ["monitor", "seer", "nightwatch", "warden", "clerk", "dowser", "archivist"]
	var minions: Array = ["poisoner", "scion"]
	var demons: Array = ["demon"]
	var all_roles: Array = town + minions + demons
	var p0: String = C.CAST[0].id
	var p1: String = C.CAST[1].id
	var p2: String = C.CAST[2].id

	# p1 claims nightwatch; p2 is unclaimed; p0 is the Monitor on square.
	var claim_p1: Dictionary = {"id": "cl_p1", "kind": "claim", "source": p1, "subject": p1, "subjects": [p1], "role": "nightwatch", "day": 1}
	var worlds: Array = [
		{"evil": (1 << 3) | (1 << 4), "demon": 3, "marked": 2, "modifier": "marked", "holders": (1 << 2), "converted": -1},
		{"evil": (1 << 1) | (1 << 5), "demon": 5, "marked": 6, "modifier": "marked", "holders": (1 << 6), "converted": -1},
		{"evil": (1 << 2) | (1 << 6), "demon": 2, "marked": 1, "modifier": "marked", "holders": (1 << 1), "converted": -1},
	]

	var max_sum_err: float = 0.0
	var max_parity_err: float = 0.0
	var bridge = SolverBackend._bridge()

	for w in worlds:
		var packed_w: int = SolverBackend.pack_world(w)
		for day_type in [false, true]:
			var sum_gd: float = 0.0
			var sum_cs: float = 0.0
			var nobody_p: float = -1.0
			for r in all_roles:
				var mon_card: Dictionary = {
					"id": "mon_%s" % r, "fact_id": "mon_%s" % r, "kind": "report",
					"source": p0, "role": "monitor", "night": 1,
					"observed_at": {"day": 1, "phase": "night"},
					"data": {"block": "square", "walked": true, "role": r},
					"text": "a %s walked on square" % r,
				}
				var cards: Array = [claim_p1, mon_card]
				var view: Dictionary = _make_view(cards, town, minions, demons)
				var fs: Array = LiveActivity.factors(view, cards, {})
				var factor: Dictionary = fs[0]
				var fh: int = LiveActivity._ensure_factor_handle(factor)
				var mt: Dictionary = factor.monitor_tables[0]
				var p_gd: float = LiveActivity.monitor_walked_prob_gd(mt, w, day_type)
				var p_cs: float = float(bridge.LiveMonitorWalkedProb(packed_w, fh, 0, day_type))
				max_parity_err = maxf(max_parity_err, absf(p_gd - p_cs))
				sum_gd += p_gd
				sum_cs += p_cs
				if nobody_p < 0.0:
					nobody_p = LiveActivity.monitor_nobody_prob_gd(mt, w, day_type)
			max_sum_err = maxf(max_sum_err, absf(sum_gd + nobody_p - 1.0))
			max_sum_err = maxf(max_sum_err, absf(sum_cs + nobody_p - 1.0))

	_check(max_sum_err < 1e-12, "Sum over all script roles + nobody_walked == 1.0 identically (max err=%s)" % str(max_sum_err))
	_check(max_parity_err < 1e-12, "C# MonitorWalkedProb matches GDScript mirror to < 1e-12 (max err=%s)" % str(max_parity_err))

	# Also verify full MonitorScoreWorld parity (including Delusional & evil tellers) C# vs GD:
	var mon_p: Dictionary = {
		"id": "mon_par", "fact_id": "mon_par", "kind": "report",
		"source": p0, "role": "monitor", "night": 1,
		"observed_at": {"day": 1, "phase": "night"},
		"data": {"block": "square", "walked": true, "role": "poisoner"},
		"text": "a Poisoner walked on square",
	}
	var cards_s: Array = [claim_p1, mon_p]
	var view_s: Dictionary = _make_view(cards_s, town, minions, demons)
	var f_s: Dictionary = LiveActivity.factors(view_s, cards_s, {})[0]
	var fh_s: int = LiveActivity._ensure_factor_handle(f_s)
	var mt_s: Dictionary = f_s.monitor_tables[0]
	var score_worlds: Array = [
		{"evil": (1 << 3) | (1 << 4), "demon": 3, "marked": 2, "modifier": "marked", "holders": (1 << 2), "converted": -1},
		{"evil": (1 << 3) | (1 << 4), "demon": 3, "marked": -1, "modifier": "delusional", "holders": (1 << 0), "converted": -1},
		{"evil": (1 << 0) | (1 << 4), "demon": 4, "marked": 2, "modifier": "marked", "holders": (1 << 2), "converted": -1},
	]
	var max_score_err: float = 0.0
	for sw in score_worlds:
		var pw: int = SolverBackend.pack_world(sw)
		for dt in [false, true]:
			var s_gd: float = Oracles.monitor_walked_score_gd(mt_s, sw, dt)
			var s_cs: float = float(bridge.LiveMonitorWalkedScore(pw, fh_s, dt))
			max_score_err = maxf(max_score_err, absf(s_gd - s_cs))
	_check(max_score_err < 1e-12, "C# MonitorScoreWorld matches GDScript mirror across sound/Delusional/evil worlds (max err=%s)" % str(max_score_err))
	# A8 (Michael, Dec 7): a "no one walked" table, scored by pNobody / 0.4, matches too.
	var mon_n: Dictionary = mon_p.duplicate(true)
	mon_n["id"] = "mon_nob"
	mon_n["fact_id"] = "mon_nob"
	mon_n["data"] = {"block": "square", "walked": false}
	var cards_n: Array = [claim_p1, mon_n]
	var view_n: Dictionary = _make_view(cards_n, town, minions, demons)
	var f_n: Dictionary = LiveActivity.factors(view_n, cards_n, {})[0]
	var fh_n: int = LiveActivity._ensure_factor_handle(f_n)
	var mt_n: Dictionary = f_n.monitor_tables[0]
	var max_nob_err: float = 0.0
	for sw in score_worlds:
		var pw: int = SolverBackend.pack_world(sw)
		for dt in [false, true]:
			max_nob_err = maxf(max_nob_err, absf(Oracles.monitor_walked_score_gd(mt_n, sw, dt) - float(bridge.LiveMonitorWalkedScore(pw, fh_n, dt))))
	_check(bool(mt_n.get("nobody", false)) and max_nob_err < 1e-12, "a 'no one walked' table: C# matches the GDScript mirror (max err=%s)" % str(max_nob_err))


func _test_broken_monitor_closed_form() -> void:
	# Quiet block (P_nobody = 1, P_walk = 0): broken Monitor always says "walked" at 1/S,
	# so brokenRatio = (1/S) / (0.6/S) = 1 / 0.6 (~1.6667).
	var mt_quiet: Dictionary = {
		"source_idx": 0, "night": 1, "role_kind": 0, "target_good_idx": 1, "monitor_good_idx": 0,
		"town_count": 7, "minion_count": 2, "demon_count": 1, "omen_mask": 0,
		"told_cursed": false, "night_cursed": false, "broken_chance": 0.1,
		"hearing_weight": 1.0, "marked_evil_chance": Tuning.Setup.MARKED_CHECK_CHANCE,
		"claimed_good_idx": [-1, 1, -1, -1, -1, -1, -1],
		"cross_good": [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
		"cross_minion": [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
		"cross_demon": [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
		"cross_converted": [],
	}
	var w_del: Dictionary = {"evil": (1 << 5) | (1 << 6), "demon": 5, "marked": -1, "modifier": "delusional", "holders": (1 << 0), "converted": -1}
	var sc_quiet_del: float = Oracles.monitor_walked_score_gd(mt_quiet, w_del, false)
	# A broken Monitor says anything plausible (Michael, Nov 30): its branch is neutral.
	_check(absf(sc_quiet_del - 1.0) < 1e-12,
		"Broken/Delusional Monitor on a quiet block is neutral (got %.6f)" % sc_quiet_del)

	# Certain named-role crosser: a broken Monitor's word is still neutral, not read by the
	# sim's exact pattern of mistakes.
	var mt_certain: Dictionary = mt_quiet.duplicate(true)
	mt_certain["cross_good"][1] = 1.0
	var sc_certain_del: float = Oracles.monitor_walked_score_gd(mt_certain, w_del, false)
	_check(absf(sc_certain_del - 1.0) < 1e-12,
		"Broken/Delusional Monitor when the named role is certain to cross is neutral too (got %s)" % str(sc_certain_del))


func _test_declared_demon_and_scion_split() -> void:
	Caches.clear_all()
	var town: Array = ["monitor", "seer", "nightwatch", "warden", "clerk", "dowser", "archivist"]
	var minions: Array = ["poisoner", "scion"]
	var demons: Array = ["demon", "daykiller"]
	var p0: String = C.CAST[0].id
	var mon_demon: Dictionary = {"id": "mon_d", "fact_id": "mon_d", "kind": "report", "source": p0, "role": "monitor", "night": 1,
		"observed_at": {"day": 1, "phase": "night"}, "data": {"block": "square", "walked": true, "role": "demon"}, "text": "a Demon walked on square"}
	var mon_hexer: Dictionary = {"id": "mon_h", "fact_id": "mon_h", "kind": "report", "source": p0, "role": "monitor", "night": 1,
		"observed_at": {"day": 1, "phase": "night"}, "data": {"block": "square", "walked": true, "role": "daykiller"}, "text": "a Hexer walked on square"}
	var view_decl: Dictionary = _make_view([mon_demon, mon_hexer], town, minions, demons)
	view_decl["declared_demon_type"] = "hexer"
	var f_d: Dictionary = LiveActivity.factors(view_decl, [mon_demon, mon_hexer], {})[0]
	var mt_d: Dictionary = f_d.monitor_tables[0]
	var mt_h: Dictionary = f_d.monitor_tables[1]
	_check(int(mt_d.role_kind) == 2 and not bool(mt_d.demon_role_matches_actual) and int(mt_h.role_kind) == 2 and bool(mt_h.demon_role_matches_actual) and int(mt_h.demon_count) == 2 and int(mt_h.declared_demon_count) == 1,
		"Declared 'hexer' restricts actual Demon to hexer while preserving full demon_count=2 for Marked/broken (d_match=%s, h_match=%s, D=%d, declD=%d)" % [str(mt_d.demon_role_matches_actual), str(mt_h.demon_role_matches_actual), int(mt_h.demon_count), int(mt_h.declared_demon_count)])

	# Also verify declared_demon_type = "walker" matches role ID "demon" by type (not role ID):
	var view_walk: Dictionary = _make_view([mon_demon, mon_hexer], town, minions, demons)
	view_walk["declared_demon_type"] = "walker"
	var f_w: Dictionary = LiveActivity.factors(view_walk, [mon_demon, mon_hexer], {})[0]
	_check(bool(f_w.monitor_tables[0].demon_role_matches_actual) and not bool(f_w.monitor_tables[1].demon_role_matches_actual),
		"Declared 'walker' matches 'demon' and excludes 'hexer' for actual Demon while keeping full script pool")

	# Scion succession SplitScore: Monitor report on Night 1 (before Day-2 execution of p5) must
	# affect the Scion split branch (where p5 was Demon on Night 1 and p6 succeeded on Day 2).
	var sight_n2: Dictionary = {"id": "s_n2", "fact_id": "s_n2", "kind": "sighting", "source": C.CAST[2].id, "subject": C.CAST[3].id, "subjects": [C.CAST[3].id], "block": "market", "night": 2, "observed_at": {"day": 2, "phase": "night"}}
	var view_sc: Dictionary = _make_view([mon_demon, sight_n2], town, ["scion"], ["demon"], ["marked"])
	view_sc["day"] = 3
	view_sc["people"][5]["alive"] = false
	view_sc["timeline"] = {
		"deaths": {C.CAST[5].id: 2},
		"death_ticks": {C.CAST[5].id: 10},
		"executions": {"2": [C.CAST[5].id]},
		"events": [
			{"kind": "demon_death", "by": "", "subjects": [C.CAST[1].id], "at": {"day": 1, "phase": "night"}},
			{"kind": "execution", "by": "town", "subjects": [C.CAST[5].id], "at": {"day": 2, "phase": "evening"}},
		],
	}
	var f_with: Dictionary = LiveActivity.factors(view_sc, [mon_demon, sight_n2], {})[0]
	var f_no_mon: Dictionary = LiveActivity.factors(view_sc, [sight_n2], {})[0]
	var w_split: Dictionary = {"evil": (1 << 5) | (1 << 6), "demon": 6, "marked": 2, "modifier": "marked", "holders": (1 << 2), "converted": -1}
	var s_with: float = LiveActivity.score(w_split, f_with)
	var s_no_mon: float = LiveActivity.score(w_split, f_no_mon)
	_check(not f_with.scion_splits.is_empty() and absf(s_with - s_no_mon) > 1e-4,
		"Scion succession SplitScore incorporates pre-execution Monitor reports (splits=%d, with=%.4f, without=%.4f)" % [f_with.scion_splits.size(), s_with, s_no_mon])


func _test_crowded_dilution_and_marked() -> void:
	# Construct a synthetic MonitorTableData dictionary to test exact dilution and Marked rates.
	var mt_base: Dictionary = {
		"source_idx": 0, "role_kind": 0, "target_good_idx": 1, "monitor_good_idx": 0,
		"town_count": 7, "minion_count": 2, "demon_count": 1, "omen_mask": 0,
		"told_cursed": false, "night_cursed": false, "broken_chance": 0.05,
		"hearing_weight": 1.0, "marked_evil_chance": Tuning.Setup.MARKED_CHECK_CHANCE,
		"claimed_good_idx": [-1, 1, 2, -1, -1, -1, -1],
		"cross_good": [0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0],
		"cross_minion": [0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0],
		"cross_demon": [0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0],
		"cross_converted": [],
	}
	var w_clean: Dictionary = {"evil": (1 << 5) | (1 << 6), "demon": 5, "marked": 4, "modifier": "marked", "holders": (1 << 4), "converted": -1}
	var p_solo: float = LiveActivity.monitor_walked_prob_gd(mt_base, w_clean, false)
	var mt_crowded: Dictionary = mt_base.duplicate(true)
	mt_crowded["cross_good"][2] = 1.0  # second good crosser with a different role
	var p_crowded: float = LiveActivity.monitor_walked_prob_gd(mt_crowded, w_clean, false)
	_check(absf(p_solo - 1.0) < 1e-12 and absf(p_crowded - 0.5) < 1e-12,
		"Crowded night dilutes solo crosser from 1.0 to 0.5 (solo=%.3f, crowded=%.3f)" % [p_solo, p_crowded])

	# Marked matching: person 1 is Marked good and crosses alone.
	var w_marked: Dictionary = {"evil": (1 << 5) | (1 << 6), "demon": 5, "marked": 1, "modifier": "marked", "holders": (1 << 1), "converted": -1}
	var p_good_m: float = LiveActivity.monitor_walked_prob_gd(mt_base, w_marked, false)
	var mt_evil: Dictionary = mt_base.duplicate(true)
	mt_evil["role_kind"] = 1  # minion role
	mt_evil["target_good_idx"] = -1
	var p_minion_m: float = LiveActivity.monitor_walked_prob_gd(mt_evil, w_marked, false)
	var mt_demon: Dictionary = mt_base.duplicate(true)
	mt_demon["role_kind"] = 2  # demon role
	mt_demon["target_good_idx"] = -1
	var p_demon_m: float = LiveActivity.monitor_walked_prob_gd(mt_demon, w_marked, false)
	var exp_evil: float = Tuning.Setup.MARKED_CHECK_CHANCE / 3.0  # 2 minions + 1 demon
	var exp_good: float = 1.0 - Tuning.Setup.MARKED_CHECK_CHANCE
	_check(absf(p_good_m - exp_good) < 1e-12 and absf(p_minion_m - exp_evil) < 1e-12 and absf(p_demon_m - exp_evil) < 1e-12,
		"Marked crosser matches evil roles at MARKED_CHECK_CHANCE/E (%.4f) and own good role at 1-MARKED_CHECK_CHANCE (%.4f)" % [p_minion_m, p_good_m])


func _test_case_eval_end_to_end() -> void:
	Caches.clear_all()
	var town: Array = ["monitor", "seer", "nightwatch", "warden", "clerk", "dowser", "archivist"]
	var minions: Array = ["poisoner", "scion"]
	var demons: Array = ["demon"]
	var p0: String = C.CAST[0].id
	var p1: String = C.CAST[1].id
	var p2: String = C.CAST[2].id

	# p1 was seen on square on night 1; p2 has a witness alibi keeping them home.
	var sight_p1: Dictionary = {"id": "s_p1", "fact_id": "s_p1", "kind": "sighting", "source": p2, "subject": p1, "subjects": [p1], "block": "square", "night": 1, "observed_at": {"day": 1, "phase": "night"}}
	var mon_poisoner: Dictionary = {"id": "mon_p", "fact_id": "mon_p", "kind": "report", "source": p0, "role": "monitor", "night": 1,
		"observed_at": {"day": 1, "phase": "night"}, "data": {"block": "square", "walked": true, "role": "poisoner"}, "text": "a Poisoner walked on square"}
	var cards: Array = [sight_p1, mon_poisoner]
	var view: Dictionary = _make_view(cards, town, minions, demons)

	# 1. Monitor "a Poisoner walked" + sighting of p1 on square raises p1's evil posterior:
	var c_p1: Dictionary = Solver.empty_case()
	c_p1.cards = ["s_p1", "mon_p"]
	c_p1.conclusion = {"type": "evil", "target": p1, "at": "Original alignment"}
	var ev_p1: Dictionary = CaseEval.evaluate(view, c_p1)
	var c_p1_no_mon: Dictionary = Solver.empty_case()
	c_p1_no_mon.cards = ["s_p1"]
	c_p1_no_mon.conclusion = {"type": "evil", "target": p1, "at": "Original alignment"}
	var ev_p1_base: Dictionary = CaseEval.evaluate(view, c_p1_no_mon)
	_check(ev_p1.posterior > ev_p1_base.posterior + 0.02,
		"Monitor 'a Poisoner walked' raises evil posterior on known square crosser (%.3f -> %.3f)" % [ev_p1_base.posterior, ev_p1.posterior])

	# 1b. No free honesty token: chance_content == 1.0, and a merely plausible Monitor reading
	# alone is close to neutral on the Monitor itself:
	var mon_plaus: Dictionary = {"id": "mon_nw", "fact_id": "mon_nw", "kind": "report", "source": p0, "role": "monitor", "night": 1,
		"observed_at": {"day": 1, "phase": "night"}, "data": {"block": "square", "walked": true, "role": "nightwatch"}, "text": "a Night Watch walked on square"}
	var view_plaus: Dictionary = _make_view([mon_plaus], town, minions, demons)
	var q_mon: float = CaseEval.chance_content(view_plaus, mon_plaus)
	var c_plaus: Dictionary = Solver.empty_case()
	c_plaus.cards = ["mon_nw"]
	c_plaus.conclusion = {"type": "evil", "target": p0, "at": "Original alignment"}
	var ev_plaus: Dictionary = CaseEval.evaluate(view_plaus, c_plaus)
	# Since stray walks went from 5% to 1% (Michael, Dec 21), someone walking by at all is less usual
	# for an honest Monitor to see, so the reading costs it about 10 points here instead of under 8.
	_check(absf(q_mon - 1.0) < 1e-9 and ev_plaus.posterior > ev_plaus.prior - 0.08 and ev_plaus.posterior < ev_plaus.prior + 0.12,
		"Monitor has no free honesty token (q=%.2f; plausible reading alone: prior=%.3f -> post=%.3f)" % [q_mon, ev_plaus.prior, ev_plaus.posterior])

	# 1c. Honest Monitor fairness with a square crosser:
	var c_hon: Dictionary = Solver.empty_case()
	c_hon.cards = ["s_p1", "mon_p"]
	c_hon.conclusion = {"type": "evil", "target": p0, "at": "Original alignment"}
	var ev_hon: Dictionary = CaseEval.evaluate(view, c_hon)
	var c_hon_base: Dictionary = Solver.empty_case()
	c_hon_base.cards = ["s_p1"]
	c_hon_base.conclusion = {"type": "evil", "target": p0, "at": "Original alignment"}
	var ev_hon_base: Dictionary = CaseEval.evaluate(view, c_hon_base)
	_check(ev_hon.posterior <= ev_hon_base.posterior + 0.02,
		"Honest Monitor naming 'a Poisoner walked' with a square crosser is not penalised (%.3f -> %.3f)" % [ev_hon_base.posterior, ev_hon.posterior])

	# 2. It also raises p1's Marked posterior (verifying CaseEvalKernel markedMask split):
	var c_mk: Dictionary = Solver.empty_case()
	c_mk.cards = ["s_p1", "mon_p"]
	c_mk.conclusion = {"type": "marked", "target": p1, "at": "Original alignment"}
	var ev_mk: Dictionary = CaseEval.evaluate(view, c_mk)
	var c_mk_base: Dictionary = Solver.empty_case()
	c_mk_base.cards = ["s_p1"]
	c_mk_base.conclusion = {"type": "marked", "target": p1, "at": "Original alignment"}
	var ev_mk_base: Dictionary = CaseEval.evaluate(view, c_mk_base)
	_check(ev_mk.posterior > ev_mk_base.posterior + 0.005,
		"Monitor 'a Poisoner walked' raises Marked posterior on square crosser (%.3f -> %.3f)" % [ev_mk_base.posterior, ev_mk.posterior])

	# 3. Lying Monitor naming "poisoner" when all other 6 people have witness alibis home catches the Monitor:
	var alibis: Array = []
	for i in range(1, 7):
		var pid: String = C.CAST[i].id
		alibis.append({"id": "al_%d" % i, "fact_id": "al_%d" % i, "kind": "alibi", "source": p0, "subject": pid, "subjects": [pid], "block": C.CAST[i].id, "night": 1, "observed_at": {"day": 1, "phase": "night"}})
	var cards_lie: Array = alibis + [mon_poisoner]
	var view_lie: Dictionary = _make_view(cards_lie, town, minions, demons, ["marked"])
	var c_mon_evil: Dictionary = Solver.empty_case()
	c_mon_evil.cards = cards_lie.map(func(x): return x.id)
	c_mon_evil.conclusion = {"type": "evil", "target": p0, "at": "Original alignment"}
	var ev_lie: Dictionary = CaseEval.evaluate(view_lie, c_mon_evil)
	_check(ev_lie.posterior > 0.6,
		"Monitor claiming 'a Poisoner walked' when everyone else is confirmed home strongly incriminates the Monitor (post=%.3f)" % ev_lie.posterior)

	# 4. ContentMonitor hasAnsPos unchanged:
	var solved_ans: Dictionary = Solver.solve(view, [mon_poisoner], {}, {"mon_p": {"positive": [p1]}})
	_check(not solved_ans.worlds.is_empty() and solved_ans.worlds.all(func(uw): return ((int(uw.evil) & (1 << 1)) != 0) or int(uw.marked) == 1),
		"ContentMonitor hasAnsPos player-answer check stays intact")


func _test_smarter_evil_bluffs() -> void:
	var g = Game.new()
	g.detailed_logging = false
	var sc = ScriptDef.default_script()
	sc.town = ["monitor", "seer", "clerk", "nightwatch", "warden", "lamplighter", "dowser"]
	sc.minions = ["poisoner", "scion"]
	sc.demons = ["demon"]
	g.new_case(8812, 7, sc)
	var w = g.w
	var d = w.demon()
	var mn = w.by_id[w.minion_ids[0]]
	var goods: Array = w.living_good()
	var sg = goods[0]
	var dead_good = goods[1]
	var walker_good = goods[2]

	# Setup: mn bluffs monitor, d bluffs warden AND lives on mn.home_block (so d's real role "demon"
	# must be excluded!). sg is an UNCLAIMED seer living on mn.home_block.
	w.day = 2
	w.phase = C.NIGHT
	w.evil_plan["bluffs"][mn.id] = "monitor"
	w.evil_plan["bluffs"][d.id] = "warden"
	w.evil_plan["scapegoat"] = sg.id
	d.home_block = mn.home_block
	sg.home_block = mn.home_block
	sg.role = "seer"
	sg.claim_public = false
	sg.claimed_role = ""
	# dead_good publicly claimed lamplighter and died on Day 1.
	dead_good.role = "lamplighter"
	dead_good.claim_public = true
	dead_good.claimed_role = "lamplighter"
	dead_good.alive = false
	dead_good.death_day = 1

	var mdef = C.role_def("monitor")
	mn.talked_with.clear()   # by hand: once they've talked, a teammate's agreed bluff may be named (_backs_a_teammate; Michael, Dec 30)
	var leaked_sg: bool = false
	var named_dead: bool = false
	var named_mate_bluff: bool = false
	var named_mate_real: bool = false
	var named_non_walker: bool = false
	for _i in range(60):
		var gen: Dictionary = mdef.generate_bluff_reading(w, mn, w.evil_plan, sg.id, d, [])
		var dd: Dictionary = gen.get("entry", {}).get("data", {})
		if bool(dd.get("walked", false)):
			var r: String = str(dd.get("role", ""))
			if r == "seer":
				leaked_sg = true
			if r == "lamplighter":
				named_dead = true
			if r == "warden":
				named_mate_bluff = true
			if r == "demon":
				named_mate_real = true
			if str(C.ROLES.get(r, {}).get("align", "")) == "good" and not bool(C.ROLES.get(r, {}).get("night_walk", false)):
				named_non_walker = true
	_check(not leaked_sg and not named_dead and not named_mate_bluff and not named_mate_real and not named_non_walker,
		"Evil Monitor bluff never leaks unclaimed sg.role, never names dead holder, teammate bluff, teammate real role on blk, or non-walking good role")

	# Scapegoat on a DIFFERENT block must not trigger the scapegoat-pointing reason:
	var other_blk: String = "market" if mn.home_block != "market" else "docks"
	sg.home_block = other_blk
	var off_blk_sg_reason: bool = false
	for _i in range(40):
		var gen_off: Dictionary = mdef.generate_bluff_reading(w, mn, w.evil_plan, sg.id, d, [])
		if str(gen_off.get("why", "")).contains("scapegoat"):
			off_blk_sg_reason = true
	_check(not off_blk_sg_reason, "Evil Monitor scapegoat branch is gated on sg.home_block == blk")

	# Also check fake_medium_reading never leaks unclaimed sg.role:
	var med_leaked: bool = false
	for _i in range(40):
		var e: Dictionary = {"day": 2, "role": "monitor"}
		var fm: Dictionary = mdef.fake_medium_reading(w, mn, dead_good, sg.id, sg, d, goods, Callable(), e, false)
		if str(fm.get("entry", {}).get("data", {}).get("role", "")) == "seer":
			med_leaked = true
	_check(not med_leaked, "Monitor fake_medium_reading never leaks unclaimed sg.role")

	# Window sightings on mn.home_block tonight count as seen walkers too:
	walker_good.claim_public = true
	walker_good.claimed_role = "clerk"
	mn.beliefs.append({"kind": "saw", "who": walker_good.id, "block": mn.home_block, "day": w.day, "phase": C.NIGHT, "how": "window"})
	var all_named_clerk: bool = true
	for _i in range(20):
		var gen2: Dictionary = mdef.generate_bluff_reading(w, mn, w.evil_plan, sg.id, d, [])
		var dd2: Dictionary = gen2.get("entry", {}).get("data", {})
		if not bool(dd2.get("walked", false)) or str(dd2.get("role", "")) != "clerk":
			all_named_clerk = false
	_check(all_named_clerk, "Evil Monitor who saw a living claimed walker on its block tonight (including from a window) names their claimed role and never says nobody walked")

	# Fallback when NO valid roles remain: generate_bluff_reading says nobody walked, fake_medium_reading returns {}.
	var old_sc = w.case_script
	var tiny_sc = ScriptDef.default_script()
	tiny_sc.town = ["monitor", "seer", "clerk"]
	tiny_sc.minions = []
	tiny_sc.demons = ["demon"]
	w.case_script = tiny_sc
	mn.beliefs = []
	var gen_empty: Dictionary = mdef.generate_bluff_reading(w, mn, w.evil_plan, sg.id, d, [])
	var fm_empty: Dictionary = mdef.fake_medium_reading(w, mn, dead_good, sg.id, sg, d, goods, Callable(), {"day": 2, "role": "monitor"}, false)
	w.case_script = old_sc
	_check(not bool(gen_empty.get("entry", {}).get("data", {}).get("walked", true)) and (fm_empty.is_empty() or dead_good.home_block != d.home_block),
		"When no valid walker roles remain, Monitor bluff falls back to nobody walked instead of excluded roles")

	# Window-sighting guards:
	#   - Monitor bluffer never fabricates window sightings (returns null).
	#   - Walking bluffer (warden, claimed) rewords framing whisper to how == "street" (while out).
	#   - Non-walking bluffer (clerk) keeps how == "window".
	var Evil = load("res://sim/evil.gd")
	var MindMeeting = load("res://sim/mind_meeting.gd")
	w.evil_plan["daily_planter"] = ""
	w.evil_plan["planter_sighting"] = {}
	w.evil_plan["bluffs"][mn.id] = "monitor"
	mn.claimed_role = ""
	var mon_win_null: bool = true
	for _t in range(15):
		w.evil_plan["fake_sightings"] = {}
		if Evil.fake_night_sighting(w, mn, 2) != null:
			mon_win_null = false
	_check(mon_win_null, "Monitor bluffer never fabricates window sightings via fake_night_sighting")

	w.evil_plan["bluffs"][mn.id] = "warden"
	mn.claimed_role = "warden"
	var saw_walk_street: bool = false
	var walk_ever_window: bool = false
	for _t in range(30):
		w.evil_plan["fake_sightings"] = {}
		var fs_w = Evil.fake_night_sighting(w, mn, 2)
		if fs_w is Dictionary:
			if str(fs_w.get("how", "")) == "street":
				saw_walk_street = true
			else:
				walk_ever_window = true
	_check(saw_walk_street and not walk_ever_window,
		"Walking bluffer's framing whisper is reworded to how='street' (never 'window')")

	w.evil_plan["bluffs"][mn.id] = "clerk"
	mn.claimed_role = "clerk"
	var saw_nonwalk_window: bool = false
	for _t in range(30):
		w.evil_plan["fake_sightings"] = {}
		var fs_nw = Evil.fake_night_sighting(w, mn, 2)
		if fs_nw is Dictionary and str(fs_nw.get("how", "")) == "window":
			saw_nonwalk_window = true
	_check(saw_nonwalk_window, "Non-walking bluffer's framing whisper stays how='window'")

	# Audible guard with actual disclosure keys (player|saw: and town|sighting:):
	w.evil_plan["bluffs"][mn.id] = "archivist"
	mn.claim_public = false
	mn.claimed_role = ""
	mn.beliefs = [{"kind": "saw", "who": sg.id, "block": mn.home_block, "day": 1, "phase": C.NIGHT, "how": "window"}]
	w.bluffs = ["monitor"]
	walker_good.claim_public = true
	walker_good.claimed_role = "archivist"
	mn.told_to = {"player|saw:%s:1" % sg.id: true}
	var sw_player: bool = MindMeeting.switch_taken_bluff(w, mn)
	mn.told_to = {"town|sighting:%s:%s:1:%d:%s" % [mn.id, sg.id, C.NIGHT, mn.home_block]: true}
	var sw_town: bool = MindMeeting.switch_taken_bluff(w, mn)
	_check(not sw_player and not sw_town and str(w.evil_plan["bluffs"][mn.id]) == "archivist",
		"Evil that shared a window sighting via player|saw: or town|sighting: does not audible into Monitor")


## Someone has claimed the Lamplighter before the town, who passes every house: a bluffing Monitor names one rather than say nobody walked
## (Michael, Dec 27; playtest 76676, Constance). Unless evil is framing that person.
func _test_keeps_its_cover() -> void:
	const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var lamp: Array = g.w.living_good().filter(func(m): return m.role == "lamplighter")
		return {"lamp": lamp[0].id} if not lamp.is_empty() else {}, 10)
	_check(not found.is_empty(), "a deal with a Lamplighter")
	if found.is_empty():
		return
	var w = found.g.w
	var lamp = w.by_id[found.lamp]
	var n = w.evil_team().filter(func(m): return m.id != w.demon_id)[0]
	w.evil_plan["bluffs"][n.id] = "monitor"   # injected: the deal may have given it another
	w.day = 1
	w.phase = C.NIGHT
	var mdef = C.role_def("monitor")
	var other = w.living_good().filter(func(m): return m != lamp and m.home_block != n.home_block)[0]
	for id in ["demon_frame", "minion_frame", "scapegoat"]:
		w.evil_plan[id] = other.id   # injected: whom evil frames, first someone else, then the Lamplighter
	var tell := func() -> Dictionary:
		var c: Dictionary = {"nobody": 0, "lamplighter": 0}
		for i in 60:
			var d: Dictionary = mdef.generate_bluff_reading(w, n, w.evil_plan, str(w.evil_plan.scapegoat), w.demon(), []).entry.data
			var k: String = str(d.get("role", "")) if d.walked else "nobody"
			c[k] = int(c.get(k, 0)) + 1
		return c
	var before: Dictionary = tell.call()
	_check(before.nobody > 0, "nobody has claimed it: it may say nobody walked (%s)" % str(before))
	FixtureSeeds.inject_claim(lamp, "lamplighter")
	var after: Dictionary = tell.call()
	_check(after.nobody == 0 and after.lamplighter == 60, "one has: it says a Lamplighter passed (%s)" % str(after))
	for id in ["demon_frame", "minion_frame", "scapegoat"]:
		w.evil_plan[id] = lamp.id
	var framed: Dictionary = tell.call()
	_check(framed.nobody > 0, "evil frames the Lamplighter: it may still say nobody walked (%s)" % str(framed))
	_backs_a_teammate(mdef, w, n, other)


## A teammate's agreed bluff counts before it's claimed, once the two have talked (Michael, Dec 30: "Go with option A on Monitor"; playtest 97629, note 9).
func _backs_a_teammate(mdef, w, n, frame) -> void:
	var mate = w.evil_team().filter(func(m): return m != n)[0]
	for m in w.npcs:   # set by hand: nobody has claimed anything
		m.claim_public = false
		m.claimed_role = ""
		m.max_tier = 0
	for id in ["demon_frame", "minion_frame", "scapegoat"]:
		w.evil_plan[id] = frame.id
	w.public_claims.clear()
	n.known_claims.clear()
	n.intel.clear()
	n.info_log.clear()
	w.evil_plan["bluffs"][mate.id] = "lamplighter"   # injected: the agreed bluff
	var tell := func() -> Array:
		return range(60).map(func(_i):
			var d: Dictionary = mdef.generate_bluff_reading(w, n, w.evil_plan, frame.id, w.demon(), []).entry.data
			return str(d.get("role", "")) if d.walked else "nobody")
	n.talked_with.erase(mate.id)
	var apart: Array = tell.call()
	_check(apart.has("nobody") and not apart.has("lamplighter"), "they haven't talked: it may say nobody walked, and never names the teammate's bluff")
	n.talked_with[mate.id] = 0
	_check(tell.call().all(func(x): return x == "lamplighter"), "they have: it says a Lamplighter passed")
	for id in ["demon_frame", "minion_frame", "scapegoat"]:
		w.evil_plan[id] = mate.id   # injected: evil has given the teammate up
	_check(tell.call().has("nobody"), "not for one evil is framing")
