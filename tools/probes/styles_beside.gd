## Experiment (never merges): one game, every good mind weighed both ways each time it thinks: as today, and as its style in the mixed town with the offramp.
## Which one it acts on is the build's (Connections.exp_live: "" as today, "sMr" on its style). Changes nothing in the game. A row for each time someone's view changed:
##   who, day, phase, cmd, style, strength   the style's letters (S Simplifier, E Empiricist, K Conspiracist, B also Stubborn, none as now) and how strongly
##                                           it still acts (1 at the start, 0 late, the offramp)
##   today, styled                           how likely each person is to be evil, both ways
##   clues                                   for whoever either way suspects most: each clue as [today, styled], in log-odds. TOGETHER is what their own
##                                           knowledge and the clues tied to it say as one, CASES what cases put to them add, TOO NEAT the Conspiracist's
##   truth                                   who's evil
extends RefCounted

const Cx = preload("res://workshop/connections.gd")
const MODE := "sMr"

var out = null
var _g = null
var _cmd: String = ""
var _seq: int = 0
var _last: Dictionary = {}


func begin(g, _seed: int, writer) -> void:
	out = writer
	_g = g
	_last = {}
	Cx.exp_modes = [MODE]
	Cx.exp_log = _saw


func before(_game, cmd: String, seq: int) -> void:
	_cmd = cmd
	_seq = seq


func finish(_game) -> void:
	Cx.exp_modes = []
	Cx.exp_log = Callable()
	_g = null


static func _top(post: Dictionary) -> String:
	var best := ""
	for p in post:
		if best == "" or post[p] > post[best]:
			best = p
	return best


static func _round(d: Dictionary) -> Dictionary:
	var r: Dictionary = {}
	for k in d:
		r[k] = snappedf(float(d[k]), 0.001)
	return r


func _saw(g, n, cx: Dictionary) -> void:
	if g != _g or n.is_evil() or n.is_shadow or not cx.get("exp", {}).has(MODE):
		return
	var x: Dictionary = cx.exp[MODE]
	var today: Dictionary = _round(cx.today)
	var styled: Dictionary = _round(x.posterior)
	if _last.get(n.id, []) == [today, styled]:
		return
	_last[n.id] = [today, styled]
	var cards: Dictionary = {}
	for c in g._workshop_plans.get(n.id + ":good", {}).get("prepared", {}).get("view", {}).get("cards", []):
		cards[c.id] = "%s by %s%s, night %d" % [c.kind, str(c.get("source", "")), " (" + str(c.role) + ")" if str(c.get("role", "")) != "" else "", int(c.get("night", -1))]
	var clues: Dictionary = {}
	for p in [_top(cx.today), _top(x.posterior)]:
		if p == "" or clues.has(p):
			continue
		var each: Dictionary = {}
		for it in cx["items"]:
			var a: float = snappedf(float(it.lean.get(p, 0.0)), 0.01)
			var b: float = snappedf(float(x.leans.get(it.key, {}).get(p, 0.0)), 0.01)
			if absf(a) >= 0.05 or absf(b) >= 0.05:
				each[" + ".join(PackedStringArray(it.cards.map(func(id): return cards.get(id, "?"))))] = [a, b]
		for pair in [["TOGETHER", cx.core.get("lean", {}), x.core], ["CASES", cx.cases.get("lean", {}), x.cases], ["TOO NEAT", {}, x.too_neat]]:
			each[pair[0]] = [snappedf(float(pair[1].get(p, 0.0)), 0.01), snappedf(float(pair[2].get(p, 0.0)), 0.01)]
		clues[p] = each
	out.write("styles_beside", out.key(g, _seq, _cmd, "mind").merged({"who": n.id, "style": x["in"][0], "strength": x["in"][1], "today": today, "styled": styled,
		"clues": clues, "truth": g.w.npcs.filter(func(m): return m.is_evil()).map(func(m): return m.id)}))
