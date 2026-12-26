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
	var held := func() -> Array: return ears.map(func(n): return n.case_merit.get(who, []).reduce(func(t, m): return t + float(m.push), 0.0))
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
	check(ears.all(func(n): return n.case_merit.get(who, []).size() <= 1), "%s: told by a second case, it's still felt once" % what)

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

## The sequences the stand-in review of #1489 broke, each heard by the town as in play. Lying calls on readings that weren't lies.
func _told_again() -> void:
	var at := func(day: String) -> Dictionary:
		var g = _town(day)
		var ears: Array = g.w.living_good()
		for n in ears:
			Mind.refresh_beliefs(g.w, n, "")
		return {"g": g, "ears": ears}
	var held := func(t: Dictionary, who: String) -> Array: return t.ears.map(func(n): return n.case_merit.get(who, []).map(func(m): return float(m.push)))
	var hear := func(t: Dictionary, n: int) -> void: await GP.hear_town(t.g, t.ears, t.g.board[n - 1], Tuning.Workshop.VENUE_MULTS.meeting, "meeting")

	for anew in [true, false]:
		var t: Dictionary = at.call("day2")
		var view: Dictionary = Live.view(t.g)
		var rumour: String = _card(view, "lian", "rumormonger")
		var wrong: Dictionary = {rumour: {"mode": "lying"}}
		var a: int = _file(t.g, "lian", [rumour], wrong)
		_strong(t.g, a, -0.9)
		await hear.call(t, a)
		var was: Array = held.call(t, "lian")
		var b: int = _file(t.g, "lian", [rumour, _card(view, "agnes", "surveyor")], wrong, 0 if anew else a)
		_strong(t.g, b, -0.9)
		await hear.call(t, b)
		var now: Array = held.call(t, "lian")
		var cost := func(x: Array) -> float: return x.reduce(func(s, y): return s + y, 0.0)
		check(was.any(func(x): return cost.call(x) < -0.02) and now.all(func(x): return x.size() <= 1), "%s with a new card, a wrong pick is charged once (%s)" % ["filed anew" if anew else "revised", now])
		check(range(was.size()).all(func(i): return cost.call(was[i]) > -0.02 or cost.call(now[i]) < 0.7 * cost.call(was[i])), "and it still costs what it did (it had been %s)" % [was])

	# Lies judged in two cases, then put in one.
	var t: Dictionary = at.call("day3")
	var lamps: Array = Live.view(t.g).cards.filter(func(c): return c.source == "dorian" and c.role == "lamplighter" and c.kind == "report").map(func(c): return c.id)
	for cards in [[lamps[0]], [lamps[1]], [lamps[0], lamps[1]]]:
		var calls: Dictionary = {}
		for id in cards:
			calls[id] = {"mode": "lying"}
		var n: int = _file(t.g, "dorian", cards, calls)
		if cards.size() == 1:
			_strong(t.g, n, -0.9)
		await hear.call(t, n)
	check(held.call(t, "dorian").all(func(x): return x.size() <= 1), "judged in two cases and put in a third, they're charged once (%s)" % [held.call(t, "dorian")])

## Injected: every pick of case `n` judged now, but worth `score` in all.
func _strong(g, n: int, score: float) -> void:
	var picks: Array = Picks.picks_of(g, Live.view(g), g.board[n - 1].workshop_case)
	var judged: Dictionary = {"table": {[1.0]: [-score, -score * 0.95], [0.0]: [1.0 + score, 0.0]}, "parts": picks.map(func(p): return {"card": p.card, "key": p.key, "says": p.says, "right": false})}
	g.pick_scores[n] = Picks._sum([{"judged": judged, "at": [0], "right": false}]).merged({"judged": [judged], "keys": picks.map(func(p): return p.key), "answered": true}, true)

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

## A case taken back no longer counts as having moved anyone, for a smaller one filed later with the same wrong pick.
func _taken_back() -> void:
	var g = _town("day2")
	var id: String = _card(Live.view(g), "lian", "rumormonger")
	var n = g.w.living_good().filter(func(x): return x.id != "agnes")[0]
	var a: int = _file(g, "agnes", [id], {id: {"mode": "lying"}})
	_strong(g, a, -0.9)
	await GP.hear_town(g, [n], g.board[a - 1], Tuning.Workshop.VENUE_MULTS.meeting, "meeting")
	g.case_moved[a][n.id][0] = 1.79  # injected: it had moved them a long way
	var b: int = _file(g, "agnes", [id], {id: {"mode": "lying"}})
	check(is_equal_approx(Picks.moved_so_far(g, b, n.id), 1.79), "a second case on the same card goes on from what the first did")
	await GP.hear_town(g, [n], g.board[b - 1], Tuning.Workshop.VENUE_MULTS.meeting, "meeting")
	check(GP.workshop_withdraw_public(g, a) == "" and not g.case_moved[a].has(n.id), "the first is taken back in public, and no longer counts")
	check(Picks.moved_so_far(g, b, n.id) <= 1.79, "nor does ground the second one lost with it")
	check(GP.workshop_withdraw_public(g, b) == "" and Picks.moved_so_far(g, _file(g, "agnes", [id], {}), n.id) == 0.0, "with both taken back, nothing is left for a later one to undo")

## Shown to someone in private first, a poor case costs them what it would have (stand-in review of #1493).
func _private_first() -> void:
	for how in ["shown first", "shown blank first, then filed anew", "shown blank first, then revised"]:
		var got: Array = []
		for private in [false, true]:
			var g = _town("day2")
			for x in g.w.living_good():
				Mind.refresh_beliefs(g.w, x, "")
			var id: String = _card(Live.view(g), "agnes", "surveyor")
			var who: String = "jory"
			var n = g.w.by_id.lian
			var number: int = 0
			if private:
				number = _file(g, who, [id], {} if how != "shown first" else {id: {"mode": "lying"}})
				g.state = "talk"
				g.talk_with = n
				g.questions_left = 3
				g.command("convince %d" % number)
				g.command("bye")
			if number == 0 or how != "shown first":
				number = _file(g, who, [id], {id: {"mode": "lying"}}, number if how.ends_with("revised") else 0)
			_strong(g, number, -0.9)
			await GP.hear_town(g, [n], g.board[number - 1], Tuning.Workshop.VENUE_MULTS.meeting, "meeting")
			got.append(n.case_merit.get(who, []).reduce(func(t, m): return t + float(m.push), 0.0))
		check(absf(got[0]) > 0.2 and absf(got[0] - got[1]) < 0.3 * absf(got[0]), "%s in private, a poor case costs what it would have (%.2f, against %.2f)" % [how, got[1], got[0]])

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
