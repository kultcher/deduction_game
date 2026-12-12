## The phantom Changeling (C16; Michael, Dec 12): a broken Night Watch away from the kill block may
## name one face twice, as if a Changeling wore it, when the script has a Changeling and none is
## alive. Leaning evil at PHANTOM_CHANGELING_SHARE, neutral at PHANTOM_CHANGELING_NEUTRAL_SHARE,
## never leaning good; never on the kill block (the Demon frame wins there); never with a living
## Changeling or off the script; the face doubled is a good soul who really passed, never the
## Demon frame. Calls the hook on dealt 10-NPC cases with the Storyteller's mode set by hand.
extends SceneTree

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Storyteller = preload("res://sim/storyteller.gd")
const ScriptDef = preload("res://sim/script_def.gd")

var checks: int = 0
var fails: int = 0


func _check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + msg)


func _lean(w, mode: String) -> void:
	w.storyteller.mode = mode
	var d: int = w.day
	w.day = 1
	w.storyteller.read_town(w)
	w.day = d


func _walker(n, block: String) -> Dictionary:
	return {"id": n.id, "block": block, "path": [block], "why": "test"}


## Whether a sighting list names someone twice.
static func _doubled(r: Array) -> bool:
	var seen: Dictionary = {}
	for id in r:
		if seen.has(id):
			return true
		seen[id] = true
	return false


func _rate(w, nw, block: String, real: Array, runs: int, NW) -> Dictionary:
	var doubled: int = 0
	for i in runs:
		var r: Array = NW._broken_seen(w, nw, block, real, w.storyteller)
		if _doubled(r):
			doubled += 1
	return {"rate": float(doubled) / float(runs), "count": doubled}


func _init() -> void:
	Storyteller.mode_override = ""
	_check("changeling" in ScriptDef.default_minions(), "the default script can deal a Changeling")
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var w = g.w
		var goods: Array = w.npcs.filter(func(m): return not m.is_evil())
		var dm = w.by_id.get(w.demon_id, null)
		return {"ok": true} if goods.size() >= 6 and dm != null and dm.role == "demon" and w.npc_with_role("changeling") == null \
			and "changeling" in w.case_script.minions else {}, 10)
	_check(not found.is_empty(), "found a 10-NPC deal on a script with a Changeling, none dealt")
	if found.is_empty():
		printerr("test_storyteller_phantom_changeling: no fixture deal found")
		quit(1)
		return
	var w = found.g.w
	var st = w.storyteller
	w.day = 2
	w.changeling_id = ""
	w.changeling_face = ""
	var goods: Array = w.npcs.filter(func(m): return not m.is_evil())
	var dm = w.by_id[w.demon_id]
	var nw = goods[0]
	var g1 = goods[1]
	var g2 = goods[2]
	var blocks: Array = C.BLOCKS.keys()
	var kill_b: String = blocks[0]
	var other_b: String = blocks[1]
	var NW = C.role_def("nightwatch")
	var tune = Tuning.Storyteller
	var saved_sg = w.evil_plan.get("scapegoat", "")
	w.evil_plan["scapegoat"] = g2.id  # the Demon frame (both frames until two frames' step 1)

	# ---- 1. Away from the kill block, a good soul really passed: the phantom at each lean's rate,
	# doubling that soul's face (one true sighting and a copy).
	w.night_walkers = [_walker(dm, kill_b), _walker(g1, other_b)]
	var real: Array = [g1.id]
	for pair in [["evil", tune.PHANTOM_CHANGELING_SHARE], ["neutral", tune.PHANTOM_CHANGELING_NEUTRAL_SHARE], ["good", 0.0]]:
		_lean(w, pair[0])
		var runs: int = 2000
		var doubled: int = 0
		var right_face: bool = true
		for i in runs:
			var r: Array = NW._broken_seen(w, nw, other_b, real, st)
			if _doubled(r):
				doubled += 1
				if r != [g1.id, g1.id]:
					right_face = false
		var rate: float = float(doubled) / float(runs)
		_check(absf(rate - float(pair[1])) < 0.035, "away from the kill, %s: a phantom Changeling about %.2f of the time (%.3f)" % [pair[0], pair[1], rate])
		_check(right_face, "away from the kill, %s: the face doubled is the good soul who really passed, alone" % pair[0])

	# ---- 2. On the kill block the Demon frame wins: never a phantom.
	w.night_walkers = [_walker(dm, kill_b), _walker(g1, kill_b)]
	_lean(w, "evil")
	var r2: Dictionary = _rate(w, nw, kill_b, [dm.id, g1.id], 600, NW)
	_check(r2.count == 0, "on the kill block, leaning evil: never a phantom Changeling (%d)" % r2.count)

	# ---- 3. Never the Demon frame doubled: the only good soul who passed is the Demon frame, and
	# the Minion frame is the same soul until step 1, so there's no face to double.
	w.night_walkers = [_walker(dm, kill_b), _walker(g2, other_b)]
	var r3: Dictionary = _rate(w, nw, other_b, [g2.id], 600, NW)
	_check(r3.count == 0, "leaning evil: never the Demon frame doubled (%d)" % r3.count)

	# ---- 4. Off the script: never. A custom script without the Changeling (the game deals from
	# custom scripts; set by hand on this deal, whose own script has one).
	w.night_walkers = [_walker(dm, kill_b), _walker(g1, other_b)]
	var saved_script = w.case_script
	var sc2 = ScriptDef.default_script()
	sc2.minions = sc2.minions.filter(func(id): return id != "changeling")
	w.case_script = sc2
	var r4: Dictionary = _rate(w, nw, other_b, [g1.id], 600, NW)
	_check(r4.count == 0, "off the script, leaning evil: never a phantom Changeling (%d)" % r4.count)
	w.case_script = saved_script

	# ---- 5. Storyteller off: the world's own earlier draw for a broken watch (one soul who wasn't
	# there), never a phantom. Through generate_reading, the path the game takes.
	st.mode = "off"
	var saved_role: String = nw.role
	var saved_poison = nw.poisoned
	nw.role = "nightwatch"
	nw.poisoned = true
	var off_doubled: int = 0
	for i in 300:
		var e: Dictionary = NW.generate_reading(w, nw, {"watch_block": other_b}, null)
		if _doubled(e.data.seen):
			off_doubled += 1
	_check(off_doubled == 0, "Storyteller off: never a phantom Changeling (%d)" % off_doubled)
	nw.role = saved_role
	nw.poisoned = saved_poison
	w.evil_plan["scapegoat"] = saved_sg

	# ---- 6. A living Changeling: never (the tell exists, and a fake one would only confirm it).
	var found2: Dictionary = FixtureSeeds.search_deal(func(g):
		var w2 = g.w
		var goods2: Array = w2.npcs.filter(func(m): return not m.is_evil())
		return {"ok": true} if goods2.size() >= 5 and w2.living_with_role("changeling") != null else {}, 10)
	_check(not found2.is_empty(), "found a 10-NPC deal with a living Changeling")
	if not found2.is_empty():
		var w2 = found2.g.w
		w2.day = 2
		var goods2: Array = w2.npcs.filter(func(m): return not m.is_evil())
		var dm2 = w2.by_id[w2.demon_id]
		w2.night_walkers = [_walker(dm2, kill_b), _walker(goods2[1], other_b)]
		_lean(w2, "evil")
		var r6: Dictionary = _rate(w2, goods2[0], other_b, [goods2[1].id], 600, NW)
		_check(r6.count == 0, "with a living Changeling, leaning evil: never a phantom (%d)" % r6.count)

	print("test_storyteller_phantom_changeling: %d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)
