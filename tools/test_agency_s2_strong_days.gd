## Agency scenario 2, engineered (Seneschal, Dec 16: the organic version only finds Negligible cases,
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
##   today: the cards are public and held, so a presentation on any day moves little (|mean| <= 0.03)
##   under the lift: a Strong or Moderate case lands at about the same level on any day: each later
##   day moves listeners at least half as much as day 1, and never backward (>= -0.005)
extends SceneTree

const S = preload("res://tools/agency_scenarios.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const GameBoard = preload("res://game/game_board.gd")
const Caches = preload("res://workshop/caches.gd")

const NPCS = 10
const DEALS = 3
const SEARCH = 40
const LAST_DAY = 5
const BADGES = ["strong", "moderate"]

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
	while used < DEALS and s < Seeds.SEEDS_FROM + SEARCH:
		if _deal(s):
			used += 1
		s += 1
	check(used > 0, "found at least one deal with a Strong or Moderate case")
	print("Agency S2 engineered (days 1-%d, lift %s): %d deals, %d checks, %d failures" % [LAST_DAY, S.lift_on(), used, checks, fails])
	quit(1 if fails else 0)


func _deal(seed_v: int) -> bool:
	var moved: Array = []
	moved.resize(LAST_DAY)
	var info: Dictionary = {}
	# The last day first: it's the replay most likely to lose the target to a night kill.
	for k in [LAST_DAY] + range(1, LAST_DAY):
		var r = _replay(seed_v, k)
		if r == null:
			return false
		moved[k - 1] = r.mean
		info = r
	print("  seed %d: target %s, badge %s; mean change by day %s" % [seed_v, info.target, info.badge,
		str(moved.map(func(x): return snappedf(x, 0.0001)))])
	for i in moved.size():
		if S.lift_on():
			check(moved[i] >= -0.005, "seed %d: day %d doesn't move listeners backward (%+.4f)" % [seed_v, i + 1, moved[i]])
			check(moved[i] >= 0.5 * moved[0] - 0.005, "seed %d: day %d lands at least half as hard as day 1 (%+.4f vs %+.4f)" % [seed_v, i + 1, moved[i], moved[0]])
		else:
			check(absf(moved[i]) <= 0.03, "seed %d: day %d moves little (%+.4f)" % [seed_v, i + 1, moved[i]])
	return true


## One replay: the holder goes public, the case is filed, executions are held, the deal is played to
## day k's meeting and the case presented. {mean, target, badge}, or null when the deal doesn't fit.
func _replay(seed_v: int, k: int):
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
	var r: Dictionary = S.present(g, filed.num, c.target, lids)
	return {"mean": S.mean(lids.map(func(l): return float(r[l].shift))), "target": c.target, "badge": badge}
