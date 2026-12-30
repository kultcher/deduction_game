## Experiment (never merges): replays a logged game, with each good mind also weighed under the human-town rules beside it.
##   -- LOG OUT [--live MODE] [--modes A,B,AB]
extends SceneTree
const Replay = preload("res://tools/log_replay.gd")
const Cx = preload("res://workshop/connections.gd")
var tag := {"seq": 0, "cmd": ""}
var out: FileAccess
var kinds := {}
var full = null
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
	if "--full" in a:   # -- LOG OUTDIR --passive --full SEED: the styles_full probe over a town with nobody playing
		var w = load("res://tools/probes/probe_out.gd").new(a[a.find("--full") + 2], int(a[a.find("--full") + 1]))
		full = load("res://tools/probes/styles_full.gd").new()
		var got: Dictionary = _passive(evs, {"n": 0}, w)
		full.finish(got.g)
		w.close()
		print("done")
		quit()
		return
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
		# How hard others' readings land: the most each moves anyone, by an evil teller's or an honest one's.
		var f := func(r):
			var o := {"evil": 0.0, "good": 0.0, "nights": 0.0, "ne": 0, "ng": 0}
			for it in r["items"]:
				var most := 0.0
				for p in it.lean: most = maxf(most, absf(float(it.lean[p])))
				if it.kind == "movement" or str(it.key).begins_with("night:"): o.nights += most; continue
				var srcs := {}
				for id in it.cards:
					var c = n.id if not kinds.has(id) else kinds[id]
					srcs[c] = true
				if srcs.size() != 1 or srcs.has(n.id) or srcs.has(""): continue
				var s = g.w.by_id.get(srcs.keys()[0])
				if s == null: continue
				var k := "evil" if s.is_evil() else "good"
				o[k] += most; o["n" + k.left(1)] += 1
			return o
		kinds.clear()
		d["why"] = {}
		var vc := {}
		for c in g._workshop_plans.get(n.id + ":good", {}).get("prepared", {}).get("view", {}).get("cards", []): vc[c.id] = c
		var tag_of := func(id): return "%s/%s/%s/%d" % [vc[id].kind, vc[id].get("source", ""), vc[id].get("role", ""), int(vc[id].get("night", -1))] if vc.has(id) else "?"
		for m in ["base"] + cx.exp.keys():
			var rr = cx if m == "base" else cx.exp[m].get("result", {})
			if rr.is_empty(): continue
			var tp := ""
			for p in rr.posterior:
				if tp == "" or rr.posterior[p] > rr.posterior[tp]: tp = p
			var w := {"top": tp, "core": snappedf(float(rr.core.get("lean", {}).get(tp, 0.0)), 0.01), "proved": rr.core.get("proved", {}).has(tp)}
			for it in rr["items"]:
				var x := float(it.lean.get(tp, 0.0))
				if absf(x) >= 0.15: w[str(it.cards.map(tag_of))] = snappedf(x, 0.01)
			d.why[m] = w
		d["kinds"] = {}
		for id in vc: d.kinds[vc[id].kind] = int(d.kinds.get(vc[id].kind, 0)) + 1
		var plan: Dictionary = g._workshop_plans.get(n.id + ":good", {})
		for c in plan.get("prepared", {}).get("view", {}).get("cards", []):
			kinds[c.id] = str(c.get("source", "")) if c.kind == "report" else ""
			if c.kind == "town_hall":
				var roles: Array = c.get("data", {}).get("roles", [])
				var pub: Array = g.w.public_claims.filter(func(pc): return str(pc.role) in roles and str(pc.who) != n.id).map(func(pc): return str(pc.who))
				var has: Array = plan.prepared.view.cards.filter(func(x): return x.kind in ["claim", "report"] and str(x.get("role", "")) in roles and str(x.get("source", "")) in pub).map(func(x): return x.source + ":" + x.kind)
				var its: Array = cx["items"].filter(func(it): return c.id in it.cards).map(func(it): return [str(it.key).left(20), it.cards.size(), snappedf(it.lean.values().map(func(x): return absf(x)).max() if not it.lean.is_empty() else 0.0, 0.01)])
				_w(_state(g, "th").merged({"who": n.id, "roles": roles, "said": pub, "holds": has, "items": its, "H": snappedf(cx.exp["H"].result["items"].filter(func(it): return c.id in it.cards).map(func(it): return it.lean.values().map(func(x): return absf(x)).max() if not it.lean.is_empty() else 0.0).max(), 0.01) if cx.exp.has("H") else -1}))
		# A style beside today's: for whoever either suspects most, what each clue counts for, as [today's, the style's], in log-odds.
		for m in cx.exp:
			if not cx.exp[m].has("leans"): continue
			var x: Dictionary = cx.exp[m]
			var tops := []
			for post in [cx.posterior, x.posterior]:
				var tp := ""
				for p in post:
					if tp == "" or post[p] > post[tp]: tp = p
				if not tp in tops: tops.append(tp)
			d["clues" + m] = {}
			for p in tops:
				var each := {}
				for it in cx["items"]:
					var pair := [snappedf(float(it.lean.get(p, 0.0)), 0.01), snappedf(float(x.leans.get(it.key, {}).get(p, 0.0)), 0.01)]
					if absf(pair[0]) >= 0.05 or absf(pair[1]) >= 0.05: each[str(it.cards.map(tag_of))] = pair
				each["TOGETHER"] = [snappedf(float(cx.core.get("lean", {}).get(p, 0.0)), 0.01), snappedf(float(x.core.get(p, 0.0)), 0.01)]
				each["CASES"] = [snappedf(float(cx.cases.get("lean", {}).get(p, 0.0)), 0.01), snappedf(float(x.cases.get(p, 0.0)), 0.01)]
				each["TOO NEAT"] = [0.0, snappedf(float(x.too_neat.get(p, 0.0)), 0.01)]
				d["clues" + m][p] = each
		d["land"] = f.call(cx)
		d["pile"] = []
		for it in cx["items"]:
			if it.kind == "movement" or str(it.key).begins_with("night:"):
				for c in plan.get("prepared", {}).get("view", {}).get("cards", []):
					if c.id in it.cards: d.pile.append("%s/%s/%s/n%d%s" % [c.kind, c.get("source", ""), c.get("role", ""), int(c.get("night", -1)), "/hw%.2f" % c.hearing_weight if c.has("hearing_weight") else ""])
		for m in cx.exp:
			if cx.exp[m].has("values"):
				var vals = cx.exp[m]["values"]
				d["land" + m] = f.call({"items": cx["items"].filter(func(it): return vals.has(it.key) and not vals[it.key].impossible).map(func(it): return {"key": it.key, "kind": it.kind, "cards": it.cards, "lean": vals[it.key].lean})})
			if cx.exp[m].has("result"): d["land" + m] = f.call(cx.exp[m].result)
		d["trust"] = _round(n.npc_trust)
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
	Cx.exp_log = Callable()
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
func _passive(evs: Array, seen: Dictionary, writer = null) -> Dictionary:
	var g = Replay.new_game(evs)
	if full != null: full.begin(g, 0, writer)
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
