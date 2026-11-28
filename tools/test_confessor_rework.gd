## The Confessor rework (docs/design/confessor_rework.md; Michael, Nov 22 and 28): the judge
## side. A forgotten confession names where it was heard, the summoned's workplace or one of
## their two haunts, so someone evil (or the Marked soul) who could have met the Confessor
## there gave it: who works there, who the listener knows haunts it, and anyone whose haunts
## the listener doesn't fully know. Never the Confessor, and only the living that night.
##   godot --headless --path . --script res://tools/test_confessor_rework.gd
extends SceneTree

const Solver = preload("res://workshop/solver.gd")

var checks = 0
var fails = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS " if ok else "FAIL ") + label)


func _init() -> void:
	# a: the Confessor. b works at the smithy; c's two haunts are known (tavern, well); d's
	# are known (smithy, chapel); e's aren't known at all; f was dead by the second night.
	var people: Array = [
		{"id": "a", "name": "a", "home": "square", "work": "mill"},
		{"id": "b", "name": "b", "home": "square", "work": "smithy"},
		{"id": "c", "name": "c", "home": "docks", "work": "wharf"},
		{"id": "d", "name": "d", "home": "docks", "work": "wharf"},
		{"id": "e", "name": "e", "home": "market", "work": "stalls"},
		{"id": "f", "name": "f", "home": "market", "work": "smithy"},
	]
	var view: Dictionary = {"people": people, "regular_haunts": {"c": ["tavern", "well"], "d": ["smithy", "chapel"]},
		"timeline": {"events": [], "deaths": {"f": 2}, "death_ticks": {}, "executions": {}}}
	var card: Dictionary = {"id": "cf", "kind": "report", "role": "confessor", "source": "a", "night": 2,
		"observed_at": {"day": 2, "phase": "night"}, "data": {"forgot": true, "loc": "smithy"}}
	var m: int = Solver.confessor_meet_mask(view, card)
	var who: Array = []
	for i in range(people.size()):
		if (m & (1 << i)) != 0:
			who.append(people[i].id)
	check(who == ["a", "b", "d", "e"], "who could meet at the smithy: its worker, a known regular, one whose haunts aren't known, not the dead (%s)" % str(who))
	var holds = func(evil: int, marked: int, ans: Array = []) -> bool:
		return Solver._report_content(view, {"evil": evil, "marked": marked, "demon": -1}, card, {"positive": ans})
	check(holds.call(1 << 1, -1), "an evil smithy worker gave it")
	check(not holds.call(1 << 2, -1), "not when the only evil soul is known never to be at the smithy")
	check(holds.call(1 << 4, -1), "one whose haunts the listener doesn't know may have")
	check(not holds.call(1 << 0, -1), "never the Confessor itself")
	check(not holds.call(1 << 5, -1), "not someone dead by that night")
	check(holds.call(1 << 2, 3), "a Marked regular registering evil may have")
	check(holds.call((1 << 1) | (1 << 2), -1, ["b"]) and not holds.call((1 << 1) | (1 << 2), -1, ["c"]),
		"a named giver must be one who could meet there")
	# A soul the Revenant's curse turned counts once turned (Codex on #614): e, unknown haunts,
	# converted, is the only evil soul who could have met at the smithy on the second night.
	var cv: Dictionary = view.duplicate(true)
	cv["chronology"] = {"curse": {"from": 0, "until": 100}, "epochs": {}}
	var conv_world: Dictionary = {"evil": 1 << 2, "marked": -1, "demon": -1, "converted": 4}
	check(Solver._report_content(cv, conv_world, card, {"positive": []}), "a turned soul who could have met there gave it, while the curse holds")
	cv.chronology.curse = {"from": 50, "until": 100}
	check(not Solver._report_content(cv, conv_world, card, {"positive": []}), "but not before the curse took them")
	var no_loc: Dictionary = card.duplicate(true)
	no_loc.data.erase("loc")
	check(Solver.confessor_meet_mask(view, no_loc) == -1 and Solver._report_content(view, {"evil": 1 << 2, "marked": -1, "demon": -1}, no_loc, {"positive": []}),
		"without a place the reading narrows nothing, as before")
	# The shared report table follows each listener's haunt knowledge (Codex on #614): c known
	# never at the smithy for one listener, unknown for another.
	var tv: Dictionary = {"people": people, "evil_count": 2, "day": 3, "alignment_epoch": "Original alignment",
		"live_activity": true, "world_options": {"roles": true, "identities": true, "modifiers": ["marked"]}, "regular_haunts": {"c": ["tavern", "well"], "d": ["smithy", "chapel"]},
		"timeline": view.timeline.duplicate(true), "cards": []}
	var tv2: Dictionary = tv.duplicate(true)
	tv2.regular_haunts = {}
	var t1: PackedByteArray = Solver.report_table(tv, card)
	var t2: PackedByteArray = Solver.report_table(tv2, card)
	var u: Array = Solver.universe(tv)
	var agree: bool = t1.size() == u.size() and t2.size() == u.size()
	var differs: bool = false
	for i in range(u.size()):
		var want1: bool = Solver.source_valid(tv, u[i], card) and Solver._report_content(tv, u[i], card, {"positive": []})
		var want2: bool = Solver.source_valid(tv2, u[i], card) and Solver._report_content(tv2, u[i], card, {"positive": []})
		agree = agree and (t1[i] != 0) == want1 and (t2[i] != 0) == want2
		differs = differs or t1[i] != t2[i]
	check(agree and differs, "the report table follows each listener's haunt knowledge, not the first listener's (%d worlds)" % u.size())
	print("Confessor rework: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
