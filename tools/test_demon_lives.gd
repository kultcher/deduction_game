## While the case goes on, the Demon is alive, and everyone in town knows it (Michael, Dec 27; docs/roles/general_rules.md;
## playtest 54667, where the town kept taking dead people for the living Demon on the last day). So nobody dead is the Demon in
## anyone's reckoning, the living are likelier to be it, and each death is news that adds to suspicion.
##   godot --headless --path . --script res://tools/test_demon_lives.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Solver = preload("res://workshop/solver.gd")
const Caches = preload("res://workshop/caches.gd")
const Connections = preload("res://workshop/connections.gd")
const DemonCandidates = preload("res://workshop/demon_candidates.gd")
const Bridge = preload("res://game/workshop_bridge.gd")
const Assess = preload("res://workshop/live_assessment.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_run()
	print("The Demon lives: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _run() -> void:
	# Setup only: a second day's meeting with someone dead and a good soul to ask, who'd think the dead at least 1 in 100 to have been the Demon if the
	# rule didn't say otherwise. With less there's nothing for it to move to the living: in seed 100000 a Dowser's "yes" and then its "no" pointed at the
	# dead person as the Minion, not the Demon (#1771).
	var f: Dictionary = Seeds.search(2, func(g):
		var dead: Array = g.w.npcs.filter(func(n): return not n.alive).map(func(n): return n.id)
		for l in g.w.living_good():
			if dead.is_empty() or not g._workshop_plans.get(l.id + ":good", {}).has("prepared"):
				continue
			var p: Dictionary = g._workshop_plans[l.id + ":good"].prepared
			Caches.clear_all()
			var might: Dictionary = DemonCandidates.of(Solver.as_dealt(p.view), p.listener, p.view.cards.filter(func(c): return not c.get("context_only", false)).map(func(c): return str(c.id)))
			if dead.any(func(d): return float(might.get(d, {"demon": 0.0}).demon) >= 0.01):
				return {"l": l, "dead": dead}
		return {}, 7, Seeds.SEEDS_FROM, 20)
	check(not f.is_empty(), "a second day with someone dead")
	if f.is_empty():
		return
	var pr: Dictionary = f.g._workshop_plans[f.l.id + ":good"].prepared
	var view: Dictionary = pr.view
	var ids: Array = Solver.person_ids(view)
	var gone: Array = f.dead.map(func(p): return ids.find(p))
	check(view.world_options.get("demon_lives", false), "a townsperson's view knows the Demon lives")
	check(Solver.universe(view).all(func(t): return not int(t.demon) in gone), "no town they weigh has a dead Demon")
	check(Solver.universe(view).any(func(t): return gone.any(func(i): return int(t.evil) & (1 << i) != 0)), "though the dead may have been evil")
	var dealt: Dictionary = Solver.as_dealt(view)
	check(Solver.universe(dealt).any(func(t): return int(t.demon) in gone), "as dealt, any of them might have been it")
	check(range(Solver.universe(view).size()).all(func(i): return int(Solver.universe(view)[i].__i) == i), "the towns left are numbered by their place")
	# What a listener believes, with the rule and without it.
	var held: Array = view.cards.filter(func(c): return not c.get("context_only", false)).map(func(c): return str(c.id))
	var believe := func(v: Dictionary) -> Dictionary:
		Caches.clear_all()
		return Connections.refresh(v, Solver.empty_case(), pr.listener, held)
	var with: Dictionary = believe.call(view)
	var without: Dictionary = believe.call(dealt)
	var living: Array = ids.filter(func(p): return p != f.l.id and not p in f.dead)
	var sum := func(r: Dictionary, who: Array) -> float: return who.reduce(func(a, p): return a + float(r[p]), 0.0)
	print("  the living evil %.3f with it, %.3f without; the dead %.3f, %.3f" % [sum.call(with.posterior, living), sum.call(without.posterior, living), sum.call(with.posterior, f.dead), sum.call(without.posterior, f.dead)])
	check(sum.call(with.posterior, living) > sum.call(without.posterior, living), "the living are likelier to be evil")
	check(sum.call(with.posterior, f.dead) < sum.call(without.posterior, f.dead), "and the dead less")
	check(ids.all(func(p): return p == f.l.id or absf(float(with.prior[p]) - float(without.prior[p])) < 1e-9), "suspicion is measured from the same start, so it counts as news")
	var chances: Dictionary = DemonCandidates.of(view, pr.listener, held)
	check(f.dead.all(func(p): return float(chances.get(p, {"demon": 0.0}).demon) == 0.0), "nobody dead is a candidate for the Demon")
	# The Demonologist's own board, and the end of a case good has won.
	var board_ids: Array = range(1, mini(4, f.g.board.size()) + 1)
	var board := func() -> Dictionary: return Assess.prepare(Bridge.capture(f.g, board_ids)).get("view", {})
	var mine: Dictionary = board.call()
	check(not mine.is_empty() and mine.world_options.get("demon_lives", false) and Solver.universe(mine).all(func(t): return not int(t.get("demon", -1)) in gone), "the player's board knows it too")
	f.g.w.game_over = true
	f.g.w.winner = "good"
	check(not board.call().get("world_options", {}).get("demon_lives", false), "but not once the Demon has hanged and the case is over")
	f.g.w.winner = "evil"
	check(board.call().get("world_options", {}).get("demon_lives", false), "if evil won, it's still true")
