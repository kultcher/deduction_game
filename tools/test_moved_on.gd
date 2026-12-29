## Whom a case moved a listener on more than its own subject (Michael, Dec 29; playtest 90566: five agreed with the case against Jory,
## which had really moved them on Desmond). GamePresentation.moved_on, which game/response_bundles.gd words.
## The town is a real deal. The suspicions are placed: before, as they stand; after, moved as each check says.
##   godot --headless --path . --script res://tools/test_moved_on.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const GP = preload("res://game/game_presentation.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var f: Dictionary = Seeds.search_deal(func(g):
		var good: Array = g.w.living_good()
		return {"n": good[0], "t": good[1], "x": good[2], "y": good[3], "m": g.w.minion(), "d": g.w.demon()} if g.w.minion() != null and g.w.minion().shadow != null and g.w.demon() != null else {}, 10)
	check(not f.is_empty(), "a town (setup only)")
	if not f.is_empty():
		_run(f)
	print("Moved on somebody else: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _run(f: Dictionary) -> void:
	var w = f.g.w
	var was: Dictionary = {}
	for m in w.npcs:
		was[m.id] = 0.3
	# How far each moved, and how far the case moved the listener toward its claim.
	var on := func(n, mind, moves: Dictionary, toward: float) -> String:
		mind.suspicion = was.duplicate()
		for id in moves:
			mind.suspicion[id] = 0.3 + float(moves[id])
		return GP.moved_on(w, n, mind, was, f.t.id, toward)
	check(on.call(f.n, f.n, {f.t.id: 0.05, f.x.id: 0.30}, 0.05) == f.x.id, "far more on somebody else: them")
	check(on.call(f.n, f.n, {f.t.id: 0.40, f.x.id: 0.30}, 0.40) == "", "more on the accused: nobody")
	check(on.call(f.n, f.n, {f.t.id: 0.05, f.x.id: 0.10}, 0.05) == "", "more, but not a lot: nobody")
	check(on.call(f.n, f.n, {f.x.id: 0.20, f.y.id: 0.35}, 0.0) == f.y.id, "two of them: whoever moved most")
	check(on.call(f.n, f.n, {f.x.id: -0.28}, 0.0) == "", "somebody cleared: nobody")
	check(on.call(f.n, f.n, {f.t.id: -0.25, f.x.id: 0.20}, 0.25) == "" and on.call(f.n, f.n, {f.t.id: -0.05, f.x.id: 0.20}, 0.05) == f.x.id, "a defence is weighed by how far it cleared its subject")
	f.x.alive = false
	check(on.call(f.n, f.n, {f.x.id: 0.35}, 0.0) == "", "nor anybody dead")
	f.x.alive = true
	# A Minion answers as its good self.
	var self_ = f.m.shadow
	check(on.call(f.m, self_, {f.x.id: 0.30}, 0.05) == f.x.id, "a Minion's good self, moved on a good person: them")
	check(on.call(f.m, self_, {f.d.id: 0.35, f.x.id: 0.30}, 0.05) == "", "moved most on its Demon: nothing, and not the next name down")
	check(GP.moved_on(w, f.m, f.m, was, f.t.id, 0.0) == "", "and without a good self, nothing")
