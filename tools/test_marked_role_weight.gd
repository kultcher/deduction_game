## A gift that checks a Marked soul by name (Michael, Dec 6): the judge allows the good-but-Marked
## explanation at Tuning.Setup.MARKED_CHECK_CHANCE, "more often than not, but by no means a
## guarantee". The Gravedigger and Coroner naming the soul's role as evil (not the sim's own 30%
## for these gifts), and the Seer's "Demon". Exact weights from the role check, on a small
## hand-built town.
extends SceneTree

const Solver = preload("res://workshop/solver.gd")
const Roles = preload("res://workshop/role_constraints.gd")
const History = preload("res://workshop/live_history.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var people: Array = []
	for id in ["a", "b", "c", "d", "e", "f", "g"]:
		people.append({"id": id, "name": id.to_upper(), "home": "square"})
	# b is hanged on the first day; a (the reader) names b's role as the Poisoner.
	var view: Dictionary = {"people": people, "cards": [], "evil_count": 2, "alignment_epoch": "Original alignment",
		"timeline": History.from_events([{"kind": "execution", "subjects": ["b"], "at": {"day": 1}}]),
		"world_options": {"roles": true, "identities": true, "modifiers": ["marked"]}}
	var universe: Array = Solver.universe(view)
	var even: float = float(Tuning.Setup.MARKED_CHECK_CHANCE)
	for role in ["gravedigger", "coroner"]:
		var data: Dictionary = {"executed": "b", "role": "poisoner"} if role == "gravedigger" else {"target": "b", "chosen": 1, "align": "evil", "roles": []}
		var at: Dictionary = {"day": 1, "phase": "night"} if role == "gravedigger" else {"day": 2, "phase": "morning"}
		var card: Dictionary = {"id": "r", "fact_id": "r", "kind": "report", "source": "a", "role": role, "night": 1, "data": data, "subject": "", "subjects": ["b"], "observed_at": at}
		var w: PackedFloat64Array = Roles.fits_weights(view, universe, [card], {}, {}, false)
		var marked_good: Array = []
		var evil_fit: bool = false
		for i in range(universe.size()):
			var u: Dictionary = universe[i]
			var a_evil: bool = (int(u.evil) & 1) != 0
			var b_evil: bool = (int(u.evil) & 2) != 0
			if not a_evil and not b_evil and int(u.get("marked", -1)) == 1:
				marked_good.append(w[i])
			if not a_evil and b_evil and is_equal_approx(w[i], 1.0):
				evil_fit = true
		check(not marked_good.is_empty() and marked_good.all(func(x): return is_equal_approx(x, even)),
			"%s reading a good Marked soul as evil: weighed at the judge's Marked check chance (%s; %.2f)" % [role, marked_good, even])
		check(evil_fit, "%s reading someone evil as evil: fits in full" % role)
	# The Seer (Michael, Dec 6): a Marked soul checked by the Seer registers as the Demon at the
	# same chance (test_augur_rework checks the Augur's). Demon 0, Marked 1, the one Red Herring candidate 3; the pair is 1 and 2.
	var seer_p: float = float(Tuning.Setup.MARKED_CHECK_CHANCE)
	var w_yes: float = Roles._seer_rh_weight(1 << 3, 0, 1, [{"yes": true, "pair": 6, "ping": 2, "reason": ""}])
	var w_no: float = Roles._seer_rh_weight(1 << 3, 0, 1, [{"yes": false, "pair": 6, "ping": 0, "reason": ""}])
	check(is_equal_approx(w_yes, seer_p), "Seer \"Demon\" on a good Marked soul: weighed at the Seer's chance (%.3f; %.2f)" % [w_yes, seer_p])
	check(is_equal_approx(w_no, 1.0 - seer_p), "Seer \"not the Demon\" on a good Marked soul: weighed at 1 - the Seer's chance (%.3f)" % w_no)
	# The Martyr and Registrar (Michael, Dec 6): a good Marked soul's evil registration weighs at
	# the same chance, where before the judge took it at full weight.
	var view2: Dictionary = {"people": people, "cards": [], "day": 3, "evil_count": 2, "alignment_epoch": "Original alignment", "live_activity": true,
		"timeline": {"events": [], "deaths": {}, "executions": {"2": ["e"]}}, "world_options": {"roles": true, "identities": true, "modifiers": ["marked"]}}
	var w_marked_e: Dictionary = {"evil": 96, "demon": 5, "marked": 4, "modifier": "marked", "holders": 16}
	var martyr: Dictionary = {"id": "mo", "kind": "report", "source": "a", "role": "martyr", "night": 2, "data": {"target": "e", "evil": true}, "observed_at": {"day": 2, "phase": "night"}}
	var w_martyr: float = Roles.fit_weight(view2, w_marked_e, [martyr], {})
	check(is_equal_approx(w_martyr, seer_p), "Martyr's evil outcome on a good Marked soul: weighed at the Marked check chance (%.3f)" % w_martyr)
	var reg_yes: Dictionary = {"id": "ry", "kind": "report", "source": "a", "role": "registrar", "night": 1, "observed_at": {"day": 1, "phase": "night"},
		"data": {"roles": ["clerk", "warden", "poisoner"], "target": "c", "yes": true}}
	var reg_no: Dictionary = {"id": "rn", "kind": "report", "source": "a", "role": "registrar", "night": 2, "observed_at": {"day": 2, "phase": "night"},
		"data": {"roles": ["clerk", "warden", "poisoner"], "target": "c", "yes": false}}
	var view3: Dictionary = view2.duplicate(true)
	view3.timeline = {"events": [], "deaths": {}}
	var w_marked_c: Dictionary = {"evil": 96, "demon": 5, "marked": 2, "modifier": "marked", "holders": 4}
	var w_reg: float = Roles.fit_weight(view3, w_marked_c, [reg_yes, reg_no], {})
	check(is_equal_approx(w_reg, seer_p), "Registrar yes and no on one soul, a Minion on the slate: only Marked explains it, at the Marked check chance (%.3f)" % w_reg)
	# Two nights' "yes" on the same Marked soul are two registrations (Codex on #797).
	var reg_yes3: Dictionary = reg_yes.duplicate(true)
	reg_yes3.id = "ry3"
	reg_yes3.night = 3
	reg_yes3.observed_at = {"day": 3, "phase": "night"}
	var w_reg2: float = Roles.fit_weight(view3, w_marked_c, [reg_yes, reg_yes3, reg_no], {})
	check(is_equal_approx(w_reg2, seer_p * seer_p), "two nights' yes on that soul: the Marked check chance twice (%.4f)" % w_reg2)
	var w_reg_yes: float = Roles.fit_weight(view3, w_marked_c, [reg_yes], {})
	check(is_equal_approx(w_reg_yes, 1.0), "Registrar yes alone on a good Marked soul who may hold a slate role: fits in full (%.3f)" % w_reg_yes)
	print("Marked role weight: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
