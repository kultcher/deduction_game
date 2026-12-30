## Experiment (never merges): everything the styles write-up needs from one game (docs/design/reasoning_styles.md). Each good mind is weighed as today, in each
## style beside it, and with whole kinds of clue turned to nothing; which one it acts on is the build's (Connections.exp_live). Changes nothing in the game.
##   t mind   who, style, strength, day, alive, trust in nobody else's word: base (where they'd start, from public facts), posts {mode: {person: chance}},
##            items [[physical, gift, other, own, theirs-and-not-about-them, movement?, [clues], {person: lean}]], core, core_cards, cases, rest, proved
##   t out    the last weighing of the day again, with the gift or the physical evidence really left out before anything's weighed ("all": with everything,
##            and no memory of what they'd tied together, the fair thing to compare with), and "apart": each night clue weighed by itself, summed
##   t ev     votes, hangings, deaths, the end;  t deal  who's who
extends RefCounted

const Cx = preload("res://workshop/connections.gd")
const MODES := ["sMr", "sMr:2x", "sMr:i10", "sMr:i20", "sMr:x", "sMr:i10x", "sZ", "sG", "sP"]
const EVENTS := ["vote", "vote_tally", "nomination", "execution", "kill", "death", "game_over", "vote_result"]

var out = null
var _g = null
var _cmd: String = ""
var _seq: int = 0
var _last: Dictionary = {}
var _held: Dictionary = {}   # who: [day, args] of their latest weighing
var _seen: int = 0
var _dealt: bool = false
var skipped: int = 0


func begin(g, _seed: int, writer) -> void:
	out = writer
	_g = g
	Cx.exp_modes = MODES.duplicate()
	Cx.exp_live = OS.get_environment("EXP_LIVE")   # which way they act: "" as today, "sMr:i10" in that style
	Cx.exp_keep_args = true
	Cx.exp_args = {}
	Cx.exp_log = _saw


func before(_game, cmd: String, seq: int) -> void:
	_cmd = cmd
	_seq = seq


func after(g, _c: String, _reply: String, _s: int) -> void:
	_events(g)


func finish(g) -> void:
	for who in _held.keys():
		_leave_out(who)
	_events(g)
	_row({"t": "end", "skipped": skipped, "live": Cx.exp_live, "deal": _deal(g)})
	Cx.exp_modes = []
	Cx.exp_live = ""
	Cx.exp_keep_args = false
	Cx.exp_args = {}
	Cx.exp_log = Callable()
	_g = null


func _row(d: Dictionary) -> void:
	out.write("styles_full", out.key(_g, _seq, _cmd, "row").merged(d, true))


static func _deal(g) -> Dictionary:
	var d: Dictionary = {}
	for n in g.w.npcs:
		d[n.id] = {"role": n.role, "evil": n.is_evil(), "alive": n.alive, "died": int(n.death_day)}
	return d


func _events(g) -> void:
	if not _dealt:
		_dealt = true
		_row({"t": "deal", "deal": _deal(g)})
	var evs: Array = g.w.dlog.entries
	for i in range(_seen, evs.size()):
		var e: Dictionary = evs[i]
		if str(e.get("type", "")) in EVENTS:
			# Who's evil at the time goes with a hanging and a vote: a Scion or a turned soul changes it.
			_row({"t": "ev", "type": e.type, "actor": e.get("actor", ""), "target": e.get("target", ""), "data": e.get("data", {}), "evil": _evil(g), "alive": _alive(g)})
	_seen = evs.size()


static func _evil(g) -> Array:
	return g.w.npcs.filter(func(m): return m.is_evil()).map(func(m): return m.id)


static func _alive(g) -> Array:
	return g.w.npcs.filter(func(m): return m.alive).map(func(m): return m.id)


static func _round(d: Dictionary, to: float = 0.001) -> Dictionary:
	var r: Dictionary = {}
	for k in d:
		var x: float = snappedf(float(d[k]), to)
		if to < 0.01 or x != 0.0:
			r[k] = x
	return r


