## C4b (agency review step 2, Michael, Dec 14; never merges): C4 on one strong connection, the
## Merrin/Hollis overlap of playtest 73881 (Lantern's C1a shape). At the day-2 meeting a sober good
## Dowser holds two honest readings, one evil among {M, H} and one among {M, X, Y, Z}, where M is
## really evil ("M explains both"), and goes public with them through the meeting's own path
## (MindMeeting._go_public, then GameBoard._facts onto the player's board).
## Mock control: both readings are taken at the meeting with the people placed at one site
## (generate_reading, as the Dowser's day gift does), because a passive game rarely seats them so.
## Arms, through the real Workshop path (WorkshopCanvas.file, then "present <n>"):
##   B  each reading as its own case against M (two presentations; the one-per-meeting flag is
##      reset between them, the experiment's control, never the game's)
##   C  one case linking the two against M
##   F  the two linked, argued against U, a good soul in neither group
## For each good listener (not the Dowser, M or U): the judge's chance for the argued person before
## and after, the listener's class before (C4's: unheld, held, joined, partial), and its stance.
## --mode seer (default): the Seer's "Yes" on {M, X} and the Dowser's 1 among {M, H}, two tellers.
## --mode dowser2: the Dowser's two overlapping readings; one teller's readings are one item in the
## belief model, so every listener already holds them joined.
##   godot --headless --path . --script res://tools/experiments/c4b_strong_connection.gd [-- --seeds 8] [--mode seer|dowser2] [--debug]
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const C = preload("res://sim/content.gd")
const WorkshopCanvas = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")
const GameBoard = preload("res://game/game_board.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const Judge = preload("res://tools/probes/agency_judge.gd")
const Probe = preload("res://tools/probes/agency_presentation.gd")
const Caches = preload("res://workshop/caches.gd")
const C4 = preload("res://tools/experiments/c4_demonstrated_connection.gd")

const ARMS = ["B", "C", "F"]
const NPCS = 10
var DAY: int = 1
const BAND = [0.2, 0.7]  # listeners starting here on the argued person (Lantern, Dec 15)

# arm -> class -> [sum of deltas, count];  arm -> "held:<stance>" -> same
var tally: Dictionary = {}
var debug: bool = false
var mode: String = "seer"


func _make():
	var sc = ScriptDef.default_script()
	sc.forced = ["dowser", "seer"]
	sc.minions.erase("poisoner")
	sc.secrets = ["unrequited"]  # no Delusional or Marked: the counts are the only doubt
	return sc


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var n_seeds: int = int(args[args.find("--seeds") + 1]) if "--seeds" in args else 8
	debug = "--debug" in args
	if "--day" in args:
		DAY = int(args[args.find("--day") + 1])
	if "--mode" in args:
		mode = args[args.find("--mode") + 1]
	var used: int = 0
	var s: int = Seeds.SEEDS_FROM
	while used < n_seeds and s < Seeds.SEEDS_FROM + n_seeds * 10:
		if _seed(s):
			used += 1
		s += 1
	print("\nC4b over %d deals (10 NPCs, day-%d meeting, mode %s, listeners starting 0.2-0.7 on M). Mean change in the listener's chance for the argued person:" % [used, DAY, mode])
	var classes := ["unheld", "held", "joined", "partial"]
	print("%-4s %-22s %-22s %-22s %-22s" % (["arm"] + classes))
	for arm in ARMS:
		var cells: Array = []
		for cls in classes:
			cells.append(_cell(arm, cls))
		print("%-4s %-22s %-22s %-22s %-22s" % ([arm] + cells))
	print("\nHeld or joined, by the listener's voiced stance (how far its belief moved; the best in the arm):")
	var stances := ["reject", "partial", "accept", "(none)"]
	print("%-4s %-22s %-22s %-22s %-22s" % (["arm"] + stances))
	for arm in ARMS:
		var cells: Array = []
		for st in stances:
			cells.append(_cell(arm, "stance:" + st))
		print("%-4s %-22s %-22s %-22s %-22s" % ([arm] + cells))
	print("\nHeld or joined, by the assessment's own verdict (scoped_stance):")
	print("%-4s %-22s %-22s %-22s %-22s" % (["arm"] + stances))
	for arm in ARMS:
		var cells: Array = []
		for st in stances:
			cells.append(_cell(arm, "scoped:" + st))
		print("%-4s %-22s %-22s %-22s %-22s" % ([arm] + cells))
	quit(0)


func _cell(arm: String, key: String) -> String:
	var t: Array = tally.get(arm, {}).get(key, [0.0, 0])
	return "%+.3f (n=%d)" % [t[0] / float(t[1]), int(t[1])] if int(t[1]) > 0 else "-"


func _seed(s: int) -> bool:
	Caches.clear_all()
	var g = Seeds.play_to_meeting(s, DAY, NPCS, _make())
	if g == null:
		if debug:
			print("seed %d: no day-2 meeting" % s)
		return false
	var cast: Dictionary = _cast(g.w)
	if cast.is_empty():
		return false
	var pair: Array = _setup(g, cast)
	if pair.is_empty():
		return false
	print("seed %d: M=%s H=%s X/Y/Z=%s U=%s Dowser=%s" % [s, cast.m, cast.h, str(cast.xyz), cast.u, cast.dw])
	for arm in ARMS:
		Caches.clear_all()
		var ga = Seeds.play_to_meeting(s, DAY, NPCS, _make())
		var ca: Dictionary = _cast(ga.w) if ga != null else {}
		if ca.is_empty():
			return false
		var pa: Array = _setup(ga, ca)
		if pa.is_empty():
			return false
		_arm(ga, arm, ca, pa)
	return true


## A sober good Dowser and Seer, the living Demon M, and good souls who register good (and aren't
## the Seer's red herring): H, X, X2, X3 and U.
func _cast(w) -> Dictionary:
	var dw = w.living_with_role("dowser")
	var se = w.living_with_role("seer")
	for r in [dw, se]:
		if r == null or r.is_evil() or r.gift_broken():
			if debug:
				print("  cast: %s" % ("a reader dead" if r == null else "%s evil %s, broken %s" % [r.id, r.is_evil(), r.gift_broken()]))
			return {}
	var m = w.by_id.get(w.demon_id)
	if m == null or not m.alive:
		return {}
	var good: Array = w.living_good().filter(func(p): return p != dw and p != se and not w.registers_evil(p) and p.secret_mod != "marked" and p.id != se.red_herring)
	if good.size() < 5:
		return {}
	return {"dw": dw.id, "se": se.id, "m": m.id, "h": good[0].id, "xyz": [good[1].id, good[2].id, good[3].id], "u": good[4].id}


## The readings taken and told in public; returns their cards' ids on the player's board.
## Mode "dowser2": the Dowser's {M, H} (day 1) and {M, X, Y, Z} (day 2), C1a's overlap; one teller,
## so every listener already holds the two joined. Mode "seer": the Seer's "Yes" on {M, X} (day 1)
## and the Dowser's 1 among {M, H} (day 2): two tellers, so the link is the player's to make.
func _setup(g, cast: Dictionary) -> Array:
	var w = g.w
	var dw = w.by_id[cast.dw]
	var se = w.by_id[cast.se]
	var groups: Array = [[cast.m, cast.h], [cast.m] + cast.xyz] if mode == "dowser2" else [[cast.m, cast.h]]
	var saved: Dictionary = {}
	for p in w.npcs:
		saved[p.id] = p.loc
	var phase = w.phase
	var role = C.role_def("dowser")
	# A site in a block the Dowser hasn't read today, so the staged reading is its own card (a
	# second reading on one block and day is taken as the same report).
	var used: Array = dw.info_log.map(func(e): return str(e.get("data", {}).get("block", "")))
	var site: String = ""
	for l in C.LOCATIONS:
		var b: String = w.loc_block(l)
		if b != "" and not (b in used) and b != w.loc_block("smithy") and not str(l).begins_with("home"):
			site = l
			break
	if site == "":
		return []
	for gi in range(groups.size()):
		var grp: Array = groups[gi]
		w.phase = C.AFTERNOON
		for p in w.npcs:
			p.loc = site if p == dw or p.id in grp else "smithy"
		var e: Dictionary = role.generate_reading(w, dw, {"day_phase": true}, null)
		var got: Array = e.get("data", {}).get("group", []).duplicate()
		got.sort()
		var want: Array = grp.duplicate()
		want.sort()
		if e.is_empty() or int(e.data.count) != 1 or got != want:
			print("  setup: reading %s for %s" % [str(e.get("data", {})), str(want)])
			for p in w.npcs:
				p.loc = saved[p.id]
			w.phase = phase
			return []
		w._add_info(dw, e)
		if mode == "dowser2" and gi == 0:
			# Mock control: the first reading is dated the day before, as in C1a.
			dw.info_log.back()["day"] = DAY - 1
	for p in w.npcs:
		p.loc = saved[p.id]
	w.phase = phase
	if mode == "seer":
		# Mock control: the Seer's honest reading on a chosen pair, built as generate_reading builds
		# a sober one (pick_targets would choose its own pair), dated the day before.
		var pair: Array = [cast.m, cast.xyz[0]]
		w._add_info(se, {"data": {"pair": pair, "yes": true}, "true": true,
			"text": "I looked at %s: one of them reads as the Demon" % w._names(pair)})
		se.info_log.back()["day"] = DAY - 1
		se.info_log.back().erase("phase")  # a Seer reads at night (the first night here)
	var before: Dictionary = {}
	for c in WorkshopCanvas.view(g).get("cards", []):
		before[str(c.get("id", ""))] = true
	var facts: Array = []
	for r in ([se, dw] if mode == "seer" else [dw]):
		var k: int = facts.size()
		if not r.claim_public:
			MindMeeting._go_public(w, r, [], facts, false)  # the claim first, then the readings
		# The reader's other unshared readings stay private (Lantern, Dec 15): only the staged
		# ones go public, so the town doesn't already hold what the player argues from.
		var staged: Array = r.info_log.slice(r.info_log.size() - 1) if r == se else r.info_log.slice(r.info_log.size() - groups.size())
		var held_back: Array = r.info_log.filter(func(e): return not e.shared and not (e in staged))
		for e in held_back:
			e.shared = true
		MindMeeting._go_public(w, r, [], facts, true)
		for e in held_back:
			e.shared = false
		if debug:
			print("  %s public: %s" % [r.id, str(facts.slice(k).map(func(f): return [f.get("kind", ""), f.get("silent", false), f.get("text", "")]))])
	GameBoard._facts(g, facts)
	var ids: Array = []
	for c in WorkshopCanvas.view(g).get("cards", []):
		var cid: String = str(c.get("id", ""))
		if before.has(cid) or str(c.get("kind", "")) == "claim":
			continue
		if debug:
			print("  new card %s kind %s: %s" % [cid, c.get("kind", ""), str(c.get("text", c.get("label", "")))])
		var t: String = str(c.get("text", ""))
		var mx: bool = w.by_id[cast.m].name in t and w.by_id[cast.xyz[0]].name in t and "reads as the Demon" in t
		if mode == "seer" and not (("Seer" in t and mx) or "Dowser" in t):
			continue
		ids.append(cid)
	if ids.size() != 2:
		print("  setup: %d new reading cards" % ids.size())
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


const RANK = {"(none)": 0, "reject": 1, "partial": 2, "accept": 3}


func _arm(g, arm: String, cast: Dictionary, pair: Array) -> void:
	var target: String = cast.u if arm == "F" else cast.m
	var probe = Probe.new()
	var listeners: Array = g.w.living_good().filter(func(n): return not (n.id in [cast.dw, cast.se, cast.u]))
	var before: Dictionary = {}
	var cls: Dictionary = {}
	for n in listeners:
		var row: Dictionary = Judge.judge_rows(g, n.id)
		if not row.has(target):
			continue
		var bm: float = float(row.get(cast.m, {"posterior": -1.0}).posterior)
		if bm < BAND[0] or bm > BAND[1]:
			continue  # the same listeners in every arm: those with room to move on M
		before[n.id] = float(row[target].posterior)
		var snap: Dictionary = probe._listener_state(g, n)
		cls[n.id] = C4._class(snap, pair)
		if debug:
			print("    %s items %s core %s held %s" % [n.id, str(pair.map(func(id): return snap.card_item.get(str(id), ""))), str(pair.map(func(id): return snap.core_keys.has(str(snap.card_item.get(str(id), ""))))), str(pair.map(func(id): return snap.held.has(str(id))))])
	var plan: Array = [[pair[0]], [pair[1]]] if arm == "B" else [pair]
	var from: int = g.w.dlog.entries.size()
	for ids in plan:
		var num: int = _file(g, ids, target)
		if num <= 0:
			print("  %s: case %s blocked" % [arm, str(ids)])
			return
		g.presented_today = false  # mock control (see the header)
		var out: String = g.command("present %d" % num)
		if debug:
			print("  present %d -> %s" % [num, out.substr(0, 300).replace("\n", " | ")])
	var heard: Dictionary = {}
	var scoped: Dictionary = {}  # the assessment's own verdict (stance is the belief's movement)
	for i in range(from, g.w.dlog.entries.size()):
		var e: Dictionary = g.w.dlog.entries[i]
		if str(e.get("type", "")) != "argument_stance":
			continue
		var who: String = str(e.get("actor", ""))
		var st: String = str(e.get("data", {}).get("stance", ""))
		if int(RANK.get(st, 0)) > int(RANK.get(heard.get(who, "(none)"), 0)):
			heard[who] = st
		var sc: String = str(e.get("data", {}).get("scoped_stance", ""))
		if int(RANK.get(sc, 0)) > int(RANK.get(scoped.get(who, "(none)"), 0)):
			scoped[who] = sc
	for lid in before:
		var row: Dictionary = Judge.judge_rows(g, lid)
		if not row.has(target):
			continue
		var d: float = float(row[target].posterior) - float(before[lid])
		var st: String = heard.get(lid, "(none)")
		if debug:
			print("  %s %-9s %-8s %.3f -> %.3f  stance %s" % [arm, lid, cls[lid], before[lid], float(row[target].posterior), st])
		_add(arm, cls[lid], d)
		if cls[lid] in ["held", "joined"]:
			_add(arm, "stance:" + st, d)
			_add(arm, "scoped:" + scoped.get(lid, "(none)"), d)


func _add(arm: String, key: String, d: float) -> void:
	if not tally.has(arm):
		tally[arm] = {}
	var t: Array = tally[arm].get(key, [0.0, 0])
	tally[arm][key] = [t[0] + d, t[1] + 1]
