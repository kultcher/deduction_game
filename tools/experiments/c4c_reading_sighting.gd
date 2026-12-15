## C4c (agency review step 2, Michael, Dec 14; never merges): a connection that interacts rather
## than adds (Lantern, Dec 15). At the day-2 meeting, the Seer's "Yes" on {M, X} for the first night
## (M the Demon) and a good witness's sighting of X out on a block away from where the first
## night's victim died. Apart, the reading moves M and X alike and the sighting barely bears on
## either; together they say "M, not X". Control: the same sighting of Y, a good soul in neither.
## The gap between the two is the interaction.
## Mock controls: the Seer's honest entry is built by hand on a chosen pair (pick_targets would
## choose its own), and the witness's sighting is added to its memory; the Seer's other unshared
## readings stay private. Both are told in public through the meeting's own paths
## (MindMeeting._go_public; Social.deliver_public_sighting with GameBoard._facts, as a testimony
## turn does). Presentations go through WorkshopCanvas.file and "present <n>"; the
## one-per-meeting flag is reset between B's two (the experiment's, never the game's).
## Arms: B the two cards as separate cases, C one linked case; each for "x" (the sighting is of X)
## and "y" (of Y). Target M. Listeners: good, not the Seer or witness, starting 0.2 to 0.7 on M.
##   godot --headless --path . --script res://tools/experiments/c4c_reading_sighting.gd [-- --seeds 8] [--debug]
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const C = preload("res://sim/content.gd")
const WorkshopCanvas = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")
const GameBoard = preload("res://game/game_board.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const MindAnswers = preload("res://sim/mind_answers.gd")
const Social = preload("res://sim/social.gd")
const Judge = preload("res://tools/probes/agency_judge.gd")
const Probe = preload("res://tools/probes/agency_presentation.gd")
const Caches = preload("res://workshop/caches.gd")
const C4 = preload("res://tools/experiments/c4_demonstrated_connection.gd")

# Variants: "door" M seen at the victim's home block on the kill night (Lantern, Dec 15: the
# positive form), "mhouse" M seen at an unrelated block (its control); "x" X seen away from the
# victim's, "y" Y seen there (the first form, with --first).
var ARMS: Array = [["B", "door"], ["C", "door"], ["B", "mhouse"], ["C", "mhouse"]]
const NPCS = 10
const DAY = 2
const BAND = [0.2, 0.7]
const RANK = {"(none)": 0, "reject": 1, "partial": 2, "accept": 3}

var tally: Dictionary = {}
var debug: bool = false


func _make():
	var sc = ScriptDef.default_script()
	sc.forced = ["seer"]
	sc.minions.erase("poisoner")
	sc.secrets = ["unrequited"]
	return sc


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var n_seeds: int = int(args[args.find("--seeds") + 1]) if "--seeds" in args else 8
	debug = "--debug" in args
	if "--first" in args:
		ARMS = [["B", "x"], ["C", "x"], ["B", "y"], ["C", "y"]]
	var used: int = 0
	var s: int = Seeds.SEEDS_FROM
	while used < n_seeds and s < Seeds.SEEDS_FROM + n_seeds * 10:
		if _seed(s):
			used += 1
		s += 1
	print("\nC4c over %d deals (10 NPCs, day-2 meeting, listeners starting 0.2-0.7 on M). Change in the chance for M:" % used)
	print("%-10s %-22s %-22s %-30s" % ["arm", "held, not joined", "joined", "scoped verdict (rej/part/acc)"])
	for a in ARMS:
		var k: String = a[0] + "/" + a[1]
		var sc: Dictionary = tally.get(k, {}).get("scoped", {})
		print("%-10s %-22s %-22s %-30s" % [k, _cell(k, "held"), _cell(k, "joined"),
			"%d / %d / %d" % [int(sc.get("reject", 0)), int(sc.get("partial", 0)), int(sc.get("accept", 0))]])
	quit(0)


func _cell(k: String, key: String) -> String:
	var t: Array = tally.get(k, {}).get(key, [0.0, 0])
	return "%+.3f (n=%d)" % [t[0] / float(t[1]), int(t[1])] if int(t[1]) > 0 else "-"


func _seed(s: int) -> bool:
	Caches.clear_all()
	var g = Seeds.play_to_meeting(s, DAY, NPCS, _make())
	if g == null:
		return false
	var cast: Dictionary = _cast(g.w)
	if cast.is_empty():
		return false
	print("seed %d: M=%s X=%s Y=%s Seer=%s witness=%s victim=%s (died on %s), sighting block %s" % [s, cast.m, cast.x, cast.y, cast.se, cast.wit, cast.v, cast.vb, cast.sb])
	for a in ARMS:
		Caches.clear_all()
		var ga = Seeds.play_to_meeting(s, DAY, NPCS, _make())
		var ca: Dictionary = _cast(ga.w) if ga != null else {}
		if ca.is_empty():
			return false
		var pair: Array = _setup(ga, ca, a[1])
		if pair.is_empty():
			return false
		_arm(ga, a[0] + "/" + a[1], ca, pair)
	return true


func _cast(w) -> Dictionary:
	var se = w.living_with_role("seer")
	if se == null or se.is_evil() or se.gift_broken():
		return {}
	var m = w.by_id.get(w.demon_id)
	if m == null or not m.alive:
		return {}
	var victims: Array = w.npcs.filter(func(p): return not p.alive and p.death_cause == "demon" and int(p.death_day) == DAY - 1)
	if victims.is_empty():
		if debug:
			print("  cast: no Demon kill on night %d (%s)" % [DAY - 1, str(w.npcs.filter(func(p): return not p.alive).map(func(p): return [p.id, p.death_cause, p.death_day]))])
		return {}
	var v = victims[0]
	var good: Array = w.living_good().filter(func(p): return p != se and not w.registers_evil(p) and p.secret_mod != "marked" \
		and p.id != se.red_herring and p.home_block != v.home_block)
	if good.size() < 3:
		return {}
	var x = good[0]
	var y = good[1]
	var wit = good[2]
	# A block away from the victim's, X's and Y's homes, and the witness's (a street sighting).
	var sb: String = ""
	for b in C.BLOCKS:
		if not (b in [v.home_block, x.home_block, y.home_block, wit.home_block]):
			sb = b
			break
	if sb == "":
		return {}
	return {"se": se.id, "m": m.id, "x": x.id, "y": y.id, "wit": wit.id, "v": v.id, "vb": v.home_block, "sb": sb}


func _setup(g, cast: Dictionary, who: String) -> Array:
	var w = g.w
	var se = w.by_id[cast.se]
	var wit = w.by_id[cast.wit]
	var night: int = DAY - 1
	var pair: Array = [cast.m, cast.x]
	w._add_info(se, {"data": {"pair": pair, "yes": true}, "true": true,
		"text": "I looked at %s: one of them reads as the Demon" % w._names(pair)})
	var entry: Dictionary = se.info_log.back()
	entry["day"] = night
	entry.erase("phase")  # a Seer reads at night
	var seen: String = {"x": cast.x, "y": cast.y, "door": cast.m, "mhouse": cast.m}[who]
	var blk: String = cast.vb if who == "door" else cast.sb
	var b: Dictionary = {"kind": "saw", "who": seen, "loc": "", "block": blk, "day": night, "phase": C.NIGHT, "how": "street", "detail": "street"}
	wit.beliefs.append(b)
	var before: Dictionary = {}
	for c in WorkshopCanvas.view(g).get("cards", []):
		before[str(c.get("id", ""))] = true
	var facts: Array = []
	if not se.claim_public:
		MindMeeting._go_public(w, se, [], facts, false)
	var held_back: Array = se.info_log.filter(func(e): return not e.shared and e != entry)
	for e in held_back:
		e.shared = true
	MindMeeting._go_public(w, se, [], facts, true)
	for e in held_back:
		e.shared = false
	var rep: Dictionary = MindAnswers.sighting_report(w, wit, b, night)
	wit.told_to["sighting:%s:%d" % [seen, night]] = true
	Social.deliver_public_sighting(w, wit, rep.fact)
	facts.append(rep.fact)
	GameBoard._facts(g, facts)
	var ids: Array = []
	for c in WorkshopCanvas.view(g).get("cards", []):
		var cid: String = str(c.get("id", ""))
		if before.has(cid) or str(c.get("kind", "")) == "claim":
			continue
		if debug:
			print("  new card %s kind %s: %s" % [cid, c.get("kind", ""), str(c.get("text", ""))])
		ids.append(cid)
	if ids.size() != 2:
		print("  setup: %d new cards" % ids.size())
		return []
	return ids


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
	if WorkshopCanvas.status(g, compiled).get("blocked", true):
		return 0
	return WorkshopCanvas.file(g, compiled, 0)


func _arm(g, k: String, cast: Dictionary, pair: Array) -> void:
	var target: String = cast.m
	var probe = Probe.new()
	var listeners: Array = g.w.living_good().filter(func(n): return not (n.id in [cast.se, cast.wit]))
	var before: Dictionary = {}
	var cls: Dictionary = {}
	for n in listeners:
		var row: Dictionary = Judge.judge_rows(g, n.id)
		if not row.has(target):
			continue
		var b0: float = float(row[target].posterior)
		if b0 < BAND[0] or b0 > BAND[1]:
			continue
		before[n.id] = b0
		cls[n.id] = C4._class(probe._listener_state(g, n), pair)
		if debug:
			print("    %s items: %s" % [n.id, _item_leans(g, n.id, pair, [cast.m, cast.x])])
	var plan: Array = [[pair[0]], [pair[1]]] if k.begins_with("B") else [pair]
	var from: int = g.w.dlog.entries.size()
	for ids in plan:
		var num: int = _file(g, ids, target)
		if num <= 0:
			print("  %s: case %s blocked" % [k, str(ids)])
			return
		g.presented_today = false  # mock control (see the header)
		var out: String = g.command("present %d" % num)
		if debug:
			print("  %s present %d -> %s" % [k, num, out.substr(0, 240).replace("\n", " | ")])
	var scoped: Dictionary = {}
	for i in range(from, g.w.dlog.entries.size()):
		var e: Dictionary = g.w.dlog.entries[i]
		if str(e.get("type", "")) != "argument_stance":
			continue
		var who: String = str(e.get("actor", ""))
		var sc: String = str(e.get("data", {}).get("scoped_stance", ""))
		if int(RANK.get(sc, 0)) > int(RANK.get(scoped.get(who, "(none)"), 0)):
			scoped[who] = sc
	if not tally.has(k):
		tally[k] = {"scoped": {}}
	for lid in before:
		var row: Dictionary = Judge.judge_rows(g, lid)
		if not row.has(target):
			continue
		var d: float = float(row[target].posterior) - float(before[lid])
		var c: String = "joined" if cls[lid] == "joined" else ("held" if cls[lid] == "held" else cls[lid])
		if debug:
			print("  %s %-9s %-8s %.3f -> %.3f  scoped %s" % [k, lid, cls[lid], before[lid], float(row[target].posterior), scoped.get(lid, "(none)")])
		var t: Array = tally[k].get(c, [0.0, 0])
		tally[k][c] = [t[0] + d, t[1] + 1]
		var sc2: String = scoped.get(lid, "(none)")
		tally[k].scoped[sc2] = int(tally[k].scoped.get(sc2, 0)) + 1


## Each held item carrying one of the pair's cards: its key and its lean on the people asked for.
static func _item_leans(g, lid: String, pair: Array, people: Array) -> String:
	var cx: Dictionary = g._workshop_evaluations.get(lid + ":good", {}).get("proposal", {}).get("connections", {})
	var out: Array = []
	for it in cx.get("items", []):
		if not it.get("cards", []).any(func(c): return str(c) in pair):
			continue
		out.append("%s %s" % [str(it.get("key", "")), str(people.map(func(p): return snappedf(float(it.get("lean", {}).get(p, 0.0)), 0.001)))])
	return "; ".join(PackedStringArray(out))
