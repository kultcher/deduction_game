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
##   today: a later day moves listeners no more than day 1 (day k <= day 1 + 0.01). Moving
##   backward is printed. (Measured: a Strong case's public cards still move the town +0.037 on days 1-2,
##   about nothing from day 3; seed 100014.)
##   under the lift: at least as much as today's judge on the same deal and day (when today's
##   judge finds the deal too, with the same person accused: play differs between the two rules, and can change
##   whom), over the listeners who are in both games that day and whom the case still has something to bring in both
##   (_why_out, below): by day 5 of seed 100029 Jory was dead in one game and Merritt in the other, and what each had been
##   told differed (Lantern, Jan 1, on #1737). A day with nobody left to compare is printed, and at least one later day
##   must have someone; never backward (>= -0.005), and from day 3 on at least 0.4 of day 1's move,
##   compared over the same listeners: those alive on both days who haven't already come to the case's
##   level by themselves (their suspicion before it on day k is below where day 1's telling left them).
##   Someone who already put the cards together is owed no move: seed 100014 day 4, lian holds every
##   card that weighs anything in their own core, and the case adds nothing. Until Dec 22 this
##   compared the whole town's averages, over six listeners on day 1 and two or three by day 4, and
##   #1209 (a changed day-2 meeting) turned day 4 over at 0.34. Only listeners day 1's telling really
##   moved (by more than 0.01) count, and each of days 3, 4 and 5 must have one somewhere in the
##   cohort, or that day went unchecked and the suite fails: widen the search then, don't drop the day.
##   A badge lifts the whole bundle a cited card sits in, all of a night's evidence with it, and stays that way
##   (Michael, Dec 24). By day 3 a listener holds more in those bundles, some of it speaking for the accused, and the
##   badge lifts that too. So each listener's day-1 move is counted at what the bundles are worth to them on day k
##   against day 1 (_worth, never more than day 1's), and one to whom they've come to speak for the accused is owed
##   nothing. Seed 100068, before: Merrin's fell to half, Constance's to a twentieth, and both floors failed.
##   Three kinds of listener count neither here nor in "never backward" (Seneschal, Dec 24; _why_out): one who knows for
##   certain that the accused is good (proof, not a suspicion of zero: Michael, Dec 24), one day 1's telling didn't move, and
##   one already past the case's level, as above. Each is printed with how far they moved, and each day from 2 on must have
##   someone left. So is a fourth (Lantern, Dec 29, as test_agency_s2b_reminder has had since Dec 19): someone to whom the case's cards, weighed
##   together, say less against the accused that day than they do apart (its stored push is below zero): two that Edda being evil explains at once
##   are worth less than their sum, and the case takes off what was counted twice (seed 100029). Seed 100058, day 3, on the Clerk's branch: lian -0.48.
##   Moves are of suspicion as it's held, which can go below nothing. Read as zero there, a case that moved jory from -0.39 to -0.33 on day 4
##   of that town looked like one that did nothing.
##   The two 0.4 floors also leave out whoever had already put the case's cards together, before it was presented (_together; Lantern, Dec 26):
##   every cited card that weighs anything to them sits in their core, so the case itself has nothing to add, whatever their suspicion. Lian is
##   one above, found by their suspicion alone; in seed 100105 Constance and Hollis are others, below the case's level because the walks clear
##   the accused. "Never backward" still counts them.
##   The badge's own share is checked too, over the same listeners: each day is replayed with the case
##   presented ungraded (no lift), and what the badge adds must also keep 0.4 of what it added on
##   day 1. The case's own push can hold the first floor up by itself: with the lift switched off on
##   day 5 alone, greta still kept half of day 1's move (Claude review of #1251, Dec 22).
##   Someone whose push is below zero by no more than 0.05 still counts for that share, and for covering the day, though not for the first floor or
##   "never backward" (Lantern, Jan 1; #1747): what the badge adds doesn't depend on what the cards say together. Seed 100058, day 4: once the
##   Psychologist's bluff changed what's said there, Lian's -0.01 left the day with nobody, and none of some 450 deals searched from 100001 on covered it. For the
##   first floor they stay out: seed 100056, day 3, Edda at -0.01 was moved on day 1 as much by the cards together as by the badge.
##   The acting layer weakens nothing on day k (the presentation refreshes the cited cards, and
##   the lift fades from the day the case is stored, day k); the residual decline is the judge's:
##   by then the listener holds more cards and the same ones add less (Lantern, Dec 16; today's arm
##   shows it, a Strong case falling to about 0 from day 3). Measured on seed 100014: +0.108,
##   +0.072, +0.049, +0.053, +0.049.
## Two deals further on fail "a later day moves listeners no more than day 1", under today's judge only (Dec 29; Lantern: no
##   fault in play, the case hardly moved anyone on day 1, which leaves that check nothing to measure against). 100162: day 2
##   +0.0118, day 1 -0.0039. 100165: days 3 to 5 +0.0170, +0.0219 and +0.0491, day 1 +0.0005. Under the lift 100162 passed;
##   100165 wasn't run. Read this before widening the search.
## And once people came out on days of their own (#1751; Jan 1, deals 100001 to 100480 searched), more that fail:
##   Under today's judge only, which the game never uses, and not traced: 100088, 100150, 100408 and 100424, each on "moves no more than day 1".
##   Under the lift, "never backward": 100441 on days 4 and 5, 100462 on days 3 and 5, and 100093 on day 5 until #1737 changed its play. The
##   badge lifted what speaks for the accused, in the night's evidence the case cites from, as well as what speaks against them. It no longer
##   does (Michael, Jan 1; Connections.lift_spared), and both pass that now.
##   100462 still can't be used: by day 3 its case's badge is Negligible, which the badge's 0.4 floor can't measure. 100441 passes throughout.
extends SceneTree