func _saw(g, n, cx: Dictionary) -> void:
	if g != _g or n.is_evil() or n.is_shadow or not cx.get("exp", {}).has(MODES[0]):
		return
	_events(g)
	var day: int = int(g.w.day)
	if _held.has(n.id) and int(_held[n.id][0]) != day:
		_leave_out(n.id)
	var args: Dictionary = Cx.exp_args.get(n.id, {})
	if not args.is_empty() and args.today == cx.today:
		_held[n.id] = [day, args, int(g.w.phase)]
	else:
		skipped += 1
	var posts: Dictionary = {"acts": _round(cx.posterior), "today": _round(cx.today)}
	for m in MODES:
		posts[m] = _round(cx.exp[m].posterior)
	if _last.get(n.id, []) == [posts, g.w.phase, day]:
		return
	_last[n.id] = [posts, g.w.phase, day]
	var by_id: Dictionary = {}
	for c in args.get("view", {}).get("cards", []):
		by_id[c.id] = c
	var people: Array = g.w.npcs.map(func(m): return m.id)
	var its: Array = []
	for it in cx["items"]:
		var r: Array = _sorts(by_id, it.cards, n.id, people)
		its.append(r + [it.kind == "movement" or str(it.key).begins_with("night:"), it.cards.map(func(id): return _tag(by_id.get(id, {}))), _round(it.lean, 0.01)])
	var core_cards: Array = cx.core.get("firsthand", []).duplicate()
	for it in cx["items"]:
		if it.key in cx.core.get("seed", []) or it.key in cx.core.get("members", []):
			for id in it.cards:
				if not id in core_cards:
					core_cards.append(id)
	var rest: Dictionary = {}
	for x in [cx.get("withheld", {}), cx.get("spared", {})]:
		for p in x.get("lean", {}):
			rest[p] = float(rest.get(p, 0.0)) + float(x.lean[p])
	_row({"t": "mind", "who": n.id, "style": cx.exp["sMr"]["in"][0], "strength": cx.exp["sMr"]["in"][1], "alive": _alive(g), "evil": _evil(g), "prior": _round(cx.prior), "base": _round(cx.baseline),
		"posts": posts, "items": its, "core": _round(cx.core.get("lean", {}), 0.01), "core_cards": _sorts(by_id, core_cards, n.id, people), "cases": _round(cx.cases.get("lean", {}), 0.01),
		"rest": _round(rest, 0.01), "proved": cx.core.get("proved", {})})


static func _tag(c: Dictionary) -> String:
	return "%s/%s/%s/%d" % [c.get("kind", "?"), str(c.get("source", "")), str(c.get("role", "")), int(c.get("night", -1))]


## [physical, gift, other, their own, told by someone else and not about the listener]
static func _sorts(by_id: Dictionary, ids: Array, me: String, people: Array) -> Array:
	var r: Array = [0, 0, 0, 0, 0]
	for id in ids:
		if not by_id.has(id):
			continue
		r[["physical", "gift", "other"].find(Cx.exp_sort(by_id[id]))] += 1
		if str(by_id[id].get("source", "")) == me:
			r[3] += 1
		elif str(by_id[id].get("source", "")) != "" and not me in Cx._names(by_id, [id], people):
			r[4] += 1
	return r


## Their last weighing of the day, again.
func _leave_out(who: String) -> void:
	var day: int = int(_held[who][0])
	var a: Dictionary = _held[who][1]
	_held.erase(who)
	if day < 1:
		return
	var was: Array = [Cx.exp_modes, Cx.exp_live, Cx.exp_log, Cx.exp_keep_args]
	Cx.exp_modes = []
	Cx.exp_live = ""
	Cx.exp_log = Callable()
	Cx.exp_keep_args = false
	var kept: Dictionary = {}
	for kind in ["", "gift", "physical"]:
		var v: Dictionary = a.view.duplicate(false)
		var gone: Dictionary = {}
		for c in a.view.cards:
			if Cx.exp_sort(c) == kind:
				gone[c.id] = true
		v["cards"] = a.view.cards.filter(func(c): return not gone.has(c.id))
		var state: Dictionary = a.core_state.duplicate(true)
		state["core"] = {}
		var r: Dictionary = Cx.refresh(v, a.case_data, a.listener, a.held.filter(func(id): return not gone.has(id)), state)
		kept["all" if kind == "" else kind] = {"post": _round(r.posterior), "base": _round(r.baseline), "gone": gone.size(), "impossible": r.get("impossible", false)}
	# Each night clue by itself, against the pile they're weighed in.
	var run: Dictionary = Cx.begin(a.view, a.case_data, a.listener)
	var by_id: Dictionary = {}
	for c in a.view.cards:
		by_id[c.id] = c
	var pile: Dictionary = {}
	var apart: Dictionary = {}
	for it in Cx.items(by_id, a.held.filter(func(id): return by_id.has(id)), run.people, run.row):
		if it.kind != "movement" and not str(it.key).begins_with("night:"):
			continue
		var whole: Dictionary = Cx.value(run, it)
		for p in whole.lean:
			pile[p] = float(pile.get(p, 0.0)) + float(whole.lean[p])
		for id in it.ids:
			var one: Dictionary = Cx.value(run, {"key": it.key, "ids": [id], "ctx": it.ctx, "kind": "unit"})
			for p in one.lean:
				apart[p] = float(apart.get(p, 0.0)) + float(one.lean[p])
	Cx.exp_modes = was[0]
	Cx.exp_live = was[1]
	Cx.exp_log = was[2]
	Cx.exp_keep_args = was[3]
	_row({"t": "out", "who": who, "of_day": day, "today": _round(a.today), "without": kept, "pile": _round(pile, 0.01), "apart": _round(apart, 0.01)})
