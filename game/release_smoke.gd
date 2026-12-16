## Release smoke test: proves an exported build runs a whole case, the C# solver included.
## Does nothing unless the build is started with the user argument --smoke-test:
##
##   NoSaintsAtSundown.console.exe --headless -- --smoke-test [--seed N] [--npcs 10]
##
## It plays one case with a passive player (waits, declines, votes no, sleeps), which still
## has every NPC form beliefs through the solver, then prints a summary, writes it to
## user://smoke_test.txt (beside the dev logs) and quits: exit code 0 if the case finished,
## 1 if it didn't. It reads finished state only and draws nothing from the world's RNG.
## An exported build ignores --script, so this is how to check one (docs/release/windows_export.md).
extends Node

const Game = preload("res://game/game.gd")
const BuildInfo = preload("res://sim/build_info.gd")

const OUT_PATH := "user://smoke_test.txt"
const MAX_COMMANDS := 600

func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if not "--smoke-test" in args:
		return
	var seed_v: int = int(_arg(args, "--seed", "1"))
	var npcs: int = int(_arg(args, "--npcs", "10"))
	# Run after the main scene has loaded, as a player's first case would.
	_run.call_deferred(seed_v, npcs)

func _arg(args: PackedStringArray, flag: String, fallback: String) -> String:
	var i: int = args.find(flag)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else fallback

func _run(seed_v: int, npcs: int) -> void:
	var lines: PackedStringArray = []
	lines.append("Smoke test: version %s, commit %s, %s" % [BuildInfo.version(), BuildInfo.commit(),
		"exported build" if BuildInfo.is_stamped_export() else "checkout"])
	lines.append("OS %s, debug build %s" % [OS.get_name(), OS.is_debug_build()])
	var csharp: bool = SolverBackend.is_csharp_available()
	lines.append("C# solver loaded: %s" % csharp)
	var ok: bool = csharp
	if csharp:
		var start: int = Time.get_ticks_msec()
		var g = Game.new()
		g.new_case(seed_v, npcs, null)
		var commands: int = 0
		while g.state != "over" and commands < MAX_COMMANDS:
			commands += 1
			g.command(_passive(g))
		var w = g.w
		var finished: bool = g.state == "over"
		ok = finished
		lines.append("Case seed %d, %d NPCs: %s after %d commands, day %d, winner %s (%s)" % [
			seed_v, npcs, "finished" if finished else "DID NOT FINISH", commands, w.day,
			w.winner if w.winner != "" else "-", w.end_reason])
		lines.append("Dev log records build %s, tuning %s" % [w.trace_build, w.trace_tuning])
		lines.append("Took %.1f s. Dev logs: %s" % [(Time.get_ticks_msec() - start) / 1000.0,
			ProjectSettings.globalize_path(g.log_dir)])
	lines.append("SMOKE TEST " + ("PASSED" if ok else "FAILED"))
	var text: String = "\n".join(lines)
	print(text)
	var f := FileAccess.open(OUT_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(text + "\n")
		f.close()
		print("Written to " + ProjectSettings.globalize_path(OUT_PATH))
	get_tree().quit(0 if ok else 1)

## The passive player of tools/autoplay.gd --passive.
func _passive(g) -> String:
	match g.state:
		"approach":
			return "decline"
		"day":
			return "wait"
		"talk":
			return "bye"
		"meeting":
			return "done" if g.town_quiet else "wait"
		"nomination":
			return "vote no" if g.w.meeting.pending.get("proceeded", false) else "hear"
		"night":
			return "sleep"
	return "look"
