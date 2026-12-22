## Agency scenario 2 (engineered; Seneschal, Dec 16: an organic version only found Negligible cases,
## which can't test the timing fix: a Strong case should land at the same level on any day). The
## same public cards, presented as a case on day 1, 2, 3, 4 or 5.
## Inorganic, by design (Michael: inorganic setups are fine where a situation is hard to find in
## play):
##   - the case is made first: at the day-1 meeting a private gift holder (S.confidant) goes public
##     with their readings through the meeting's own path (MindMeeting._go_public), so the town hears
##     them; the player builds a two-card case around them (S.told_case) and strengthens it with the
##     two board cards that raise it most (S.strengthen). Strong or Moderate only (the setup search
##     is on the badge, never on how anyone reacts; Strong is rare: 1 in the first 19 deals).
##   - executions are held until the presentation (S.hold_executions: no NPC nominates): a Strong
##     case's target is otherwise hanged within about two days (scenario 2b). Night kills still
##     happen, and attention and the cards still fade as in play.
## Each presentation day is its own replay of the deal (deterministic from the seed).
## Measured: the mean change in good listeners' suspicion of the target (not the holder).
##   today: a later day moves listeners no more than day 1 (day k <= day 1 + 0.01) and not backward
##   (>= -0.01). (Measured: a Strong case's public cards still move the town +0.037 on days 1-2,
##   about nothing from day 3; seed 100014.)
##   under the lift: at least as much as today's judge on the same deal and day (when the layer-off
##   run found the deal), never backward (>= -0.005), and from day 3 on at least 0.4 of day 1's move,
##   compared over the same listeners: those alive on both days who haven't already come to the case's
##   level by themselves (their suspicion before it on day k is below where day 1's telling left them).
##   Someone who already put the cards together is owed no move: seed 100014 day 4, lian holds every
##   card that weighs anything in their own core, and the case adds nothing. Until Dec 22 this
##   compared the whole town's averages, over six listeners on day 1 and two or three by day 4, and
##   #1209 (a changed day-2 meeting) turned day 4 over at 0.34. Only listeners day 1's telling really
##   moved (by more than 0.01) count, and each of days 3, 4 and 5 must have one somewhere in the
##   cohort, or that day went unchecked and the suite fails: widen the search then, don't drop the day.
##   The badge's own share is checked too, over the same listeners: each day is replayed with the case
##   presented ungraded (no lift), and what the badge adds must also keep 0.4 of what it added on
##   day 1. The case's own push can hold the first floor up by itself: with the lift switched off on
##   day 5 alone, greta still kept half of day 1's move (Claude review of #1251, Dec 22).
##   The acting layer weakens nothing on day k (the presentation refreshes the cited cards, and
##   the lift fades from the day the case is stored, day k); the residual decline is the judge's:
##   by then the listener holds more cards and the same ones add less (Lantern, Dec 16; today's arm
##   shows it, a Strong case falling to about 0 from day 3). Measured on seed 100014: +0.108,
##   +0.072, +0.049, +0.053, +0.049.
extends SceneTree

