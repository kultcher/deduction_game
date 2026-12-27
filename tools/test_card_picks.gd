## The player's picks on a case's cards, scored against the truth, and the push a good score gives the case
## (game/card_picks.gd; docs/design/card_choices.md; Michael, Dec 23 to 25).
##   godot --headless --path . --script res://tools/test_card_picks.gd
## On playtest 84166's Day 2 and 3 boards: Dorian is the Demon, Agnes the Scion, Jory the Night Watch and Isolde Delusional.
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Canvas = preload("res://workshop/canvas_model.gd")
const Picks = preload("res://game/card_picks.gd")
const GP = preload("res://game/game_presentation.gd")
const Mind = preload("res://sim/mind.gd")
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

func _town(day: String = "day3"):
	return Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_%s.town" % day)).g

func _card(view: Dictionary, source: String, role: String) -> Dictionary:
	for c in view.cards:
		if c.source == source and c.role == role and c.kind == "report":
			return c
	return {}

## A filed case that `target` is `type`, citing `cards`, with `answers` and `calls` on them. Its board number.
func _file(g, target: String, type: String, cards: Array, answers: Dictionary, calls: Dictionary = {}, revises: int = 0) -> int:
	var m = Canvas.new(Live.view(g))
	m.contradiction_links = true
	var root: String = m.add_premise(target, type, Vector2.ZERO)
	for id in cards:
		m.connect_cards("e:" + id, root)
	var value: Dictionary = m.compile(root)
	value.answers = answers
	value.reading_challenges = calls
	return Live.file(g, value, revises)

