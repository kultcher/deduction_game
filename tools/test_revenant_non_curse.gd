## Tests for the Revenant non-curse execution penalty in RoleConstraints:
## an executed person who did not trigger a Revenant curse is heavily downweighted
## (REVENANT_NON_CURSE_WEIGHT, not 0.0) when forced to take the Revenant role.
##   godot --headless --path . --script res://tools/test_revenant_non_curse.gd
extends SceneTree

const RoleConstraints = preload("res://workshop/role_constraints.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const History = preload("res://workshop/live_history.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks: int = 0
var fails: int = 0


func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _base_view(people_ids: Array, events: Array, script_minions: Array = ["revenant", "poisoner"]) -> Dictionary:
	var people: Array = people_ids.map(func(id): return {"id": id, "name": id.capitalize()})
	return {
		"seed": 1,
		"day": 3,
		"people": people,
		"cards": [],
		"evil_count": 3,
		"alignment_epoch": "Original alignment",
		"history": [],
		"world_options": {"modifiers": [], "roles": true, "identities": true},
		"script_town": ["archivist", "gravedigger", "medium", "registrar", "seer", "clerk", "warden"],
		"script_minions": script_minions,
		"script_demons": ["demon"],
		"timeline": History.from_events(events),
	}


func _world(evil_mask: int, demon_idx: int) -> Dictionary:
	return {"evil": evil_mask, "demon": demon_idx, "marked": -1}


func _init() -> void:
	_test_archivist_non_curse_execution()
	_test_gravedigger_revenant_still_possible()
	_test_curse_fired_keeps_full_weight()
	_test_registrar_non_curse_execution()
	_test_off_script_revenant_no_penalty()
	print("Revenant non-curse: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _test_archivist_non_curse_execution() -> void:
	var ids: Array = ["a", "b", "c", "d", "e", "f", "g"]
	var exec_ev: Array = [{"kind": "execution", "subjects": ["a"], "at": {"day": 2, "phase": "evening"}, "by": "town"}]
	var view: Dictionary = _base_view(ids, exec_ev)
	# Archivist c reports: one of {a, b} is the Revenant.
	var card: Dictionary = {
		"id": "arch1", "kind": "report", "source": "c", "role": "archivist",
		"observed_at": {"day": 0, "phase": "night"},
		"data": {"pair": ["a", "b"], "role": "revenant"},
	}
	view.cards = [card]
	var w_a_minion: Dictionary = _world((1 << 0) | (1 << 4) | (1 << 5), 5)  # a, e minions; f demon
	var w_b_minion: Dictionary = _world((1 << 1) | (1 << 4) | (1 << 5), 5)  # b, e minions; f demon
	var w_both_minions: Dictionary = _world((1 << 0) | (1 << 1) | (1 << 5), 5)  # a, b minions; f demon
	var wa: float = RoleConstraints.fit_weight(view, w_a_minion, [card], {})
	var wb: float = RoleConstraints.fit_weight(view, w_b_minion, [card], {})
	var wab: float = RoleConstraints.fit_weight(view, w_both_minions, [card], {})
	_check(is_equal_approx(wa, Tuning.Workshop.REVENANT_NON_CURSE_WEIGHT),
		"world forced to assign Revenant to non-curse-executed a gets soft penalty (%.3f)" % wa)
	_check(is_equal_approx(wb, 1.0),
		"world assigning Revenant to living b keeps full weight 1.0 (%.3f)" % wb)
	_check(is_equal_approx(wab, 1.0),
		"world where both a and b are minions lets b take Revenant at full weight 1.0 (%.3f)" % wab)


func _test_gravedigger_revenant_still_possible() -> void:
	var ids: Array = ["a", "b", "c", "d", "e", "f", "g"]
	var exec_ev: Array = [{"kind": "execution", "subjects": ["a"], "at": {"day": 2, "phase": "evening"}, "by": "town"}]
	var view: Dictionary = _base_view(ids, exec_ev)
	# Gravedigger c reads hanged a as Revenant (e.g. Sexton bell suppressed curse).
	var card: Dictionary = {
		"id": "gd1", "kind": "report", "source": "c", "role": "gravedigger",
		"observed_at": {"day": 2, "phase": "night"},
		"data": {"executed": "a", "role": "revenant"},
	}
	view.cards = [card]
	var w_a_minion: Dictionary = _world((1 << 0) | (1 << 4) | (1 << 5), 5)
	var wa: float = RoleConstraints.fit_weight(view, w_a_minion, [card], {})
	_check(wa > 0.0 and is_equal_approx(wa, Tuning.Workshop.REVENANT_NON_CURSE_WEIGHT),
		"Gravedigger reading hanged a as Revenant stays possible with soft penalty (%.3f)" % wa)


func _test_curse_fired_keeps_full_weight() -> void:
	var ids: Array = ["a", "b", "c", "d", "e", "f", "g"]
	var events: Array = [
		{"kind": "execution", "subjects": ["a"], "at": {"day": 2, "phase": "evening"}, "by": "town"},
		{"kind": "curse", "subjects": ["a"], "at": {"day": 2, "phase": "evening"}, "by": "a"},
	]
	var view: Dictionary = _base_view(ids, events)
	view["chronology"] = {"curse": {"executed": "a", "yes_voters": ["b"], "alive": ["b", "c", "d", "e", "f", "g"], "from": 10, "until": 999}}
	var card: Dictionary = {
		"id": "arch1", "kind": "report", "source": "c", "role": "archivist",
		"observed_at": {"day": 0, "phase": "night"},
		"data": {"pair": ["a", "b"], "role": "revenant"},
	}
	view.cards = [card]
	var w_a_minion: Dictionary = _world((1 << 0) | (1 << 4) | (1 << 5), 5)
	var wa: float = RoleConstraints.fit_weight(view, w_a_minion, [card], {})
	_check(is_equal_approx(wa, 1.0),
		"when Revenant curse DID fire on a, a keeps full weight 1.0 (%.3f)" % wa)


func _test_registrar_non_curse_execution() -> void:
	var ids: Array = ["a", "b", "c", "d", "e", "f", "g"]
	var exec_ev: Array = [{"kind": "execution", "subjects": ["a"], "at": {"day": 2, "phase": "evening"}, "by": "town"}]
	var view: Dictionary = _base_view(ids, exec_ev)
	# Registrar c checks a against [revenant, seer, clerk] -> YES.
	# In a world where a is a Minion (evil), a can only match the YES as Revenant!
	var card: Dictionary = {
		"id": "reg1", "kind": "report", "source": "c", "role": "registrar",
		"observed_at": {"day": 1, "phase": "night"},
		"data": {"target": "a", "roles": ["revenant", "seer", "clerk"], "yes": true},
	}
	view.cards = [card]
	var w_a_minion: Dictionary = _world((1 << 0) | (1 << 4) | (1 << 5), 5)
	var w_a_good: Dictionary = _world((1 << 1) | (1 << 4) | (1 << 5), 5)
	var wa_evil: float = RoleConstraints.fit_weight(view, w_a_minion, [card], {})
	var wa_good: float = RoleConstraints.fit_weight(view, w_a_good, [card], {})
	_check(is_equal_approx(wa_evil, Tuning.Workshop.REVENANT_NON_CURSE_WEIGHT),
		"Registrar YES on non-curse-executed minion a (only matching Revenant) gets soft penalty (%.3f)" % wa_evil)
	_check(is_equal_approx(wa_good, 1.0),
		"Registrar YES on non-curse-executed good a (matching Seer/Clerk) keeps full weight 1.0 (%.3f)" % wa_good)


func _test_off_script_revenant_no_penalty() -> void:
	var ids: Array = ["a", "b", "c", "d", "e", "f", "g"]
	var exec_ev: Array = [{"kind": "execution", "subjects": ["a"], "at": {"day": 2, "phase": "evening"}, "by": "town"}]
	var view: Dictionary = _base_view(ids, exec_ev, ["poisoner", "scion"])
	var card: Dictionary = {
		"id": "arch1", "kind": "report", "source": "c", "role": "archivist",
		"observed_at": {"day": 0, "phase": "night"},
		"data": {"pair": ["a", "b"], "role": "revenant"},
	}
	view.cards = [card]
	var w_a_minion: Dictionary = _world((1 << 0) | (1 << 4) | (1 << 5), 5)
	var wa: float = RoleConstraints.fit_weight(view, w_a_minion, [card], {})
	_check(is_equal_approx(wa, 1.0),
		"when Revenant is not in script_minions, non-curse execution applies no penalty (%.3f)" % wa)
