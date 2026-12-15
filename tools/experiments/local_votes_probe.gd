## Local only (Quill, Dec 15; never committed): every counted ballot's tally, so the case-strength
## rerun can join presentations to the votes that followed. Reads the dev log only.
extends RefCounted

var out = null
var _n: int = 0


func begin(g, _seed: int, writer) -> void:
	out = writer
	_n = g.w.dlog.entries.size()


func before(g, _cmd: String, _seq: int) -> void:
	_n = g.w.dlog.entries.size()


func after(g, cmd: String, _reply: String, seq: int) -> void:
	var entries: Array = g.w.dlog.entries
	for i in range(_n, entries.size()):
		var e: Dictionary = entries[i]
		if str(e.get("type", "")) != "vote_tally":
			continue
		var d: Dictionary = e.get("data", {})
		var row: Dictionary = out.key(g, seq, cmd, "vote")
		row.merge({"nominee": str(d.get("nominee", "")), "by": str(d.get("by", "")), "yes": d.get("yes", []).duplicate(),
			"no": d.get("no", []).duplicate(), "count": d.get("count", 0), "threshold": d.get("threshold", 0),
			"outcome": str(d.get("outcome", "")), "voter_parts": d.get("voter_parts", {}).duplicate(true)})
		out.write("local_votes", row)
	_n = entries.size()


func finish(_g) -> void:
	pass
