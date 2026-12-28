## Agency scenario 3 (Michael, Dec 15): the same case to a listener of low, middle and high
## Insight. Inorganic, by design: only the listener's Insight is set; the evidence is fixed. On a
## real deal's day-1 meeting a private gift holder confides their readings (S.confide, as in
## scenario 6, so the cards are new to the town) and the player files a case around them
## (S.told_case). One listener with no readings of their own is chosen, and the deal is played
## three times, identically (deterministic from the seed), with that listener's Insight set to
## 0.1, 0.5 or 0.9 before the meeting's beliefs are refreshed; then the case is presented.
## Insight sets how much a listener keeps in mind and how readily they join cards into a reading
## (workshop/connections.gd: the core's bar and the attention budget).
## Measured: that listener's suspicion of the target before and after, at each Insight.
##   today and under the lift: a sharper listener is moved no less than a duller one by a case
##   that supports its claim (shift at 0.9 >= shift at 0.1 - 0.02); reported for 0.5
extends SceneTree

const S = preload("res://tools/agency_scenarios.gd")
const Connections = preload("res://workshop/connections.gd")
const CaseLift = preload("res://game/case_lift.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Mind = preload("res://sim/mind.gd")
const Caches = preload("res://workshop/caches.gd")

const NPCS = 10
const DEALS = 3
const LEVELS = [0.1, 0.5, 0.9]
# Suspicion stops at zero, so a sharper listener who had more reason to clear the target starts lower than it shows, and seems to move
# less: 0.011 less on seed 100001 (Lantern, Dec 27).
const TOL = 0.02

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + label)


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
	while used < DEALS and s < Seeds.SEEDS_FROM + 40:
		if _deal(s):
			used += 1
		s += 1
	check(used > 0, "found at least one deal")
	print("Agency S3 (Insight, lift %s): %d deals, %d checks, %d failures" % [S.lift_on(), used, checks, fails])


func _deal(seed_v: int) -> bool:
	var out: Array = []
	for ins in LEVELS:
		var r = _copy(seed_v, ins)
		if r == null:
			return false
		out.append(r)
	if out.any(func(r): return r.a != out[0].a or r.target != out[0].target):
		check(false, "seed %d: the three copies set up the same way" % seed_v)
		return true
	var parts: PackedStringArray = []
	for i in LEVELS.size():
		parts.append("Insight %.1f %.3f -> %.3f (%+.3f)" % [LEVELS[i], out[i].before, out[i].after, out[i].after - out[i].before])
	print("  seed %d: target %s, badge %s, listener %s: %s" % [seed_v, out[0].target, out[0].badge, out[0].a, ", ".join(parts)])
	var lo: float = out[0].after - out[0].before
	var hi: float = out[2].after - out[2].before
	check(hi >= lo - TOL, "seed %d: the sharper listener moves no less than the duller (%+.3f vs %+.3f)" % [seed_v, hi, lo])
	return true


## One copy of the deal with the listener's Insight set: {a, target, badge, before, after}, or
## null when the deal doesn't fit.
func _copy(seed_v: int, ins: float):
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
	var c: Dictionary = S.told_case(g, told, 4, [holder.id])
	if c.is_empty():
		return null
	var quiet: Array = g.w.living_good().filter(func(n): return not (n.id in [holder.id, c.target]) and n.info_log.is_empty())
	if quiet.is_empty():
		return null
	var a = quiet[0]
	a.traits["insight"] = ins
	g.w.defer_beliefs = false
	g._workshop_evaluations.erase(a.id + ":good")
	Mind.refresh_beliefs(g.w, a, " (s3)")
	var filed: Dictionary = S.file_case(g, c.ids, c.target)
	if int(filed.num) <= 0:
		return null
	var r: Dictionary = S.present(g, filed.num, c.target, [a.id])
	return {"a": a.id, "target": c.target, "badge": S.badge(g, filed.compiled), "before": r[a.id].susp_before, "after": r[a.id].susp_after}
