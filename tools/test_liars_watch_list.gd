## Whom a lying Night Watch says it didn't see says next to nothing (playtest 35941, Hollis's lists
## against Dorian; Michael, Dec 21). An evil soul bluffing the Night Watch says it didn't see them out on
## the home block of a claimed Lamplighter, who walked every block that night. Where the watcher is
## evil, the listener's view of the Lamplighter must barely move; where it's good, the report is a real
## contradiction and must count.
## The deal is a real one (FixtureSeeds.search_deal): a good Lamplighter who claims it, and a Minion
## who claims the Night Watch and tells the false report, as sim/roles/nightwatch.gd's bluff words it.
##   godot --headless --path . --script res://tools/test_liars_watch_list.gd
extends SceneTree

const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Mind = preload("res://sim/mind.gd")
const C = preload("res://sim/content.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Solver = preload("res://workshop/solver.gd")
const ScriptDef = preload("res://sim/script_def.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error("FAIL: " + label)


## The chance `target` is evil among the worlds where `watcher` is evil, and where it's good, from
## these cards alone.
func _split(view: Dictionary, cards: Array, listener: String, target: String, watcher: String) -> Dictionary:
	var case_: Dictionary = Solver.empty_case()
	case_.cards = cards
	case_.conclusion = {"type": "evil", "target": target, "at": view.get("alignment_epoch", "Original alignment")}
	CaseEval.captured = []
	CaseEval.capture_worlds = true
	CaseEval.evaluate(view, case_, {"id": listener, "name": listener, "trust": 0.5, "insight": 0.5, "npc_trust": {}, "suspicion": {},
		"knowledge": {"self": listener, "good": [listener]}, "reading_reliability": {}})
	CaseEval.capture_worlds = false
	var weights: Array = Array(CaseEval.captured[-1].worlds)
	var worlds: Array = Solver.universe(view)
	var wi: int = 1 << Solver.person_index(view, watcher)
	var ti: int = 1 << Solver.person_index(view, target)
	var sums: Dictionary = {true: [0.0, 0.0], false: [0.0, 0.0]}
	for i in range(worlds.size()):
		var lies: bool = (int(worlds[i].evil) & wi) != 0
		sums[lies][0] += weights[i]
		if int(worlds[i].evil) & ti:
			sums[lies][1] += weights[i]
	return {"lies": sums[true][1] / maxf(sums[true][0], 1e-12), "honest": sums[false][1] / maxf(sums[false][0], 1e-12)}


func _odds(p: float) -> float:
	return p / maxf(1.0 - p, 1e-9)


func _init() -> void:
	var found: Dictionary = FixtureSeeds.search_deal(func(g) -> Dictionary:
		var lamp: Array = g.w.living_good().filter(func(n): return n.role == "lamplighter")
		var liar: Array = g.w.npcs.filter(func(n): return n.is_evil() and not C.is_demon(n.role))
		var hears: Array = g.w.living_good().filter(func(n): return n.role not in ["lamplighter", "nightwatch"])
		return {"lamp": lamp[0], "liar": liar[0], "hears": hears[0]} if not lamp.is_empty() and not liar.is_empty() and not hears.is_empty() else {}, 10)
	check(not found.is_empty(), "a deal with a good Lamplighter and a Minion")
	if not found.is_empty():
		var g = found.g
		var w = g.w
		var lamp = found.lamp
		var liar = found.liar
		var hears = found.hears
		w.day = 2
		FixtureSeeds.inject_claim(lamp, "lamplighter")
		FixtureSeeds.inject_claim(liar, "nightwatch")
		Mind.hear_claim(w, hears, lamp.id, "lamplighter", 1.0, "told")
		var entry: Dictionary = {"day": 1, "phase": 3, "role": "nightwatch", "shared": true, "fake": true, "data": {"block": lamp.home_block, "who": lamp.id, "out": false},
			"text": "I watched %s: I didn't see %s out" % [C.block_name(lamp.home_block), lamp.name]}
		liar.info_log.append(entry)
		Mind.apply_info(w, hears, liar, entry, 1.0)
		g._workshop_evaluations.erase(hears.id + ":good")
		w.defer_beliefs = false
		Mind.refresh_beliefs(w, hears, " (test)")
		var view: Dictionary = g._workshop_plans.get(hears.id + ":good", {}).get("prepared", {}).get("view", {})
		var claim: Array = view.get("cards", []).filter(func(c): return str(c.kind) == "claim" and str(c.get("source", "")) == lamp.id).map(func(c): return c.id)
		var list: Array = view.get("cards", []).filter(func(c): return str(c.kind) == "report" and str(c.get("role", "")) == "nightwatch" and str(c.get("source", "")) == liar.id).map(func(c): return c.id)
		check(claim.size() == 1 and list.size() == 1, "the listener holds the Lamplighter's claim and the false report (seed %d)" % int(found.get("seed", -1)))
		if claim.size() == 1 and list.size() == 1:
			var before: Dictionary = _split(view, claim, hears.id, lamp.id, liar.id)
			var after: Dictionary = _split(view, claim + list, hears.id, lamp.id, liar.id)
			var lr_lies: float = _odds(after.lies) / _odds(before.lies)
			var lr_honest: float = _odds(after.honest) / _odds(before.honest)
			check(lr_lies < 2.0, "where the watcher is lying, \"I didn't see them out\" barely moves the Lamplighter (%.2f to %.2f, x%.1f)" % [before.lies, after.lies, lr_lies])
			check(lr_honest > 2.0 * lr_lies and lr_honest > 2.0, "where the watcher is honest, it counts (%.2f to %.2f, x%.1f)" % [before.honest, after.honest, lr_honest])
	print("Liar's watch list: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
