## Evil may keep a Night Watch or a Confessor poisoned rather than kill them (Michael, Dec 23: "Add both";
## docs/roles/poisoner.md; FabricationCheck.keep_true, Evil.update_poison_keep). test_poison_keep has the
## rules they share with a Seer. Checks:
##   - a watch's list, judged only by where evil's own were: true when it shows them, false when it misses
##     one or names one who wasn't there; the Changeling by the face it wore; good names prove nothing;
##   - a Confessor's reading: by whom it names, or by whether evil's people use the place it forgot;
##   - two readings that show none of evil's, or one broken by its own poison, make a case; one that still
##     showed evil on a poisoned night breaks it off;
##   - neither is ever taken for Delusional over it.
##   godot --headless --path . --script res://tools/test_keep_watch_confessor.gd
extends SceneTree

const Evil = preload("res://sim/evil.gd")
const FabricationCheck = preload("res://sim/fabrication_check.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_watch()
	_confessor()
	print("Keep a watch or Confessor poisoned: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## A deal (setup only) with a living Poisoner and Demon, and a good holder of `role` who isn't Delusional,
## with the Delusional on the script.
func _deal(role: String) -> Dictionary:
	var script := func():
		var sc = ScriptDef.default_script()
		sc.forced = sc.forced + [role]
		if not (role in sc.town):
			sc.town = sc.town + [role]
		return sc
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var w = g.w
		if w.demon() == null or w.living_with_role("poisoner") == null or not ("delusional" in w.case_script.secrets):
			return {}
		var n = w.living_with_role(role)
		return {"n": n} if n != null and not n.is_evil() and n.secret_mod != "delusional" else {}, 10, FixtureSeeds.SEEDS_FROM, 400, script)
	if found.is_empty():
		return {}
	found["w"] = found.g.w
	found.w.decision_draw_override = func(_day, _phase, _who, topic, _target, _event, draw, _size):
		return 0.0 if topic == "poison_keep" else draw   # the commitment comes out as a yes
	FixtureSeeds.inject_claim(found.n, role)
	return found


## The next night, with these walks on it: {id: block}.
func _night(w, walks: Dictionary) -> void:
	w.day += 1
	w.dlog.day = w.day
	w.phase = C.NIGHT
	w.night_walkers = walks.keys().map(func(id): return {"id": id, "block": walks[id], "path": [walks[id]], "why": "hunting"})


## A reading the holder could give that night, taken into its log as the night does (which notes what evil
## knows of its own), and shared.
func _reading(w, n, data: Dictionary) -> Dictionary:
	var e := {"role": n.role, "day": w.day, "data": data, "text": "", "shared": true}
	w._add_info(n, e)
	for x in n.info_log:
		if str(x.get("role", "")) == n.role and int(x.get("day", -1)) == w.day:
			x["shared"] = true
			return x
	return {}


func _fresh(w, n) -> void:
	n.info_log.clear()
	w.evil_plan["poison_keep"].erase(n.id)


func _watch() -> void:
	var f: Dictionary = _deal("nightwatch")
	if f.is_empty():
		check(false, "a deal with a good Night Watch, a Poisoner and a Demon")
		return
	var w = f.w
	var n = f.n
	var demon: String = w.demon_id
	var poisoner: String = w.living_with_role("poisoner").id
	var good: String = w.living_good().filter(func(m): return m != n)[0].id
	var b: String = "docks"
	var truth := func(seen: Array) -> int:
		n.info_log.clear()
		return FabricationCheck.keep_true(w, _reading(w, n, {"block": b, "seen": seen}), n.id)
	_night(w, {demon: b, good: b})
	check(truth.call([demon, good]) == 1, "a list that shows the Demon where it was holds up")
	check(truth.call([good]) == 0, "one that misses it doesn't")
	check(truth.call([demon, poisoner]) == 0, "nor one naming a teammate who wasn't there")
	_night(w, {demon: "market"})
	check(truth.call([good]) == 1, "where none of evil's went, a list of good names holds up as far as evil can tell")
	check(truth.call([demon]) == 0, "but not one naming the Demon")
	_night(w, {demon: b})
	w.night_walkers[0].why = "summoned by the Confessor, in a trance"
	check(truth.call([demon]) == 0, "one of evil's called out in a trance believes it stayed home, so the list looks wrong")
	# Called aside on the way to its own errand: it remembers the errand, not the summons (Codex on #1403).
	var home: String = w.by_id[demon].home_block
	var away: Array = C.BLOCKS.keys().filter(func(x): return x != home)
	_night(w, {demon: away[0]})
	w.night_walkers[0].path = C.route(home, away[0])
	var aside: String = C.BLOCKS.keys().filter(func(x): return not x in w.night_walkers[0].path)[0]
	w._summon(w.by_id[demon], aside)
	var truth_on := func(block: String, seen: Array) -> int:
		n.info_log.clear()
		return FabricationCheck.keep_true(w, _reading(w, n, {"block": block, "seen": seen}), n.id)
	check(aside in w.night_walkers[0].path and truth_on.call(aside, [demon]) == 0 and truth_on.call(aside, [good]) == 1, "nor does one called aside know it was seen there")
	check(truth_on.call(away[0], [demon]) == 1 and truth_on.call(away[0], [good]) == 0, "though it knows its own errand")
	# The Changeling in someone's face.
	w.changeling_id = poisoner
	w.changeling_face = good
	b = "docks" if w.by_id[poisoner].home_block != "docks" else "market"
	_night(w, {poisoner: b})
	check(truth_on.call(b, [good]) == 1 and truth_on.call(b, [poisoner]) == 0, "the Changeling is looked for by the face it wore")
	w.changeling_id = ""
	w.changeling_face = ""

	_fresh(w, n)
	_night(w, {demon: "market"})
	b = "docks"
	_reading(w, n, {"block": b, "seen": [good]})
	_night(w, {demon: "market"})
	Evil.update_poison_keep(w)
	check(not w.evil_plan["poison_keep"].has(n.id), "one list that shows none of evil's: no case yet")
	_reading(w, n, {"block": b, "seen": []})
	_night(w, {demon: b})
	Evil.update_poison_keep(w)
	check(str(w.evil_plan["poison_keep"].get(n.id, {}).get("why", "")) == "clears" and Evil.kept_poisoned(w, n.id), "two: evil keeps the watch poisoned rather than killed")
	Evil.note_poisoned(w, n.id)
	_reading(w, n, {"block": b, "seen": [demon]})
	_night(w, {})
	Evil.update_poison_keep(w)
	check(not Evil.kept_poisoned(w, n.id), "a poisoned night's list still showed the Demon: broken off")

	_fresh(w, n)
	Evil.note_poisoned(w, n.id)
	_reading(w, n, {"block": b, "seen": [poisoner]})
	_night(w, {})
	Evil.update_poison_keep(w)
	check(str(w.evil_plan["poison_keep"].get(n.id, {}).get("why", "")) == "wrong", "a list its own poison made wrong is a case too")

	_fresh(w, n)
	_reading(w, n, {"block": b, "seen": [demon]})   # nobody walked, and no poison
	_night(w, {})
	check(not Evil.inferred_delusional(w, n), "a wrong list doesn't make evil take the watch for Delusional")


func _confessor() -> void:
	var f: Dictionary = _deal("confessor")
	if f.is_empty():
		check(false, "a deal with a good Confessor, a Poisoner and a Demon")
		return
	var w = f.w
	var n = f.n
	var demon = w.demon()
	var goods: Array = w.living_good().filter(func(m): return m != n)
	var uses := func(m, loc: String) -> bool: return str(m.work) == loc or loc in m.haunts
	var places: Array = []
	for m in w.living():
		for loc in [str(m.work)] + m.haunts:
			if loc != "" and not (loc in places):
				places.append(loc)
	var ours: Array = places.filter(func(loc): return w.evil_team().any(func(o): return uses.call(o, loc)))
	var theirs: Array = places.filter(func(loc): return not (loc in ours))
	if ours.is_empty() or theirs.is_empty():
		check(false, "the deal has a place evil's people use and one they don't")
		return
	var truth := func(data: Dictionary) -> int:
		n.info_log.clear()
		return FabricationCheck.keep_true(w, _reading(w, n, data), n.id)
	_night(w, {})
	check(truth.call({"target": goods[0].id, "good": true, "loc": theirs[0]}) == 1, "a good soul remembered as good: the gift works")
	check(truth.call({"target": demon.id, "good": true, "loc": ours[0]}) == 0, "the Demon remembered as good: it doesn't")
	check(truth.call({"forgot": true, "loc": theirs[0]}) == 0, "forgetting someone at a place evil's people don't use: whoever came was good")
	check(truth.call({"forgot": true, "loc": ours[0]}) == -1, "at one they do use, evil can't say")

	_fresh(w, n)
	_reading(w, n, {"target": goods[0].id, "good": true, "loc": theirs[0]})
	_night(w, {})
	_reading(w, n, {"target": goods[1].id, "good": true, "loc": theirs[0]})
	_night(w, {})
	Evil.update_poison_keep(w)
	check(str(w.evil_plan["poison_keep"].get(n.id, {}).get("why", "")) == "clears", "two good souls spoken for: evil keeps the Confessor poisoned")

	_fresh(w, n)
	Evil.note_poisoned(w, n.id)
	_reading(w, n, {"target": demon.id, "good": true, "loc": ours[0]})
	_night(w, {})
	Evil.update_poison_keep(w)
	check(str(w.evil_plan["poison_keep"].get(n.id, {}).get("why", "")) == "wrong", "its poison had the Demon spoken for: a case too")

	_fresh(w, n)
	_reading(w, n, {"target": demon.id, "good": true, "loc": ours[0]})
	_night(w, {})
	check(not Evil.inferred_delusional(w, n), "a wrong reading doesn't make evil take the Confessor for Delusional")
