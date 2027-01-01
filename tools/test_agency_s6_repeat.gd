## Agency scenario 6 (Michael, Dec 15): repeating an unchanged case can't be farmed. Organic: a
## real deal played passively to its day-1 meeting (gift holders are mostly still private then) (a bounded, setup-only search for a private gift
## holder with an unshared reading). The holder confides it to the player (inorganic: a forced
## full-tier answer stands in for a trusted private talk), and the player files a case on someone
## the reading names, leading with it. The player presents it, then
## presents it again unchanged the same meeting, then once more at the next day's meeting.
##   same meeting   a free cached repeat: no listener's suspicion moves at all
##   next day       re-assessed; today it adds only the case's joint value (about 0 for most
##                  cases), under the strength-scaled lift only what faded overnight. Either
##                  way well below the first presentation, and never past it in total.
## "Well below" is against day 1's move, unless the cited evidence itself came to weigh over half as much again overnight. Then it's against
##   what that evidence already does to the same listeners just before the repeat: how much less they'd suspect the target without it or the
##   case. Seed 100000 on the new Night Watch: the evidence against Dorian doubled in weight (0.44 to 0.90) as the town learned more.
##   It was against a replay that put the case first on day 2 (Lantern, Dec 29), but in another town the gift holder may have told that reading
##   already, so it was no first hearing (Verger's Warden change, #1773: a day-2 "first" hearing added 6 points, not 21).
extends SceneTree

const S = preload("res://tools/agency_scenarios.gd")
const Caches = preload("res://workshop/caches.gd")
const Connections = preload("res://workshop/connections.gd")
const CaseLift = preload("res://game/case_lift.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")

const NPCS = 10
const DEALS = 3  # the full suite; the slow list's cut-down overrides _deals()

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + label)


## How many deals to measure: DEALS here, 1 in the slow list's cut-down (tools/test_agency_*_quick.gd).
func _deals() -> int:
	return DEALS


func _init() -> void:
	# Both rules in one run (Lantern, Dec 16): today's judge with the acting layer off, then the
	# acting layer on (Connections.acting_layer, restored after).
	for layer in [false, true]:
		Connections.acting_layer = layer
		Caches.clear_all()
		CaseLift.clear_cache()
		_run()
	Connections.acting_layer = true
	quit(1 if fails else 0)


func _run() -> void:
	var used: int = 0
	var s: int = Seeds.SEEDS_FROM
	while used < _deals() and s < Seeds.SEEDS_FROM + 40:
		if _deal(s):
			used += 1
		s += 1
	check(used > 0, "found at least one deal with a case to present")
	print("Agency S6 (repeat): %d deals, %d checks, %d failures" % [used, checks, fails])


func _deal(seed_v: int) -> bool:
	var d: Dictionary = _file(seed_v)
	if d.is_empty():
		return false
	var g = d.g
	var target: String = d.target
	var lids: Array = d.lids
	var first: Dictionary = S.present(g, d.filed.num, target, lids)
	var assessed: Array = lids.filter(func(l): return first[l].assessed)
	if assessed.is_empty():
		return false
	var worth1: float = S.mean(assessed.map(func(l): return _worth(g, l, target, d.ids)))
	var again: Dictionary = S.present(g, d.filed.num, target, lids)
	check(lids.all(func(l): return absf(again[l].shift) < 0.000001), "seed %d: the same-meeting repeat moves no one" % seed_v)
	if not S.advance_to_meeting(g, 2):
		return true
	lids = lids.filter(func(l): return g.w.by_id[l].alive)
	var before: Dictionary = {}
	var rests: float = S.mean(lids.map(func(l): return _rests_on(g, l, target, d.ids)))
	for l in lids:
		before[l] = _posterior(g, l, target)
	var next: Dictionary = S.present(g, d.filed.num, target, lids)
	var m1: float = S.mean(assessed.filter(func(l): return l in lids).map(func(l): return absf(first[l].shift)))
	var m3: float = S.mean(lids.map(func(l): return next[l].shift))
	var worth2: float = S.mean(lids.map(func(l): return _worth(g, l, target, d.ids)))
	var bar: float = maxf(0.02, 0.5 * m1)
	var against: String = "the first presentation (mean |%.3f|)" % m1
	var moved: float = m3
	if m3 > bar and worth2 > 1.5 * worth1:
		# The cited evidence itself gained weight overnight, so day 1's move is no longer what the case is worth: the yardstick is what
		# the evidence already does to these listeners today. Both sides are in the judge's chances.
		moved = S.mean(lids.map(func(l): return _posterior(g, l, target) - before[l]))
		bar = maxf(0.02, 0.5 * rests)
		against = "what its evidence already did to them that day (mean %+.3f; it weighs %.2f, day 1 %.2f)" % [rests, worth2, worth1]
	check(moved <= bar, "seed %d: the next-day repeat (mean %+.3f) stays well below %s" % [seed_v, moved, against])
	print("  seed %d: target %s, %d cards, badge %s; first |%.3f|, same meeting 0, next day %+.3f, against %s" % [seed_v, target, d.ids.size(), S.badge(g, d.filed.compiled), m1, m3, against])
	return true


