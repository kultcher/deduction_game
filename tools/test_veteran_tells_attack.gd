## A Veteran who has survived an attack always tells the town at the next meeting (docs/roles/veteran.md; Michael, Dec 31), and so does
## evil's made-up one. Deals are found by setup alone: a good Veteran in play for the real one, none for evil's.
## The attack is written by the game's own hook; its decision draws are set so that nobody would claim by choice.
extends SceneTree
const Seeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
const MM = preload("res://sim/mind_meeting.gd")

var checks: int = 0
var fails: int = 0
var seed_v: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_real()
	_evil()
	print("Veteran tells of its attack: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## The third evening with a good Veteran, attacked on the second night or not.
func _setup(attacked: bool) -> Dictionary:
	var found: Dictionary = Seeds.search_deal(func(g):
		var vets: Array = g.w.living_good().filter(func(m): return m.role == "veteran" and not m.gift_broken())
		return {} if vets.is_empty() else {"n": vets[0]}, 10, seed_v if seed_v > 0 else Seeds.SEEDS_FROM)
	if found.is_empty():
		return {}
	seed_v = int(found.seed)
	var w = found.g.w
	w.day = 2
	w.phase = C.NIGHT
	w.set_log_time()
	if attacked:
		w._veteran_survives(found.n)
	_evening(w, 3)
	return {"w": w, "n": found.n}

## An evening's meeting, where nobody claims by choice.
func _evening(w, day: int) -> void:
	w.day = day
	w.phase = C.EVENING
	w.set_log_time()
	w.open_meeting()
	w.decision_draw_override = func(_d, _p, _id, topic, _t, _e, draw, _c): return 0.999 if topic in ["claim", "caught_out_claim"] else draw

## `n`'s turn, alone.
func _turn(w, n) -> Dictionary:
	var st: Dictionary = MM.testimony_start(w)
	st["speakers"] = [n]
	return MM.testimony_step(w, st)

func _tells(said: Dictionary, n) -> bool:
	return said.get("facts", []).any(func(f): return f.get("kind", "") == "info" and f.get("source", "") == n.id) and n.info_log.any(func(e): return e.get("role", "") == "veteran" and e.get("shared", false))

func _real() -> void:
	var s: Dictionary = _setup(false)
	check(not s.is_empty(), "a deal with a good Veteran (setup only)")
	if s.is_empty():
		return
	check(MM._public_claim_decision(s.w, s.n) == "", "never attacked, it stays hidden")

	s = _setup(true)
	var said: Dictionary = _turn(s.w, s.n)
	check(s.n.claim_public and s.n.claimed_role == "veteran" and _tells(said, s.n), "attacked last night, it comes out and tells of it")

	s = _setup(true)
	s.n.protect_lock = true
	check(MM._public_claim_decision(s.w, s.n) == "veteran", "even having promised to tell the Demonologist first")
	s = _setup(true)
	s.n.request_day = s.w.day
	check(MM._public_claim_decision(s.w, s.n) == "veteran", "or having offered them a deal that day")

	# Already out: with its turn, as any new reading.
	s = _setup(true)
	Seeds.inject_claim(s.n, "veteran")
	s.w.public_claims.append({"day": 2, "who": s.n.id, "role": "veteran"})
	check(_tells(_turn(s.w, s.n), s.n), "already out as the Veteran, it tells of the attack")
	check(MM._public_claim_decision(s.w, s.n) == "", "and, told once, nothing more brings it out")

	# Silenced, it can't; it does at the next.
	s = _setup(true)
	s.n.silenced = true
	_turn(s.w, s.n)
	check(not s.n.claim_public, "silenced, it says nothing")
	s.n.silenced = false
	_evening(s.w, 4)
	check(_tells(_turn(s.w, s.n), s.n) and s.n.claim_public, "and tells at the meeting after")

## Evil's Veteran, on a night the Demon faked for it.
func _evil() -> void:
	for caught in [false, true]:
		var found: Dictionary = Seeds.search_deal(func(g):
			var w = g.w
			if w.npcs.any(func(m): return m.role == "veteran"):
				return {}
			for m in w.evil_team():
				if m.id != w.demon_id and m.role != "scion":
					w.evil_plan["bluffs"][m.id] = "veteran"
					if Evil._fake_attack_block(w, m) != "":
						return {"n": m}
			return {}, 10)
		check(not found.is_empty(), "a deal with no Veteran, and a Minion to bluff one (setup only)")
		if found.is_empty():
			return
		var w = found.g.w
		var n = found.n
		w.day = 2
		w.phase = C.NIGHT
		w.set_log_time()
		w.evil_plan["fake_quiet"] = {"night": 2, "who": n.id, "role": "veteran", "dead": "", "spared": ""}
		Evil.make_fake_info(w)
		var has: bool = n.info_log.any(func(e): return e.get("role", "") == "veteran" and int(e.data.attacked) == 2)
		check(has, "the faked night gives it an attack to tell")
		_evening(w, 3)
		if caught:
			# It has owned to being out on the first night, which a Veteran's gift can't explain.
			n.history[w.time_key(1, C.NIGHT)] = "night:" + C.BLOCKS.keys().filter(func(b): return b != n.home_block)[0]
			n.dialogue_memory["night_accounts"] = {"1": {"kind": "alibi", "home": false}}
			check(not load("res://sim/caught_out.gd").unexplained(w, n).is_empty() and MM._public_claim_decision(w, n) == "", "caught out on another night, it isn't made to come out as one")
		else:
			check(_tells(_turn(w, n), n) and n.claimed_role == "veteran", "evil's comes out with its attack at the next meeting, as a real one would")
