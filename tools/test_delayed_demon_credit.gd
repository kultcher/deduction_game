## Under the delayed Demon (the Breathstealer), a quiet night means the visit the night before
## failed (Steward Dec 7 A2-A3):
##   - a good Warden's save is credited for that night's guard, at that night's door;
##   - an evil Warden bluff tells of the same shifted save;
##   - gossip weighs the sightings of the night the killer walked to a scene (trace_day).
##   godot --headless --path . --script res://tools/test_delayed_demon_credit.gd
extends SceneTree

const Game = preload("res://game/game.gd")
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


func _play(g, until_day: int) -> void:
	var guard := 0
	while g.state != "over" and g.w.day < until_day and guard < 400:
		guard += 1
		match g.state:
			"approach": g.command("decline")
			"day": g.command("wait")
			"meeting": g.command("done" if g.town_quiet else "wait")
			"talk": g.command("bye")
			"nomination": g.command("vote no" if g.w.meeting.pending.get("proceeded", false) else "hear")
			"night": g.command("sleep")
			_: break


func _init() -> void:
	_warden_credit()
	_scene_walk_night()
	print("Delayed Demon credit: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## Breathstealer games with a good Warden: every save it believes in sits on the night of its
## guard, at its guard's door, and the morning after that night was quiet.
func _warden_credit() -> void:
	var saves := 0
	var right := 0
	var games := 0
	for sd in range(9700, 9760):
		if saves >= 3:
			break
		var sc = ScriptDef.default_script()
		sc.demons = ["breathstealer"]
		if not ("warden" in sc.town):
			sc.town.append("warden")
		sc.forced = ["warden"]
		var g = Game.new()
		g.log_dir = "user://test_logs"
		g.new_case(sd, 10, sc)
		var wd = null
		for n in g.w.npcs:
			if n.role == "warden" and not n.is_evil():
				wd = n
		if wd == null:
			continue
		games += 1
		_play(g, 5)
		var w = g.w
		for k in wd.warden_saves:
			saves += 1
			var nd: int = int(k)
			var quiet_after: bool = w.dlog.entries.any(func(e): return e["type"] == "quiet_night" and int(e["data"].get("night", -1)) == nd + 1)
			if str(wd.warden_log.get(k, "")) == str(wd.warden_saves[k]["target"]) and quiet_after:
				right += 1
			else:
				print("  seed %d: save on night %s at %s; guard that night %s; quiet the night after %s" % [sd, k, wd.warden_saves[k]["target"], str(wd.warden_log.get(k, "")), quiet_after])
	check(saves > 0, "Breathstealer games with a good Warden give some saves (%d in %d games)" % [saves, games])
	check(right == saves, "each save is the guard's own night and door, with the next night quiet (%d of %d)" % [right, saves])


func _scene_walk_night() -> void:
	check(Social.scene_walk_night({"day": 3, "trace_day": 2, "block": "docks"}) == 2, "a delayed Demon's scene is weighed for the night of the visit")
	check(Social.scene_walk_night({"day": 3, "block": "docks"}) == 3, "a scene without a trace day falls back to the death night")
