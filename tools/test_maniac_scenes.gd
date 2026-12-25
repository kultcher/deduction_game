## The Maniac's scenes, and who hunts (Michael, Dec 24; docs/design/maniac_traces.md):
##   - a Maniac's scene holds its own two traces, and now and then a passer's, in any order: nothing gives the pair away;
##   - "who hunts tonight?" is World.night_killer: the Maniac while it lives and no bell holds, otherwise the Demon;
##   - its choice of victim is much more random than the Demon's (Michael, Dec 25);
##   - it may kill someone just poisoned, which the Demon passes over, and never one of its own side;
##   - evil's cover for the Demon's walks is for the true Demon only: not told of a night the Maniac hunted.
## The deal is found by its cast alone.
##   godot --headless --path . --script res://tools/test_maniac_scenes.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const GameDayNight = preload("res://game/game_day_night.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

## The most scenes made on one deal: the world's own draws decide each, and it stops once a scene of two and the
## passer's trace in each of the three places have been seen.
const SCENES = 60

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run()
	print("Maniac scenes: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _run() -> void:
	var script := func():
		var sc = ScriptDef.default_script()
		sc.minions = sc.minions.filter(func(m): return m != "scion") + ["maniac"]
		sc.forced = ["maniac", "poisoner"]
		return sc
	var f: Dictionary = FixtureSeeds.search_deal(func(g):
		var m = g.w.living_with_role("maniac")
		return {} if m == null or g.w.living_with_role("poisoner") == null or str(g.w.demon().role) != "demon" else {"m": m}, 10, FixtureSeeds.SEEDS_FROM, 200, script)
	check(not f.is_empty(), "a Maniac, a Poisoner and the ordinary Demon (setup only)")
	if f.is_empty():
		return
	var w = f.g.w
	var m = f.m
	var d = w.demon()
	# A real night: who hunted is remembered, and the Demon, home, gets no made-up alibi.
	w.day = 1
	w.phase = C.NIGHT
	w.resolve_night()
	check(1 in w.evil_plan.get("maniac_nights", []), "the night it hunted is remembered (%s)" % [w.evil_plan.get("maniac_nights", [])])
	check(str(w.demon().history.get(w.time_key(1, C.NIGHT), "home")).begins_with("home"), "the Demon was home")
	check(not w.dlog.entries.any(func(e): return str(e.get("type", "")) == "alibi_lie"), "so nobody makes up its alibi")

	w.day = 2
	w.phase = C.NIGHT
	check(w.night_killer() == m, "the Maniac hunts")
	w.sexton_suppression_night = w.day   # injected: the bell holds tonight
	check(w.night_killer() == d, "the Demon does on a night the bell holds")
	w.sexton_suppression_night = -1

	# Scenes, made over and over on this deal: the victim is brought back each time.
	var v = w.living_good()[0]
	var three := 0
	var places := {}
	var pair_ok := true
	var told_ok := true
	var made := 0
	while made < SCENES and not (places.size() == 3 and three < made):
		made += 1
		w.case_traces.clear()
		var passer = w.living_good()[1]
		w.night_walkers = [{"id": m.id, "block": v.home_block, "path": [v.home_block]}, {"id": passer.id, "block": v.home_block, "path": [v.home_block]}]
		w._kill(v)
		var sc: Dictionary = w.scenes["scene_" + v.id]
		var n: int = sc.traces.size()
		pair_ok = pair_ok and n in [2, 3] and (n == 3) == (sc.passer_trace_actor == passer.id)
		for t in range(n):
			pair_ok = pair_ok and int(sc.traces[t].trace_slot) == t and int(sc.traces[t].scene_trace_count) == n
		if n == 3:
			three += 1
			for t in range(3):
				if sc.traces[t].trace_key == w.case_traces[-1].trace_key:
					places[t] = true
			told_ok = told_ok and str(sc.traces[0].scene_prose).begins_with("Near the body") and str(sc.traces[1].scene_prose).begins_with("A second detail") and str(sc.traces[2].scene_prose).begins_with("And there's a third: ")
		v.alive = true
	check(pair_ok, "two of its own, and a third only from the one passing by")
	check(told_ok, "the three are told as the first, a second and a third")
	check(three > 0 and three < made, "now and then, not always (%d of %d)" % [three, made])
	check(places.size() == 3, "the passer's comes first, second or third")
	w.night_walkers = [{"id": m.id, "block": v.home_block, "path": [v.home_block]}]
	w._kill(v)
	check(w.scenes["scene_" + v.id].traces.size() == 2, "with nobody passing, just its two")
	v.alive = true

	# The player searches a scene with three: three cards, each with its own place in the scene.
	for i in range(SCENES):
		if w.scenes["scene_" + v.id].traces.size() == 3:
			break
		w.night_walkers = [{"id": w.living_good()[1].id, "block": v.home_block, "path": [v.home_block]}]
		w._kill(v)
		if w.scenes["scene_" + v.id].traces.size() < 3:
			v.alive = true
	v.alive = true
	f.g.loc = "scene_" + v.id
	GameDayNight._search(f.g)
	var found: Array = f.g.board.filter(func(c): return c.get("kind", "") == "trace" and c.get("scene", "") == "scene_" + v.id)
	check(found.size() == 3 and found.map(func(c): return int(c.trace_slot)) == [0, 1, 2] and found.all(func(c): return int(c.scene_trace_count) == 3), "searching it finds all three (%d)" % found.size())

	# Someone just poisoned. Injected: whom it wants most.
	var state: int = w.rng.state
	var first: String = Evil.choose_kill_target(w)
	Evil.note_poisoned(w, first)
	w.rng.state = state
	check(Evil.choose_kill_target(w) == first, "it takes someone just poisoned all the same")
	# Much more random than the Demon (Michael, Dec 25): over the same nights, each with its own draws.
	var luck := func() -> float:
		w.rng.state = state
		var most := 0.0
		for i in range(12):
			Evil.choose_kill_target(w)
			var said: Array = w.dlog.entries.filter(func(e): return e.data.has("pick_before_proof"))
			for id in said[-1].data.scores:
				most = maxf(most, float(said[-1].data.scores[id].parts.noise))
		return most
	var maniac_luck: float = luck.call()
	check(maniac_luck > 6.0 and maniac_luck <= 12.0, "whom it picks is much more random (up to %.1f)" % maniac_luck)
	m.alive = false
	var demon_luck: float = luck.call()
	check(demon_luck > 0.0 and demon_luck <= 0.8, "the Demon is as careful as ever once it's gone (up to %.1f)" % demon_luck)
	w.rng.state = state
	check(Evil.choose_kill_target(w) != first, "whom the Demon passes over once it's gone")
	m.alive = true
	var own := true
	for i in range(30):
		own = own and not w.by_id[Evil.choose_kill_target(w)].is_evil()
	check(own, "never one of its own side")

	# The Demon's story of a walk isn't backed for a night the Maniac hunted. Injected: the story, a Minion who'd back it, and the draw's odds.
	w.day = 3
	var p = w.living_with_role("poisoner")
	p.home_block = "docks"
	p.history[w.time_key(1, C.NIGHT)] = "home:docks"
	w.evil_plan.bluffs[p.id] = "seer"
	p.claimed_role = ""
	p.traits["insight"] = 99.0
	w.evil_plan["walk_told"] = {d.id: {1: "docks"}}
	for x in w.living_good():
		x.suspicion[d.id] = 0.9
	d.claimed_role = "nightwatch"
	var backs := func() -> bool:
		w.evil_plan.erase("walk_backing")
		p.beliefs = p.beliefs.filter(func(b): return not b.get("backs", false))
		Evil.back_walking_claim(w, p)
		return p.beliefs.any(func(b): return b.get("backs", false))
	w.evil_plan["maniac_nights"] = [1]
	check(not backs.call(), "a walk told for a night the Maniac hunted isn't backed")
	w.evil_plan["maniac_nights"] = []
	check(backs.call(), "one for a night the Demon hunted is, as before")
