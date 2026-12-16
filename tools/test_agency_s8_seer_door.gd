## Agency scenario 8 (Michael, Dec 15): a case that isn't additive. At the day-2 meeting, the
## Seer's "Yes" on {M, X} for the first night (M the Demon) and a good witness's sighting of M out
## on the street by the first night's victim's home. Apart, the reading moves M and X alike and the
## sighting barely bears on M; linked, they say "M, not X". Control: the same sighting of M on an
## unrelated block. Ported from the C4c experiment (mock/demonstrated-connection,
## tools/experiments/c4c_reading_sighting.gd; Lantern, Dec 15: the door form).
## Inorganic, by design (Michael, Dec 15): the Seer's honest entry is built by hand on a chosen
## pair (pick_targets would choose its own pair), and the witness's sighting is added to its
## memory; the Seer's other unshared readings stay private. Both are told in public through the
## meeting's own paths (MindMeeting._go_public; Social.deliver_public_sighting with
## GameBoard._facts, as a testimony turn does), so every listener already holds both cards and
## only the argument can move them. Each arm is its own copy of the deal (deterministic from the
## seed): "B" files the two cards as separate cases and presents both (the one-per-meeting flag
## reset between them, the suite's control, never the game's), "C" files one linked case.
## Measured: the mean change in good listeners' suspicion of M (not the Seer or the witness).
##   today and under the lift: linked-door moves M at least as much as linked-elsewhere and as
##   separate-door (direction only, within 0.002 a deal)
extends SceneTree

