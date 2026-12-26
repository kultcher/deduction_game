## Shared replay of a playtest dev log for the developer tools (replay_log.gd,
## explain_case.gd): rebuild the case from the log's seed, size and script, then run
## player commands and Workshop filings in order.
extends RefCounted
const Game = preload("res://game/game.gd")
const Canvas = preload("res://game/workshop_canvas.gd")
const ScriptDef = preload("res://sim/script_def.gd")

static func load_events(path: String) -> Array:
	var events: Array = []
	for l in FileAccess.get_file_as_string(path).split("\n"):
		if l.strip_edges() != "":
			events.append(JSON.parse_string(l))
	return events

static func is_command(e) -> bool:
	return e.type in ["player_command", "player_testimony"] and str(e.data.get("cmd", "")) != ""

static func new_game(events: Array):
	var setup = events[0]
	# A log replays faithfully only on the code it was played on (random rolls shift as the
	# game changes). case_start records that commit since Nov 6.
	var logged: String = str(setup.data.get("build", ""))
	var here: String = preload("res://sim/build_info.gd").commit()
	if logged.length() >= 7 and here != "" and not here.begins_with(logged) and not logged.begins_with(here):
		print("NOTE: this log was played on commit %s; this checkout is %s. To replay it exactly: git worktree add ../replay_%s %s" % [logged.substr(0, 12), here.substr(0, 12), logged.substr(0, 7), logged.substr(0, 12)])
	elif logged == "" or logged == "dev":
		print("NOTE: this log doesn't record its commit (logs before Nov 6); if the replay diverges, replay it on the commit it was played on.")
	# Every log played on the connections belief model says so (sim/world.gd, case_start). One
	# without the field was played on the earlier model, which purge phase 3 removed (Nov 18):
	# it can't be replayed here, so stop rather than replay it wrongly.
	if not bool(setup.data.get("connections", false)):
		print("STOP: this log was played on the earlier belief model (before #160, or with --legacy-model), which this build no longer has. Replay it on the branch archive/legacy-belief-final, or on the commit it was played on.")
		return null
	var script = null
	var scripted: Dictionary = {}
	# Every deal is the Storyteller's since Dec 6 and logs a storyteller_deal record at setup. A
	# log without one was dealt by the earlier dealer, which this build no longer has.
	var curated: bool = false
	# The player's Storyteller setting (Dec 6); a log without one was played balanced.
	var setting: String = "balanced"
	var good_lies: bool = false   # the "Good townsfolk may lie" switch (Dec 24)
	for e in events:
		if e.type == "case_script":
			script = ScriptDef.from_dict(e.data.script)
		elif e.type == "scripted_case":
			scripted = e.data.scripted
		elif e.type == "storyteller_deal":
			curated = true
		elif e.type == "storyteller_setting":
			setting = str(e.data.get("setting", "balanced"))
		elif e.type == "good_lies":
			good_lies = true
		elif e.type == "player_command":
			break
	var g = Game.new()
	g.detailed_logging = false
	if not curated:
		print("NOTE: this log was dealt by the pre-Storyteller dealer (before Dec 6), which this build no longer has; the town will differ. Replay it on the commit it was played on.")
	g.storyteller_setting = setting
	g.good_lies = good_lies
	g.new_case(int(setup.data.seed), int(setup.data.npcs), script, scripted)
	# The UI streams meetings one speaker at a time (ui/main.gd sets stream_meeting) and logs
	# each step as a player_testimony record. A log with those records replays the same way,
	# or the command that opens a meeting runs it whole and every digest after it differs
	# (playtest 52102, seq 133; Coroner, Nov 27). Logs without them (autoplay) stay unstreamed.
	g.stream_meeting = events.any(func(e): return e.type == "player_testimony")
	return g