func _run() -> void:
	check(Picks.push_for(0.0) == 0.0 and is_equal_approx(Picks.push_for(-0.5), -0.25 * Tuning.CardPicks.MISS_SHARE), "a score of nothing pushes nobody, and a poor one pushes the other way")
	check(is_equal_approx(Picks.push_for(0.5), 0.25) and is_equal_approx(Picks.push_for(1.0), 0.5) and is_equal_approx(Picks.push_for(2.5), 0.5), "the push grows evenly to its top")
	_judged()
	await _heard()
	await _put_again()
	print("\n%d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)

func _judged() -> void:
	var g = _town()
	var view: Dictionary = Live.view(g)
	var clerk: Dictionary = _card(view, "fenwick", "clerk")
	var rumour: Dictionary = _card(view, "lian", "rumormonger")
	var arch: Dictionary = _card(view, "kiran", "archivist")
	var hall: Dictionary = view.cards.filter(func(c): return c.kind == "town_hall")[0]
	var right := func(card: Dictionary, answer: Dictionary, call: Dictionary = {}):
		var got: Array = Picks.picks_of(g, view, {"cards": [card.id], "answers": {card.id: answer}, "reading_challenges": {card.id: call} if not call.is_empty() else {}})
		return null if got.is_empty() else got[0].right
	check(right.call(clerk, {"positive": ["jory"]}) == true and right.call(clerk, {"positive": ["odette"]}) == false, "who a Clerk's reading means")
	check(right.call(rumour, {"positive": ["isolde"]}) == true and right.call(rumour, {"positive": ["fenwick"]}) == false, "who holds a rumoured Burden")
	check(right.call(arch, {"positive": ["agnes"]}) == true and right.call(arch, {"positive": ["jory"]}) == false, "who an Archivist's Minion is")
	check(right.call(hall, {"in_play_role": "gravedigger"}) == true and right.call(hall, {"in_play_role": "surveyor"}) == false, "which Town Hall role is in play")
	check(right.call(arch, {}, {"mode": "lying"}) == false and right.call(arch, {}, {"mode": "impaired"}) == false, "a sound, true reading is neither a lie nor a mistake")
	check(right.call(arch, {}) == null and right.call(arch, {"positive": [], "slots": []}) == null, "an answer left open, or cleared, is no pick")
	for n in g.w.npcs.filter(func(x): return x.is_evil()):
		for c in view.cards.filter(func(x): return x.source == n.id and x.kind == "report" and not x.has("relay_source") and not x.get("duty_only", false)):
			if not Picks._told(n, c).is_empty():
				check(right.call(c, {}, {"mode": "lying"}) == true, "%s's made-up %s reading is a lie" % [n.id, c.role])

	var id: String = arch.id
	var value := func(who: String, target: String, type: String) -> Dictionary:
		return {"cards": [id], "answers": {id: {"positive": [who]}}, "conclusion": {"type": type, "target": target, "at": view.alignment_epoch}}
	var lamp: String = _card(view, "dorian", "lamplighter").id
	var board: Dictionary = Picks.board_odds(g, view, "agnes")
	check(board.weights.size() == board.worlds.size() and board.worlds.size() > 1000, "every possible world has its weight (%d)" % board.worlds.size())
	var PJ = preload("res://game/profile_judge.gd")
	var whole: Dictionary = Picks._whole_board(view, "agnes", [arch.id, clerk.id, rumour.id, lamp])
	var full: Dictionary = PJ.judge(g, whole)
	var short: Dictionary = PJ.judge(g, whole, {"hearing_only": true})
	check(full.ready and short.ready and short.doubt_after == full.doubt_after and short.plan_after.prepared.case.cards == full.plan_after.prepared.case.cards, "the shorter hearing it uses is the full judgement's own")
	var lie: Dictionary = Picks.score(g, {"cards": [lamp], "answers": {}, "reading_challenges": {lamp: {"mode": "lying"}}, "conclusion": {"type": "evil", "target": "dorian", "at": view.alignment_epoch}}, board)
	check(lie.picks[0].right and lie.picks[0].counts and is_equal_approx(lie.score, 1.0 - float(lie.picks[0].p)), "a right Lying call counts against its teller (%.2f, at a chance of %.2f)" % [lie.score, lie.picks[0].p])
	var good: Dictionary = Picks.score(g, value.call("agnes", "agnes", "evil"), board)
	var p: float = good.picks[0].p
	check(good.picks[0].counts and is_equal_approx(good.score, 1.0 - p) and p > 0.0 and p < 1.0, "a right pick earns what it wasn't sure of (%.2f, at a chance of %.2f)" % [good.score, p])
	var against: Dictionary = Picks.score(g, value.call("agnes", "agnes", "good"), board)
	check(not against.picks[0].counts and against.score == 0.0, "a right pick that argues against the case earns nothing")
	var bad: Dictionary = Picks.score(g, value.call("jory", "jory", "evil"), board)
	check(bad.picks[0].counts and is_equal_approx(bad.score, -float(bad.picks[0].p)), "a wrong one that the case leans on costs its chance (%.2f)" % bad.score)

	# A card nobody can weigh is left out, and the rest still judged. The rumour is worded and built as sim/social_approaches.gd does for
	# someone who won't say who told them; it's injected because this town had none.
	var odd = _town()
	preload("res://game/game_board.gd").add_card(odd, {"kind": "claim", "role": "medium", "subject": [], "source": "rumour", "anonymous": true, "via": "kiran",
		"text": "Via Kiran: someone privately claims to be the Medium."})
	var odd_view: Dictionary = Live.view(odd)
	var alone: Array = odd_view.cards.filter(func(c): return c.source == "rumour" and c.kind == "claim").map(func(c): return c.id)
	check(alone.size() == 1 and not PJ.can_hear(odd, Picks._whole_board(odd_view, "agnes", alone)) and PJ.can_hear(odd, Picks._whole_board(odd_view, "agnes", [arch.id])),
		"a rumour that someone, unnamed, is the Medium can't be weighed, and a reading can")
	check(odd_view.cards.filter(func(c): return c.id in alone)[0].unweighable, "and the Workshop says so on its card")
	for c in odd_view.cards:
		c.unweighable = c.unweighable and c.id not in alone  # as if the Workshop had let it through
	var rest: Dictionary = Picks.board_odds(odd, odd_view, "agnes")
	check(not rest.is_empty() and rest.weights.size() == board.weights.size() and range(board.weights.size()).all(func(i): return is_equal_approx(rest.weights[i], board.weights[i])),
		"with that rumour on the board, the rest is judged just as before")

	# Nor does a Medium's account that says nothing spoil the rest, told to the town and cited as well (the reveal's "why you lost" probe, Dec 27).
	# Built as the Medium's own reading of that kind is; it's injected, from Kiran, because this town had no Medium.
	var mute = _town()
	var item := {"type": "nothing", "lie": false}
	var told: Dictionary = preload("res://game/workshop_bridge.gd")._reading("kiran", {"role": "medium", "day": 2, "phase": 3, "data": {"dead": "isolde", "item": item},
		"text": "communing: " + preload("res://sim/roles/medium.gd").new().medium_text(mute.w, mute.w.by_id.isolde, item)})
	told["learned"] = [{"via": "kiran", "public": true, "day": 3}]
	preload("res://game/game_board.gd").add_card(mute, told)
	var mute_view: Dictionary = Live.view(mute)
	var nothing: Array = mute_view.cards.filter(func(c): return "nothing they hadn't already told us" in str(c.text))
	check(nothing.size() == 1 and nothing[0].kind == "context" and not nothing[0].unweighable and preload("res://game/game_meeting.gd").already_public(mute, mute.board[-1]),
		"a Medium who learned nothing new is a card the player can cite, and the town has heard it")
	var heard: Dictionary = Picks.board_odds(mute, mute_view, "agnes")
	check(not heard.is_empty() and heard.weights.size() == board.weights.size() and range(board.weights.size()).all(func(i): return absf(heard.weights[i] - board.weights[i]) < 0.0001),
		"with it on the board, the rest is judged just as before")

	# Several Lying calls on one person are one judgement, right only if they all are (Michael, Dec 25).
	var lies: Dictionary = {}
	for x in view.cards.filter(func(c): return c.source == "dorian" and c.role == "lamplighter" and c.kind == "report"):
		lies[x.id] = {"mode": "lying"}
	var liar: Dictionary = Picks.score(g, {"cards": lies.keys(), "answers": {}, "reading_challenges": lies, "conclusion": {"type": "evil", "target": "dorian", "at": view.alignment_epoch}}, board)
	check(lies.size() >= 3 and liar.picks.size() == 1 and liar.picks[0].right, "calling %d of one person's readings lies is one pick" % lies.size())
	# One fact on several cards is one judgement (stand-in review of #1477, finding 4).
	var lamps: Array = view.cards.filter(func(c): return c.source == "dorian" and c.role == "lamplighter" and c.kind == "report").map(func(c): return c.id)
	var calls: Dictionary = {}
	for x in lamps:
		calls[x] = {"mode": "delusional"}
	var once: Dictionary = Picks.score(g, {"cards": lamps, "answers": {}, "reading_challenges": calls, "conclusion": {"type": "good", "target": "dorian", "at": view.alignment_epoch}}, board)
	check(lamps.size() >= 3 and once.picks.size() == 1, "calling one teller Delusional on %d readings is one pick" % lamps.size())
	# Injected: a curse on Edda from the first evening's hanging, burned out on day 3 (finding 5).
	var edda = g.w.by_id.edda
	edda.turned_day = 1
	edda.freed_day = 3
	var then := func(day: int, phase: String) -> bool: return Picks._evil_then(g.w, "edda", {"day": day, "phase": phase})
	check([then.call(1, "evening"), then.call(1, "night"), then.call(2, "morning"), then.call(2, "night"), then.call(3, "morning")] == [false, true, true, true, false], "someone freed from the curse was evil while it lasted, and at no other time")
	var turned: Dictionary = Picks._answer(g.w, {"kind": "event", "event": "curse"}, {"positive": ["edda"]})
	check(turned.right, "and naming them as the one who turned stays right")

func _mind(n):
	return n.shadow if n.is_evil() and n.shadow != null else n

func _heard() -> void:
	var g = _town("day2")
	var w = g.w
	var surv: String = _card(Live.view(g), "agnes", "surveyor").id  # made up: Agnes is evil
	var rumour: String = _card(Live.view(g), "lian", "rumormonger").id
	var living: Array = w.living()
	var other: Array = living.filter(func(n): return n.id != "agnes")
	for n in living:
		if n.is_evil():
			Mind.shadow_eval(w, n, func(_s): return null)  # a saved town has no good selves until something asks for them
		Mind.refresh_beliefs(w, _mind(n), "")
	var held := func() -> Array: return living.filter(func(n): return Picks.held_push(n, "agnes", int(w.day)) != 0.0)

	# Scored without being argued first, so that only the picks could move anyone.
	var wrong: int = _file(g, "agnes", "evil", [surv], {}, {surv: {"mode": "impaired"}})
	Picks.heard(g, living, g.board[wrong - 1])
	check(held.call().is_empty() and w.dlog.entries.any(func(e): return e["type"] == "card_picks" and int(e.data.card) == wrong), "a wrong pick on a case that moved nobody costs nothing, and only the dev log knows")
	var again: int = _file(g, "agnes", "evil", [surv], {}, {surv: {"mode": "lying"}}, wrong)
	Picks.heard(g, living, g.board[again - 1])
	check(held.call().is_empty(), "revised to the right pick with no new evidence, it earns nothing")
	var anew: int = _file(g, "agnes", "evil", [surv], {}, {surv: {"mode": "lying"}})
	Picks.heard(g, living, g.board[anew - 1])
	check(held.call().is_empty(), "nor filed as a new case (finding 3)")

	# A poor score, injected, on a case that moved half of them. It undoes that and goes no further, and a blank case does nothing.
	var open_to := func(id: String) -> Array: return w.living_good().filter(func(n): return n.id != id and Mind.susp(n, id) > 0.15 and Mind.susp(n, id) < 0.85)
	var by_doubt: Array = other.map(func(n): return n.id)
	by_doubt.sort_custom(func(x, y): return open_to.call(x).size() > open_to.call(y).size())
	var unsure: String = by_doubt[0]
	var blank: int = _file(g, unsure, "evil", [rumour], {})
	Picks.heard(g, living, g.board[blank - 1])
	check(living.all(func(n): return n.case_merit.is_empty()), "a case with every answer left blank does nothing")
	var poor: int = _file(g, unsure, "evil", [surv], {})
	g.pick_scores[poor] = {"score": -1.0, "picks": [{"key": "x", "worth": -1.0}], "answered": true}
	var ears: Array = open_to.call(unsure)
	var moved: Dictionary = {}
	var stood: Dictionary = {}
	for i in range(ears.size()):
		var s0: float = Mind.susp(ears[i], unsure)
		stood[ears[i].id] = Picks._log_odds(s0)
		var back: float = stood[ears[i].id] - (0.1 if i % 2 == 0 else 0.0)
		moved[ears[i].id] = [1.0 / (1.0 + exp(-back)), s0]
	Picks.heard(g, ears, g.board[poor - 1], moved)
	var fell: Array = ears.map(func(n): return stood[n.id] - Picks._log_odds(Mind.susp(n, unsure)))
	# As far as each believes the player: someone who hardly does is hardly moved.
	check(ears.size() >= 3 and range(ears.size()).all(func(i): return (fell[i] > 0.005 and fell[i] < 0.12) if i % 2 == 0 else absf(fell[i]) < 0.005) and fell.max() > 0.08, "wrong picks undo what the case did to each listener, and no more (%s)" % [fell.map(func(x): return snappedf(x, 0.01))])
	for n in ears:
		GP.workshop_retract(g, poor, n.id)
		Mind.refresh_beliefs(w, n, "")

	# With new evidence, heard by the town as in play.
	var right: int = _file(g, "agnes", "evil", [surv, rumour], {}, {surv: {"mode": "lying"}}, again)
	await GP.hear_town(g, living, g.board[right - 1], Tuning.Workshop.VENUE_MULTS.meeting, "meeting")
	var push: float = Picks.push_for(float(g.pick_scores[right].score))
	check(push > 0.2 and held.call().size() == other.size() and other.all(func(n): return is_equal_approx(Picks.held_push(n, "agnes", int(w.day)), push)), "with new evidence it's scored afresh, and pushes every listener but Agnes alike (%.2f)" % push)
	var with_push: Dictionary = {}
	for n in other:
		with_push[n.id] = Mind.susp(_mind(n), "agnes")
	for n in other:
		var kept: Dictionary = n.case_merit
		_mind(n).case_merit = {}
		Mind.refresh_beliefs(w, _mind(n), "")
		with_push[n.id] -= Mind.susp(_mind(n), "agnes")
		_mind(n).case_merit = kept
		n.case_merit = kept
		Mind.refresh_beliefs(w, _mind(n), "")
	check(with_push.values().all(func(x): return x >= 0.0) and with_push.values().filter(func(x): return x > 0.02).size() >= 3, "they suspect Agnes more than the case alone made them (%s)" % [with_push.values().map(func(x): return snappedf(x, 0.01))])

	# Revised to clear her: what the first version earned stays until everyone has answered, then goes (findings 1 and 2).
	var turnabout: int = _file(g, "agnes", "good", [surv, rumour], {}, {surv: {"mode": "lying"}}, right)
	var during: Array = []
	await GP.hear_town(g, living, g.board[turnabout - 1], Tuning.Workshop.VENUE_MULTS.meeting, "meeting", func(_name): during.append(held.call().size()))
	check(during.size() == living.size() and during.all(func(x): return x == other.size()), "a revision's replies don't show what the old version had earned")
	check(held.call().is_empty() and float(g.pick_scores[turnabout].score) <= 0.0, "and picks that argued for the old claim earn the new one nothing")

	# What a listener's settling takes shouldn't tell a good score from a poor one (review of #1477). Taken in turns, since the town
	# has more to weigh each time.
	var middle: Array = []
	for attempt in range(3):  # a busy machine can spoil a run, not three
		var took: Dictionary = {}
		for r in range(3):
			for x in [["good", 0.8, 0.0], ["none", 0.0, 0.0], ["poor", -0.8, 2.0], ["poor, at the limit", -0.8, 0.0]]:
				var num: int = _file(g, "agnes", "evil", [rumour], {})
				g.pick_scores[num] = {"score": x[1], "picks": [{"key": "x", "worth": x[1]}], "answered": true}
				var gains: Dictionary = {}
				for n in living:
					gains[n.id] = [0.2, 0.2 + 0.2 * x[2]]
				var t0: int = Time.get_ticks_usec()
				Picks.heard(g, living, g.board[num - 1], gains)
				took[x[0]] = took.get(x[0], []) + [(Time.get_ticks_usec() - t0) / 1000]
				for n in living:
					GP.workshop_retract(g, num, n.id)
					Mind.refresh_beliefs(w, _mind(n), "")
		middle = took.values().map(func(ms): ms.sort(); return ms[1])
		if middle.max() < 1.5 * middle.min():
			break
	check(middle.max() < 1.5 * middle.min(), "good, none and poor take about as long to settle (%s ms)" % [middle])

	var clears: int = _file(g, "agnes", "good", [rumour], {})
	g.pick_scores[clears] = {"score": 1.0, "picks": [{"key": "x", "worth": 1.0}], "answered": true}  # injected: the top score, whatever this case would earn
	var events: int = g.events.size()
	Picks.heard(g, living, g.board[clears - 1])
	check(other.all(func(n): return is_equal_approx(Picks.held_push(n, "agnes", int(w.day)), -Tuning.CardPicks.PUSH)), "'X is good' pushes the other way, as far")
	check(g.events.size() == events, "and the player is told nothing")
	GP.workshop_retract(g, clears, other[0].id)
	check(Picks.held_push(other[0], "agnes", int(w.day)) == 0.0 and Picks.held_push(other[-1], "agnes", int(w.day)) != 0.0, "taking the case back takes the push back")

	var n0 = living.filter(func(n): return not n.is_evil())[0]
	n0.case_merit = {"x": {"told": {"k": {1: 1.0}}, "cases": {1: {"toward": 1.0, "day": 2, "at": 1, "most": 0.0}}}}
	var words: Dictionary = Picks.with_words(n0, {"x": {"push": -0.3, "day": 3}, "y": {"push": 0.1, "day": 3}}, 3)
	check(is_equal_approx(words.x.push, 0.5 * Tuning.Workshop.CONNECTIONS_CASE_FADE - 0.3) and words.y == {"push": 0.1, "day": 3}, "it fades by the day, and adds to what the player has told them")
	n0.case_merit = {}
	check(Picks.with_words(n0, {"y": 1}, 3) == {"y": 1}, "with no score held, nothing changes")

## A poor score, injected, on a case the town really hears: over an earlier good case's push, then put a second time.
func _put_again() -> void:
	var g = _town("day2")
	var w = g.w
	var view: Dictionary = Live.view(g)
	var surv: String = _card(view, "agnes", "surveyor").id
	var ears: Array = w.living_good()
	for n in ears:
		Mind.refresh_beliefs(w, n, "")
	var first: int = _file(g, "agnes", "evil", [_card(view, "lian", "rumormonger").id], {})
	for n in ears:
		n.case_merit = {"agnes": {"told": {"k": {first: 0.4}}, "cases": {first: {"toward": 1.0, "day": int(w.day), "at": 0, "most": 0.0}}}}
		Mind.refresh_beliefs(w, n, "")
	var poor: int = _file(g, "agnes", "evil", [surv], {}, {surv: {"mode": "lying"}})
	# Injected: judged wrong, at a chance of 0.9 that made the claim twice as likely.
	var call: Dictionary = Picks.picks_of(g, view, g.board[poor - 1].workshop_case)[0]
	var judged: Dictionary = {"table": {[1.0]: [0.9, 0.8], [0.0]: [0.1, 0.0]}, "parts": [{"card": call.card, "key": call.key, "fact": Picks._fact(call), "says": call.says, "right": false}]}
	g.pick_scores[poor] = Picks._sum([{"judged": judged, "at": [0], "right": false}]).merged({"judged": [judged], "answered": true}, true)
	var costs := func() -> Array: return ears.map(func(n): return Picks.by_case(n, "agnes", int(w.day)).filter(func(m): return m.cost).reduce(func(t, m): return t + float(m.push), 0.0))
	var before: Array = ears.map(func(n): return Mind.susp(n, "agnes"))
	await GP.hear_town(g, ears, g.board[poor - 1], Tuning.Workshop.VENUE_MULTS.meeting, "meeting")
	var once: Array = costs.call()
	check(once.min() < -0.02 and ears.all(func(n): return Picks.by_case(n, "agnes", int(w.day)).any(func(m): return is_equal_approx(m.push, 0.2))), "a poor case costs what it did, and leaves what an earlier one earned (%s)" % [once.map(func(x): return snappedf(x, 0.01))])
	check(range(ears.size()).all(func(i): return once[i] > -0.001 or Mind.susp(ears[i], "agnes") >= before[i] - 0.01), "nobody it cost ends up less sure than before they heard it")
	await GP.hear_town(g, ears, g.board[poor - 1], Tuning.Workshop.VENUE_MULTS.meeting, "meeting")
	var twice: Array = costs.call()
	check(range(ears.size()).all(func(i): return absf(once[i] - twice[i]) < 0.03), "put again, it costs the same (%s)" % [twice.map(func(x): return snappedf(x, 0.01))])
	var anew: int = _file(g, "agnes", "evil", [surv], {}, {surv: {"mode": "lying"}})
	await GP.hear_town(g, ears, g.board[anew - 1], Tuning.Workshop.VENUE_MULTS.meeting, "meeting")
	var third: Array = costs.call()
	check(is_equal_approx(g.pick_scores[anew].score, -0.9) and range(ears.size()).all(func(i): return absf(once[i] - third[i]) < 0.03), "nor does filing the same cards as a new case charge them twice (%s)" % [third.map(func(x): return snappedf(x, 0.01))])
