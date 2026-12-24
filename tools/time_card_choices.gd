## PROTOTYPE, mock/card-choices: never to be merged. Times "how well does each option explain what I hold"
## (workshop/choice_fit.gd) for every good listener on playtest 84166's Day 4 board.
##   godot --headless --path . --script res://tools/time_card_choices.gd [-- --repeat 3]
## "cold": the solver's caches cleared first, as for a town hearing something new. "again": asked straight after.
## The choices and their figures are printed too, and must come out the same after a speed change.
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Fit = preload("res://workshop/choice_fit.gd")
const Solver = preload("res://workshop/solver.gd")
const Mind = preload("res://sim/mind.gd")

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var args: Array = OS.get_cmdline_user_args()
	var repeat: int = int(args[args.find("--repeat") + 1]) if "--repeat" in args else 3
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day4.town")).g
	var totals: Dictionary = {"before": 0.0, "cold": 0.0, "again": 0.0, "options": 0.0}
	var heard: int = 0
	for n in g.w.living_good():
		Mind.refresh_beliefs(g.w, n, "")
		var plan: Dictionary = g._workshop_plans.get(n.id + ":good", {})
		if not plan.get("ready", false):
			print("%s: no plan" % n.id)
			continue
		var adj: Dictionary = Fit.weighed(plan, n.ledger)
		var held: Array = plan.prepared.case.cards
		var best: Dictionary = {"before": 1e9, "cold": 1e9, "again": 1e9, "options": 1e9}
		var stages: Dictionary = {}
		var fits: Dictionary = {}
		for r in range(repeat):
			preload("res://workshop/caches.gd").clear_all()
			Solver.universe(adj.view)   # built once per town, so not charged to a listener
			var t: int = Time.get_ticks_usec()
			var before: PackedFloat64Array = Fit.worlds(adj.view, adj.listener, [])
			best.before = minf(best.before, (Time.get_ticks_usec() - t) / 1000.0)
			SolverBackend.profiling_enabled = r == repeat - 1
			SolverBackend.reset_profile()
			t = Time.get_ticks_usec()
			var after: PackedFloat64Array = Fit.worlds(adj.view, adj.listener, held)
			best.cold = minf(best.cold, (Time.get_ticks_usec() - t) / 1000.0)
			if SolverBackend.profiling_enabled:
				for s in SolverBackend._stage_usec:
					if SolverBackend._stage_usec[s] > 500:
						stages[s] = snappedf(SolverBackend._stage_usec[s] / 1000.0, 0.1)
			SolverBackend.profiling_enabled = false
			t = Time.get_ticks_usec()
			Fit.worlds(adj.view, adj.listener, held)
			best.again = minf(best.again, (Time.get_ticks_usec() - t) / 1000.0)
			t = Time.get_ticks_usec()
			for id in held:
				var card: Dictionary = Solver.card_by_id(adj.view, id)
				var ask: Dictionary = Fit.choice(card)
				if not ask.is_empty() and not (n.id in ask.options) and not after.is_empty():
					fits[str(card.source) + " " + str(card.role) + " " + str(int(card.get("night", card.observed_at.day)))] = Fit.fit(adj.view, before, after, ask)
			best.options = minf(best.options, (Time.get_ticks_usec() - t) / 1000.0)
		heard += 1
		for k in totals:
			totals[k] += best[k]
		print("%s: %d cards | no evidence %.0f ms, all evidence cold %.0f ms, again %.0f ms, reading %d choices %.1f ms | %s" % [n.id, held.size(), best.before, best.cold, best.again, fits.size(), best.options, stages])
		for k in fits:
			print("    %s: %s" % [k, ", ".join(PackedStringArray(fits[k].keys().map(func(p): return "%s x%.4f" % [p, fits[k][p]])))])
	print("TOTAL, %d listeners: %s ms" % [heard, totals])
	quit()
