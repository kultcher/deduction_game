## A script that deals no secret (the tutorial's) still has worlds: one per evil set, with no
## burden and no holder. Before the fix the world domain built one world per evil set ×
## secret × holder, so a script with no secrets had none, and every case the town judged read
## as impossible ("it contradicts what I know firsthand"; Beadle, #747). An ordinary deal is
## untouched: a burden is always dealt there, and these worlds only appear when none can be.
##   godot --headless --path . --script res://tools/test_no_secret_worlds.gd
extends SceneTree
const Game = preload("res://game/game.gd")
const TutorialCase = preload("res://sim/tutorial_case.gd")
const C = preload("res://sim/content.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Domain = preload("res://workshop/world_domain.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.detailed_logging = false
	g.new_case(TutorialCase.SEED, 7, TutorialCase.case_script(), TutorialCase.scripted())
	var w = g.w
	w.begin_meeting()
	w.end_meeting()
	w.resolve_night()
	w.day = 2
	w.phase = C.MORNING
	w.start_phase()
	var judged: int = 0
	for n in w.living_good():
		var plan: Dictionary = g._workshop_plans.get(n.id + ":good", {})
		if plan.is_empty():
			continue
		var view: Dictionary = plan.prepared.view
		if judged == 0:
			check(view.get("world_options", {}).get("modifiers", ["x"]).is_empty(), "the tutorial's views list no secret")
			var worlds: Array = Domain.worlds(view)
			check(worlds.size() > 0, "a view with no secret still has worlds (%d)" % worlds.size())
			check(worlds.all(func(x): return int(x.holders) == 0 and int(x.marked) == -1 and str(x.modifier) == ""),
				"each holds no burden, no holder and no Marked person")
		var r: Dictionary = CaseEval.evaluate(view, plan.prepared.case, plan.prepared.listener)
		judged += 1
		check(not r.get("impossible", true), "%s's case on day 2 is not impossible" % n.id)
		var ok: bool = true
		for p in r.get("people", {}):
			var post: float = float(r.people[p].get("posterior", -1.0))
			ok = ok and post >= 0.0 and post <= 1.0
		check(ok and not r.get("people", {}).is_empty(), "%s's case gives each person a chance of being evil" % n.id)
	check(judged > 0, "at least one listener judged a case (%d)" % judged)
	print("no-secret worlds: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
