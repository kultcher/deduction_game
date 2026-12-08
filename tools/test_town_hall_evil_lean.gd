## The Town Hall under the Storyteller (Michael, Dec 8): leaning evil, its "not in play" side never
## shows a role evil is bluffing when another is left to show. A neutral or good lean, or the
## Storyteller off, keeps the old draw, on the Town Hall's own stream either way.
extends SceneTree

const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks: int = 0
var fails: int = 0


func _check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + msg)


func _lean(w, mode: String) -> void:
	w.storyteller.mode = mode
	var d: int = w.day
	w.day = 1
	w.storyteller.read_town(w)
	w.day = d


## One consultation on a fresh record (uses and shown roles reset), on the Town Hall's stream at
## `rng_state`. Returns [the role shown as not in play, the stream's state after].
func _consult(w, rng_state) -> Array:
	w.town_hall_uses_left = 3
	w.town_hall_shown_roles = []
	w.town_hall_day = -1
	if w._town_hall_rng == null:
		w._town_hall_rng = RandomNumberGenerator.new()
	w._town_hall_rng.state = rng_state
	var r: Dictionary = w.consult_town_hall()
	var out: String = ""
	for x in r.get("roles", []):
		if x != r.get("in_play", ""):
			out = x
	return [out, w._town_hall_rng.state]


func _init() -> void:
	# A deal where the record's "not in play" side holds a bluff and something else.
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var w = g.w
		var out_pool: Array = w.case_script.town.filter(func(r): return not (r in w.initial_good_roles))
		var bl: Array = w.town_hall_bluff_roles()
		var has_bluff: bool = out_pool.any(func(r): return r in bl)
		var has_other: bool = out_pool.any(func(r): return not (r in bl))
		return {"ok": true} if has_bluff and has_other else {}, 10)
	_check(not found.is_empty(), "found a deal whose out-of-play roles hold a bluff and a role nobody bluffs")
	if found.is_empty():
		printerr("test_town_hall_evil_lean: no fixture deal found")
		quit(1)
		return
	var w = found.g.w
	w.day = 1
	var bl: Array = w.town_hall_bluff_roles()
	_check(w.bluffs.all(func(r): return r in bl), "the Demon's bluffs are among the roles kept back")
	var probe := RandomNumberGenerator.new()
	probe.seed = 77

	# Leaning evil (the evil setting): never a bluff shown as not in play.
	_lean(w, "evil")
	var shown_bluff: int = 0
	var states_evil: Array = []
	for i in 300:
		probe.seed = 1000 + i
		var res: Array = _consult(w, probe.state)
		if res[0] in bl:
			shown_bluff += 1
		states_evil.append(res[1])
	_check(shown_bluff == 0, "leaning evil: no bluff ever shown as not in play (%d)" % shown_bluff)

	# Neutral, good and off: bluffs come up as before, and every lean leaves the Town Hall's stream
	# exactly where the old draw left it (one roll per pick).
	for mode in ["neutral", "good", "off"]:
		_lean(w, mode)
		var hits: int = 0
		var same_stream: bool = true
		for i in 300:
			probe.seed = 1000 + i
			var res: Array = _consult(w, probe.state)
			if res[0] in bl:
				hits += 1
			if res[1] != states_evil[i]:
				same_stream = false
		_check(hits > 0, "%s: a bluff can still be shown, as before (%d of 300)" % [mode, hits])
		_check(same_stream, "%s: the Town Hall's own stream advances exactly as leaning evil does" % mode)

	# Auto, leaning evil: the lean's share.
	w.storyteller.mode = "auto"
	w.storyteller.lean = "evil"
	var kept: int = 0
	var n_auto: int = 0
	for i in 600:
		probe.seed = 5000 + i
		var res: Array = _consult(w, probe.state)
		n_auto += 1
		if not (res[0] in bl):
			kept += 1
	_check(float(kept) / n_auto > 0.65, "auto, leaning evil: bluffs kept back at least the lean's share (%.3f)" % (float(kept) / n_auto))

	if fails == 0:
		print("test_town_hall_evil_lean: ALL %d CHECKS PASSED" % checks)
		quit(0)
	else:
		printerr("test_town_hall_evil_lean: %d/%d FAILED" % [fails, checks])
		quit(1)
