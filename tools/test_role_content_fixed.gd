## Regression & C#-vs-GDScript parity suite for removing free honesty credit from
## Coroner, Clerk, Martyr, Gravedigger, Archivist, and Registrar (Quill's probe, Nov 30):
##   1. Exact world-by-world parity between C# Solver.report_table and GDScript Solver._report_holds.
##   2. Off-script roles fail for Clerk, Archivist, Gravedigger, Coroner, and Registrar.
##   3. Martyr outcome reading on a never-hanged target strongly incriminates the teller.
##   4. Merely likely readings stay near-neutral (and Registrar "no" x3 does not stack free credit).
extends SceneTree

const C = preload("res://sim/content.gd")
const Game = preload("res://game/game.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Solver = preload("res://workshop/solver.gd")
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
	_check(CaseEval.ROLE_CONTENT_FIXED == ["nightwatch", "wakeman", "warden", "veteran", "seer", "martyr"],
		"ROLE_CONTENT_FIXED keeps only nightwatch, wakeman, warden, veteran, seer, martyr")
	_check(is_equal_approx(CaseEval._chance_content_fixed({}, {"role": "martyr", "data": {"target": "a", "evil": true}}), 1.0),
		"Martyr fixed chance_content is 1.0 (no free honesty credit)")
	_test_cs_vs_gd_parity()
	_test_quill_probe_invariants()
	_test_listener_weighted_q_parity()
	_test_broken_readings_on_script()
	if failures.is_empty():
		print("ALL PASS (test_role_content_fixed)")
		quit(0)
	else:
		print("FAILED %d checks" % failures.size())
		quit(1)


func _build_view(seed_val: int, n_npcs: int, cards: Array, events: Array = [], deaths: Dictionary = {}, execs: Dictionary = {}) -> Dictionary:
	Caches.clear_all()
	var sc = ScriptDef.default_script()
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(seed_val, n_npcs, sc)
	var people: Array = []
	for n in g.w.npcs:
		people.append({"id": n.id, "name": n.name, "home": n.home_block, "alive": not deaths.has(n.id), "work": n.work, "work_phases": n.work_phases.duplicate()})
	var dticks: Dictionary = {}
	for pid in deaths:
		dticks[pid] = int(deaths[pid]) * 4 + 3
	return {
		"seed": seed_val, "day": 4, "people": people, "cards": cards,
		"evil_count": 1 + int(C.SETUPS.get(n_npcs, {"minions": 1}).minions),
		"alignment_epoch": "Original alignment", "live_activity": true,
		"history": [], "script_town": sc.town.duplicate(), "script_minions": sc.minions.duplicate(), "script_demons": sc.demons.duplicate(),
		"world_options": {"modifiers": sc.secrets.duplicate(), "roles": true, "identities": true},
		"timeline": {"deaths": deaths, "death_ticks": dticks, "executions": execs, "events": events},
	}


func _test_cs_vs_gd_parity() -> void:
	var sc = ScriptDef.default_script()
	var off_good: String = C.GOOD_ROLES.filter(func(r): return r not in sc.town)[0]
	var off_min: String = C.MINION_ROLES.filter(func(r): return r not in sc.minions)[0]
	var on_good: String = sc.town[0]
	var on_good2: String = sc.town[1]
	var on_good3: String = sc.town[2]
	var on_min: String = sc.minions[0]

	var g = Game.new()
	g.detailed_logging = false
	g.new_case(77, 7, sc)
	var m: String = g.w.npcs[0].id
	var v: String = g.w.npcs[1].id
	var p2: String = g.w.npcs[2].id
	var ex_ev: Array = [{"kind": "execution", "by": "town", "subjects": [v], "at": {"day": 1, "phase": "evening"}}]
	var nv_ev: Array = [{"kind": "demon_death", "by": "", "subjects": [v], "at": {"day": 1, "phase": "night"}}]

	var cases: Array = [
		["clerk_on", {"id": "c1", "kind": "report", "source": m, "role": "clerk", "night": 0, "observed_at": {"day": 0, "phase": "night"}, "data": {"pair": [v, p2], "role": on_good}}, [], {}, {}],
		["clerk_off", {"id": "c2", "kind": "report", "source": m, "role": "clerk", "night": 0, "observed_at": {"day": 0, "phase": "night"}, "data": {"pair": [v, p2], "role": off_good}}, [], {}, {}],
		["arch_on", {"id": "a1", "kind": "report", "source": m, "role": "archivist", "night": 0, "observed_at": {"day": 0, "phase": "night"}, "data": {"pair": [v, p2], "role": on_min}}, [], {}, {}],
		["arch_off", {"id": "a2", "kind": "report", "source": m, "role": "archivist", "night": 0, "observed_at": {"day": 0, "phase": "night"}, "data": {"pair": [v, p2], "role": off_min}}, [], {}, {}],
		["gd_good", {"id": "g1", "kind": "report", "source": m, "role": "gravedigger", "night": 1, "observed_at": {"day": 1, "phase": "night"}, "data": {"executed": v, "role": on_good}}, ex_ev, {v: 1}, {"1": [v]}],
		["gd_min", {"id": "g2", "kind": "report", "source": m, "role": "gravedigger", "night": 1, "observed_at": {"day": 1, "phase": "night"}, "data": {"executed": v, "role": on_min}}, ex_ev, {v: 1}, {"1": [v]}],
		["gd_dem", {"id": "g3", "kind": "report", "source": m, "role": "gravedigger", "night": 1, "observed_at": {"day": 1, "phase": "night"}, "data": {"executed": v, "role": "demon"}}, ex_ev, {v: 1}, {"1": [v]}],
		["gd_off", {"id": "g4", "kind": "report", "source": m, "role": "gravedigger", "night": 1, "observed_at": {"day": 1, "phase": "night"}, "data": {"executed": v, "role": off_good}}, ex_ev, {v: 1}, {"1": [v]}],
		["exec_good", {"id": "e1", "kind": "report", "source": m, "role": "coroner", "night": 2, "observed_at": {"day": 2, "phase": "morning"}, "data": {"target": v, "chosen": 1, "align": "good", "roles": [on_good]}}, nv_ev, {v: 1}, {}],
		["exec_evil", {"id": "e2", "kind": "report", "source": m, "role": "coroner", "night": 2, "observed_at": {"day": 2, "phase": "morning"}, "data": {"target": v, "chosen": 1, "align": "evil", "roles": []}}, nv_ev, {v: 1}, {}],
		["exec_off", {"id": "e3", "kind": "report", "source": m, "role": "coroner", "night": 2, "observed_at": {"day": 2, "phase": "morning"}, "data": {"target": v, "chosen": 1, "align": "good", "roles": [off_good]}}, nv_ev, {v: 1}, {}],
		["reg_yes_min", {"id": "r1", "kind": "report", "source": m, "role": "registrar", "night": 1, "observed_at": {"day": 1, "phase": "night"}, "data": {"roles": [on_good, on_good2, on_min], "target": v, "yes": true}}, [], {}, {}],
		["reg_yes_good", {"id": "r2", "kind": "report", "source": m, "role": "registrar", "night": 1, "observed_at": {"day": 1, "phase": "night"}, "data": {"roles": [on_good, on_good2, on_good3], "target": v, "yes": true}}, [], {}, {}],
		["reg_off", {"id": "r3", "kind": "report", "source": m, "role": "registrar", "night": 1, "observed_at": {"day": 1, "phase": "night"}, "data": {"roles": [off_good, on_good2, on_min], "target": v, "yes": true}}, [], {}, {}],
		["reg_no", {"id": "r4", "kind": "report", "source": m, "role": "registrar", "night": 1, "observed_at": {"day": 1, "phase": "night"}, "data": {"roles": [on_good, on_good2, on_min], "target": v, "yes": false}}, [], {}, {}],
		["martyr_exec", {"id": "m1", "kind": "report", "source": m, "role": "martyr", "night": 1, "observed_at": {"day": 1, "phase": "evening"}, "data": {"target": v, "evil": true}}, ex_ev, {v: 1}, {"1": [v]}],
		["martyr_noexec", {"id": "m2", "kind": "report", "source": m, "role": "martyr", "night": 1, "observed_at": {"day": 1, "phase": "evening"}, "data": {"target": v, "evil": true}}, [], {}, {}],
	]

	var total_mismatches: int = 0
	for item in cases:
		var lbl: String = item[0]
		var card: Dictionary = item[1]
		var vw: Dictionary = _build_view(77, 7, [card], item[2], item[3], item[4])
		var worlds: Array = Solver.universe(vw)
		var cs_tab: PackedByteArray = Solver.report_table(vw, card)
		var mism: int = 0
		for i in range(worlds.size()):
			var gd_ok: int = 1 if Solver._report_holds(vw, worlds[i], card, {}) else 0
			if int(cs_tab[i]) != gd_ok:
				mism += 1
		if mism > 0:
			print("    MISMATCH in %s: %d / %d" % [lbl, mism, worlds.size()])
		total_mismatches += mism
	_check(total_mismatches == 0, "C# SolverKernel and GDScript _report_holds agree 100%% across all 17 role-content cases (mismatches=%d)" % total_mismatches)


func _eval_ratio(view: Dictionary, card_ids: Array, target_id: String) -> float:
	var c: Dictionary = Solver.empty_case()
	c.cards = card_ids.duplicate()
	c.conclusion = {"type": "evil", "target": target_id, "at": "Original alignment"}
	var ev: Dictionary = CaseEval.evaluate(view, c)
	var prior_odds: float = ev.prior / maxf(1.0 - ev.prior, 1e-9)
	var post_odds: float = ev.posterior / maxf(1.0 - ev.posterior, 1e-9)
	return post_odds / maxf(prior_odds, 1e-9)


func _test_quill_probe_invariants() -> void:
	var sc = ScriptDef.default_script()
	var off_good: String = C.GOOD_ROLES.filter(func(r): return r not in sc.town)[0]
	var off_min: String = C.MINION_ROLES.filter(func(r): return r not in sc.minions)[0]
	var on_good: String = sc.town[0]
	var on_good2: String = sc.town[1]
	var on_min: String = sc.minions[0]

	var g = Game.new()
	g.detailed_logging = false
	g.new_case(1, 10, sc)
	var m: String = g.w.npcs[0].id
	var v: String = g.w.npcs[1].id
	var p2: String = g.w.npcs[2].id
	var p3: String = g.w.npcs[3].id
	var nv_ev: Array = [{"kind": "demon_death", "by": "", "subjects": [v], "at": {"day": 1, "phase": "night"}}]
	var ex_ev: Array = [{"kind": "execution", "by": "town", "subjects": [v], "at": {"day": 1, "phase": "evening"}}]

	# Impossible readings must strongly incriminate teller (ratio > 5):
	var ex_off: Dictionary = {"id": "ex_o", "fact_id": "ex_o", "kind": "report", "source": m, "role": "coroner", "night": 2, "observed_at": {"day": 2, "phase": "morning"}, "data": {"target": v, "chosen": 1, "align": "good", "roles": [off_good]}}
	var r_ex_off: float = _eval_ratio(_build_view(1, 10, [ex_off], nv_ev, {v: 1}), ["ex_o"], m)
	_check(r_ex_off > 5.0, "Coroner naming off-script role strongly incriminates teller (x%.2f)" % r_ex_off)

	var cl_off: Dictionary = {"id": "cl_o", "fact_id": "cl_o", "kind": "report", "source": m, "role": "clerk", "night": 0, "observed_at": {"day": 0, "phase": "night"}, "data": {"pair": [v, p2], "role": off_good}}
	var r_cl_off: float = _eval_ratio(_build_view(1, 10, [cl_off]), ["cl_o"], m)
	_check(r_cl_off > 5.0, "Clerk naming off-script role strongly incriminates teller (x%.2f)" % r_cl_off)

	var mt_nh: Dictionary = {"id": "mt_nh", "fact_id": "mt_nh", "kind": "report", "source": m, "role": "martyr", "night": 1, "observed_at": {"day": 1, "phase": "evening"}, "data": {"target": v, "evil": true}}
	var r_mt_nh: float = _eval_ratio(_build_view(1, 10, [mt_nh]), ["mt_nh"], m)
	_check(r_mt_nh > 5.0, "Martyr outcome reading on never-hanged target strongly incriminates teller (x%.2f)" % r_mt_nh)

	var gd_off: Dictionary = {"id": "gd_o", "fact_id": "gd_o", "kind": "report", "source": m, "role": "gravedigger", "night": 1, "observed_at": {"day": 1, "phase": "night"}, "data": {"executed": v, "role": off_good}}
	var r_gd_off: float = _eval_ratio(_build_view(1, 10, [gd_off], ex_ev, {v: 1}, {"1": [v]}), ["gd_o"], m)
	_check(r_gd_off > 5.0, "Gravedigger naming off-script role strongly incriminates teller (x%.2f)" % r_gd_off)

	var ar_off: Dictionary = {"id": "ar_o", "fact_id": "ar_o", "kind": "report", "source": m, "role": "archivist", "night": 0, "observed_at": {"day": 0, "phase": "night"}, "data": {"pair": [v, p2], "role": off_min}}
	var r_ar_off: float = _eval_ratio(_build_view(1, 10, [ar_off]), ["ar_o"], m)
	_check(r_ar_off > 5.0, "Archivist naming off-script minion strongly incriminates teller (x%.2f)" % r_ar_off)

	var rg_off: Dictionary = {"id": "rg_o", "fact_id": "rg_o", "kind": "report", "source": m, "role": "registrar", "night": 1, "observed_at": {"day": 1, "phase": "night"}, "data": {"roles": [off_good, on_good2, off_min], "target": v, "yes": true}}
	var r_rg_off: float = _eval_ratio(_build_view(1, 10, [rg_off]), ["rg_o"], m)
	_check(r_rg_off > 5.0, "Registrar 'yes' with off-script roles strongly incriminates teller (x%.2f)" % r_rg_off)

	# Merely likely readings stay near-neutral (and Registrar "no" x3 does not stack):
	var cl_on: Dictionary = {"id": "cl_on", "fact_id": "cl_on", "kind": "report", "source": m, "role": "clerk", "night": 0, "observed_at": {"day": 0, "phase": "night"}, "data": {"pair": [v, p2], "role": on_good}}
	var r_cl_on: float = _eval_ratio(_build_view(1, 10, [cl_on]), ["cl_on"], m)
	_check(r_cl_on > 0.8 and r_cl_on < 1.15, "Clerk on-script reading is near-neutral on teller (x%.3f)" % r_cl_on)

	var rg_n1: Dictionary = {"id": "rg_n1", "fact_id": "rg_n1", "kind": "report", "source": m, "role": "registrar", "night": 1, "observed_at": {"day": 1, "phase": "night"}, "data": {"roles": [on_good, on_good2, on_min], "target": v, "yes": false}}
	var rg_n2: Dictionary = {"id": "rg_n2", "fact_id": "rg_n2", "kind": "report", "source": m, "role": "registrar", "night": 2, "observed_at": {"day": 2, "phase": "night"}, "data": {"roles": [on_good, on_good2, on_min], "target": p2, "yes": false}}
	var rg_n3: Dictionary = {"id": "rg_n3", "fact_id": "rg_n3", "kind": "report", "source": m, "role": "registrar", "night": 3, "observed_at": {"day": 3, "phase": "night"}, "data": {"roles": [on_good, on_good2, on_min], "target": p3, "yes": false}}
	var r_n1: float = _eval_ratio(_build_view(1, 10, [rg_n1]), ["rg_n1"], m)
	var r_n3: float = _eval_ratio(_build_view(1, 10, [rg_n1, rg_n2, rg_n3]), ["rg_n1", "rg_n2", "rg_n3"], m)
	_check(r_n1 > 0.8 and absf(r_n3 - r_n1) < 0.02, "Registrar 'no' x1 and x3 stay near-neutral with zero stacking (x%.3f vs x%.3f)" % [r_n1, r_n3])


func _test_listener_weighted_q_parity() -> void:
	var sc = ScriptDef.default_script()
	var on_good: String = sc.town[0]
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(1, 10, sc)
	var m: String = g.w.npcs[0].id
	var v: String = g.w.npcs[1].id
	var nv_ev: Array = [{"kind": "demon_death", "by": "", "subjects": [v], "at": {"day": 1, "phase": "night"}}]
	var ex_ev: Array = [{"kind": "execution", "by": "town", "subjects": [v], "at": {"day": 1, "phase": "evening"}}]

	# exec_demon_nv: a Coroner calling the Demon's victim the Demon is false unless the victim was
	# Marked and registered as the Demon. The judge reads that at MARKED_CHECK_CHANCE (65%; Michael,
	# Dec 6), not the sim's 30%, so the honest-Marked explanation is larger and the teller is
	# incriminated less: x2.36 at 30%, x1.76 at the even chance (#783), x1.47 at 65%. The floor is
	# 1.3 so the check still says "incriminates, moderately".
	var probes: Array = [
		["exec_good_nv", {"id": "eg", "fact_id": "eg", "kind": "report", "source": m, "role": "coroner", "night": 2, "observed_at": {"day": 2, "phase": "morning"}, "data": {"target": v, "chosen": 1, "align": "good", "roles": [on_good]}}, nv_ev, {v: 1}, {}, 0.85, 1.15],
		["exec_evil_nv", {"id": "ed", "fact_id": "ed", "kind": "report", "source": m, "role": "coroner", "night": 2, "observed_at": {"day": 2, "phase": "morning"}, "data": {"target": v, "chosen": 1, "align": "evil", "roles": []}}, nv_ev, {v: 1}, {}, 1.3, 10.0],
		["gd_good_onscript", {"id": "gg", "fact_id": "gg", "kind": "report", "source": m, "role": "gravedigger", "night": 1, "observed_at": {"day": 1, "phase": "night"}, "data": {"executed": v, "role": on_good}}, ex_ev, {v: 1}, {"1": [v]}, 0.80, 1.15],
	]
	var max_diff: float = 0.0
	for p in probes:
		var lbl: String = p[0]
		var card: Dictionary = p[1]
		var vw: Dictionary = _build_view(1, 10, [card], p[2], p[3], p[4])
		var c: Dictionary = Solver.empty_case()
		c.cards = [card.id]
		c.conclusion = {"type": "evil", "target": m, "at": "Original alignment"}
		var cs_ev: Dictionary = CaseEval.evaluate(vw, c)
		var listener: Dictionary = CaseEval.neutral_listener(vw)
		var cards_sel: Array = Solver.selected(vw, c)
		var cc: Dictionary = CaseEval.compile(vw, cards_sel, c, [])
		var oc: Dictionary = CaseEval._own_counts(vw, cc, [], {})
		var tp: PackedFloat64Array = CaseEval._team_prior(vw, listener)
		var fb: PackedFloat64Array = CaseEval._class_fits(vw, cc, [], {})
		var fits: PackedFloat64Array = CaseEval._class_fits(vw, cc, cards_sel, {})
		var err_for = func(cd: Dictionary) -> float: return CaseEval.reading_error(vw, cd, listener, [])
		var gd_ev: Dictionary = CaseEval._evaluate_posterior_gd(vw, c, cards_sel, c.conclusion, listener, [], [], err_for, cc, oc, tp, fits, fb)
		max_diff = maxf(max_diff, absf(float(cs_ev.lr) - float(gd_ev.lr)))
		_check(float(cs_ev.lr) >= float(p[5]) and float(cs_ev.lr) <= float(p[6]),
			"listener-weighted q %s in expected range [%.2f, %.2f] (got x%.3f)" % [lbl, float(p[5]), float(p[6]), float(cs_ev.lr)])
	_check(max_diff < 1e-9, "C# and GDScript listener-weighted q posteriors match (max_diff=%s)" % str(max_diff))


func _test_broken_readings_on_script() -> void:
	var Mind = preload("res://sim/mind.gd")
	var sc = ScriptDef.default_script()
	var on_script: Array = sc.town + sc.minions + sc.demons
	var off_hits: Array[String] = []
	for sd in range(1, 21):
		var g = Game.new()
		g.detailed_logging = false
		g.new_case(sd, 10, sc)
		var w = g.w
		var goods: Array = w.living_good()
		var reader = goods[0]
		var target = goods[1]
		reader.secret_mod = "delusional"

		# 1. Gravedigger broken reading:
		w.day = 2
		w.executed_today = target.id
		var gd_e: Dictionary = C.role_def("gravedigger").generate_reading(w, reader, {}, Mind)
		var gd_r: String = str(gd_e.get("data", {}).get("role", ""))
		if gd_r != "" and gd_r not in on_script:
			off_hits.append("gravedigger sd=%d role=%s" % [sd, gd_r])

		# 2. Coroner broken reading:
		w.day = 2
		w.phase = C.MORNING
		target.alive = false
		target.death_cause = "demon"
		reader.role = "coroner"
		reader.coroner_target = target.id
		reader.coroner_day = 1
		reader.coroner_resolved = false
		reader.info_log.clear()
		C.role_def("coroner").run_morning_gift(w, reader)
		for e in reader.info_log:
			for ex_r in e.get("data", {}).get("roles", []):
				if ex_r not in on_script:
					off_hits.append("coroner sd=%d role=%s" % [sd, ex_r])

		# 3. Clerk broken reading:
		var cl_e: Dictionary = C.role_def("clerk").generate_reading(w, reader, {}, Mind)
		var cl_r: String = str(cl_e.get("data", {}).get("role", ""))
		if cl_r != "" and cl_r not in on_script:
			off_hits.append("clerk sd=%d role=%s" % [sd, cl_r])

		# 4. Archivist broken reading:
		var ar_e: Dictionary = C.role_def("archivist").generate_reading(w, reader, {}, Mind)
		var ar_r: String = str(ar_e.get("data", {}).get("role", ""))
		if ar_r != "" and ar_r not in on_script:
			off_hits.append("archivist sd=%d role=%s" % [sd, ar_r])

		# 5. Registrar broken slate:
		var rg_slate: Array = C.role_def("registrar").draw_slate(w, true)
		for r in rg_slate:
			if str(r) not in on_script:
				off_hits.append("registrar sd=%d role=%s" % [sd, str(r)])

		# 6. Monitor broken reading:
		w.day = 1
		var mon_e: Dictionary = C.role_def("monitor").generate_reading(w, reader, {}, Mind)
		var mon_r: String = str(mon_e.get("data", {}).get("role", ""))
		if mon_r != "" and mon_r not in on_script:
			off_hits.append("monitor sd=%d role=%s" % [sd, mon_r])

	_check(off_hits.is_empty(), "broken readings across all role-naming gifts never name off-script roles (hits=%d: %s)" % [off_hits.size(), str(off_hits.slice(0, 5))])
