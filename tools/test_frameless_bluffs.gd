## Evil with nobody to frame (EvilFrames.bluff_target gives ""): every gift a bluffer may claim still makes up a
## reading or none, without an error and never one naming nobody. A Seer's stopped with an error instead, which
## left that bluffer with no reading for the night (found measuring other work, Dec 23); a Medium's would have too.
##   godot --headless --path . --script res://tools/test_frameless_bluffs.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	# A real 10-NPC deal, on nights 1 and 2; one good soul is taken by the Demon first, for a Medium to visit.
	var f: Dictionary = Seeds.search_deal(func(g): return {"n": g.w.minion()} if g.w.minion() != null else {}, 10)
	var w = f.g.w
	var n = f.n
	var mate = w.demon()
	var dead = w.living_good()[0]
	dead.alive = false
	dead.death_day = 0
	dead.death_cause = "demon"
	var roles: Array = C.ROLES.keys().filter(func(r): return C.has_role_def(r) and C.ROLES[r].get("align", "") == "good")
	roles.sort()
	var made := {}
	for r in roles:
		var ok := true
		var said := ""
		for day in [1, 2]:
			w.day = day
			for i in 5:
				var out = C.role_def(r).generate_bluff_reading(w, n, w.evil_plan, "", mate, [])
				if not out.is_empty():
					made[r] = true
					said = str(out.entry.get("text", ""))
					for id in out.entry.get("data", {}).get("pair", []) + out.entry.get("data", {}).get("group", []):
						ok = ok and w.by_id.has(id)
		check(ok, "%s: %s" % [r, said if said != "" else "no reading"])
	# An error gives no reading at all (and the test runner fails on its text).
	check(made.has("seer"), "a Seer bluffer still has something to tell")
	print("Frameless bluffs: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
