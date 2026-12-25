## The Hexer tells the Poisoner where it laid its hex (Michael, Dec 24): "when evils share info, the Hexer can tell the poisoner
## when and where it laid its hex and the poisoner can prefer to avoid people who it learns went there/work there/it knows haunt
## there".
##   - the note passes only as evil's others do, by talking; without a talk since the hex, the Poisoner doesn't know;
##   - it leans away from people it would expect there itself, never by their true haunts;
##   - a preference: a strong target still wins; and yesterday's hex counts for nothing;
##   - "have the Hexer share its plans for the *next* day? It doesn't 100% have to hold to those plans, but they can give a lean":
##     talking, it names tomorrow's place, leans to it, and may change its mind.
## The deal is found by its cast alone.
##   godot --headless --path . --script res://tools/test_hex_shared.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run()
	print("Hex shared: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _run() -> void:
	var script := func():
		var sc = ScriptDef.default_script()
		sc.demons = ["demon", "daykiller"]
		sc.forced = ["daykiller", "poisoner"]
		return sc
	# A public place where one good person works, one only haunts it unknown to the Poisoner, and one is a stranger to it.
	var f: Dictionary = FixtureSeeds.search_deal(func(g):
		var w = g.w
		var p = w.living_with_role("poisoner")
		if p == null or str(w.demon().role) != "daykiller":
			return {}
		for loc in C.role_def("daykiller").PUBLIC:
			var works: Array = w.living_good().filter(func(n): return n.work == loc)
			var secret: Array = w.living_good().filter(func(n): return n.work != loc and loc in n.haunts and not Evil.thinks_regular(p, n, loc))
			var stranger: Array = w.living_good().filter(func(n): return n.work != loc and not loc in n.haunts)
			if not works.is_empty() and not secret.is_empty() and not stranger.is_empty():
				return {"p": p, "loc": loc, "works": works[0], "secret": secret[0], "stranger": stranger[0]}
		return {}, 10, FixtureSeeds.SEEDS_FROM, 200, script)
	check(not f.is_empty(), "a Hexer, a Poisoner and a place with a worker, an unknown regular and a stranger (setup only)")
	if f.is_empty():
		return
	var w = f.g.w
	var hx = w.demon()
	var p = f.p
	var loc: String = f.loc
	w.day = 2
	w.phase = C.EVENING
	w.phase_player_loc = ""
	hx.loc = loc
	w.decision_draw_override = func(_d, _p, _who, _t, _target, _event, _draw, _n): return 0.0
	C.role_def("daykiller").hex_decision(w, hx, Evil)
	w.decision_draw_override = Callable()
	check(hx.hex_loc == loc and hx.hex_day == 2, "it lays its hex there")
	check(Evil.told_of_hex(w, p) == "", "the Poisoner doesn't know until they talk")
	var leaned := func() -> Array:
		Evil.choose_poison_target(w)
		var e: Dictionary = w.dlog.entries.filter(func(x): return str(x.get("data", {}).get("topic", "")) == "poison_choice")[-1].data
		return e.get("scores", {}).keys().filter(func(id): return e.scores[id].parts.has("hexed_place"))
	check(leaned.call().is_empty(), "so it leans away from nobody")
	Evil.share_intel(w, hx, p, "test talk")
	check(Evil.told_of_hex(w, p) == loc, "once they've talked, it does")
	var who: Array = leaned.call()
	check(f.works.id in who, "it leans away from someone who works there")
	check(not f.secret.id in who, "not from a regular whose haunt it doesn't know")
	check(not f.stranger.id in who, "nor from anyone else")
	# Placed: it saw the unknown regular there this morning.
	p.beliefs.append({"kind": "saw", "who": f.secret.id, "loc": loc, "block": w.loc_block(loc), "day": 2, "phase": C.MORNING})
	check(f.secret.id in leaned.call(), "until it has seen them there")
	# A preference. Injected: a claimed Seer, the worker, whom it most wants to break.
	for n in w.living_good():
		n.claim_public = false
		n.claimed_role = ""
	FixtureSeeds.inject_claim(f.works, "seer", true, "the claim alone is what's weighed")
	w.evil_plan["poison_keep"] = {f.works.id: {"on": true, "why": "test", "night": 1}}   # and one evil means to keep poisoned
	check(Evil.choose_poison_target(w) == f.works.id, "a claimed Seer there whom evil means to keep poisoned is still its choice")
	w.evil_plan["poison_keep"] = {}
	# The next day's plan, named in the same talk.
	var Hex = C.role_def("daykiller")
	var plan: String = Hex.plan_for(w, hx, 3)
	check(plan != "" and plan == Hex.plan_for(w, p, 3), "talking, it also says where it means to lay tomorrow's: %s" % plan)
	w.day = 3
	check(Evil.told_of_hex(w, p) == plan, "which is what the Poisoner goes by that night; yesterday's hex counts for nothing")
	hx.busy_with = ""
	for ph in [C.MORNING, C.EVENING]:
		w.phase = ph
		w.decision_draw_override = func(_d, _p, _who, _t, _target, _event, _draw, _n): return 0.0
		check(Hex.free_location(w, hx, "home", Evil) == plan, "the Hexer leans to the place it named")
	w.decision_draw_override = func(_d, _p, _who, topic, _target, _event, _draw, _n): return 0.999
	w.phase = C.MORNING
	check(Hex.free_location(w, hx, "home", Evil) == "home", "but may change its mind")
	w.decision_draw_override = Callable()
	# Where it really lays it, heard, replaces the plan. Injected: another place.
	var other: String = Hex.PUBLIC.filter(func(x): return x != plan)[0]
	Evil.add_intel(w, hx, "hex", "", 0.0, "hexed elsewhere", {"loc": other})
	check(Evil.told_of_hex(w, p) == plan, "a change of mind it hasn't passed on isn't known")
	Evil.share_intel(w, hx, p, "test talk")
	check(Evil.told_of_hex(w, p) == other, "and once passed on, it replaces the plan")
	w.day = 5
	check(Evil.told_of_hex(w, p) == "", "with neither a hex nor a plan for the day, it knows nothing")
	w.day = 2
	w.phase = C.EVENING
	# A Maniac hunting in the Hexer's place leaves the hex nobody to kill. Injected: another Minion's role.
	var mn: Array = w.evil_team().filter(func(m): return m != hx and m != p)
	if not mn.is_empty():
		mn[0].role = "maniac"
		check(Evil.told_of_hex(w, p) == "", "nor does one laid while a Maniac hunts")
	_places(w, hx, Hex)
	_heir(w, hx, p, mn, Hex, loc)

## How its plan sways where the Hexer goes and hexes.
func _places(w, hx, Hex) -> void:
	w.day = 6
	w.phase = C.MORNING
	hx.hex_day = -1
	# Injected: a soul the Demon has worked out can only be the Augur that read it Hot, and a plan for another place.
	var au: Array = w.living_good().filter(func(n): return n.work in Hex.PUBLIC and C.MORNING in n.work_phases and Evil.known_role(hx, n) == "")
	check(not au.is_empty(), "someone at work in a public place, claiming nothing (setup only)")
	if au.is_empty():
		return
	var named: String = Hex.PUBLIC.filter(func(x): return x != au[0].work and x != hx.work and not Hex.regulars(w, x).is_empty())[0]
	Evil.add_intel(w, hx, "hex_plan", "", 0.0, "means to hex %s" % named, {"loc": named, "for_day": 6})
	w.decision_draw_override = func(_d, _p, _who, _t, _target, _event, _draw, _n): return 0.0
	check(Hex.free_location(w, hx, "home", Evil) == named, "it goes to the place it named")
	w.evil_plan["augur_target"] = au[0].id
	check(Evil.augur_target(w) == au[0].id and Hex.free_location(w, hx, "home", Evil) == au[0].work, "but a known Augur comes first")
	w.evil_plan.erase("augur_target")
	# How many of twenty even draws would have it hex there this morning.
	var lays := func(at: String) -> int:
		var c: int = 0
		for i in range(20):
			hx.hex_day = -1
			hx.loc = at
			w.decision_draw_override = func(_d, _p, _who, _t, _target, _event, _draw, _n): return (i + 0.5) / 20.0
			Hex.hex_decision(w, hx, Evil)
			c += 1 if hx.hex_day == w.day else 0
		return c
	var there: int = lays.call(named)
	w.day = 7   # nothing named for this day
	var unplanned: int = lays.call(named)
	check(there > unplanned, "and is likelier to hex where it said it would: %d of 20 draws against %d" % [there, unplanned])
	w.decision_draw_override = Callable()

## The Hexer hangs that evening and a Scion rises: its hex kills nobody and its plans are gone (Bailiff on #1473).
func _heir(w, hx, p, mn: Array, Hex, loc: String) -> void:
	check(not mn.is_empty(), "another Minion to rise (setup only)")
	if mn.is_empty():
		return
	w.day = 2
	w.phase = C.EVENING
	mn[0].role = "scion"   # injected: another Minion's role
	check(Evil.told_of_hex(w, p) == loc and Hex.plan_for(w, p, 3) != "", "before it hangs, the Poisoner goes by its hex and its plan")
	var old_plan: String = Hex.plan_for(w, p, 3)
	hx.alive = false
	C.role_def("scion").promote_to_demon(w, mn[0])
	check(w.demon() == mn[0] and Evil.told_of_hex(w, p) == "", "once a Scion has risen, the dead Hexer's hex is nothing to avoid")
	w.day = 3
	check(Evil.told_of_hex(w, p) == "", "nor is the place it meant to hex next")
	w.day = 2
	Evil.add_intel(w, mn[0], "hex_plan", "", 0.0, "means to hex %s on day 3" % C.loc_name(old_plan), {"loc": old_plan, "for_day": 3})
	Evil.share_intel(w, mn[0], p, "test talk")
	check(Hex.plan_for(w, p, 3) == old_plan, "the new Hexer's own plan is heard, even for the same place")
