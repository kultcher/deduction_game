## A faked quiet night (Michael, Dec 20 and 22; smarter evil 3.4; Evil.fake_quiet_target):
##   - behind an evil soul's Warden or Veteran bluff, the ordinary Demon may walk to a dead soul's home
##     instead of killing: it's seen like any walk, nobody dies, and it leaves no trace;
##   - once a game, only from night 2, with five or more alive, the bluff unclaimed by a good soul, and
##     nobody evil badly needs dead;
##   - an evil Warden claims the night as its save, not at a door on the block the Demon walked to, and
##     drops it once the player's ward is announced at that door;
##   - an evil Veteran tells the attack, from its frame's block, never the Demon's own or the bluffer's;
##     no other night gives it one.
## Deals are found by setup alone. The bluff is set by hand, on a deal where that gift isn't in play or
## claimed: evil's bluffs are dealt from such gifts, and a natural one is rare (about 1 game in 7).
##   godot --headless --path . --script res://tools/test_fake_quiet.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Evil = preload("res://sim/evil.gd")
const EvilFrames = preload("res://sim/evil_frames.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks := 0
var fails := 0
var roll := 0.0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)


func _init() -> void:
	for role in ["warden", "veteran"]:
		for by_demon in [false, true]:
			_case(role, by_demon)
	_poisoner()
	print("Fake quiet night: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## A game at nightfall on day 2 or later: the ordinary Demon, a living Minion, a dead soul, five or more
## alive, `role` neither in play nor claimed, and nobody evil badly needs dead. `keep`, when given, is
## one more condition on the world and the Minion; `script` makes the script it's dealt from.
## A town whose deal alone rules it out isn't played. `from`: the first seed to try.
func _find(role: String, by_demon: bool, keep: Callable = Callable(), script = null, from: int = Seeds.SEEDS_FROM) -> Dictionary:
	return Seeds.search(2, func(g):
		var guard := 0
		while g.state != "night" and g.state != "over" and guard < 200:
			guard += 1
			g.command({"approach": "decline", "day": "wait", "talk": "bye", "meeting": "done" if g.town_quiet else "wait",
				"nomination": "vote no" if g.w.meeting.get("pending", {}).get("proceeded", false) else "hear"}.get(g.state, "look"))
		var w = g.w
		var d = w.demon()
		if g.state != "night" or d == null or not d.alive or str(d.role) != "demon" or w.living().size() < Tuning.Evil.FAKE_QUIET_MIN_ALIVE:
			return {}
		if w.npcs.any(func(n): return n.role == role or n.claimed_role == role) or not w.npcs.any(func(n): return not n.alive):
			return {}
		if w.living_good().any(func(n): return Evil.kill_threat(d, n.id) >= Tuning.Evil.INTEL_THREAT_CAP or Evil._public_threat(w, n).has("implicates_us")):
			return {}
		var minions: Array = w.evil_team().filter(func(m): return m.alive and m != d)
		var m = d if by_demon else (minions[0] if not minions.is_empty() else null)
		if m == null or str(m.claimed_role) != "":
			return {}
		if role == "veteran" and Evil._fake_attack_block(w, m) == "":
			return {}
		if Evil._fake_quiet_homes(w, d, m, role).is_empty() or (keep.is_valid() and not keep.call(w, m)):
			return {}
		return {"m": m.id}, 7, from, 200, script, func(g): return str(g.w.demon().role) == "demon" and not g.w.npcs.any(func(n): return n.role == role))


## Whether anyone good could still be the Augur to evil: not its Demon frame, nor known for another gift. _conditions needs one.
func _could_be_augur(w, d) -> bool:
	return w.living_good().any(func(n): return Evil.known_role(d, n) in ["", "augur"] and n.id != EvilFrames.frame(w, "demon") \
		and not Evil._knows_promised_ward_tonight(d, n.id, w.day) and not Evil.kept_poisoned(w, n.id))


func _case(role: String, by_demon: bool) -> void:
	var tag: String = "%s bluff%s" % [C.role_name(role), ", the Demon's own" if by_demon else ""]
	# A Demon bluffing the Warden needs a good person it isn't framing on the dead one's block: about 1 deal in 50, so its search starts nearer one.
	var from: int = Seeds.SEEDS_FROM + (90 if role == "warden" and by_demon else 0)
	var found: Dictionary = _find(role, by_demon, func(w, _m): return _could_be_augur(w, w.demon()), null, from)
	check(not found.is_empty(), "%s: a deal for it (setup only)" % tag)
	if found.is_empty():
		return
	var g = found.g
	var w = g.w
	var d = w.demon()
	var m = w.by_id[found.m]
	for x in w.evil_team():
		if str(w.evil_plan["bluffs"].get(x.id, "")) in ["warden", "veteran"]:
			w.evil_plan["bluffs"][x.id] = "clerk"
	w.evil_plan["bluffs"][m.id] = role
	w.decision_draw_override = func(_day, _phase, _who, topic, _target, _event, draw, _size):
		return roll if topic == "fake_quiet" else draw
	var victim: String = w.living_good()[0].id
	_conditions(w, d, m, role, victim, tag)
	# The draw says no.
	roll = 0.99
	check(Evil.fake_quiet_target(w, victim) == "" and not w.evil_plan.has("fake_quiet"), "%s: the draw says no, and the Demon kills as usual" % tag)
	# The draw says yes: the night, through the game itself.
	roll = 0.0
	var night: int = w.day
	var alive_was: Array = w.living().map(func(n): return n.id)
	var failed_was: int = w.evil_plan["failed"].size()
	var scenes_was: int = w.scenes.size()
	var traces_was: int = w.case_traces.size()
	g.command("sleep")
	var fq: Dictionary = w.evil_plan.get("fake_quiet", {})
	check(int(fq.get("night", -1)) == night and str(fq.get("who", "")) == m.id, "%s: the Demon fakes a quiet night for it" % tag)
	if fq.is_empty():
		return
	check(w.living().map(func(n): return n.id) == alive_was and w.scenes.size() == scenes_was and w.case_traces.size() == traces_was, "%s: nobody dies, and no scene or trace is left" % tag)
	var home: String = w.by_id[fq.dead].home_block
	check(not w.by_id[fq.dead].alive and str(d.history.get(w.time_key(night, C.NIGHT), "")) == "night:" + home, "%s: the Demon really walked to a dead soul's block (%s)" % [tag, home])
	check(w.evil_plan["failed"].size() == failed_was, "%s: evil doesn't take it for a failed kill" % tag)
	check(w.dlog.entries.any(func(e): return e["type"] == "quiet_night" and int(e["data"].get("night", -1)) == night), "%s: the town wakes to a quiet night" % tag)
	check(w.dlog.entries.any(func(e): return e["type"] == "fake_quiet" and str(e["data"].get("bluffer", "")) == m.id and str(e.get("reason", "")) != ""), "%s: logged, with its reason" % tag)
	check(Evil.fake_quiet_target(w, victim) == "", "%s: never twice in a game" % tag)
	if role == "warden":
		_warden(w, d, m, night, home, tag)
	else:
		_veteran(w, m, night, tag)


## The usual script, with the Poisoner its only Minion.
static func _poisoner_script():
	var sc = preload("res://sim/script_def.gd").default_script()
	sc.minions = ["poisoner"]
	return sc


## Whether good people evil isn't framing live on two blocks besides the Poisoner's: whichever one the Demon goes to, someone is left on another.
static func _spread_out(w, m) -> bool:
	var blocks := {}
	for l in w.living_good():
		if l.home_block != m.home_block and not EvilFrames.is_frame(w, l.id):
			blocks[l.home_block] = true
	return blocks.size() >= 2


## A Poisoner bluffing the Warden is out at its target's block, so it can only have guarded a door there:
## never the block the Demon walks to (Codex on #1243). The Demon goes to another dead soul's home, or
## gives the fake up and kills.
func _poisoner() -> void:
	var found: Dictionary = _find("warden", false, func(w, m): return m.role == "poisoner" and w.living_good().size() > 3 and _spread_out(w, m), _poisoner_script)
	check(not found.is_empty(), "Poisoner: a deal for it (setup only)")
	if found.is_empty():
		return
	var g = found.g
	var w = g.w
	var d = w.demon()
	var m = w.by_id[found.m]
	var plan: Dictionary = w.evil_plan
	for x in w.evil_team():
		if str(plan["bluffs"].get(x.id, "")) in ["warden", "veteran"]:
			plan["bluffs"][x.id] = "clerk"
	plan["bluffs"][m.id] = "warden"
	roll = 0.0
	w.decision_draw_override = func(_day, _phase, _who, topic, _target, _event, draw, _size):
		return roll if topic == "fake_quiet" else draw
	var victim: String = w.living_good()[0].id
	# Where the Demon goes, the Poisoner being out at that target's block; the plan is put back as it was.
	var goes := func(target: String) -> String:
		plan.erase("fake_quiet")
		var home: String = Evil.fake_quiet_target(w, victim, target)
		plan.erase("fake_quiet")
		return home
	var first: String = goes.call("")
	check(first != "", "Poisoner: the Demon means to fake a night for it")
	if first == "":
		return
	var block: String = w.by_id[first].home_block
	# Injected: the Poisoner's target lives on the dead soul's block.
	# Someone evil isn't framing, so there's a save to claim there (Michael, Dec 31).
	var target: String = w.living_good().slice(1).filter(func(l): return not EvilFrames.is_frame(w, l.id))[0].id
	w.by_id[target].home_block = block
	var elsewhere: Array = w.living_good().filter(func(l): return not l.home_block in [block, m.home_block] and not EvilFrames.is_frame(w, l.id))
	check(not elsewhere.is_empty() and goes.call(elsewhere[0].id) != "", "Poisoner: out on another block, it still can")
	# Injected: a dead soul on another block, so the Demon has somewhere else to go. It may be dead already.
	var other = elsewhere[0]
	other.alive = false
	var moved: String = goes.call(target)
	check(moved != "" and w.by_id[moved].home_block != block, "Poisoner: out on the Demon's block, the Demon goes to another")
	other.alive = true
	# No other dead soul's home to go to, played through the game: the Poisoner's target is the script's.
	# Injected: the dead on other blocks are taken to have lived on this one.
	for x in w.npcs:
		if not x.alive:
			x.home_block = block
	w.scripted = {"poison": {str(w.day): target}}
	var night: int = w.day
	var log_was: int = w.dlog.entries.size()
	g.command("sleep")
	check(not plan.has("fake_quiet") and not w.dlog.entries.slice(log_was).any(func(e): return e["type"] == "fake_quiet"), "Poisoner: with nowhere else to go, the Demon doesn't fake a night")
	check(str(m.history.get(w.time_key(night, C.NIGHT), "")) == "night:" + block, "Poisoner: (setup) it was out on that block")
	check(w.dlog.entries.slice(log_was).any(func(e): return e["type"] in ["kill", "kill_failed"]), "Poisoner: and goes for its kill as usual")


## Each condition alone stops it, with the draw at yes.
func _conditions(w, d, m, role: String, victim: String, tag: String) -> void:
	roll = 0.0
	var plan: Dictionary = w.evil_plan
	var no := func() -> bool:
		return Evil.fake_quiet_target(w, victim) == "" and not plan.has("fake_quiet")
	var day_was: int = w.day
	w.day = 1
	check(no.call(), "%s: not on night 1" % tag)
	w.day = day_was
	d.role = "breathstealer"
	check(no.call(), "%s: not for another kind of Demon" % tag)
	d.role = "demon"
	# A good soul claims the gift. Injected with a public claim record alone (nobody holds it here):
	# only evil's view of the claim is under test.
	w.public_claims.append({"day": w.day, "who": victim, "role": role})
	check(no.call(), "%s: not once a good soul has claimed the gift" % tag)
	w.public_claims.pop_back()
	var intel_was: Dictionary = d.intel.duplicate(true)
	for i in range(2):
		Evil.add_intel(w, d, "threat", victim, 2.0, "test threat %d" % i)
	check(no.call(), "%s: not while evil badly needs someone dead" % tag)
	d.intel = intel_was
	# Injected: evil knows its Augur, as after a Hot day alone with them (Evil.note_augur_hot).
	# Someone it has no reason to rule out: not its Demon frame, nor known for another gift.
	for x in w.living_good():
		plan["augur_target"] = x.id
		if Evil.augur_target(w) == x.id:
			break
	check(Evil.augur_target(w) != "", "%s: (evil knows its Augur)" % tag)
	check(no.call(), "%s: not while evil knows who read the Demon Hot" % tag)
	plan.erase("augur_target")
	var down: Array = []
	for n in w.living():
		if w.living().size() > Tuning.Evil.FAKE_QUIET_MIN_ALIVE - 1 and n != d and n != m:
			n.alive = false
			down.append(n)
	check(no.call(), "%s: not with fewer than five alive" % tag)
	for n in down:
		n.alive = true


func _warden(w, d, m, night: int, home: String, tag: String) -> void:
	var def = C.role_def("warden")
	w.day = maxi(w.day, night + 1)
	var door: String = def.warden_door(w, m, night)
	if m == d:
		check(w.by_id[door].home_block == home, "%s: it says it guarded a door on the block it was really on" % tag)
	else:
		check(w.by_id[door].home_block != home, "%s: the door it names isn't on the block the Demon walked to" % tag)
	check(str(def.told_saves(w, m).get(str(night), {}).get("target", "")) == door, "%s: it claims the night as its save" % tag)
	var other: String = w.living().filter(func(n): return n.id != door and n != m)[0].id
	# The player's ward, announced before the town as ward_thanks does.
	w.dlog.add("player_ward_context", "player", other, {"card": -1, "night": night, "kind": "ward", "listeners": [], "public": true, "announced": true})
	check(def.told_saves(w, m).has(str(night)), "%s: a quiet ward at another door leaves the save standing" % tag)
	w.dlog.add("player_ward_context", "player", door, {"card": -1, "night": night, "kind": "ward", "listeners": [], "public": true, "announced": true})
	check(not def.told_saves(w, m).has(str(night)), "%s: the ward announced at that door, it drops the save" % tag)


func _veteran(w, m, night: int, tag: String) -> void:
	var told: Array = m.info_log.filter(func(e): return str(e.get("role", "")) == "veteran")
	check(told.size() == 1 and int(told[0].get("data", {}).get("attacked", -1)) == night and bool(told[0].get("fake", false)), "%s: it has an attack that night to tell of, marked a lie" % tag)
	if told.size() == 1:
		var from: String = str(told[0].data.block)
		check(not from in [w.demon().home_block, m.home_block], "%s: not from the Demon's own block, nor the bluffer's (%s)" % [tag, from])
		check(w.living_good().any(func(x): return EvilFrames.is_frame(w, x.id) and x.home_block == from), "%s: the block of evil's frame" % tag)
	var plan: Dictionary = w.evil_plan.duplicate(true)
	plan.erase("fake_quiet")
	check(C.role_def("veteran").generate_bluff_reading(w, m, plan, "", m, []).is_empty(), "%s: any other quiet night gives it none" % tag)
