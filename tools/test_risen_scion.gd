## What an Archivist or a Chronicler learned at the start of the case stays true after a Scion rises (Michael, Dec 27; playtest 84166:
## Kiran the Archivist truly found Agnes the Scion, and once Agnes was the Demon the judge took that for a lie). As the Registrar's
## does (test_registrar_scion, Dec 25): the Scion was a Minion then, and the Demon it took over from wasn't.
## Each is checked in towns where x is the Demon now and y was hanged; the player's Workshop search agrees with the judge town by town.
## The view is a real listener's in a real town with the Scion on its script. The hanging and the readings are set on top.
##   godot --headless --path . --script res://tools/test_risen_scion.gd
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
	print("A risen Scion: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _run() -> void:
	var script := func():
		var s = ScriptDef.default_script()
		if not "chronicler" in s.town:
			s.town = s.town.filter(func(r): return r != "sexton") + ["chronicler"]
		s.minions = ["poisoner", "changeling", "scion", "revenant"]
		s.forced = ["archivist"]
		return s
	# Setup only: a good Archivist, a listener with a judged view, and four others.
	var f: Dictionary = Seeds.search(1, func(g):
		var ar = g.w.living_with_role("archivist")
		if ar == null or ar.is_evil():
			return {}
		for l in g.w.living_good():
			if l != ar and g._workshop_plans.get(l.id + ":good", {}).has("prepared"):
				return {"ar": ar.id, "l": l.id, "o": g.w.living().filter(func(n): return n != ar and n != l).map(func(n): return n.id)}
		return {}, 7, Seeds.SEEDS_FROM, 30, script)
	check(not f.is_empty(), "a town with a good Archivist and the Scion on its script")
	if f.is_empty():
		return
	var view: Dictionary = f.g._workshop_plans[f.l + ":good"].prepared.view.duplicate(true)
	view.world_options["identities"] = true
	view.world_options["roles"] = true
	var ids: Array = view.people.map(func(p): return str(p.id))
	var x: String = f.o[0]
	var y: String = f.o[1]
	# [the table's say, the role check's] in towns where x is the Demon now, y was evil or not, and everyone else named is good and sound.
	var judge := func(role: String, data: Dictionary, y_evil: bool, night: int, x_first: bool = false) -> Array:
		var v: Dictionary = view.duplicate(true)
		v.day = 3
		v.timeline = History.from_events(([{"kind": "demon_death", "subjects": [x], "at": {"day": 1, "phase": "night"}, "by": ""}] if x_first else []) + [{"kind": "execution", "subjects": [y], "at": {"day": 2, "phase": "evening"}, "by": ""}])
		var c: Dictionary = {"id": "r", "fact_id": "r", "kind": "report", "source": f.ar, "role": role, "data": data, "night": night,
			"observed_at": {"day": night, "phase": "night"}, "reported_at": {"day": 2, "phase": "evening"}, "text": "r"}
		if x_first:
			v.world_options.erase("demon_lives")  # a live case has no town with a dead Demon to ask this of
		Caches.clear_all()
		var towns: Array = Solver.universe(v)
		var table: PackedByteArray = Solver.report_table(v, c)
		var fits: PackedFloat64Array = Roles.fits_weights(v, towns, [c], {}, {}, true)
		var apart: int = range(towns.size()).filter(func(i): return (table[i] == 1) != Solver._report_holds(v, towns[i], c, {})).size()
		check(apart == 0, "%s: the search agrees with the judge (%d of %d towns apart)" % [role, apart, towns.size()])
		var named: Array = data.get("pair", data.get("trio", [])).filter(func(p): return p != x and p != y) + [f.ar]
		var here: Array = range(towns.size()).filter(func(i):
			var t: Dictionary = towns[i]
			# A Marked soul may look like a Minion, and a Delusional reader's gift is broken: neither is what's asked here.
			return int(t.demon) == ids.find(x) and (int(t.evil) & (1 << ids.find(y)) != 0) == y_evil and str(t.modifier) != "delusional" and int(t.get("converted", -1)) < 0 \
				and (role == "chronicler" or str(t.modifier) != "marked") and named.all(func(p): return int(t.evil) & (1 << ids.find(p)) == 0))
		check(not here.is_empty(), "there are such towns (%d)" % here.size())
		return [here.any(func(i): return table[i] == 1), here.any(func(i): return fits[i] > 0.0)]
	var pair: Array = [x, f.o[2]]
	check(judge.call("archivist", {"pair": pair, "role": "scion"}, true, 0) == [true, true], "an Archivist who found the Scion is still right once it has risen")
	check(judge.call("archivist", {"pair": pair, "role": "scion"}, false, 0) == [false, false], "not where the soul hanged was good: nobody rose")
	check(judge.call("archivist", {"pair": pair, "role": "poisoner"}, true, 0) == [false, false], "nor where they found another Minion")
	var trio: Array = [x, f.o[2], f.o[3]]
	check(judge.call("chronicler", {"trio": trio}, true, 2)[0], "a Chronicler whose three held the Scion is still right once it has risen")
	check(not judge.call("chronicler", {"trio": trio}, false, 2)[0], "not where the soul hanged was good")
	check(judge.call("archivist", {"pair": pair, "role": "scion"}, true, 0, true) == [false, false], "nor where the one now called the Demon was dead before that hanging (Codex on #1558)")
	check(not judge.call("chronicler", {"trio": trio}, true, 2, true)[0], "and so for the Chronicler")
	_one_past(f, view, ids, x, y)


## Readings of the case's beginning are of one past: whoever today's Demon rose after was the Demon then, not a Minion (playtest 84166:
## Edda the Chronicler's three needed Nisha to have been a Minion, so Agnes hadn't risen when Nisha was hanged; Bailiff, Dec 27).
func _one_past(f: Dictionary, view: Dictionary, ids: Array, x: String, y: String) -> void:
	var ch: String = f.o[4]
	var a: String = f.o[2]
	var b: String = f.o[3]
	var v: Dictionary = view.duplicate(true)
	v.day = 3
	v.timeline = History.from_events([{"kind": "execution", "subjects": [y], "at": {"day": 2, "phase": "evening"}, "by": ""}])
	Caches.clear_all()
	var towns: Array = Solver.universe(v)
	# Towns where x is the Demon now, y was evil, and everyone else named is good and sound.
	var here: Array = range(towns.size()).filter(func(i):
		var t: Dictionary = towns[i]
		return int(t.demon) == ids.find(x) and int(t.evil) & (1 << ids.find(y)) != 0 and not str(t.modifier) in ["delusional", "marked"] and int(t.get("converted", -1)) < 0 \
			and [f.ar, ch, a, b].all(func(p): return int(t.evil) & (1 << ids.find(p)) == 0))
	check(not here.is_empty(), "there are towns to ask about both readings (%d)" % here.size())
	var card := func(role: String, source: String, data: Dictionary, night: int) -> Dictionary:
		return {"id": role, "fact_id": role, "kind": "report", "source": source, "role": role, "data": data, "night": night,
			"observed_at": {"day": night, "phase": "night"}, "reported_at": {"day": 3, "phase": "evening"}, "text": role}
	var fit := func(cards: Array) -> bool:
		Caches.clear_all()
		var fits: PackedFloat64Array = Roles.fits_weights(v, towns, cards, {}, {}, true)
		return here.any(func(i): return fits[i] > 0.0)
	var found := func(who: String) -> Dictionary: return card.call("archivist", f.ar, {"pair": [who, a], "role": "scion"}, 0)
	var three := func(who: String) -> Dictionary: return card.call("chronicler", ch, {"trio": [who, a, b]}, 2)
	check(fit.call([found.call(x)]) and fit.call([three.call(y)]), "each alone may be true: x was the Scion, or y was a Minion")
	check(not fit.call([found.call(x), three.call(y)]), "not both: if x rose, y was the Demon then")
	check(fit.call([found.call(x), three.call(x)]), "both may be, where the Chronicler's three held x")
	check(fit.call([found.call(y), three.call(y)]), "and where y was the Scion, and x the Demon all along")
	check(not fit.call([found.call(y), three.call(x)]), "but not where the three need x to have been the Scion, and the Archivist found it was y")
	# Codex on #1571: the Registrar heard "yes" about x, the Scion then.
	var yes: Dictionary = card.call("registrar", f.l, {"roles": ["clerk", "scion", "seer"], "target": x, "yes": true}, 1)
	var later_no: Dictionary = card.call("registrar", f.l, {"roles": ["clerk", "scion", "seer"], "target": x, "yes": false}, 2)
	var later_yes: Dictionary = later_no.merged({"data": {"roles": ["clerk", "scion", "seer"], "target": x, "yes": true}}, true)
	var saw := func(who: String) -> Dictionary: return card.call("seer", f.l, {"pair": [who, b], "yes": true}, 1)
	var grave: Dictionary = card.call("gravedigger", f.l, {"executed": y, "role": "demon"}, 2)
	here.assign(here.filter(func(i): return int(towns[i].evil) & (1 << ids.find(f.l)) == 0))   # in place: the helpers above hold this list
	check(fit.call([grave, three.call(x)]) and not fit.call([grave, three.call(y)]), "a Gravedigger who found the Demon in y fits only the first")
	check(fit.call([grave, later_yes.merged({"source": ch}, true)]), "and agrees with a Registrar told \"yes\" about x after it rose, where the judge once ruled out the true town (Codex on #1571)")
	check(fit.call([yes, three.call(x)]) and fit.call([yes, found.call(x)]) and fit.call([yes, found.call(x), three.call(x)]), "a Registrar told x held one of the roles, the Scion's among them, agrees with both")
	check(not fit.call([yes, three.call(y), found.call(x)]), "and doesn't mend two that clash")
	check(fit.call([saw.call(y), found.call(x)]) and fit.call([saw.call(y), three.call(x)]), "a Seer who found the Demon by y before y was hanged agrees with both")
	var weight := func(cards: Array) -> float:
		Caches.clear_all()
		var fits: PackedFloat64Array = Roles.fits_weights(v, towns, cards, {}, {}, true)
		return here.map(func(i): return fits[i]).max()
	check(not fit.call([later_no, three.call(x)]) and not fit.call([later_no, found.call(x)]), "a Registrar told \"no\" about x once x had risen can't be: the risen Scion is the Scion on its register still (sim/roles/registrar.gd)")
	check(fit.call([later_yes, three.call(x)]) and fit.call([later_yes, found.call(x)]), "one told \"yes\" then agrees with both")
	var vindictus: Dictionary = card.call("gravedigger", f.l, {"executed": y, "role": "vindictus"}, 2)
	check(fit.call([vindictus, three.call(x)]) and not fit.call([vindictus, three.call(y)]), "a Gravedigger who names what kind of Demon y was says the same as one who found the Demon")
	var poisoner := func(who: String) -> Dictionary: return card.call("archivist", f.ar, {"pair": [who, a], "role": "poisoner"}, 0)
	check(fit.call([poisoner.call(y)]) and not fit.call([poisoner.call(y), grave]), "an Archivist who found the Poisoner in y clashes with a Gravedigger who found the Demon there")
	check(not fit.call([poisoner.call(y), three.call(x)]), "and with a Chronicler who needs x to have risen after y")
	check(not fit.call([grave, card.call("clerk", ch, {"pair": [x, y], "role": "martyr"}, 0)]), "a Clerk's good soul is still a good one, whoever rose")
	var herring: float = weight.call([saw.call(y), three.call(y)])
	check(herring > 0.0 and herring < weight.call([saw.call(y), three.call(x)]) / 2.0, "where a Chronicler needs y to have been a Minion, only a red herring explains it (%.2f)" % herring)
	check(not fit.call([{"id": "no", "fact_id": "no"}.merged(card.call("seer", f.l, {"pair": [y, b], "yes": false}, 1)), found.call(x)]), "nor one told \"no\" about y with an Archivist who found x")
	# Codex on #1571: a Marked soul may be why the Archivist named the Scion there, with nobody risen.
	here.assign(range(towns.size()).filter(func(i):
		var t: Dictionary = towns[i]
		return int(t.demon) == ids.find(x) and int(t.evil) & (1 << ids.find(y)) != 0 and int(t.marked) == ids.find(a) \
			and [f.ar, ch, a, b, f.l].all(func(p): return int(t.evil) & (1 << ids.find(p)) == 0)))
	check(not here.is_empty(), "there are towns where the other of the pair is Marked (%d)" % here.size())
	var was_scion: Dictionary = card.call("gravedigger", f.l, {"executed": y, "role": "scion"}, 2)
	check(fit.call([found.call(x), was_scion]) and fit.call([was_scion, found.call(x)]), "an Archivist misled by the Marked agrees with a Gravedigger who found the Scion in y, in either order")
	# Before y was hanged a Seer hears "yes" about x and b, and "no" about b and another good soul: x was the Demon then, so only the Marked explains
	# the Archivist.
	var seer_yes: Dictionary = card.call("seer", f.l, {"pair": [x, b], "yes": true}, 1)
	var seer_no: Dictionary = card.call("seer", f.l, {"pair": [b, ch], "yes": false}, 0).merged({"id": "no", "fact_id": "no"}, true)
	check(fit.call([found.call(x), seer_yes, seer_no]), "nor does a Seer who shows nobody had risen rule out the Archivist the Marked misled")
	# What only a Seer heard leaves both pasts possible, so a rise keeps its smaller odds: one chance to the four Minion kinds' (Codex on #1571).
	here.assign(range(towns.size()).filter(func(i):
		var t: Dictionary = towns[i]
		return int(t.demon) == ids.find(x) and int(t.evil) & (1 << ids.find(y)) != 0 and not str(t.modifier) in ["delusional", "marked"] and int(t.get("converted", -1)) < 0 \
			and [f.ar, ch, a, b, f.l].all(func(p): return int(t.evil) & (1 << ids.find(p)) == 0)))
	var only_y: Array = [saw.call(y), seer_no]
	var known: float = weight.call(only_y + [found.call(x)])
	check(known > 0.0 and is_equal_approx(weight.call(only_y), known / 5.0), "where only a Seer's readings point to a rise, it counts for a fifth of what it does once an Archivist found the Scion (%.3f, %.3f)" % [weight.call(only_y), known])
	_dated()


## Which Demon a Seer read goes by when the Scion rose, not by who was hanged last (Codex on #1571). In a town of ten: d the first Demon is
## hanged on Day 1 and x rises, then m, another Minion, is hanged on Day 3. On night 2 the Seer reads x.
func _dated() -> void:
	var script := func():
		var s = ScriptDef.default_script()
		s.minions = ["poisoner", "changeling", "scion", "revenant"]
		s.forced = ["seer", "gravedigger"]
		return s
	# Setup only: a good Seer and Gravedigger, a listener with a judged view, and four others.
	var f: Dictionary = Seeds.search(1, func(g):
		var se = g.w.living_with_role("seer")
		var gr = g.w.living_with_role("gravedigger")
		if se == null or gr == null or se.is_evil() or gr.is_evil():
			return {}
		for l in g.w.living_good():
			if l != se and l != gr and g._workshop_plans.get(l.id + ":good", {}).has("prepared"):
				return {"se": se.id, "gr": gr.id, "l": l.id, "o": g.w.living().filter(func(n): return not n in [se, gr, l]).map(func(n): return n.id)}
		return {}, 10, Seeds.SEEDS_FROM, 30, script)
	check(not f.is_empty(), "a town of ten with a good Seer and Gravedigger and the Scion on its script")
	if f.is_empty():
		return
	var v: Dictionary = f.g._workshop_plans[f.l + ":good"].prepared.view.duplicate(true)
	v.world_options["identities"] = true
	v.world_options["roles"] = true
	v.day = 4
	var x: String = f.o[0]
	var d: String = f.o[1]
	var m: String = f.o[2]
	var b: String = f.o[3]
	v.timeline = History.from_events([{"kind": "execution", "subjects": [d], "at": {"day": 1, "phase": "evening"}, "by": ""}, {"kind": "execution", "subjects": [m], "at": {"day": 3, "phase": "evening"}, "by": ""}])
	Caches.clear_all()
	var ids: Array = v.people.map(func(p): return str(p.id))
	var towns: Array = Solver.universe(v)
	var here: Array = range(towns.size()).filter(func(i):
		var t: Dictionary = towns[i]
		return int(t.demon) == ids.find(x) and [x, d, m].all(func(p): return int(t.evil) & (1 << ids.find(p)) != 0) and not str(t.modifier) in ["delusional", "marked"] and int(t.get("converted", -1)) < 0)
	check(not here.is_empty(), "there are such towns of ten (%d)" % here.size())
	var card := func(role: String, source: String, data: Dictionary, night: int) -> Dictionary:
		return {"id": role + str(night), "fact_id": role + str(night), "kind": "report", "source": source, "role": role, "data": data, "night": night,
			"observed_at": {"day": night, "phase": "night"}, "reported_at": {"day": 4, "phase": "evening"}, "text": role}
	var weight := func(cards: Array) -> float:
		Caches.clear_all()
		var fits: PackedFloat64Array = Roles.fits_weights(v, towns, cards, {}, {}, true)
		return here.map(func(i): return fits[i]).max()
	var grave: Dictionary = card.call("gravedigger", f.gr, {"executed": d, "role": "demon"}, 1)
	var sees := func(who: String, yes: bool, night: int) -> Dictionary: return card.call("seer", f.se, {"pair": [who, b], "yes": yes}, night)
	check(weight.call([grave, sees.call(x, true, 2)]) > 0.99, "a \"yes\" about x on night 2 is about the Demon")
	check(weight.call([grave, sees.call(x, false, 2)]) == 0.0, "and a \"no\" can't be")
	check(weight.call([grave, sees.call(m, false, 2)]) > 0.0, "a \"no\" about m can: they were never the Demon")
	check(weight.call([grave, sees.call(d, true, 0), sees.call(x, true, 2)]) > 0.99, "and one from before d was hanged is about d")
