## "I saw my own face" in the judge (Michael, Dec 22): the Changeling, met wearing the witness's face.
##   - that night's one face was the witness's: a sighting of them then stops telling against them,
##     and everyone else seen that night was likelier really there;
##   - on other nights a Changeling is certain, so a sighting tells a little less;
##   - all of it only as far as the teller is believed, and nothing off a Changeling script, on a
##     night the Sexton tolled, or from the claim by itself.
## The cards are set by hand on a bare town: the judge's rule is under test, not a game's deal.
##   godot --headless --path . --script res://tools/test_own_face_judge.gd
extends SceneTree

const Solver = preload("res://workshop/solver.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Caches = preload("res://workshop/caches.gd")
const Live = preload("res://workshop/live_activity.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Bridge = preload("res://game/workshop_bridge.gd")
const Evidence = preload("res://workshop/live_evidence.gd")
const Connections = preload("res://workshop/connections.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _view(cards: Array, minions: Array = ["changeling", "poisoner", "revenant", "scion"]) -> Dictionary:
	var people: Array = []
	var homes: Dictionary = {"a": "hill", "b": "docks", "c": "market", "d": "square", "e": "market", "f": "square", "g": "docks"}
	for id in homes:
		people.append({"id": id, "name": id, "home": homes[id], "alive": true, "work": ""})
	return {"people": people, "cards": cards, "evil_count": 2, "day": 4, "alignment_epoch": "Original alignment", "live_activity": true,
		"world_options": {"roles": true, "identities": true, "modifiers": ["marked"]}, "script_minions": minions,
		"timeline": {"events": [], "deaths": {}, "death_ticks": {}, "executions": {}}}


func _card(id: String, kind: String, source: String, who: String, night: int, block: String, heard: float = 1.0) -> Dictionary:
	return {"id": id, "fact_id": id, "kind": kind, "source": source, "subject": who, "subjects": [who], "night": night, "block": block,
		"role": "", "data": {}, "observed_at": {"day": night, "phase": "night"}, "hearing_weight": heard, "base_hearing_weight": heard}


## The odds the cards put on `who` being evil.
func _lr(cards: Array, who: String, minions: Array = ["changeling", "poisoner", "revenant", "scion"], fresh: bool = true) -> float:
	if fresh:
		Caches.clear_all()
	var cd: Dictionary = Solver.empty_case()
	cd.cards = cards.map(func(c): return c.id)
	cd.conclusion = {"type": "evil", "target": who, "at": "Original alignment"}
	return float(CaseEval.evaluate(_view(cards, minions), cd).lr)


func _init() -> void:
	# g, from the docks, saw d there on night 1 and c on the hill; b saw c on the docks on night 2.
	var seen_d: Dictionary = _card("sd", "sighting", "g", "d", 1, "docks")
	var home_d: Dictionary = _card("hd", "alibi", "d", "d", 1, "square")
	var seen_c: Dictionary = _card("sc", "sighting", "a", "c", 1, "hill")
	var home_c: Dictionary = _card("hc", "alibi", "c", "c", 1, "market")
	var seen_c2: Dictionary = _card("sc2", "sighting", "b", "c", 2, "docks")
	var home_c2: Dictionary = _card("hc2", "alibi", "c", "c", 2, "market")
	var own: Dictionary = _card("of", "own_face", "d", "d", 1, "docks")
	var half: Dictionary = _card("of", "own_face", "d", "d", 1, "docks", 0.5)

	var d0: float = _lr([seen_d, home_d], "d")
	var d1: float = _lr([seen_d, home_d, own], "d")
	var dh: float = _lr([seen_d, home_d, half], "d")
	print("d, seen and saying home: x%.2f; with their own face told x%.2f, half believed x%.2f" % [d0, d1, dh])
	check(d0 > 2.0 and log(d1) < 0.25 * log(d0), "a sighting of the one whose face was worn hardly tells against them")
	check(d1 >= 1.0, "but the claim earns its teller no credit: a liar gains an excuse, not trust")
	check(dh < d0 and dh > d1, "half believed, it's between the two")
	var c0: float = _lr([seen_c, home_c], "c")
	var c1: float = _lr([seen_c, home_c, own], "c")
	print("c, seen the same night: x%.2f; with d's own face told x%.2f" % [c0, c1])
	check(c1 > c0 * 1.2, "anyone else seen that night was likelier really there")
	var n0: float = _lr([seen_c2, home_c2], "c")
	var n1: float = _lr([seen_c2, home_c2, own], "c")
	print("c, seen another night: x%.2f; with d's own face told x%.2f" % [n0, n1])
	check(n1 < n0 and n1 > 1.0, "on another night a sighting tells a little less, not nothing")
	check(is_equal_approx(_lr([own], "d"), 1.0) and is_equal_approx(_lr([own], "c"), 1.0), "by itself the claim says nothing of its teller or anyone else")
	# Off a Changeling script, and on a night the bell tolled.
	var none: Array = ["poisoner", "revenant", "scion"]
	check(is_equal_approx(_lr([seen_d, home_d], "d", none), _lr([seen_d, home_d, own], "d", none)), "with no Changeling on the script it changes nothing")
	var toll: Dictionary = {"id": "tl", "fact_id": "tl", "kind": "report", "role": "sexton", "source": "f", "night": 1, "data": {"night": 1}, "observed_at": {"day": 1, "phase": "night"}}
	check(is_equal_approx(_lr([seen_d, home_d, toll], "d"), _lr([seen_d, home_d, toll, own], "d")), "nor on a night the Sexton tolled")
	# Answers kept from one hearing aren't used for another.
	_lr([seen_d, home_d, own], "d")
	check(is_equal_approx(_lr([seen_d, home_d, half], "d", ["changeling", "poisoner", "revenant", "scion"], false), dh), "a kept answer isn't used once the teller is believed less")
	# The rule-only estimate the rest of the game asks (SourceDoubt, trust) agrees.
	check(Live.view_face_chance(_view([own]), 1, "d") > 0.99 and Live.view_face_chance(_view([own]), 1, "c") < 0.01, "asked directly, that night's face was d's and nobody else's")
	# Before the Demon's type is known each night is weighed apart: the claim is context for the others.
	var by_id: Dictionary = {}
	for c in [seen_d, seen_c2, own]:
		by_id[c.id] = c
	for it in Connections.items(by_id, by_id.keys(), ["a", "b", "c", "d", "e", "f", "g"], "none"):
		check("of" in it.ids or "of" in it.ctx, "%s is read with the claim" % it.key)
	# The witness's own memory reaches its judge as the card its words make; a made-up one never does.
	var f: Dictionary = Seeds.search_deal(func(g): return {"id": g.w.living_good()[0].id})
	var n = f.g.w.by_id[f.id]
	f.g.w.day = 1
	var mine := func() -> Array:
		var got: Dictionary = Bridge.capture(f.g, [], n.id)
		return got.evidence.filter(func(e): return e.kind == "own_face" and e.id in got.private_evidence)
	n.beliefs.append({"kind": "own_face", "who": n.id, "block": n.home_block, "day": 0, "phase": 3, "how": "window"})
	var told: Dictionary = Evidence.normalize_card({"kind": "own_face", "source": n.id, "subject": [n.id], "block": n.home_block, "day": 0, "phase": 3, "text": "told"})
	check(mine.call().size() == 1 and mine.call()[0].id == told.id, "the witness's memory is the same card its spoken words make")
	n.beliefs[-1]["fake"] = true
	check(mine.call().is_empty(), "a made-up one never reaches the judge")
	print("Own face in the judge: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
