## Evil and the Magistrate (Michael, Dec 29; docs/roles/magistrate.md, Part 3):
##   - bluffing it over two teammates, "shared", unless the town is nearly sure of one of them;
##   - over two good people with nobody to frame, "did not share" if the town suspects one, else "shared";
##   - a sharp evil person lets someone else make the day's first nomination once a good Magistrate has claimed, except against or for a teammate.
## A real deal of a script with a Magistrate. Who nominated whom, what the town thinks of them and who has claimed are placed: each is something play
## brings about, and only what evil makes of it is checked.
extends SceneTree

const C = preload("res://sim/content.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptBuilder = preload("res://sim/script_builder.gd")
const Magistrate = preload("res://sim/roles/magistrate.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const Doubt = preload("res://workshop/own_gift_doubt.gd")

var _checks := 0
var _fails := 0

func check(ok: bool, label: String) -> void:
	_checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		_fails += 1

func _init() -> void:
	var found: Dictionary = Seeds.search_deal(func(g):
		var m = g.w.living_with_role("magistrate")
		return {} if m == null or m.is_evil() or g.w.evil_team().size() < 3 else {"m": m}, 10, Seeds.SEEDS_FROM, 60, func(): return ScriptBuilder.dynamic({"seed": 21, "forced": ["magistrate"]}))
	check(not found.is_empty(), "a sound Magistrate and three evil (setup only)")
	if not found.is_empty():
		_answers(found)
		_first(found)
	print("Magistrate, evil's side: %d checks, %d failures" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)

## What everyone thinks of everyone: `on` (id -> chance of being evil), 0.2 for the rest.
func _town_thinks(w, on: Dictionary) -> void:
	for l in w.living_good():
		var p: Dictionary = {}
		for m in w.npcs:
			p[m.id] = float(on.get(m.id, 0.2))
			l.suspicion[m.id] = float(on.get(m.id, 0.1))
		l.set_meta(Doubt.META, {"posterior": p})

func _nominates(w, a, b) -> void:
	w.public_log = w.public_log.filter(func(e): return str(e.kind) != "nomination")
	w.public_log.append({"day": w.day, "phase": C.EVENING, "by": a.id, "kind": "nomination", "subjects": [b.id]})

func _answers(f: Dictionary) -> void:
	var w = f.g.w
	w.day = 2
	w.phase = C.NIGHT
	var evil: Array = w.evil_team()
	var goods: Array = w.living_good().filter(func(m): return m != f.m)
	var said := func(a, b, frame: String = "") -> bool:
		_nominates(w, a, b)
		return C.role_def("magistrate").generate_bluff_reading(w, evil[2], w.evil_plan, frame, null, []).entry.data.same
	_town_thinks(w, {})
	check(said.call(evil[0], evil[1]), "two teammates: shared")
	_town_thinks(w, {evil[1].id: 0.95})
	check(not said.call(evil[0], evil[1]), "the town nearly sure of one: did not share, so the other looks good")
	_town_thinks(w, {evil[0].id: 0.95, evil[1].id: 0.95})
	check(said.call(evil[0], evil[1]), "nearly sure of both: there's nobody left to help")
	_town_thinks(w, {goods[2].id: 0.6, goods[3].id: 0.6, goods[4].id: 0.6})
	check(said.call(goods[0], goods[1]), "two good people nobody suspects: shared")
	check(not said.call(goods[0], goods[2]), "one of them suspected: did not share")
	check(not said.call(goods[0], goods[1], goods[1].id), "evil's frame among them: did not share, as before")
	check(said.call(evil[0], goods[1]), "one evil and one good: shared, as before")

func _first(f: Dictionary) -> void:
	var w = f.g.w
	var e = w.evil_team()[0]
	var mate = w.evil_team()[1]
	var good = w.living_good().filter(func(m): return m != f.m)[0]
	w.day = 2
	w.phase = C.EVENING
	w.public_log = []
	w.meeting = {"block": "", "nominated": [], "nominators": []}
	for m in w.npcs:
		m.claim_public = false
		m.claimed_role = ""
	e.traits["insight"] = 0.9
	var waits := func(target) -> bool: return Magistrate.lets_another_go_first(w, e, target.id)
	check(not waits.call(good), "nobody has claimed the Magistrate: it nominates")
	Seeds.inject_claim(f.m, "magistrate")
	check(waits.call(good), "once one has, a sharp one lets someone else go first")
	check(not waits.call(mate), "not when it nominates a teammate")
	w.meeting.block = mate.id
	check(not waits.call(good), "nor to get one off the block")
	w.meeting.block = ""
	e.traits["insight"] = 0.3
	check(not waits.call(good), "a dull one doesn't think of it")
	e.traits["insight"] = 0.9
	_nominates(w, good, w.living_good().filter(func(m): return m != good and m != f.m)[0])
	check(not waits.call(good), "nor does it matter once the day's first is made")
	w.public_log = []
	f.m.alive = false
	check(not waits.call(good), "or once the Magistrate is dead")
	f.m.alive = true