## Replays every event with seq < stop_seq. hooks (all optional):
##   before_command(g, e)  called before each player command
##   on_diverge(e, step, out)  the first command whose output lacks the logged text
##   on_filed(e, n)  after each Workshop filing
##   after_command(g, e, msec)  after each player command, with how long it took
## Returns {"g", "steps", "diverged"}; "g" is null (and "stopped" true) for a log played on
## the earlier belief model (new_game).
static func replay(events: Array, stop_seq: int = 1 << 30, hooks: Dictionary = {}) -> Dictionary:
	var g = new_game(events)
	if g == null:
		return {"g": null, "steps": 0, "diverged": true, "stopped": true}
	var diverged := false
	var step := 0
	for e in events:
		if int(e.seq) >= stop_seq:
			break
		if is_command(e):
			if hooks.has("before_command"):
				hooks.before_command.call(g, e)
			var began: int = Time.get_ticks_msec()
			var out: String = g.testimony_step() if e.type == "player_testimony" and g.stream_meeting else g.command(str(e.data.cmd))
			step += 1
			if hooks.has("after_command"):
				hooks.after_command.call(g, e, Time.get_ticks_msec() - began)
			var want: String = str(e.data.get("output", "")).strip_edges()
			# The UI splits some output (meeting testimony) into separate log records, so a
			# replay output that contains the logged text still matches.
			if not diverged and want != "" and not (want in out):
				diverged = true
				if hooks.has("on_diverge"):
					hooks.on_diverge.call(e, step, out)
		elif e.type == "workshop_canvas_filed":
			# JSON reads every number back as a float; the case was filed with ints (versions,
			# board numbers), and the argument's key hashes them, so 29 and 29.0 made a
			# different key in the replay (playtest 16010). The log names the case a filing
			# replaces ("revises"); logs from before Nov 18 don't, so they replay every filing
			# as a new case.
			var n = Canvas.file(g, _ints(e.data.case), int(e.data.get("revises", 0)))
			if hooks.has("on_filed"):
				hooks.on_filed.call(e, n)
	return {"g": g, "steps": step, "diverged": diverged}

## The state digests (World.state_digest, logged after each command and Workshop filing)
## against the replay's: `hooks` wrapped so that after each replayed command or filing the
## replay's digest is compared with the one logged after it. `report` gets "checked" (how
## many compared) and, at the first difference, "first": {"seq", "what", "minds" (whose
## state differs), "rng" (whether the world's random stream does)}. Logs from before Nov 18
## have no digests, and nothing is compared.
static func digest_hooks(events: Array, hooks: Dictionary, report: Dictionary) -> Dictionary:
	var logged: Dictionary = {}
	var last: int = -1
	for e in events:
		if e.type == "state_digest":
			if last >= 0:
				logged[last] = e.data
		else:
			last = int(e.seq)
	report["checked"] = 0
	var held := {"g": null}
	var compare := func(g, e, what: String) -> void:
		if g == null or report.has("first") or not logged.has(int(e.seq)):
			return
		report.checked += 1
		var now: Dictionary = g.w.state_digest()
		var want: Dictionary = logged[int(e.seq)]
		if now == want:
			return
		var minds: Array = []
		for id in now.minds:
			if str(now.minds[id]) != str(want.get("minds", {}).get(id, "")):
				minds.append(id)
		report["first"] = {"seq": int(e.seq), "what": what, "minds": minds, "rng": str(now.rng) != str(want.get("rng", ""))}
	var out: Dictionary = hooks.duplicate()
	out["before_command"] = func(g, e):
		held.g = g
		if hooks.has("before_command"):
			hooks.before_command.call(g, e)
	out["after_command"] = func(g, e, msec: int):
		held.g = g
		if hooks.has("after_command"):
			hooks.after_command.call(g, e, msec)
		compare.call(g, e, "command " + str(e.data.get("cmd", "")))
	out["on_filed"] = func(e, n):
		if hooks.has("on_filed"):
			hooks.on_filed.call(e, n)
		compare.call(held.g, e, "filing of case #%d" % int(e.data.get("card", 0)))
	return out

## The log's vote tallies against the replay's: [logged, replayed], as "nominee:yes,yes".
static func votes(events: Array, g, stop_seq: int = 1 << 30) -> Array:
	var logged: Array = events.filter(func(e): return e.type == "vote_tally" and int(e.seq) < stop_seq).map(func(e): return "%s:%s" % [e.target, ",".join(e.data.yes)])
	var replayed: Array = g.w.dlog.entries.filter(func(e): return e["type"] == "vote_tally").map(func(e): return "%s:%s" % [e["target"], ",".join(e["data"]["yes"])])
	return [logged, replayed]

## A logged value with its whole-number floats back as ints, as the game held them.
static func _ints(v):
	if v is float and v == floorf(v) and absf(v) < 1e15:
		return int(v)
	if v is Dictionary:
		var out := {}
		for k in v:
			out[k] = _ints(v[k])
		return out
	if v is Array:
		return v.map(func(x): return _ints(x))
	return v
