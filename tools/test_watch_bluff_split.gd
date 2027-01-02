## Evil's Night Watch bluff splits its watch between two blocks (Michael, Dec 22; Evil.watches_the_kill):
##   - on a night with a kill, about half the time it says it watched the murder block and saw the Demon
##     frame there; else the frame's home block;
##   - with no kill, or a Demon frame no sighting could hold on (proven innocent, or having denied the last
##     plant), always the home block; a block the player asked for comes first;
##   - the day's planter doesn't rewrite a home-block night to the murder block, so what the town hears
##     stays split; nor one the player asked for, or made while a denial held, or that covers the Demon. It still may in a scripted case.
## The deal is found by setup alone; the bluff is set by hand, on a deal where nobody holds or claims it.
##   godot --headless --path . --script res://tools/test_watch_bluff_split.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Evil = preload("res://sim/evil.gd")
const EvilFrames = preload("res://sim/evil_frames.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")

const FOUND = 100003

var checks := 0
var fails := 0
var roll := 0.0
var cover := 1.0   # whether it covers its Demon at the murder: not unless a check asks


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)


func _init() -> void:
	_run()
	print("Watch bluff split: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## Day 2: a kill last night, a Demon frame living elsewhere that nothing clears, and an unclaimed Minion whose own frame lives elsewhere too (or a
## report on the frame's home block would be one on the murder block).
func _pick(g) -> Dictionary:
	var w = g.w
	var nd: int = w.day - 1
	var kill: String = Evil.strike_block(w, nd)
	if kill == "" or w.npcs.any(func(n): return "nightwatch" in [n.role, n.claimed_role]):
		return {}
	for m in w.evil_team():
		var df: String = EvilFrames.plant_target(w, false, m.id)
		if m.alive and m.id != w.demon_id and m.claimed_role == "" and df != "" and df != m.id and w.by_id[df].home_block != kill \
				and not Evil.proven_innocent(w, df) and not Evil.plant_cooling(w, df):
			var had = w.evil_plan["bluffs"].get(m.id)
			w.evil_plan["bluffs"][m.id] = "nightwatch"   # as it's set below, for whom it would name
			var frame: String = EvilFrames.bluff_target(w, "nightwatch", false, m.id)
			w.evil_plan["bluffs"][m.id] = had
			if frame == "" or w.by_id[frame].home_block == kill:
				continue
			return {"m": m.id, "df": df, "kill": kill}
	return {}


func _run() -> void:
	# Rare, so the town found last is tried first (Dec 29); play may change it, and then the search goes on from the start.
	var found: Dictionary = Seeds.search(2, _pick, 7, FOUND, 1)
	if found.is_empty():
		found = Seeds.search(2, _pick, 7, Seeds.SEEDS_FROM, 160)
		print("  found at ", found.get("seed", -1), ": set FOUND to it")
	check(not found.is_empty(), "a deal for it (setup only)")
	if found.is_empty():
		return
	var w = found.g.w
	var m = w.by_id[found.m]
	var plan: Dictionary = w.evil_plan
	var nd: int = w.day - 1
	plan["bluffs"][m.id] = "nightwatch"
	w.decision_draw_override = func(_day, _phase, _who, topic, _target, _event, draw, _size):
		return roll if topic == "watch_bluff_at_kill" else (cover if topic == "nightwatch_covers" else draw)
	var frame: String = EvilFrames.bluff_target(w, "nightwatch", false, m.id)
	# The report is made up at night, after the kill: the day is put back to that night for it.
	var report := func(asked: Array) -> Dictionary:
		plan["watch_split"] = {}
		var day_was: int = w.day
		w.day = nd
		var gen: Dictionary = C.role_def("nightwatch").generate_bluff_reading(w, m, plan, frame, m, asked)
		w.day = day_was
		return gen["entry"]
	roll = 0.0
	var at_kill: Dictionary = report.call([])
	check(at_kill.data == {"block": found.kill, "who": found.df, "out": true}, "drawn so, it watched the murder block and saw the Demon frame there: %s" % at_kill.text)
	roll = 0.99
	var home: Dictionary = report.call([])
	check(home.data == {"block": w.by_id[frame].home_block, "who": frame, "out": true}, "drawn otherwise, the frame's home block: %s" % home.text)
	roll = 0.0
	var asked_block: String = C.BLOCKS.keys().filter(func(b): return b != found.kill)[0]
	check(report.call([asked_block]).data.block == asked_block, "a block the player asked for comes first")
	# Injected: the Demon frame's denial and its day; then, a night with no kill (its scene is taken away).
	# The report is told the day after its night, so that's the day the cooldown is judged on.
	plan["plant_denied"] = {found.df: nd + 1 - Tuning.Evil.PLANT_DENIAL_COOLDOWN_DAYS}
	check(report.call([]).data.block == w.by_id[frame].home_block, "not on a frame still in its cooldown on the day it's told")
	plan["plant_denied"] = {found.df: nd - Tuning.Evil.PLANT_DENIAL_COOLDOWN_DAYS}
	check(report.call([]).data.block == found.kill, "but again once the cooldown is over that day")
	plan["plant_denied"] = {}
	var scenes: Dictionary = w.scenes
	w.scenes = {}
	check(report.call([]).data.block == w.by_id[frame].home_block, "nor on a night with no kill")
	w.scenes = scenes
	# The planter. Only this Minion could plant: the rest of its team is taken as silenced.
	for x in w.evil_team():
		x.silenced = x != m
	# Without any Night Watch report of its own: the deal may already have it bluffing one.
	var was_log: Array = m.info_log.filter(func(x): return x.role != "nightwatch")
	# Each report, then the next morning's plan. Injected: the denial is cleared before it, so only the stored
	# night stops the planter.
	var late: int = nd + 1 - Tuning.Evil.PLANT_DENIAL_COOLDOWN_DAYS
	for case_ in [
			{"label": "leaves a home-block night's report", "roll": 0.99, "asked": [], "denied": {}, "scripted": {}, "at_kill": false},
			{"label": "leaves a report on the block the player asked for", "roll": 0.0, "asked": [asked_block], "denied": {}, "scripted": {}, "at_kill": false},
			{"label": "leaves a report made while the frame's denial held", "roll": 0.0, "asked": [], "denied": {found.df: late}, "scripted": {}, "at_kill": false},
			{"label": "still rewrites one in a scripted case", "roll": 0.0, "asked": [], "denied": {}, "scripted": {"test": {}}, "at_kill": true}]:
		roll = case_.roll
		w.scripted = case_.scripted
		plan["plant_denied"] = case_.denied
		var e: Dictionary = Evil._stamp_fake(w, report.call(case_.asked), "nightwatch", false)
		plan["plant_denied"] = {}
		e["day"] = nd
		e["fake"] = true
		m.info_log = was_log + [e]
		plan["fake_sightings"].erase("%s:%d" % [m.id, nd])
		Evil.plan_daily_frame(w)
		check((str(e.data.block) == found.kill) == bool(case_.at_kill), "the planter %s (%s)" % [case_.label, e.text])
		var walk: Dictionary = C.role_def("nightwatch").night_duty_alibi(w, m, nd, false, m.home_block, load("res://sim/mind.gd"), func(b): return C.block_name(b))
		check(str(walk.fact.block) == str(e.data.block), "and where it says it kept watch matches the report")
	w.scripted = {}
	# At the murder, saying it didn't see its Demon: a cover it chose, which the planter leaves as it is. One that saw somebody else there, it still turns
	# on the Demon frame. Injected: the Demon's pressure draw, and the second report.
	# Injected too: somebody good had accused the Demon by that night, or there's nothing to cover (seed 100003, where nobody had; #1751).
	w.day = nd
	w.public_event("accusation", [w.demon_id], w.living_good()[0].id)
	w.day = nd + 1
	roll = 0.0
	cover = 0.0
	for covers in [true, false]:
		var e: Dictionary = Evil._stamp_fake(w, report.call([]), "nightwatch", false)
		if not covers:
			e["data"] = {"block": found.kill, "who": w.living_good().filter(func(x): return x.id != found.df)[0].id, "out": false}
		e["day"] = nd
		e["fake"] = true
		m.info_log = was_log + [e]
		plan["fake_sightings"].erase("%s:%d" % [m.id, nd])
		Evil.plan_daily_frame(w)
		if covers:
			check(e.data == {"block": found.kill, "who": w.demon_id, "out": false}, "the planter leaves a report that covers the Demon (%s)" % e.text)
		else:
			check(e.data == {"block": found.kill, "who": found.df, "out": true}, "but rewrites another from the murder onto the frame (%s)" % e.text)
	cover = 1.0
	# Two evil Night Watches on one night: each says it kept watch where its own report says.
	var own: Dictionary = Evil._stamp_fake(w, home.duplicate(true), "nightwatch", false)
	own["day"] = nd
	own["fake"] = true
	m.info_log = was_log + [own]
	var said: Dictionary = C.role_def("nightwatch").night_duty_alibi(w, m, nd, false, m.home_block, load("res://sim/mind.gd"), func(b): return C.block_name(b))
	check(str(said.get("vantage", "")) == str(home.data.block) and str(said.fact.block) == str(home.data.block), "with another evil Night Watch about, it says it watched where its own report does (%s)" % str(said.get("vantage", "")))
	# Fixed cohort: 400 nights' draws for one bluffer, against the half Michael set.
	w.decision_draw_override = Callable()
	plan["watch_split"] = {}
	var yes: int = 0
	var day_was: int = w.day
	for i in range(400):
		w.scenes["cohort"] = {"day": 1000 + i, "block": found.kill}
		yes += int(Evil.watches_the_kill(w, m, 1000 + i))
	w.day = day_was
	check(absf(yes / 400.0 - Tuning.Evil.WATCH_BLUFF_AT_KILL) < 0.08, "about half the nights go to the murder block (%d of 400)" % yes)
