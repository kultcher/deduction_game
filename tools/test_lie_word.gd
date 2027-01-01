## Calling a reading a lie means the teller is evil and what they said isn't so, on the player's word (Michael, Dec 27; playtest 54667,
## case #174, where calling Isobel's reading a lie changed nothing). SharedLedger._add_lie_word, Solver.lie_table.
##   godot --headless --path . --script res://tools/test_lie_word.gd
## On cases Michael filed in playtests 54667 and 84166, with a lie call added.
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Conn = preload("res://workshop/connections.gd")
const Facts = preload("res://workshop/shared_ledger_facts.gd")
const Solver = preload("res://workshop/solver.gd")
const TimeModel = preload("res://workshop/chronology.gd")
const Evidence = preload("res://workshop/live_evidence.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _id(g, n: int) -> String:
	return str(Evidence.normalize_card(g.board[n - 1]).id)

func _teller(g, n: int) -> String:
	return str(Evidence.normalize_card(g.board[n - 1]).source)

## Filed case `n`, with these cards' readings called lies.
func _calling(g, n: int, readings: Array) -> Dictionary:
	var v: Dictionary = g.board[n - 1].workshop_case.duplicate(true)
	for r in readings:
		v.reading_challenges[_id(g, r)] = {"mode": "lying", "supports": []}
	return v

func _plan(g, value: Dictionary, profile: Dictionary = {}) -> Dictionary:
	return Conn.judge_for_profile(g, value, profile.merged({"hearing_only": true})).plan_after.prepared

func _words(prepared: Dictionary) -> Array:
	return prepared.view.cards.filter(func(c): return c.has("lies"))

func _run() -> void:
	# 54667 #174, "Bartholomew is the Demon": Isobel's Surveyor reading (#75) says everyone on the Market shares an alignment.
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_54667_day5.town")).g
	var plain: Dictionary = Live.test_juror(g, g.board[173].workshop_case)
	var value: Dictionary = _calling(g, 174, [75])
	var called: Dictionary = Live.test_juror(g, value)
	check(float(plain.lr) < 0.8 and float(called.lr) > float(plain.lr) * 1.1, "calling Isobel's reading a lie helps the case it stood against (x%.2f to x%.2f)" % [plain.lr, called.lr])
	check(not plain.has("if_believed"), "a case that calls nothing a lie has no second grade")
	var believed: Dictionary = called.get("if_believed", {})
	# Damning since the town knows the Demon must be alive (Michael, Dec 29): with three left alive, Bartholomew is likelier to be it. Strong before.
	check(believed.get("tellers", []) == ["isolde"] and str(believed.get("category", "")) in ["strong", "damning"], "if the town believed Isobel lied, it would be strong at least (%s)" % str(believed.get("category", "")))
	check(called.listener.challenges[0].no_word == false, "the line under the grade says the player's word counts for a little")
	check(called.listener.challenges.map(func(c): return c.kind) == ["pressed"] and called.listener.presses.map(func(p): return p.source) == ["isolde"], "and the line under the grade says the town presses her for it")
	# How far everything else says she lied, whatever the player's word is worth. Until the Demon had to be alive (Michael, Dec 29) that fell short of the bar
	# here and she wasn't pressed; now the rest of the evidence just clears it by itself (0.36, against 0.3).
	var backing := func(faith: float) -> float:
		return float(Conn.judge_for_profile(g, value, {"credibility": faith}).floors.filter(func(f): return str(f.card) == _id(g, 75))[0].agreement)
	print("  backing for the call: %.3f with little faith in the player, %.3f with every faith" % [backing.call(0.2), backing.call(1.0)])
	check(is_equal_approx(backing.call(0.2), backing.call(1.0)), "the call isn't its own proof: the player's word adds nothing to what backs it")

	# What the word says, world by world.
	var prepared: Dictionary = _plan(g, value)
	var word: Dictionary = _words(prepared)[0]
	var view: Dictionary = prepared.view
	var reading: Dictionary = Solver.card_by_id(view, _id(g, 75))
	var worlds: Array = Solver.universe(view)
	var table: PackedByteArray = Solver.report_table(view, word)
	var market: int = 0
	for p in view.people:
		if p.home == str(reading.data.block):
			market |= 1 << Solver.person_index(view, p.id)
	var right := true
	for i in range(worlds.size()):
		var alike: bool = worlds[i].evil & market in [0, market]
		var lied: bool = not alike and TimeModel.evil_at(view, worlds[i], "isolde", reading.observed_at)
		right = right and (table[i] == 1) == lied
	check(right and table.count(1) > 0 and table.count(1) < table.size(), "it holds just where she's evil and the reading isn't so")

	# How much it counts for.
	var none: Dictionary = _plan(g, value, {"credibility": 0.0})
	check(float(none.listener.reading_reliability[word.id]) == 0.0, "someone with no faith in the player gives it nothing")
	check(float(prepared.listener.reading_reliability[word.id]) < float(_plan(g, value, {"credibility": 1.0}).listener.reading_reliability[word.id]), "and more faith gives it more")
	var self_plan: Dictionary = {"view": {"people": view.people, "cards": view.cards.filter(func(c): return not c.has("lies"))}, "listener": {"id": "isolde", "reading_reliability": {}}, "case": {"cards": []}}
	Facts._add_lie_word(self_plan, {"liar": "isolde", "card": reading}, "174", {}, [], {"day": 5, "phase": "morning"})
	check(_words(self_plan).is_empty(), "the one called a liar isn't told: they know whether they lied")

	# A gift whose reading could be false in any world says only that its teller is evil: Finnegan the Clerk (#32), on #79.
	var clerk_view: Dictionary = _plan(g, _calling(g, 79, [32])).view
	var clerk: Dictionary = clerk_view.cards.filter(func(c): return c.has("lies"))[0]
	var clerk_table: PackedByteArray = Solver.report_table(clerk_view, clerk)
	var just_evil := true
	for i in range(worlds.size()):
		just_evil = just_evil and (clerk_table[i] == 1) == TimeModel.evil_at(clerk_view, worlds[i], "fenwick", clerk.lies[0].observed_at)
	check(just_evil, "a Clerk's lie doesn't make the two they named evil")

	# A Dowser's "a Minion among them", made here for Isobel. A Marked soul can stand in for one on an honest gift, but it's still not a Minion.
	var count: Dictionary = reading.duplicate(true).merged({"id": "count", "role": "dowser", "data": {"group": ["greta", "agnes", "odette"], "yes": true, "block": "market"}}, true)
	count["lied_at"] = reading.observed_at
	var counted: PackedByteArray = Solver.lie_table(view, {"lies": [count], "liar": "isolde"})
	var bits: Array = count.data.group.map(func(p): return 1 << Solver.person_index(view, p))
	var fact := true
	var fooled := 0
	var fits: PackedByteArray = Solver.reading_holds_table(view, count)
	for i in range(worlds.size()):
		var isnt: bool = bits.all(func(b): return not (worlds[i].evil & ~(1 << worlds[i].demon) & b))
		var evil_teller: bool = TimeModel.evil_at(view, worlds[i], "isolde", reading.observed_at)
		fact = fact and (counted[i] == 1) == (isnt and evil_teller)
		fooled += 1 if isnt and evil_teller and fits[i] == 1 else 0
	check(fact and fooled > 0, "a Dowser's yes is false wherever no Minion was there, a Marked soul in it or not (%d worlds)" % fooled)

	# A Gainsayer's three facts, made here for Isobel.
	var denies: Dictionary = reading.duplicate(true).merged({"id": "denies", "role": "gainsayer", "data": {"minion": "changeling", "secret": "ill_omened", "person": "odette"}}, true)
	denies["lied_at"] = reading.observed_at
	var only_evil := true
	var said_all: PackedByteArray = Solver.lie_table(view, {"lies": [denies], "liar": "isolde"})
	for i in range(worlds.size()):
		only_evil = only_evil and (said_all[i] == 1) == TimeModel.evil_at(view, worlds[i], "isolde", reading.observed_at)
	denies.data.minion = ""
	var said_two: PackedByteArray = Solver.lie_table(view, {"lies": [denies], "liar": "isolde"})
	check(only_evil and said_two.count(1) > 0 and said_two.count(1) < said_all.count(1), "a Gainsayer who named a Minion may have lied of that alone, so the one they cleared isn't suspected for it")

	# An earlier case the town has heard (#79) calls Isobel a liar too: a new case has only its own calls believed.
	g.board[78].workshop_case = _calling(g, 79, [75])
	for argument in g.board[78].workshop_case.get("arguments", []):
		argument.case.reading_challenges[_id(g, 75)] = {"mode": "lying", "supports": []}
	var heard: Dictionary = Live.listener_reading(g, _calling(g, 174, [115]))
	check(heard.liars == ["odette"], "whom an earlier case called a liar isn't among this one's (%s)" % str(heard.liars))

	# A Medium's lie is told the night of the relay, not of the reading. The relay is made here: this town had no Medium.
	var passed: Dictionary = reading.duplicate(true).merged({"id": "relayed", "relay_source": "nisha", "relay_observed_at": {"day": 3, "phase": "night"}}, true)
	var said := func(side: String) -> Dictionary:
		return Facts.lie_claims({"cards": [passed]}, {"arguments": [{"workshop_case": {"reading_challenges": {"relayed": {"mode": "lying", "attribution": side}}}}]})[0]
	check(said.call("transmission").liar == "nisha" and said.call("transmission").card.lied_at.day == 3, "a lie in the passing-on is the Medium's, that night")
	check(said.call("original").liar == "isolde" and said.call("original").card.lied_at == reading.observed_at, "a lie in the reading is its teller's, when they had it")

	# 84166 #118, "Edda is good": two of Odette's Confessor readings (#67, #108).
	var h = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day4.town")).g
	var two: Array = _words(_plan(h, _calling(h, 118, [67, 108])))
	check(two.size() == 1 and two[0].lies.size() == 2, "two of one person's readings called lies are one word against them, not two")
	var one: Dictionary = _words(_plan(h, _calling(h, 118, [67])))[0]
	check(one.id == two[0].id, "the same word as for one")
	# The town has heard #118 call one of Odette's readings a lie (#67); a new case calls the other one (#108).
	var second: Dictionary = _calling(h, 118, [108])
	h.board[117].workshop_case = _calling(h, 118, [67])
	for argument in h.board[117].workshop_case.get("arguments", []):
		argument.case.reading_challenges[_id(h, 67)] = {"mode": "lying", "supports": []}
	var both: Dictionary = _plan(h, second, {"believes_lies": [_id(h, 108)]})
	var sure: Array = _words(both).filter(func(c): return float(both.listener.reading_reliability[c.id]) == 1.0)
	check(_words(both).size() == 2 and sure.size() == 1 and sure[0].lies.map(func(r): return r.id) == [_id(h, 108)], "taking this case's call as settled leaves an earlier case's call on the same teller at its usual push")
	check(Live.test_juror(h, _calling(h, 118, [106])).get("if_believed", {}).is_empty(), "a case about the person it calls a liar has no second grade: that would only repeat the question")
	# Calling the accused a liar is no evidence against them: the word is left out (Michael, Dec 27; #1551). #118 made an accusation
	# of Edda, still calling Edda's own reading (#106) a lie.
	check(_words(_plan(h, _calling(h, 118, [106]))).any(func(c): return c.liar == _teller(h, 106)), "a case defending someone still counts a lie call on them")
	for type in ["evil", "demon", "suspicious"]:
		var accusing: Dictionary = _calling(h, 118, [106, 108])
		accusing.conclusion.type = type
		var words: Array = _words(_plan(h, accusing))
		check(words.map(func(c): return c.liar) == [_teller(h, 108)], "a case that says they're %s counts only its call on someone else" % type)
	var own: Dictionary = _calling(h, 118, [106, 108])
	own.conclusion.type = "evil"
	var no_word: Dictionary = {}
	for c in Live.listener_reading(h, own, "without_cards").challenges:
		no_word[c.reading] = c.no_word
	check(no_word.get(_id(h, 106)) == true and no_word.get(_id(h, 108)) == false, "and the lines under the grade say so")
	print("%d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)
