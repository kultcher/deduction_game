## Experiment, docs/design/human_town.md (never merges): replays a logged game, with each good mind also weighed under the human-town rules beside it.
##   -- LOG OUT [--live MODE] [--modes A,B,AB]
extends SceneTree
const Replay = preload("res://tools/log_replay.gd")
const Cx = preload("res://workshop/connections.gd")
var tag := {"seq": 0, "cmd": ""}
var out: FileAccess
func _w(d: Dictionary) -> void:
	out.store_line(JSON.stringify(d)); out.flush()
func _round(d: Dictionary) -> Dictionary:
	var r := {}
	for k in d: r[k] = snappedf(float(d[k]), 0.0001)
	return r
func _state(g, what: String) -> Dictionary:
	return {"t": what, "seq": tag.seq, "cmd": tag.cmd, "day": g.w.day, "state": str(g.state)}
func _init():
	var a := OS.get_cmdline_user_args()
	var evs := Replay.load_events(a[0])
	out = FileAccess.open(a[1], FileAccess.WRITE)
	if "--live" in a: Cx.exp_live = a[a.find("--live") + 1]
	if "--modes" in a: Cx.exp_modes = Array(a[a.find("--modes") + 1].split(","))
	Cx.exp_log = func(g, n, cx):
		if n.is_evil() or n.is_shadow: return
		var d := _state(g, "mind")
		d["who"] = n.id
		d["insight"] = n.traits.get("insight", 0.5)
		d["base"] = _round(cx.posterior)
		for m in cx.exp:
			d[m] = _round(cx.exp[m].posterior); d["in" + m] = cx.exp[m]["in"]
		# Where the weight sits, on the one they suspect most: each thing, the core and the cases, as the real mind counts them.
		var top := ""
		for p in cx.posterior:
			if top == "" or cx.posterior[p] > cx.posterior[top]: top = p
		var parts := {}
		for it in cx["items"]:
			var x: float = float(it.lean.get(top, 0.0))
			if absf(x) >= 0.05: parts[str(it.key).left(26) + "(%d)" % it.cards.size()] = snappedf(x, 0.01)
		parts["CORE"] = snappedf(float(cx.core.get("lean", {}).get(top, 0.0)), 0.01)
		parts["CASES"] = snappedf(float(cx.cases.get("lean", {}).get(top, 0.0)), 0.01)
		d["top"] = top; d["parts"] = parts; d["members"] = cx.core.get("members", []).size(); d["proved"] = cx.core.get("proved", {})
		_w(d)
	var seen := {"n": 0}
	var hooks := {"before_command": func(g, e): tag.seq = int(e.seq); tag.cmd = str(e.data.get("cmd", "")),
		"after_command": func(g, _e, _ms): _events(g, seen),
		"on_filed": func(g_e, n): tag.cmd = "FILED %s" % n}
	var t0 := Time.get_ticks_msec()
	var rep: Dictionary = _passive(evs, seen) if "--passive" in a else Replay.replay(evs, 1 << 30, hooks)
	_events(rep.g, seen)
	_w({"t": "end", "ms": Time.get_ticks_msec() - t0, "diverged": rep.diverged, "evil": rep.g.w.evil_team().map(func(n): return n.id), "day": rep.g.w.day, "state": str(rep.g.state)})
	print("done ", Time.get_ticks_msec() - t0)
	quit()
func _events(g, seen: Dictionary) -> void:
	var evs: Array = g.w.dlog.entries
	for i in range(seen.n, evs.size()):
		var e: Dictionary = evs[i]
		if str(e.get("type", "")) in ["vote", "vote_tally", "nomination", "execution", "kill", "death", "votes", "nomination_vote", "case_end", "game_over", "day_start", "case_result", "vote_result"]:
			_w({"t": "ev", "type": e.type, "seq": tag.seq, "day": g.w.day, "actor": e.get("actor", ""), "target": e.get("target", ""), "data": e.get("data", {}), "reason": str(e.get("reason", "")).left(160)})
	seen.n = evs.size()

## A player who does nothing: declines, waits, hears nominations and never votes yes.
func _passive(evs: Array, seen: Dictionary) -> Dictionary:
	var g = Replay.new_game(evs)
	g.stream_meeting = false
	for i in 400:
		var c := ""
		match str(g.state):
			"approach": c = "decline"
			"day": c = "wait"
			"meeting": c = "done" if g.town_quiet else "wait"
			"talk": c = "bye"
			"nomination": c = "vote no" if g.w.meeting.pending.get("proceeded", false) else "hear"
			"night": c = "sleep"
			_: break
		tag.seq = i; tag.cmd = c
		g.command(c)
		_events(g, seen)
	return {"g": g, "diverged": false}
