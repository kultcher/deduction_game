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


## Hangs `ex` on day 2 with `alive_after` left, one of the dead killed the night after if `killed_since`. Injected: who is dead and when, to look at
## the reading alone.
func _hang(w, digger, ex, alive_after: int, killed_since: bool = false) -> void:
	w.day = 2
	w.phase = C.NIGHT
	for m in w.npcs:
		m.alive = true
		m.death_day = -1
		m.death_cause = ""
	ex.alive = false
	ex.death_day = 2
	ex.death_cause = "executed"
	var gone: Array = w.npcs.filter(func(m): return m != ex and m != digger and m != w.demon()).slice(0, w.npcs.size() - 1 - alive_after)
	for i in gone.size():
		gone[i].alive = false
		gone[i].death_day = 2 if killed_since and i == 0 else 1
		gone[i].death_cause = "demon"
	w.executed_today = ex.id


## Whether a reading of `ex` may say "the Demon": the roles it draws from, for a Marked soul (demon_roles) and for a Minion read by a broken gift.
func _can(w, ex) -> bool:
	var rd = C.role_def("gravedigger")
	return rd.demon_roles(w, ex) == w.case_script.demons and (not ex.is_evil() or rd.mistaken_options(w, ex).arbitrary.any(func(r): return r in w.case_script.demons))


## Whether any of 100 readings of `ex` said it. Only ever asked where none can.
func _ever(w, digger, ex, broken: bool) -> bool:
	digger.poisoned = broken
	var said: bool = range(100).any(func(_i): return str(C.role_def("gravedigger").generate_reading(w, digger, {}, Mind).data.role) in w.case_script.demons)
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
			_hang(w, starter.digger, starter.marked, 6)
			check(not _can(w, starter.marked) and not _ever(w, starter.digger, starter.marked, false), "%s: a Marked soul never reads as the Demon there" % lean)
			check(not _ever(w, starter.digger, starter.marked, true), "%s: nor to a broken gift" % lean)
			_hang(w, starter.digger, starter.minion, 6)
			check(not _can(w, starter.minion) and not _ever(w, starter.digger, starter.minion, true), "%s: nor does a Minion, to a broken gift" % lean)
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
	for ex in [full.marked, full.minion]:
		var who: String = "a Minion, to a broken gift," if ex.is_evil() else "a Marked soul"
		_hang(w, full.digger, ex, 5)
		check(_can(w, ex), "with a Scion on the script and six alive before the hanging, %s can read as the Demon" % who)
		_hang(w, full.digger, ex, 4)
		check(_can(w, ex), "and with five")
		_hang(w, full.digger, ex, 3)
		check(not _can(w, ex) and not _ever(w, full.digger, ex, ex.is_evil()), "but not with four")
		_hang(w, full.digger, ex, 3, true)
		check(_can(w, ex), "one killed the night after the hanging was alive before it")
		var was: String = w.demon().role
		w.demon().role = "hexer"   # injected: its kill comes at night too
		check(_can(w, ex), "a Hexer's victim as well")
		w.demon().role = was
