## What becomes of a case's card picks when the case changes, and when a Scion has risen (game/card_picks.gd; Astra's review of #1477, Dec 26).
##   - A card taken out, or an answer cleared, takes what it earned or cost with it. Put back, it's worth what it was.
##   - An answer added or changed on cards already heard is worth nothing.
##   - A Diviner's Minion is one as the gift means it: a Scion until it rises, and not after.
##   godot --headless --path . --script res://tools/test_card_picks_kept.gd
## On playtest 84166's Day 2 and 3 boards (Dorian is the Demon, Agnes the Scion), and a dealt town with a Diviner and a Scion.
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Canvas = preload("res://workshop/canvas_model.gd")
const Solver = preload("res://workshop/solver.gd")
const History = preload("res://workshop/live_history.gd")
const Picks = preload("res://game/card_picks.gd")
const Mind = preload("res://sim/mind.gd")
const GP = preload("res://game/game_presentation.gd")
const Tuning = preload("res://sim/tuning.gd")
const Profiler = preload("res://workshop/profiler.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	_changed(true)
	_changed(false)
	_part_of_one()
	_limit("evil")
	_limit("good")
	_limit("minion")
	await _taken_back()
	await _private_first()
	_renamed()
	await _told_again()
	_same_wait()
	_risen_truth()
	_risen_worlds()
	print("\n%d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)

func _town(day: String):
	return Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_%s.town" % day)).g

func _card(view: Dictionary, source: String, role: String) -> String:
	return view.cards.filter(func(c): return c.source == source and c.role == role and c.kind == "report")[0].id

func _file(g, target: String, cards: Array, calls: Dictionary, revises: int = 0, type: String = "evil") -> int:
	var m = Canvas.new(Live.view(g))
	m.contradiction_links = true
	var root: String = m.add_premise(target, type, Vector2.ZERO)
	for id in cards:
		m.connect_cards("e:" + id, root)
	var value: Dictionary = m.compile(root)
	value.reading_challenges = calls
	return Live.file(g, value, revises)

## A Lying call on Agnes's made-up Surveyor reading (right) or Lian's honest Rumormonger one (wrong), in a case with one more card.
func _changed(right: bool) -> void:
	var g = _town("day2")
	var w = g.w
	var view: Dictionary = Live.view(g)
	var surv: String = _card(view, "agnes", "surveyor")
	var rumour: String = _card(view, "lian", "rumormonger")
	var who: String = "agnes" if right else "lian"
	var called: String = surv if right else rumour
	var other: String = rumour if right else surv
	var lie: Dictionary = {called: {"mode": "lying"}}
	var what: String = "bonus" if right else "penalty"
	var ears: Array = w.living_good().filter(func(n): return n.id != who)
	for n in ears:
		Mind.refresh_beliefs(w, n, "")
	var moved: Dictionary = {}
	for n in ears:
		moved[n.id] = [0.2, 0.6]  # injected: what the case did to them, so that a penalty has something to undo
	var put := func(cards: Array, calls: Dictionary, revises: int) -> int:
		var n: int = _file(g, who, cards, calls, revises)
		Picks.heard(g, ears, g.board[n - 1], moved if g.pick_scores.is_empty() else {})
		return n
	var held := func() -> Array: return ears.map(func(n): return Picks.held_push(n, who, int(w.day)))
	var first: int = put.call([called, other], lie, 0)
	var score: float = g.pick_scores[first].score
	var was: Array = held.call()
	check((score > 0.1 if right else score < -0.03) and was.any(func(x): return absf(x) > 0.001), "%s: a Lying call scores %.2f" % [what, score])
	var out: int = put.call([other], {}, first)
	check(g.pick_scores[out].score == 0.0 and held.call().all(func(x): return x == 0.0), "%s: taken out with its card, it's gone" % what)
	var back: int = put.call([called, other], lie, out)
	check(is_equal_approx(g.pick_scores[back].score, score) and range(ears.size()).all(func(i): return absf(held.call()[i] - was[i]) < 0.02), "%s: put back, it's worth what it was" % what)
	var blank: int = put.call([called, other], {}, back)
	check(g.pick_scores[blank].score == 0.0 and held.call().all(func(x): return x == 0.0), "%s: cleared on the card, it's gone" % what)
	var changed: int = put.call([called, other], {called: {"mode": "delusional"}}, blank)
	check(g.pick_scores[changed].score == 0.0 and g.pick_scores[changed].picks.is_empty() and held.call().all(func(x): return x == 0.0), "%s: changed on the same cards, it's worth nothing" % what)
	var again: int = put.call([called, other], lie, changed)
	check(is_equal_approx(g.pick_scores[again].score, score), "%s: and the first answer again is worth what it was" % what)
	was = held.call()
	put.call([other], {}, 0)
	check(held.call() == was, "%s: a separate case that earns nothing leaves it in place" % what)
	put.call([called], lie, 0)
	check(range(ears.size()).all(func(i): return absf(held.call()[i] - was[i]) < 0.02), "%s: told by a second case, it's still felt once" % what)

## One thing said on several cards, with some of them taken out: what's left is worth what it would have been by itself, then.
func _part_of_one() -> void:
	var g = _town("day3")
	var view: Dictionary = Live.view(g)
	var lamps: Array = view.cards.filter(func(c): return c.source == "dorian" and c.role == "lamplighter" and c.kind == "report").map(func(c): return c.id)
	var board: Dictionary = Picks.board_odds(g, view, "dorian")
	var value := func(cards: Array) -> Dictionary:
		var calls: Dictionary = {}
		for id in cards:
			calls[id] = {"mode": "lying"}
		return {"cards": cards, "answers": {}, "reading_challenges": calls, "conclusion": {"type": "evil", "target": "dorian", "at": view.alignment_epoch}}
	var all: Dictionary = Picks.score(g, value.call(lamps), board)
	g.pick_scores[1] = all
	var some: Array = lamps.slice(0, 1)
	var alone: Dictionary = Picks.score(g, value.call(some), board)
	var kept: Dictionary = Picks._kept(g, value.call(some), [1])
	check(all.picks.size() == 1 and kept.picks.size() == 1 and is_equal_approx(kept.picks[0].p, alone.picks[0].p) and is_equal_approx(kept.score, alone.score),
		"one of three lies kept is worth what it was alone (%.3f; all three, %.3f)" % [kept.score, all.score])
	# Injected: one of the three wasn't a lie after all.
	all.judged[0].parts[2].right = false
	check(not Picks._kept(g, value.call(lamps), [1]).picks[0].right and Picks._kept(g, value.call(lamps.slice(0, 2)), [1]).picks[0].right, "with the wrong one taken out, the rest are right")
	# The same person's lies, judged in two cases, then put in one.
	g.pick_scores = {1: Picks.score(g, value.call(lamps.slice(0, 1)), board), 2: Picks.score(g, value.call(lamps.slice(1)), board)}
	check(Picks._kept(g, value.call(lamps), [1, 2]).picks.size() == 1, "judged apart and put together, they're still one pick")

## A new case about the same person takes over only the picks it repeats, and adds its own (Michael, Dec 26: "Keep the rest"). Each is
## heard by the town as in play, on scores injected by _worth.
func _told_again() -> void:
	var g = _town("day2")
	var w = g.w
	var view: Dictionary = Live.view(g)
	var one: String = _card(view, "lian", "rumormonger")
	var two: String = _card(view, "agnes", "surveyor")
	var three: String = view.cards.filter(func(c): return c.kind == "report" and not c.id in [one, two])[0].id
	var n = g.w.by_id.fenwick
	var start := func() -> void:
		n.case_merit = {}
		g.case_moved = {}
		g.pick_scores = {}
		Mind.refresh_beliefs(w, n, "")
	var told := func(cards: Array, worths: Dictionary, moves: float, revises: int = 0) -> int:
		var c: int = _file(g, "agnes", cards, {}, revises)
		g.pick_scores[c] = {"score": 0.0, "picks": worths.keys().map(func(k): return {"key": k, "worth": worths[k]}), "answered": true, "judged": []}
		var s: float = 0.4
		Picks.heard(g, [n], g.board[c - 1], {n.id: [s, 1.0 / (1.0 + exp(-moves - Picks._log_odds(s)))]})
		return c
	var held := func(day: int = -2) -> float: return snappedf(Picks.held_push(n, "agnes", int(w.day) if day == -2 else day), 0.001)

	start.call()
	var a: int = told.call([one, two], {"p": 0.3, "q": 0.2}, 0.0)
	check(held.call() == 0.25, "two right picks push by what they're worth (%.2f)" % held.call())
	var b: int = told.call([one], {"p": 0.3}, 0.0)
	check(held.call() == 0.25, "a new case that repeats one of them leaves the rest, and counts it once (%.2f)" % held.call())
	told.call([three], {"r": 0.4}, 0.0)
	check(held.call() == 0.45, "one that shares none adds its own (%.2f)" % held.call())
	told.call([three, one], {"s": 0.4}, 0.0)
	check(held.call() == 0.5, "but never past one full push (%.2f)" % held.call())
	check(held.call(int(w.day) + 1) == 0.25, "and it fades from there by the day (%.2f)" % held.call(int(w.day) + 1))
	start.call()
	a = told.call([one, two], {"p": 0.3, "q": 0.2}, 0.0)
	b = told.call([one], {"p": 0.3}, 0.0)
	told.call([two], {"q": 0.2}, 0.0, a)
	check(held.call() == 0.25, "a revision takes its old version out, and what another case still tells stays (%.2f)" % held.call())
	GP.workshop_retract(g, b, n.id)
	check(held.call() == 0.1, "until that one is taken back (%.2f)" % held.call())

	# Costs: only the ground its own case won, and none of it twice. Ground large enough not to matter, then small.
	start.call()
	a = told.call([one, two], {"p": -0.4, "q": 0.2}, 5.0)
	check(held.call() == -0.1, "a wrong pick and a right one are set against each other (%.2f)" % held.call())
	b = told.call([one, three], {"p": -0.4}, 0.0)
	check(held.call() == -0.1, "a new case with a new card doesn't charge the wrong one again, or drop it (%.2f)" % held.call())
	told.call([one, two], {"p": -0.4, "q": 0.2}, 0.0, a)
	check(held.call() == -0.1, "nor does revising the first (%.2f)" % held.call())
	start.call()
	told.call([one], {"p": 0.9}, 0.0)
	told.call([two], {"q": 0.9}, 0.0)
	told.call([three], {"r": -0.4}, 5.0)
	check(held.call() == 0.3, "a wrong pick costs something even over two cases' full bonus (%.2f)" % held.call())
	told.call([one, three], {"s": -0.9}, 5.0)
	told.call([two, three], {"t": -0.9}, 5.0)
	check(held.call() == 0.0, "and all the costs together take off one full push at most (%.2f)" % held.call())
	start.call()
	told.call([one, two], {"blank": 0.0}, 5.0)
	told.call([one], {"p": -0.8}, 0.0)
	check(held.call() == 0.0, "a wrong pick doesn't undo ground another case won (%.2f)" % held.call())
	start.call()
	var s0: float = Picks._log_odds(Mind.susp(n, "agnes"))
	told.call([one, two], {"p": -0.8}, 0.06)
	told.call([one, two], {"q": -0.8}, 0.0)
	var lost: float = s0 - Picks._log_odds(Mind.susp(n, "agnes"))
	check(lost > 0.03 and lost < 0.08, "nor is the same ground undone by two (0.06 won, %.3f undone)" % lost)

	# The same thing said on different cards is one judgement, wrong if either is (stand-in review of #1496).
	start.call()
	a = told.call([one], {"liar": -0.4}, 5.0)
	b = told.call([two], {"liar": 0.6}, 0.0)
	check(held.call() == -0.2, "a right call in a second case doesn't wipe a wrong one in the first (%.2f)" % held.call())
	GP.workshop_retract(g, a, n.id)
	check(held.call() == 0.3, "until the first is taken back (%.2f)" % held.call())
	start.call()
	told.call([one], {"liar": 0.6}, 0.0)
	told.call([two], {"liar": -0.4}, 5.0)
	check(held.call() == -0.2, "and a wrong one after a right one undoes its own case's ground (%.2f)" % held.call())

	# Taken back, a case leaves its ground to whichever still tell its wrong picks (Codex on #1496).
	start.call()
	a = told.call([one, two], {"right": 0.4, "wrong": -0.4, "worse": -0.8}, 1.0)
	told.call([one], {"right": 0.4}, 0.0)
	b = told.call([two], {"wrong": -0.4}, 0.0)
	var worse: int = told.call([two], {"worse": -0.8}, 0.0)
	GP.workshop_retract(g, a, n.id)
	var ground := func(c: int) -> float: return g.case_moved[c][n.id][0]
	check(ground.call(b) > 0.1 and is_equal_approx(ground.call(worse), 2.0 * ground.call(b)), "a case taken back leaves its ground to those that still tell its wrong picks, not the right one (%.2f and %.2f)" % [ground.call(b), ground.call(worse)])

	# How close the limit comes, over ground of every size, for a good listener and an evil one's good self.
	var past: Array = []
	var evil = w.living().filter(func(m): return m.is_evil() and m.id != "agnes")[0]
	Mind.shadow_eval(w, evil, func(_s): return null)
	for who in [n, evil]:
		var mind = who.shadow if who.is_evil() else who
		for won in [0.05, 0.2, 0.4, 0.6, 1.0]:
			who.case_merit = {}
			mind.case_merit = {}
			g.case_moved = {}
			g.pick_scores = {}
			Mind.refresh_beliefs(w, mind, "")
			var stood: float = Picks._log_odds(Mind.susp(mind, "agnes"))
			var c: int = _file(g, "agnes", [one, two], {})
			g.pick_scores[c] = {"score": -1.0, "picks": [{"key": "p", "worth": -1.0}], "answered": true, "judged": []}
			for again in range(2):
				Picks.heard(g, [who], g.board[c - 1], {who.id: [0.4, 1.0 / (1.0 + exp(-won - Picks._log_odds(0.4)))]} if again == 0 else {})
				past.append(snappedf(stood - Picks._log_odds(Mind.susp(mind, "agnes")) - won, 0.001))
	check(past.max() < 0.02 and past[0] > -0.03 and past[2] > -0.06, "a wrong pick stops at what the case won, and stays there when it's put again (past it by %s)" % [past])

	# The wrong picks of two cases put in a third, by the real scoring.
	start.call()
	var calls: Dictionary = {two: {"mode": "impaired"}}
	for cards in [[two], [two, one]]:
		var c: int = _file(g, "agnes", cards, calls)
		await GP.hear_town(g, [n], g.board[c - 1], Tuning.Workshop.VENUE_MULTS.meeting, "meeting")
	check(n.case_merit.get("agnes", {"told": {}}).told.size() <= 1, "really scored, one call told by two cases is one pick")

## What the picks were worth mustn't show in the wait: every settling has something to work out, whether they earned, cost, or cost
## nothing for want of ground, and however the case is told (stand-in review of #1496).
func _same_wait() -> void:
	var g = _town("day2")
	var w = g.w
	var view: Dictionary = Live.view(g)
	var cards: Array = [_card(view, "lian", "rumormonger"), _card(view, "agnes", "surveyor")]
	var ears: Array = w.living_good()
	for n in ears:
		Mind.refresh_beliefs(w, n, "")
	var idle: Dictionary = {}
	for kind in [["right", 0.8, 0.0], ["wrong", -0.8, 2.0], ["wrong, with no ground", -0.8, 0.0], ["worth nothing", 0.0, 0.0]]:
		for n in ears:
			n.case_merit = {}
			Mind.refresh_beliefs(w, n, "")
		g.case_moved = {}
		var gains: Dictionary = {}
		for n in ears:
			gains[n.id] = [0.2, 0.2 + 0.2 * kind[2]]
		var first: int = _file(g, "agnes", cards, {})
		var second: int = _file(g, "agnes", cards, {}, first)
		for c in [first, second]:
			g.pick_scores[c] = {"score": kind[1], "picks": [{"key": "x", "worth": kind[1]}] if c == first else [], "answered": c == first, "judged": []}
		for step in [["first", first], ["put again", first], ["revised without it", second]]:
			Profiler.start()
			Picks.heard(g, ears, g.board[step[1] - 1], gains if step[0] == "first" else {})
			var counts: Dictionary = Profiler.finish().counters
			var hits: int = counts.keys().filter(func(k): return k.ends_with("union_cache_hit")).reduce(func(t, k): return t + int(counts[k]), 0)
			var worked: int = counts.keys().filter(func(k): return k.ends_with("union_cache_miss")).reduce(func(t, k): return t + int(counts[k]), 0)
			idle["%s, %s" % [kind[0], step[0]]] = [hits, worked]
	check(idle.values().all(func(x): return x == idle.values()[0]) and idle.values()[0][1] > 0, "every hearing takes the same work [idle, worked]: %s" % [idle])

## Injected: every pick of case `n` judged now, but worth `score` in all.
func _strong(g, n: int, score: float) -> void:
	var picks: Array = Picks.picks_of(g, Live.view(g), g.board[n - 1].workshop_case)
	var judged: Dictionary = {"table": {[1.0]: [-score, -score * 0.95], [0.0]: [1.0 + score, 0.0]}, "parts": picks.map(func(p): return {"card": p.card, "key": p.key, "fact": Picks._fact(p), "says": p.says, "right": false})}
	g.pick_scores[n] = Picks._sum([{"judged": judged, "at": [0], "right": false}]).merged({"judged": [judged], "answered": true}, true)

## A penalty undoes what the case did, so evidence taken back out no longer counts toward it (finding 3).
func _limit(between: String) -> void:
	var g = _town("day2")
	var view: Dictionary = Live.view(g)
	var rumour: String = _card(view, "lian", "rumormonger")
	var surv: String = _card(view, "agnes", "surveyor")
	for n in g.w.living_good():
		Mind.refresh_beliefs(g.w, n, "")
	# Whoever most of them are unsure of, so there's room to move.
	var open_to := func(id: String) -> Array: return g.w.living_good().filter(func(n): return n.id != id and Mind.susp(n, id) > 0.15 and Mind.susp(n, id) < 0.85)
	var by_doubt: Array = g.w.living().map(func(n): return n.id)
	by_doubt.sort_custom(func(x, y): return open_to.call(x).size() > open_to.call(y).size())
	var who: String = by_doubt[0]
	var ears: Array = open_to.call(who)
	var prior: int = 0
	var done: Dictionary = {}
	# Injected: what each version did to them, by the review's own numbers.
	for step in [["evil", [rumour, surv], true, [0.2, 0.6]], [between, [surv], false, [0.6, 0.2]], ["evil", [rumour], true, [0.2, 0.21]]]:
		var n: int = _file(g, who, step[1], {rumour: {"mode": "lying"}} if step[2] else {}, prior, step[0])
		if prior == 0:
			_strong(g, n, -0.9)
		var moved: Dictionary = {}
		for l in ears:
			moved[l.id] = step[3]
		var before: Array = ears.map(func(l): return Picks._log_odds(Mind.susp(l, who)))
		Picks.heard(g, ears, g.board[n - 1], moved)
		done[step[3][1]] = range(ears.size()).map(func(i): return before[i] - Picks._log_odds(Mind.susp(ears[i], who)))
		prior = n
	check(done[0.6].max() > 0.1 and done[0.21].max() > 0.02 and done[0.21].max() < 0.07, "a wrong pick put back undoes only what the case now does, after a version that says %s (%.2f, then %.2f)" % [between, done[0.6].max(), done[0.21].max()])

## Taken back in public, a case no longer counts as having moved anyone, and an identical one still standing takes on what's left.
func _taken_back() -> void:
	for twin in [false, true]:
		var t: Array = _news()
		var g = t[0]
		var id: String = t[1]
		var n = t[2]
		var s0: float = Picks._log_odds(Mind.susp(n, "agnes"))
		var cases: Array = []
		for i in range(2 if twin else 1):
			cases.append(_file(g, "agnes", [id], {id: {"mode": "delusional"}}))
			_strong(g, cases[-1], -0.9)
			await GP.hear_town(g, [n], g.board[cases[-1] - 1], Tuning.Workshop.VENUE_MULTS.meeting, "meeting")
		var cost: float = Picks.held_push(n, "agnes", int(g.w.day))
		check(cost < -0.2 and GP.workshop_withdraw_public(g, cases[0]) == "" and not g.case_moved[cases[0]].has(n.id), "a case is told%s, then the first is taken back (%.2f)" % [" twice" if twin else "", cost])
		var left: float = Picks.held_push(n, "agnes", int(g.w.day))
		check(left < 0.6 * cost if twin else left == 0.0, "its wrong pick %s (%.2f, and %.2f of the ground left)" % ["still costs, through the second" if twin else "goes with it", left, Picks._log_odds(Mind.susp(n, "agnes")) - s0])

## [The Day 2 town, a card, Fenwick]: the card is news to Fenwick, and makes a case against Agnes. Injected: a reading only the player has,
## by someone who holds the gift.
func _news() -> Array:
	var g = _town("day2")
	preload("res://game/game_board.gd").add_card(g, {"kind": "info", "role": "archivist", "source": "kiran", "subject": [], "day": 0, "phase": 3,
		"data": {"pair": ["agnes", "edda"], "role": "scion"}, "text": "One of Agnes and Edda is the Scion."})
	var id: String = Live.view(g).cards.filter(func(c): return c.kind == "report" and c.source == "kiran" and "edda" in c.data.get("pair", []))[0].id
	Mind.refresh_beliefs(g.w, g.w.by_id.fenwick, "")
	return [g, id, g.w.by_id.fenwick]

## Shown to someone in private first, a wrong pick still undoes what the case did to them (stand-in review of #1493). Someone the case
## really moves: Fenwick, who hasn't heard the reading it rests on.
func _private_first() -> void:
	var undone: Array = []
	var won: Array = []
	for how in ["public", "private", "private, blank, then revised"]:
		var t: Array = _news()
		var g = t[0]
		var id: String = t[1]
		var n = t[2]
		var w = g.w
		var s0: float = Picks._log_odds(Mind.susp(n, "agnes"))
		var number: int = 0
		var wrong: Dictionary = {id: {"mode": "delusional"}}
		if how != "public":
			number = _file(g, "agnes", [id], wrong if how == "private" else {})
			g.state = "talk"
			g.talk_with = n
			g.questions_left = 3
			g.command("convince %d" % number)
			g.state = "meeting"  # not "bye": on this frozen board that starts a round of the meeting, with beliefs held over
			g.talk_with = null
			check(g.case_moved.get(number, {}).has(n.id), "shown in private, what the case did to them is kept")
		if how != "private":
			number = _file(g, "agnes", [id], wrong, number)
		_strong(g, number, -0.9)
		await GP.hear_town(g, [n], g.board[number - 1], Tuning.Workshop.VENUE_MULTS.meeting, "meeting")
		var after: float = Picks._log_odds(Mind.susp(n, "agnes"))
		var kept: Dictionary = n.case_merit
		n.case_merit = {}
		Mind.refresh_beliefs(w, n, "")
		var without: float = Picks._log_odds(Mind.susp(n, "agnes"))
		n.case_merit = kept
		won.append(snappedf(without - s0, 0.01))
		undone.append(snappedf(without - after, 0.01))
	check(won.min() > 0.05 and undone[0] > 0.04, "the case moves them, and a wrong pick undoes some of it (won %s, undone %s)" % [won, undone])
	check(range(3).all(func(i): return undone[i] <= won[i] + 0.03 and absf(undone[i] - undone[0]) < 0.35 * undone[0]), "as much when they were shown it in private first, blank or not")

## A reading's id changes when its source comes out; the pick on it is still the same one (finding 7).
func _renamed() -> void:
	var g = _town("day2")
	var view: Dictionary = Live.view(g)
	var id: String = _card(view, "agnes", "surveyor")
	var value := func(as_id: String) -> Dictionary: return {"cards": [as_id], "answers": {}, "reading_challenges": {as_id: {"mode": "lying"}}}
	var before: Array = Picks.picks_of(g, view, value.call(id))
	var number: int = Live.supports(g, {"cards": [id]}).numbers[0]
	g.board[number - 1]["alias_ids"] = ["as it was unnamed"]  # as GameBoard keeps the unnamed card's
	var after: Array = Picks.picks_of(g, Live.view(g), value.call("as it was unnamed"))
	check(before.size() == 1 and after.size() == 1 and before[0].key == after[0].key, "a pick is known again after its card's id changes")

## The Demon hanged on the second day and a dealt Scion rising after them, by the game's own hanging.
func _risen_truth() -> void:
	var script := func():
		var s = ScriptDef.default_script()
		s.town = s.town.map(func(r): return "diviner" if r == "dowser" else r)
		s.minions = ["scion", "poisoner"]
		s.forced = ["diviner"]
		return s
	# Setup only: a dealt Scion with another Minion beside it.
	var f: Dictionary = Seeds.search_deal(func(g):
		var sc = g.w.living_with_role("scion")
		var other: Array = g.w.npcs.filter(func(n): return n.id in g.w.initial_minion_ids and n.role != "scion")
		return {} if sc == null or other.is_empty() or sc.gift_broken() else {"scion": sc.id, "other": other[0].id}, 10, Seeds.SEEDS_FROM, Seeds.SEEDS_COUNT, script)
	check(not f.is_empty(), "a town with a Scion and another Minion")
	if f.is_empty():
		return
	var w = f.g.w
	var good: Array = w.living_good().map(func(n): return n.id)
	var demon: String = w.demon_id
	var right := func(role: String, day: int, phase: String, data: Dictionary, who: String, marked: Array = []):
		var got: Dictionary = Picks._answer(w, {"kind": "report", "role": role, "source": good[0], "data": data, "observed_at": {"day": day, "phase": phase}}, {"positive": [who], "marked": marked})
		return null if got.is_empty() else got.right
	var div := func(day: int, who: String, marked: Array = []): return right.call("diviner", day, "afternoon", {"group": [f.scion, f.other, good[1]], "yes": true}, who, marked)
	check(div.call(2, f.scion) and div.call(2, f.other) and not div.call(2, good[1]) and not div.call(2, demon), "a Diviner's Minion before the hanging: the Scion or the other one")
	w.day = 2
	w.execute(demon, {})
	check(w.scion_rose == f.scion and w.scion_rose_day == 2, "the Demon is hanged, and the Scion rises")
	check(div.call(2, f.scion) and not div.call(3, f.scion) and div.call(3, f.other), "the risen Scion was a Minion on the day of the hanging, and not the day after")
	check(right.call("chronicler", 2, "night", {"trio": [f.scion, good[1], good[2]]}, f.scion), "a Chronicler's Minion is as the case began, the Scion too")
	check(right.call("archivist", 0, "night", {"pair": [f.scion, good[1]], "role": "scion"}, f.scion), "and so is an Archivist's")
	check(right.call("augur", 2, "night", {"level": "hot"}, demon) and not right.call("augur", 2, "night", {"level": "hot"}, f.scion) and right.call("augur", 3, "night", {"level": "hot"}, f.scion) == null,
		"an Augur's reading of that day means the Demon who was hanged, and later ones aren't judged")
	check(right.call("seer", 1, "night", {"pair": [demon, good[1]], "yes": true}, demon) and right.call("seer", 2, "night", {"pair": [f.scion, good[1]], "yes": true}, f.scion) == null, "and a Seer's before that night means them too")
	var unjudged: Dictionary = {"cards": ["x"], "answers": {"x": {"positive": [f.scion]}}}
	check(Picks.answered({"cards": [{"id": "x", "role": "seer", "kind": "report"}]}, unjudged), "a pick that can't be judged after the rise still counts as answered, so the wait is the same")
	# Injected: a good soul the curse turned, and a Marked one.
	w.by_id[good[2]].turned_day = 2
	check(not div.call(3, good[2]), "someone the curse turned isn't a Minion")
	w.by_id[good[1]].secret_mod = "marked"
	check(div.call(2, good[1], [good[1]]) and not div.call(2, good[3], [good[3]]), "a Diviner's answer that says Marked is right about a Marked soul")

## The possible worlds agree: one where the Demon now is evil beside someone evil hanged since has two ways to have been then.
func _risen_worlds() -> void:
	var g = _town("day3")
	var view: Dictionary = Live.view(g).duplicate(true)
	view.timeline = History.from_events([{"kind": "execution", "subjects": ["dorian"], "at": {"day": 2, "phase": "evening"}, "by": ""}])  # injected
	var bit := func(id: String) -> int: return 1 << Solver.person_index(view, id)
	var world: Dictionary = {"evil": bit.call("dorian") | bit.call("agnes"), "demon": Solver.person_index(view, "agnes"), "marked": -1}
	var share := func(role: String, day: int, phase: String, data: Dictionary, who: String) -> float:
		return Picks._answer(g.w, {"kind": "report", "role": role, "source": "jory", "data": data, "observed_at": {"day": day, "phase": phase}}, {"positive": [who]}).share.call(view, world, 0)
	var crowd: Dictionary = {"group": ["agnes", "dorian", "lian"], "yes": true}
	check(share.call("diviner", 1, "afternoon", crowd, "agnes") == 0.5 and share.call("diviner", 1, "afternoon", crowd, "dorian") == 0.5 and share.call("diviner", 1, "afternoon", crowd, "lian") == 0.0, "before the hanging, either may have been the Minion")
	check(share.call("diviner", 1, "afternoon", {"group": ["agnes", "lian"], "yes": true}, "agnes") == 1.0, "a crowd with only one of them, that held a Minion, settles which")
	check(share.call("diviner", 3, "afternoon", crowd, "agnes") == 0.0 and share.call("diviner", 3, "afternoon", crowd, "dorian") == 1.0, "after it, the Demon now isn't one")
	check(share.call("chronicler", 2, "night", {"trio": ["agnes", "dorian", "jory"]}, "agnes") == 0.5 and share.call("archivist", 0, "night", {"pair": ["agnes", "lian"], "role": "scion"}, "agnes") == 1.0, "a Chronicler's and an Archivist's go by how the case began, though the Scion is the Demon now")
	check(share.call("seer", 1, "night", {"pair": ["dorian", "lian"], "yes": true}, "dorian") == 0.5 and share.call("augur", 2, "night", {"level": "hot"}, "dorian") == 0.5, "a Seer's and an Augur's Demon may be the one hanged since")
