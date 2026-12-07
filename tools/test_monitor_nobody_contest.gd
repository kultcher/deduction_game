## A Monitor's "no one walked by my house" is weighed by the Monitor's alignment in each world,
## as a sighting is (Michael, Dec 4; LiveActivity._sighting_contests). The frame: d, the Monitor,
## lives on the Square and says no one walked by on the first night; the listener knows a was
## out on the Square that night (its own knowledge, which an outsider doesn't have: the contest
## balances an invented report against an honest one from what anyone could know).
##   - Before: the judge read the Monitor as honest in every world, so the clash weighed on a
##     alone (or on the Monitor's small error), however likely d was to be the liar.
##   - Now: in worlds where d is evil the report may be invented, so the clash is explained by
##     d being evil; worlds where d is good are unchanged.
##   godot --headless --path . --script res://tools/test_monitor_nobody_contest.gd
extends SceneTree

const Activity = preload("res://workshop/live_activity.gd")
const History = preload("res://workshop/live_history.gd")
const Caches = preload("res://workshop/caches.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	Activity.teller_place = false
	var people: Array = []
	for id in ["a", "b", "c", "d", "e", "f", "g"]:
		people.append({"id": id, "name": id, "home": {"a": "hill", "d": "square"}.get(id, "market")})
	var view: Dictionary = {"people": people, "cards": [], "evil_count": 2, "alignment_epoch": "Original alignment", "live_activity": true,
		"timeline": History.from_events([]),
		"world_options": {"roles": true, "identities": true, "modifiers": []}}
	var ids: Array = people.map(func(p): return p.id)
	var mon: Dictionary = {"id": "m1", "fact_id": "m1", "kind": "report", "role": "monitor", "source": "d", "night": 1, "block": "square",
		"data": {"block": "square", "walked": false}, "observed_at": {"day": 1, "phase": "night"}}
	# The listener's own knowledge (known_self): an outsider, and so an honest Monitor's balance,
	# doesn't know a walked.
	var seen: Dictionary = {"id": "s1", "fact_id": "s1", "kind": "sighting", "source": "evidence", "subject": "a", "subjects": ["a"], "night": 1, "block": "square",
		"data": {}, "role": "", "hearing_weight": 1.0, "known_self": true, "observed_at": {"day": 1, "phase": "night"}}
	var cards: Array = [mon, seen]
	var ia: int = ids.find("a")
	var id_: int = ids.find("d")
	var ie: int = ids.find("e")
	var ib: int = ids.find("b")
	var w_d_demon: Dictionary = {"evil": (1 << id_) | (1 << ie), "demon": id_}
	var w_d_minion: Dictionary = {"evil": (1 << id_) | (1 << ie), "demon": ie}
	var w_a_demon: Dictionary = {"evil": (1 << ia) | (1 << ie), "demon": ia}
	var w_neither: Dictionary = {"evil": (1 << ib) | (1 << ie), "demon": ie}

	var S: Callable = func(world: Dictionary, on: bool) -> float:
		Activity.sighter_contests_enabled = on
		Caches.clear_all()
		Activity.cache.clear()
		var f: Array = Activity.factors(view, cards, {})
		var s: float = Activity.score(world, f[0]) if not f.is_empty() else -1.0
		Activity.sighter_contests_enabled = true
		return s

	Caches.clear_all()
	Activity.cache.clear()
	var f_on: Array = Activity.factors(view, cards, {})
	var contested: bool = not f_on.is_empty() and f_on[0].get("contests", []).any(func(ct): return int(ct.person) == ia and id_ in ct.sighters)
	check(contested, "the Monitor's 'no one walked' is contested for a, whom it would keep off the Square")
	var r_off: float = S.call(w_d_demon, false) / S.call(w_neither, false)
	var r_on: float = S.call(w_d_demon, true) / S.call(w_neither, true)
	var rm_off: float = S.call(w_d_minion, false) / S.call(w_neither, false)
	var rm_on: float = S.call(w_d_minion, true) / S.call(w_neither, true)
	check(r_on > 2.0 * r_off, "with the contest, the Monitor being the Demon explains the clash (%.4f of the all-good world, %.4f without)" % [r_on, r_off])
	check(rm_on > 2.0 * rm_off, "the same when the Monitor is a Minion (%.4f, %.4f without)" % [rm_on, rm_off])
	var ra_off: float = S.call(w_a_demon, false) / S.call(w_neither, false)
	var ra_on: float = S.call(w_a_demon, true) / S.call(w_neither, true)
	check(absf(ra_on - ra_off) <= 1e-9 * maxf(1.0, absf(ra_off)), "a world where the Monitor is good is unchanged (%.6f, %.6f)" % [ra_on, ra_off])
	_honest_credit()
	print("Monitor nobody contest: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## A8 (Michael, Dec 7): an honest Monitor's "no one walked by my house", with nothing against it,
## counts toward the Monitor being honest again, weighed by the chance no one did over the 0.4
## an evil or broken Monitor says it (#663's term for "someone walked", mirrored). Before, the
## contest priced the invented report at the honest rate and the report earned nearly nothing
## (LR about 0.98). The chance no one walked leaves the report itself out (Codex on #829): conditioned
## on itself it vouched for itself (LR about 0.43). Between the two, about 0.72.
func _honest_credit() -> void:
	var CaseEval = load("res://workshop/case_eval.gd")
	var Solver = load("res://workshop/solver.gd")
	var people: Array = []
	for id in ["a", "b", "c", "d", "e", "f", "g"]:
		people.append({"id": id, "name": id, "home": {"a": "hill", "d": "square"}.get(id, "market"), "alive": true})
	var mon: Dictionary = {"id": "m1", "fact_id": "m1", "kind": "report", "role": "monitor", "source": "d", "night": 1, "block": "square",
		"data": {"block": "square", "walked": false}, "observed_at": {"day": 1, "phase": "night"}}
	var view: Dictionary = {"people": people, "cards": [mon], "evil_count": 2, "alignment_epoch": "Original alignment", "live": true, "live_activity": true,
		"timeline": History.from_events([]), "world_options": {"roles": true, "identities": true, "modifiers": []}}
	var c: Dictionary = Solver.empty_case()
	c.cards = ["m1"]
	c.conclusion = {"type": "evil", "target": "d", "at": "Original alignment"}
	Caches.clear_all()
	Activity.cache.clear()
	var r: Dictionary = CaseEval.evaluate(view, c)
	check(float(r.lr) < 0.85, "an honest Monitor's uncontested 'no one walked' counts toward its honesty (its chance of evil %.3f from %.3f, LR %.3f)" % [float(r.people.d.posterior), float(r.people.d.prior), float(r.lr)])
	check(float(r.lr) > 0.6, "the report doesn't vouch for itself: the chance no one walked is reckoned without it (LR %.3f)" % float(r.lr))
