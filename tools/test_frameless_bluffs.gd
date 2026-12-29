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
	_dropped_bluff()
	_same_count_twice()
	print("Frameless bluffs: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## Evil that changes a bluff before telling anyone its readings: they leave the end-of-case list of lies told, and
## the log keeps them under their own name (Bailiff, Dec 23).
func _dropped_bluff() -> void:
	var f: Dictionary = Seeds.search_deal(func(g):
		var w = g.w
		w.day = 1
		var Evil = load("res://sim/evil.gd")
		Evil.make_fake_info(w)
		# None of its made-up readings heard by anyone, even in private: one that was stays on the list (_same_count_twice).
		var who: Array = w.evil_team().filter(func(m):
			var fakes: Array = range(m.info_log.size()).filter(func(i): return m.info_log[i].get("fake", false))
			return fakes.any(func(i): return not m.info_log[i].get("unlisted", false)) and not fakes.any(func(i): return Evil._lie_committed(m, i)))
		return {} if who.is_empty() else {"n": who[0]}, 10)
	check(not f.is_empty(), "an evil soul that has made up a reading")
	if f.is_empty():
		return
	var w = f.g.w
	var old: String = str(w.evil_plan["bluffs"][f.n.id])
	var listed: Callable = func(kind): return w.dlog.entries.filter(func(e): return e["type"] == kind and e["actor"] == f.n.id and str(e["data"].get("role", "")) == old).size()
	var before: int = listed.call("fake_info")
	load("res://sim/mind_meeting.gd")._change_bluff(w, f.n, old, "clerk" if old != "clerk" else "dowser")
	check(before > 0 and listed.call("fake_info") == 0 and listed.call("fake_info_dropped") == before, "changing its bluff takes them off the reveal's list (%d, as the %s)" % [before, old])

## The same count on two nights, the first told: a Lamplighter's words don't name the night, so dropping the untold
## one must leave the told one on the list (Bailiff on #1326). Told readings stay when evil keeps its story, and one
## somebody has heard is listed even when it doesn't.
func _same_count_twice() -> void:
	for keeps in [true, false]:
		var f: Dictionary = Seeds.search_deal(func(g): return {"n": g.w.minion()} if g.w.minion() != null else {}, 10)
		var w = f.g.w
		var n = f.n
		w.evil_plan["bluffs"][n.id] = "lamplighter"
		w.day = 1
		load("res://sim/evil.gd").make_fake_info(w)
		var made: Array = n.info_log.filter(func(e): return e.get("fake", false) and e.get("role", "") == "lamplighter")
		check(made.size() == 1, "a Lamplighter bluffer has made up a count")
		if made.size() != 1:
			continue
		# The next night's count is injected, as a copy: the game can give the same number twice, but only by chance.
		var second: Dictionary = made[0].duplicate(true)
		second["day"] = int(made[0]["day"]) + 1
		n.info_log.append(second)
		w.dlog.add("fake_info", n.id, "", second.duplicate(true), "the same count again")
		made[0]["shared"] = true
		n.told_to["%s|reading:%d:lamplighter" % [w.living_good()[0].id, int(made[0]["day"])]] = true
		load("res://sim/mind_meeting.gd")._change_bluff(w, n, "lamplighter", "clerk", keeps)
		var days: Callable = func(kind): return w.dlog.entries.filter(func(e): return e["type"] == kind and e["actor"] == n.id and str(e["data"].get("role", "")) == "lamplighter").map(func(e): return int(e["data"]["day"]))
		check(days.call("fake_info") == [int(made[0]["day"])] and days.call("fake_info_dropped") == [int(second["day"])], "the told count stays on the list and only the untold one leaves (%s)" % ("keeping its story" if keeps else "dropping it"))
