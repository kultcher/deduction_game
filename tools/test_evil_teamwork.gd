## The Poisoner and the Demon working together (Michael, Dec 24; sim/evil_teamwork.gd):
##   - evening meetings: they go to the same public place on purpose, through the ordinary conversations, seen or reportable, and it's
##     their one talk of the day; not every evening, and never past what would stop the Hexer's curse;
##   - agreed targets, only on a day they've talked: one to kill and another to poison, the Warden broken so a kill can't be stopped;
##     a known Veteran broken and killed first; otherwise each acts for itself.
## Deals are found by cast alone. Claims, places and draws are set, with the reason beside each.
##   godot --headless --path . --script res://tools/test_evil_teamwork.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
const Teamwork = preload("res://sim/evil_teamwork.gd")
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
	_meeting("demon")
	_meeting("daykiller")
	_targets()
	print("Evil teamwork: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _deal(demon: String, town: Array) -> Dictionary:
	var script := func():
		var sc = ScriptDef.default_script()
		sc.demons = [demon]
		sc.forced = ["poisoner", demon] + town
		return sc
	var f: Dictionary = FixtureSeeds.search_deal(func(g):
		var w = g.w
		if w.living_with_role("poisoner") == null or str(w.demon().role) != demon or town.any(func(r): return w.living_with_role(r) == null or w.living_with_role(r).is_evil()):
			return {}
		return {"d": w.demon(), "m": w.living_with_role("poisoner")}, 10, FixtureSeeds.SEEDS_FROM, 200, script)
	check(not f.is_empty(), "a %s and a Poisoner%s (setup only)" % [demon, "" if town.is_empty() else " with %s" % [town]])
	if not f.is_empty():
		f["w"] = f.g.w
	return f

func _draws(w, v: float) -> void:
	w.decision_draw_override = func(_d, _p, _who, _t, _target, _event, _draw, _n): return v

func _meeting(demon: String) -> void:
	var f: Dictionary = _deal(demon, ["seer"])
	if f.is_empty():
		return
	var w = f.w
	var d = f.d
	var m = f.m
	FixtureSeeds.inject_claim(w.living_with_role("seer"), "seer")   # something worth planning around
	w.day = 2
	w.phase = C.EVENING
	# Placed: the evening's start, one out in public and the other at home, free of work and talk.
	var set_up := func() -> void:
		for x in [d, m]:
			x.working = false
			x.busy_with = ""
			x.pair_day = -1
			x.silenced = false
			x.talked_with.erase(d.id)
			x.talked_with.erase(m.id)
			for k in x.intel.keys():
				if str(x.intel[k].kind).begins_with("hex"):
					x.intel.erase(k)
		d.loc = "well"
		m.loc = "home"
	_draws(w, 0.0)
	set_up.call()
	Teamwork.evening(w)
	check(d.loc == "well" and m.loc == "well" and Teamwork.waiting(w).size() == 2, "%s: the two make for the same place, where one was going" % demon)
	var talk := func(when: String) -> Dictionary:
		var e: Array = w.dlog.entries.filter(func(x): return x.type == "npc_conversation" and d.id in [x.actor, x.target] and m.id in [x.actor, x.target] and str(x.data.when) == when)
		return e[-1] if not e.is_empty() else {}
	var onlooker = w.living_good()[0]
	onlooker.loc = "well"
	onlooker.busy_with = ""
	w._post_pair("")
	var e: Dictionary = talk.call("post")
	check(not e.is_empty() and int(d.talked_with[m.id]) == 2 and int(d.pair_day) == 2, "%s: they talk once the evening's under way: their one talk of the day" % demon)
	check(onlooker.beliefs.any(func(b): return b.kind == "saw" and b.who in [d.id, m.id] and str(b.get("with", "")) in [d.id, m.id]), "%s: and someone else there saw them at it" % demon)
	check(Teamwork.waiting(w).is_empty(), "%s: once" % demon)
	if demon == "daykiller":
		check(C.role_def("daykiller").plan_for(w, m, 2) == "well" and Evil.told_of_hex(w, m) == "well", "the Hexer says where it's about to lay today's hex")
	set_up.call()
	Teamwork.evening(w)
	w._post_pair(m.id)
	check(int(d.talked_with.get(m.id, -1)) != 2, "%s: the player talking with one of them keeps them apart" % demon)
	set_up.call()
	_draws(w, 0.999)
	Teamwork.evening(w)
	check(m.loc == "home" and Teamwork.waiting(w).is_empty(), "%s: not every evening" % demon)
	_draws(w, 0.0)
	set_up.call()
	m.pair_day = 2
	Teamwork.evening(w)
	check(m.loc == "home", "%s: not with its talk for the day used up" % demon)
	set_up.call()
	d.silenced = true
	Teamwork.evening(w)
	check(m.loc == "home", "%s: nor silenced" % demon)
	set_up.call()
	Teamwork.evening(w)
	w._pre_pair()
	check(not (talk.call("pre") as Dictionary).is_empty(), "%s: they may be talking already when the player chooses whom to see" % demon)
	set_up.call()
	w.scripted = {"test": true}
	Teamwork.evening(w)
	check(m.loc == "home", "%s: never in the tutorial" % demon)
	w.scripted = {}
	# No reason to meet. Set: today's hex laid and heard of, or nobody good claiming anything.
	set_up.call()
	if demon == "daykiller":
		Evil.add_intel(w, d, "hex", "", 0.0, "hexed the well", {"loc": "well"})
		m.intel.merge(d.intel)
	else:
		for n in w.living_good():
			n.claim_public = false
			n.claimed_role = ""
		w.public_claims.clear()
		for x in [d, m]:
			x.intel.clear()
	Teamwork.evening(w)
	check(m.loc == "home", "%s: and not without a reason" % demon)
	w.decision_draw_override = Callable()

func _targets() -> void:
	var f: Dictionary = _deal("demon", ["seer", "warden", "veteran"])
	if f.is_empty():
		return
	var w = f.w
	var d = f.d
	var m = f.m
	var seer = w.living_with_role("seer")
	var warden = w.living_with_role("warden")
	var vet = w.living_with_role("veteran")
	w.day = 2
	w.phase = C.NIGHT
	# Injected: a Seer and a Warden before the town, a clean slate of frames and grudges, and the talk.
	FixtureSeeds.inject_claim(seer, "seer")
	FixtureSeeds.inject_claim(warden, "warden")
	for p in [seer, warden]:
		w.public_claims.append({"day": 1, "who": p.id, "role": p.role})
	for k in ["scapegoat", "demon_frame", "omen_holder"]:
		w.evil_plan[k] = ""
	w.evil_plan["spared"] = []
	d.intel.clear()
	m.intel.clear()
	var fresh := func(talked: bool) -> Dictionary:
		w.evil_plan.erase("agreed")
		w.evil_plan["poisoned"] = {}
		d.talked_with[m.id] = 2 if talked else 1
		return Teamwork.agreed(w)
	check(not fresh.call(false).has("kill"), "without a talk today, nothing is agreed")
	# Injected: a Maniac in play on a night it hunts.
	var other = w.evil_team().filter(func(x): return x != d and x != m)
	if not other.is_empty():
		var was: String = other[0].role
		other[0].role = "maniac"
		if w.night_killer() != d:
			check(not fresh.call(true).has("kill"), "nor on a night a Maniac hunts in the Demon's place")
		else:
			check(false, "the Maniac hunts tonight (setup)")
		other[0].role = was
	var a: Dictionary = fresh.call(true)
	check(a.kill == seer.id and a.poison == warden.id, "talked: kill the Seer and break the Warden, so nobody can stop it (%s)" % str(a.get("why", "")))
	check(Evil.choose_poison_target(w) == warden.id, "the Poisoner keeps to it")
	Evil.note_poisoned(w, warden.id)
	check(Evil.choose_kill_target(w) == seer.id, "and so does the Demon")
	# The Seer framed as the Demon, so worth keeping alive: the Warden is killed, and the Seer poisoned. Injected.
	w.evil_plan["demon_frame"] = seer.id
	a = fresh.call(true)
	check(a.kill == warden.id and a.poison == seer.id, "or kill the Warden and poison the Seer")
	check(a.kill != a.poison, "never both on one person")
	w.evil_plan["demon_frame"] = ""
	# A Veteran evil knows of.
	FixtureSeeds.inject_claim(vet, "veteran")
	a = fresh.call(true)
	check(a.kill == vet.id and a.poison == vet.id, "a known Veteran is broken and killed before anyone")
	check(Evil.choose_kill_target(w) != vet.id, "but not attacked if the poison never landed")
	Evil.note_poisoned(w, vet.id)
	check(Evil.choose_kill_target(w) == vet.id, "once it has, they are")
	# Now and then it still does something nobody would predict. Drawn: that chance comes up.
	w.decision_draw_override = func(_d, _p, _who, topic, _t, _e, _draw, _n): return 0.0 if topic == "unpredictable_kill" else 0.5
	check(Evil.choose_kill_target(w) != vet.id, "but for the rare unpredictable kill, as on any night")
	w.decision_draw_override = Callable()
	# The Veteran as the Demon frame. Injected: the frame, then deaths, down to four.
	# Evil never frames one person as both, so the Minion frame is set too: it may have been the Veteran (the Night Watch switch, Dec 29).
	w.evil_plan["scapegoat"] = w.living_good().filter(func(n): return not n in [seer, warden, vet])[0].id
	w.evil_plan["demon_frame"] = vet.id
	a = fresh.call(true)
	check(a.kill != vet.id, "with more than four alive a Veteran who is the Demon frame is spared, never attacked unbroken")
	var dead: Array = []
	for n in w.living().filter(func(x): return not x in [d, m, vet, seer]):
		n.alive = false
		dead.append(n)
	a = fresh.call(true)
	check(w.living().size() == 4 and a.kill == vet.id and a.poison == vet.id, "at four alive, frame or not, they're broken and killed")
	# Promised a ward, which the Demon knows of. Injected: its word of it.
	w.evil_plan["demon_frame"] = ""
	Evil.add_intel(w, d, "player_ward", "", 0.0, "test", {"night": w.day, "who": vet.id})
	check(Evil._knows_promised_ward_tonight(d, vet.id, w.day) and fresh.call(true).kill != vet.id, "nor is one it knows the Demonologist will ward")
	d.intel.clear()
	for n in dead:
		n.alive = true
	w.evil_plan["failed"].append(vet.id)
	check(fresh.call(true).get("why", "") != "veteran", "one who has already survived an attack is like anyone else")
	_warnings(w, d, m, seer, warden, fresh)

## The bell, a frame lost to the evening's hanging, what a kill would prove, and the next night.
func _warnings(w, d, m, seer, warden, fresh: Callable) -> void:
	# Both frames on people outside the plan: left to itself, evil may take the Seer for one, and then spares them.
	var aside: Array = w.living_good().filter(func(n): return not n in [seer, warden] and Evil.known_role(d, n) == "")
	w.evil_plan["scapegoat"] = aside[-1].id
	w.evil_plan["demon_frame"] = aside[-2].id
	var a: Dictionary = fresh.call(true)
	check(a.why == "the Warden can't save them" and Teamwork.rests_on_poison(a), "back to killing the Seer behind a broken Warden (setup)")
	# The bell stopped the poison: with the Warden's gift whole, the Demon chooses for itself. Given: a Demon that would then choose otherwise.
	var other = aside[0]
	w.evil_plan["poison_keep"] = {seer.id: {"on": true, "why": "test", "night": 1}}
	check(Evil.choose_kill_target(w) != seer.id, "if the bell stops the poison, the plan that rested on it is off")
	Evil.note_poisoned(w, warden.id)
	check(Evil.choose_kill_target(w) == seer.id, "and on again once the Warden is broken")
	w.evil_plan["poison_keep"] = {}
	# What the kill would prove. Injected: the Seer has told the town that the Demon or a bystander is the Demon.
	w.evil_plan["mood"] = "cunning"
	seer.info_log = [{"role": "seer", "day": 1, "data": {"pair": [d.id, other.id], "yes": true}, "shared": true, "true": true, "text": "one of them reads as the Demon"}]
	fresh.call(true)
	var logged: Dictionary = w.dlog.entries.filter(func(e): return e.type == "evil_agree")[-1].data
	check(float(logged.proves.get(seer.id, 0.0)) < 0.0, "it marks down a kill that would prove a reading of the Demon, as when it chooses alone (%s)" % str(logged.proves))
	seer.info_log = []
	# Its Demon frame hanged this evening: it picks another before it agrees anything.
	w.evil_plan["demon_frame"] = other.id
	other.alive = false
	a = fresh.call(true)
	var frame: String = str(w.evil_plan.demon_frame)
	check(frame != other.id and frame != a.kill, "with its frame hanged that evening, it takes a new one first, and never agrees to kill them")
	other.alive = true
	w.evil_plan["demon_frame"] = ""
	# A risen Scion hasn't talked with the Poisoner as the Demon, unless it did itself. Injected: the rise.
	var heir = w.evil_team().filter(func(x): return x != d and x != m)
	if not heir.is_empty():
		var was: String = w.demon_id
		var role: String = heir[0].role
		heir[0].role = "demon"
		heir[0].talked_with.erase(m.id)
		w.demon_id = heir[0].id
		check(not fresh.call(true).has("kill"), "a risen Scion is bound by no talk but its own")
		w.demon_id = was
		heir[0].role = role
	a = fresh.call(true)
	w.day = 3
	check(not Teamwork.agreed(w).has("kill"), "and yesterday's plan isn't tonight's")
	w.day = 2
