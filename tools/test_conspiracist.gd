## The Conspiracist (workshop/plots.gd; Michael, Dec 31): two people's word against somebody is a plot. An experiment, off in the real game.
## The town is a real deal played to its second meeting, found by a bounded search for somebody who holds two people's claims against a third. The
## Demon's killing and the player's case are then set by hand on that listener's own judgement, so that nothing but the one thing differs.
##   godot --headless --path . --script res://tools/test_conspiracist.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Plots = preload("res://workshop/plots.gd")
const Cx = preload("res://workshop/connections.gd")
const Conspiracist = preload("res://sim/conspiracist.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	_dealt()
	var found: Dictionary = _find()
	check(not found.is_empty(), "found a town where somebody hears two people speak against a third")
	if not found.is_empty():
		_shift(found)
		_ends(found)
		_player(found)
		_spoken(found)
	print("Conspiracist: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _dealt() -> void:
	var plain = Seeds.play_to_meeting(Seeds.SEEDS_FROM, 1, 10)
	check(plain.w.npcs.all(func(n): return not n.plotter), "nobody is one in the real game")
	Plots.count = 2
	var styled = load("res://game/game.gd").new()
	styled.detailed_logging = false
	styled.new_case(Seeds.SEEDS_FROM, 10)
	Plots.count = 0
	check(styled.w.npcs.filter(func(n): return n.plotter).size() == 2, "the experiment deals as many as it's told")
	check(styled.w.npcs.map(func(n): return [n.id, n.role, n.home_block]) == plain.w.npcs.map(func(n): return [n.id, n.role, n.home_block]), "and the rest of the deal is the same")


func _inputs(g, n) -> Dictionary:
	var ins: Array = g._workshop_reason_ctx.get(n.id + ":good", {}).get("rctx", {}).get("inputs", [])
	return ins[9] if ins.size() > 9 and ins[9].has("weigher") else {}


func _apply(i: Dictionary, plots: Dictionary, state: Dictionary = {}, view: Dictionary = {}, held: Array = []) -> Dictionary:
	var st: Dictionary = (i.state if state.is_empty() else state).duplicate()
	st["plots"] = plots
	var v: Dictionary = i.view if view.is_empty() else view
	var h: Array = i.held if held.is_empty() else held
	return Plots.apply(v, i.value, i.weigher, h, st, Cx.refresh(v, i.value, i.weigher, h, st))


func _find() -> Dictionary:
	for s in range(Seeds.SEEDS_FROM, Seeds.SEEDS_FROM + 30):
		var g = Seeds.play_to_meeting(s, 2, 10)
		if g == null:
			continue
		for n in g.w.living_good():
			load("res://sim/mind.gd").refresh_beliefs(g.w, n, " (conspiracist)")
			var i: Dictionary = _inputs(g, n)
			if i.is_empty():
				continue
			var r: Dictionary = _apply(i, {})
			for t in r.plots:
				# One plot, so that nobody in it is also in another.
				if r.plots.size() == 1 and i.state.get("cases", []).is_empty() and r.plots[t].tellers.size() == 2:
					print("  seed %d: %s, on %s, by %s" % [s, n.id, t, r.plots[t].tellers])
					return {"g": g, "n": n, "i": i, "t": t, "plot": r.plots[t], "r": r}
	return {}


func _shift(f: Dictionary) -> void:
	var was: Dictionary = f.r.before_plots
	var now: Dictionary = f.r.posterior
	check(is_equal_approx(now[f.t], was[f.t] / 2.0), "half of what they suspected of the accused is gone (%.2f to %.2f)" % [was[f.t], now[f.t]])
	var tellers: Array = f.plot.tellers.keys()
	var gained: Array = tellers.map(func(p): return now[p] - was[p])
	check(is_equal_approx(gained[0] + gained[1], was[f.t] / 2.0), "and the two who spoke against them have it between them (%+.2f, %+.2f)" % gained)
	var trust: Array = tellers.map(func(p): return float(f.i.weigher.npc_trust.get(p, 0.5)))
	check(is_equal_approx(trust[0], trust[1]) or (gained[0] > gained[1]) == (trust[0] < trust[1]), "more to the one they trust less (%.2f, %.2f)" % trust)
	check(was.keys().all(func(p): return p == f.t or p in tellers or is_equal_approx(was[p], now[p])), "nobody else moves")

	check(f.plot.tellers.values().all(func(c): return c.up >= Plots.BAR - 0.001), "each claim raises real suspicion by itself")


func _ends(f: Dictionary) -> void:
	var teller: String = f.plot.tellers.keys()[0]
	# The claims fade from mind: they still remember the plot.
	var quiet: Array = f.i.held.filter(func(id): return not f.plot.tellers.values().any(func(c): return c.card == id))
	var later: Dictionary = _apply(f.i, {f.t: f.plot}, {}, {}, quiet)
	check(later.plots[f.t].over == "" and later.posterior[f.t] < later.before_plots[f.t] - 0.01, "they remember it when the claims themselves no longer weigh")
	check(_apply(f.i, {}, {}, {}, quiet).plots.is_empty(), "though they'd not have come to it without them")
	# The Demon kills one of the two.
	var view: Dictionary = f.i.view.duplicate(true)
	view.timeline.events.append({"kind": "demon_death", "subjects": [teller], "at": {"day": 2}})
	var over: Dictionary = _apply(f.i, {f.t: f.plot}, {}, view)
	check(over.plots[f.t].over == "killed:" + teller and is_equal_approx(over.posterior[f.t], Cx.refresh(view, f.i.value, f.i.weigher, f.i.held, f.i.state).posterior[f.t]), "the Demon killing a teller ends it")
	check(_apply(f.i, over.plots).plots[f.t].over != "", "and they don't think it again of the same person")
	check(_apply(f.i, {}, {}, view).plots.is_empty(), "the word of someone the Demon has killed never makes a plot")


func _player(f: Dictionary) -> void:
	var cards: Array = f.plot.tellers.values().map(func(c): return c.card)
	var state: Dictionary = f.i.state.duplicate(true)
	var mine: Dictionary = {"key": "case:99", "presenter": "player", "day": int(state.day), "cards": cards, "type": "evil", "target": f.t, "targets": [f.t],
		"suspicious": false, "challenges": {}, "lift_cat": "strong"}
	state["cases"] = state.get("cases", []) + [mine]
	var plain: float = Cx.refresh(f.i.view, f.i.value, f.i.weigher, f.i.held, state).posterior[f.t]
	var case_adds: float = Cx.logit(plain) - Cx.logit(f.r.before_plots[f.t])
	var after: Dictionary = _apply(f.i, f.r.plots, state)
	var got: float = Cx.logit(after.posterior[f.t]) - Cx.logit(f.r.posterior[f.t])
	check(absf(got - maxf(case_adds, 0.0)) < 0.001, "the player's case pushes as hard from where they now are as it would anyone else (%+.2f, %+.2f): %.2f to %.2f" % [got, case_adds, f.r.posterior[f.t], after.posterior[f.t]])
	check(Plots._cases_push(0.3, 0.5, 1) == 0.0 and Plots._cases_push(0.5, 0.3, -1) == 0.0 and Plots._cases_push(0.3, 0.5, 0) < 0.0, "a case never counts against its own side")
	# Told one of the two claims by the player's case and nobody else: no plot.
	state["brought"] = {cards[0]: [f.t]}
	var brought: Dictionary = _apply(f.i, {}, state)
	check(brought.plots.is_empty(), "a claim only the player's case brought isn't one of the two")
	check(brought.posterior[f.t] >= f.r.before_plots[f.t] - 0.0001 or case_adds < 0.0, "so the case doesn't turn them from its target (%.2f, from %.2f)" % [brought.posterior[f.t], f.r.before_plots[f.t]])
	# Then they hear it for themselves.
	state["brought"] = {}
	var then: Dictionary = _apply(f.i, brought.plots, state)
	check(then.plots.has(f.t) and then.posterior[f.t] >= f.r.posterior[f.t] - 0.0001, "the second claim coming later doesn't wipe out what the case added (%.2f, %.2f without the case)" % [then.posterior[f.t], f.r.posterior[f.t]])


func _spoken(f: Dictionary) -> void:
	var n = f.n
	n.plotter = true
	n.workshop_state["connections"]["plots"] = {f.t: f.plot.duplicate(true)}
	var teller: String = f.plot.tellers.keys()[0]
	check(load("res://sim/mind.gd").case_against(f.g.w, n, teller, 1)[0].channel == "plot", "asked why they suspect a teller, the plot is the reason")
	check(Conspiracist.easing(f.g.w, n, f.t) != "", "asked about the accused, they say why they don't suspect them more")
	var lines: Array = []
	Conspiracist.speak(f.g.w, n, lines)
	Conspiracist.speak(f.g.w, n, lines)
	check(lines.size() == 1, "they tell the meeting of it once")
	n.workshop_state.connections.plots[f.t]["over"] = "killed:" + teller
	Conspiracist.speak(f.g.w, n, lines)
	Conspiracist.speak(f.g.w, n, lines)
	check(lines.size() == 2, "and once that it's over, when the Demon kills a teller (%s)" % [lines.map(func(l): return l.text)])
