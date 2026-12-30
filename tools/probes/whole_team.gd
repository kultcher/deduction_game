## Whether the town has worked it all out, and how early (Michael, Dec 29: "make sure that the game doesn't become a forgone conclusion"). A row each time a
## living good person's view changes, and one for each ballot, hanging, meeting that hangs nobody, killing and the end. Read with tools/whole_team.py. Reads stored state only
## (tools/probes/probe_out.gd rules).
##   python3 tools/sweep_shard.py ... --probe res://tools/probes/whole_team.gd --out DIR
extends RefCounted

# A Martyr who dies in the condemned person's place is a hanging too, logged as its own event: the Martyr is its actor (Codex on #1695).
const EVENTS := ["vote_tally", "execution", "martyr", "no_execution", "kill", "game_over"]

var out = null
var _last: Dictionary = {}
var _seen: int = 0


func begin(g, _seed: int, writer) -> void:
	out = writer
	_last = {}
	_seen = 0
	_look(g, "", -1)


func before(_g, _cmd: String, _seq: int) -> void:
	pass


func after(g, cmd: String, _reply: String, seq: int) -> void:
	_look(g, cmd, seq)


func finish(g) -> void:
	_look(g, "", -1)
	var deal: Dictionary = {}
	for n in g.w.npcs:
		deal[n.id] = {"role": n.role, "evil": n.is_evil()}
	out.write("whole_team", out.key(g, -1, "", "row").merged({"t": "end", "deal": deal}))


func _look(g, cmd: String, seq: int) -> void:
	var alive: Array = g.w.npcs.filter(func(n): return n.alive).map(func(n): return n.id)
	var evil: Array = g.w.npcs.filter(func(n): return n.is_evil()).map(func(n): return n.id)
	var evs: Array = g.w.dlog.entries
	for i in range(_seen, evs.size()):
		var e: Dictionary = evs[i]
		if str(e.get("type", "")) in EVENTS:
			out.write("whole_team", out.key(g, seq, cmd, "row").merged({"t": "ev", "type": e.type, "actor": e.get("actor", ""), "target": e.get("target", ""), "data": e.get("data", {}), "evil": evil, "alive": alive}))
	_seen = evs.size()
	for n in g.w.npcs:
		if not n.alive or n.is_evil():
			continue
		# The chance each is evil, as they last weighed it, not n.suspicion, which starts near nothing and runs about a quarter lower.
		var sus: Dictionary = {}
		var chances: Dictionary = g._workshop_evaluations.get(n.id + ":good", {}).get("proposal", {}).get("connections", {}).get("posterior", {})
		for p in chances:
			sus[p] = snappedf(float(chances[p]), 0.000001)
		if sus.is_empty():
			continue
		var now: Array = [int(g.w.day), sus]
		if _last.get(n.id, []) != now:
			var thought: bool = _last.get(n.id, [0, {}])[1] != sus   # a new day alone gets a row too, with nothing thought again
			_last[n.id] = now
			out.write("whole_team", out.key(g, seq, cmd, "row").merged({"t": "mind", "who": n.id, "posts": {"acts": sus}, "thought": thought, "alive": alive, "evil": evil}))