const S = preload("res://tools/agency_scenarios.gd")
const Connections = preload("res://workshop/connections.gd")
const CaseLift = preload("res://game/case_lift.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const C = preload("res://sim/content.gd")
const WorkshopCanvas = preload("res://game/workshop_canvas.gd")
const GameBoard = preload("res://game/game_board.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const MindAnswers = preload("res://sim/mind_answers.gd")
const Social = preload("res://sim/social.gd")
const Caches = preload("res://workshop/caches.gd")

const NPCS = 10
const DAY = 2
const DEALS = 3
const TOL = 0.002
const ARMS = [["C", "door"], ["C", "elsewhere"], ["B", "door"]]

var checks: int = 0
var fails: int = 0
var debug: bool = OS.get_environment("SCENARIO_DEBUG") != ""


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + label)


## A deal with an honest Seer and the Poisoner left out, so the Seer's reading is sound.
func _make():
	var sc = ScriptDef.default_script()
	sc.forced = ["seer"]
	sc.minions.erase("poisoner")
	sc.secrets = ["unrequited"]
	return sc


func _init() -> void:
	# Both rules in one run (Lantern, Dec 16): today's judge with the acting layer off, then the
	# acting layer on (Connections.acting_layer, restored after).
	for layer in [false, true]:
		Connections.acting_layer = layer
		Caches.clear_all()
		CaseLift.clear_cache()
		_run()
	Connections.acting_layer = true
	quit(1 if fails else 0)


func _run() -> void:
	var used: int = 0
	var s: int = Seeds.SEEDS_FROM
	while used < DEALS and s < Seeds.SEEDS_FROM + 60:
		if _deal(s):
			used += 1
		s += 1
	check(used > 0, "found at least one deal")
	print("Agency S8 (Seer + door sighting, lift %s): %d deals, %d checks, %d failures" % [S.lift_on(), used, checks, fails])


func _deal(seed_v: int) -> bool:
	var moved: Dictionary = {}
	for a in ARMS:
		var k: String = a[0] + "/" + a[1]
		var m = _arm(seed_v, a[0], a[1])
		if m == null:
			return false
		moved[k] = m
	print("  seed %d: mean change on M  linked-door %+.4f  linked-elsewhere %+.4f  separate-door %+.4f" % [seed_v,
		moved["C/door"], moved["C/elsewhere"], moved["B/door"]])
	check(moved["C/door"] >= moved["C/elsewhere"] - TOL, "seed %d: linked-door moves M at least as much as linked-elsewhere (%+.4f vs %+.4f)" % [seed_v, moved["C/door"], moved["C/elsewhere"]])
	check(moved["C/door"] >= moved["B/door"] - TOL, "seed %d: linked-door moves M at least as much as the cards apart (%+.4f vs %+.4f)" % [seed_v, moved["C/door"], moved["B/door"]])
	return true


## One copy of the deal for one arm: the mean change on M, or null when the deal doesn't fit.
func _arm(seed_v: int, form: String, where: String):
	Caches.clear_all()
	var g = Seeds.play_to_meeting(seed_v, DAY, NPCS, _make())
	if g == null:
		return null
	var cast: Dictionary = _cast(g.w)
	if cast.is_empty():
		return null
	var pair: Array = _setup(g, cast, where)
	if pair.is_empty():
		return null
	var lids: Array = S.listeners(g, [cast.se, cast.wit, cast.m])
	if lids.is_empty():
		return null
	var before: Dictionary = S.snapshot(g, cast.m, lids)
	var plan: Array = [[pair[0]], [pair[1]]] if form == "B" else [pair]
	for ids in plan:
		var filed: Dictionary = S.file_case(g, ids, cast.m)
		if int(filed.num) <= 0:
			return null
		S.present(g, filed.num, cast.m, lids)
		if debug:
			print("    %d %s/%s case %s badge %s" % [seed_v, form, where, str(ids), S.badge(g, filed.compiled)])
	var after: Dictionary = S.snapshot(g, cast.m, lids)
	var d: Array = []
	for lid in lids:
		d.append(float(after[lid].susp) - float(before[lid].susp))
	if debug:
		print("    %s %s/%s: %s" % [seed_v, form, where, str(lids.map(func(l): return "%s %+.3f" % [l, float(after[l].susp) - float(before[l].susp)]))])
	return S.mean(d)


func _cast(w) -> Dictionary:
	var se = w.living_with_role("seer")
	if se == null or se.is_evil() or se.gift_broken():
		return {}
	var m = w.by_id.get(w.demon_id)
	if m == null or not m.alive:
		return {}
	var victims: Array = w.npcs.filter(func(p): return not p.alive and p.death_cause == "demon" and int(p.death_day) == DAY - 1)
	if victims.is_empty():
		return {}
	var v = victims[0]
	var good: Array = w.living_good().filter(func(p): return p != se and not w.registers_evil(p) and p.secret_mod != "marked" \
		and p.id != se.red_herring and p.home_block != v.home_block)
	if good.size() < 2:
		return {}
	var x = good[0]
	var wit = good[1]
	# The control's block: away from the victim's, X's, M's and the witness's homes.
	var sb: String = ""
	for b in C.BLOCKS:
		if not (b in [v.home_block, x.home_block, m.home_block, wit.home_block]):
			sb = b
			break
	if sb == "":
		return {}
	return {"se": se.id, "m": m.id, "x": x.id, "wit": wit.id, "vb": v.home_block, "sb": sb}


## The Seer's reading and the witness's sighting, told in public; returns their two card ids.
func _setup(g, cast: Dictionary, where: String) -> Array:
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
	var blk: String = cast.vb if where == "door" else cast.sb
	var b: Dictionary = {"kind": "saw", "who": cast.m, "loc": "", "block": blk, "day": night, "phase": C.NIGHT, "how": "street", "detail": "street"}
	wit.beliefs.append(b)
	var before: Dictionary = S.board_ids(g)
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
	wit.told_to["sighting:%s:%d" % [cast.m, night]] = true
	Social.deliver_public_sighting(w, wit, rep.fact)
	facts.append(rep.fact)
	GameBoard._facts(g, facts)
	var ids: Array = []
	for cid in S.new_cards(g, before):
		if str(S._card(g, cid).get("kind", "")) != "claim":
			ids.append(cid)
	return ids if ids.size() == 2 else []
