## Experiment (never merges): what each case the bot presents is built on: its target, and each card it cites, by kind, teller, gift and whom it names.
extends RefCounted
const WorkshopCanvas = preload("res://game/workshop_canvas.gd")
const Reply = preload("res://tools/probes/agency_reply.gd")
var out = null

func begin(_g, _seed: int, writer) -> void:
	out = writer

func before(g, cmd: String, seq: int) -> void:
	if not cmd.begins_with("present "):
		return
	var n: int = int(cmd.get_slice(" ", 1))
	if n < 1 or n > g.board.size():
		return
	var card: Dictionary = g.board[n - 1]
	var value: Dictionary = card.get("workshop_case", {})
	var by_id: Dictionary = {}
	for c in WorkshopCanvas.view(g).get("cards", []):
		by_id[c.id] = c
	var cited: Array = []
	var people: Array = g.w.npcs.map(func(x): return x.id)
	for id in value.get("cards", []):
		var c: Dictionary = by_id.get(id, {})
		var text: String = JSON.stringify([c.get("data", {}), c.get("subject", ""), c.get("subjects", [])])
		cited.append({"kind": c.get("kind", "?"), "by": c.get("source", ""), "role": c.get("role", ""), "names": people.filter(func(p): return text.contains("\"%s\"" % p))})
	out.write("styles_cases", out.key(g, seq, cmd, "present").merged({"target": Reply.case_target(g, cmd), "type": value.get("conclusion", {}).get("type", ""), "cited": cited}))
