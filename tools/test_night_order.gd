## The official night order (Michael, Dec 24; DESIGN.md, "Night order"), read off the log of a real night, and what the
## Poisoner striking third means for the Demon, on a script with no Augur:
##   - it passes over whoever was just poisoned ("have the Demon avoid killing the Poisoner's target"), unless nobody
##     else is left, or the bell stopped the poison. A hunted Augur is in test_augur_night_order.
## The deal is found by its cast alone; the poison's target is fixed through the scripted-night hook, as the tutorial's is.
##   godot --headless --path . --script res://tools/test_night_order.gd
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
	_order()
	_passed_over()
	_veterans()
	print("Night order: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## Day 2's nightfall on a ten-person deal with a sound holder of each of `cast`, a Poisoner and the ordinary Demon.
func _deal(cast: Array) -> Dictionary:
	var script := func():
		var sc = ScriptDef.default_script()
		sc.town = sc.town + cast.filter(func(r): return not (r in sc.town))
		sc.forced = ["poisoner"] + cast
		return sc
	var f: Dictionary = FixtureSeeds.search_deal(func(g):
		var held: Array = cast.map(func(r): return g.w.living_with_role(r))
		if held.any(func(n): return n == null or n.is_evil() or n.secret_mod == "delusional") or g.w.living_with_role("poisoner") == null or str(g.w.demon().role) != "demon":
			return {}
		return {"held": held}, 10, FixtureSeeds.SEEDS_FROM, 200, script)
	if f.is_empty():
		check(false, "a deal with %s, a Poisoner and a Demon (setup only)" % [cast])
		return {}
	f["w"] = f.g.w
	f.w.day = 2
	f.w.phase = C.EVENING
	return f

func _order() -> void:
	var f: Dictionary = _deal(["augur", "warden", "nightwatch"])
	if f.is_empty():
		return
	var w = f.w
	var augur = f.held[0]
	for m in w.npcs:   # injected: somewhere for the Augur to have read
		for ph in [C.MORNING, C.AFTERNOON]:
			m.history[w.time_key(2, ph)] = "chapel"
		m.history[w.time_key(2, C.EVENING)] = "home:" + m.home_block
	augur.work_phases = []
	var last = w.living_good().filter(func(m): return not (m in f.held))[0]
	last.poisoned = true   # last night's, still to wear off
	w.scripted = {"poison": {"2": last.id}}
	w.player_ward = f.held[1].id
	var from: int = w.dlog.entries.size()
	w.resolve_night()
	var log: Array = w.dlog.entries.slice(from)
	var at := func(ok: Callable) -> int:
		for i in log.size():
			if ok.call(log[i]):
				return i
		return -1
	var topic := func(t: String) -> Callable: return func(e): return e.type == "think" and str(e.get("data", {}).get("topic", "")) == t
	var kind := func(t: String) -> Callable: return func(e): return e.type == t
	var steps: Dictionary = {
		"last night's poison wears off": at.call(kind.call("poison_wears_off")),
		"the Poisoner strikes": at.call(kind.call("poison")),
		"the Augur learns": at.call(func(e): return e.type == "info" and e.actor == augur.id),
		"the Demon chooses": at.call(topic.call("kill_choice")),
		"the others choose where to go": at.call(topic.call("watch_pick")),
		"everyone walks": at.call(kind.call("night_movement")),
		"guard and ward go up": at.call(func(e): return e.type == "protect" and e.actor == "player"),
		"the other gifts read": at.call(func(e): return e.type == "info" and e.actor == f.held[2].id),
		"the kill": at.call(func(e): return e.type in ["kill", "kill_failed"]),
		"what people saw": at.call(func(e): return e.type in ["night_sighting", "night_alibi"]),
	}
	var order: Array = steps.values()
	var sorted: Array = order.duplicate()
	sorted.sort()
	check(order.min() >= 0 and order == sorted, "a night runs in the official order: %s" % str(steps))
	# The bell comes before the Poisoner, or it couldn't stop it. Tolled by a real Sexton, whose choice to is steered.
	var b: Dictionary = _deal(["sexton"])
	if b.is_empty():
		return
	b.w.decision_draw_override = func(_d, _p, _who, _t, _target, _event, _draw, _n): return 0.0
	C.role_def("sexton").try_toll(b.w, b.held[0], load("res://sim/mind.gd"))
	if not b.w.is_minion_suppressed():
		b.w.sexton_suppression_night = b.w.day   # injected where it held back: as the bell tolled tonight leaves it
	b.w.decision_draw_override = Callable()
	from = b.w.dlog.entries.size()
	b.w.resolve_night()
	check(b.w.dlog.entries.slice(from).any(func(e): return e.type == "poison_suppressed"), "the bell stops the Poisoner")
	# So whoever it went for isn't passed over.
	var aimed: Array = b.w.dlog.entries.slice(from).filter(func(e): return e.type == "poison_suppressed").map(func(e): return str(e.target))
	check(not aimed.is_empty() and aimed.all(func(id): return not Evil.poisoned_tonight(b.w, id)), "and the Demon may choose whoever it went for")

func _passed_over() -> void:
	var f: Dictionary = _deal([])
	if f.is_empty():
		return
	var w = f.w
	check(not ("augur" in w.case_script.town), "no Augur on this script")
	w.phase = C.NIGHT
	var state: int = w.rng.state
	var first: String = Evil.choose_kill_target(w)
	Evil.note_poisoned(w, first)
	w.rng.state = state
	var second: String = Evil.choose_kill_target(w)
	check(first != "" and second != "" and second != first, "the Demon passes over whoever was just poisoned")
	var log: Dictionary = w.dlog.entries.filter(func(e): return str(e.get("data", {}).get("topic", "")) == "kill_choice")[-1].data
	check(log.poisoned == [first] and not log.scores.has(first), "with the reason in the log")
	# Two evenings on, it's an old poison.
	w.evil_plan["poisoned"][first] = [w.day - 1]
	w.rng.state = state
	check(Evil.choose_kill_target(w) == first, "last night's poison is no reason")
	# Nobody else left. Injected: the other good souls gone.
	for m in w.living_good():
		if m.id != first:
			m.alive = false
	Evil.note_poisoned(w, first)
	check(Evil.choose_kill_target(w) == first, "nor when nobody else is left to kill")

## Who isn't exempt, and whom the two don't settle on (Bailiff's review of #1436).
func _veterans() -> void:
	var f: Dictionary = _deal([])
	if f.is_empty():
		return
	var w = f.w
	w.phase = C.NIGHT
	var s = w.living_good().filter(func(m): return m.role != "veteran")[0]
	# Injected: they survived an attack nobody could explain, so evil half takes them for the Veteran; and it wants them most.
	w.evil_plan["failed"].append(s.id)
	w.evil_plan["vet_suspects"] = [s.id]
	Evil.add_intel(w, w.demon(), "threat", s.id, 6.0, "test")
	Evil.note_poisoned(w, s.id)
	check(Evil.believed_veteran(w, s) and Evil._veteran_to_break(w) == "", "a survivor evil takes for the Veteran: nothing left for poison to break")
	check(Evil.choose_kill_target(w) != s.id, "so, just poisoned, they're passed over like anyone else")
	# A claimed Veteran a Breathstealer has already marked. Injected: the claim, the mark and the Demon's kind.
	var v = w.living_good().filter(func(m): return m != s)[0]
	v.role = "veteran"
	FixtureSeeds.inject_claim(v, "veteran")
	Evil.add_intel(w, w.demon(), "threat", v.id, 6.0, "test")
	check(Evil._veteran_to_break(w) == v.id, "a claimed Veteran not yet attacked is one to break")
	# Nobody else left but that Veteran: the Demon kills the poisoned one after all (Michael, Dec 24). Injected: the rest gone.
	var gone: Array = w.living_good().filter(func(m): return not (m in [s, v]))
	for m in gone:
		m.alive = false
	check(Evil.choose_kill_target(w) == s.id, "left with them and a Veteran who'd survive, it kills the one just poisoned")
	Evil.note_player_offer(w, w.demon(), "ward", gone[0].id)
	gone[0].alive = true
	check(Evil.choose_kill_target(w) == s.id, "or someone the player has promised to ward")
	gone[1].alive = true
	check(Evil.choose_kill_target(w) != s.id, "but not with anyone else to kill")
	w.demon().role = "breathstealer"
	v.breath_doom_night = w.day
	check(Evil._veteran_to_break(w) != v.id, "but not one a Breathstealer has already marked")
