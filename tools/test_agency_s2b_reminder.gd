## Agency scenario 2b (Lantern's question, Dec 16, after round 9): can a Strong case made only of
## cards a listener already holds carry them over the vote line from 0.05-0.15 below it?
## A Strong public case almost never arises in play: in the first 12 deals played to their day-3
## meeting, the strongest case the board's public cards made was Weak (5) or Negligible (7). So
## the case is made first, inorganically, as in scenario 4: at the day-1 meeting a private gift
## holder confides their readings (S.confide), the player builds a two-card case around them and
## strengthens it with the two board cards that raise it most (S.strengthen), and argues it to
## every good listener in a private talk (GamePresentation._evaluate_deduction, what `convince`
## runs), so each hears every card. (Presented at the day-1 meeting instead, the town hanged the
## target before day 3 in 2 of the first 3 deals.) The deal is then played passively to its day-3
## meeting, and the player files the same cards as a new case and presents it again: for anyone
## who holds every cited card by then, a pure reminder. The setup search is on the day-1 case's
## badge (Strong or Moderate), never on how anyone reacts.
## Measured for each good listener holding every cited card on day 3: suspicion of the target and
## the projected vote margin before and after; listeners starting 0.05-0.15 below the line are
## reported in full.
##   today: a pure reminder moves about nothing (each holder's shift within 0.03; a case whose
##   badge decayed by day 3 can nudge someone back a little: -0.023 on seed 100010)
##   under the lift: no holder moves backward (shift >= -0.005); how many near the line are
##   carried is reported, not asserted (the question this answers)
extends SceneTree

const S = preload("res://tools/agency_scenarios.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Caches = preload("res://workshop/caches.gd")
const GamePresentation = preload("res://game/game_presentation.gd")

const NPCS = 10
const DAY = 3
const DEALS = 3
const SEARCH = 40
const NEAR = [-0.15, -0.05]
# Strong is what Lantern asked about; Moderate is let in too because a Strong four-card case
# turned up in 1 of the first 19 deals (scenario 4). Each deal reports its badge.
const BADGES = ["strong", "moderate"]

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
	check(used > 0, "found at least one deal with a Strong or Moderate case")
	print("Near the line (0.05-0.15 below): %d listeners, %d carried" % [near_n, near_carried])
	print("Agency S2b (pure reminder, lift %s): %d deals, %d checks, %d failures" % [S.lift_on(), used, checks, fails])
	quit(1 if fails else 0)


func _deal(seed_v: int) -> bool:
	Caches.clear_all()
	var g = Seeds.play_to_meeting(seed_v, 1, NPCS)
	if g == null:
		return false
	var holder = S.confidant(g)
	if holder == null:
		return false
	var told: Array = S.confide(g, holder)
	if told.is_empty():
		return false
	var c: Dictionary = S.told_case(g, told, 2, [holder.id])
	if c.is_empty() or c.ids.size() < 2:
		return false
	var ids: Array = S.strengthen(g, c.ids, c.target)
	if ids.size() < 4:
		return false
	var first: Dictionary = S.file_case(g, ids, c.target)
	if int(first.num) <= 0:
		return false
	var badge1: String = S.badge(g, first.compiled)
	if not (badge1 in BADGES):
		print("  (seed %d: the day-1 case is %s)" % [seed_v, badge1])
		return false
	# Told in private talks, not at the meeting: a Strong case presented to the town on day 1 got
	# its target hanged before day 3 in 2 of the first 3 deals that fit.
	for l in S.listeners(g, [holder.id, c.target]):
		GamePresentation._evaluate_deduction(g, g.w.by_id[l], g.board[int(first.num) - 1], 1.0)
	if not S.advance_to_meeting(g, DAY):
		print("  (seed %d: the game ended before day %d)" % [seed_v, DAY])
		return false
	if not g.w.by_id[c.target].alive:
		print("  (seed %d: %s died before day %d)" % [seed_v, c.target, DAY])
		return false
	var again: Dictionary = S.file_case(g, ids, c.target)
	if int(again.num) <= 0:
		return false
	var badge: String = S.badge(g, again.compiled)
	var holders: Array = S.listeners(g, [holder.id, c.target]).filter(func(l): return ids.all(func(id): return S.held_by(g, [l], str(id)) == 1))
	if holders.is_empty():
		print("  (seed %d: no listener holds every card on day %d)" % [seed_v, DAY])
		return false
	var r: Dictionary = S.present(g, again.num, c.target, holders)
	print("  seed %d: target %s, badge %s on day 1, %s on day %d; %d listeners hold every card" % [seed_v, c.target, badge1, badge, DAY, holders.size()])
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
			check(absf(row.shift) <= 0.03, "seed %d: a pure reminder moves %s about nothing (%+.4f)" % [seed_v, l, row.shift])
	return true
