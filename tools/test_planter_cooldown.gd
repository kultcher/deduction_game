## The day's frame planter after playtest 35941 (Michael, Dec 21; Evil.plan_daily_frame):
##   - after evil's frame denies a planted sighting before the town, evil plants none on them the
##     next day (PLANT_DENIAL_COOLDOWN_DAYS), and may again the day after;
##   - the denial is noted when the frame rebuts an evil liar (MindMeeting._rebut_lies);
##   - among sightings at the kill, the evil soul who lives on the murder block tells it, over a
##     chattier Minion with a Night Watch sighting there (PLANTER_KILL_BLOCK_RESIDENT_BONUS); the
##     Demon can be that planter.
## Built as test_frame_planter_fixes builds its towns: real deals, the night's scene and the bluffs
## set for the case.
##   godot --headless --path . --script res://tools/test_planter_cooldown.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const Evil = preload("res://sim/evil.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")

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

func _world(sd: int):
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(sd, 10)
	g.w.day = 2
	return g.w

## A night-1 scene on `block` (the murder block), and the scapegoat fixed (as test_frame_planter_fixes).
func _scene(w, block: String, sg) -> void:
	w.scenes["probe"] = {"day": 1, "block": block}
	w.evil_plan["scapegoat"] = sg.id
	w.evil_plan["one_frame"] = true

func _run() -> void:
	var lean_cases := 0
	var lean_ok := 0
	var demon_resident := 0
	var cool_cases := 0
	var cool_ok := 0
	var rebut_ok := 0
	for sd in range(5200, 5400):
		if lean_cases >= 6 and cool_cases >= 6:
			break
		var w = _world(sd)
		var team: Array = w.evil_team().filter(func(m): return m.alive)
		# a lives on the murder block; b, a chattier Minion bluffing Night Watch, lives elsewhere.
		var pair: Array = []
		for a in team:
			for b in team:
				if a != b and a.home_block != b.home_block and b.id != w.demon_id:
					pair = [a, b]
					if a.id == w.demon_id:
						break
			if not pair.is_empty() and pair[0].id == w.demon_id:
				break
		if pair.is_empty():
			continue
		var a = pair[0]
		var b = pair[1]
		var sgs: Array = w.living_good().filter(func(p): return p.home_block != a.home_block)
		if sgs.is_empty():
			continue
		var sg = sgs[0]
		_scene(w, a.home_block, sg)
		for m in team:
			w.evil_plan["bluffs"][m.id] = "clerk"
			m.alive = m in pair
		w.evil_plan["bluffs"][b.id] = "nightwatch"
		a.traits.discretion = 1.0
		b.traits.discretion = 0.0
		Evil.plan_daily_frame(w)
		if str(w.evil_plan.get("scapegoat", "")) != sg.id or str(w.evil_plan.get("daily_planter", "")) == "":
			continue
		lean_cases += 1
		if str(w.evil_plan["daily_planter"]) == a.id:
			lean_ok += 1
			if a.id == w.demon_id:
				demon_resident += 1
		# The frame denies the plant before the town, rebutting the planter (the rebuttal itself).
		var planter = w.by_id[str(w.evil_plan["daily_planter"])]
		var st := {"rebut": {sg.id: [{"liar": planter.id, "night": 1, "block": a.home_block}]}}
		MindMeeting._rebut_lies(w, st, sg, [], [])
		if int(w.evil_plan.get("plant_denied", {}).get(sg.id, -1)) == w.day:
			rebut_ok += 1
		# The next morning: no plant on them. The morning after: plants again.
		cool_cases += 1
		w.day += 1
		w.scenes["probe"] = {"day": w.day - 1, "block": a.home_block}
		Evil.plan_daily_frame(w)
		var held: bool = str(w.evil_plan.get("daily_planter", "")) == ""
		w.day += 1
		w.scenes["probe"] = {"day": w.day - 1, "block": a.home_block}
		w.evil_plan["fake_sightings"] = {}
		Evil.plan_daily_frame(w)
		var again: bool = str(w.evil_plan.get("daily_planter", "")) != "" or str(w.evil_plan.get("scapegoat", "")) != sg.id
		if held and again:
			cool_ok += 1
	print("lean: %d of %d to the murder-block resident (%d of them the Demon); cooldown %d of %d; rebuttal noted %d" % [lean_ok, lean_cases, demon_resident, cool_ok, cool_cases, rebut_ok])
	_check(lean_cases >= 5 and lean_ok == lean_cases, "among sightings at the kill, the murder block's evil resident tells it over a chattier Minion")
	_check(demon_resident >= 1, "the Demon can be that planter (Michael: Demons can still plant)")
	_check(cool_cases >= 5 and rebut_ok == cool_cases, "a frame's rebuttal of an evil liar is noted for evil")
	_check(cool_cases >= 5 and cool_ok == cool_cases, "denied before the town, the frame gets no plant the next day, and can the day after")
