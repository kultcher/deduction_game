## C4 (agency review step 2, Michael, Dec 14; never merges): does the Workshop reward the
## connection a player demonstrates, and only that? Each seed is played passively to its day-2
## meeting, then replayed identically for each arm, so every arm starts from the same state.
## From the player's board it picks a target T and the pair of public cards bearing on T whose
## joint likelihood ratio most exceeds the product of the two alone (the strongest connection),
## plus unrelated cards for padding. Arms, each presented to the town through the real Workshop
## path (WorkshopCanvas.file, then "present <n>"):
##   B   each card as its own case (two presentations)
##   C   one case linking the two
##   D   C, then C again (an unchanged repeat)
##   E1  C plus one unrelated card;  E4  C plus four
##   F   the two cards argued against an unrelated person U (an unsupported link)
## Mock control: the one-presentation-per-meeting flag is reset between presentations, so B and D
## can happen in one meeting. That's the experiment's, never the game's.
## For each good listener (not T or U): the judge's chance for T (or U in F) before the first
## presentation and after the last (agency_judge.judge_rows), and the listener's class for the pair
## before anything was presented: "unheld" (holds neither card), "held" (holds both, not joined),
## "joined" (both in one item or in its core: the connection already made), or "partial".
##   godot --headless --path . --script res://tools/experiments/c4_demonstrated_connection.gd [-- --seeds 20]
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Analyst = preload("res://tools/analyst.gd")
const WorkshopCanvas = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")
const Judge = preload("res://tools/probes/agency_judge.gd")
const Probe = preload("res://tools/probes/agency_presentation.gd")
const Caches = preload("res://workshop/caches.gd")

const ARMS = ["B", "C", "D", "E1", "E4", "F"]
const NPCS = 10
const DAY = 2

# arm -> class -> [sum of deltas, count]
var tally: Dictionary = {}


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var n_seeds: int = int(args[args.find("--seeds") + 1]) if "--seeds" in args else 12
	var used: int = 0
	var s: int = Seeds.SEEDS_FROM
	while used < n_seeds and s < Seeds.SEEDS_FROM + n_seeds * 4:
		if _seed(s):
			used += 1
		s += 1
	print("\nC4 over %d seeds (10 NPCs, day-2 meeting). Mean change in the listener's chance for the argued person:" % used)
	print("%-4s %-28s %-28s %-28s %-28s" % ["arm", "unheld", "held, not joined", "joined", "partial"])
	for arm in ARMS:
		var cells: Array = []
		for cls in ["unheld", "held", "joined", "partial"]:
			var t: Array = tally.get(arm, {}).get(cls, [0.0, 0])
			cells.append("%+.3f (n=%d)" % [t[0] / maxf(1.0, float(t[1])), int(t[1])] if int(t[1]) > 0 else "-")
		print("%-4s %-28s %-28s %-28s %-28s" % ([arm] + cells))
	quit(0)


func _seed(s: int) -> bool:
	Caches.clear_all()
	var g = Seeds.play_to_meeting(s, DAY, NPCS)
	if g == null:
		return false
	var pick: Dictionary = _pick(g)
	if pick.is_empty():
		print("seed %d: no connected pair on the board" % s)
		return false
	print("seed %d: T=%s pair %s synergy %.2f, extras %d, U=%s" % [s, pick.t, str(pick.pair), pick.synergy, pick.extras.size(), pick.u])
	for arm in ARMS:
		Caches.clear_all()
		var ga = Seeds.play_to_meeting(s, DAY, NPCS)
		if ga == null:
			return false
		_arm(ga, arm, pick)
	return true


