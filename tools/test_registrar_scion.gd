## A Registrar's true "yes" about a Scion stays true after it rises (Michael, Dec 25). The Scion is on the register, the
## Registrar checks them and hears "yes", and later the Demon is hanged and the Scion takes its place. The judge read every
## town by who the Demon is now, and a Demon is never on a register, so the old "yes" looked false: an honest Registrar
## couldn't be right in the very town that was true.
##   - the reading holds, and the roles fit, in a town where the one checked is the Demon now and someone evil has been hanged since;
##   - not where whoever was hanged was good, or the register has no Scion; hanged before the reading or since, it's the same (Michael, Dec 27);
##   - the player's Workshop search agrees with the judge town by town.
## The view is a real listener's in a real town with a good Registrar and the Scion on its script. The hanging and the reading are set on top.
##   godot --headless --path . --script res://tools/test_registrar_scion.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Solver = preload("res://workshop/solver.gd")
const Roles = preload("res://workshop/role_constraints.gd")
const History = preload("res://workshop/live_history.gd")
const Caches = preload("res://workshop/caches.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_run()
	print("The Registrar and a risen Scion: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _run() -> void:
	var script := func():
		var s = ScriptDef.default_script()
		if not "registrar" in s.town:
			s.town = s.town.slice(0, s.town.size() - 1) + ["registrar"]
		s.minions = ["poisoner", "changeling", "scion", "revenant"]
		s.forced = ["registrar"]
		return s
	# Setup only: a good Registrar, a listener with a judged view, and two others.
	var f: Dictionary = Seeds.search(1, func(g):
		var rg = g.w.living_with_role("registrar")
		if rg == null or rg.is_evil():
			return {}
		for l in g.w.living_good():
			if l != rg and g._workshop_plans.get(l.id + ":good", {}).has("prepared"):
				var o: Array = g.w.living().filter(func(n): return n != rg and n != l)
				return {"rg": rg.id, "l": l.id, "x": o[0].id, "y": o[1].id}
		return {}, 7, Seeds.SEEDS_FROM, 30, script)
	check(not f.is_empty(), "a town with a good Registrar and the Scion on its script")
	if f.is_empty():
		return
	var view: Dictionary = f.g._workshop_plans[f.l + ":good"].prepared.view.duplicate(true)
	view.world_options["identities"] = true
	view.world_options["roles"] = true
	var ids: Array = view.people.map(func(p): return str(p.id))
	var xb: int = 1 << ids.find(f.x)
	var yb: int = 1 << ids.find(f.y)
	var rb: int = 1 << ids.find(f.rg)
	# [the table's say, the role check's] in towns where x is the Demon now, y was evil or not, and the Registrar is good and sound.
	var judge := func(hanged_on: int, roles: Array, y_evil: bool) -> Array:
		var v: Dictionary = view.duplicate(true)
		v.day = 3
		v.timeline = History.from_events([{"kind": "execution", "subjects": [f.y], "at": {"day": hanged_on, "phase": "evening"}, "by": ""}])
		var c: Dictionary = {"id": "yes", "fact_id": "yes", "kind": "report", "source": f.rg, "role": "registrar", "data": {"roles": roles, "target": f.x, "yes": true}, "night": 1,
			"observed_at": {"day": 1, "phase": "night"}, "reported_at": {"day": 2, "phase": "evening"}, "text": "yes"}
		Caches.clear_all()
		var towns: Array = Solver.universe(v)
		var table: PackedByteArray = Solver.report_table(v, c)
		var fits: PackedFloat64Array = Roles.fits_weights(v, towns, [c], {}, {}, true)
		var apart: int = range(towns.size()).filter(func(i): return (table[i] == 1) != Solver._report_holds(v, towns[i], c, {})).size()
		check(apart == 0, "the search agrees with the judge (%d of %d towns apart)" % [apart, towns.size()])
		var here: Array = range(towns.size()).filter(func(i):
			var t: Dictionary = towns[i]
			return int(t.demon) == ids.find(f.x) and int(t.evil) & rb == 0 and (int(t.evil) & yb != 0) == y_evil and str(t.modifier) != "delusional" and int(t.get("converted", -1)) < 0)
		check(not here.is_empty(), "there are such towns (%d)" % here.size())
		return [here.any(func(i): return table[i] == 1), here.any(func(i): return fits[i] > 0.0)]
	var on: Array = ["clerk", "scion", "seer"]
	var rose: Array = judge.call(2, on, true)
	check(rose[0], "a \"yes\" about the Scion still holds once it has risen")
	check(rose[1], "and its place on the register fits")
	check(judge.call(2, on, false) == [false, false], "not where the soul hanged was good: nobody rose")
	check(judge.call(1, on, true) == [true, true], "but where they were hanged before the reading too: a risen Scion is still the Scion on the register (Michael, Dec 27)")
	check(judge.call(1, on, false) == [false, false], "again not where the soul hanged was good")
	check(judge.call(2, ["clerk", "poisoner", "seer"], true) == [false, false], "nor where the Scion isn't on the register")
	_town_hall(view, ids, f)


## A sound "no" is held against the Town Hall as well (Michael, Dec 27): one of two gifts is in play, everyone but x has claimed another, and the
## Registrar was told x holds neither, so nobody can. Only where the "no" would have to be sound: a Delusional's check is a fancy (the register itself
## still holds), someone evil made it up, and an evil x leaves the gift to a real holder behind an evil claim.
func _town_hall(view: Dictionary, ids: Array, f: Dictionary) -> void:
	var v: Dictionary = view.duplicate(true)
	v.day = 3
	v.cards = []
	v.timeline = History.from_events([])
	for r in ["martyr", "medium", "clerk", "seer", "surveyor", "archivist", "gravedigger"]:
		if not r in v.script_town:
			v.script_town.append(r)
	var x: int = ids.find(f.x)
	var rg: int = ids.find(f.rg)
	var gifts: Array = ["clerk", "seer", "surveyor", "archivist", "gravedigger"]
	var held: Array = [{"id": "hall", "fact_id": "hall", "kind": "town_hall", "source": "town", "subject": "", "subjects": [], "role": "", "data": {"roles": ["martyr", "medium"]},
		"observed_at": {"day": 1, "phase": "morning"}, "text": "h"}]
	for p in ids.size():
		if p != x:
			held.append({"id": "c%d" % p, "fact_id": "c%d" % p, "kind": "claim", "source": ids[p], "subject": ids[p], "role": "registrar" if p == rg else gifts.pop_front(), "data": {},
				"observed_at": {"day": 1, "phase": "evening"}, "text": "c"})
	var no: Dictionary = {"id": "no", "fact_id": "no", "kind": "report", "source": f.rg, "role": "registrar", "data": {"roles": ["martyr", "medium", "scion"], "target": f.x, "yes": false}, "night": 1,
		"observed_at": {"day": 1, "phase": "night"}, "reported_at": {"day": 2, "phase": "evening"}, "text": "no"}
	Caches.clear_all()
	var towns: Array = Solver.universe(v)
	var without: PackedFloat64Array = Roles.fits_weights(v, towns, held, {}, {}, true)
	var with_no: PackedFloat64Array = Roles.fits_weights(v, towns, held + [no], {}, {}, true)
	var slip: Dictionary = no.duplicate(true)
	slip.data.roles = ["clerk", "seer", "scion"]   # a "no" about other gifts leaves the Town Hall alone
	var other: PackedFloat64Array = Roles.fits_weights(v, towns, held + [slip], {}, {}, true)
	var of := func(which: Callable) -> Array: return range(towns.size()).filter(func(i): return without[i] > 0.0 and int(towns[i].get("converted", -1)) < 0 and which.call(towns[i]))
	var good := func(t: Dictionary, p: int) -> bool: return int(t.evil) & (1 << p) == 0
	var fancy := func(t: Dictionary) -> bool: return str(t.modifier) == "delusional" and int(t.get("holders", 0)) & (1 << rg) != 0
	var sound: Array = of.call(func(t): return good.call(t, rg) and good.call(t, x) and str(t.modifier) != "delusional")
	check(not sound.is_empty() and sound.all(func(i): return with_no[i] == 0.0), "a sound \"no\" about the only one left who could hold the Town Hall's gift: no such town (%d)" % sound.size())
	check(sound.any(func(i): return other[i] > 0.0), "a \"no\" about other gifts leaves them standing")
	var deluded: Array = of.call(func(t): return good.call(t, rg) and good.call(t, x) and fancy.call(t))
	check(not deluded.is_empty() and deluded.all(func(i): return with_no[i] > 0.0), "a Delusional Registrar's \"no\" rules nothing out (%d)" % deluded.size())
	var liar: Array = of.call(func(t): return not good.call(t, rg) and good.call(t, x))
	check(not liar.is_empty() and liar.all(func(i): return with_no[i] > 0.0), "nor does an evil one's (%d)" % liar.size())
