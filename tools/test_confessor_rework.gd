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
	var no_loc: Dictionary = card.duplicate(true)
	no_loc.data.erase("loc")
	check(Solver.confessor_meet_mask(view, no_loc) == -1 and Solver._report_content(view, {"evil": 1 << 2, "marked": -1, "demon": -1}, no_loc, {"positive": []}),
		"without a place the reading narrows nothing, as before")
	print("Confessor rework: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
