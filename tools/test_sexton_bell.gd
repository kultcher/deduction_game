## When the bell rings (Michael, Dec 31; docs/roles/sexton.md; sim/roles/sexton.gd):
##   - a real Sexton waits for a night that matters: somebody it suspects may hang tomorrow, with a Scion or Revenant possible, or
##     somebody it trusts reads tonight, with a Poisoner possible. Each death hurries it. A dull one rings as before;
##   - evil's fake toll explains a night it knows it was seen out, or covers one its Poisoner struck a reader;
##   - the town's odds that a real one has rung grow by the night, and never reach certain.
##   godot --headless --path . --script res://tools/test_sexton_bell.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Sexton = preload("res://sim/roles/sexton.gd")
const Evil = preload("res://sim/evil.gd")
const Mind = preload("res://sim/mind.gd")
const Tuning = preload("res://sim/tuning.gd")
const Gifts = preload("res://sim/gifts.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_real()
	_fake()
	_odds()
	print("Sexton bell: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _real() -> void:
	var s: Dictionary = Seeds.search_deal(func(g):
		var sx: Array = g.w.living_good().filter(func(n): return n.role == "sexton")
		var rd: Array = g.w.living_good().filter(func(n): return C.role_def(n.role).is_ongoing_info())
		return {} if sx.is_empty() or rd.is_empty() else {"sx": sx[0], "rd": rd[0]}, 10)
	check(not s.is_empty(), "a deal with a real Sexton and somebody who reads every night (setup only)")
	if s.is_empty():
		return
	var w = s.g.w
	var sx = s.sx
	var d = w.demon()
	w.day = 1
	w.phase = C.NIGHT
	w.case_script.minions = ["poisoner", "scion"]
	sx.traits["insight"] = 0.3
	check(Sexton.tonight_parts(w, sx) == Sexton._toll_parts(w), "a dull one goes by deaths, hangings and how few are left, as before")
	sx.traits["insight"] = 0.9
	check(Sexton._odds(Sexton.tonight_parts(w, sx)) < 0.15, "with nothing to ring for, one that thinks holds on")
	# Somebody it trusts has told it of their gift.
	sx.known_claims[s.rd.id] = {"role": s.rd.role, "day": 1}
	sx.npc_trust[s.rd.id] = 0.8
	check(Sexton.reading_ahead(w, sx) == s.rd.id and Sexton.tonight_parts(w, sx).reading > 0.0, "a trusted reader gives it a reason to ring")
	w.case_script.minions = ["scion"]
	check(Sexton.tonight_parts(w, sx).reading == 0.0, "not on a script with no Poisoner")
	w.case_script.minions = ["poisoner", "scion"]
	sx.npc_trust[s.rd.id] = 0.4
	check(Sexton.tonight_parts(w, sx).reading == 0.0, "nor for one it doesn't trust")
	# The town talks against the Demon; whether it matters goes by the Sexton's own suspicion.
	for by in w.living_good().slice(0, 3):
		w.public_event("accusation", [d.id], by.id)
	sx.suspicion[d.id] = 0.1
	var calm: String = Sexton.hanging_ahead(w, sx)
	sx.suspicion[d.id] = 0.5
	check(calm == "" and Sexton.hanging_ahead(w, sx) == d.id and Sexton.tonight_parts(w, sx).hanging > 0.0, "nor for the town's talk alone, but for somebody it suspects too (%s)" % calm)
	w.case_script.minions = ["poisoner"]
	check(Sexton.tonight_parts(w, sx).hanging == 0.0, "not on a script with no Scion or Revenant")
	w.case_script.minions = ["changeling"]
	check(Sexton.tonight_parts(w, sx) == Sexton._toll_parts(w), "with no Minion worth waiting for, it rings as before")

func _fake() -> void:
	var find: Callable = func(): return Seeds.search_deal(func(g):
		var w = g.w
		var ps: Array = w.evil_team().filter(func(n): return n.role == "poisoner")
		if ps.is_empty() or w.npcs.any(func(n): return n.role == "sexton"):
			return {}
		w.evil_plan["bluffs"][ps[0].id] = "sexton"
		return {"n": ps[0]}, 10)
	var s: Dictionary = find.call()
	check(not s.is_empty(), "a deal with a Poisoner and no Sexton (setup only)")
	if s.is_empty():
		return
	var w = s.g.w
	var n = s.n
	var def = C.role_def("sexton")
	n.traits["insight"] = 0.9
	w.day = 2
	w.phase = C.NIGHT
	check(float(Sexton._fake_parts(w, n).covers) == 0.0, "no Poisoner's work to cover: it holds on")
	var rd = w.living_good().filter(func(x): return C.role_def(x.role).is_ongoing_info())[0]
	Seeds.inject_claim(rd, rd.role)
	w.evil_plan["poisoned"] = {rd.id: [2]}
	check(float(Sexton._fake_parts(w, n).covers) > 0.0, "its Poisoner struck a claimed reader tonight: it means to cover that")
	w.evil_plan["poisoned"] = {rd.id: [1, 2]}
	w.day = 1
	check(Sexton._poisoned_reader(w, n) and Sexton._odds(Sexton._fake_parts(w, n)) < 0.2, "but not on the first night, which a real one that thinks seldom rings (Michael, Jan 1)")
	w.day = 2
	# Seen out on the first night. It had meant to claim tonight.
	w.decision_draw_override = func(_d, _p, _id, topic, _t, _e, draw, _c): return 0.0 if topic == "sexton_toll" else draw
	check(not def.generate_bluff_reading(w, n, w.evil_plan, "", null, []).is_empty() and int(n.dialogue_memory.fake_toll_night) == 2, "and says it rang tonight")
	var block: String = C.BLOCKS.keys().filter(func(b): return b != n.home_block)[0]
	n.history[w.time_key(1, C.NIGHT)] = "night:" + block
	var g1 = w.living_good()[0]
	g1.beliefs.append({"kind": "saw", "who": n.id, "loc": "", "block": block, "day": 1, "phase": C.NIGHT, "how": "window", "detail": "street"})
	w.day = 3
	n.claimed_role = "sexton"
	# Heard of in private, it's settled too: by one neighbour, or by the player (Codex on #1781).
	g1.told_to["town|sighting:%s:%s:1:%d:%s" % [g1.id, n.id, C.NIGHT, block]] = true
	var free: int = Sexton._walk_to_cover(w, n)
	var toll: Dictionary = {"day": 2, "role": "sexton", "fake": true, "data": {"night": 2}, "text": "I tolled the church bell"}
	n.info_log.append(toll)
	var at: int = Sexton._fake_at(n)
	n.told_to["%s|%s" % [g1.id, Gifts.telling_key(toll)]] = true
	var to_neighbour: int = Sexton._walk_to_cover(w, n)
	n.told_to.erase("%s|%s" % [g1.id, Gifts.telling_key(toll)])
	n.dialogue_memory["told_player_readings"] = {str(at): true}
	var to_player: int = Sexton._walk_to_cover(w, n)
	n.dialogue_memory.erase("told_player_readings")
	check(free == 1 and to_neighbour == -1 and to_player == -1, "told to one neighbour or the player, the toll can't move (%d, %d, %d)" % [free, to_neighbour, to_player])
	n.info_log.append({"day": 2, "role": "clerk", "data": {}, "text": "another reading"})
	g1.told_to.erase("town|sighting:%s:%s:1:%d:%s" % [g1.id, n.id, C.NIGHT, block])
	check(not def.uses_night_duty_alibi(w, n, 1, true), "a sighting nobody has told it of changes nothing")
	g1.told_to["town|sighting:%s:%s:1:%d:%s" % [g1.id, n.id, C.NIGHT, block]] = true
	check(def.uses_night_duty_alibi(w, n, 1, true), "once the town has heard, the bell explains that night")
	def.night_duty_alibi(w, n, 1, true, block, Mind, C.block_name)
	var fakes: Array = n.info_log.filter(func(e): return str(e.get("role", "")) == "sexton" and e.get("fake", false))
	check(int(n.dialogue_memory.fake_toll_night) == 1 and fakes.size() == 1 and int(fakes[0].day) == 1 and int(fakes[0].data.night) == 1, "its one toll moves to that night")
	check(Sexton._fake_at(n) == at and str(n.info_log[-1].role) == "clerk", "and keeps its place among its readings")
	check(not def.uses_night_duty_alibi(w, n, 2, true), "and no longer explains the other")
	n.history[w.time_key(2, C.NIGHT)] = "night:" + block
	g1.told_to["town|sighting:%s:%s:2:%d:%s" % [g1.id, n.id, C.NIGHT, block]] = true
	check(not def.uses_night_duty_alibi(w, n, 2, true), "once told, it can't move again")

func _odds() -> void:
	var nights: Array = [{"living": 9, "dead": 1, "executed_today": false}, {"living": 7, "dead": 3, "executed_today": true},
		{"living": 5, "dead": 5, "executed_today": true}, {"living": 4, "dead": 6, "executed_today": true}]
	var by: Array = range(1, 5).map(func(k): return Sexton.rung_by(nights.slice(0, k), ["poisoner", "scion"]))
	check(by[0] < by[1] and by[1] < by[2] and by[3] < 1.0 and by[3] <= Tuning.Roles.SEXTON.toll_sure_at_most, "the town's odds grow by the night, and stop short of certain (%s)" % [by])
	check(Sexton.rung_by(nights.slice(0, 2), ["changeling"]) > by[1], "a script with nothing to wait for expects it sooner")
