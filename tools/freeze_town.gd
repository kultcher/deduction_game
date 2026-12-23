## Freezes the town at a moment of a playtest log, for a test on what the town made of it
## (tools/fixtures/frozen_town.gd). Run it on the build the log was played on: copy these two files into a
## worktree at that commit.
##   godot --headless --path . --script res://tools/freeze_town.gd -- <log.jsonl> <seq> <out.town>
## `seq`: replay up to the event with this seq, not including it (say, the player's vote).
extends SceneTree
const Replay = preload("res://tools/log_replay.gd")
const Frozen = preload("res://tools/fixtures/frozen_town.gd")

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	var r: Dictionary = Replay.replay(Replay.load_events(a[0]), int(a[1]))
	if r.g == null:
		quit(1)
		return
	Frozen.save(Frozen.freeze(r.g), a[2])
	print("Frozen at seq %s, day %d (%s): %s" % [a[1], r.g.w.day, "diverged from the log" if r.diverged else "matches the log", a[2]])
	quit()
