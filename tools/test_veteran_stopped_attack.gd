## Evil's Veteran claims the attack a Warden turned away (docs/roles/veteran.md; Michael, Dec 31).
## Deals are found by setup alone: a good Warden in play, no Veteran. The bluff, the failed attack and the quiet night are
## written by hand, as the deal and the night write them.
extends SceneTree
const Seeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
const MM = preload("res://sim/mind_meeting.gd")

var checks: int = 0
var fails: int = 0
var vet = C.role_def("veteran")
var seed_v: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var s: Dictionary = _setup()
	check(not s.is_empty(), "a deal with a good Warden and no Veteran (setup only)")
	if not s.is_empty():
		_told(s)
		_refusals()
		_staged()
		_odds()
	print("Veteran's stopped attack: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## The third evening, after a second night on which the Warden turned the Demon away. `why` is how the attack failed.
func _setup(why: String = "protected_warden", quiet: bool = true) -> Dictionary:
	var found: Dictionary = Seeds.search_deal(func(g):
		var w = g.w
		if not w.living_good().any(func(m): return m.role == "warden") or w.npcs.any(func(m): return m.role == "veteran"):
			return {}
		for m in w.evil_team():
			if m.id != w.demon_id and m.role != "scion":
				w.evil_plan["bluffs"][m.id] = "veteran"
				var fits: bool = Evil._fake_attack_block(w, m) != ""
				if fits:
					return {"n": m.id}
		return {}, 10, seed_v if seed_v > 0 else Seeds.SEEDS_FROM)
	if found.is_empty():
		return {}
	seed_v = found.seed
	var w = found.g.w
	if not "veteran" in w.bluffs:
		w.bluffs.append("veteran")
	var n = w.by_id[found.n]
	var victim = w.living_good().filter(func(m): return m.role != "warden")[0]
	w.day = 2
	w.phase = C.NIGHT
	w.set_log_time()
	w.dlog.add("kill_failed", w.demon_id, victim.id, {"why": why}, "")
	if quiet:
		w.dlog.add("quiet_night", "world", "", {"night": 2, "credits": 2}, "")
	w.day = 3
	w.phase = C.EVENING
	w.open_meeting()
	w.decision_draw_override = func(_d, _p, _id, topic, _t, _e, draw, _c): return 0.0 if topic == "veteran_stopped_attack" else draw
	return {"w": w, "n": n, "victim": victim, "warden": w.living_good().filter(func(m): return m.role == "warden")[0]}

## At its turn it comes out with the attack, told and remembered as a real Veteran's.
func _told(s: Dictionary) -> void:
	var w = s.w
	var n = s.n
	var st: Dictionary = MM.testimony_start(w)
	st["speakers"] = [n]
	var said: Dictionary = MM.testimony_step(w, st)
	check(n.claim_public and n.claimed_role == "veteran", "it comes out as the Veteran")
	var mine: Array = n.info_log.filter(func(e): return e.get("role", "") == "veteran")
	check(mine.size() == 1 and int(mine[0].data.attacked) == 2 and int(mine[0].day) == 2 and mine[0].shared, "and tells of last night's attack, once")
	check(not mine.is_empty() and not mine[0].data.block in [w.demon().home_block, n.home_block], "from a block that's neither the Demon's nor its own")
	check(said.facts.any(func(f): return f.get("kind", "") == "info" and f.get("source", "") == n.id), "the player gets its card")
	check(w.dlog.entries.any(func(e): return e["type"] == "fake_info" and e["actor"] == n.id and "Warden" in e["reason"]), "the lie is logged with its reason")
	check(not vet.claim_stopped_attack(w, n), "once a game")

func _refusals() -> void:
	var s: Dictionary = _setup("protected_player")
	check(not vet.claim_stopped_attack(s.w, s.n), "the player's ward stopped it: nothing")
	s = _setup()
	s.w.dlog.add("player_ward_context", "player", s.victim.id, {"night": 2, "kind": "scorched_sigil", "listeners": [], "public": true}, "")
	check(not vet.claim_stopped_attack(s.w, s.n), "nor once the town has heard the ward worked")
	for own in [true, false]:
		s = _setup()
		s.w.dlog.add("player_ward_context", "player", s.n.id if own else s.warden.id, {"night": 2, "kind": "ward", "listeners": [], "public": true}, "")
		check(vet.claim_stopped_attack(s.w, s.n) != own, "nor when the ward was on its own door" if own else "a ward that wasn't touched, on another door, doesn't stop it")
	s = _setup("protected_warden", false)
	check(not vet.claim_stopped_attack(s.w, s.n), "nor when somebody died that night")
	s = _setup()
	s.w.bluffs.erase("veteran")
	check(not vet.claim_stopped_attack(s.w, s.n), "nor when a real Veteran could have been the one attacked")
	s = _setup()
	Seeds.inject_claim(s.warden, "warden")
	s.w.public_claims.append({"day": 3, "who": s.warden.id, "role": "warden"})
	s.w.public_event("accusation", [s.n.id], s.victim.id)
	check(Evil.public_heat(s.w, s.warden) < Evil.public_heat(s.w, s.n) and not vet.claim_stopped_attack(s.w, s.n), "nor against a claimed Warden the town talks against less")
	s = _setup()
	Seeds.inject_claim(s.warden, "warden")
	s.w.public_claims.append({"day": 3, "who": s.warden.id, "role": "warden"})
	s.w.public_event("accusation", [s.warden.id], s.victim.id)
	check(vet.claim_stopped_attack(s.w, s.n), "but it does against one the town talks against more")

	# Seen out that night: told the town, or owned up to. A sighting nobody has told it of doesn't stop it.
	for told in [false, true]:
		s = _setup()
		var block: String = C.BLOCKS.keys().filter(func(b): return b != s.n.home_block)[0]
		s.n.history[s.w.time_key(2, C.NIGHT)] = "night:" + block
		s.victim.beliefs.append({"kind": "saw", "who": s.n.id, "loc": "", "block": block, "day": 2, "phase": C.NIGHT, "how": "window", "detail": "street"})
		if told:
			s.victim.told_to["town|sighting:%s:%s:2:%d:%s" % [s.victim.id, s.n.id, C.NIGHT, block]] = true
		check(vet.claim_stopped_attack(s.w, s.n) == not told, "the town has heard it was out that night: nothing" if told else "seen out, but nobody has said so: it claims")
	s = _setup()
	s.n.history[s.w.time_key(2, C.NIGHT)] = "night:" + C.BLOCKS.keys().filter(func(b): return b != s.n.home_block)[0]
	s.n.dialogue_memory["night_accounts"] = {"2": {"kind": "alibi", "home": false}}
	check(not vet.claim_stopped_attack(s.w, s.n), "nor when it has said itself that it was out")

	# A Breathstealer's kill comes a night late: the quiet third night speaks to the second night's attack (Codex on #1772). The
	# log is given by hand, as World._quiet_night writes it.
	s = _setup("protected_warden", false)
	s.w.day = 3
	s.w.phase = C.NIGHT
	s.w.set_log_time()
	s.w.dlog.add("quiet_night", "world", "", {"night": 3, "credits": 2}, "")
	s.w.day = 4
	s.w.phase = C.EVENING
	var late: bool = vet.claim_stopped_attack(s.w, s.n)
	check(late and s.n.info_log.any(func(e): return e.get("role", "") == "veteran" and int(e.data.attacked) == 2), "a Breathstealer's stopped visit: it claims the night of the visit")

## The Demon stages no quiet night for a Veteran that has already told of an attack (Codex on #1772).
func _staged() -> void:
	var s: Dictionary = _setup()
	var w = s.w
	# Somebody already dead, off the bluffer's own block.
	w._kill(w.living_good().filter(func(m): return m != s.warden and m.home_block != s.n.home_block)[0], w.demon())
	w.phase = C.NIGHT
	w.decision_draw_override = func(_d, _p, _id, topic, _t, _e, draw, _c): return 0.0 if topic in ["fake_quiet", "veteran_stopped_attack"] else draw
	var kill_t: String = s.warden.id
	var staged: bool = Evil.fake_quiet_target(w, kill_t) != "" and str(w.evil_plan.fake_quiet.who) == s.n.id
	check(staged, "(setup) the Demon would fake a quiet night for it")
	w.evil_plan.erase("fake_quiet")
	check(vet.claim_stopped_attack(w, s.n) and Evil.fake_quiet_target(w, kill_t) == "", "not once it has claimed a stopped attack")
	w.evil_plan["fake_quiet"] = {"night": w.day, "who": s.n.id, "role": "veteran"}
	check(vet.generate_bluff_reading(w, s.n, w.evil_plan, "", null, []).is_empty(), "and one staged anyway gives it no second story")

func _odds() -> void:
	var s: Dictionary = _setup()
	s.w.decision_draw_override = Callable()
	var before: int = s.n.info_log.size()
	var hits: int = 0
	for i in range(400):
		s.w.evil_plan.erase("stopped_attack")
		s.n.info_log.resize(before)
		if vet.claim_stopped_attack(s.w, s.n):
			hits += 1
	check(absf(hits / 400.0 - 0.4) < 0.08, "about 2 times in 5 (%d of 400)" % hits)
	# A night it passed up isn't looked at again, but a later one is.
	s = _setup()
	var roll: Array = [0.99]
	s.w.decision_draw_override = func(_d, _p, _id, topic, _t, _e, draw, _c): return roll[0] if topic == "veteran_stopped_attack" else draw
	var passed: bool = not vet.claim_stopped_attack(s.w, s.n)
	roll[0] = 0.0
	check(passed and not vet.claim_stopped_attack(s.w, s.n), "a night it passed up isn't looked at again")
	s.w.day = 3
	s.w.phase = C.NIGHT
	s.w.set_log_time()
	s.w.dlog.add("kill_failed", s.w.demon_id, s.victim.id, {"why": "protected_warden"}, "")
	s.w.dlog.add("quiet_night", "world", "", {"night": 3, "credits": 3}, "")
	s.w.day = 4
	check(vet.claim_stopped_attack(s.w, s.n), "but the next one a Warden stops is")