const S = preload("res://tools/agency_scenarios.gd")
const Connections = preload("res://workshop/connections.gd")
const CaseLift = preload("res://game/case_lift.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const GameBoard = preload("res://game/game_board.gd")
const Caches = preload("res://workshop/caches.gd")

const NPCS = 10
const DEALS = 3
const SEARCH = 40
const LAST_DAY = 5
const BADGES = ["strong", "moderate"]

var today: Dictionary = {}  # seed -> today's move by day, from the layer-off run
var checks: int = 0
var fails: int = 0
var owed: Dictionary = {}  # day -> listeners the 0.4 floor was checked over (lift on)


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
	while used < DEALS and s < Seeds.SEEDS_FROM + SEARCH:
		if _deal(s):
			used += 1
		s += 1
	check(used > 0, "found at least one deal with a Strong or Moderate case")
	if S.lift_on():
		for day in range(3, LAST_DAY + 1):
			check(int(owed.get(day, 0)) > 0, "day %d: found a listener who hadn't already come to the case's level" % day)
	print("Agency S2 (days 1-%d, lift %s): %d deals, %d checks, %d failures" % [LAST_DAY, S.lift_on(), used, checks, fails])


func _deal(seed_v: int) -> bool:
	var moved: Array = []
	moved.resize(LAST_DAY)
	var rows: Array = []
	rows.resize(LAST_DAY)
	var plain: Array = range(LAST_DAY).map(func(_i): return {})  # the same days, the case ungraded
	var info: Dictionary = {}
	# The last day first: it's the replay most likely to lose the target to a night kill.
	for k in [LAST_DAY] + range(1, LAST_DAY):
		var r = _replay(seed_v, k)
		if r == null:
			return false
		moved[k - 1] = r.mean
		rows[k - 1] = r.rows
		info = r
	print("  seed %d: target %s, badge %s; mean change by day %s" % [seed_v, info.target, info.badge,
		str(moved.map(func(x): return snappedf(x, 0.0001)))])
	if not S.lift_on():
		today[seed_v] = moved.duplicate()
	elif today.has(seed_v):
		for i in moved.size():
			check(moved[i] >= today[seed_v][i] - 0.005, "seed %d: day %d moves at least as much as today's judge (%+.4f vs %+.4f)" % [seed_v, i + 1, moved[i], today[seed_v][i]])
	for i in moved.size():
		if S.lift_on():
			check(moved[i] >= -0.005, "seed %d: day %d doesn't move listeners backward (%+.4f)" % [seed_v, i + 1, moved[i]])
			if i >= 2:
				# The same listeners, and only those the case still has something to bring (see the header).
				var ids: Array = rows[i].keys().filter(func(l): return rows[0].has(l) and rows[0][l].shift > 0.01 and rows[i][l].susp_before < rows[0][l].susp_after)
				if ids.is_empty():
					print("    day %d: every listener had already come to the case's level" % (i + 1))
					continue
				owed[i + 1] = int(owed.get(i + 1, 0)) + ids.size()
				var now: float = S.mean(ids.map(func(l): return float(rows[i][l].shift)))
				var first: float = S.mean(ids.map(func(l): return float(rows[0][l].shift)))
				print("    day %d: %s move %+.4f, against %+.4f on day 1" % [i + 1, ", ".join(PackedStringArray(ids)), now, first])
				var added: Array = []
				for d in [0, i]:
					if plain[d].is_empty():
						var u = _replay(seed_v, d + 1, true)
						check(u != null, "seed %d day %d: the ungraded replay fits" % [seed_v, d + 1])
						if u == null:
							return true
						plain[d] = u.rows
					added.append(S.mean(ids.map(func(l): return float(rows[d][l].shift) - float(plain[d][l].shift))))
				print("      of that, the badge adds %+.4f, against %+.4f on day 1" % [added[1], added[0]])
				check(added[0] > 0.01, "seed %d: the badge adds something on day 1 (%+.4f)" % [seed_v, added[0]])
				check(added[1] >= 0.4 * added[0], "seed %d: day %d keeps at least 0.4 of what the badge added on day 1 (%+.4f vs %+.4f)" % [seed_v, i + 1, added[1], added[0]])
				check(now >= 0.4 * first - 0.005, "seed %d: day %d keeps at least 0.4 of day 1's move for %s (%+.4f vs %+.4f)" % [seed_v, i + 1, str(ids), now, first])
		else:
			check(moved[i] >= -0.01, "seed %d: day %d doesn't move listeners backward (%+.4f)" % [seed_v, i + 1, moved[i]])
			check(moved[i] <= moved[0] + 0.01, "seed %d: day %d moves no more than day 1 (%+.4f vs %+.4f)" % [seed_v, i + 1, moved[i], moved[0]])
	return true


## One replay: the holder goes public, the case is filed, executions are held, the deal is played to
## day k's meeting and the case presented. {mean, target, badge, rows (S.present's, by listener)}, or
## null when the deal doesn't fit. ungraded: the case is presented with no badge, so it gets no lift
## (a control the game can't produce: the player's case is always graded).
func _replay(seed_v: int, k: int, ungraded: bool = false):
	Caches.clear_all()
	var g = Seeds.play_to_meeting(seed_v, 1, NPCS)
	if g == null:
		return null
	var holder = S.confidant(g)
	if holder == null:
		return null
	var before: Dictionary = S.board_ids(g)
	var facts: Array = []
	MindMeeting._go_public(g.w, holder, [], facts, true)
	GameBoard._facts(g, facts)
	var told: Array = S.new_cards(g, before)
	if told.is_empty():
		return null
	var c: Dictionary = S.told_case(g, told, 2, [holder.id])
	if c.is_empty() or c.ids.size() < 2:
		return null
	var ids: Array = S.strengthen(g, c.ids, c.target)
	if ids.size() < 4:
		return null
	var filed: Dictionary = S.file_case(g, ids, c.target)
	if int(filed.num) <= 0:
		return null
	var badge: String = S.badge(g, filed.compiled)
	if not (badge in BADGES):
		if k == LAST_DAY:
			print("  (seed %d: the case is %s)" % [seed_v, badge])
		return null
	if k > 1:
		S.hold_executions(g, range(1, k))
		if not S.advance_to_meeting(g, k):
			print("  (seed %d: the game ended before day %d)" % [seed_v, k])
			return null
	if not g.w.by_id[c.target].alive:
		print("  (seed %d: %s died before day %d, %s)" % [seed_v, c.target, k, g.w.by_id[c.target].death_cause])
		return null
	var lids: Array = S.listeners(g, [holder.id, c.target])
	if lids.is_empty():
		return null
	if ungraded:
		# The grade the presentation will look up (CaseLift.presentation_cat's key), set to none.
		var card: Dictionary = g.board[int(filed.num) - 1]
		CaseLift.clear_cache()
		CaseLift.presentation_cat(g, card)
		for key in CaseLift._cache:
			CaseLift._cache[key] = ""
	var r: Dictionary = S.present(g, filed.num, c.target, lids)
	if ungraded:
		CaseLift.clear_cache()
	return {"mean": S.mean(lids.map(func(l): return float(r[l].shift))), "target": c.target, "badge": badge, "rows": r}
