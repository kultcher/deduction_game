## The player's picks on a case's cards, scored against the truth, and the push a good score gives the case
## (game/card_picks.gd; docs/design/card_choices.md; Michael, Dec 23 to 25).
##   godot --headless --path . --script res://tools/test_card_picks.gd
## On playtest 84166's Day 3 board: Dorian is the Demon, Agnes the Scion, Jory the Night Watch and Isolde Delusional.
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

func _town():
	return Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day3.town")).g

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
	check(Picks.push_for(-0.4) == 0.0 and Picks.push_for(0.0) == 0.0, "a score of nothing, or less, pushes nobody")
	check(is_equal_approx(Picks.push_for(0.5), 0.25) and is_equal_approx(Picks.push_for(1.0), 0.5) and is_equal_approx(Picks.push_for(2.5), 0.5), "the push grows evenly to its top")
	_judged()
	_heard()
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

func _heard() -> void:
	var g = _town()
	var w = g.w
	var arch: String = _card(Live.view(g), "kiran", "archivist").id
	var clerk: String = _card(Live.view(g), "fenwick", "clerk").id
	var living: Array = w.living()
	var other: Array = living.filter(func(n): return n.id != "agnes")
	for n in living.filter(func(x): return x.is_evil()):
		Mind.shadow_eval(w, n, func(_s): return null)  # a saved town has no good selves until something asks for them
	var before: Dictionary = {}
	for n in other:
		Mind.refresh_beliefs(w, n.shadow if n.is_evil() else n, "")
		before[n.id] = Mind.susp(n.shadow if n.is_evil() else n, "agnes")

	# Injected in this part: cases are scored without being argued first, so that only the picks move anyone.
	var wrong: int = _file(g, "agnes", "evil", [arch], {arch: {"positive": ["jory"]}})
	Picks.heard(g, living, g.board[wrong - 1])
	check(living.all(func(n): return n.case_merit.is_empty()), "a wrong pick pushes nobody")
	var retry: int = _file(g, "agnes", "evil", [arch], {arch: {"positive": ["agnes"]}}, {}, wrong)
	Picks.heard(g, living, g.board[retry - 1])
	check(living.all(func(n): return n.case_merit.is_empty()), "revised to the right pick with no new evidence, it keeps its first score")

	var lamp: String = _card(Live.view(g), "dorian", "lamplighter").id
	var right: int = _file(g, "agnes", "evil", [arch, lamp], {arch: {"positive": ["agnes"]}}, {lamp: {"mode": "lying"}})
	g.pick_scores[right] = {"score": 0.8, "picks": [{}]}  # injected: this board is already sure of Agnes, so her pick earns little
	var events: int = g.events.size() if "events" in g else -1
	Picks.heard(g, living, g.board[right - 1])
	var push: float = Picks.push_for(float(g.pick_scores[right].score))
	check(push > 0.0 and other.all(func(n): return is_equal_approx(float(n.case_merit.agnes.push), push)), "a right one pushes every listener alike (%.2f)" % push)
	check(not w.by_id.agnes.case_merit.has("agnes"), "but not the one it's about")
	var up: Array = other.filter(func(n): return Mind.susp(n.shadow if n.is_evil() else n, "agnes") > before[n.id])
	var down: Array = other.filter(func(n): return Mind.susp(n.shadow if n.is_evil() else n, "agnes") < before[n.id])
	check(up.size() >= 3 and down.is_empty(), "they suspect Agnes more (%d of %d; the rest were already certain)" % [up.size(), other.size()])
	check(events < 0 or g.events.size() == events, "and the player is told nothing")
	check(w.dlog.entries.any(func(e): return e["type"] == "card_picks" and int(e.data.card) == wrong), "only the dev log records a score")

	var clears: int = _file(g, "jory", "good", [clerk], {clerk: {"positive": ["jory"]}})
	g.pick_scores[clears] = {"score": 1.0, "picks": []}  # injected: the top score, whatever this pick would earn
	Picks.heard(g, living, g.board[clears - 1])
	check(living.all(func(n): return is_equal_approx(float(n.case_merit.jory.push), -Tuning.CardPicks.PUSH)), "'X is good' pushes the other way, as far")

	var n0 = living.filter(func(n): return not n.is_evil())[0]
	n0.case_merit = {"x": {"push": 0.5, "day": 2, "case": 1}}
	var words: Dictionary = Picks.with_words(n0, {"x": {"push": -0.3, "day": 3}, "y": {"push": 0.1, "day": 3}}, 3)
	check(is_equal_approx(words.x.push, 0.5 * Tuning.Workshop.CONNECTIONS_CASE_FADE - 0.3) and words.y == {"push": 0.1, "day": 3}, "it fades by the day, and adds to what the player has told them")
	n0.case_merit = {}
	check(Picks.with_words(n0, {"y": 1}, 3) == {"y": 1}, "with no score held, nothing changes")

	GP._workshop_retract(g, right, other[0].id)
	check(not other[0].case_merit.has("agnes") and other[-1].case_merit.has("agnes"), "taking the case back takes the push back")
