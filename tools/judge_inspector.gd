## Replay worker for judge_inspector.py. Read the same stored refresh as the agency
## probes. Never ask for a fresh judgement while replaying a player's commands.
extends SceneTree

const Replay = preload("res://tools/log_replay.gd")
const DryVote = preload("res://tools/dry_vote.gd")
const Reply = preload("res://tools/probes/agency_reply.gd")
const Judge = preload("res://tools/probes/agency_judge.gd")

const EvidenceProbe = preload("res://tools/judge_evidence.gd")
const Tuning = preload("res://sim/tuning.gd")

var route := []
var reports := {}
var snapshots := {}
var nominator := ""
var listener: String
var target: String
var start: int
var card: int
var rows: Array = []
var problem := ""
var divergence := -1


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 8:
		printerr("Run python tools/judge_inspector.py --help")
		quit(2)
		return
	var events := Replay.load_events(args[0])
	nominator = "" if args[7] == "-" else args[7]
	for who in args[1].split(",", false):
		reports[who] = {"rows": []}
	target = args[2]
	start = int(args[3])
	card = int(args[4])
	var digest := {}
	var hooks := Replay.digest_hooks(events, {
		"before_command": _before, "after_command": _after,
		"on_diverge": func(e, _step, _out): divergence = int(e.seq)
	}, digest)
	var result := Replay.replay(events, int(args[5]) + 1, hooks)
	if result.g == null or rows.size() < 2 or problem != "":
		printerr(problem if problem != "" else "No presentation replayed.")
		quit(1)
		return
	var file := FileAccess.open(args[6], FileAccess.WRITE)
	if file == null:
		printerr("Cannot write replay result.")
		quit(1)
		return
	for who in snapshots:
		reports[who]["evidence"] = EvidenceProbe.analyze(snapshots[who], target)
	file.store_string(JSON.stringify({"path": route, "listeners": reports, "digest": digest, "output_divergence": divergence}))
	file.close()
	quit()


func _before(g, e) -> void:
	if int(e.seq) != start:
		return
	for who in reports:
		listener = who
		rows = reports[who].rows
		_begin_listener(g, e)


func _begin_listener(g, e) -> void:
	var n = g.w.by_id.get(listener)
	if n == null or n.is_evil() or not n.alive or listener == target or not g.w.by_id.has(target):
		problem = "Choose a living good listener other than the target. Use NPC IDs (e.g. bart)."
		return
	var filed := Reply.case_card(g, str(e.data.cmd))
	if int(filed.get("n", -1)) != card or filed.get("workshop_case", {}).get("conclusion", {}).get("target") != target:
		problem = "Filed case or target differs on replay. Check the build and log."
		return
	_snapshot(g, e, true)


func _after(g, e, _ms) -> void:
	var pending: Dictionary = g.w.meeting.get("pending", {})
	route.append([int(e.seq), g.w.day, g.w.phase, g.state, g.board.size(),
		pending.get("nominee", ""), pending.get("by", ""), g.w.meeting.get("block", ""),
		g.w.living().map(func(n): return n.id)])
	if int(e.seq) >= start and problem == "":
		for who in reports:
			listener = who
			rows = reports[who].rows
			_snapshot(g, e, false)


func _snapshot(g, e, before: bool) -> void:
	var n = g.w.by_id[listener]
	var key := listener + ":good"
	var proposal: Dictionary = g._workshop_evaluations.get(key, {}).get("proposal", {})
	var cx: Dictionary = proposal.get("connections", {})
	var row := {"player_trust": n.trust, "credibility": n.credibility,
		"fresh_pressure": _pressure(g.w, n), "seq": int(e.seq), "day": g.w.day, "command": "Before presentation" if before else str(e.data.cmd),
		"trust": n.npc_trust.duplicate(), "pressure": n.consensus_pressure.get(target, 0.0),
		"accusers": _voices(g.w.stances), "defenders": _voices(g.w.defences)}
	if int(e.seq) == start and not before:
		var stored: Dictionary = n.workshop_state.get("presentations", {}).get(str(card), {})
		row["badge"] = stored.get("lift_cat", "")
		row["selected"] = stored.get("selected", []).duplicate()
		snapshots[listener] = {"prepared": g._workshop_plans.get(key, {}).get("prepared", {}).duplicate(true),
			"ids": row.selected, "items": cx.get("items", []).duplicate(true), "held": {}}
		for it in snapshots[listener].items:
			for id in it.cards:
				snapshots[listener].held[id] = true
	if g.w.meeting.has("block"):
		row["dry"] = DryVote.evaluate_id(g.w, listener, target)
		var meeting: Dictionary = g.w.meeting
		g.w.meeting = meeting.duplicate(true)
		g.w.meeting.erase("player_votes_no")
		row["votes"] = {}
		var signals := {"neutral": null, "yes": true, "no": false}
		for choice in signals:
			var signal_value = signals[choice]
			row.votes[choice] = DryVote.evaluate_id(g.w, listener, target, nominator, signal_value)
		g.w.meeting = meeting
	if cx.get("posterior", {}).has(target):
		row["breakdown"] = Judge.judge_rows(g, listener).get(target, {})
		row["acting"] = cx.posterior[target]
		row["judge"] = cx.get("judge_posterior", {}).get(target)
		row["effect"] = proposal.get("effects", {}).get(target, {}).duplicate(true)
		row["items"] = _items(g, key, cx)
		row["cases"] = cx.get("cases", {}).get("entries", []).duplicate(true)
	rows.append(row)


func _voices(stances: Dictionary) -> Array:
	var result := []
	for who in stances:
		if stances[who].target == target and who != listener and who != target:
			result.append(who)
	return result


func _items(g, key: String, cx: Dictionary) -> Array:
	var view: Dictionary = g._workshop_plans.get(key, {}).get("prepared", {}).get("view", {})
	var by_id := {}
	for c in view.get("cards", []):
		by_id[c.id] = {"id": c.id, "text": c.get("text", ""), "source": c.get("source", ""),
			"learned": c.get("learned_at"), "observed": c.get("observed_at")}
	var items := []
	for it in cx.get("items", []):
		var cards := []
		for id in it.cards:
			cards.append(by_id.get(id, {"id": id}))
		items.append({"key": it.key, "kind": it.kind, "cards": cards, "attention": it.get("attention"),
			"lift": it.get("lift", 0.0), "lean": it.lean.get(target, 0.0)})
	return items

## Mirror refresh_consensus without applying it or writing a thought to the log.
func _pressure(w, n) -> float:
	var vals := []
	for who in _voices(w.stances):
		var st: Dictionary = w.stances[who]
		var hint: float = Tuning.Meeting.CONSENSUS_HINT if st.get("hint", false) else 1.0
		vals.append(Tuning.Meeting.CONSENSUS_BASE * hint * (0.5 + n.npc_trust.get(who, 0.5))
			* pow(Tuning.Meeting.CONSENSUS_FADE, w.day - st.day))
	vals.sort()
	vals.reverse()
	var score := 0.0
	for i in range(vals.size()):
		score += vals[i] * pow(0.5, i)
	score = minf(score, Tuning.Meeting.CONSENSUS_CAP)
	for who in _voices(w.defences):
		score -= Tuning.Meeting.VIBES_SWAY * (0.5 + n.npc_trust.get(who, 0.5)) * pow(Tuning.Meeting.CONSENSUS_FADE, w.day - w.defences[who].day)
	return 0.0 if w.proven_good(target) else maxf(score, 0.0)