const S = preload("res://tools/agency_scenarios.gd")
const Connections = preload("res://workshop/connections.gd")
const CaseLift = preload("res://game/case_lift.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Mind = preload("res://sim/mind.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const GameBoard = preload("res://game/game_board.gd")
const Caches = preload("res://workshop/caches.gd")

const NPCS = 10
const DEALS = 3
## Deals that fitted, found with the search below, under each rule. Tried first; where play has since changed one, or they no longer cover
## every day or give a comparison with today's judge, the search goes on from the start, which took a quarter of the suite's time once the
## Night Watch switch (#1642) had put two of them out of date (Dec 29), and again half of it, past CI's limit on a slow machine, once the Clerk's
## lead had changed 100502 (Dec 30). Once people came out on days of their own (#1751), 100029 and 100056 no longer fitted either. Under the
## first rule 100093 comes first: it gives the comparison, on every day, and each late day a listener. A run that goes on to other towns prints
## them: put those that fit here.
const FOUND = {true: [100093, 100104, 100055], false: [100093, 100121]}
const SEARCH = 160
const LAST_DAY = 5
const SLIGHT = 0.05  # how far below zero the case's push on someone may be for the badge's floor still to count them
const BADGES = ["strong", "moderate"]

var today: Dictionary = {}  # seed -> {moved: today's move by day, target}, under today's judge
var tried: Dictionary = {}  # seeds today's judge has played, fitting or not
var compared: int = 0  # deals where both rules had the same case
var compared_later: int = 0  # and the later days of those with a listener to compare
var skipped: int = 0  # and those where they accused different people
var checks: int = 0
var fails: int = 0
var owed: Dictionary = {}  # day -> listeners the 0.4 floor was checked over (lift on)
var onward: Dictionary = {}  # day -> listeners the "never backward" check was made over (lift on)


var same_case: int = 0  # later days, under today's judge, on which what the case cites weighed about what it did on day 1


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + label)


func _init() -> void:
	# With the acting layer on; today's judge, with it off, has a suite of its own (test_agency_s2_days_today.gd), as together they came close to CI's
	# limit for one suite (Bailiff, Dec 29). It's still played here, on the first deal, for the comparison (Connections.acting_layer, restored after).
	_layer(_lift())
	_run()
	Connections.acting_layer = true
	quit(1 if fails else 0)