## The deal at its day-1 meeting with the case filed and not yet presented: {g, filed, target, ids, lids}, or {} when it doesn't fit.
func _file(seed_v: int) -> Dictionary:
	var g = Seeds.play_to_meeting(seed_v, 1, NPCS)
	if g == null:
		return {}
	# Something to disclose: a private gift holder confides their readings to the player first
	# (S.confide; inorganic, see there), so the first presentation brings the town new evidence.
	var holder = S.confidant(g)
	if holder == null:
		_why(seed_v, "no private gift holder with an unshared reading")
		return {}
	var told: Array = S.confide(g, holder)
	if told.is_empty():
		_why(seed_v, "%s (%s) told no reading" % [holder.id, holder.role])
		return {}
	var c: Dictionary = S.told_case(g, told, 4, [holder.id])
	if c.is_empty():
		_why(seed_v, "no case leading with the told reading (%s)" % str(c))
		return {}
	var filed: Dictionary = S.file_case(g, c.ids, c.target)
	if int(filed.num) <= 0:
		return {}
	return {"g": g, "filed": filed, "target": c.target, "ids": c.ids, "lids": S.listeners(g, [c.target, holder.id])}


func _posterior(g, lid: String, target: String) -> float:
	return float(g._workshop_evaluations.get(lid + ":good", {}).get("proposal", {}).get("connections", {}).get("posterior", {}).get(target, 0.0))


## How much of `lid`'s suspicion of `target` rests on the case: their chance now, less the same judgement without its cards or the player's cases.
func _rests_on(g, lid: String, target: String, ids: Array) -> float:
	var inputs: Array = g._workshop_reason_ctx.get(lid + ":good", {}).get("rctx", {}).get("inputs", [])
	var now: float = _posterior(g, lid, target)
	check(inputs.size() > 9 and is_equal_approx(float(inputs[9].result.posterior.get(target, -1.0)), now), "%s's judgement can be read again" % lid)
	if inputs.size() <= 9:
		return 0.0
	var i: Dictionary = inputs[9]
	var state: Dictionary = i.state.duplicate()
	state["cases"] = state.get("cases", []).filter(func(c): return str(c.get("presenter", "")) != "player")
	var without: Dictionary = Connections.refresh(i.view, i.value, i.weigher, i.held.filter(func(id): return id not in ids), state)
	return now - float(without.posterior.get(target, 0.0))


## What the evidence the case cites is worth to `lid` against `target`, in log-odds (as in test_agency_s2_days).
func _worth(g, lid: String, target: String, ids: Array) -> float:
	var items: Array = g._workshop_evaluations.get(lid + ":good", {}).get("proposal", {}).get("connections", {}).get("items", [])
	return items.filter(func(it): return it.cards.any(func(c): return c in ids)).reduce(func(sum, it): return sum + float(it.lean.get(target, 0.0)), 0.0)


func _why(seed_v: int, msg: String) -> void:
	if OS.get_environment("SCENARIO_DEBUG") != "":
		print("  skip %d: %s" % [seed_v, msg])
