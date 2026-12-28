## Agency scenario 5 (Michael's version, Dec 15): two night walkers. A Night Watch report puts
## walkers A and B on the murder block on the kill night, and a trace at the scene matches only A.
## Measured for A and B: the report presented without the trace, with it, and with a trace that
## fits neither.
## Inorganic, by design: on a deal with a good, sober Night Watch (and Minions that stay home), at the day-2
## meeting:
##   - the Night Watch's first-night reading is built by hand: they watched the first night's
##     victim's home block and saw A (the Demon, the real killer) and B (a good soul) move through
##     it. It's told in public through the meeting's own path (MindMeeting._go_public); the Night
##     Watch's other unshared readings stay private.
##   - the trace is the scene's own: the first night's killer (A) left a "locations" trace (deals
##     where it's a single trace of that family; B is chosen so it doesn't fit them), and the player
##     searches the scene (GameDayNight._search; the timing is the suite's), so only the player
##     holds it. For the control the scene's trace is edited before the search to name places
##     neither walker frequents. (A trace built by hand was tried first: without the scene's fields
##     the juror couldn't weigh the case and no listener assessed it.)
##   - the match must be one the town can see (Lantern, Dec 19): A's work is among the trace's
##     places, or a haunt of A's that is has its card on the board. Listeners weigh a trace only
##     against the places they know (live_activity_profiles), so a match through a haunt no one
##     knows reads as "unknown" for A and lifts those whose places they do know: on seed 100008
##     (lian matched only through an unknown haunt) the matching trace moved A down and the trace
##     that fits neither moved A up.
## Three arms, each its own copy of the deal (deterministic from the seed), each presenting a case
## against A: "report" (the reading alone), "match" (reading + matching trace) and "no match"
## (reading + the trace that fits neither).
## Measured: the mean change in good listeners' suspicion of A and of B (not the Night Watch).
##   today and under the lift: the matching trace moves A at least as much as the trace that fits
##   neither; it doesn't raise B above the report alone (within 0.005), since it doesn't fit B; and it
##   sets A apart from B at least as much as the trace that fits neither (within 0.005). For A, the comparison with the
##   report alone is reported, not asserted: a trace whose places many people frequent adds little
##   against A.
##   Until Dec 22, B under the matching trace was compared with B under the trace that fits neither.
##   That one can lower B or raise them, depending on who else fits its places, so it's no yardstick
##   for B: seed 100017 turned over when #1209 changed its day-2 meeting (-0.003 against -0.015),
##   with B no higher than under the report alone.
##   Dec 19 (Lantern,
##   with the visible-match rule): today seeds 100005, 100012, 100016, matching trace on A +0.008,
##   +0.052, +0.009 against the trace that fits neither -0.004, -0.063, -0.026; under the lift seeds
##   100004, 100012, 100017, report +0.066, +0.035, +0.048, match +0.103, +0.104, +0.066, no match
##   -0.002, -0.035, +0.005.
extends SceneTree

