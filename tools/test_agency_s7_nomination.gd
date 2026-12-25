## Agency scenario 7 (Michael, Dec 15): an NPC nomination cites cards, then the player presents
## them; variant: the player presents the same cards plus one more. It also shows Q2: today a
## nomination isn't graded; under the coming rule it is, by the Test juror on the nominator's claim
## (game/case_lift.gd's nomination grading; Michael, Dec 15).
## Inorganic, by design: at the day-1 meeting a private gift holder (S.confidant) goes public with
## their readings through the meeting's own path (MindMeeting._go_public), and the player builds a
## two-card case around them (S.told_case). The holder's nomination is staged, citing exactly
## those cards: the nomination's two effects on listeners are called directly
## (MindNomination.recall_cited, which brings the cited cards back to everyone's mind, and
## remember_nomination, which stores the cited case with every listener), without the vote, so
## no one is executed and the cited set is the suite's choice. The holder is the cards' real
## source, so the nomination is one they could make.
## Three arms, each its own copy of the deal (deterministic from the seed):
##   - "present": the player presents the case, with no nomination;
##   - "nominated": the holder nominates citing the cards, then the player presents the same case;
##   - "plus one": the same nomination, then the player presents the case plus the board card that
##     strengthens it most (S.strengthen's first card).
## Measured: the mean change in good listeners' suspicion of the target (not the holder) from the
## player's presentation alone, and from before the nomination to after the presentation.
##   today and under the lift: once a nomination has put the cards, presenting the same ones hits
##   no harder than presenting them fresh (nominated <= present + 0.005), and adding a strengthening
##   card hits no softer than the same cards alone (plus one >= nominated - 0.005)
extends SceneTree

const S = preload("res://tools/agency_scenarios.gd")
const Connections = preload("res://workshop/connections.gd")
const CaseLift = preload("res://game/case_lift.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const MindNomination = preload("res://sim/mind_nomination.gd")
const GameBoard = preload("res://game/game_board.gd")
const Caches = preload("res://workshop/caches.gd")

const NPCS = 10
const DEALS = 3
const SEARCH = 40
const TOL = 0.005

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
	while used < DEALS and s < Seeds.SEEDS_FROM + SEARCH:
		if _deal(s):
			used += 1
		s += 1
	check(used > 0, "found at least one deal")
	print("Agency S7 (nomination then presentation, lift %s): %d deals, %d checks, %d failures" % [S.lift_on(), used, checks, fails])


func _deal(seed_v: int) -> bool:
	var out: Dictionary = {}
	for arm in ["plus one", "present", "nominated"]:
		var r = _arm(seed_v, arm)
		if r == null:
			return false
		out[arm] = r
	print("  seed %d: target %s, badge %s (plus one: %s); presentation alone: present %+.4f, nominated %+.4f, plus one %+.4f; with the nomination: nominated %+.4f, plus one %+.4f" % [
		seed_v, out.present.target, out.present.badge, out["plus one"].badge,
		out.present.pres, out.nominated.pres, out["plus one"].pres, out.nominated.total, out["plus one"].total])
	check(out.nominated.pres <= out.present.pres + TOL, "seed %d: after the nomination, the same cards hit no harder than fresh (%+.4f vs %+.4f)" % [seed_v, out.nominated.pres, out.present.pres])
	check(out["plus one"].pres >= out.nominated.pres - TOL, "seed %d: a strengthening card hits no softer than the cards alone (%+.4f vs %+.4f)" % [seed_v, out["plus one"].pres, out.nominated.pres])
	return true


## One copy of the deal for one arm: {pres, total, badge, target}, or null when the deal doesn't fit.
func _arm(seed_v: int, arm: String):
	Caches.clear_all()
	var g = Seeds.play_to_meeting(seed_v, 1, NPCS)
	if g == null:
		return null
	var holder = S.confidant(g)
	if holder == null:
		return null
	var before_ids: Dictionary = S.board_ids(g)
	var facts: Array = []
	MindMeeting._go_public(g.w, holder, [], facts, true)
	GameBoard._facts(g, facts)
	var told: Array = S.new_cards(g, before_ids)
	if told.is_empty():
		return null
	var c: Dictionary = S.told_case(g, told, 2, [holder.id])
	if c.is_empty() or c.ids.size() < 2:
		return null
	var ids: Array = c.ids
	if arm == "plus one":
		var more: Array = S.strengthen(g, c.ids, c.target)
		if more.size() < 3:
			return null
		ids = more.slice(0, 3)
	var lids: Array = S.listeners(g, [holder.id, c.target])
	if lids.is_empty():
		return null
	# Beliefs refresh at once (not queued for the meeting's flush), so the nomination's effect is
	# settled before the presentation is measured. The same in every arm.
	g.w.defer_beliefs = false
	var start: Dictionary = S.snapshot(g, c.target, lids)
	if arm != "present":
		# The staged nomination (inorganic: see the header).
		var cited: Array = MindNomination.recall_cited(g.w, holder, c.target, [], c.ids)
		MindNomination.remember_nomination(g.w, holder, c.target, cited)
	var filed: Dictionary = S.file_case(g, ids, c.target)
	if int(filed.num) <= 0:
		return null
	var r: Dictionary = S.present(g, filed.num, c.target, lids)
	var pres: float = S.mean(lids.map(func(l): return float(r[l].shift)))
	var total: float = S.mean(lids.map(func(l): return float(r[l].susp_after) - float(start[l].susp)))
	return {"pres": pres, "total": total, "badge": S.badge(g, filed.compiled), "target": c.target}
