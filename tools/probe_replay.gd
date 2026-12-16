## Run the agency probes (tools/probes/) over a playtest log, replayed through tools/log_replay.gd.
##   godot --headless --path . --script res://tools/probe_replay.gd -- --log logs/case_90470.jsonl \
##     --probe res://tools/probes/agency_judge.gd[,res://tools/probes/...] [--out res://logs/probe]
## A log replays exactly only on the commit it was played on (log_replay.gd says which). Run this
## from a worktree at that commit, with the probe files copied in, or the rows describe a different
## game. Prints where the replay first diverged from the log, if it did.
extends SceneTree

const LogReplay = preload("res://tools/log_replay.gd")
const ProbeOut = preload("res://tools/probes/probe_out.gd")


func _init() -> void:
	var args: Dictionary = {}
	var argv: PackedStringArray = OS.get_cmdline_user_args()
	for i in range(argv.size()):
		if argv[i].begins_with("--"):
			args[argv[i].substr(2)] = argv[i + 1] if i + 1 < argv.size() and not argv[i + 1].begins_with("--") else ""
	if not args.has("log") or not args.has("probe"):
		print("usage: --log <case_*.jsonl> --probe <res://tools/probes/x.gd>[,...] [--out <dir>]")
		quit(2)
		return
	var events: Array = LogReplay.load_events(str(args.log))
	var probes: Array = ProbeOut.load_probes(str(args.probe))
	var writer = ProbeOut.new(str(args.get("out", "")), int(events[0].data.seed))
	var state := {"begun": false}
	var hooks := {
		"before_command": func(g, e):
			if not state.begun:
				state.begun = true
				for p in probes:
					if p.has_method("begin"):
						p.begin(g, int(events[0].data.seed), writer)
			for p in probes:
				if p.has_method("before"):
					p.before(g, str(e.data.cmd), int(e.seq)),
		"after_command": func(g, e, _msec):
			for p in probes:
				if p.has_method("after"):
					p.after(g, str(e.data.cmd), str(e.data.get("output", "")), int(e.seq)),
		"on_diverge": func(e, step, _out):
			print("replay diverged from the log at seq %d (step %d): %s" % [int(e.seq), step, str(e.data.cmd)]),
	}
	var res: Dictionary = LogReplay.replay(events, 1 << 30, hooks)
	if res.g != null:
		for p in probes:
			if p.has_method("finish"):
				p.finish(res.g)
	writer.close()
	print("probe_replay: %d commands, diverged %s" % [int(res.steps), str(res.diverged)])
	quit(0)