const S = preload("res://tools/agency_scenarios.gd")
const Connections = preload("res://workshop/connections.gd")
const CaseLift = preload("res://game/case_lift.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const C = preload("res://sim/content.gd")
const GameBoard = preload("res://game/game_board.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const Caches = preload("res://workshop/caches.gd")
const GameDayNight = preload("res://game/game_day_night.gd")
const WorkshopCanvas = preload("res://game/workshop_canvas.gd")

const NPCS = 10
const DAY = 2
const DEALS = 3
const SEARCH = 60
const TOL = 0.005
const ARMS = ["match", "report", "no match"]

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + label)


func _make():
	var sc = ScriptDef.default_script()
	# Minions that stay home: a Maniac kills in the Demon's place and leaves two traces, and A must be the killer, with one.
	sc.forced = ["nightwatch", "scion", "revenant"]
	sc.minions.erase("poisoner")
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
	while used < DEALS and s < Seeds.SEEDS_FROM + SEARCH:
		if _deal(s):
			used += 1
		s += 1
	check(used == DEALS, "found its %d deals (%d, in %d towns)" % [DEALS, used, s - Seeds.SEEDS_FROM])
	print("Agency S5 (two night walkers, lift %s): %d deals, %d checks, %d failures" % [S.lift_on(), used, checks, fails])


func _deal(seed_v: int) -> bool:
	var out: Dictionary = {}
	for arm in ARMS:
		var r = _arm(seed_v, arm)
		if r == null:
			return false
		out[arm] = r
	print("  seed %d: A %s, B %s; change on A: report %+.4f, match %+.4f, no match %+.4f; on B: report %+.4f, match %+.4f, no match %+.4f" % [
		seed_v, out.report.a, out.report.b, out.report.da, out.match.da, out["no match"].da, out.report.db, out.match.db, out["no match"].db])
	check(out.match.da >= out["no match"].da - TOL, "seed %d: the matching trace moves A at least as much as one that fits neither (%+.4f vs %+.4f)" % [seed_v, out.match.da, out["no match"].da])
	# Against the report alone, not the trace that fits neither, which can move B either way (see the header).
	check(out.match.db <= out.report.db + TOL, "seed %d: the matching trace, which doesn't fit B, doesn't raise B above the report alone (%+.4f vs %+.4f)" % [seed_v, out.match.db, out.report.db])
	check(out.match.da - out.match.db >= out["no match"].da - out["no match"].db - TOL, "seed %d: the matching trace sets A apart from B at least as much as one that fits neither (%+.4f vs %+.4f)" % [
		seed_v, out.match.da - out.match.db, out["no match"].da - out["no match"].db])
	return true


## One copy of the deal for one arm: {a, b, da, db}, or null when the deal doesn't fit.
func _arm(seed_v: int, arm: String):
	Caches.clear_all()
	var g = Seeds.play_to_meeting(seed_v, DAY, NPCS, _make())
	if g == null:
		return null
	var cast: Dictionary = _cast(g)
	if cast.is_empty():
		return null
	var w = g.w
	var nw = w.by_id[cast.nw]
	var night: int = DAY - 1
	# The Night Watch's reading (inorganic: see the header).
	w._add_info(nw, {"data": {"block": cast.vb, "seen": [cast.a, cast.b]}, "true": true,
		"text": "I watched %s: %s moved through it" % [C.block_name(cast.vb), w._names([cast.a, cast.b])]})
	var entry: Dictionary = nw.info_log.back()
	entry["day"] = night
	entry.erase("phase")
	var before: Dictionary = S.board_ids(g)
	var facts: Array = []
	if not nw.claim_public:
		MindMeeting._go_public(w, nw, [], facts, false)
	var held_back: Array = nw.info_log.filter(func(e): return not e.shared and e != entry)
	for e in held_back:
		e.shared = true
	MindMeeting._go_public(w, nw, [], facts, true)
	for e in held_back:
		e.shared = false
	GameBoard._facts(g, facts)
	var report: Array = S.new_cards(g, before)
	if report.size() != 1:
		return null
	var ids: Array = report.duplicate()
	if arm != "report":
		var sc: Dictionary = g.w.scenes[cast.scene]
		if arm == "no match":
			# The control (inorganic: see the header): the scene's trace names places neither
			# walker frequents.
			var tr: Dictionary = sc.traces[0]
			tr["locs"] = cast.neither_locs.duplicate()
			tr["trace_key"] = "locations:" + ":".join(PackedStringArray(cast.neither_locs))
			tr["card_text"] = "At %s's scene: %s (%s)." % [w.by_id[cast.v].name, str(tr.get("item_label", "a token")), C.loc_list_or(cast.neither_locs)]
		var tb: Dictionary = S.board_ids(g)
		# The player searches the scene (the game's own search; the timing is the suite's).
		var was: String = g.loc
		g.loc = cast.scene
		GameDayNight._search(g)
		g.loc = was
		var tr_ids: Array = S.new_cards(g, tb)
		if tr_ids.size() != 1:
			return null
		ids.append(tr_ids[0])
	var lids: Array = S.listeners(g, [cast.nw, cast.a, cast.b])
	if lids.is_empty():
		return null
	var before_b: Dictionary = S.snapshot(g, cast.b, lids)
	var filed: Dictionary = S.file_case(g, ids, cast.a)
	if int(filed.num) <= 0:
		return null
	var r: Dictionary = S.present(g, filed.num, cast.a, lids)
	if OS.get_environment("SCENARIO_DEBUG") != "":
		print("    %s: case %s badge %s; %s" % [arm, str(ids.map(func(x): return str(S._card(g, x).get("text", "")).left(70))), S.badge(g, filed.compiled),
			str(lids.map(func(l): return "%s %s/%s/%s" % [l, r[l].assessed, r[l].stance, r[l].reject_reason]))])
	var after_b: Dictionary = S.snapshot(g, cast.b, lids)
	return {"a": cast.a, "b": cast.b, "da": S.mean(lids.map(func(l): return float(r[l].shift))),
		"db": S.mean(lids.map(func(l): return float(after_b[l].susp) - float(before_b[l].susp)))}


func _cast(g) -> Dictionary:
	var w = g.w
	var nw = w.living_with_role("nightwatch")
	if nw == null or nw.is_evil() or nw.gift_broken():
		return {}
	var a = w.by_id.get(w.demon_id)
	if a == null or not a.alive:
		return {}
	var victims: Array = w.npcs.filter(func(p): return not p.alive and p.death_cause == "demon" and int(p.death_day) == DAY - 1)
	if victims.is_empty():
		return {}
	var v = victims[0]
	# The victim's scene, with a single "locations" trace the killer (A) left.
	var scene: String = ""
	for l in w.scenes:
		var sc: Dictionary = w.scenes[l]
		if str(sc.get("victim", "")) == v.id and not sc.get("searched", false) and sc.get("traces", []).size() == 1:
			scene = l
	if scene == "":
		return {}
	var tr: Dictionary = w.scenes[scene].traces[0]
	if str(tr.get("trace_family", "")) != "locations" or str(tr.get("actor", "")) != a.id or not w.actor_fits_trace_truth(a, tr):
		return {}
	if not _match_seen(g, a, tr.get("locs", [])):
		return {}
	var a_locs: Array = [a.work] + a.haunts
	for b in w.living_good():
		if b == nw or w.registers_evil(b) or w.actor_fits_trace_truth(b, tr):
			continue
		var b_locs: Array = [b.work] + b.haunts
		var neither: Array = C.LOCATIONS.keys().filter(func(l): return not (l in a_locs) and not (l in b_locs))
		if neither.size() >= tr.get("locs", []).size():
			return {"nw": nw.id, "a": a.id, "b": b.id, "v": v.id, "vb": v.home_block, "scene": scene,
				"neither_locs": neither.slice(0, tr.get("locs", []).size())}
	return {}


## Whether the town can see that `a` fits a trace naming `locs` (see the header): a's work is
## among them (the town's work card), or a haunt of a's that is has its card on the board.
func _match_seen(g, a, locs: Array) -> bool:
	if a.work in locs:
		return true
	for c in WorkshopCanvas.view(g).get("cards", []):
		if str(c.get("kind", "")) != "context" or str(c.get("context_kind", "")) != "haunt" or str(c.get("subject", "")) != a.id:
			continue
		var d: Dictionary = c.get("data", {})
		for l in d.get("locs", [d.get("loc", "")]):
			if l in locs:
				return true
	return false
