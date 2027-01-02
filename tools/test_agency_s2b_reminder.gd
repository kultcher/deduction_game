## Agency scenario 2b (Lantern's question, Dec 16, after round 9): can a Strong case made only of
## cards a listener already holds carry them over the vote line from 0.05-0.15 below it?
## Inorganic, by design (Michael: inorganic setups are fine where a situation is hard to find in
## play; Seneschal and Lantern, Dec 16: hold executions):
##   - the case is made first, as in scenario 4: at the day-1 meeting a private gift holder confides
##     their readings (S.confide), the player builds a two-card case around them and strengthens it
##     with the two board cards that raise it most (S.strengthen), and presents it at that meeting,
##     so the town hears every card. (No Strong case arose organically: in the first 12 deals played
##     to day 3, the strongest the board's public cards made was Weak or Negligible.)
##   - executions are held from that meeting until the reminder (S.hold_executions: no NPC
##     nominates). A Strong or Moderate case got its target hanged before day 3 in every such deal
##     but one otherwise, whether told at the meeting or in private talks. Night kills still
##     happen, and attention, the lift and the stored case still fade as in play.
##   - the deal is played passively to the reminder's meeting, and the player files the same cards
##     as a new case and presents it again: for anyone who holds every cited card by then, a pure
##     reminder. Two copies of each deal: the reminder on day 2 (Lantern's check) and on day 3.
## The setup search is on the day-1 case's badge (Strong or Moderate: Strong turned up in 1 of the
## first 19 deals), never on how anyone reacts. Each deal reports its badge.
## Measured for each good listener holding every cited card at the reminder: suspicion of the
## target and the projected vote margin before and after; listeners starting 0.05-0.15 below the
## line are reported in full.
##   today: a pure reminder moves about nothing (each holder's shift within 0.03; a case whose badge decayed can nudge someone back a little: -0.023 on
##   seed 100010), or else it restores what the case's own push on them has lost to its fade, up or down: it goes the same way, and no further (in
##   log-odds: the push after the reminder less the first telling's push just before it, within 0.05). A reminder counted afresh on top of the first
##   telling fails. Seed 100014 day 2, lian: push -0.64, shift -0.039, once #1209 changed that deal's day-2 meeting (Dec 22). Falls only until Jan 1.
##   under the lift: no holder moves backward (shift >= -0.005) unless the case's own cards, as
##   that holder weighs them, lean away from its target (its stored push on the target is below
##   zero; Lantern, Dec 19). Presenting it again restores that push from its fade, so such a
##   holder can step back a little: seed 100030 day 3, merrin -0.020 (the push on agnes -0.06,
##   back to -0.14 when presented again; the badge had faded from Moderate to Weak). Those are
##   reported, not asserted. The same goes for a cited card the holder weighs together with others that clear the target: hearing it again
##   brings all of them back to mind, so they may step back by as much as that, and no more (seed 100058 day 2, lian -0.012: the case cites one
##   of the night's accounts that clear merrin; Lantern, Dec 29). How many near the line are carried is reported, not asserted (the
##   question this answers)
extends SceneTree

