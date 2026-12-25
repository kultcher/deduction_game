## Under the delayed Demon (the Breathstealer), a quiet night means the visit the night before
## failed (Steward Dec 7 A2-A3):
##   - a good Warden's save is credited for that night's guard, at that night's door;
##   - an evil Warden bluff tells of the same shifted save;
##   - gossip weighs the sightings of the night the killer walked to a scene (trace_day).
##   godot --headless --path . --script res://tools/test_delayed_demon_credit.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Social = preload("res://sim/social.gd")
const C = preload("res://sim/content.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_warden_credit()
	_scene_walk_night()
	print("Delayed Demon credit: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## A Breathstealer script with the Warden on it (a custom script the editor can make).
static func _breath_script():
	var sc = ScriptDef.default_script()
	sc.demons = ["breathstealer"]
	if not ("warden" in sc.town):
		sc.town.append("warden")
	sc.forced = ["warden"]
	return sc


## A Breathstealer deal with a sober good Warden, found with tools/fixture_seeds.gd by its setup
## alone (Michael, Dec 13: bounded, setup-only searches; the outcome comes from the game). The
## night is then fixed through the scripted-case route (sim/scripted_case.gd, as the tutorial and
## test_breathstealer_demon use): on night 1 the Breathstealer visits the ward and the Warden
## guards that door, nobody nominates, and the real night resolution decides the rest. Night 2
## is quiet, and the Warden comes to believe in the save.
func _warden_case() -> Dictionary:
	var pick := func(g):
		var w = g.w
		var wd = w.living_with_role("warden")
		# No Maniac (a hunting Maniac kills in the Breathstealer's place) and no Poisoner (a poisoned
		# Warden's guard does nothing): the guard has to be the only thing standing in the way.
		if wd == null or wd.is_evil() or str(wd.secret_mod) != "" or wd.breath_doom_night == 0 or w.living_with_role("maniac") != null or w.living_with_role("poisoner") != null:
			return {}
		var wards: Array = w.living_good().filter(func(n): return n != wd and n.role != "veteran" and n.breath_doom_night != 0)
		return {"warden": wd.id, "ward": wards[0].id} if not wards.is_empty() else {}
	var found: Dictionary = FixtureSeeds.search_deal(pick, 7, FixtureSeeds.SEEDS_FROM, 16, _breath_script)
	if found.is_empty():
		return {}
	var g = found.g
	var none_day := {"1": [], "2": [], "3": []}
	g.w.scripted = {"kills": {1: found.ward}, "guard": {0: "none", 1: found.ward, 2: "none"}, "nominations": none_day}
	var guard := 0
	# Day 3's morning credits night 1's guard (the quiet night 2 shows the visit failed).
	while g.state != "over" and guard < 600 and g.w.day < 3:
		guard += 1
		match g.state:
			"approach": g.command("decline")
			"day": g.command("wait")
			"meeting": g.command("done" if g.town_quiet else "wait")
			"talk": g.command("bye")
			"nomination": g.command("vote no" if g.w.meeting.pending.get("proceeded", false) else "hear")
			"night": g.command("sleep")
			_: break
	if g.state == "over" or g.w.day < 3:
		return {}
	return found


func _warden_credit() -> void:
	var found: Dictionary = _warden_case()
	if found.is_empty():
		check(false, "a Breathstealer deal with a sober good Warden, played to day 3")
		return
	var wd0 = found.g.w.by_id[found.warden]
	check(wd0.alive and (wd0.warden_saves.has(1) or wd0.warden_saves.has("1")),
		"seed %d: the Warden guarded %s on night 1, the visit failed, and it believes in that save (%s)" % [int(found.seed), found.ward, str(wd0.warden_saves)])
	if wd0.warden_saves.is_empty():
		return
	var w = found.g.w
	var wd = w.by_id[found.warden]
	var right := 0
	for k in wd.warden_saves:
		var nd: int = int(k)
		var quiet_after: bool = w.dlog.entries.any(func(e): return e["type"] == "quiet_night" and int(e["data"].get("night", -1)) == nd + 1)
		if str(wd.warden_log.get(k, "")) == str(wd.warden_saves[k]["target"]) and quiet_after:
			right += 1
	check(right == wd.warden_saves.size(), "seed %d: each save is the guard's own night and door, with the next night quiet (%d of %d)" % [int(found.seed), right, wd.warden_saves.size()])
	# What the Warden says of it names the night after as the quiet one (Codex on #874).
	var k0: String = str(wd.warden_saves.keys()[0])
	var fact: Dictionary = C.role_def("warden").guard_fact(w, wd, int(k0), str(wd.warden_saves[k0]["target"]), func(b): return C.block_name(b))
	check(str(fact.get("text", "")).contains("Nobody died the night after"), "its save card says the quiet night was the night after the guard (%s)" % fact.get("text", ""))
	# A night a Maniac hunted instead credits that night's own guard: its card keeps "that night",
	# whatever the Demon's role (Codex on #874). The save records its quiet night.
	var sv0: Dictionary = wd.warden_saves[k0].duplicate()
	wd.warden_saves[k0]["quiet"] = int(k0)
	var fact_b: Dictionary = C.role_def("warden").guard_fact(w, wd, int(k0), str(wd.warden_saves[k0]["target"]), func(b): return C.block_name(b))
	check(str(fact_b.get("text", "")).contains("Nobody died that night"), "a save whose quiet night is its own guard night (a Maniac's hunt) keeps 'that night' (%s)" % fact_b.get("text", ""))
	wd.warden_saves[k0] = sv0
	# A guard already credited isn't credited again (a Maniac's quiet night, then a delayed one that
	# speaks to the same guard): no second trust bonus, the save unchanged (Codex on #874).
	var prot: String = str(wd.warden_saves[k0]["target"])
	var trust_before: float = float(wd.npc_trust.get(prot, 0.5))
	var save_before: Dictionary = wd.warden_saves[k0].duplicate()
	var real_day: int = w.day
	w.day = int(k0) + 1
	w.credit_last_night_guard(wd)
	w.day = real_day
	check(is_equal_approx(float(wd.npc_trust.get(prot, 0.5)), trust_before) and wd.warden_saves[k0] == save_before,
		"a guard night already credited isn't credited again (trust %.3f -> %.3f)" % [trust_before, float(wd.npc_trust.get(prot, 0.5))])
	# A save the ward has already disproved isn't believed in (Codex on #874): proof that the Demon
	# came to another door on a guard night, then the quiet night that would credit it.
	var other_door: String = ""
	for m in w.living():
		if m.id != str(wd.warden_saves[k0]["target"]):
			other_door = m.id
			break
	wd.warden_saves.erase(k0)
	w.dlog.add("player_ward_context", "player", other_door, {"card": -1, "night": int(k0), "kind": "scorched_sigil", "listeners": [wd.id], "public": true, "announced": true})
	w._warden_credit(wd, str(wd.warden_log.get(k0, "")), int(k0))
	check(not wd.warden_saves.has(k0), "a save the ward has disproved (another door attacked that night) isn't believed in")


func _scene_walk_night() -> void:
	check(Social.scene_walk_night({"day": 3, "trace_day": 2, "block": "docks"}) == 2, "a delayed Demon's scene is weighed for the night of the visit")
	check(Social.scene_walk_night({"day": 3, "block": "docks"}) == 3, "a scene without a trace day falls back to the death night")
