## Agency scenario 2b (Lantern's question, Dec 16, after round 9): can a Strong case made only of
## cards a listener already holds carry them over the vote line from 0.05-0.15 below it? Organic:
## a real deal played passively to its day-3 meeting; the player files the strongest case the
## board's public cards make (S.board_case) and presents it. The setup search is on the case's
## badge only (Strong; setup-only, never on how anyone reacts). Measured for each good listener
## who holds every cited card (a pure reminder): suspicion of the target and the projected vote
## margin before and after, reported in full for those starting 0.05-0.15 below the line.
##   today: a pure reminder moves about nothing (each holder's shift within 0.02)
##   under the lift: no holder moves backward (shift >= -0.005); how many near the line are
##   carried is reported, not asserted (the question this answers)
extends SceneTree

const S = preload("res://tools/agency_scenarios.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Caches = preload("res://workshop/caches.gd")

const NPCS = 10
const DAY = 3
const DEALS = 3
const SEARCH = 12
const NEAR = [-0.15, -0.05]
const BADGES = ["strong"]

var checks: int = 0
var fails: int = 0
var near_n: int = 0
var near_carried: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + label)


func _init() -> void:
	var used: int = 0
	var s: int = Seeds.SEEDS_FROM
	while used < DEALS and s < Seeds.SEEDS_FROM + SEARCH:
		if _deal(s):
			used += 1
		s += 1
	check(used > 0, "found at least one deal with a Strong public case")
	print("Near the line (0.05-0.15 below): %d listeners, %d carried" % [near_n, near_carried])
	print("Agency S2b (pure reminder, lift %s): %d deals, %d checks, %d failures" % [S.lift_on(), used, checks, fails])
	quit(1 if fails else 0)


func _deal(seed_v: int) -> bool:
	Caches.clear_all()
	var g = Seeds.play_to_meeting(seed_v, DAY, NPCS)
	if g == null:
		return false
	var c: Dictionary = S.board_case(g, 4, [])
	if c.is_empty():
		return false
	var filed: Dictionary = S.file_case(g, c.ids, c.target)
	if int(filed.num) <= 0:
		return false
	var badge: String = S.badge(g, filed.compiled)
	print("  (seed %d: strongest public case on %s is %s)" % [seed_v, c.target, badge])
	if not (badge in BADGES):
		return false
	var holders: Array = S.listeners(g, [c.target]).filter(func(l): return c.ids.all(func(id): return S.held_by(g, [l], str(id)) == 1))
	if holders.is_empty():
		return false
	var r: Dictionary = S.present(g, filed.num, c.target, holders)
	print("  seed %d: target %s, %d cards, badge %s; %d listeners hold them all" % [seed_v, c.target, c.ids.size(), badge, holders.size()])
	for l in holders:
		var row: Dictionary = r[l]
		var mb = row.margin_before
		if mb != null and float(mb) >= NEAR[0] and float(mb) <= NEAR[1]:
			near_n += 1
			if row.flip:
				near_carried += 1
			print("    near: %s margin %+.3f -> %+.3f, suspicion %.3f -> %.3f, %s (%s)" % [l, float(mb), float(row.margin_after), row.susp_before, row.susp_after,
				"carried" if row.flip else "not carried", row.stance])
		if S.lift_on():
			check(row.shift >= -0.005, "seed %d: %s doesn't move backward (%+.4f)" % [seed_v, l, row.shift])
		else:
			check(absf(row.shift) <= 0.02, "seed %d: a pure reminder moves %s about nothing (%+.4f)" % [seed_v, l, row.shift])
	return true
