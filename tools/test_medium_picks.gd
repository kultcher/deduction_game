## Whose hearth a Medium visits, and what it learns there, are the Storyteller's choices (Michael, Dec 29; docs/roles/medium.md, Part 1): the most useful
## thing left, or leaning evil something true that misleads. Never a sighting the dead told the town, and "they were home" only when nothing better is left.
## A broken one puts a good person who was home out on a night, someone suspected first.
##   godot --headless --path . --script res://tools/test_medium_picks.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Evil = preload("res://sim/evil.gd")
const Mind = preload("res://sim/mind.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const C = preload("res://sim/content.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	_run()
	print("The Medium's picks: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _saw(who, night: int) -> Dictionary:
	return {"kind": "saw", "who": who.id, "block": who.home_block, "day": night, "phase": C.NIGHT, "how": "window", "text": ""}


## Killed by the Demon on `day`, knowing nothing but what's given. Injected, to look at the choice alone.
func _kill(m, day: int, sightings: Array = [], readings: Array = []) -> void:
	m.alive = false
	m.death_cause = "demon"
	m.death_day = day
	m.beliefs = sightings
	m.info_log = readings
	m.warden_log = {}
	m.told_to = {}
	for id in m.suspicion:
		m.suspicion[id] = 0.0


func _lean(w, lean: String) -> void:
	w.storyteller.mode = lean
	w.storyteller.lean = lean


## The town suspects `ids` and nobody else (injected).
func _suspect(w, ids: Array) -> void:
	for m in w.living_good():
		for x in w.npcs:
			m.suspicion[x.id] = 0.9 if x.id in ids else 0.1


func _run() -> void:
	var found: Dictionary = Seeds.search_deal(func(g):
		var w = g.w
		var med = w.living_with_role("medium")
		if med == null or med.is_evil() or med.secret_mod != "":
			return {}
		var good: Array = w.living_good().filter(func(m): return m != med and m.secret_mod == "" and m.role != "monitor")
		return {"med": med, "good": good} if good.size() >= 5 else {}, 10, Seeds.SEEDS_FROM, 200, func():
			var s = ScriptDef.default_script()
			s.forced = ["medium"]
			return s)
	check(not found.is_empty(), "a deal with a good Medium and five other good people (setup only)")
	if found.is_empty():
		return
	var w = found.g.w
	var med = found.med
	var rd = C.role_def("medium")
	var a = found.good[0]
	var b = found.good[1]
	var c = found.good[2]
	var sus = found.good[3]
	var evil = w.npcs.filter(func(m): return m.is_evil())[0]
	w.day = 3
	w.phase = C.NIGHT
	for m in w.npcs:
		m.claim_public = false
		m.claimed_role = ""
	var hears := func(dead) -> Dictionary: return rd.medium_item(w, med, dead, false, Mind)

	# What it learns: of two sightings, the evil one, though it's the later.
	_lean(w, "neutral")
	_suspect(w, [evil.id])
	_kill(a, 2, [_saw(c, 0), _saw(evil, 1)])
	check(hears.call(a).who == evil.id, "of two people they saw out, it learns of the evil one first")
	check(hears.call(a).who == c.id, "and of the other on a later visit")
	var home: Dictionary = hears.call(a)
	check(home.type == "home" and int(home.night) == 1 and not home.lie, "with nothing else left, that they were home on their last night")
	check(hears.call(a).type == "nothing", "and then nothing more")
	_kill(a, 2, [_saw(c, 0), _saw(evil, 1)])
	_lean(w, "evil")
	check(hears.call(a).who == c.id, "leaning evil, the good person they saw out: true, but it misleads")
	_lean(w, "neutral")

	# Never one they told the town.
	_kill(a, 2, [_saw(evil, 1), _saw(c, 1)])
	a.told_to[MindMeeting._town_sighting_key(a, a.beliefs[0])] = true
	check(hears.call(a).who == c.id, "a sighting they'd told the town isn't heard again")

	# Home only when it's true.
	_kill(a, 2)
	a.history[w.time_key(1, C.NIGHT)] = "night:" + str(a.home_block)
	check(hears.call(a).type == "nothing", "nor that they were home, if they were out")

	# Whose hearth: the one with the most to tell, not the latest.
	_kill(a, 1, [_saw(evil, 0)])
	_kill(b, 2, [_saw(c, 1)])
	med.medium_visited = []
	check(rd.pick_targets(w, med, Mind) == a.id, "of two victims, the one who saw someone evil out, though the other died later")
	hears.call(a)
	check(rd.pick_targets(w, med, Mind) == b.id, "then the other")
	hears.call(b)
	check(rd.pick_targets(w, med, Mind) == b.id and hears.call(b).type == "home", "with both told, the latest, to learn that they were home")
	check(rd.pick_targets(w, med, Mind) == a.id and hears.call(a).type == "home", "then back to the other, for the same")
	check(rd.pick_targets(w, med, Mind) == b.id, "and with nothing left anywhere, the latest, as before")
	# Evil's bluff can't know what the dead knew: it names the latest, as before.
	_kill(a, 1, [_saw(evil, 0)])
	evil.medium_visited = []
	check(rd.pick_targets(w, evil, null, 3) == b.id, "evil's bluff names the latest victim, as before")

	# Broken: a good person who was home, suspected first.
	_kill(a, 2)
	_suspect(w, [sus.id])
	for m in w.npcs:
		for nd in range(0, 4):
			m.history.erase(w.time_key(nd, C.NIGHT))
	var lie: Dictionary = rd.medium_item(w, med, a, true, Mind)
	check(lie.type == "sighting" and lie.who == sus.id and lie.block == a.home_block and lie.lie, "broken: someone good the town suspects, seen out where the dead could have seen them, though they were home")
	sus.claimed_role = "warden"
	sus.claim_public = true
	lie = rd.medium_item(w, med, a, true, Mind)
	check(lie.who != sus.id and not w.by_id[lie.who].is_evil(), "not someone who claims a gift that walks, who wouldn't say they were home; another good person then")
