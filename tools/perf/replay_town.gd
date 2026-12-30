## Plays one town with a Demonologist who does nothing, and says how long each step took. For finding games that slow down late on (Beadle, Dec 30).
## Nothing here changes the game. It prints steps over a second as they happen, then the time spent on each day and the slowest step.
##   godot --headless --path . --script res://tools/perf/replay_town.gd -- --seed 203027 --script-file res://tools/perf/new_sinners.json --npcs 10 --limit 1200
## `--limit`: stop once this many seconds have gone by. It's checked between steps, so one long step can overrun it.
## Run it with nothing else going on: the judge uses every core.
extends SceneTree

func _arg(name: String, fallback: String) -> String:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var at: int = args.find("--" + name)
	return args[at + 1] if at >= 0 and at + 1 < args.size() else fallback

func _init() -> void:
	var limit: int = int(_arg("limit", "1200")) * 1000
	var file: String = _arg("script-file", "res://tools/perf/new_sinners.json")
	var g = preload("res://game/game.gd").new()
	g.detailed_logging = false
	var began: int = Time.get_ticks_msec()
	g.new_case(int(_arg("seed", "203027")), int(_arg("npcs", "10")), preload("res://sim/script_def.gd").from_dict(JSON.parse_string(FileAccess.get_file_as_string(file))))
	var by_day: Dictionary = {}
	var slowest: Array = [0, ""]
	var steps := 0
	while g.state != "over" and steps < 900 and Time.get_ticks_msec() - began < limit:
		steps += 1
		var day: int = g.w.day
		var at: String = "step %d, day %d, %s" % [steps, day, g.state]
		var t: int = Time.get_ticks_msec()
		g.command({"approach": "decline", "day": "wait", "talk": "bye", "night": "sleep", "meeting": "done" if g.town_quiet else "wait",
			"nomination": "vote no" if g.w.meeting.get("pending", {}).get("proceeded", false) else "hear"}.get(g.state, "wait"))
		var took: int = Time.get_ticks_msec() - t
		by_day[day] = int(by_day.get(day, 0)) + took
		if took > slowest[0]:
			slowest = [took, at]
		if took > 1000:
			print("%s: %.1f s" % [at, took / 1000.0])
	print("%s on day %d after %d steps, %.0f s in all" % ["Over" if g.state == "over" else "Stopped", g.w.day, steps, (Time.get_ticks_msec() - began) / 1000.0])
	for d in by_day:
		print("  day %d: %.1f s" % [d, by_day[d] / 1000.0])
	print("Slowest: %s, %.1f s" % [slowest[1], slowest[0] / 1000.0])
	quit()
