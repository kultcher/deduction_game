## Agency scenario 2 (Michael, Dec 15): the same public Seer + Surveyor pair, presented on day 1,
## 2, 3 or 4 (day 5 dropped: the target was dead by then in 3 of the first 3 deals that fit). Organic deal, controlled timing: at the day-1 meeting the real Seer and Surveyor
## (good, sober) go public with their own first-night readings through the meeting's own path
## (MindMeeting._go_public; the timing is the suite's, the readings are the game's), and the player
## files a two-card case on someone the told readings support (S.told_case: it leads with the told
## cards that bear on them, then the next board card on them). The two readings rarely both
## support one person (none of the first 15 deals), so the case needs only one of them. Each presentation day is its own replay
## of the deal (deterministic from the seed), played passively from that meeting to day k's.
## Measured: the mean change in good listeners' suspicion of the target (not the two holders).
##   today: the cards are public and held, so a presentation on any day moves about nothing
##   (|mean| <= 0.02)
##   under the lift, for a case that lifts (Weak or above): it lifts its cited cards and brings them
##   back to mind, so a later day moves listeners at least as much as day 1 (day k >= day 1 - 0.005),
##   and never backward (each day's mean >= -0.005). A Negligible case doesn't lift; it's held to
##   today's band (|mean| <= 0.02). (Every deal found in the first 30 so far is Negligible.)
extends SceneTree

const S = preload("res://tools/agency_scenarios.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const GameBoard = preload("res://game/game_board.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const Caches = preload("res://workshop/caches.gd")

const NPCS = 10
const DEALS = 3
const SEARCH = 30
const LAST_DAY = 4

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + label)


## A deal with a Seer and a Surveyor and no Poisoner, so both readings are sound.
func _make():
	var sc = ScriptDef.default_script()
	sc.forced = ["seer", "surveyor"]
	sc.minions.erase("poisoner")
	return sc


func _init() -> void:
	var used: int = 0
	var s: int = Seeds.SEEDS_FROM
	while used < DEALS and s < Seeds.SEEDS_FROM + SEARCH:
		if _deal(s):
			used += 1
		s += 1
	check(used > 0, "found at least one deal")
	print("Agency S2 (days 1-%d, lift %s): %d deals, %d checks, %d failures" % [LAST_DAY, S.lift_on(), used, checks, fails])
	quit(1 if fails else 0)


func _deal(seed_v: int) -> bool:
	var moved: Array = []
	moved.resize(LAST_DAY)
	var info: Dictionary = {}
	# The last day first: it's the replay most likely to lose someone the case needs.
	for k in [LAST_DAY] + range(1, LAST_DAY):
		var r = _replay(seed_v, k)
		if r == null:
			return false
		moved[k - 1] = r.mean
		info = r
	print("  seed %d: target %s, badge %s; mean change by day %s" % [seed_v, info.target, info.badge,
		str(moved.map(func(x): return snappedf(x, 0.0001)))])
	for i in moved.size():
		if S.lift_on() and info.badge in ["weak", "moderate", "strong"]:
			check(moved[i] >= -0.005, "seed %d: day %d doesn't move listeners backward (%+.4f)" % [seed_v, i + 1, moved[i]])
			check(moved[i] >= moved[0] - 0.005, "seed %d: day %d moves at least as much as day 1 (%+.4f vs %+.4f)" % [seed_v, i + 1, moved[i], moved[0]])
		else:
			check(absf(moved[i]) <= 0.02, "seed %d: day %d moves about nothing (%+.4f)" % [seed_v, i + 1, moved[i]])
	return true


## One replay: go public at the day-1 meeting, file the case, play to day k's meeting, present.
## {mean, target, badge}, or null when the deal doesn't fit (cast, or someone needed has died).
func _replay(seed_v: int, k: int):
	Caches.clear_all()
	var g = Seeds.play_to_meeting(seed_v, 1, NPCS, _make())
	if g == null:
		return null
	var holders: Array = []
	for role in ["seer", "surveyor"]:
		var h = g.w.living_with_role(role)
		if h != null and not h.is_evil() and not h.gift_broken() and not h.info_log.is_empty():
			holders.append(h)
	if holders.is_empty():
		return null
	var before: Dictionary = S.board_ids(g)
	var facts: Array = []
	for h in holders:
		MindMeeting._go_public(g.w, h, [], facts, true)
	GameBoard._facts(g, facts)
	var told: Array = S.new_cards(g, before)
	var hid: Array = holders.map(func(h): return h.id)
	var c: Dictionary = S.told_case(g, told, 2, hid)
	if c.is_empty() or c.ids.size() < 2:
		return null
	var filed: Dictionary = S.file_case(g, c.ids, c.target)
	if int(filed.num) <= 0:
		return null
	if k > 1 and not S.advance_to_meeting(g, k):
		return null
	# The holders may have died by then (the Demon takes a public Seer in most deals); their cards
	# stand. The target must live.
	if not g.w.by_id[c.target].alive:
		return null
	var lids: Array = S.listeners(g, hid + [c.target])
	if lids.is_empty():
		return null
	var r: Dictionary = S.present(g, filed.num, c.target, lids)
	var d: Array = lids.map(func(l): return float(r[l].shift))
	return {"mean": S.mean(d), "target": c.target, "badge": S.badge(g, filed.compiled)}
