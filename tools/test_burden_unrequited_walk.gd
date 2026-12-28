## The Unrequited walk in the judge (burdens prototype; Michael, Nov 21 & Nov 28). In a
## world where a good person holds Unrequited, the movement model scores them on their own
## column: they visit the beloved's block every night (UNREQUITED_VISIT_CHANCE = 1.0;
## sim/burdens.gd unrequited_visit), including same-block visits (which still count as out),
## so a night walk there is explained and a walk elsewhere isn't. The beloved is anyone else,
## or the one their own claim names.
##   godot --headless --path . --script res://tools/test_burden_unrequited_walk.gd
extends SceneTree

const Solver = preload("res://workshop/solver.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Activity = preload("res://workshop/live_activity.gd")
const Caches = preload("res://workshop/caches.gd")
const RC = preload("res://workshop/role_constraints.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

## A hand-built town: "a" lives on the Hill, "b" (the beloved in the claim) on the Docks.
func _view(cards: Array, unrequited: bool) -> Dictionary:
	var people: Array = []
	var homes: Dictionary = {"a": "hill", "b": "docks", "c": "market", "d": "square", "e": "market", "f": "square", "g": "docks"}
	for id in ["a", "b", "c", "d", "e", "f", "g"]:
		people.append({"id": id, "name": id, "home": homes[id], "alive": true})
	var mods: Array = ["delusional", "marked", "ill_omened"] + (["unrequited"] if unrequited else [])
	return {"people": people, "cards": cards, "evil_count": 2, "day": 4, "alignment_epoch": "Original alignment", "live_activity": true,
		"world_options": {"roles": true, "identities": true, "modifiers": mods}}

func _out(id: String, night: int, block: String) -> Dictionary:
	return {"id": id, "fact_id": id, "kind": "sighting", "source": "player", "subject": "a", "subjects": ["a"], "night": night, "block": block,
		"data": {}, "role": "", "hearing_weight": 1.0, "observed_at": {"day": night, "phase": "night"}}

func _vigil(id: String, night: int, block: String) -> Dictionary:
	return {"id": id, "fact_id": id, "kind": "coverage", "source": "player", "night": night, "block": block, "excluded": [],
		"observed_at": {"day": night, "phase": "night"}}

func _claim(beloved: String) -> Dictionary:
	var data: Dictionary = {"secret_kind": "unrequited"}
	if beloved != "":
		data["beloved"] = beloved
	return {"id": "uc", "fact_id": "uc", "kind": "secret_claim", "source": "a", "subject": "a", "observed_at": {"day": 3, "phase": "morning"},
		"night": -1, "applies": {"from": 0, "through": 3}, "data": data, "text": "a claims Unrequited"}

func _p(cards: Array, unrequited: bool) -> float:
	Caches.clear_all()
	var view: Dictionary = _view(cards, unrequited)
	var c = Solver.empty_case()
	c.conclusion = {"type": "evil", "target": "a", "at": view.alignment_epoch}
	c.cards = cards.map(func(x): return x.id)
	return float(CaseEval.evaluate(view, c, CaseEval.neutral_listener(view)).get("posterior", -1.0))

func _odds(p: float) -> float:
	return p / maxf(1.0 - p, 1e-9)

func _init() -> void:
	var was_bind: bool = RC.burden_claims_bind
	RC.burden_claims_bind = true
	var twice: Array = [_out("o1", 1, "docks"), _out("o2", 2, "docks")]
	# 1. Seen out on the beloved's block twice: with Unrequited dealt, the walks may be visits.
	var prior_u: float = _p([], true)
	var prior_n: float = _p([], false)
	var with_u: float = _p(twice, true)
	var without_u: float = _p(twice, false)
	var shift_u: float = _odds(with_u) / _odds(prior_u)
	var shift_n: float = _odds(without_u) / _odds(prior_n)
	print("Seen out on the Docks on nights 1 and 2: %.3f -> %.3f evil with Unrequited dealt; %.3f -> %.3f without (odds x%.2f against x%.2f)" % [prior_u, with_u, prior_n, without_u, shift_u, shift_n])
	check(with_u < without_u and shift_u < shift_n, "two walks to one block count for less when Unrequited is dealt (%.3f against %.3f)" % [with_u, without_u])
	# 2. A claim naming the beloved explains walks to their block, not walks elsewhere.
	var elsewhere: Array = [_out("o1", 1, "market"), _out("o2", 2, "market")]
	var named_there: float = _p(twice + [_claim("b")], true)
	var named_elsewhere: float = _p(elsewhere + [_claim("b")], true)
	var plain_elsewhere: float = _p(elsewhere, true)
	print("Claims Unrequited for b (the Docks): out on the Docks twice %.3f evil; out on the Market twice %.3f (no claim %.3f)" % [named_there, named_elsewhere, plain_elsewhere])
	check(named_there < named_elsewhere, "a named beloved explains walks to their block (%.3f), not to another (%.3f)" % [named_there, named_elsewhere])
	check(named_elsewhere >= plain_elsewhere - 0.005, "walks elsewhere: the claim with a named beloved doesn't help (%.3f against %.3f without it)" % [named_elsewhere, plain_elsewhere])
	# 3. Walking every night (UNREQUITED_VISIT_CHANCE = 1.0): visiting all nights fits holding
	# Unrequited; missing a night (or two) without a spell break counts against it.
	var view_u: Dictionary = _view([], true)
	var a: Dictionary = view_u.people[0]
	var all_visits: Array = [_out("o1", 1, "docks"), _out("o2", 2, "docks"), _out("o3", 3, "docks")]
	var one_miss: Array = [_out("o1", 1, "docks"), _vigil("v2", 2, "docks"), _out("o3", 3, "docks")]
	var two_miss: Array = [_out("o1", 1, "docks"), _vigil("v2", 2, "docks"), _vigil("v3", 3, "docks")]
	var r_all: float = Activity.unrequited_likelihood(_view(all_visits, true), all_visits, a) / Activity._likelihood(_view(all_visits, true), all_visits, a, "good")
	var r_one: float = Activity.unrequited_likelihood(_view(one_miss, true), one_miss, a) / Activity._likelihood(_view(one_miss, true), one_miss, a, "good")
	var r_two: float = Activity.unrequited_likelihood(_view(two_miss, true), two_miss, a) / Activity._likelihood(_view(two_miss, true), two_miss, a, "good")
	print("Holder against plain good: 3 visits x%.2f; visit, miss, visit x%.2f; visit, miss, miss x%.2f" % [r_all, r_one, r_two])
	check(r_all > 1.0 and r_one < r_all * 0.5 and r_two <= r_one + 1e-9, "every-night visits fit holding it, and missed nights count against it (all x%.2f, one miss x%.2f, two miss x%.2f)" % [r_all, r_one, r_two])
	# 3b. A claim that explains evidence already against its claimant is weighed as a bluff
	# might be (Michael, Nov 21): told after the sightings, the Unrequited claim takes the
	# reactive weight; told before them (an earlier telling), full credit; a burden that
	# doesn't explain walks (Marked) isn't made reactive by a sighting.
	var early: Dictionary = _claim("b")
	early.id = "uc0"; early.fact_id = "uc0"
	early.observed_at = {"day": 0, "phase": "afternoon"}
	var marked: Dictionary = _claim("")
	marked.id = "mc"; marked.fact_id = "mc"
	marked.data = {"secret_kind": "marked"}
	var fl: Callable = func(cards: Array) -> Array:
		var f: Array = RC.burden_claim_factors(_view(cards, true), cards)
		return f.map(func(x): return bool(x[3]))
	var late_flag: Array = fl.call(twice + [_claim("b")])
	var early_flag: Array = fl.call(twice + [early])
	var marked_flag: Array = fl.call(twice + [marked])
	var told_before: float = _p(twice + [early], true)
	print("Seen out on the Docks twice, then claims Unrequited for b: %.3f evil (reactive %s); told before the walks: %.3f (reactive %s); a Marked claim after them reactive %s" % [named_there, late_flag, told_before, early_flag, marked_flag])
	check(late_flag == [true], "an Unrequited claim told after the claimant was seen out is reactive (%s)" % [late_flag])
	check(early_flag == [false] and told_before < named_there, "an earlier telling keeps full credit (%.3f against %.3f)" % [told_before, named_there])
	check(marked_flag == [false], "a sighting doesn't make a Marked claim reactive (%s)" % [marked_flag])
	# A reading makes a claim reactive only if it's about the claimant (found by Beadle, Dec 28): clearing others makes everyone else a
	# little likelier, and names none of them.
	var read: Callable = func(role: String, data: Dictionary) -> Dictionary:
		return {"id": "r1", "fact_id": "r1", "kind": "report", "role": role, "source": "g", "subject": "", "subjects": [], "night": 0, "data": data,
			"observed_at": {"day": 0, "phase": "night"}, "reported_at": {"day": 1, "phase": "evening"}, "text": "r1"}
	check(fl.call([read.call("seer", {"pair": ["a", "b"], "yes": true}), marked]) == [true], "a Seer's yes on the claimant makes the claim reactive")
	check(fl.call([read.call("seer", {"pair": ["b", "c"], "yes": false}), marked]) == [false], "a Seer's no on two others doesn't")
	check(fl.call([read.call("clerk", {"pair": ["b", "c"], "role": "seer"}), marked]) == [false], "nor a Clerk's pair of two others")
	check(fl.call([read.call("dowser", {"group": ["b", "c"], "count": 0, "block": "hill"}), marked]) == [false], "nor a Dowser who found nobody among two others, on the claimant's own block")
	check(fl.call([read.call("veteran", {"attacked": 0, "block": "hill"}), marked]) == [true], "a Veteran's attacker from the claimant's block, naming nobody, does")
	check(fl.call([read.call("veteran", {"attacked": 0, "block": "docks"}), marked]) == [false], "and from another block doesn't")
	# The weight counts only beside what the claim answers (Dec 28): the listener holds the sightings, but a judgement without them reads the
	# claim as neutral, told once or twice. Weighed alone it used to land in full, once for each telling.
	var late: Dictionary = _claim("b")
	var again: Dictionary = late.duplicate(true)
	again.id = "uc2"; again.fact_id = "uc2"
	var holding: Dictionary = _view(twice + [late, again], true)
	var weight := func(cards: Array) -> Array: return RC.burden_claim_factors(holding, cards).map(func(x): return [x[1], x[3]])
	var unprompted: float = RC.burden_claim_factors(_view([late], true), [late])[0][1]
	check(weight.call([late]) == [[unprompted, false]] and weight.call([again]) == [[unprompted, false]], "alone, a claim is neutral whatever else is held (%s)" % [weight.call([late])])
	check(weight.call(twice + [late, again]).size() == 1 and bool(weight.call(twice + [late])[0][1]), "beside the sightings it has its weight, once")
	check(RC.burden_claim_factors(holding, [late], true)[0][3], "and a cache key still tells which weight that is")
	var yes: Dictionary = read.call("seer", {"pair": ["a", "c"], "yes": true})
	var both: Dictionary = _view(twice + [yes, late], true)
	check(RC.burden_claim_factors(both, twice + [late])[0][1] == RC.burden_claim_factors(both, twice + [yes, late])[0][1], "a claim that answers a reading and a sighting has one weight, beside either")
	# 3c. An announced spell break (Burdens.spell_breaks, at the day-2 meeting) stops the
	# visits from night 2 on (Codex, #547). The same telling without the break leaves nights 2
	# and 3 as missed visits; with it, the holder walks as anyone does from night 2: walks to
	# the beloved's block after it are no longer explained by the burden.
	var told: Dictionary = _claim("")
	told.id = "ub"; told.fact_id = "ub"
	told.observed_at = {"day": 2, "phase": "afternoon"}
	var broke: Dictionary = told.duplicate(true)
	broke.data["spell_broken"] = true
	var col: Callable = func(cards: Array) -> float:
		return Activity.unrequited_likelihood(_view(cards, true), cards, a) / Activity._likelihood(_view(cards, true), cards, a, "good")
	var visited_after: Array = [_out("o1", 1, "docks"), _out("o2", 2, "docks"), _out("o3", 3, "docks")]
	var kept_miss: float = col.call(two_miss + [told])
	var kept_visit: float = col.call(visited_after + [told])
	var broke_miss: float = col.call(two_miss + [broke])
	var broke_visit: float = col.call(visited_after + [broke])
	print("Told at the day-2 meeting: missed nights 2-3 x%.2f, visits on 2-3 x%.2f; with the spell broken: x%.2f and x%.2f" % [kept_miss, kept_visit, broke_miss, broke_visit])
	check(broke_miss >= kept_miss - 1e-9 and broke_visit < kept_visit, "after a public spell break, missed visits count no more against holding it, and later visits no longer count for it (missed x%.2f against x%.2f; visits x%.2f against x%.2f)" % [broke_miss, kept_miss, broke_visit, kept_visit])
	# 3d. Same-block beloved: c and e both live on the Market. Being seen out on the Market
	# is explained by visiting e (same-block walk counts as out, like Night Watch on its own block).
	var c_out: Array = [
		{"id": "co1", "fact_id": "co1", "kind": "sighting", "source": "player", "subject": "c", "subjects": ["c"], "night": 1, "block": "market", "data": {}, "role": "", "hearing_weight": 1.0, "observed_at": {"day": 1, "phase": "night"}},
		{"id": "co2", "fact_id": "co2", "kind": "sighting", "source": "player", "subject": "c", "subjects": ["c"], "night": 2, "block": "market", "data": {}, "role": "", "hearing_weight": 1.0, "observed_at": {"day": 2, "phase": "night"}},
	]
	var c_claim_e: Dictionary = {"id": "uce", "fact_id": "uce", "kind": "secret_claim", "source": "c", "subject": "c", "observed_at": {"day": 3, "phase": "morning"}, "night": -1, "applies": {"from": 0, "through": 3}, "data": {"secret_kind": "unrequited", "beloved": "e"}, "text": "c claims Unrequited for e"}
	var c_person: Dictionary = view_u.people[2]
	var r_same: float = Activity.unrequited_likelihood(_view(c_out + [c_claim_e], true), c_out + [c_claim_e], c_person) / Activity._likelihood(_view(c_out + [c_claim_e], true), c_out + [c_claim_e], c_person, "good")
	print("Same-block beloved (c -> e on Market): holder against plain good x%.2f" % r_same)
	check(r_same > 1.0, "same-block beloved explains sightings on the shared home block (x%.2f)" % r_same)
	RC.burden_claims_bind = was_bind
	print("Unrequited walk: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
