## Blending in versus disruption in the teammate bluffs (Michael, Nov 18, on #264):
## - Rumormonger: now and then implies two good townsfolk may be Delusional; otherwise it
##   covers a teammate.
## - Clerk: a Scion or Demon may blend in by "confirming" an early good claimer, changing its
##   still-untold reading; a reading already told stays the cover.
## (The Martyr's bluff is now its declaration, test_martyr_declare: docs/design/martyr_rework.md.)
## - Gravedigger: a Minion leans toward disruption (covering a hanged teammate's claim), a
##   Demon or Scion toward blending in on its first reading (naming the teammate's true role).
## - Confessor: a Minion mostly vouches for its Demon, and now and then blends in (Michael, Dec 24);
##   a Demon or Scion mostly vouches for a trusted good soul; nobody twice.
extends SceneTree
const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
const Registry = preload("res://sim/role_registry.gd")
const Mind = preload("res://sim/mind.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _init() -> void:
	_rumormonger()
	_clerk()
	_gravedigger()
	_confessor()
	print("Bluff blend: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _world(seed: int):
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(seed, 10)
	return g.w

func _minion(w):
	for m in w.evil_team():
		if m.id != w.demon_id and m.role != "scion":
			return m
	return null

func _rumormonger() -> void:
	var two_good: int = 0
	var cover: int = 0
	var ran: int = 0
	for sd in range(80):
		var w = _world(9800 + sd)
		if not ("delusional" in w.case_script.secrets):
			continue
		w.day = 0
		var n = w.evil_team()[0]
		var mate = Evil.mate(w, n)
		if mate == null:
			continue
		var s: String = str(w.evil_plan.get("scapegoat", ""))
		var gen: Dictionary = Registry.get_def("rumormonger").generate_bluff_reading(w, n, w.evil_plan, s, mate, [])
		if gen.is_empty():
			continue
		ran += 1
		var pair: Array = gen["entry"]["data"]["pair"]
		if pair.all(func(x): return not w.by_id[x].is_evil()) and gen["entry"]["data"]["secret"] == "delusional":
			two_good += 1
		elif mate.id in pair:
			cover += 1
	print("  Rumormonger: %d cases; two good souls as Delusional %d, a teammate covered %d" % [ran, two_good, cover])
	_check(ran >= 40, "enough cases (%d)" % ran)
	_check(two_good + cover == ran, "every made-up Rumormonger reading is one or the other")
	_check(two_good >= ran / 6 and two_good <= ran / 2, "two good souls as Delusional about a third of the time (%d of %d)" % [two_good, ran])

func _clerk() -> void:
	# A Demon bluffing Clerk that chose to blend: its untold reading confirms an early good
	# claimer next morning; told already, it stays the cover.
	for told in [false, true]:
		var w = _world(9901)
		w.day = 0
		var d = w.by_id[w.demon_id]
		var mate = Evil.mate(w, d)
		w.evil_plan["bluffs"][d.id] = "clerk"
		var entry: Dictionary = {"role": "clerk", "day": 0, "fake": true, "shared": told, "true": false,
			"data": {"pair": [mate.id if mate != null else d.id, w.living_good()[0].id], "role": "seer"}, "text": "cover", "why": "evil fabrication: cover"}
		d.info_log = [entry]
		var before: Dictionary = entry.duplicate(true)
		d.shadow = null
		Mind._shadow_own_info(w, d)
		w.evil_plan["clerk_blend_" + d.id] = true
		var g = w.living_good()[1]
		g.claimed_role = g.role
		g.claim_public = true
		w.public_claims.append({"day": 1, "who": g.id, "role": g.role})
		w.day = 2
		Evil.blend_clerk_readings(w)
		var now: Dictionary = d.info_log[0]
		if told:
			_check(now["text"] == "cover", "a Clerk reading already told stays the cover it was")
		else:
			_check(g.id in now["data"]["pair"] and now["data"]["role"] == g.role, "an untold one now confirms %s's claim to be the %s (%s)" % [g.name, g.role, now["text"]])
			_check(d.shadow != null, "the Demon has a shadow to follow the reading (Steward Nov 19 silent skip)")
			if d.shadow != null:
				var sh_clerk: Array = d.shadow.info_log.filter(func(x): return x.get("fake", false) and x.get("role", "") == "clerk")
				_check(sh_clerk.size() == 1 and sh_clerk[0]["data"] == now["data"], "its shadow takes the reading it will claim, not the cover (Codex on #269)")
				_check(not d.shadow.ledger.has(Mind.info_eid(d.id, before)) and d.shadow.ledger.has(Mind.info_eid(d.id, now)), "and the shadow's evidence follows it")
	# Only a Scion or Demon blends.
	var blenders: int = 0
	var minion_blends: int = 0
	var minions: int = 0
	for sd in range(60):
		var w = _world(9900 + sd)
		w.day = 0
		var m = _minion(w)
		var d = w.by_id[w.demon_id]
		for who in [m, d]:
			if who == null:
				continue
			var mate = Evil.mate(w, who)
			Registry.get_def("clerk").generate_bluff_reading(w, who, w.evil_plan, "", mate if mate != null else who, [])
		if m != null:
			minions += 1
		if m != null and w.evil_plan.get("clerk_blend_" + m.id, false):
			minion_blends += 1
		if w.evil_plan.get("clerk_blend_" + d.id, false):
			blenders += 1
	print("  Clerk: in 60 deals the Demon chose to blend %d times, a Minion %d" % [blenders, minion_blends])
	_check(minions > 0 and minion_blends == 0, "a Minion bluffing Clerk always covers a teammate (%d deals with a Minion)" % minions)
	_check(blenders >= 10 and blenders <= 32, "a Demon bluffing Clerk blends about a third of the time (%d of 60)" % blenders)

## How often a hanged-teammate Gravedigger reading names the teammate's true role.
func _gd_true_role(blender: bool) -> Array:
	var named_true: int = 0
	var ran: int = 0
	for sd in range(60):
		var w = _world(9950 + sd)
		var m = _minion(w)
		if m == null:
			continue
		var n = w.by_id[w.demon_id] if blender else m
		var dead = m if blender else w.by_id[w.demon_id]
		if dead == n:
			continue
		w.day = 2
		w.executed_today = dead.id
		w.evil_plan["bluffs"][dead.id] = w.evil_plan["bluffs"].get(dead.id, "clerk")
		n.info_log = []
		var gen: Dictionary = Registry.get_def("gravedigger").generate_bluff_reading(w, n, w.evil_plan, "", dead, [])
		if gen.is_empty():
			continue
		ran += 1
		if str(gen["entry"]["data"]["role"]) == dead.role:
			named_true += 1
	return [named_true, ran]

func _gravedigger() -> void:
	var minion: Array = _gd_true_role(false)
	var demon: Array = _gd_true_role(true)
	print("  Gravedigger, a hanged teammate: a Minion named its true role %d of %d; the Demon %d of %d" % [minion[0], minion[1], demon[0], demon[1]])
	_check(minion[1] >= 40 and demon[1] >= 40, "enough cases")
	_check(minion[0] < demon[0], "a Demon blends in more often than a Minion on its first reading")
	_check(minion[0] <= minion[1] / 2, "a Minion mostly covers the teammate (%d of %d named the true role)" % minion)
	_check(demon[0] >= demon[1] / 2, "a Demon mostly names the teammate's true role (%d of %d)" % demon)

func _confessor() -> void:
	var w = _world(9903)
	w.day = 2
	var m = _minion(w)
	var d = w.by_id[w.demon_id]
	# It has vouched for its Demon already (its usual first reading; the rates are below).
	m.info_log.append({"role": "confessor", "day": 1, "fake": true, "data": {"target": d.id, "good": true}, "text": "test"})
	var second: Dictionary = Registry.get_def("confessor").generate_bluff_reading(w, m, w.evil_plan, "", Evil.mate(w, m), [])
	_check(str(second["entry"]["data"].get("target", "")) != d.id, "but not night after night")
	# Over many nights, nobody twice, the fallbacks included (Codex on #269); a forgotten visit
	# once nobody is left.
	var seen: Array = []
	var repeats: int = 0
	for night in range(12):
		var gen: Dictionary = Registry.get_def("confessor").generate_bluff_reading(w, m, w.evil_plan, "", Evil.mate(w, m), [])
		var ne: Dictionary = gen["entry"]
		var t: String = str(ne["data"].get("target", ""))
		if t != "":
			if t in seen:
				repeats += 1
			seen.append(t)
		ne["role"] = "confessor"
		ne["fake"] = true
		m.info_log.append(ne)
	_check(repeats == 0, "twelve nights of a bluffing Confessor name nobody twice (%d repeats, %d named)" % [repeats, seen.size()])
	# First readings over a fixed cohort of 40 deals, a Minion's and then the Demon's in each. About 35 in
	# 100 of a Minion's blend in (Tuning.Evil.BLUFF_BLEND_PROB): 5 to 23 of 40 is three standard deviations.
	var trusted: int = 0
	var ran: int = 0
	var cleared: int = 0
	var blended: int = 0
	for sd in range(40):
		var w2 = _world(9700 + sd)
		w2.day = 2
		var m2 = _minion(w2)
		var g2: Dictionary = Registry.get_def("confessor").generate_bluff_reading(w2, m2, w2.evil_plan, "", Evil.mate(w2, m2), [])
		var t2: String = str(g2["entry"]["data"].get("target", ""))
		if t2 == w2.demon_id:
			cleared += 1
		elif t2 != "" and not w2.by_id[t2].is_evil():
			blended += 1
		var d2 = w2.by_id[w2.demon_id]
		var gen: Dictionary = Registry.get_def("confessor").generate_bluff_reading(w2, d2, w2.evil_plan, "", Evil.mate(w2, d2), [])
		if gen.is_empty():
			continue
		ran += 1
		var t: String = str(gen["entry"]["data"].get("target", ""))
		if t != "" and not w2.by_id[t].is_evil():
			trusted += 1
	print("  Confessor: a Minion's first reading cleared its Demon %d of 40 times, a good soul %d" % [cleared, blended])
	_check(cleared + blended == 40, "a Minion's first reading clears its Demon or a trusted good soul (%d of 40)" % (cleared + blended))
	_check(blended >= 5 and blended <= 23, "it blends in about one time in three (%d of 40)" % blended)
	print("  Confessor: the Demon vouched for a good soul %d of %d times" % [trusted, ran])
	_check(ran > 0 and trusted >= ran / 2, "a Demon bluffing Confessor mostly vouches for a good soul (%d of %d)" % [trusted, ran])
