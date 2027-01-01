## Agency scenario 1 (Michael, Dec 15): the same case to a listener hearing its evidence for the
## first time and to one who already holds it. Both should end at the same belief; the holder
## moves less because they'd already counted the cards. Precision 1-2% (Michael).
## Inorganic, by design (Michael, Dec 15: strong information usually goes public, and the two
## listeners must match): the deal is played twice to its day-1 meeting, identically (the
## simulation is deterministic from the seed). In each copy a private gift holder confides their
## readings to the player (S.confide) and the player files a case on someone they name. Then:
##   - in the "held" copy, the player argues the case to listener A in private first
##     (GamePresentation._evaluate_deduction, what `convince` runs in a talk), then presents it at
##     the meeting;
##   - in the "new" copy, the player only presents it at the meeting.
## A is the same person in both copies, holding the same cards and trusting the same people, so
## having heard the case is the only difference. (Two different listeners made alike were tried
## first: every listener holds sightings of their own, and those split a case's credit
## differently; seed 100013 read the same cited card at +0.05 for one and +1.24 for the other.
## Before that, a confidence passed from the gift holder straight to A weighed the cards by A's
## trust in the holder, not the player.)
## A has no readings of their own, so their gift can't interfere.
##   today and under the lift: |held after - new after| <= 0.02; held moves no more than new, up or down
extends SceneTree

const S = preload("res://tools/agency_scenarios.gd")
const Caches = preload("res://workshop/caches.gd")
const Connections = preload("res://workshop/connections.gd")
const CaseLift = preload("res://game/case_lift.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const GamePresentation = preload("res://game/game_presentation.gd")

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
	check(used > 0, "found at least one deal")
	print("Agency S1 (new vs held, lift %s): %d deals, %d checks, %d failures" % [S.lift_on(), used, checks, fails])


func _deal(seed_v: int) -> bool:
	var held: Dictionary = _copy(seed_v, true)
	if held.is_empty():
		return false
	var fresh: Dictionary = _copy(seed_v, false)
	if fresh.is_empty() or fresh.a != held.a or fresh.target != held.target:
		check(false, "seed %d: the two copies set up the same way" % seed_v)
		return true
	print("  seed %d: target %s, badge %s; A %s held %.3f (private) %.3f -> %.3f, new %.3f -> %.3f" % [seed_v, held.target, held.badge,
		held.a, held.a0, held.r.susp_before, held.r.susp_after, fresh.r.susp_before, fresh.r.susp_after])
	check(absf(held.r.susp_after - fresh.r.susp_after) <= 0.02, "seed %d: held and new end within 0.02 (%.3f vs %.3f)" % [seed_v, held.r.susp_after, fresh.r.susp_after])
	# By how far, whichever way: a case can speak for its target. Seed 100003 with each gift on its own day (#1751): the Clerk's reading it rests on says one of
	# Merritt and Greta is the Veteran, so hearing it lowers suspicion of Merritt by 0.028, and whoever had heard it already doesn't move.
	check(absf(held.r.shift) <= absf(fresh.r.shift) + 0.005, "seed %d: held moves no more than new at the meeting (%+.3f vs %+.3f)" % [seed_v, held.r.shift, fresh.r.shift])
	return true


## One copy of the deal: confide, file the case, optionally argue it to A in private, present it.
## {} when the deal doesn't fit.
func _copy(seed_v: int, argue_first: bool) -> Dictionary:
	var g = Seeds.play_to_meeting(seed_v, 1, NPCS)
	if g == null:
		return {}
	var holder = S.confidant(g)
	if holder == null:
		return {}
	var told: Array = S.confide(g, holder)
	if told.is_empty():
		return {}
	var c: Dictionary = S.told_case(g, told, 4, [holder.id])
	if c.is_empty():
		return {}
	var quiet: Array = g.w.living_good().filter(func(n): return not (n.id in [holder.id, c.target]) and n.info_log.is_empty())
	if quiet.is_empty():
		return {}
	var a = quiet[0]
	var filed: Dictionary = S.file_case(g, c.ids, c.target)
	if int(filed.num) <= 0:
		return {}
	var a0: float = S.WP.bounded_suspicion(a, c.target)
	if argue_first:
		GamePresentation._evaluate_deduction(g, a, g.board[int(filed.num) - 1], 1.0)
	var r: Dictionary = S.present(g, filed.num, c.target, [a.id])
	return {"a": a.id, "target": c.target, "badge": S.badge(g, filed.compiled), "a0": a0, "r": r[a.id]}