const S = preload("res://tools/agency_scenarios.gd")
const Connections = preload("res://workshop/connections.gd")
const CaseLift = preload("res://game/case_lift.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Caches = preload("res://workshop/caches.gd")

const NPCS = 10
const REMIND_DAYS = [2, 3]
const DEALS = 3
## Wide, since a case this good is rare: with the acting layer on, only one town of the first 40 had one, and none once #1624 changed what an evil Rumormonger
## says. It stops at DEALS towns, three of them by the 130th (#1633).
const SEARCH = 160
const NEAR = [-0.15, -0.05]
const BADGES = ["strong", "moderate"]

var checks: int = 0
var fails: int = 0
var near: Dictionary = {}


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
		var any: bool = false
		for day in REMIND_DAYS:
			if _copy(s, day):
				any = true
			elif day == REMIND_DAYS[0]:
				break  # the deal doesn't fit; skip its later copy
		if any:
			used += 1
		s += 1
	check(used > 0, "found at least one deal with a Strong or Moderate case")
	for day in REMIND_DAYS:
		var t: Array = near.get(day, [0, 0])
		print("Reminder on day %d, near the line (0.05-0.15 below): %d listeners, %d carried" % [day, t[0], t[1]])
	print("Agency S2b (pure reminder, lift %s): %d deals, %d checks, %d failures" % [S.lift_on(), used, checks, fails])


func _copy(seed_v: int, day: int) -> bool:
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
	S.present(g, first.num, c.target, S.listeners(g, [holder.id, c.target]))
	S.hold_executions(g, range(1, day))
	if not S.advance_to_meeting(g, day):
		print("  (seed %d: the game ended before day %d)" % [seed_v, day])
		return false
	if not g.w.by_id[c.target].alive:
		print("  (seed %d: %s died before day %d, %s)" % [seed_v, c.target, day, g.w.by_id[c.target].death_cause])
		return false
	var again: Dictionary = S.file_case(g, ids, c.target)
	if int(again.num) <= 0:
		return false
	var badge: String = S.badge(g, again.compiled)
	var holders: Array = S.listeners(g, [holder.id, c.target]).filter(func(l): return ids.all(func(id): return S.held_by(g, [l], str(id)) == 1))
	if holders.is_empty():
		print("  (seed %d: no listener holds every card on day %d)" % [seed_v, day])
		return false
	var faded: Dictionary = {}  # each holder's push from the day-1 telling, as it stands before the reminder
	var dimmed: Dictionary = {}  # and what the cited cards weigh on the target outside the case, before it brings them back to mind
	for l in holders:
		faded[l] = _case_push(g, l, first.num, c.target)
		dimmed[l] = _cited_lean(g, l, ids, c.target)
	var was: Dictionary = {}  # each holder's chance that the target is evil, as the judge has it
	for l in holders:
		was[l] = _chance(g, l, c.target)
	var r: Dictionary = S.present(g, again.num, c.target, holders)
	print("  seed %d, reminder on day %d: target %s, badge %s on day 1, %s now; %d listeners hold every card" % [seed_v, day, c.target, badge1, badge, holders.size()])
	var t: Array = near.get(day, [0, 0])
	for l in holders:
		var row: Dictionary = r[l]
		var mb = row.margin_before
		if mb != null and float(mb) >= NEAR[0] and float(mb) <= NEAR[1]:
			t[0] += 1
			if row.flip:
				t[1] += 1
			print("    near: %s margin %+.3f -> %+.3f, suspicion %.3f -> %.3f, %s (%s)" % [l, float(mb), float(row.margin_after), row.susp_before, row.susp_after,
				"carried" if row.flip else "not carried", row.stance])
		var push: float = _case_push(g, l, again.num, c.target)
		if S.lift_on():
			if push < 0.0:
				print("    %s: the case's own push on %s is %+.3f for them; shift %+.4f (reported)" % [l, c.target, push, row.shift])
			elif _cited_lean(g, l, ids, c.target) < float(dimmed[l]) and row.shift < -0.005:
				# A cited card is weighed with others that clear the target, and hearing it again brings all of that back to mind.
				var fresh: float = _cited_lean(g, l, ids, c.target) - float(dimmed[l]) + push - float(faded[l])
				var went: float = _log_odds(_chance(g, l, c.target)) - _log_odds(was[l])
				print("    %s: the cited cards, back in mind, weigh %+.3f more on %s with the case's push; shift %+.4f, %+.3f in log-odds" % [l, fresh, c.target, row.shift, went])
				check(went >= fresh - 0.05, "seed %d day %d: a reminder moves %s back no more than what it brings back to mind (%+.3f vs %+.3f)" % [seed_v, day, l, went, fresh])
			else:
				check(row.shift >= -0.005, "seed %d day %d: %s doesn't move backward (%+.4f; case push %+.3f)" % [seed_v, day, l, row.shift, push])
		elif absf(row.shift) > 0.03:
			# Presenting it again restores what the case's push on them has lost to its fade, either way, and no more (Lantern's Dec 19 rule, in
			# today's arm; for a rise too since Jan 1, on #1771: seed 100034 day 3, odette, +0.26 of +0.32).
			var moved: float = _log_odds(_chance(g, l, c.target)) - _log_odds(was[l])
			var restored: float = push - float(faded[l])
			print("    %s: the case's own push on %s is %+.3f for them, %+.3f before the reminder; shift %+.4f, %+.3f in log-odds" % [l, c.target, push, faded[l], row.shift, moved])
			check(moved * restored > 0.0 and absf(moved) <= absf(restored) + 0.05, "seed %d day %d: a reminder moves %s no more than the push it restores, and the same way (%+.3f vs %+.3f)" % [seed_v, day, l, moved, restored])
	near[day] = t
	return true


## What the cards `ids` weigh on `target` (log-odds) for listener `lid` outside any case, with whatever each is weighed together with.
func _cited_lean(g, lid: String, ids: Array, target: String) -> float:
	var cx: Dictionary = g._workshop_evaluations.get(lid + ":good", {}).get("proposal", {}).get("connections", {})
	return cx.get("items", []).filter(func(it): return it.cards.any(func(id): return id in ids)).reduce(func(sum, it): return sum + float(it.lean.get(target, 0.0)), 0.0)


## How likely `lid` holds it that `target` is evil, by the judge. Suspicion itself is a score counted up from where they started, not a chance (Lantern, on #1771).
func _chance(g, lid: String, target: String) -> float:
	return float(g._workshop_evaluations.get(lid + ":good", {}).get("proposal", {}).get("connections", {}).get("posterior", {}).get(target, 0.0))


static func _log_odds(p: float) -> float:
	var q: float = clampf(p, 0.0001, 0.9999)
	return log(q / (1.0 - q))


## The stored push on `target` (log-odds) that filed case `num` gives listener `lid` at its latest
## refresh (Connections.cases' entry for "case:<num>"), or 0.0 when it isn't stored.
func _case_push(g, lid: String, num: int, target: String) -> float:
	var cx: Dictionary = g._workshop_evaluations.get(lid + ":good", {}).get("proposal", {}).get("connections", {})
	for e in cx.get("cases", {}).get("entries", []):
		if str(e.get("key", "")) == "case:%d" % num:
			return float(e.get("lean", {}).get(target, 0.0))
	return 0.0
