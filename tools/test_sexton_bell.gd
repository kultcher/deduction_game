## When the bell rings (Michael, Dec 31; docs/roles/sexton.md; sim/roles/sexton.gd):
##   - a real Sexton waits for a night that matters: somebody it suspects may hang tomorrow, with a Scion or Revenant possible, or
##     somebody it trusts reads tonight, with a Poisoner possible. Each death hurries it. A dull one rings as before;
##   - evil's fake toll explains a night it knows it was seen out, or covers one its Poisoner struck a reader;
##     Never one it told the town it was home. Taken as a new claim, the night is explained with it. One turned evil after it really
##     rang keeps that toll, and where a real one wouldn't wait, nor does the fake (Beadle on #1781);
##   - the town's odds that a real one has rung grow by the night, and never reach certain.
##   godot --headless --path . --script res://tools/test_sexton_bell.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Sexton = preload("res://sim/roles/sexton.gd")
const Evil = preload("res://sim/evil.gd")
const Mind = preload("res://sim/mind.gd")
const Tuning = preload("res://sim/tuning.gd")
const Gifts = preload("res://sim/gifts.gd")
const CaughtOut = preload("res://sim/caught_out.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const TakeBack = preload("res://sim/take_back.gd")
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
	_told_home()
	_moved()
	_taken_as_cover()
	_turned()
	_odds()
	print("Sexton bell: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _real() -> void:
	var s: Dictionary = Seeds.search_deal(func(g):
		var sx: Array = g.w.living_good().filter(func(n): return n.role == "sexton")
		var rd: Array = g.w.living_good().filter(func(n): return C.role_def(n.role).is_ongoing_info() and C.role_def(n.role).min_gift_day <= 1 and not C.role_def(n.role).requires_execution)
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
	# Injected: the same person, known for a Chronicler, who reads on the second night alone (Codex on #1781).
	sx.known_claims[s.rd.id] = {"role": "chronicler", "day": 1}
	var ahead: Array = [1, 2, 3].map(func(nd):
		w.day = nd
		return Sexton.reading_ahead(w, sx) != "")
	w.day = 1
	# Injected again, as a Gravedigger, who reads only after a hanging (Beadle, Jan 1).
	sx.known_claims[s.rd.id] = {"role": "gravedigger", "day": 1}
	w.executed_today = ""
	var unhanged: String = Sexton.reading_ahead(w, sx)
	w.executed_today = d.id
	check(unhanged == "" and Sexton.reading_ahead(w, sx) == s.rd.id, "a Gravedigger gives it one only on a night after a hanging")
	w.executed_today = ""
	sx.known_claims[s.rd.id] = {"role": s.rd.role, "day": 1}
	check(ahead == [false, true, false], "a Chronicler gives it one only on the second night, not once its reading is in (%s)" % [ahead])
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
	var minions: Array = w.case_script.minions
	w.case_script.minions = ["changeling", "maniac"]
	check(Sexton._fake_parts(w, n) == Sexton._toll_parts(w) and Sexton._fake_parts(w, n) == Sexton.tonight_parts(w, n), "on a script with nothing to wait for, it weighs the night as a real one would")
	w.case_script.minions = minions
	check(float(Sexton._fake_parts(w, n).covers) == 0.0, "no Poisoner's work to cover: it holds on")
	var rd = w.living_good().filter(func(x): return C.role_def(x.role).is_ongoing_info() and C.role_def(x.role).min_gift_day <= 1 and not C.role_def(x.role).requires_execution)[0]
	Seeds.inject_claim(rd, rd.role)
	w.evil_plan["poisoned"] = {rd.id: [2]}
	check(float(Sexton._fake_parts(w, n).covers) > 0.0, "its Poisoner struck a claimed reader tonight: it means to cover that")
	var was: String = rd.claimed_role
	rd.claimed_role = "chronicler"  # injected, as above
	w.evil_plan["poisoned"] = {rd.id: [2, 3]}
	w.day = 3
	check(not Sexton._poisoned_reader(w, n), "a Chronicler struck after its one reading is no reading to cover")
	rd.claimed_role = "gravedigger"
	check(not Sexton._poisoned_reader(w, n), "nor is a Gravedigger struck on a day nobody hanged")
	w.executed_today = w.living_good().filter(func(x): return x != rd)[0].id
	check(Sexton._poisoned_reader(w, n), "but one struck after a hanging is")
	w.executed_today = ""
	rd.claimed_role = was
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

## Injected: a neighbour tells the town they saw `n` out on `night`, and it was.
func _seen_out(w, n, night: int) -> void:
	var block: String = C.BLOCKS.keys().filter(func(b): return b != n.home_block)[0]
	n.history[w.time_key(night, C.NIGHT)] = "night:" + block
	var by = w.living_good().filter(func(g): return g != n)[0]
	by.told_to["town|sighting:%s:%s:%d:%d:%s" % [by.id, n.id, night, C.NIGHT, block]] = true

func _tolls(n) -> Array:
	return n.info_log.filter(func(e): return str(e.get("role", "")) == "sexton" and not e.get("disowned", false))

## A Minion with a gift that stays home and the Sexton both in evil's pool, so nobody good holds either.
func _spare_deal() -> Dictionary:
	return Seeds.search_deal(func(g):
		var ms: Array = g.w.evil_team().filter(func(m): return m.id != g.w.demon_id)
		var stays: Array = g.w.bluffs.filter(func(r): return r in ["seer", "dowser", "archivist", "clerk", "augur", "surveyor", "magistrate"])
		return {} if ms.is_empty() or stays.is_empty() or not "sexton" in g.w.bluffs else {"m": ms[0], "was": stays[0]}, 10)

func _told_home() -> void:
	var s: Dictionary = _spare_deal()
	check(not s.is_empty(), "a Minion with the Sexton in evil's pool (setup only)")
	if s.is_empty():
		return
	var w = s.g.w
	var m = s.m
	w.evil_plan["bluffs"][m.id] = "sexton"
	m.claimed_role = "sexton"
	w.day = 4
	_seen_out(w, m, 1)
	_seen_out(w, m, 2)
	var def = C.role_def("sexton")
	var before: bool = def.uses_night_duty_alibi(w, m, 2, true)
	CaughtOut.note_home_told(w, m, 2)
	check(before and not def.uses_night_duty_alibi(w, m, 2, true), "the bell can't explain a night it told the town it was home")
	check(Sexton._walk_to_cover(w, m) == 1, "another night it was seen out, it still can")
	# A toll it had already chosen for that night: gone if nobody has heard of it, and kept if somebody has (Beadle on #1781).
	for heard in [false, true]:
		s = _spare_deal()
		w = s.g.w
		m = s.m
		w.evil_plan["bluffs"][m.id] = "sexton"
		w.day = 2
		w.phase = C.NIGHT
		w.decision_draw_override = func(_d, _p, _id, topic, _t, _e, draw, _c): return 0.0 if topic == "sexton_toll" else draw
		Evil.make_fake_info(w)
		var listed: Callable = func(): return w.dlog.entries.filter(func(e): return e["type"] == "fake_info" and e["actor"] == m.id and str(e["data"].get("role", "")) == "sexton").size()
		var chosen: bool = int(m.dialogue_memory.get("fake_toll_night", -1)) == 2 and listed.call() == 1
		w.day = 3
		w.phase = C.EVENING
		if heard:
			m.told_to["%s|%s" % [w.living_good()[0].id, Gifts.telling_key(_tolls(m)[0])]] = true
		CaughtOut.note_home_told(w, m, 2)
		w.day = 4
		m.claimed_role = "sexton"
		var facts: Array = []
		def.on_bluff_public(w, m, [], facts, Mind)
		if heard:
			check(chosen and facts.size() == 1 and int(facts[0].day) == 2, "a toll somebody has heard of stays, though it then told the town it was home")
		else:
			check(chosen and facts.is_empty() and _tolls(m).is_empty() and listed.call() == 0, "one nobody has heard of goes, and isn't on the list of lies told")
			_seen_out(w, m, 3)
			w.day = 5
			w.phase = C.NIGHT
			def.generate_bluff_reading(w, m, w.evil_plan, "", null, [])
			check(int(m.dialogue_memory.get("fake_toll_night", -1)) == 3 and _tolls(m).size() == 1, "and it can take another night it was seen out")

## A toll moved before anyone heard it: the old night leaves the list of lies told, and its good self goes by the new one (Codex on #1781).
func _moved() -> void:
	var s: Dictionary = _spare_deal()
	if s.is_empty():
		return
	var w = s.g.w
	var m = s.m
	w.evil_plan["bluffs"][m.id] = "sexton"
	w.day = 2
	w.phase = C.NIGHT
	w.decision_draw_override = func(_d, _p, _id, topic, _t, _e, draw, _c): return 0.0 if topic == "sexton_toll" else draw
	Evil.make_fake_info(w)
	w.day = 3
	Mind._shadow_own_info(w, m)
	var nights: Callable = func(log: Array): return log.filter(func(e): return str(e.get("role", "")) == "sexton").map(func(e): return int(e.data.night))
	var before: Array = nights.call(m.shadow.info_log) if m.shadow != null else []
	_seen_out(w, m, 1)
	C.role_def("sexton").on_taken_as_cover(w, m)
	check(before == [2] and nights.call(m.shadow.info_log) == [1], "its good self goes by the night the toll moved to (%s)" % [before])
	var listed: Array = nights.call(w.dlog.entries.filter(func(e): return e["type"] == "fake_info" and e["actor"] == m.id).map(func(e): return e["data"]))
	check(listed == [1], "and only that night is on the list of lies told (%s)" % [listed])

func _taken_as_cover() -> void:
	# Before the town: a claim taken back for the Sexton.
	var s: Dictionary = _spare_deal()
	if s.is_empty():
		return
	var w = s.g.w
	var m = s.m
	w.good_lies = true
	w.day = 4
	w.phase = C.EVENING
	w.meeting = {"nominated": [], "block": "", "accusations": []}
	w.evil_plan["bluffs"][m.id] = s.was
	MindMeeting._go_public(w, m, [], [], true, true, true)
	_seen_out(w, m, 2)
	check(TakeBack._fits(w, m, "sexton"), "the Sexton would explain the night it was seen out")
	var lines: Array = []
	var facts: Array = []
	TakeBack.take_back(w, m, "sexton", "test", lines, facts)
	var told: Array = facts.filter(func(f): return str(f.get("duty", "")) == "sexton")
	check(_tolls(m).size() == 1 and int(_tolls(m)[0].day) == 2 and told.size() == 1 and int(told[0].day) == 2, "taking its claim back for the Sexton, it tells of the bell on that night")
	# Before it has claimed anything: the gift it switches to.
	s = _spare_deal()
	w = s.g.w
	m = s.m
	w.day = 4
	w.evil_plan["bluffs"][m.id] = s.was
	_seen_out(w, m, 2)
	CaughtOut.take(w, m, "sexton", [2], "test")
	check(_tolls(m).size() == 1 and int(m.dialogue_memory.get("fake_toll_night", -1)) == 2, "nor does one that switches to it unclaimed leave the night unexplained")

func _turned() -> void:
	var s: Dictionary = Seeds.search_deal(func(g):
		var sx: Array = g.w.living_good().filter(func(n): return n.role == "sexton")
		return {} if sx.is_empty() else {"sx": sx[0]}, 10)
	check(not s.is_empty(), "a deal with a real Sexton (setup only)")
	if s.is_empty():
		return
	var w = s.g.w
	var sx = s.sx
	var def = C.role_def("sexton")
	w.day = 1
	w.phase = C.NIGHT
	w.decision_draw_override = func(_d, _p, _id, topic, _t, _e, draw, _c): return 0.0 if topic == "sexton_toll" else draw
	check(def.try_toll(w, sx, Mind), "it rings on the first night")
	sx.history[w.time_key(1, C.NIGHT)] = "night:" + sx.home_block
	w.turn_evil(sx, "test")
	w.day = 2
	check(def.generate_bluff_reading(w, sx, w.evil_plan, "", null, []).is_empty(), "turned evil, it fakes no second toll")
	w.day = 4
	w.phase = C.EVENING
	_seen_out(w, sx, 2)
	sx.claimed_role = "sexton"
	check(Sexton._walk_to_cover(w, sx) == -1 and not def.uses_night_duty_alibi(w, sx, 2, true), "nor moves it to another night it was seen out")
	check(def.uses_night_duty_alibi(w, sx, 1, true), "the night it really rang is still explained")
	var line: Dictionary = def.night_duty_alibi(w, sx, 1, true, sx.home_block, Mind, C.block_name)
	check(int(line.fact.day) == 1 and _tolls(sx).size() == 1 and not _tolls(sx)[0].get("fake", false) and not sx.dialogue_memory.has("fake_toll_night"), "by its one real toll")
	var facts: Array = []
	def.on_bluff_public(w, sx, [], facts, Mind)
	check(facts.size() == 1 and int(facts[0].day) == 1, "which it tells the town of once the bell has worn off")

func _odds() -> void:
	var nights: Array = [{"living": 9, "dead": 1, "executed_today": false}, {"living": 7, "dead": 3, "executed_today": true},
		{"living": 5, "dead": 5, "executed_today": true}, {"living": 4, "dead": 6, "executed_today": true}]
	var by: Array = range(1, 5).map(func(k): return Sexton.rung_by(nights.slice(0, k), ["poisoner", "scion"]))
	check(by[0] < by[1] and by[1] < by[2] and by[3] < 1.0 and by[3] <= Tuning.Roles.SEXTON.toll_sure_at_most, "the town's odds grow by the night, and stop short of certain (%s)" % [by])
	check(Sexton.rung_by(nights.slice(0, 2), ["changeling"]) > by[1], "a script with nothing to wait for expects it sooner")
