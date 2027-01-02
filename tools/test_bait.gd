## Baiting the Demon, and how wary it is of an early claim (sim/bait.gd; docs/design/good_lies.md, sections 8 and 14; Michael, Jan 1):
##   - a confident Veteran, unpressed, claims an unclaimed Seer, Dowser or Augur at the first or second meeting, with six or more alive;
##   - its readings only say that people it already believes in look good;
##   - it owns up once somebody else claims the gift, the Demon comes for it, or two nights of killing pass it by;
##   - a calm, discreet real holder may keep quiet before the town;
##   - the Demon judges each claim once, by what evil knows: false, maybe bait, or true; and it wears off by the fourth night;
##   - now and then a Minion caught in a false claim says it was bait, if nobody has claimed the Veteran;
##   - none of it happens with the switch off.
## Real deals, found by their cast. The draws, what the Veteran thinks of people and the days are set here, and say so.
##   godot --headless --path . --script res://tools/test_bait.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Bait = preload("res://sim/bait.gd")
const Lie = preload("res://sim/safety_lie.gd")
const TakeBack = preload("res://sim/take_back.gd")
const Evil = preload("res://sim/evil.gd")
const Gifts = preload("res://sim/gifts.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const OwnGiftDoubt = preload("res://workshop/own_gift_doubt.gd")
const Tuning = preload("res://sim/tuning.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0
var _seeds: Dictionary = {}

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	Bait.on = true
	_offers()
	_ends()
	_holder()
	_demon()
	_excuse()
	print("Bait: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## A deal with a good holder of each of `roles`, on the evening of the first day, with the switch on. Every draw that matters comes up yes.
func _town(roles: Array) -> Dictionary:
	var key: String = str(roles)
	var f: Dictionary = FixtureSeeds.search_deal(func(g): return {"ok": true} if roles.all(func(r): return g.w.living_with_role(r) != null and not g.w.living_with_role(r).is_evil()) else {}, 10, int(_seeds.get(key, FixtureSeeds.SEEDS_FROM)))
	_seeds[key] = int(f.seed)
	var w = f.g.w
	w.good_lies = true
	w.day = 1
	w.phase = C.EVENING
	w.meeting = {"nominated": [], "accusations": [], "block": ""}
	for r in Bait.GIFTS:
		if not r in w.case_script.town:
			w.case_script.town.append(r)   # injected: all three on the script
	w.decision_draw_override = func(_d, _p, _who, topic, _t, _e, draw, _n): return 0.0 if topic in ["bait", "lets_rival_be", "bait_excuse"] else draw
	return {"w": w, "g": f.g}

func _veteran(extra: Array = []) -> Dictionary:
	var f: Dictionary = _town(["veteran"] + extra)
	f["v"] = f.w.living_with_role("veteran")
	f.v.traits["confidence"] = 0.8
	return f

func _offers() -> void:
	var f: Dictionary = _veteran()
	check(Bait.gift(f.w, f.v) in Bait.GIFTS, "a confident Veteran, left alone, offers itself as bait")
	Bait.on = false
	check(Bait.gift(f.w, f.v) == "", "not while it's switched off")
	Bait.on = true
	f.w.good_lies = false
	check(Bait.gift(f.w, f.v) == "", "nor when good townsfolk don't lie")
	f.w.good_lies = true
	f.v.traits["confidence"] = 0.4
	check(Bait.gift(f.w, f.v) == "", "nor a shy one")
	f.v.traits["confidence"] = 0.8
	f.w.day = 3
	check(Bait.gift(f.w, f.v) == "", "nor on the third day")
	f.w.day = 1
	f.w.public_log.append({"day": 1, "kind": "accusation", "subjects": [f.v.id], "by": f.w.living()[0].id})
	check(Bait.gift(f.w, f.v) == "", "nor once it's accused")
	f.w.public_log.pop_back()
	var others: Array = f.w.living_good().filter(func(n): return n != f.v)
	for i in 3:   # set by hand: who has claimed what
		f.w.public_claims.append({"day": 1, "who": others[i].id, "role": Bait.GIFTS[i]})
	check(Bait.gift(f.w, f.v) == "", "nor with all three gifts claimed")
	f.w.public_claims.pop_back()
	check(Bait.gift(f.w, f.v) == "augur", "it takes the one nobody has")
	f = _veteran()
	f.w.decision_draw_override = func(_d, _p, _who, topic, _t, _e, draw, _n): return 0.99 if topic == "bait" else draw
	check(Bait.gift(f.w, f.v) == "" and f.v.dialogue_memory.may_bait == false, "most aren't the sort, and that's settled for the game")

	# What it says. Whom it believes in is set by hand.
	for role in Bait.GIFTS:
		for believes in [true, false]:
			f = _veteran()
			var chance: Dictionary = {}
			for p in f.w.npcs:
				chance[p.id] = 0.05 if believes else 0.4
			f.v.set_meta(OwnGiftDoubt.META, {"posterior": chance, "result": {}, "delusion": {"own": -1.0, "of": {}}, "demon": {}})
			f.w.day = 2
			for p in f.w.npcs:   # set by hand: everyone by the same place all day 1
				for ph in [C.MORNING, C.AFTERNOON, C.EVENING]:
					p.history[f.w.time_key(1, ph)] = "chapel"
			f.v.work_phases = []
			var lines: Array = []
			var facts: Array = []
			Bait.tell(f.w, f.v, role, lines, facts)
			var made: Array = f.v.info_log.filter(func(e): return Lie.is_made_up(e))
			var name: String = C.role_name(role)
			check(Bait.baiting(f.v) and f.v.claimed_role == role, "%s: it claims the gift" % name)
			if believes:
				check(not made.is_empty() and made.all(func(e): return e.shared and Gifts.implicated(e).is_empty()), "%s: with a reading nobody is hurt by, unasked (%s)" % [name, made.map(func(e): return e.text)])
			else:
				check(made.is_empty(), "%s: believing in nobody, it gives none" % name)

func _ends() -> void:
	var f: Dictionary = _veteran()
	Bait.tell(f.w, f.v, "seer", [], [])
	f.w.day = 2
	check(TakeBack.wants(f.w, f.v).is_empty(), "with nothing changed, it stands by its bait")
	f.w.public_log.append({"day": 1, "kind": "demon_death", "subjects": ["x"], "by": ""})
	check(TakeBack.wants(f.w, f.v).is_empty(), "one night's kill elsewhere isn't enough")
	f.w.public_log.append({"day": 2, "kind": "demon_death", "subjects": ["y"], "by": ""})
	f.w.day = 3
	check(str(TakeBack.wants(f.w, f.v).get("cause", "")) == "no_bite", "after two, it owns up")
	f = _veteran()
	Bait.tell(f.w, f.v, "seer", [], [])
	C.role_def("veteran").on_survive_attack(f.w, f.v)
	f.w.day = 2
	var change: Dictionary = TakeBack.wants(f.w, f.v)
	check(str(change.get("cause", "")) == "attacked" and change.now == "veteran", "attacked, it owns up at the next meeting")
	var lines: Array = []
	var facts: Array = []
	TakeBack.take_back(f.w, f.v, change.now, change.why, lines, facts, change.how, change.rival)
	check(f.v.claimed_role == "veteran" and "bait" in str(lines[0].text), "saying it was bait (%s)" % lines[0].text)
	check(f.v.info_log.any(func(e): return e.role == "veteran" and e.shared), "and tells of the attack")
	f = _veteran()
	Bait.tell(f.w, f.v, "seer", [], [])
	f.w.public_claims.append({"day": 1, "who": f.w.living_good().filter(func(n): return n != f.v)[0].id, "role": "seer"})
	check(str(TakeBack.wants(f.w, f.v).get("cause", "")) == "real_holder", "somebody else claiming the gift ends it")

func _holder() -> void:
	var f: Dictionary = _veteran(["seer"])
	var s = f.w.living_with_role("seer")
	Bait.tell(f.w, f.v, "seer", [], [])
	check(MindMeeting._public_claim_decision(f.w, s) == "", "a calm, discreet holder lets a rival's claim stand")
	s.suspicion[f.v.id] = 0.97   # set by hand: sure that it's a lie
	check(Bait.spares(f.w, s, f.v.id), "and leaves them alone")
	MindMeeting._public_accusation(f.w, s)
	check(str(f.w.stances.get(s.id, {}).get("target", "")) != f.v.id, "so it doesn't accuse them")
	check(not s.claim_public, "so its gift stays its own")
	f.w.public_log.append({"day": 1, "kind": "accusation", "subjects": [s.id], "by": f.v.id})
	check(MindMeeting._public_claim_decision(f.w, s) == "seer", "until it's accused itself")
	f.w.public_log.pop_back()
	f.w.good_lies = false
	check(MindMeeting._public_claim_decision(f.w, s) == "seer", "with good people never lying, it speaks up at once")
	f = _veteran(["seer"])
	s = f.w.living_with_role("seer")
	f.w.decision_draw_override = func(_d, _p, _who, topic, _t, _e, draw, _n): return 0.99 if topic == "lets_rival_be" else draw
	Bait.tell(f.w, f.v, "seer", [], [])
	check(MindMeeting._public_claim_decision(f.w, s) == "seer", "others speak up at once")

func _demon() -> void:
	var f: Dictionary = _veteran()
	var w = f.w
	var d = w.demon()
	Evil.ensure_scapegoat(w)
	w.bluffs.erase("seer")   # by hand: whether the gift is one of evil's own
	d.traits["insight"] = 0.5
	Bait.tell(w, f.v, "seer", [], [])
	w.phase = C.NIGHT
	var wary := func(on: bool) -> float:
		Bait.on = on
		var parts: Dictionary = Evil.kill_parts(w, d, f.v, false, false)
		Bait.on = true
		return float(parts.get("maybe_bait", 0.0))
	check(wary.call(false) == 0.0, "switched off, a claim is worth what it was")
	var by_night: Array = []
	for day in [1, 2, 3, 4]:
		w.day = day
		by_night.append(wary.call(true))
	check(by_night == [-1.0, -0.67, -0.33, 0.0], "an early claim tempts it less, and that wears off by the fourth night (%s)" % [by_night])
	w.day = 1
	d.traits["insight"] = 1.0
	check(wary.call(true) == -1.5, "a sharp Demon is half as wary again")
	d.traits["insight"] = 0.0
	check(wary.call(true) == -0.5, "a dull one half as wary")
	check(w.dlog.entries.filter(func(e): return str(e.get("type", "")) == "claim_judged" or str(e.get("data", {}).get("thinks", "")) != "").size() == 1, "it judges a claim once, and the log says what it thought")
	# Its caution after a failed attack, by hand.
	d.traits["insight"] = 0.5
	w.evil_plan["caution"] = 0.9
	var parts: Dictionary = Evil.kill_parts(w, d, f.v, false, false)
	check(parts.has("caution_low_profile") != parts.has("maybe_bait"), "it goes by that or its caution, never both")
	w.evil_plan["caution"] = 0.0
	var judged := func(change: Callable) -> String:
		w.evil_plan.erase("claims_judged")
		change.call()
		wary.call(true)
		return str(w.evil_plan.claims_judged[f.v.id + ":seer"].thinks)
	check(judged.call(func(): w.bluffs.append("seer")) == "false", "a gift evil knows nobody good was dealt is surely false")
	check(wary.call(true) <= -float(Tuning.Evil.KILL_INFO_CLAIM), "and that claim is worth nothing to it")
	w.bluffs.erase("seer")
	w.public_log.append({"day": 1, "kind": "nomination", "subjects": [f.v.id], "by": d.id})
	check(judged.call(func(): pass) == "maybe", "what's said of them after they claim makes no difference")
	f = _veteran()   # accused first, by hand
	f.w.public_log.append({"day": 1, "kind": "accusation", "subjects": [f.v.id], "by": f.w.demon().id})
	Bait.tell(f.w, f.v, "seer", [], [])
	f.w.bluffs.erase("seer")
	check(Bait._judge(f.w, f.v, "seer").thinks == "true", "pressed into it, they're believed")

func _excuse() -> void:
	var f: Dictionary = _town([])
	var w = f.w
	Evil.ensure_scapegoat(w)
	var m = w.evil_team().filter(func(x): return x.alive and x.id != w.demon_id)[0]
	if not "veteran" in w.case_script.town:
		w.case_script.town.append("veteran")
	FixtureSeeds.inject_claim(m, "seer")
	check(TakeBack.next_gift(w, m) == {"role": "veteran", "how": "bait"}, "a Minion caught in a false Seer may say it was bait")
	check(str(TakeBack.next_gift(w, m).get("how", "")) != "bait", "weighed once a game")
	w.evil_plan.erase("bait_excuse")
	w.public_claims.append({"day": 1, "who": w.living_good()[0].id, "role": "veteran"})
	check(str(TakeBack.next_gift(w, m).get("how", "")) != "bait", "never with a Veteran already claimed")
