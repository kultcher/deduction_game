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
	var g = Seeds.play_to_meeting(seed_v, 1, NPCS)
	if g == null:
		return false
	# Something to disclose: a private gift holder confides their readings to the player first
	# (S.confide; inorganic, see there), so the first presentation brings the town new evidence.
	var holder = S.confidant(g)
	if holder == null:
		_why(seed_v, "no private gift holder with an unshared reading")
		return false
	var told: Array = S.confide(g, holder)
	if told.is_empty():
		_why(seed_v, "%s (%s) told no reading" % [holder.id, holder.role])
		return false
	var c: Dictionary = S.told_case(g, told, 4, [holder.id])
	if c.is_empty():
		_why(seed_v, "no case leading with the told reading (%s)" % str(c))
		return false
	var filed: Dictionary = S.file_case(g, c.ids, c.target)
	if int(filed.num) <= 0:
		return false
	var lids: Array = S.listeners(g, [c.target, holder.id])
	var first: Dictionary = S.present(g, filed.num, c.target, lids)
	var assessed: Array = lids.filter(func(l): return first[l].assessed)
	if assessed.is_empty():
		return false
	var again: Dictionary = S.present(g, filed.num, c.target, lids)
	check(lids.all(func(l): return absf(again[l].shift) < 0.000001), "seed %d: the same-meeting repeat moves no one" % seed_v)
	if not S.advance_to_meeting(g, 2):
		return true
	lids = lids.filter(func(l): return g.w.by_id[l].alive)
	var next: Dictionary = S.present(g, filed.num, c.target, lids)
	var m1: float = S.mean(assessed.filter(func(l): return l in lids).map(func(l): return absf(first[l].shift)))
	var m3: float = S.mean(lids.map(func(l): return next[l].shift))
	check(m3 <= maxf(0.02, 0.5 * m1), "seed %d: the next-day repeat (mean %+.3f) stays well below the first presentation (mean |%.3f|)" % [seed_v, m3, m1])
	print("  seed %d: target %s, %d cards, badge %s; first |%.3f|, same meeting 0, next day %+.3f" % [seed_v, c.target, c.ids.size(), S.badge(g, filed.compiled), m1, m3])
	return true


func _why(seed_v: int, msg: String) -> void:
	if OS.get_environment("SCENARIO_DEBUG") != "":
		print("  skip %d: %s" % [seed_v, msg])
