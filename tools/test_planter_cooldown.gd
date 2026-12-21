## The day's frame planter after playtest 35941 (Michael, Dec 21; Evil.plan_daily_frame):
##   - after evil's frame denies a planted sighting before the town, evil plants none on them the
##     next day (PLANT_DENIAL_COOLDOWN_DAYS), and may again the day after;
##   - the denial is noted when the frame rebuts an evil liar (MindMeeting._rebut_lies);
##   - among sightings at the kill, the evil soul who lives on the murder block tells it, over a
##     chattier Minion with a Night Watch sighting there (PLANTER_KILL_BLOCK_RESIDENT_BONUS); the
##     Demon can be that planter.
##   - the on-demand made-up sighting (Evil.fake_night_sighting, behind whispers and answers) holds
##     back on them too (Codex on #1226).
## Built as test_frame_planter_fixes builds its towns: real deals found by setup alone (FixtureSeeds,
## Codex on #1226), the night's scene and the bluffs set for the case.
##   godot --headless --path . --script res://tools/test_planter_cooldown.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const Evil = preload("res://sim/evil.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _init() -> void:
	_run()
	print("Planter cooldown: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## A fresh 10-soul deal with two evil souls on different blocks (the second not the Demon, the
## first the Demon where the deal allows) and a good soul living elsewhere: setup only.
func _pick(g) -> Dictionary:
	var w = g.w
	var team: Array = w.evil_team().filter(func(m): return m.alive)
	var pair: Array = []
	for a in team:
		for b in team:
			if a != b and a.home_block != b.home_block and b.id != w.demon_id:
				if pair.is_empty() or (a.id == w.demon_id and pair[0].id != w.demon_id):
					pair = [a, b]
	if pair.is_empty():
		return {}
	var sgs: Array = w.living_good().filter(func(p): return p.home_block != pair[0].home_block)
	if sgs.is_empty():
		return {}
	return {"a": pair[0].id, "b": pair[1].id, "sg": sgs[0].id}

## A night scene on `block` (the murder block), and the scapegoat fixed (as test_frame_planter_fixes).
func _scene(w, block: String, sg, day: int) -> void:
	w.scenes["probe"] = {"day": day, "block": block}
	w.evil_plan["scapegoat"] = sg.id
	w.evil_plan["one_frame"] = true

func _run() -> void:
	var cases := 0
	var lean_ok := 0
	var demon_resident := 0
	var rebut_ok := 0
	var cool_ok := 0
	var ctrl_hits := 0
	var cool_hits := 0
	var from: int = FixtureSeeds.SEEDS_FROM
	while cases < 6:
		var found: Dictionary = FixtureSeeds.search_deal(_pick, 10, from, 40)
		if found.is_empty():
			break
		from = int(found["seed"]) + 1
		cases += 1
		var w = found["g"].w
		w.day = 2
		var a = w.by_id[found["a"]]
		var b = w.by_id[found["b"]]
		var sg = w.by_id[found["sg"]]
		var team: Array = w.evil_team().filter(func(m): return m.alive)
		# a lives on the murder block; b, a chattier Minion bluffing Night Watch, lives elsewhere.
		_scene(w, a.home_block, sg, 1)
		for m in team:
			w.evil_plan["bluffs"][m.id] = "clerk"
			m.alive = m == a or m == b
		w.evil_plan["bluffs"][b.id] = "nightwatch"
		a.traits.discretion = 1.0
		b.traits.discretion = 0.0
		Evil.plan_daily_frame(w)
		var planter_id: String = str(w.evil_plan.get("daily_planter", ""))
		if planter_id == a.id:
			lean_ok += 1
			if a.id == w.demon_id:
				demon_resident += 1
		else:
			print("  seed %d: planter '%s', not the resident %s" % [found["seed"], planter_id, a.id])
		# The frame denies the plant before the town, rebutting the planter (the rebuttal itself).
		var liar: String = planter_id if planter_id != "" else a.id
		var st := {"rebut": {sg.id: [{"liar": liar, "night": 1, "block": a.home_block}]}}
		MindMeeting._rebut_lies(w, st, sg, [], [])
		if int(w.evil_plan.get("plant_denied", {}).get(sg.id, -1)) == w.day:
			rebut_ok += 1
		# The next morning: no plant on them.
		w.day += 1
		_scene(w, a.home_block, sg, w.day - 1)
		Evil.plan_daily_frame(w)
		var held: bool = str(w.evil_plan.get("daily_planter", "")) == ""
		# Nor an on-demand one: the same draws with and without the denial (A/B on one world). The
		# invention's draw (FAKE_SIGHTING_INVENT_PROB, a plain world draw, not a scoped one) is set
		# by choosing the stream: the first of a few stream seeds under which, with no denial, it
		# invents a sighting of the frame; then the same stream with the denial (Codex on #1226).
		var plan: Dictionary = w.evil_plan
		var cache: Dictionary = plan["fake_sightings"].duplicate(true)
		var denied: int = int(plan["plant_denied"][sg.id])
		plan["plant_denied"].erase(sg.id)
		var stream: int = -1
		for k in range(32):
			plan["fake_sightings"] = cache.duplicate(true)
			w.rng.seed = 7000 + k
			var ctrl = Evil.fake_night_sighting(w, a, w.day - 1)
			if ctrl != null and str(ctrl.get("who", "")) == sg.id:
				stream = 7000 + k
				break
		if stream >= 0:
			ctrl_hits += 1
			plan["fake_sightings"] = cache.duplicate(true)
			w.rng.seed = stream
			plan["plant_denied"][sg.id] = denied
			var cool = Evil.fake_night_sighting(w, a, w.day - 1)
			if cool != null and str(cool.get("who", "")) == sg.id:
				cool_hits += 1
		plan["fake_sightings"] = cache
		plan["plant_denied"][sg.id] = denied
		# The morning after: plants again.
		w.day += 1
		_scene(w, a.home_block, sg, w.day - 1)
		w.evil_plan["fake_sightings"] = {}
		Evil.plan_daily_frame(w)
		var again: bool = str(w.evil_plan.get("daily_planter", "")) != ""
		if held and again:
			cool_ok += 1
	print("%d deals: lean %d to the murder-block resident (%d the Demon); rebuttal noted %d; cooldown %d; on-demand sighting of the frame %d without the denial, %d with it (same draws)" % [cases, lean_ok, demon_resident, rebut_ok, cool_ok, ctrl_hits, cool_hits])
	_check(cases == 6, "six deals with the cast (setup only)")
	_check(lean_ok == cases, "among sightings at the kill, the murder block's evil resident tells it over a chattier Minion")
	_check(demon_resident >= 1, "the Demon can be that planter (Michael: Demons can still plant)")
	_check(rebut_ok == cases, "a frame's rebuttal of an evil liar is noted for evil")
	_check(cool_ok == cases, "denied before the town, the frame gets no plant the next day, and can the day after")
	_check(ctrl_hits == cases, "(control) with the invention's draw set, and no denial, evil makes up a sighting of the frame on demand (%d of %d)" % [ctrl_hits, cases])
	_check(cool_hits == 0, "with the denial, on the same draws, it makes up none (%d of %d)" % [cool_hits, ctrl_hits])
