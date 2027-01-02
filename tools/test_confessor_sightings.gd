## A Confessor that forgets who came sees nobody else that night either, and never glimpses whoever it called (Michael, Jan 1; playtest
## 79944, seq 224 and 227: Nisha forgot who confessed, and glimpsed Kiran the same night). Evil saying it forgot tells of nobody it saw.
## Nights are resolved by the game on a fixed cohort of deals, 8200 to 8259, as test_confessor_summons does; the gift is handed to
## a good person there, since the script that deals one is experimental.
extends SceneTree
const Seeds = preload("res://tools/fixture_seeds.gd")
const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
const Mind = preload("res://sim/mind.gd")
const MM = preload("res://sim/mind_meeting.gd")
const Social = preload("res://sim/social.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_real()
	_evil()
	print("Confessor sightings: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _real() -> void:
	var forgot: int = 0
	var kept: int = 0
	var kept_saw: int = 0
	var bad: Array = []
	var met: Array = []
	for sd in range(8200, 8260):
		var g = Game.new()
		g.detailed_logging = false
		g.new_case(sd, 10)
		var w = g.w
		w.day = 2
		for x in w.npcs.filter(func(m): return m.role == "confessor"):
			x.role = "clerk"
		var cf = w.living_good()[0]
		cf.role = "confessor"
		cf.poisoned = false
		cf.secret_mod = ""
		cf.info_log = []
		w.resolve_night()
		var mine: Array = cf.info_log.filter(func(e): return str(e.get("role", "")) == "confessor" and int(e.day) == 2)
		if mine.is_empty():
			continue
		var saw: Array = cf.beliefs.filter(func(b): return str(b.get("kind", "")) in ["saw", "own_face"] and int(b.get("day", -1)) == 2 and int(b.get("phase", -1)) == C.NIGHT)
		if saw.any(func(b): return str(b.get("who", "")) == str(cf.confessor_last)):
			met.append(sd)
		if mine[0].data.get("forgot", false):
			forgot += 1
			if not saw.is_empty():
				bad.append(sd)
		else:
			kept += 1
			kept_saw += int(not saw.is_empty())
	print("forgot %d nights, remembered %d, with a sighting on %d of those" % [forgot, kept, kept_saw])
	check(forgot >= 8 and bad.is_empty(), "a night it forgot who came, it saw nobody (%s)" % str(bad))
	check(met.is_empty(), "it never glimpses whoever it called, remembered or not (%s)" % str(met))
	check(kept_saw > 0, "a night it remembers, it can still see someone else")

## Evil bluffing a Confessor, out on the second night, which glimpsed someone good there.
func _evil() -> void:
	for forgets in [true, false]:
		var found: Dictionary = Seeds.search_deal(func(g):
			var w = g.w
			if w.npcs.any(func(m): return m.role == "confessor"):
				return {}
			var ms: Array = w.evil_team().filter(func(m): return m.id != w.demon_id and m.role != "scion")
			return {} if ms.is_empty() else {"n": ms[0]}, 10)
		check(not found.is_empty(), "a deal with a Minion to bluff a Confessor (setup only)")
		if found.is_empty():
			return
		var w = found.g.w
		var n = found.n
		w.evil_plan["bluffs"][n.id] = "confessor"
		Seeds.inject_claim(n, "confessor")
		var block: String = C.BLOCKS.keys().filter(func(b): return b != n.home_block)[0]
		var seen = w.living_good()[0]
		n.history[w.time_key(2, C.NIGHT)] = "night:" + block
		var b: Dictionary = {"kind": "saw", "who": seen.id, "loc": "", "block": block, "day": 2, "phase": C.NIGHT, "how": "street", "detail": "street"}
		n.beliefs.append(b)
		var d: Dictionary = {"forgot": true} if forgets else {"target": w.living_good()[1].id, "good": true}
		n.info_log.append({"role": "confessor", "day": 2, "data": d, "text": "", "true": false, "fake": true, "shared": false})
		w.day = 3
		w.phase = C.MORNING
		var l = w.living_good()[2]
		check(Social._away_from_story(n, l, b) == forgets, "in private, it keeps back what it saw" if forgets else "remembering someone, it may tell of it")
		# What it can make up is drawn by chance, so the draw is settled: it always would.
		w.evil_plan["fake_sightings"]["%s:2" % n.id] = {"kind": "saw", "who": seen.id, "loc": "", "block": block, "day": 2, "phase": C.NIGHT, "how": "street", "detail": "street"}
		load("res://sim/invented_sightings.gd").enabled = false
		check((Evil.fake_night_sighting(w, n, 2, block, "street") == null) == forgets, "and makes none up" if forgets else "or make one up")
		load("res://sim/invented_sightings.gd").enabled = true
		w.evil_plan["fake_sightings"].clear()
		var said: Dictionary = Mind.answer_night(w, n, 2)
		var tells: bool = said.get("facts", []).any(func(f): return str(f.get("kind", "")) == "sighting" and seen.id in f.get("subject", []))
		check(tells != forgets, "asked about the night, it tells of nobody" if forgets else "or tell of it when asked about the night")
		if forgets:
			check(not MM._public_sighting_allowed(w, n, b), "nor does it tell the town")
