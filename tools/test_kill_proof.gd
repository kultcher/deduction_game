## The Demon weighs what a kill would prove (Michael, Dec 10; playtest 73881, note 8): the town
## trusts a murdered soul's readings, so a death that makes evil look guiltier is marked down
## (Evil._weigh_kill_proof). Also prints what the weighing costs a night, in a played game.
##   godot --headless --path . --script res://tools/test_kill_proof.gd
extends SceneTree

const Evil = preload("res://sim/evil.gd")
const Tuning = preload("res://sim/tuning.gd")
const FabricationCheck = preload("res://sim/fabrication_check.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_proof()
	_cost()
	print("Kill proof: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## A fresh deal with a Seer and a Lamplighter in it, both good and out, on day 2. The Seer has told
## the town that one of the Demon and a bystander is the Demon; the Lamplighter has told a count.
func _town() -> Dictionary:
	var s: Dictionary = FixtureSeeds.search_deal(func(g):
		var w = g.w
		var seer = w.living_with_role("seer")
		var lamp = w.living_with_role("lamplighter")
		if seer == null or lamp == null or seer.is_evil() or lamp.is_evil() or w.minion() == null:
			return {}
		return {"w": w, "seer": seer, "lamp": lamp}, 10)
	if s.is_empty():
		return s
	var w = s.w
	w.day = 2
	for p in w.npcs:
		p.info_log = []
	FixtureSeeds.inject_claim(s.seer, "seer")
	FixtureSeeds.inject_claim(s.lamp, "lamplighter")
	s["other"] = w.living_good().filter(func(x): return x != s.seer and x != s.lamp)[0]
	return s


func _speak(s: Dictionary) -> void:
	s.seer.info_log = [{"role": "seer", "day": 1, "data": {"pair": [s.w.demon().id, s.other.id], "yes": true}, "shared": true, "true": true, "text": "one of them reads as the Demon"}]
	s.lamp.info_log = [{"role": "lamplighter", "day": 1, "data": {"count": 2}, "shared": true, "true": true, "text": "two others were out"}]


func _scores(s: Dictionary, lead: float) -> Dictionary:
	return {s.seer.id: {"total": 4.0 + lead, "parts": {}}, s.lamp.id: {"total": 4.0, "parts": {}}}


func _proof() -> void:
	var s: Dictionary = _town()
	check(not s.is_empty(), "a deal with a good Seer and a good Lamplighter")
	if s.is_empty():
		return
	var w = s.w
	w.evil_plan["mood"] = "cunning"
	var quiet: Dictionary = _scores(s, 0.2)
	check(Evil._weigh_kill_proof(w, quiet, {}, s.seer.id) == s.seer.id and quiet[s.seer.id].parts.is_empty(), "nothing shared, nothing to prove")
	_speak(s)
	var team: Array = w.evil_team().map(func(m): return m.id)
	var cards: Array = FabricationCheck.public_cards(w)
	var log_before: int = w.public_log.size()
	var by_seer: Dictionary = FabricationCheck.after_death(w, s.seer.id, cards, team)
	var by_lamp: Dictionary = FabricationCheck.after_death(w, s.lamp.id, cards, team)
	print("the town's chance that the Demon is evil: %.3f if the Seer dies, %.3f if the Lamplighter does" % [by_seer[w.demon_id], by_lamp[w.demon_id]])
	# A Seer nobody disputes is mostly believed already, so its murder adds little: 0.384 against
	# 0.368 on CI. Enough to be no rounding error, and to mark it down below.
	check(by_seer[w.demon_id] > by_lamp[w.demon_id] + 0.005, "the Seer's murder makes its reading of the Demon count for more")
	check(w.public_log.size() == log_before and s.seer.alive, "supposing a death changes nothing in the town")
	var cunning: Dictionary = _scores(s, 0.2)
	var pick: String = Evil._weigh_kill_proof(w, cunning, {}, s.seer.id)
	var off: float = float(cunning[s.seer.id].parts.get("what_it_proves", 0.0))
	check(off < 0.0 and off >= -Tuning.Evil.KILL_PROOF_MAX and cunning[s.lamp.id].parts.is_empty(), "the Seer's death is marked down, the kinder one isn't (%.2f)" % off)
	check(pick == (s.lamp.id if -off > 0.2 else s.seer.id), "and the choice follows the new totals (%s)" % pick)
	var third: Dictionary = _scores(s, 0.2)
	third[s.other.id] = {"total": 4.2 - Tuning.Evil.KILL_PROOF_MAX - 0.5, "parts": {}}
	Evil._weigh_kill_proof(w, third, {}, s.seer.id)
	check(third[s.other.id].parts.is_empty() and float(third[s.seer.id].parts.get("what_it_proves", 0.0)) == off and third[s.lamp.id].parts.is_empty(), "a third target out of reach is no yardstick for the first two")
	w.evil_plan["mood"] = "hungry"
	var hungry: Dictionary = _scores(s, 0.2)
	Evil._weigh_kill_proof(w, hungry, {}, s.seer.id)
	check(absf(float(hungry[s.seer.id].parts.get("what_it_proves", 0.0)) - off * Tuning.Evil.KILL_PROOF_HEEDLESS) < 0.011, "a hungry Demon weighs it by half")
	w.evil_plan["mood"] = "cunning"
	var far: Dictionary = _scores(s, Tuning.Evil.KILL_PROOF_MAX + 0.5)
	check(Evil._weigh_kill_proof(w, far, {}, s.seer.id) == s.seer.id and far[s.seer.id].parts.is_empty(), "a lead it couldn't close isn't judged at all")


## What it costs: the weighing alone on the third day of a played game, with the solver's caches
## cleared first. Printed, not checked: CI's machines vary. One game, since playing to day 3 is slow;
## three on CI (PR #917) took 140 to 240 ms.
func _cost() -> void:
	var caches = load("res://workshop/caches.gd")
	var games: int = 0
	var weighed: int = 0
	var worst: float = 0.0
	var total: float = 0.0
	for seed_v in range(FixtureSeeds.SEEDS_FROM, FixtureSeeds.SEEDS_FROM + 4):
		var g = FixtureSeeds.play_to_meeting(seed_v, 3, 10)
		if g == null:
			continue
		games += 1
		var w = g.w
		var goods: Array = w.living_good()
		if goods.size() < 3:
			continue
		# Level scores, so all three deaths are always judged: the most it can cost.
		var scores: Dictionary = {}
		for n in goods:
			scores[n.id] = {"total": 1.0, "parts": {}}
		caches.clear_all()
		var t0: int = Time.get_ticks_usec()
		Evil._weigh_kill_proof(w, scores, {}, goods[0].id)
		var ms: float = float(Time.get_ticks_usec() - t0) / 1000.0
		if FabricationCheck.public_cards(w).is_empty():
			continue
		weighed += 1
		total += ms
		worst = maxf(worst, ms)
		print("  seed %d, day %d, %d readings shared: %.1f ms; marked down %s" % [seed_v, w.day, FabricationCheck.public_cards(w).size(), ms,
			str(scores.values().map(func(x): return x.parts.get("what_it_proves", 0.0)).filter(func(x): return x != 0.0))])
		break
	print("cost of weighing three deaths from cold: %.1f ms a night on average, %.1f at worst (%d games of %d)" % [total / maxf(1.0, weighed), worst, weighed, games])
	check(weighed > 0, "some played games had readings to weigh")
