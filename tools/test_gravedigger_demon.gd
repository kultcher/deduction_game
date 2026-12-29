## A Gravedigger's reading says "the Demon" of someone who wasn't only where a Scion could have risen after them: on the script, with five or more alive
## before the hanging (Michael, Dec 28; docs/roles/gravedigger.md, Part 3, row 1). Otherwise the game would be over, so everyone could tell it was wrong.
##   godot --headless --path . --script res://tools/test_gravedigger_demon.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	_run()
	print("Gravedigger and the Demon: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## A real deal of `sc` with a good Gravedigger, a Marked soul and an ordinary Minion.
func _deal(sc: Callable, npcs: int) -> Dictionary:
	return Seeds.search_deal(func(g):
		var w = g.w
		var digger = w.living_with_role("gravedigger")
		var marked: Array = w.living_good().filter(func(m): return m.secret_mod == "marked" and m != digger)
		var minion: Array = w.npcs.filter(func(m): return m.id in w.initial_minion_ids and m.role != "scion")
		return {"digger": digger, "marked": marked[0], "minion": minion[0]} if digger != null and not marked.is_empty() and not minion.is_empty() else {}, npcs, Seeds.SEEDS_FROM, 200, sc)


## How often `n` readings of the hanged `ex` say "the Demon". Injected: the hanging, how many are alive after it, and the poison, to look at the reading alone.
func _demons(w, digger, ex, alive_after: int, broken: bool, killed_since: bool = false, n: int = 300) -> int:
	w.day = 2
	w.phase = C.NIGHT
	var spare: Array = w.npcs.filter(func(m): return m != ex and m != digger and m != w.demon())
	for m in w.npcs:
		m.alive = true
		m.death_day = -1
		m.death_cause = ""
	ex.alive = false
	ex.death_day = 2
	ex.death_cause = "executed"
	for m in spare.slice(0, w.npcs.size() - 1 - alive_after):
		m.alive = false
		m.death_day = 1
		m.death_cause = "demon"
	if killed_since:
		var victim = spare.filter(func(m): return m.alive)[0]
		victim.alive = false
		victim.death_day = 2
		victim.death_cause = "demon"
	w.executed_today = ex.id
	digger.poisoned = broken
	var said: int = 0
	for i in n:
		var r: Dictionary = C.role_def("gravedigger").generate_reading(w, digger, {}, Mind)
		said += int(str(r.data.role) in w.case_script.demons)
	digger.poisoned = false
	return said


func _run() -> void:
	var starter: Dictionary = _deal(ScriptDef.starter_script, 7)
	check(not starter.is_empty(), "a Lesser Evils deal for it (setup only)")
	if not starter.is_empty():
		var w = starter.g.w
		check(not "scion" in w.case_script.minions, "Lesser Evils has no Scion")
		for lean in ["neutral", "evil"]:
			w.storyteller.mode = lean
			w.storyteller.lean = lean
			check(_demons(w, starter.digger, starter.marked, 6, false) == 0, "%s: a Marked soul never reads as the Demon there" % lean)
			check(_demons(w, starter.digger, starter.minion, 6, true) == 0, "%s: nor does a Minion, to a broken gift" % lean)
			check(_demons(w, starter.digger, starter.marked, 6, true) == 0, "%s: nor a Marked soul, to a broken one" % lean)
	var scion := func():
		var sc = ScriptDef.default_script()
		if not "scion" in sc.minions:
			sc.minions = sc.minions + ["scion"]
		sc.forced = ["gravedigger"]
		return sc
	var full: Dictionary = _deal(scion, 10)
	check(not full.is_empty(), "a ten-person deal with the Scion on the script (setup only)")
	if full.is_empty():
		return
	var w = full.g.w
	w.storyteller.mode = "neutral"
	w.storyteller.lean = "neutral"
	check(_demons(w, full.digger, full.marked, 5, false) > 0, "with a Scion on the script and plenty alive, a Marked soul can read as the Demon")
	check(_demons(w, full.digger, full.minion, 5, true) > 0, "and a Minion can, to a broken gift")
	check(_demons(w, full.digger, full.marked, 4, false) > 0, "five alive before the hanging is enough")
	check(_demons(w, full.digger, full.marked, 3, false) == 0 and _demons(w, full.digger, full.minion, 3, true) == 0, "four aren't")
	check(_demons(w, full.digger, full.marked, 4, false, true) > 0, "one killed since the hanging was alive before it")
