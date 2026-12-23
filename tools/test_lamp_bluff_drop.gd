## Evil drops a planned Lamplighter bluff once it learns a Night Watch is in play (Michael, Dec 22;
## sim/lamp_bluff.gd). Deals are found by setup alone: a script game with a real Night Watch (or a
## real Clerk beside one), and a living Minion that has claimed nothing. The bluff and evil's spare
## list are set by hand, because evil's bluffs are dealt from gifts not in play and a natural
## Lamplighter bluff beside a Night Watch is rare.
##   godot --headless --path . --script res://tools/test_lamp_bluff_drop.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Evil = preload("res://sim/evil.gd")
const Lamp = preload("res://sim/lamp_bluff.gd")
const Social = preload("res://sim/social.gd")
const C = preload("res://sim/content.gd")

var checks := 0
var fails := 0
var found := {}  # the seed found for each deal


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)


## A fresh day-1 10-soul game with every gift of `needs` really held by a good soul, `need_script`
## on the script, and neither gift public yet. The Minion plans the Lamplighter; evil's list is `spares`.
func _deal(needs: Array, spares: Array) -> Dictionary:
	# A deal already found for the same needs is dealt again rather than searched for again.
	var key: String = str([needs, spares])
	var seeds: Array = [found[key]] if found.has(key) else range(Seeds.SEEDS_FROM, Seeds.SEEDS_FROM + 400)
	for seed_v in seeds:
		var g = Game.new()
		g.detailed_logging = false
		g.new_case(seed_v, 10)
		var w = g.w
		var held: Array = w.living_good().map(func(n): return str(n.role))
		if needs.any(func(r): return not r in held) or "lamplighter" in held:
			continue
		var m = w.minion()
		if m == null or m.turned or str(m.claimed_role) != "" or spares.any(func(r): return r in held or r in w.evil_plan["bluffs"].values()):
			continue
		found[key] = seed_v
		w.day = 1
		for x in w.evil_team():
			x.intel = {}
			x.known_claims = {}
			x.hearsay = []
			x.info_log = x.info_log.filter(func(e): return not e.get("fake", false))
			if str(w.evil_plan["bluffs"].get(x.id, "")) in ["lamplighter", "nightwatch"] + spares:
				w.evil_plan["bluffs"][x.id] = "seer"
		w.evil_plan["bluffs"][m.id] = "lamplighter"
		w.bluffs = ["lamplighter"] + spares
		return {"g": g, "w": w, "m": m}
	return {}


func _holder(w, role: String):
	return w.living_good().filter(func(n): return n.role == role)[0]


func _bluff(t: Dictionary) -> String:
	return str(t.w.evil_plan["bluffs"][t.m.id])


## The Clerk's own kind of reading, naming the Night Watch as one of two.
func _clerk_reading(w, clerk, watch) -> Dictionary:
	var other = w.living_good().filter(func(n): return n != clerk and n != watch)[0]
	return {"day": 0, "phase": C.NIGHT, "role": "clerk", "data": {"pair": [watch.id, other.id], "role": "nightwatch"},
		"true": true, "text": "I learned that one of %s is the Night Watch" % w._names([watch.id, other.id])}