## Which rule this suite is about.
func _lift() -> bool:
	return true


func _layer(on: bool) -> void:
	Connections.acting_layer = on
	Caches.clear_all()
	CaseLift.clear_cache()


func _run() -> void:
	var used: int = 0
	var found: Array = FOUND[S.lift_on()]
	var seeds: Array = found + range(Seeds.SEEDS_FROM, Seeds.SEEDS_FROM + SEARCH).filter(func(x): return not x in found)
	for k in seeds.size():
		# Once the found deals are played, on only for what they left out: a deal at all, and a listener for each late day.
		if k >= found.size() and used > 0 and (used >= DEALS or not S.lift_on()) and _covered():
			break
		# Still no deal both rules share: play this one under today's judge first, so that it can be compared.
		if S.lift_on() and compared == 0 and not tried.has(seeds[k]):
			_layer(false)
			_deal(seeds[k])
			_layer(true)
		if _deal(seeds[k]):
			used += 1
	check(used > 0, "found at least one deal with a Strong or Moderate case")
	if S.lift_on():
		print("  compared with today's judge: %d deals; skipped, as the accused differs: %d" % [compared, skipped])
		check(compared > 0, "found a deal where today's judge met the same case")
		check(compared_later > 0, "found a later day with a listener to compare with today's judge (%d)" % compared_later)
		for day in range(2, LAST_DAY + 1):
			check(int(onward.get(day, 0)) > 0, "day %d: found a listener the case shouldn't move backward" % day)
		for day in range(3, LAST_DAY + 1):
			check(int(owed.get(day, 0)) > 0, "day %d: found a listener who hadn't already come to the case's level" % day)
	else:
		check(same_case > 0, "found a later day on which it was still the same case (%d)" % same_case)
	print("Agency S2 (days 1-%d, lift %s): %d deals, %d checks, %d failures" % [LAST_DAY, S.lift_on(), used, checks, fails])


## Under the lift: a deal to compare with today's judge, and a listener for each late day.
func _covered() -> bool:
	return not S.lift_on() or compared > 0 and range(3, LAST_DAY + 1).all(func(d): return int(owed.get(d, 0)) > 0)


## Whether day `i` (0 the first) leaves the case anything to bring this listener (see the header): not someone already
## who knows for certain that the accused is good (no possible town has them evil), whom no case should move, nor someone it had nothing to bring on day 1 either, nor someone
## who suspects them past where day 1's telling left them.
func _open(rows: Array, i: int, l: String) -> bool:
	return i == 0 or _why_out(rows, i, l) == ""


## Why this listener counts in none of a later day's checks, or "".
func _why_out(rows: Array, i: int, l: String, slight: float = 0.0) -> String:
	if bool(rows[i][l].proved):
		return "knows for certain that the accused is good"
	if not rows[0].has(l) or rows[0][l].shift <= 0.01:
		return "day 1's telling didn't move them either"
	if rows[i][l].push < -slight:
		return "weighed together, the case's cards say less against the accused than they do apart, %+.2f" % rows[i][l].push
	return "already past the case's level" if rows[i][l].susp_before >= rows[0][l].susp_after else ""


## Never backward, over those the case has something to bring (Seneschal, Dec 24). Returns them. Anyone left out is printed
## with how far they moved: in seed 100106, day 4, Fenwick, the Surveyor, falls from 70% to 48% on Isolde, who claims his
## gift. He was as sure on day 1, so the case moved him by nothing then. The known cause isn't the case but a false role
## counted twice, as her claim and as her reading, until the case makes him put the two together (proposed for the
## backlog, Dec 24).
func _backward(seed_v: int, i: int, rows: Array) -> Array:
	var on: Array = rows[i].keys().filter(func(l): return _open(rows, i, l))
	for l in rows[i]:
		if not l in on:
			print("    day %d: %s left out of \"never backward\" (%s), moved %+.4f from %.4f" % [i + 1, l,
				_why_out(rows, i, l), rows[i][l].shift, rows[i][l].susp_before])
	if not on.is_empty():
		var gone: float = S.mean(on.map(func(l): return float(rows[i][l].shift)))
		if S.lift_on():
			check(gone >= -0.005, "seed %d: day %d doesn't move listeners backward (%+.4f over %d)" % [seed_v, i + 1, gone, on.size()])
		else:
			# Printed, not checked: nobody has played today's judge without the lift since Dec 16 (Seneschal, Dec 24).
			for l in on.filter(func(x): return float(rows[i][x].shift) < 0.0):
				print("    day %d: without the lift, %s moves backward, %+.4f from %.4f" % [i + 1, l, rows[i][l].shift, rows[i][l].susp_before])
	return on


