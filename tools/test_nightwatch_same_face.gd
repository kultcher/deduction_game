## The Night Watch sees the same face twice (Michael, Dec 12: read it literally; BACKLOG
## Priority 5): a list naming one face twice says the Changeling wore it on that block that
## night, so a living Changeling was out there. In a world with no living Changeling the list
## can't hold as told: its teller is evil or its gift was broken. It says nothing about who.
##   godot --headless --path . --script res://tools/test_nightwatch_same_face.gd
## The reading is made by hand: a real watch names a face twice only when a dealt Changeling
## wears someone also out on its block, which a deal rarely shows on cue. Its content is one the
## sim can produce (sim/roles/nightwatch.gd generate_reading).
extends SceneTree

const Solver = preload("res://workshop/solver.gd")
const Roles = preload("res://workshop/role_constraints.gd")
const LiveAssessment = preload("res://workshop/live_assessment.gd")

var checks = 0
var fails = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS " if ok else "FAIL ") + label)


func _view(cards: Array, minions: Array) -> Dictionary:
	var homes: Dictionary = {"a": "hill", "b": "docks", "c": "market", "d": "square", "e": "market", "f": "square", "g": "docks"}
	var people: Array = []
	for id in ["a", "b", "c", "d", "e", "f", "g"]:
		people.append({"id": id, "name": id, "home": homes[id], "alive": true, "work": "mill"})
	return {"people": people, "cards": cards, "evil_count": 2, "day": 3, "alignment_epoch": "Original alignment",
		"world_options": {"roles": true, "identities": true, "modifiers": []}, "script_minions": minions,
		"timeline": {"events": [], "deaths": {}, "death_ticks": {}, "executions": {}}}


func _watch(seen: Array) -> Dictionary:
	return {"id": "nw", "fact_id": "nw", "kind": "report", "source": "a", "role": "nightwatch", "night": 1,
		"data": {"block": "docks", "seen": seen}, "hearing_weight": 1.0, "observed_at": {"day": 2, "phase": "morning"}}


## Worlds where the watcher is good that the role check lets the list hold in.
func _good_fits(cards: Array, minions: Array) -> int:
	var v: Dictionary = _view(cards, minions)
	var universe: Array = Solver.universe(v)
	var w: Array = Array(Roles.fits_weights(v, universe, cards, {}))
	var n: int = 0
	for i in range(universe.size()):
		if w[i] > 0.0 and (int(universe[i].evil) & 1) == 0:
			n += 1
	return n


func _init() -> void:
	var once: Array = [_watch(["b"])]
	var twice: Array = [_watch(["b", "b"])]
	var with_cl: Array = ["changeling", "poisoner"]
	var without: Array = ["poisoner", "maniac"]
	check(_good_fits(once, without) > 0 and _good_fits(once, with_cl) > 0, "(fixture) a list naming b once holds from a good watcher on either script")
	check(_good_fits(twice, without) == 0, "b named twice, with no Changeling on the script: a good, sound watcher can't have seen it (%d worlds)" % _good_fits(twice, without))
	check(_good_fits(twice, with_cl) > 0, "with one on the script it can (%d worlds)" % _good_fits(twice, with_cl))
	# With every soul alive and one Minion, that Minion can always be the Changeling, so the
	# list holds in every good-watcher world the single name does; an evil watcher's list, or a
	# broken gift, is left to the rest of the judge, as for any reading.
	check(_good_fits(twice, with_cl) == _good_fits(once, with_cl), "it holds wherever the single name does, a living Minion able to be it (%d, %d)" % [_good_fits(twice, with_cl), _good_fits(once, with_cl)])
	# A broken watcher (Codex on #957): in play, in a world where the good watcher is the
	# Delusional holder, the list says anything, so a repeat needs no Changeling there (shared
	# Delusion doubt, Michael, Nov 22). The healthy watcher in the same deal still can't.
	var dv: Dictionary = _view(twice, without)
	dv.world_options.modifiers = ["delusional"]
	dv["live_activity"] = true
	var deluded: Dictionary = {"evil": (1 << 5) | (1 << 6), "demon": 5, "marked": -1, "modifier": "delusional", "holders": 1 << 0}
	check(Roles.fit_weight(dv, deluded, twice, {}, {}, true) > 0.0, "a Delusional watcher naming b twice, no Changeling on the script, leaves the world standing")
	var bystander: Dictionary = deluded.duplicate(true)
	bystander.holders = 1 << 1
	check(Roles.fit_weight(dv, bystander, twice, {}, {}, true) == 0.0, "a Delusional bystander doesn't excuse a healthy watcher")
	var ids: Array = ["a", "b", "c", "d", "e", "f", "g"]
	check(LiveAssessment._seen_valid(["b", "b"], ids) and LiveAssessment._seen_valid(["c", "b", "b"], ids), "the evidence keeps a face named twice")
	check(not LiveAssessment._seen_valid(["b", "b", "b"], ids) and not LiveAssessment._seen_valid(["z"], ids), "but not three times, nor a stranger")
	# The watcher's conclusion after a face seen twice (Michael, Dec 12: Herald's tag (A)), only
	# with the Changeling on the script. The script's minion list is set by hand here: the tag
	# reads only whether the Changeling is on it.
	var g = preload("res://game/game.gd").new()
	g.detailed_logging = false
	g.new_case(1, 7)
	var w = g.w
	var ids2: Array = w.living().map(func(x): return x.id)
	var NW = preload("res://sim/roles/nightwatch.gd")
	var saved: Array = w.case_script.minions.duplicate()
	w.case_script.minions = saved.filter(func(r): return r != "changeling")
	check(NW._changeling_tag(w, [ids2[0], ids2[0]]) == "", "no Changeling on the script: no tag")
	w.case_script.minions = saved + ["changeling"]
	var one: String = NW._changeling_tag(w, [ids2[1], ids2[0], ids2[0]])
	check(one == ". One of those wasn't really %s. A Changeling, I'd wager." % w.by_id[ids2[0]].name, "one name doubled names it (%s)" % one)
	check(NW._changeling_tag(w, [ids2[1], ids2[1], ids2[0], ids2[0]]).begins_with(". Not all of those were who they seemed."), "two doubled: 'Not all of those were who they seemed'")
	check(NW._changeling_tag(w, [ids2[0], ids2[1]]) == "", "no face twice: no tag")
	w.case_script.minions = saved
	print("Night Watch same face: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
