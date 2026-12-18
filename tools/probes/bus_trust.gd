## MOCK (never merges; Lantern for Beadle's smarter-evil survey, Dec 18): does a bus buy evil trust?
## Read-only probe. For each bus event the log records, snapshots every living good listener's trust in
## and acting suspicion of every living evil soul, at the event and at the first command of the next
## two days. The busing actor is the subject and the other evil souls are the control.
## Events: "vote_own_minion" (the Demon votes to hang its own Minion, evil.gd), "nominate_teammate"
## (the cover mind nominates a teammate, mind_meeting.gd), "lookout_teammate" (the Demon's Lookout ask
## names a walking teammate, vigil_suspect.gd) and "stock_agree" (taking stock: agrees a hanged
## teammate was evil, taking_stock.gd).
extends RefCounted

const Mind = preload("res://sim/mind.gd")

var out = null
var _seen: int = 0
var _pending: Array = []   # [{id, day, done: {1: bool, 2: bool}}]
var _n: int = 0


func begin(_g, _seed: int, writer) -> void:
	out = writer
	_seen = 0
	_pending = []
	_n = 0


func before(_g, _cmd: String, _seq: int) -> void:
	pass


func after(g, cmd: String, _reply: String, seq: int) -> void:
	var entries: Array = g.w.dlog.entries
	for i in range(_seen, entries.size()):
		var e: Dictionary = entries[i]
		var kind: String = _kind(g, e)
		if kind == "":
			continue
		_n += 1
		var row: Dictionary = out.key(g, seq, cmd, "bus")
		row["bus_id"] = _n
		row["kind"] = kind
		row["actor"] = str(e.get("actor", ""))
		row["teammate"] = _teammate(e)
		row["offset"] = 0
		row["state"] = _state(g)
		out.write("bus_trust", row)
		_pending.append({"id": _n, "day": int(g.w.day), "kind": kind, "actor": row.actor, "done": {}})
	_seen = entries.size()
	for p in _pending:
		for k in [1, 2]:
			if not p.done.has(k) and int(g.w.day) >= int(p.day) + k:
				p.done[k] = true
				var row: Dictionary = out.key(g, seq, cmd, "bus_follow")
				row["bus_id"] = p.id
				row["kind"] = p.kind
				row["actor"] = p.actor
				row["offset"] = k
				row["state"] = _state(g)
				out.write("bus_trust", row)


func finish(_g) -> void:
	pass


func _kind(g, e: Dictionary) -> String:
	if str(e.get("type", "")) != "think":
		return ""
	var actor = g.w.by_id.get(str(e.get("actor", "")))
	if actor == null or not actor.is_evil():
		return ""
	var d: Dictionary = e.get("data", {})
	var topic: String = str(d.get("topic", ""))
	var why: String = str(e.get("reason", ""))
	if topic == "vote" and why.begins_with("YES") and ("votes to execute own minion" in why or "votes for own minion" in why):
		return "vote_own_minion"
	if topic == "nominate" and "nominates teammate" in why:
		return "nominate_teammate"
	if topic == "lookout_ask":
		var t = g.w.by_id.get(str(d.get("suspect", "")))
		if t != null and t.is_evil():
			return "lookout_teammate"
	if topic == "evil_use" and str(d.get("use", "")) == "stock_credibility":
		return "stock_agree"
	return ""


func _teammate(e: Dictionary) -> String:
	var d: Dictionary = e.get("data", {})
	for k in ["nominee", "suspect", "target"]:
		if d.has(k):
			return str(d[k])
	return ""


## {listener: {evil_id: [trust, suspicion]}} for every living good listener and living evil soul.
func _state(g) -> Dictionary:
	var evil: Array = g.w.living().filter(func(x): return x.is_evil())
	var s: Dictionary = {}
	for l in g.w.living():
		if l.is_evil():
			continue
		var row: Dictionary = {}
		for x in evil:
			row[x.id] = [snappedf(float(l.npc_trust.get(x.id, 0.5)), 0.0001), snappedf(Mind.susp(l, x.id), 0.0001)]
		s[l.id] = row
	return s
