## What a Monitor's reading says, and where the deal seats it (Michael, Dec 28; docs/roles/monitor.md, Part 1):
##   - a broken one never says "a Monitor", nor the role of anyone who passed; it backs an evil passer's bluff, names a Minion that fits the night, or
##     casts doubt on a good person;
##   - a working one with several to choose from names a gift that normally stays home first, on the side the lean picks;
##   - a Demon that walks rarely lives on its street.
##   godot --headless --path . --script res://tools/test_monitor_broken.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Mind = preload("res://sim/mind.gd")
const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const StorytellerDeal = preload("res://sim/storyteller_deal.gd")
const TOWNS := 300

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	_run()
	print("The Monitor: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _script():
	var s = ScriptDef.default_script()
	s.town = s.town.filter(func(r): return r != "monitor") + ["monitor"]
	s.forced = ["monitor"]
	return s


## What a broken Monitor's reading draws from when `who` crossed its street: {plausible, arbitrary}, "~nobody" for nobody. Leaning evil it's a plausible
## one (Storyteller.choose_mistaken). Injected: who passed, to look at the reading alone.
func _pools(w, mon, who: Array) -> Dictionary:
	w.day = 2
	w.phase = C.NIGHT
	return C.role_def("monitor").broken_pools(w, mon, who, str(who[0].role) if not who.is_empty() else "", w.storyteller)


## A working Monitor's reading of a night when `who` crossed its street, leaning `lean`.
func _reads(w, mon, who: Array, lean: String) -> String:
	w.day = 2
	w.phase = C.NIGHT
	w.storyteller.mode = lean
	w.storyteller.lean = lean
	w.night_walkers = who.map(func(m): return {"id": m.id, "block": mon.home_block, "path": [mon.home_block]})
	return str(C.role_def("monitor").generate_reading(w, mon, {}, Mind).data.role)


func _run() -> void:
	var walks := func(m): return bool(C.ROLES.get(str(m.role), {}).get("night_walk", false))
	var d: Dictionary = Seeds.search_deal(func(g):
		var w = g.w
		var mon = w.living_with_role("monitor")
		if mon == null or mon.is_evil() or mon.secret_mod != "":
			return {}
		var good: Array = w.living_good().filter(func(m): return m != mon and m.secret_mod == "")
		var out: Array = good.filter(walks)
		var home: Array = good.filter(func(m): return not walks.call(m))
		var liar: Array = w.npcs.filter(func(m): return m.is_evil() and bool(C.ROLES.get(str(w.evil_plan.bluffs.get(m.id, "")), {}).get("night_walk", false)))
		var plain: Array = w.npcs.filter(func(m): return m.is_evil() and w.evil_plan.bluffs.has(m.id) and not m in liar)
		return {"mon": mon, "out": out, "home": home, "liar": liar[0], "plain": plain[0]} if out.size() >= 2 and home.size() >= 2 and not liar.is_empty() and not plain.is_empty() else {},
		10, Seeds.SEEDS_FROM, 400, _script)
	check(not d.is_empty(), "a deal with a good Monitor, two good people whose gifts walk, two whose don't, and an evil person bluffing one that walks (setup only)")
	if not d.is_empty():
		var w = d.g.w
		var mon = d.mon
		var a = d.out[0]
		var b = d.out[1]
		print("  street %s; out: %s, %s; home: %s; evil: %s as %s, %s" % [mon.home_block, a.role, b.role, d.home[0].role, d.liar.role, w.evil_plan.bluffs[d.liar.id], d.plain.role])
		var minions: Array = w.case_script.minions

		# Which Minions fit is its own draw (FalseMinion, test_false_minion), so what's checked of them here holds for any.
		var p: Dictionary = _pools(w, mon, [a, d.home[0]])
		print("  a %s and a %s passed: %s" % [a.role, d.home[0].role, p])
		var both: Array = p.plausible + p.arbitrary
		check(not "monitor" in both and not a.role in both and not d.home[0].role in both, "broken: never a Monitor, nor anyone who really passed")
		check("~nobody" in p.arbitrary, "it can say nobody passed when someone whose gift walks did, so that they look like a liar")
		check(b.role in p.arbitrary, "or name another's walking gift, though they were elsewhere")
		check(p.arbitrary.all(func(r): return r == "~nobody" or bool(C.ROLES[r].get("night_walk", false))), "never a good gift that stays home")
		var held: Array = w.npcs.filter(func(m): return m.is_evil()).map(func(m): return str(m.role))
		check("poisoner" in held or "poisoner" in p.plausible, "leaning evil, a Minion that fits the night")
		check(both.all(func(r): return not r in held), "and never a Minion in play")
		check(not "~nobody" in _pools(w, mon, [d.home[0]]).arbitrary, "with only a gift that stays home passing, it doesn't say nobody did")
		check(not "~nobody" in _pools(w, mon, []).arbitrary, "nor when nobody did: that would be true")

		var bluff: String = str(w.evil_plan.bluffs[d.liar.id])
		check(_pools(w, mon, [d.liar, d.home[0]]) == {"plausible": [bluff], "arbitrary": []}, "an evil passer bluffing the %s: it names that, leaning or not" % bluff)
		# The whole reading, once, with the poison injected.
		w.night_walkers = [{"id": d.liar.id, "block": mon.home_block, "path": [mon.home_block]}]
		mon.poisoned = true
		check(str(C.role_def("monitor").generate_reading(w, mon, {}, Mind).data.get("role", "")) == bluff, "and that's what a broken gift says")
		mon.poisoned = false

		# Leaning evil, only someone the town suspects is worth the doubt (suspicions injected).
		for g in w.living_good():
			for m in w.npcs:
				g.suspicion[m.id] = 0.9 if m in [d.liar, d.plain, d.home[1]] else 0.1
		check(not "~nobody" in _pools(w, mon, [a]).plausible, "leaning evil, it doesn't doubt someone the town trusts")
		for g in w.living_good():
			g.suspicion[a.id] = 0.95
		check(w.storyteller.is_suspected(w.storyteller.town_rank(w), a.id) and "~nobody" in _pools(w, mon, [a]).plausible, "but it may once the town suspects them")

		# Working: whoever is picked first, a gift that stays home on their side takes their place.
		check(_reads(w, mon, [a, d.home[0]], "neutral") == str(d.home[0].role) and _reads(w, mon, [d.home[0], a, b], "neutral") == str(d.home[0].role), "working: the gift that stays home is named first")
		check(_reads(w, mon, [a, b], "neutral") in [str(a.role), str(b.role)], "with none, one of the walkers")
		check(_reads(w, mon, [a, d.home[0], d.plain], "neutral") in [str(d.home[0].role), str(d.plain.role)], "and it's first only on its own side: never the good walker, but perhaps the evil one")
		var Mon = C.role_def("monitor")
		check(["demon", "vindictus", "breathstealer", "poisoner", "warden"].all(func(r): return not Mon._stays_home(r)) and ["hexer", "revenant", "archivist"].all(func(r): return Mon._stays_home(r)), "a Demon that walks isn't someone who stays home, though a Hexer is")

	# The deal: a fixed cohort of TOWNS deals, seeds from SEEDS_FROM, each dealt afresh to one town and its homes (to save time: a whole new game takes
	# over a second). By chance the Demon would share the Monitor's street in 17%. At -5 it's about 3% (31 of 1,000
	# measured, Dec 29); 1% to 6% is allowed.
	var near: int = 0
	var minion_near: int = 0
	var towns: int = 0
	var fresh = Game.new()
	fresh.detailed_logging = false
	fresh.new_case(Seeds.SEEDS_FROM, 10, _script())
	for i in TOWNS:
		fresh.w.seed_value = Seeds.SEEDS_FROM + i
		StorytellerDeal.curate_setup(fresh.w)
		var g = fresh
		var mon = g.w.living_with_role("monitor")
		if mon == null or mon.is_evil() or C.is_day_demon(str(g.w.demon().role)):
			continue
		towns += 1
		near += int(g.w.demon().home_block == mon.home_block)
		minion_near += int(g.w.npcs.any(func(m): return m.is_evil() and m != g.w.demon() and m.home_block == mon.home_block))
	print("  %d towns: the Demon on the Monitor's street in %d, a Minion in %d" % [towns, near, minion_near])
	check(towns >= 200, "at least 200 towns to count")
	check(near >= towns * 0.01 and near <= towns * 0.06, "the Demon rarely lives on the Monitor's street, but it can")
	check(minion_near >= towns * 0.25, "a Minion still often does")
