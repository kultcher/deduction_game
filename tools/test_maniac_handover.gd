## The Maniac beside a Breathstealer, in the town itself (review of #1478):
##   - on a night the Maniac hunted, evil knows whose door was struck, as on the Demon's own nights (Evil.strike_block);
##   - the first quiet night after the Maniac is gone thanks no guard: the Demon has only marked its first victim, and last night somebody died.
## A real deal with the Warden, found by its cast. The Maniac's hanging is made here, as is whom it kills and whom the Warden guards.
##   godot --headless --path . --script res://tools/test_maniac_handover.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Evil = preload("res://sim/evil.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


static func dealt():
	var s = ScriptDef.default_script()
	s.demons = ["breathstealer"]
	s.minions = ["maniac", "poisoner", "revenant", "changeling"]
	s.forced = ["maniac", "warden"]
	return s


func _init() -> void:
	var f: Dictionary = Seeds.search(2, func(g):
		var m = g.w.living_with_role("maniac")
		var wd = g.w.living_with_role("warden")
		var night1: Dictionary = g.w.maniac_scene(1)
		return {"m": m, "wd": wd, "scene": night1} if m != null and wd != null and not wd.is_evil() and not night1.is_empty() else {}, 7, Seeds.SEEDS_FROM, 40, dealt)
	check(not f.is_empty(), "a Maniac who has killed, and a Warden (setup only)")
	if not f.is_empty():
		_run(f)
	print("The Maniac hands over: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _run(f: Dictionary) -> void:
	var w = f.g.w
	check(w.breath_marks.is_empty() and Evil.strike_block(w, 1) == str(f.scene.block), "evil knows whose door the Maniac struck (%s)" % Evil.strike_block(w, 1))
	# Hanged on the second evening: placed as the hanging leaves them. A guard stood last night at a living door.
	f.m.alive = false
	f.m.death_day = w.day
	f.m.death_cause = "executed"
	var kept: String = w.living_good().filter(func(n): return n != f.wd)[0].id
	f.wd.warden_log[str(w.day - 1)] = kept
	f.wd.warden_saves.clear()
	# Placed: the Demon comes for one person tonight, and the Warden stands at another's door.
	var goods: Array = w.living_good().filter(func(n): return n != f.wd and n.role != "veteran")
	w.scripted = {"kills": {w.day: goods[0].id}, "guard": {w.day: goods[1].id}}
	w.phase = C.NIGHT
	w.resolve_night()
	check(w.deaths_last_night.is_empty() and w.breath_marks.has(str(w.day)), "that night the Demon marks somebody and nobody dies")
	check(not f.wd.warden_saves.has(str(w.day - 1)), "the Warden doesn't take last night's guard for a save: somebody died of the Maniac")
	check(Evil.strike_block(w, w.day) == w.by_id[w.breath_marks[str(w.day)]].home_block, "and the Demon's own night is its mark's door")
