## Whom a Lamplighter counted, answered by role (workshop/lamp_answer.gd; Michael, Dec 27; playtest 54667).
##   godot --headless --path . --script res://tools/test_lamp_answer.gd
## On Michael's own boards: Greta's counts in 54667 (Day 5) and Dorian's in 84166 (Day 4).
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Live = preload("res://game/workshop_canvas.gd")
const LampAnswer = preload("res://workshop/lamp_answer.gd")
const Solver = preload("res://workshop/solver.gd")
const BorrowedFace = preload("res://sim/borrowed_face.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _count(view: Dictionary, night: int) -> Dictionary:
	return view.cards.filter(func(c): return LampAnswer.asks(c) and int(c.night) == night)[0]

func _run() -> void:
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_54667_day5.town")).g
	var view: Dictionary = Live.view(g)
	var first: Dictionary = _count(view, 1)
	var keys := func(v: Dictionary, card: Dictionary) -> Array: return LampAnswer.choices(v, card).map(func(c): return c.key)
	check(keys.call(view, first) == ["demon", "changeling", "poisoner", "maniac", "warden:bart", "nightwatch", "unrequited"],
		"the Demon, the Minions and gifts on the script that walk, and an Unrequited, each with whoever has claimed it (%s)" % str(keys.call(view, first)))
	check("warden:bart" not in keys.call(view, _count(view, 0)) and "warden" not in keys.call(view, _count(view, 0)), "not a gift with no work that night: a Warden has none on the first")
	check(["demon", "maniac"].all(func(k): return k not in keys.call(view, _count(view, 0))) and "poisoner" in keys.call(view, _count(view, 0)), "nobody hunts on the first night, though a Poisoner is out")
	# What can't have been out is shown greyed, with the rule that keeps it in (Michael, Dec 30).
	var rests := func(v: Dictionary, card: Dictionary) -> Dictionary:
		var why: Dictionary = {}
		for c in LampAnswer.with_resting(v, card):
			if c.has("why"):
				why[c.key] = c.why
		return why
	var night0: Dictionary = rests.call(view, _count(view, 0))
	check(["demon", "maniac", "warden"].all(func(k): return night0.has(k)) and not night0.has("poisoner") and "Bart" not in str(night0), "on Night 0 the hunters and the Warden are greyed, naming nobody (%s)" % str(night0))
	check(rests.call(view, first).keys() == ["medium"], "on the next, only the Medium: nobody had been killed (%s)" % str(rests.call(view, first)))
	check(LampAnswer.with_resting(view, first).filter(func(c): return not c.has("why")).map(func(c): return c.key) == keys.call(view, first), "the choices themselves are as they were")
	check(rests.call(view, first).get("medium", "") == "The Medium only goes out once the Demon has killed.", "a Medium before the first kill says why")
	check(LampAnswer.toggled(view, first, {}, "medium").get("out", []).is_empty(), "and can't be chosen")
	var hexed: Dictionary = view.duplicate(true)   # by hand: a script whose only Demon kills by day
	hexed.demon_walks = false
	check("demon" not in keys.call(hexed, first), "nor does a Demon that never walks")
	check(not rests.call(hexed, _count(view, 0)).has("demon"), "which isn't greyed either")
	var same := true
	for role in view.script_walkers:
		for night in range(5):
			same = same and LampAnswer._out_on(view, role, night) == BorrowedFace.walks_on(g.w, role, night)
	check(same, "each gift is out on the nights the game sends it: a Medium only once the Demon has killed")

	var other = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day4.town")).g
	var later: Dictionary = Live.view(other)
	check("unrequited:nisha" in keys.call(later, _count(later, 1)) and "unrequited" in keys.call(later, _count(later, 2)), "a claimant who had died by then isn't named: it could be someone else")

	var martyred: Dictionary = view.duplicate(true)   # by hand: a Martyr's death, before the Demon has killed
	martyred.demon_kill_days = []
	check(not LampAnswer._out_on(martyred, "medium", 4), "someone else's death doesn't send a Medium out")

	# The view below is changed by hand: a Sexton on the script, a Demon that strikes early, and one person claiming a gift and a Burden.
	var tolled: Dictionary = view.duplicate(true)
	tolled.script_walkers.append("sexton")
	tolled.first_guard_night = 0
	check("warden:bart" in keys.call(tolled, _count(view, 0)) and "demon" in keys.call(tolled, _count(view, 0)), "the Demon is out and a Warden guards the first night too where the script's Demon could strike then")
	check(not rests.call(tolled, _count(view, 0)).has("warden") and night0.has("warden"), "so the Warden is greyed on Night 0 only where the Demon couldn't (Michael, Dec 30: a Breathstealer can)")
	check(LampAnswer.walks("sexton") and "sexton" in keys.call(tolled, first), "a Sexton is offered too, though they only walk the night they toll")
	tolled.cards.append({"id": "c", "kind": "claim", "role": "sexton", "subject": "odette", "source": "odette"})
	var toll: Dictionary = {"id": "t", "kind": "report", "role": "sexton", "source": "odette", "data": {"night": 1}}
	tolled.cards.append(toll)
	check("sexton:odette" in keys.call(tolled, first), "on the night they say they tolled")
	toll.data.night = 2
	check("sexton:odette" not in keys.call(tolled, first), "and not on another")
	var back: Dictionary = tolled.duplicate(true)
	back.cards.append({"id": "w", "kind": "claim_withdrawn", "source": "bart", "subject": "bart", "data": {"was": "warden", "now": ""}, "observed_at": {"day": 5, "phase": "evening"}})
	check("warden:bart" not in keys.call(back, first) and "warden" in keys.call(back, first), "a claim taken back names nobody")
	tolled.cards.append({"id": "u", "kind": "secret_claim", "subject": "odette", "source": "odette", "data": {"secret_kind": "unrequited", "spell_broken": true}, "observed_at": {"day": 2, "phase": "evening"}})
	var then: Dictionary = first.duplicate(true)
	then.night = 2
	check("unrequited:odette" in keys.call(tolled, first) and "unrequited:odette" not in keys.call(tolled, then), "an Unrequited is offered until the night they give up their love")
	# Someone a Confessor called out that night (Michael, Dec 27). The town had no Confessor: the reading is made here.
	var called: Dictionary = view.duplicate(true)
	var heard: Dictionary = {"id": "h", "kind": "report", "role": "confessor", "source": "odette", "night": 1, "data": {"target": "fenwick", "good": true, "loc": "market"}, "observed_at": {"day": 1, "phase": "night"}}
	called.cards.append(heard)
	var with_call: Array = keys.call(called, first)
	check(with_call.find("confessed:fenwick") == with_call.find("unrequited") - 1 and LampAnswer.choices(called, first).filter(func(c): return c.role == "confessed")[0].group == "gift", "someone called to confess that night is offered, last of the gifts (%s)" % str(with_call))
	check(LampAnswer.text(called, "confessed:fenwick") == "Called to confess (%s)" % Solver.person_name(called, "fenwick"), "in Michael's words")
	check(LampAnswer.toggled(called, first, {}, "confessed:fenwick").positive == ["fenwick"], "choosing them names them as out")
	var next_night: Dictionary = first.duplicate(true)
	next_night.night = 2
	check("confessed:fenwick" not in keys.call(called, next_night), "not on another night")
	heard.data.target = str(first.source)
	check(not keys.call(called, first).any(func(k): return k.begins_with("confessed")), "nor the Lamplighter themself")
	heard.data = {"forgot": true, "loc": "market"}
	check(keys.call(called, first).filter(func(k): return k.begins_with("confessed")) == ["confessed"] and LampAnswer.text(called, "confessed") == "Called to confess", "someone the Confessor can't name is offered, unnamed")
	var unnamed: Dictionary = LampAnswer.toggled(called, first, {}, "confessed")
	check(unnamed.positive.is_empty() and LampAnswer.check(first, unnamed).picked == 1, "and is one person out, naming nobody")
	heard.data = {"target": "fenwick", "good": true, "loc": "market"}
	called.cards.append({"id": "w2", "kind": "claim_withdrawn", "source": "odette", "subject": "odette", "data": {"was": "confessor", "now": ""}, "observed_at": {"day": 5, "phase": "evening"}})
	check("confessed:fenwick" not in keys.call(called, first), "nor on the word of a Confessor who has taken their claim back")
	check(LampAnswer.check(first, {"out": ["warden:bart", "unrequited:bart"]}) == {"count": 1, "picked": 1, "unplaced": 0, "over": false}, "one person chosen for their gift and their Burden is one person out")

	# A Confessor is never out alone (Michael, Dec 30). By hand again: a Confessor on the script, with and without word of whom they called.
	var walks_two: Dictionary = view.duplicate(true)
	walks_two.script_walkers.append("confessor")
	var two: Dictionary = first.duplicate(true)
	two.data = {"count": 2}
	check("confessor" in keys.call(walks_two, two) and "confessed" in keys.call(walks_two, two), "with no Confessor heard from, someone they called is offered too (%s)" % str(keys.call(walks_two, two)))
	check("confessed" not in keys.call(view, two), "but not on a script without one")
	var both: Dictionary = LampAnswer.toggled(walks_two, two, {}, "confessor")
	check(both.out == ["confessor", "confessed"] and LampAnswer.check(two, both).picked == 2, "choosing the Confessor fills two places (%s)" % str(both.out))
	var alone: Dictionary = LampAnswer.toggled(walks_two, two, both, "confessed")
	check(alone.out == ["confessor"] and LampAnswer.check(two, alone).unplaced == 1, "whoever was called can be taken out: they may have been out anyway")
	check(LampAnswer.toggled(walks_two, two, both, "confessor").out.is_empty(), "taking the Confessor out takes both")
	check(LampAnswer.toggled(walks_two, two, {"out": ["confessor"]}, "poisoner").out == ["confessor", "poisoner"], "an answer saved with the Confessor alone is left as it was")
	walks_two.cards.append({"id": "cc", "kind": "claim", "role": "confessor", "subject": "odette", "source": "odette"})
	var call_1: Dictionary = {"id": "h1", "kind": "report", "role": "confessor", "source": "odette", "night": 1, "data": {"target": "fenwick", "good": true, "loc": "market"}, "observed_at": {"day": 1, "phase": "night"}}
	walks_two.cards.append(call_1)
	var told: Dictionary = LampAnswer.toggled(walks_two, two, {}, "confessor:odette")
	check(told.out == ["confessor:odette", "confessed:fenwick"] and "confessed" not in keys.call(walks_two, two), "one who has said whom they called brings that person, by name (%s)" % str(told.out))
	check(told.positive == ["odette", "fenwick"], "and both are named as out")
	# Two who say they're the Confessor: each brings their own.
	walks_two.cards.append({"id": "cd", "kind": "claim", "role": "confessor", "subject": "dorian", "source": "dorian"})
	check(["confessed:fenwick", "confessed"].all(func(k): return k in keys.call(walks_two, two)), "a second claimant who hasn't said adds someone unnamed")
	check(LampAnswer.toggled(walks_two, two, {}, "confessor:dorian").out == ["confessor:dorian", "confessed"], "and brings them")
	check(LampAnswer.toggled(walks_two, two, LampAnswer.toggled(walks_two, two, told, "confessor:dorian"), "confessor:odette").out == ["confessor:dorian", "confessed"], "taking one out leaves the other's")
	call_1.data.target = str(two.source)
	check(LampAnswer.toggled(walks_two, two, {}, "confessor:odette").out == ["confessor:odette"], "called the Lamplighter: they count only others, so it's one")

	var model = CanvasModel.new(view)
	var answer := {}
	for key in ["warden:bart"]:
		answer = model.apply_answer(first, answer, "out", key)
	check(answer.positive == ["bart"] and LampAnswer.check(first, answer) == {"count": 1, "picked": 1, "unplaced": 0, "over": false}, "a claimed role names its claimant in the answer, as picking their face did")
	check(model.apply_answer(first, answer, "out", "warden:bart").out.is_empty(), "and comes out on a second click")
	var evil := {}
	for key in ["demon", "poisoner", "changeling"]:
		evil = model.apply_answer(first, evil, "out", key)
	check(evil.positive.is_empty() and LampAnswer.check(first, evil) == {"count": 1, "picked": 3, "unplaced": 0, "over": true}, "three roles against a count of one can be chosen, and that's what it shows")
	check(model.apply_answer(first, answer, "out", "demon").positive.is_empty(), "with too many chosen, nobody named is passed on")
	check(LampAnswer.check(first, {}).unplaced == 1, "nobody chosen leaves one the player can't place")
	var more: Dictionary = first.duplicate(true)
	more.night = 3   # Agnes, a Medium, was out by then: the same count, on a night made here
	var crowd: Dictionary = model.apply_answer(more, answer, "out", "medium:agnes")
	check(crowd.out.size() == 2 and crowd.positive.is_empty(), "more people named than were counted aren't passed on as the answer")
	check(model.apply_answer(first, answer, "out", "nightwatch:bart") == answer, "a role that isn't offered changes nothing")
	check(model.answer_parts(evil) == ["the Demon, the Poisoner, the Changeling"], "the answer reads back in the order it was given")

	# In a case: it files, it's judged, and it keeps its answer.
	var p: String = model.add_premise("bart", "evil", Vector2.ZERO)
	var node: String = model.nodes.keys().filter(func(id): return model.nodes[id].kind == "evidence" and model.nodes[id].card == first.id)[0]
	model.connect_cards(node, p)
	for held in [evil, answer]:
		model.nodes[node].answers = {first.id: held}
		var value: Dictionary = model.compile(p)
		var judged: Dictionary = Live.test_juror(g, value)
		check(value.answers.get(first.id, {}).get("out", []) == held.out and judged.get("ready", false), "a case with it can be judged (%s)" % str(judged.get("issues", judged.get("category", ""))))
	print("%d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)