func _deal(seed_v: int) -> bool:
	var moved: Array = []
	moved.resize(LAST_DAY)
	var rows: Array = []
	rows.resize(LAST_DAY)
	var plain: Array = range(LAST_DAY).map(func(_i): return {})  # the same days, the case ungraded
	var info: Dictionary = {}
	if not S.lift_on():
		tried[seed_v] = true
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
		today[seed_v] = {"moved": moved.duplicate(), "target": info.target, "rows": rows.duplicate()}
	elif today.has(seed_v) and today[seed_v].target != info.target:
		skipped += 1
		print("    not compared with today's judge: under it the player's case was against %s" % today[seed_v].target)
	elif today.has(seed_v):
		compared += 1
		for i in moved.size():
			var theirs: Array = today[seed_v].rows
			var both: Array = rows[i].keys().filter(func(l): return theirs[i].has(l) and _open(rows, i, l) and _open(theirs, i, l))
			if both.is_empty():
				print("    day %d: nobody to compare with today's judge, as no listener is in both games with something left for the case to bring (town %+.4f vs %+.4f)" % [i + 1, moved[i], today[seed_v].moved[i]])
				continue
			compared_later += int(i > 0)
			var ours: float = S.mean(both.map(func(l): return float(rows[i][l].shift)))
			var old: float = S.mean(both.map(func(l): return float(theirs[i][l].shift)))
			print("    day %d: %s move %+.4f, against %+.4f under today's judge" % [i + 1, ", ".join(PackedStringArray(both)), ours, old])
			check(ours >= old - 0.005, "seed %d: day %d moves at least as much as today's judge (%+.4f vs %+.4f, over %d)" % [seed_v, i + 1, ours, old, both.size()])
	for i in moved.size():
		if S.lift_on():
			var on: Array = _backward(seed_v, i, rows)
			onward[i + 1] = int(onward.get(i + 1, 0)) + on.size()
			if i >= 2:
				# The same listeners, and only those the case still has something to bring (see the header).
				# With them, for the badge's floor alone and for covering the day: anyone left out only because the cards say a hair less together
				# than apart. What the badge adds doesn't depend on that (Lantern, Jan 1; #1747).
				var near: Array = rows[i].keys().filter(func(l): return _why_out(rows, i, l, SLIGHT) == "")
				var ids: Array = near.filter(func(l): return not rows[i][l].together)
				for l in near:
					if not l in ids:
						print("    day %d: %s had already put the case's cards together, moved %+.4f from %.4f" % [i + 1, l, rows[i][l].shift, rows[i][l].susp_before])
				# What the cited evidence is worth to each of them that day, against day 1 (see the header).
				var worth: Dictionary = {}
				for l in ids:
					worth[l] = clampf(float(rows[i][l].worth) / float(rows[0][l].worth), 0.0, 1.0) if float(rows[0][l].worth) > 0.0 else 0.0
					print("    day %d: to %s the cited evidence is worth %+.2f, against %+.2f on day 1" % [i + 1, l, rows[i][l].worth, rows[0][l].worth])
				ids = ids.filter(func(l): return worth[l] > 0.0)
				if ids.is_empty():
					print("    day %d: every listener had already come to the case's level, had put its cards together, or holds what it cites as speaking for the accused" % (i + 1))
					continue
				owed[i + 1] = int(owed.get(i + 1, 0)) + ids.size()
				var whole: Array = ids.filter(func(l): return l in on)  # the overall floor's: nobody below zero, however slightly
				var now: float = S.mean(whole.map(func(l): return float(rows[i][l].shift)))
				var first: float = S.mean(whole.map(func(l): return float(rows[0][l].shift) * float(worth[l])))
				if not whole.is_empty():
					print("    day %d: %s move %+.4f, against %+.4f on day 1, at that worth" % [i + 1, ", ".join(PackedStringArray(whole)), now, first])
				var added: Array = []
				var raw: float = 0.0  # what the badge adds on day 1, before it's scaled to day k's worth
				for d in [0, i]:
					if plain[d].is_empty():
						var u = _replay(seed_v, d + 1, true)
						check(u != null, "seed %d day %d: the ungraded replay fits" % [seed_v, d + 1])
						if u == null:
							return true
						plain[d] = u.rows
					if d == 0:
						raw = S.mean(ids.map(func(l): return float(rows[0][l].shift) - float(plain[0][l].shift)))
					added.append(S.mean(ids.map(func(l): return (float(rows[d][l].shift) - float(plain[d][l].shift)) * (float(worth[l]) if d == 0 else 1.0))))
				print("    day %d: the badge adds %+.4f for %s, against %+.4f on day 1 (%+.4f before scaling to that worth)" % [i + 1, added[1], ", ".join(PackedStringArray(ids)), added[0], raw])
				# The unscaled figure (Lantern, Dec 29): this only shows that the badge did something on day 1, so that the floor below
				# has something to hold. Scaled, it fails wherever the evidence has faded: seed 100129, Kiran on day 4, 0.0041.
				check(raw > 0.01, "seed %d: the badge adds something on day 1 (%+.4f)" % [seed_v, raw])
				check(added[1] >= 0.4 * added[0], "seed %d: day %d keeps at least 0.4 of what the badge added on day 1 (%+.4f vs %+.4f)" % [seed_v, i + 1, added[1], added[0]])
				if not whole.is_empty():
					check(now >= 0.4 * first - 0.005, "seed %d: day %d keeps at least 0.4 of day 1's move for %s (%+.4f vs %+.4f)" % [seed_v, i + 1, str(whole), now, first])
		else:
			_backward(seed_v, i, rows)
			# Over those it still has something to bring, on both days, as for the floors above (_together; Lantern, Dec 29). Someone who had already put
			# its cards together can still move, as hearing it changes what else they weigh with them: seed 100105, day 3, Fenwick sets aside a clue
			# for the accused and rises 0.08 (0.16 before #1654), while the case's own push on them is nothing.
			var fresh: Array = rows[i].keys().filter(func(l): return rows[0].has(l) and not rows[i][l].together)
			if i > 0 and fresh.is_empty():
				print("    day %d: not held to day 1's move, as every listener had already put the case's cards together (%+.4f vs %+.4f)" % [i + 1, moved[i], moved[0]])
				continue
			# Only while it's still the same case: where what it cites has come to weigh over half as much again, day 1's move is no longer what it's
			# worth (Lantern, Dec 29; as in test_agency_s6_repeat). Seed 100105, day 3: worth 1.49 to them on average, from 0.64, and it brought Fenwick round.
			# Weighed over the same listeners whose moves are compared, or it answers for other people (Lantern, Dec 31): seed 100029, day 5, once the
			# Storyteller chose the Psychologist's pairs (#1730). Another person was alive by then, and to the two compared it had grown from 1.07 to
			# 1.64, which the third, Jory, hid: having put its cards together already, Jory found it worth less.
			var then: float = S.mean(fresh.map(func(l): return float(rows[0][l].worth)))
			var since: float = S.mean(fresh.map(func(l): return float(rows[i][l].worth)))
			if since > 1.5 * maxf(then, 0.0):
				print("    day %d: not held to day 1's move, as what the case cites is worth %.2f to them, from %.2f (%+.4f vs %+.4f)" % [i + 1, since, then, moved[i], moved[0]])
			elif i > 0:
				same_case += 1
				var late: float = S.mean(fresh.map(func(l): return float(rows[i][l].shift)))
				var early: float = S.mean(fresh.map(func(l): return float(rows[0][l].shift)))
				check(late <= early + 0.01, "seed %d: day %d moves no more than day 1 (%+.4f vs %+.4f, over %d)" % [seed_v, i + 1, late, early, fresh.size()])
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
	# Everyone takes in what the meeting has said so far, as each speaker does before their turn, or it's counted as the case's doing (Lantern,
	# Jan 1): seed 100441, day 5, where somebody had just cited readings that speak for the accused, and half of the fall was that.
	# Weighed afresh, not only flushed: a clue cited in an accusation is brought back to everyone's mind, and nobody is queued to weigh it (Jan 1).
	for l in lids:
		g._workshop_evaluations.erase(l + ":good")
		Mind.refresh_beliefs(g.w, g.w.by_id[l], " (before the case)")
	if ungraded:
		# The grade the presentation will look up (CaseLift.presentation_cat's key), set to none.
		var card: Dictionary = g.board[int(filed.num) - 1]
		CaseLift.clear_cache()
		CaseLift.presentation_cat(g, card)
		for key in CaseLift._cache:
			CaseLift._cache[key] = ""
	# Proof only, not a suspicion of zero: that's also where one far below its start is cut off (Michael, Dec 24; seed 100065).
	var proved: Dictionary = {}
	var together: Dictionary = {}
	for l in lids:
		together[l] = _together(g, l, c.target, ids)
		proved[l] = float(_connections(g, l).get("posterior", {}).get(c.target, 1.0)) <= 0.0
	var was: Dictionary = {}
	for l in lids:
		was[l] = float(g.w.by_id[l].suspicion.get(c.target, 0.0))
	var r: Dictionary = S.present(g, filed.num, c.target, lids)
	if ungraded:
		CaseLift.clear_cache()
	for l in lids:
		r[l]["worth"] = _worth(g, l, c.target, ids)
		r[l]["proved"] = proved[l]
		r[l]["together"] = together[l]
		# As it is, below nothing too: someone who has come to clear the accused still hears the case, though what they'd vote on stays at zero.
		r[l].shift = float(g.w.by_id[l].suspicion.get(c.target, 0.0)) - float(was[l])
		r[l]["push"] = _case_push(g, l, filed.num, c.target)
	return {"mean": S.mean(lids.map(func(l): return float(r[l].shift))), "target": c.target, "badge": badge, "rows": r}