func _init() -> void:
	_nothing_known()
	_claims()
	_readings()
	_spares()
	_committed()
	_off_the_reveal()
	_guesses()
	print("Lamplighter bluff drop: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _nothing_known() -> void:
	var t: Dictionary = _deal(["nightwatch"], ["dowser"])
	check(not t.is_empty(), "a deal with a real Night Watch (setup only)")
	if t.is_empty():
		return
	check(not Lamp.drop(t.w, t.m) and _bluff(t) == "lamplighter", "with no word of a Night Watch it keeps the Lamplighter, though one is in play")


func _claims() -> void:
	var t: Dictionary = _deal(["nightwatch"], ["dowser"])
	var watch = _holder(t.w, "nightwatch")
	Evil.intel_from_share(t.w, t.m, watch, {"kind": "role_claim", "about": watch.id, "from": watch.id, "role": "nightwatch", "key": "role_claim:" + watch.id})
	check(_bluff(t) == "dowser", "told of the gift in private, it drops the Lamplighter at once")
	t = _deal(["nightwatch"], ["dowser"])
	watch = _holder(t.w, "nightwatch")
	t.w.public_claims.append({"day": 1, "who": watch.id, "role": "nightwatch"})
	check(Lamp.drop(t.w, t.m) and _bluff(t) == "dowser", "a public claim does it too")
	# A teammate's Night Watch bluff is no such sign: evil knows it's false.
	t = _deal(["nightwatch"], ["dowser"])
	t.w.public_claims.append({"day": 1, "who": t.w.demon_id, "role": "nightwatch"})
	check(not Lamp.drop(t.w, t.m), "a teammate's Night Watch claim doesn't")


func _readings() -> void:
	var t: Dictionary = _deal(["nightwatch", "clerk"], ["dowser"])
	check(not t.is_empty(), "a deal with a real Night Watch and a real Clerk (setup only)")
	if t.is_empty():
		return
	var clerk = _holder(t.w, "clerk")
	var watch = _holder(t.w, "nightwatch")
	var e: Dictionary = _clerk_reading(t.w, clerk, watch)
	Evil.intel_from_share(t.w, t.m, clerk, {"kind": "reading", "entry": e, "about": "", "from": clerk.id, "key": "k"})
	check(_bluff(t) == "dowser", "a Clerk's reading naming two people is enough")
	# Passed on by someone else, so its source is hidden: a rumour of one.
	t = _deal(["nightwatch", "clerk"], ["dowser"])
	clerk = _holder(t.w, "clerk")
	watch = _holder(t.w, "nightwatch")
	e = _clerk_reading(t.w, clerk, watch)
	var teller = t.w.living_good().filter(func(n): return n != clerk and n != watch)[0]
	Evil.intel_from_share(t.w, t.m, teller, {"kind": "reading", "entry": e, "about": "", "from": clerk.id, "key": "k", "relay": true})
	check(_bluff(t) == "dowser", "so is one passed on")
	# Told to the town.
	t = _deal(["nightwatch", "clerk"], ["dowser"])
	clerk = _holder(t.w, "clerk")
	e = _clerk_reading(t.w, clerk, _holder(t.w, "nightwatch"))
	clerk.info_log = [e]
	check(not Lamp.drop(t.w, t.m), "a Clerk's reading it hasn't heard isn't")
	Evil.note_told_town(t.w, clerk.id, e)
	check(Lamp.drop(t.w, t.m), "once told to the town, it is")
	# One its own Poisoner broke may name anything.
	t = _deal(["nightwatch", "clerk"], ["dowser"])
	clerk = _holder(t.w, "clerk")
	e = _clerk_reading(t.w, clerk, _holder(t.w, "nightwatch"))
	t.w.evil_plan["poisoned"] = {clerk.id: [0]}
	e.erase("phase")
	Evil.intel_from_share(t.w, t.m, clerk, {"kind": "reading", "entry": e, "about": "", "from": clerk.id, "key": "k"})
	check(_bluff(t) == "lamplighter", "a Clerk's reading evil broke isn't")
	e = e.duplicate(true)
	e["fake"] = true
	t.w.evil_plan["poisoned"] = {}
	Evil.intel_from_share(t.w, t.m, clerk, {"kind": "reading", "entry": e, "about": "", "from": clerk.id, "key": "k2"})
	check(not t.m.intel.values().any(func(it): return str(it.kind) == "heard_reading" and Lamp._shows(t.w, clerk.id, it.entry, "nightwatch") and it.entry.get("fake", false)), "nor one evil made up")


func _spares() -> void:
	for order in [["medium", "dowser"], ["dowser", "medium"]]:
		var t: Dictionary = _deal(["nightwatch"], order)
		if t.is_empty():
			check(false, "a deal for spares %s (setup only)" % str(order))
			continue
		t.w.public_claims.append({"day": 1, "who": _holder(t.w, "nightwatch").id, "role": "nightwatch"})
		Lamp.drop(t.w, t.m)
		check(_bluff(t) == "dowser", "of spares %s it takes the one that stays home" % str(order))
	var t2: Dictionary = _deal(["nightwatch"], ["medium", "confessor"])
	check(not t2.is_empty(), "a deal with only walking spares (setup only)")
	if not t2.is_empty():
		t2.w.public_claims.append({"day": 1, "who": _holder(t2.w, "nightwatch").id, "role": "nightwatch"})
		Lamp.drop(t2.w, t2.m)
		check(_bluff(t2) == "medium", "when all of them walk, it takes the next on its list")


func _committed() -> void:
	var t: Dictionary = _deal(["nightwatch"], ["dowser"])
	t.w.public_claims.append({"day": 1, "who": _holder(t.w, "nightwatch").id, "role": "nightwatch"})
	var friend = t.w.living_good()[0]
	friend.known_claims[t.m.id] = {"role": "lamplighter", "readings": [], "via": t.m.id}
	check(not Lamp.drop(t.w, t.m), "having told someone it's the Lamplighter, it stays with it")
	friend.known_claims.erase(t.m.id)
	t.m.told_to["%s|reading:0:lamplighter" % friend.id] = true
	check(not Lamp.drop(t.w, t.m), "or having told a count")
	t.m.told_to.erase("%s|reading:0:lamplighter" % friend.id)
	t.m.claimed_role = "lamplighter"
	check(not Lamp.drop(t.w, t.m), "or having told the Demonologist")
	t.m.claimed_role = ""
	t.w.evil_plan["bluffs"][t.m.id] = "sexton"
	check(not Lamp.drop(t.w, t.m), "the Sexton isn't covered")


## A count it had made up goes with the bluff: it's off the end-of-case list of lies told, and kept in the log
## under its own name (Bailiff, Dec 23: main's nightly found one listed). The count is made by the night's own step.
func _off_the_reveal() -> void:
	var t: Dictionary = _deal(["nightwatch"], ["dowser"])
	Evil.make_fake_info(t.w)
	var listed: Callable = func(kind): return t.w.dlog.entries.filter(func(e): return e["type"] == kind and e["actor"] == t.m.id and str(e["data"].get("role", "")) == "lamplighter")
	var made: Array = t.m.info_log.filter(func(e): return e.get("fake", false) and str(e.get("role", "")) == "lamplighter")
	check(made.size() == 1 and listed.call("fake_info").size() == 1, "it has made up a count, on the list for the reveal")
	var text: String = str(made[0].get("text", "")) if not made.is_empty() else "?"
	t.w.public_claims.append({"day": 1, "who": _holder(t.w, "nightwatch").id, "role": "nightwatch"})
	check(Lamp.drop(t.w, t.m), "then it drops the Lamplighter")
	check(listed.call("fake_info").is_empty() and listed.call("fake_info_dropped").size() == 1, "nobody heard the count, so it's off the list, and still in the log")
	check(not text in load("res://game/game_screens.gd")._lies(t.g), "and the reveal doesn't show it")


func _guesses() -> void:
	var t: Dictionary = _deal(["nightwatch"], [])
	var w = t.w
	var watch = _holder(w, "nightwatch")
	w.public_claims.append({"day": 1, "who": watch.id, "role": "nightwatch"})
	# Everyone good but the last two has claimed: what's left to guess from is the rest of the script.
	var goods: Array = w.living_good().filter(func(n): return n != watch)
	for n in goods.slice(0, -2):
		w.public_claims.append({"day": 1, "who": n.id, "role": n.role})
	var claimed: Array = w.public_claims.map(func(pc): return str(pc.role))
	var team: Array = w.evil_plan["bluffs"].values()
	check(Lamp.drop(w, t.m), "with no spare it still drops the Lamplighter")
	var got: String = _bluff(t)
	check(got in w.case_script.town and not got in claimed and not got in team, "for a gift on the script nobody it knows of holds (%s)" % got)
	var free: Array = w.case_script.town.filter(func(r): return not r in claimed and not r in team and not r in ["lamplighter", "nightwatch"] and C.ROLES[r].align == "good")
	check(not Evil._walks(got) or free.all(func(r): return Evil._walks(r)), "one that stays home at night when there is one")
	# A family someone hinted at goes last.
	w.evil_plan["bluffs"][t.m.id] = "lamplighter"
	var at_home: Array = free.filter(func(r): return not Evil._walks(r))
	var pkg: String = ""
	for p in C.HINT_PACKAGES:
		var inside: Array = at_home.filter(func(r): return r in C.HINT_PACKAGES[p]["roles"])
		if not inside.is_empty() and inside.size() < at_home.size():
			pkg = p
			break
	check(pkg != "", "a gift family covering some of what's left (setup only)")
	if pkg != "":
		Social._deliver(w, goods[-1], t.m, {"kind": "role_hint", "about": goods[-1].id, "from": goods[-1].id, "package": pkg, "key": "role_hint:" + goods[-1].id})
		var seen: Dictionary = {}
		for i in range(12):
			w.decision_draw_override = func(_d, _p, _who, topic, _t, _e, draw, size): return i % size if topic == "lamp_bluff_guess" else draw
			seen[Lamp.guess(w, t.m, false)] = true
		check(seen.keys().all(func(r): return not r in C.HINT_PACKAGES[pkg]["roles"]), "gifts of a family someone hinted at are left for last (%s, hinted %s)" % [str(seen.keys()), pkg])
