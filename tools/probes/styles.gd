## Experiment (never merges): the styles sweep. Once a phase, whom every living good soul suspects, as they'd act on it, and their style if the town has
## them. Reads stored state only (tools/probes/probe_out.gd rules).
extends RefCounted

const Cx = preload("res://workshop/connections.gd")

var out = null
var _last: String = ""


func begin(_g, _seed: int, writer) -> void:
	out = writer
	_last = ""


func before(_g, _cmd: String, _seq: int) -> void:
	pass


func after(g, cmd: String, _reply: String, seq: int) -> void:
	_row(g, cmd, seq, false)


func finish(g) -> void:
	_row(g, "", -1, true)


func _row(g, cmd: String, seq: int, last: bool) -> void:
	var tick: String = "%d/%d" % [g.w.day, g.w.phase]
	if tick == _last and not last:
		return
	_last = tick
	var alive: Array = g.w.npcs.filter(func(n): return n.alive)
	var ids: Array = g.w.npcs.map(func(n): return n.id)
	var row: Dictionary = out.key(g, seq, cmd, "end" if last else "phase")
	row["evil"] = g.w.npcs.filter(func(n): return n.is_evil()).map(func(n): return n.id)
	row["alive"] = alive.map(func(n): return n.id)
	row["who"] = {}
	for n in alive:
		if n.is_evil():
			continue
		var sus: Dictionary = {}
		for m in alive:
			if m.id != n.id:
				sus[m.id] = snappedf(float(n.suspicion.get(m.id, 0.0)), 0.001)
		row.who[n.id] = {"sus": sus, "style": Cx._exp_styles_of(Cx.exp_live, {"people": ids, "listener": {"id": n.id}}) if Cx.exp_live != "" else ""}
	out.write("styles", row)
