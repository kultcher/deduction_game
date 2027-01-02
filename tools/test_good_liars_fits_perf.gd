## Exact bit-for-bit parity tests for CaseEval._good_liar_fits optimizations (items 3, 4, (a)):
##   - item 3: C# MergeGoodLiarFits (same multiply-then-divide order, never mutates input fits)
##   - item 4: reuse fits_before for fits under cache_enabled + live + no role card + empty broken_parts
##   - item (a): skip classes where the claimant is evil, cached separately under |NG:<bit>
##
## Compares CaseEval.good_liar_opt_enabled = true vs false with exact == float equality across
## both cache_enabled = true and cache_enabled = false for every case Lantern listed on #1800:
##   1. Listener who really holds the claimed gift (real Martyr hearing rival Martyr)
##   2. Report pair where fits[c] > 0.0 rises under _good_liar_fits
##   3. Burden pair (modest claim beside a burden claim)
##   4. Two suspects with different odds (4.0 Martyr and 10.0 Clerk) in one call
##   5. Doubted reading of the claimed gift (non-empty broken_parts)
##   6. Surveyor's count with a Marked person possible
##   7. Coroner's list naming the claimed gift
##   8. Reading heard second-hand (relay_source and passed_by) and Revenant's curse active
##   9. Immutability: input fits PackedFloat64Array is never mutated
##  10. Real deal played to Day 2 with good_lies = true, SafetyLie.with_readings = true,
##      Connections.cache_verify = true (wrong == 0), and exact belief parity opt vs slow
##
## Cases 1 to 8 hand the judge claims and readings built by hand, put on people from a real deal without regard to their true gifts. No townsperson
## makes them, so FixtureSeeds.inject_claim doesn't apply (Codex on #1817). Each needs an exact pairing that a real deal would seldom give, and the
## test compares two ways of doing the same sum, not what the town should believe. Case 10 plays a real game, with nothing injected.
##
##   godot --headless --path . --script res://tools/test_good_liars_fits_perf.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Connections = preload("res://workshop/connections.gd")
const Caches = preload("res://workshop/caches.gd")
const Solver = preload("res://workshop/solver.gd")
const GoodLiars = preload("res://workshop/good_liars.gd")
const SafetyLie = preload("res://sim/safety_lie.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const C = preload("res://sim/content.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + label)
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_run()
	CaseEval.good_liar_opt_enabled = true
	CaseEval.cache_enabled = true
	SafetyLie.with_readings = false
	Connections.cache_verify = false
	print("Good liar fits perf parity: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _event(kind: String, who: String, day: int, role: String) -> Dictionary:
	return {"kind": kind, "by": who, "subjects": [who], "at": {"day": day, "phase": "evening"}, "data": {"role": role}}


func _claim(id: String, who: String, role: String, day: int = 2) -> Dictionary:
	return {
		"id": id, "fact_id": id, "kind": "claim", "source": who, "subject": who,
		"subjects": [who], "role": role, "data": {}, "night": -1,
		"observed_at": {"day": day, "phase": "evening"}, "text": "claims",
	}


func _report(id: String, who: String, role: String, data: Dictionary, night: int = 1, extra: Dictionary = {}) -> Dictionary:
	var c: Dictionary = {
		"id": id, "fact_id": id, "kind": "report", "source": who, "subject": who,
		"subjects": [who], "role": role, "data": data, "night": night,
		"observed_at": {"day": maxi(night, 1), "phase": "night" if night >= 0 else "morning"},
		"hearing_weight": 1.0, "base_hearing_weight": 1.0, "text": "report",
	}
	for k in extra:
		c[k] = extra[k]
	return c


func _exact_array(a: PackedFloat64Array, b: PackedFloat64Array) -> bool:
	if a.size() != b.size():
		return false
	for i in range(a.size()):
		if a[i] != b[i]:
			return false
	return true


func _max_diff_array(a: PackedFloat64Array, b: PackedFloat64Array) -> float:
	var md: float = 0.0
	for i in range(mini(a.size(), b.size())):
		md = maxf(md, absf(a[i] - b[i]))
	return md


func _max_diff_dict(a: Dictionary, b: Dictionary) -> float:
	if a.size() != b.size():
		return INF
	var md: float = 0.0
	for k in a:
		if not b.has(k):
			return INF
		md = maxf(md, absf(float(a[k]) - float(b[k])))
	return md


func _base_view(raw_view: Dictionary, cards: Array, events: Array = [], extra: Dictionary = {}) -> Dictionary:
	var v: Dictionary = raw_view.duplicate(true)
	v["good_lies"] = true
	v["day"] = maxi(int(v.get("day", 2)), 2)
	v.timeline.events = v.timeline.events.filter(func(e): return str(e.kind) != "public_claim") + events
	v.cards = v.cards.filter(func(c): return not str(c.kind) in ["claim", "report", "sighting", "alibi", "secret_claim"]) + cards
	for k in extra:
		v[k] = extra[k]
	return v


## Compares opt=true vs opt=false on both CaseEval._good_liar_fits and CaseEval.evaluate,
## under both cache_enabled=true and cache_enabled=false. Returns the opt _good_liar_fits output
## and metadata for assertions (e.g. rose_pos count, broken_parts count).
func _check_parity(label: String, v: Dictionary, cards: Array, listener: Dictionary, target: String, check_immut: bool = false) -> Dictionary:
	var case_data: Dictionary = {"cards": cards.map(func(c): return str(c.id)), "conclusion": {"type": "evil", "target": target}}
	var meta: Dictionary = {"rose_pos": 0, "rose_any": 0, "broken": 0, "susp": 0}
	for use_cache in [true, false]:
		var mode: String = "cache=%s" % ("on" if use_cache else "off")
		CaseEval.cache_enabled = use_cache
		var knowledge: Dictionary = listener.get("knowledge", {})
		# Slow reference
		Caches.clear_all()
		CaseEval.good_liar_opt_enabled = false
		var cc_s: Dictionary = CaseEval.compile(v, cards, case_data, [])
		var fits_s_in: PackedFloat64Array = CaseEval._class_fits(v, cc_s, cards, knowledge)
		var parts_s: Array = []
		fits_s_in = CaseEval._doubted_role_fits(v, cc_s, cards, knowledge, fits_s_in, listener, parts_s)
		var out_s: PackedFloat64Array = CaseEval._good_liar_fits(v, cc_s, cards, knowledge, fits_s_in)
		var eval_s: Dictionary = CaseEval.evaluate(v, case_data, listener)

		# Fast path
		Caches.clear_all()
		CaseEval.good_liar_opt_enabled = true
		var cc_o: Dictionary = CaseEval.compile(v, cards, case_data, [])
		var fits_o_in: PackedFloat64Array = CaseEval._class_fits(v, cc_o, cards, knowledge)
		var parts_o: Array = []
		fits_o_in = CaseEval._doubted_role_fits(v, cc_o, cards, knowledge, fits_o_in, listener, parts_o)
		var snapshot: PackedFloat64Array = fits_o_in.duplicate()
		var out_o: PackedFloat64Array = CaseEval._good_liar_fits(v, cc_o, cards, knowledge, fits_o_in)
		var eval_o: Dictionary = CaseEval.evaluate(v, case_data, listener)

		# Also verify warm-cache second call matches bit-for-bit.
		var out_o_warm: PackedFloat64Array = CaseEval._good_liar_fits(v, cc_o, cards, knowledge, fits_o_in) if use_cache else out_o
		var eval_o_warm: Dictionary = CaseEval.evaluate(v, case_data, listener) if use_cache else eval_o

		var arr_ok: bool = _exact_array(out_s, out_o) and _exact_array(out_s, out_o_warm)
		check(arr_ok, "%s (%s): _good_liar_fits bit-exact (max_diff=%s)" % [label, mode, str(_max_diff_array(out_s, out_o))])
		var people_s: Dictionary = {}
		var people_o: Dictionary = {}
		var people_w: Dictionary = {}
		for pid in eval_s.people:
			people_s[pid] = float(eval_s.people[pid].posterior)
			people_o[pid] = float(eval_o.people[pid].posterior)
			people_w[pid] = float(eval_o_warm.people[pid].posterior)
		var eval_ok: bool = float(eval_s.posterior) == float(eval_o.posterior) and float(eval_s.posterior) == float(eval_o_warm.posterior) and _max_diff_dict(people_s, people_o) == 0.0 and _max_diff_dict(people_s, people_w) == 0.0
		check(eval_ok, "%s (%s): evaluate bit-exact (post_diff=%s, people_diff=%s)" % [label, mode, str(absf(float(eval_s.posterior) - float(eval_o.posterior))), str(_max_diff_dict(people_s, people_o))])
		if check_immut and use_cache:
			check(_exact_array(fits_o_in, snapshot), "%s: input fits PackedFloat64Array was not mutated" % label)
		if use_cache:
			meta.broken = parts_o.size()
			meta.susp = GoodLiars.suspects(v, cards, str(knowledge.get("self", ""))).size()
			var rp: int = 0
			var ra: int = 0
			for c in range(out_s.size()):
				if out_s[c] > fits_s_in[c]:
					ra += 1
					if fits_s_in[c] > 0.0:
						rp += 1
			meta.rose_pos = rp
			meta.rose_any = ra
	CaseEval.cache_enabled = true
	CaseEval.good_liar_opt_enabled = true
	return meta


func _run() -> void:
	# Setup only: real 7-person deal with Martyr, Clerk, Surveyor, Coroner, Revenant, and Marked possible.
	var script_fn := func():
		var s = ScriptDef.default_script()
		s.forced = ["martyr", "clerk", "surveyor"]
		if not ("coroner" in s.town):
			s.town.append("coroner")
		if not ("revenant" in s.minions):
			s.minions.append("revenant")
		s.secrets_in_play = 1
		return s
	# At the first meeting, as the cases bring their own claims: the town's are left out (_base_view).
	var f: Dictionary = Seeds.search(1, func(g):
		var m = g.w.living_with_role("martyr")
		if m == null or m.is_evil() or not g._workshop_plans.get(m.id + ":good", {}).has("prepared"):
			return {}
		var others: Array = g.w.living_good().filter(func(n): return n != m)
		var dead_pool: Array = g.w.npcs.filter(func(n): return n != m)
		if others.size() < 3 or dead_pool.size() < 4:
			return {}
		return {"m": m, "x": others[0], "y": others[1], "z": others[2]}, 7, Seeds.SEEDS_FROM, 60, script_fn)
	check(not f.is_empty(), "setup: real deal with good Martyr and prepared view")
	if f.is_empty():
		return

	var raw_view: Dictionary = f.g._workshop_plans[f.m.id + ":good"].prepared.view
	var listener: Dictionary = f.g._workshop_plans[f.m.id + ":good"].prepared.listener.duplicate(true)
	var x: String = f.x.id
	var y: String = f.y.id
	var z: String = f.z.id
	var me: String = f.m.id

	# Case 1 + 9: Real Martyr hearing a rival Martyr claim (plus immutability check).
	SafetyLie.with_readings = true
	var c1: Array = [_claim("cl_x_m", x, "martyr")]
	var v1: Dictionary = _base_view(raw_view, c1, [_event("public_claim", x, 2, "martyr")])
	var m1: Dictionary = _check_parity("1_real_martyr_rival", v1, c1, listener, x, true)
	check(m1.susp >= 1, "1_real_martyr_rival: has suspect (got %d)" % m1.susp)

	# Case 2: Report pair where classes rise under _good_liar_fits (Clerk's real {pair, role} shape).
	# Both x and y claim Clerk and tell readings contradicting the real Martyr (`listener`), so
	# dropping either claimant's claim+report together raises classes in _good_liar_fits.
	var l_neutral: Dictionary = listener.duplicate(true)
	l_neutral.knowledge = listener.knowledge.duplicate(true)
	l_neutral.knowledge["own_role"] = ""
	var c2: Array = [
		_claim("cl_x_c", x, "clerk"),
		_report("rep_x_c", x, "clerk", {"pair": [y, z], "role": "martyr"}, 1, {"hearing_weight": 1.0, "base_hearing_weight": 1.0}),
		_claim("cl_y_c", y, "clerk"),
		_report("rep_y_c", y, "clerk", {"pair": [x, z], "role": "martyr"}, 1, {"hearing_weight": 1.0, "base_hearing_weight": 1.0}),
	]
	var v2: Dictionary = _base_view(raw_view, c2, [_event("public_claim", x, 2, "clerk"), _event("public_claim", y, 2, "clerk")])
	var m2: Dictionary = _check_parity("2_report_pair", v2, c2, listener, x)
	check(m2.susp == 2 and m2.rose_any > 0, "2_report_pair: has 2 clerk suspects and raised classes (susp=%d, rose_any=%d, rose_pos=%d)" % [m2.susp, m2.rose_any, m2.rose_pos])

	# Case 3: Burden pair (modest claim beside a real secret_claim card matching RoleConstraints.burden_code).
	var c3: Array = [
		_claim("cl_x_m3", x, "martyr"),
		{
			"id": "b_x", "fact_id": "b_x", "kind": "secret_claim", "source": x, "subject": x,
			"subjects": [x], "role": "", "data": {"secret_kind": "marked", "public": true}, "night": -1,
			"observed_at": {"day": 1, "phase": "evening"}, "text": "marked",
		},
		_claim("cl_y_m3", y, "martyr"),
	]
	var v3: Dictionary = _base_view(raw_view, c3, [_event("public_claim", x, 2, "martyr"), _event("public_claim", y, 2, "martyr")])
	v3["world_options"] = v3.get("world_options", {}).duplicate(true)
	v3["world_options"]["modifiers"] = ["marked"]
	_check_parity("3_burden_pair", v3, c3, l_neutral, x)

	# Case 4: Two suspects with different odds (4.0 Martyr and 10.0 Clerk) in one call.
	check(GoodLiars.odds_of("martyr") != GoodLiars.odds_of("clerk"), "4_two_odds: martyr and clerk use different odds (%.1f vs %.1f)" % [GoodLiars.odds_of("martyr"), GoodLiars.odds_of("clerk")])
	var c4: Array = [
		_claim("cl_x_m4", x, "martyr"),
		_claim("cl_y_c4", y, "clerk"),
		_report("rep_y_c4", y, "clerk", {"pair": [x, z], "role": "seer"}, 1),
		_claim("cl_z_c4", z, "clerk"),
	]
	var v4: Dictionary = _base_view(raw_view, c4, [
		_event("public_claim", x, 2, "martyr"),
		_event("public_claim", y, 2, "clerk"),
		_event("public_claim", z, 2, "clerk"),
	])
	var m4: Dictionary = _check_parity("4_two_odds_mixed", v4, c4, listener, x)
	check(m4.susp >= 3, "4_two_odds_mixed: has 3 suspects (got %d)" % m4.susp)

	# Case 5: Doubted reading of the claimed gift (non-empty broken_parts).
	var l_doubt: Dictionary = l_neutral.duplicate(true)
	l_doubt["reading_doubt"] = {"rep_x_d": 0.35}
	var c5: Array = [
		_claim("cl_x_d", x, "clerk"),
		_report("rep_x_d", x, "clerk", {"pair": [y, z], "role": "seer"}, 1),
	]
	var v5: Dictionary = _base_view(raw_view, c5, [_event("public_claim", x, 2, "clerk")])
	var m5: Dictionary = _check_parity("5_doubted_reading", v5, c5, l_doubt, x)
	check(m5.broken > 0, "5_doubted_reading: produced non-empty broken_parts (got %d)" % m5.broken)

	# Case 6: Surveyor's count with a Marked person possible.
	var c6: Array = [
		_claim("cl_x_s", x, "surveyor"),
		_report("rep_x_s", x, "surveyor", {"count": 1}, 1),
		_claim("cl_y_s", y, "surveyor"),
	]
	var v6: Dictionary = _base_view(raw_view, c6, [_event("public_claim", x, 2, "surveyor"), _event("public_claim", y, 2, "surveyor")])
	v6["world_options"] = v6.get("world_options", {}).duplicate(true)
	v6["world_options"]["modifiers"] = ["marked"]
	_check_parity("6_surveyor_marked", v6, c6, l_neutral, x)

	# Case 7: Coroner's list naming the claimed gift (setup-only: dead target is z).
	var c7: Array = [
		_claim("cl_x_m7", x, "martyr"),
		_report("cor_y", y, "coroner", {"target": z, "chosen": 1, "align": "good", "roles": ["martyr", "clerk"]}, -1),
		_claim("cl_y_cor", y, "coroner"),
	]
	var v7: Dictionary = _base_view(raw_view, c7, [_event("public_claim", x, 2, "martyr"), _event("public_claim", y, 2, "coroner")])
	v7.timeline["deaths"] = v7.timeline.get("deaths", {}).duplicate(true)
	v7.timeline.deaths[z] = {"day": 1, "phase": "night", "cause": "demon"}
	v7.timeline["death_ticks"] = v7.timeline.get("death_ticks", {}).duplicate(true)
	v7.timeline.death_ticks[z] = 1 * 4 + 3
	_check_parity("7_coroner_list", v7, c7, listener, x)

	# Case 8a: Reading heard second-hand (relay_source AND passed_by).
	var c8a: Array = [
		_claim("cl_x_r", x, "clerk"),
		_report("rep_x_rel", x, "clerk", {"pair": [y, z], "role": "seer"}, 1, {"relay_source": z, "relay_observed_at": {"day": 2, "phase": "morning"}}),
		_report("rep_x_pass", x, "clerk", {"pair": [y, z], "role": "martyr"}, 1, {"passed_by": {y: {"day": 2, "phase": "morning"}}}),
	]
	var v8a: Dictionary = _base_view(raw_view, c8a, [_event("public_claim", x, 2, "clerk")])
	_check_parity("8a_second_hand_reading", v8a, c8a, listener, x)

	# Case 8b: Revenant's curse active (chronology.curse set on the view).
	var all_alive: Array = raw_view.people.filter(func(p): return str(p.id) != z).map(func(p): return str(p.id))
	var curse_chron: Dictionary = {
		"epochs": {"before curse": 0, "during curse": 2 * 4 + 2},
		"curse": {"executed": z, "yes_voters": [x, y, me], "alive": all_alive, "from": 2 * 4 + 2, "until": 9999},
	}
	var c8b: Array = [
		_claim("cl_x_rv", x, "martyr"),
		_claim("cl_y_rv", y, "clerk"),
		_report("rep_y_rv", y, "clerk", {"pair": [x, me], "role": "seer"}, 1),
	]
	var v8b: Dictionary = _base_view(raw_view, c8b, [_event("public_claim", x, 2, "martyr"), _event("public_claim", y, 2, "clerk")], {"chronology": curse_chron, "alignment_epoch": "during curse"})
	v8b.timeline["executions"] = {"2": [z]}
	v8b.timeline["deaths"] = {z: {"day": 2, "phase": "evening", "cause": "executed"}}
	v8b.timeline["death_ticks"] = {z: 2 * 4 + 2}
	_check_parity("8b_revenant_curse", v8b, c8b, listener, x)

	# Case 10: Real 7-NPC deal played to Day 2 with good_lies=true, SafetyLie.with_readings=true,
	# Connections.cache_verify=true (wrong == 0), and exact belief parity opt=true vs opt=false.
	var f10: Dictionary = Seeds.search_deal(func(g):
		var m = g.w.living_with_role("martyr")
		var ck = g.w.living_with_role("clerk")
		if (m != null and not m.is_evil()) or (ck != null and not ck.is_evil()):
			return {"ok": true}
		return {}, 7, Seeds.SEEDS_FROM, 20, script_fn)
	check(not f10.is_empty(), "10_real_deal: found 7-NPC deal with good Martyr or Clerk")
	if not f10.is_empty():
		var seed_v: int = int(f10.seed)
		var post_by_mode: Dictionary = {}
		for opt_on in [false, true]:
			Caches.clear_all()
			CaseEval.good_liar_opt_enabled = opt_on
			CaseEval.cache_enabled = true
			Connections.cache_verify = opt_on
			Connections.cache_stats = {"hits": 0, "misses": 0, "wrong": 0}
			SafetyLie.with_readings = true
			var GameCls = load("res://game/game.gd")
			var g = GameCls.new()
			g.detailed_logging = false
			g.good_lies = true
			g.new_case(seed_v, 7, script_fn.call())
			var guard: int = 0
			while g.state != "over" and guard < 600 and not (g.state == "meeting" and g.w.day >= 2):
				guard += 1
				match g.state:
					"approach": g.command("decline")
					"day": g.command("wait")
					"meeting": g.command("done" if g.town_quiet else "wait")
					"talk": g.command("bye")
					"nomination": g.command("vote no" if g.w.meeting.pending.get("proceeded", false) else "hear")
					"night": g.command("sleep")
					_: break
			var snap: Dictionary = {}
			for n in g.w.living_good():
				for pid in n.suspicion:
					snap[n.id + "->" + pid] = float(n.suspicion[pid])
			post_by_mode[opt_on] = snap
			if opt_on:
				check(int(Connections.cache_stats.wrong) == 0, "10_real_deal: Connections.cache_stats.wrong == 0 (got %d, hits=%d, misses=%d)" % [int(Connections.cache_stats.wrong), int(Connections.cache_stats.hits), int(Connections.cache_stats.misses)])
		var md10: float = _max_diff_dict(post_by_mode[false], post_by_mode[true])
		check(md10 == 0.0 and not post_by_mode[true].is_empty(), "10_real_deal: bit-exact beliefs across Day 2 meeting (entries=%d, max_diff=%s)" % [post_by_mode[true].size(), str(md10)])
