## Nobody spends both free parts of a day at home (Michael, Dec 23; World._choose_idle_location):
##   - someone who works afternoons and stayed in this morning goes out this evening, to the evening's other places
##     in their usual shares;
##   - anyone else may still stay in, as often as before;
##   - over real days, nobody off work both morning and evening is home for both.
##   godot --headless --path . --script res://tools/test_home_all_day.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)


func _init() -> void:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(501, 10)
	var w = g.w
	var n = w.living().filter(func(x): return x.work_phases == [C.AFTERNOON])[0]
	n.haunts = []  # so an idle spot is any of the usual places
	w.phase = C.EVENING
	var shares: Dictionary = {}
	for was_home in [true, false]:
		n.history[w.time_key(w.day, C.MORNING)] = ("home:" + n.home_block) if was_home else "well"
		var t: Dictionary = {"home": 0, "tavern": 0, "out": 0}
		for i in range(4000):
			var l: String = w._choose_idle_location(n)
			t[l if t.has(l) else "out"] += 1
		shares[was_home] = t
	print("  home this morning: %s; out this morning: %s" % [shares[true], shares[false]])
	check(shares[true].home == 0, "home this morning: goes out this evening")
	# 4000 draws each: within 4 points of the expected share.
	check(absf(shares[false].home / 4000.0 - 0.25) < 0.04, "out this morning: stays in a quarter of the time, as before")
	var odds: float = float(shares[false].tavern) / shares[false].out
	check(absf(float(shares[true].tavern) / shares[true].out - odds) < 0.25, "the tavern and the rest keep their shares (%.2f to 1, %.2f before)" % [float(shares[true].tavern) / shares[true].out, odds])
	# Real days: 8 passive towns, day 1 only (seeds 502 to 509, a fixed cohort).
	var free: int = 0
	var stayed: int = 0
	var both: int = 0
	for s in range(502, 510):
		var g2 = Game.new()
		g2.detailed_logging = false
		g2.new_case(s, 10)
		var guard := 0
		while g2.state != "over" and g2.w.day < 2 and guard < 60:
			guard += 1
			match g2.state:
				"approach": g2.command("decline")
				"day": g2.command("wait")
				"meeting": g2.command("done" if g2.town_quiet else "wait")
				"talk": g2.command("bye")
				"nomination": g2.command("vote no" if g2.w.meeting.pending.get("proceeded", false) else "hear")
				"night": g2.command("sleep")
		for x in g2.w.npcs:
			var am: String = str(x.history.get(g2.w.time_key(1, C.MORNING), ""))
			var pm: String = str(x.history.get(g2.w.time_key(1, C.EVENING), ""))
			if C.MORNING in x.work_phases or C.EVENING in x.work_phases or am == "" or pm == "":
				continue
			free += 1
			stayed += int(am.begins_with("home"))
			both += int(am.begins_with("home") and pm.begins_with("home"))
	check(free > 0 and stayed > 0, "%d people were free morning and evening, %d of them home in the morning" % [free, stayed])
	check(both == 0, "and none was home for both")
	print("Home all day: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