## The stored push on `target` (log-odds) that filed case `num` gives `lid`, as in test_agency_s2b_reminder.
func _case_push(g, lid: String, num: int, target: String) -> float:
	for e in _connections(g, lid).get("cases", {}).get("entries", []):
		if str(e.get("key", "")) == "case:%d" % num:
			return float(e.get("lean", {}).get(target, 0.0))
	return 0.0


## What the bundles of evidence the case cites from are worth to `lid` against `target`, in log-odds: what its badge lifts.
func _worth(g, lid: String, target: String, ids: Array) -> float:
	var items: Array = _connections(g, lid).get("items", [])
	return items.filter(func(it): return it.cards.any(func(c): return c in ids)).reduce(func(sum, it): return sum + float(it.lean.get(target, 0.0)), 0.0)


## Whether `lid` already weighs together, in their core, every card the case cites that bears on `target`. Asked before it's presented.
func _together(g, lid: String, target: String, ids: Array) -> bool:
	var cx: Dictionary = _connections(g, lid)
	var core: Array = cx.get("core", {}).get("members", []) + cx.get("core", {}).get("seed", [])
	var cited: Array = cx.get("items", []).filter(func(it): return it.cards.any(func(c): return c in ids) and absf(float(it.lean.get(target, 0.0))) >= 0.02)
	return not cited.is_empty() and cited.all(func(it): return it.key in core)


## What `lid` last made of everything it holds (Connections.evaluate's result).
func _connections(g, lid: String) -> Dictionary:
	return g._workshop_evaluations.get(lid + ":good", {}).get("proposal", {}).get("connections", {})
