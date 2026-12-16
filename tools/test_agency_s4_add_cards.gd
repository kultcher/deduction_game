## Agency scenario 4 (Michael, Dec 15): from a weaker case to a stronger one by adding cards. On a
## real deal's day-1 meeting, a private gift holder confides their readings to the player
## (S.confide: inorganic, as in scenario 6, so the cards are new to the town and can move it), and
## the player builds a two-card case around them (S.told_case), then strengthens it with the two
## board cards that raise its strength most (by the neutral juror; each must raise it by 2% or
## more). The cards that do are mostly reports clearing other people, which name someone else. Three arms, each its own copy of the deal
## (deterministic from the seed):
##   - "two": the two-card case (the told reading leads);
##   - "four": the same two plus the two strengthening cards;
##   - "added": the two added cards alone (the control: what the extra cards do by themselves).
## Measured: the mean change in good listeners' suspicion of the target (not the holder), and the
## badge each case shows.
##   today and under the lift: four moves listeners at least as much as two and as the added
##   cards alone (within 0.005 a deal)
extends SceneTree

const S = preload("res://tools/agency_scenarios.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Caches = preload("res://workshop/caches.gd")

const NPCS = 10
const DEALS = 3
const TOL = 0.005

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + label)


func _init() -> void:
	var used: int = 0
	var s: int = Seeds.SEEDS_FROM
	while used < DEALS and s < Seeds.SEEDS_FROM + 40:
		if _deal(s):
			used += 1
		s += 1
	check(used > 0, "found at least one deal")
	print("Agency S4 (adding cards, lift %s): %d deals, %d checks, %d failures" % [S.lift_on(), used, checks, fails])
	quit(1 if fails else 0)


func _deal(seed_v: int) -> bool:
	var out: Dictionary = {}
	for arm in ["four", "two", "added"]:
		var r = _arm(seed_v, arm)
		if r == null:
			return false
		out[arm] = r
	print("  seed %d: target %s; two %+.4f (%s), four %+.4f (%s), added %+.4f (%s)" % [seed_v, out.four.target,
		out.two.mean, out.two.badge, out.four.mean, out.four.badge, out.added.mean, out.added.badge])
	check(out.four.mean >= out.two.mean - TOL, "seed %d: four cards move at least as much as two (%+.4f vs %+.4f)" % [seed_v, out.four.mean, out.two.mean])
	check(out.four.mean >= out.added.mean - TOL, "seed %d: four cards move at least as much as the added two alone (%+.4f vs %+.4f)" % [seed_v, out.four.mean, out.added.mean])
	return true


## One copy of the deal for one arm: {mean, badge, target}, or null when the deal doesn't fit.
func _arm(seed_v: int, arm: String):
	Caches.clear_all()
	var g = Seeds.play_to_meeting(seed_v, 1, NPCS)
	if g == null:
		return null
	var holder = S.confidant(g)
	if holder == null:
		return null
	var told: Array = S.confide(g, holder)
	if told.is_empty():
		return null
	var c: Dictionary = S.told_case(g, told, 2, [holder.id])
	if c.is_empty() or c.ids.size() < 2:
		return null
	var four: Array = _strengthen(g, c.ids, c.target)
	if four.size() < 4:
		return null
	var ids: Array = {"two": c.ids, "four": four, "added": four.slice(2, 4)}[arm]
	var filed: Dictionary = S.file_case(g, ids, c.target)
	if int(filed.num) <= 0:
		return null
	var lids: Array = S.listeners(g, [holder.id, c.target])
	var r: Dictionary = S.present(g, filed.num, c.target, lids)
	return {"mean": S.mean(lids.map(func(l): return float(r[l].shift))), "badge": S.badge(g, filed.compiled), "target": c.target}


## The two-card case plus the two board cards that raise its strength most
## (greedy, by the neutral juror's likelihood ratio). [] when no card raises it: a setup
## condition on the cards, not on how anyone reacts.
func _strengthen(g, ids: Array, target: String) -> Array:
	var Analyst = load("res://tools/analyst.gd")
	var view: Dictionary = S.WorkshopCanvas.view(g)
	var pool: Array = view.get("cards", []).filter(func(c): return str(c.get("kind", "")) in Analyst.EVIDENCE_KINDS \
		and not c.get("profile_receipt", false) and not (c.id in ids)).map(func(c): return c.id)
	var out: Array = ids.duplicate()
	var lr: float = _lr(g, view, out, target)
	for _i in 2:
		var best: String = ""
		var best_lr: float = lr
		for cid in pool:
			if cid in out:
				continue
			var v: float = _lr(g, view, out + [cid], target)
			if v > best_lr * 1.02:
				best = cid
				best_lr = v
		if best == "":
			return []
		out.append(best)
		lr = best_lr
	return out


func _lr(g, view: Dictionary, ids: Array, target: String) -> float:
	var Analyst = load("res://tools/analyst.gd")
	var ev: Dictionary = Analyst.evaluate(g, view, ids, {}, target, Analyst.new_state(1.0))
	if not ev.get("ready", false) or ev.get("impossible", true):
		return 0.0
	return float(ev.lr)