## T, the connected pair, padding and U, from the board at the meeting.
func _pick(g) -> Dictionary:
	var view: Dictionary = WorkshopCanvas.view(g)
	var cards: Array = view.get("cards", []).filter(func(c): return str(c.get("kind", "")) in Analyst.EVIDENCE_KINDS)
	var state: Dictionary = Analyst.new_state(0.5)
	var best: Dictionary = {}
	for t in g.w.living():
		var bearing: Array = cards.filter(func(c): return Analyst._bears_on(view, c, t.id))
		if bearing.size() < 2:
			continue
		var singles: Array = []
		for c in bearing.slice(0, 8):
			var one: Dictionary = Analyst.evaluate(g, view, [c.id], {}, t.id, state)
			if one.get("ready", false) and not one.get("impossible", true) and float(one.lr) > 0.0:
				singles.append([c.id, float(one.lr)])
		for i in range(singles.size()):
			for j in range(i + 1, singles.size()):
				var both: Dictionary = Analyst.evaluate(g, view, [singles[i][0], singles[j][0]], {}, t.id, state)
				if not both.get("ready", false) or both.get("impossible", true) or float(both.lr) <= 1.0:
					continue
				var syn: float = log(float(both.lr)) - log(singles[i][1]) - log(singles[j][1])
				if best.is_empty() or syn > float(best.synergy):
					best = {"t": t.id, "pair": [singles[i][0], singles[j][0]], "synergy": syn}
	if best.is_empty():
		return {}
	var extras: Array = cards.filter(func(c): return not Analyst._bears_on(view, c, best.t) and not (c.id in best.pair)).map(func(c): return c.id)
	var others: Array = g.w.living().filter(func(p): return p.id != best.t and not cards.any(func(c): return c.id in best.pair and Analyst._bears_on(view, c, p.id)))
	best["extras"] = extras.slice(0, 4)
	best["u"] = others[0].id if not others.is_empty() else ""
	return best


func _file(g, ids: Array, target: String) -> int:
	var view: Dictionary = WorkshopCanvas.view(g)
	var model = CanvasModel.new(view)
	var root: String = model.selected
	model.nodes[root].conclusion = {"type": "evil", "target": target, "at": view.alignment_epoch}
	for cid in ids:
		var node: String = "e:" + str(cid)
		if model.nodes.has(node) and not model.nodes[node].has("merged"):
			model.connect_cards(node, root)
	var compiled: Dictionary = model.compile(root)
	var check: Dictionary = WorkshopCanvas.status(g, compiled)
	if check.get("blocked", true):
		return 0
	return WorkshopCanvas.file(g, compiled, 0)


func _present(g, n: int) -> String:
	g.presented_today = false  # mock control (see the header)
	return g.command("present %d" % n)


func _arm(g, arm: String, pick: Dictionary) -> void:
	var target: String = pick.u if arm == "F" else pick.t
	if target == "":
		return
	var probe = Probe.new()
	var listeners: Array = g.w.living_good().filter(func(n): return not (n.id in [pick.t, pick.u]))
	var before: Dictionary = {}
	var cls: Dictionary = {}
	for n in listeners:
		var row: Dictionary = Judge.judge_rows(g, n.id)
		if not row.has(target):
			continue
		before[n.id] = float(row[target].posterior)
		cls[n.id] = _class(probe._listener_state(g, n), pick.pair)
	var plan: Array = []
	match arm:
		"B": plan = [[pick.pair[0]], [pick.pair[1]]]
		"C": plan = [pick.pair]
		"D": plan = [pick.pair, pick.pair]
		"E1": plan = [pick.pair + pick.extras.slice(0, 1)]
		"E4": plan = [pick.pair + pick.extras.slice(0, 4)]
		"F": plan = [pick.pair]
	var filed: Dictionary = {}
	for ids in plan:
		var sig: String = JSON.stringify(ids)
		if not filed.has(sig):
			filed[sig] = _file(g, ids, target)
		if int(filed[sig]) <= 0:
			print("  %s: case %s blocked" % [arm, str(ids)])
			return
		_present(g, int(filed[sig]))
	var heard: Dictionary = {}
	for e in g.w.dlog.entries:
		if str(e.get("type", "")) == "argument_stance":
			heard[str(e.get("actor", ""))] = str(e.get("data", {}).get("stance", ""))
	for lid in before:
		var row: Dictionary = Judge.judge_rows(g, lid)
		if not row.has(target):
			continue
		var d: float = float(row[target].posterior) - float(before[lid])
		if "--debug" in OS.get_cmdline_user_args():
			print("  %s %s %-8s %.3f -> %.3f  stance %s" % [arm, lid, cls[lid], before[lid], float(row[target].posterior), heard.get(lid, "(none)")])
		if not tally.has(arm):
			tally[arm] = {}
		var t: Array = tally[arm].get(cls[lid], [0.0, 0])
		tally[arm][cls[lid]] = [t[0] + d, t[1] + 1]


static func _class(snap: Dictionary, pair: Array) -> String:
	var held: int = pair.filter(func(id): return snap.held.has(str(id))).size()
	if held == 0:
		return "unheld"
	if held == 1:
		return "partial"
	var items: Array = pair.map(func(id): return str(snap.card_item.get(str(id), "")))
	var same_item: bool = items[0] != "" and items[0] == items[1]
	var both_core: bool = items.all(func(k): return k != "" and snap.core_keys.has(k))
	return "joined" if same_item or both_core else "held"
