## Regression & C#/GDScript parity tests for night-walking gifts conditioning their
## honest destination on their own report (follow-up to #696).
##   godot --headless --path . --script res://tools/test_walker_self_conviction.gd
extends SceneTree

const LiveActivity = preload("res://workshop/live_activity.gd")
const History = preload("res://workshop/live_history.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const C = preload("res://sim/content.gd")

var checks: int = 0
var fails: int = 0


func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _base_view(events: Array = []) -> Dictionary:
	return {
		"seed": 1,
		"day": 3,
		"people": [
			{"id": "a", "name": "Alice", "home": "square"},
			{"id": "b", "name": "Bob", "home": "market"},
			{"id": "c", "name": "Cara", "home": "docks"},
			{"id": "d", "name": "Dan", "home": "hill"},
			{"id": "e", "name": "Eve", "home": "square"},
			{"id": "f", "name": "Finn", "home": "market"},
			{"id": "g", "name": "Gail", "home": "docks"},
		],
		"cards": [],
		"evil_count": 2,
		"alignment_epoch": "Original alignment",
		"history": [],
		"world_options": {"modifiers": [], "roles": true, "identities": true},
		"live_activity": true,
		"script_town": ["warden", "nightwatch", "medium", "lamplighter", "confessor", "seer", "clerk"],
		"script_minions": ["poisoner"],
		"script_demons": ["demon"],
		"timeline": History.from_events(events),
	}


func _score_cs(view: Dictionary, cards: Array, world: Dictionary) -> float:
	var facs: Array = LiveActivity.factors(view, cards, {})
	var prod: float = 1.0
	for f in facs:
		prod *= LiveActivity.score(world, f)
	return prod


func _check_walker(label: String, view: Dictionary, cards: Array, person: Dictionary) -> void:
	view.cards = cards
	LiveActivity.cache.clear()
	var gd_good: float = LiveActivity._likelihood_gd(view, cards, person, "good")
	var gd_minion: float = LiveActivity._likelihood_gd(view, cards, person, "minion")
	var gd_demon: float = LiveActivity._likelihood_gd(view, cards, person, "demon")
	var cs_good: float = _score_cs(view, cards, {"evil": (1 << 5) | (1 << 6), "demon": 6, "marked": -1})
	var cs_minion: float = _score_cs(view, cards, {"evil": (1 << 0) | (1 << 6), "demon": 6, "marked": -1})
	var cs_demon: float = _score_cs(view, cards, {"evil": (1 << 0) | (1 << 6), "demon": 0, "marked": -1})
	var gd_m_ratio: float = gd_minion / maxf(gd_good, 1e-12)
	var cs_m_ratio: float = cs_minion / maxf(cs_good, 1e-12)
	var max_diff: float = absf(gd_m_ratio - cs_m_ratio)
	if label in ["warden", "medium (2 dead victims)", "lamplighter"]:
		var gd_d_ratio: float = gd_demon / maxf(gd_good, 1e-12)
		var cs_d_ratio: float = cs_demon / maxf(cs_good, 1e-12)
		max_diff = maxf(max_diff, absf(gd_d_ratio - cs_d_ratio))
	_check(max_diff < 1e-12, "%s: C#/GDScript ratio parity (max_diff=%.12f)" % [label, max_diff])
	_check(cs_m_ratio < 1.25, "%s: honest own report is near-neutral (minion/good=%.3fx)" % [label, cs_m_ratio])


func _init() -> void:
	# 1. Warden guard report on a living person's block (night 1).
	var v_w: Dictionary = _base_view()
	var c_w: Array = [{
		"id": "w1", "kind": "report", "role": "warden", "source": "a", "night": 1,
		"block": "market", "observed_at": {"day": 1, "phase": "night"},
		"data": {"target": "b", "block": "market"},
	}]
	_check_walker("warden", v_w, c_w, v_w.people[0])
	var q_w: float = CaseEval.chance_content(v_w, c_w[0])
	_check(is_equal_approx(q_w, 1.0), "warden: fixed chance_content is 1.0 (no free honesty credit, q=%.3f)" % q_w)
	var w_saved: Dictionary = {
		"id": "w_saved", "kind": "report", "role": "warden", "source": "a", "night": 1,
		"block": "market", "observed_at": {"day": 1, "phase": "night"},
		"data": {"target": "b", "block": "market", "saved": true},
	}
	var q_w_saved: float = CaseEval.chance_content(v_w, w_saved)
	_check(is_equal_approx(q_w_saved, 0.5), "warden save claim: keeps chance_content 0.5 (q=%.3f)" % q_w_saved)

	# 2. Night Watch report on a block (night 1, duty_only isolates teller's own movement factor).
	var v_nw: Dictionary = _base_view()
	var c_nw: Array = [{
		"id": "nw1", "kind": "report", "role": "nightwatch", "source": "a", "night": 1,
		"duty_only": true, "observed_at": {"day": 1, "phase": "night"},
		"data": {"block": "docks", "seen": []},
	}]
	_check_walker("nightwatch", v_nw, c_nw, v_nw.people[0])
	var nw_rep: Dictionary = {
		"id": "nw_q", "kind": "report", "role": "nightwatch", "source": "a", "night": 1,
		"observed_at": {"day": 1, "phase": "night"},
		"data": {"block": "docks", "seen": ["b"]},
	}
	var q_nw: float = CaseEval.chance_content(v_nw, nw_rep)
	_check(is_equal_approx(q_nw, 1.0), "nightwatch: fixed chance_content is 1.0 (no free honesty credit, q=%.3f)" % q_nw)

	# 3. Medium report when 2 Demon victims died on different blocks (market & hill).
	var med_events: Array = [
		{"kind": "demon_death", "subjects": ["b"], "at": {"day": 1, "phase": "night"}, "by": "demon"},
		{"kind": "demon_death", "subjects": ["d"], "at": {"day": 2, "phase": "night"}, "by": "demon"},
	]
	var v_m: Dictionary = _base_view(med_events)
	var c_m: Array = [{
		"id": "m1", "kind": "report", "role": "medium", "source": "a", "night": 3,
		"block": "hill", "observed_at": {"day": 3, "phase": "night"},
		"data": {"target": "d", "block": "hill"},
	}]
	_check_walker("medium (2 dead victims)", v_m, c_m, v_m.people[0])

	# 3b. Medium claiming a block with NO dead Demon victim (docks) must still fail for good!
	var c_m_bad: Array = [{
		"id": "m2", "kind": "report", "role": "medium", "source": "a", "night": 3,
		"block": "docks", "observed_at": {"day": 3, "phase": "night"},
		"data": {"target": "c", "block": "docks"},
	}]
	v_m.cards = c_m_bad
	LiveActivity.cache.clear()
	var gd_bad_g: float = LiveActivity._likelihood_gd(v_m, c_m_bad, v_m.people[0], "good")
	var gd_bad_m: float = LiveActivity._likelihood_gd(v_m, c_m_bad, v_m.people[0], "minion")
	var cs_bad_g: float = _score_cs(v_m, c_m_bad, {"evil": (1 << 5) | (1 << 6), "demon": 6, "marked": -1})
	var cs_bad_m: float = _score_cs(v_m, c_m_bad, {"evil": (1 << 0) | (1 << 6), "demon": 6, "marked": -1})
	var bad_gd_r: float = gd_bad_m / maxf(gd_bad_g, 1e-12)
	var bad_cs_r: float = cs_bad_m / maxf(cs_bad_g, 1e-12)
	_check(absf(bad_gd_r - bad_cs_r) < 1e-9 and bad_cs_r > 50.0, "medium: claiming a block with no dead Demon victim strongly convicts (gd=%.1fx cs=%.1fx)" % [bad_gd_r, bad_cs_r])

	# 4. Confessor meeting report (night 1, forgot reading isolates teller's own movement factor).
	var v_cf: Dictionary = _base_view()
	var c_cf: Array = [{
		"id": "cf1", "kind": "report", "role": "confessor", "source": "a", "night": 1,
		"observed_at": {"day": 1, "phase": "night"},
		"data": {"loc": "chapel", "target": "", "good": false},
	}]
	_check_walker("confessor", v_cf, c_cf, v_cf.people[0])

	# 5. Lamplighter duty report (night 1).
	var v_ll: Dictionary = _base_view()
	var c_ll: Array = [{
		"id": "ll1", "kind": "report", "role": "lamplighter", "source": "a", "night": 1,
		"duty_only": true, "observed_at": {"day": 1, "phase": "night"},
		"data": {"count": 1},
	}]
	_check_walker("lamplighter", v_ll, c_ll, v_ll.people[0])

	print("Walker self-conviction: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
