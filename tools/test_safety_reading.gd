## Hiding behind a gift with a reading (sim/safety_lie.gd; docs/design/good_lies.md, sections 6 and 7; Michael, Dec 29): the Clerk, Rumormonger and Surveyor,
## the Magistrate and the Psychologist (Michael, Jan 1).
##   - off until the judge knows of it: then only the modest gifts are claimed;
##   - someone who claims one keeps the reading back at first, and says so;
##   - asked for it at the podium, called on or in private, they make up one that only says what they already believe, once, and keep to it;
##   - with none to be had they go on keeping it back, and it counts as a refusal;
##   - a Magistrate has one for each meeting with a nomination that counts, tells of those it can, and keeps the others back;
##   - a Psychologist says at first that nothing has come of it, then that nothing was false on a day it believes in everyone it heard; never a pair;
##   - they don't believe it themselves or argue from it, it's gone once they take the lie back, and nobody they doubt is ever spoken for.
## A real deal found by its cast. The draws, what the liar thinks of people and the claims it repeats are made here, and say so.
##   godot --headless --path . --script res://tools/test_safety_reading.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Lie = preload("res://sim/safety_lie.gd")
const TakeBack = preload("res://sim/take_back.gd")
const Podium = preload("res://sim/mind_podium.gd")
const CallOn = preload("res://sim/mind_call_on.gd")
const Withheld = preload("res://sim/mind_withheld.gd")
const Mind = preload("res://sim/mind.gd")
const Psychologist = preload("res://sim/roles/psychologist.gd")
const Gifts = preload("res://sim/gifts.gd")
const OwnGiftDoubt = preload("res://workshop/own_gift_doubt.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var _seed := FixtureSeeds.SEEDS_FROM
var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run()
	print("Made up to stay safe: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## A good Seer, unclaimed, and three living good people, on a deal with a street of two or more that the Seer doesn't live on. On day 2 it claims
## `role` before the town. `trusted`: how many of the others it believes in (injected).
func _hiding(role: String, trusted: int) -> Dictionary:
	var f: Dictionary = FixtureSeeds.search_deal(func(g):
		var s = g.w.living_with_role("seer")
		return {"s": s} if s != null and not s.is_evil() and not C.role_def("surveyor")._eligible_blocks(g.w, s).is_empty() \
			and g.w.living_good().any(func(n): return n != s and not n.role in C.START_ROLES + ["martyr"]) else {}, 7, _seed)
	if f.is_empty():
		return f
	var w = f.g.w
	var s = f.s
	_seed = int(f.seed)
	w.good_lies = true
	w.day = 2
	w.phase = C.EVENING
	w.meeting = {"nominated": [s.id], "accusations": [], "block": ""}
	f["others"] = w.living_good().filter(func(n): return n != s)
	# Injected: someone's true claim, someone who owned to the first Burden on the script, and what the Seer thinks of everyone.
	f["claimant"] = f.others.filter(func(n): return not n.role in C.START_ROLES + ["martyr"])[0]
	FixtureSeeds.inject_claim(f.claimant, str(f.claimant.role))
	w.public_claims.append({"day": 1, "who": f.claimant.id, "role": f.claimant.role})
	w.burden_claims[str(w.case_script.secrets[0]) + ":public"] = [f.claimant.id]
	var order: Array = [f.claimant] + f.others.filter(func(n): return n != f.claimant)
	w.public_log.append({"day": 1, "kind": "nomination", "subjects": [order[1].id], "by": order[0].id})   # the day 1 meeting's first
	f["order"] = order
	var chance: Dictionary = {}
	for p in w.npcs:
		s.suspicion[p.id] = 0.0   # what votes go by runs far lower, and says nothing here
		chance[p.id] = 0.05 if order.find(p) in range(trusted) else 0.4
	if role == "surveyor" and trusted > 0:   # a street it believes in, whoever lives there
		var block: String = C.role_def("surveyor")._eligible_blocks(w, s)[0]
		for p in w.npcs:
			chance[p.id] = 0.05 if p.home_block == block else 0.4
	if role == "psychologist":   # injected: what two of them told it on day 1
		_told(f, 1, [order[0], order[1]])
	s.set_meta(OwnGiftDoubt.META, {"posterior": chance, "result": {}, "delusion": {"own": -1.0, "of": {}}, "demon": {}})
	f["chance"] = chance
	Lie.tell(w, s, role, f.get_or_add("lines", []), f.get_or_add("facts", []))
	return f

## Injected: on `day`, each of `who` tells the Seer they stayed home that night.
func _told(f: Dictionary, day: int, who: Array) -> void:
	var now: int = f.g.w.day
	f.g.w.day = day
	for p in who:
		Psychologist.record_heard(f.g.w, f.s, p.id, {"kind": "alibi", "subject": [p.id], "source": p.id, "home": true, "day": day, "phase": C.NIGHT, "block": p.home_block,
			"text": "%s says they were home." % p.name}, false)
	f.g.w.day = now

func _made(s) -> Array:
	return s.info_log.filter(func(e): return Lie.is_made_up(e))

func _run() -> void:
	# Which gifts it may take.
	var f: Dictionary = _hiding("clerk", 2)
	check(not f.is_empty(), "a good Seer with someone else's claim to repeat (setup only)")
	if f.is_empty():
		return
	var picks := func(on: bool, real: String = "seer") -> Array:
		var g: Dictionary = _hiding("clerk", 2)
		g.s.claim_public = false
		g.s.claimed_role = ""
		g.s.dialogue_memory.erase("safety_lie")
		g.s.role = real   # injected, for a Monitor: what it has to hide is all that counts here
		g.g.w.public_claims = g.g.w.public_claims.filter(func(pc): return pc.who != g.s.id)
		for role in Lie.WITH_READING:
			if not role in g.g.w.case_script.town:
				g.g.w.case_script.town.append(role)   # injected: all of them on the script
		var seen: Array = []
		g.g.w.decision_draw_override = func(_d, _p, _who, topic, _t, _e, draw, n):
			if topic == "safety_lie_as":
				seen.append(n)
			return 0.0 if topic == "safety_lie" else draw
		Lie.with_readings = on
		Lie.choose(g.g.w, g.s)
		Lie.with_readings = false
		return seen
	var few: Array = picks.call(false)
	var more: Array = picks.call(true)
	check(few.size() == 1 and more.size() == 1 and int(more[0]) > int(few[0]), "more gifts to hide behind, once it's switched on (%s, then %s)" % [few, more])
	# The Demon wants a Magistrate as much as a Monitor, so a Monitor gains nothing by claiming it (Beadle on #1808), nor the Psychologist.
	var monitor: Array = picks.call(true, "monitor")
	check(monitor.size() == 1 and int(monitor[0]) == int(more[0]) - 2 and int(monitor[0]) > int(few[0]), "a Monitor has two fewer, not the Magistrate or Psychologist, and still the spent ones (%s)" % [monitor])

	for role in Lie.WITH_READING:
		var name: String = C.role_name(role)
		f = _hiding(role, 2)
		var w = f.g.w
		var s = f.s
		check(Lie.standing(s) == role and _made(s).is_empty() and not f.facts.any(func(x): return x.kind == "info"), "%s: it claims the gift and tells no reading" % name)
		check(Podium.options(w, s).gift == "readings", "%s: which the Demonologist can press it for" % name)
		var truth: Array = s.info_log.duplicate()
		var out: Dictionary = Podium.press_readings(w, s)
		var made: Array = _made(s)
		check(out.outcome == "readings" and made.size() == 1 and made[0].shared and out.facts.filter(func(x): return x.kind == "info").size() == 1 and truth.all(func(e): return not e.get("shared", false)), "%s: pressed, it gives one made-up reading, and not its own" % name)
		if made.is_empty():
			continue
		print("  \"%s\"" % made[0].text)
		check(Gifts.implicated(made[0]).is_empty() and Gifts.clears(made[0]).all(func(id): return f.chance[id] <= 0.15), "%s: it points at nobody, and speaks only for people it believes in" % name)
		# A gift that reads night after night can always be pressed for more, a real one too.
		check(Podium.press_readings(w, s).outcome == "nothing_new" and _made(s).size() == 1 and Podium.options(w, s).gift == ("readings" if role in ["magistrate", "psychologist"] else ""), "%s: asked again, it has no more to tell" % name)
		Mind.update_from_own_info(w)
		check(not s.ledger.has(Mind.info_eid(s.id, made[0])), "%s: it takes nothing from its own invention" % name)
		check(w.dlog.entries.any(func(e): return e.type == "safety_reading" and e.actor == s.id), "%s: the reason is logged" % name)
		TakeBack.take_back(w, s, s.role, "test", [], [], "truth")
		check(made[0].get("disowned", false) and s.claimed_role == "seer", "%s: and it falls when the claim is taken back" % name)

		# With nobody it believes in.
		var h: Dictionary = _hiding(role, 0)
		check(Podium.press_readings(h.g.w, h.s).outcome == "refused" and _made(h.s).is_empty(), "%s: believing in nobody, it goes on keeping the reading back" % name)
		var called: Dictionary = CallOn.respond(h.g.w, h.s)
		check(called.outcome in ["deferred", "deflected"] and h.g.w.withheld_refusals.any(func(r): return r.claimant == h.s.id and r.claim.role == role), "%s: called on, that's a refusal, as it would be for anyone" % name)

		# Called on, and asked in private.
		var c: Dictionary = _hiding(role, 2)
		check(CallOn.respond(c.g.w, c.s).outcome == "shared" and _made(c.s).size() == 1, "%s: called on, it gives a harmless one too" % name)
		var p: Dictionary = _hiding(role, 2)
		p.g.w.decision_draw_override = func(_d, _p, _who, topic, _t, _e, draw, _n): return 0.0 if topic == "answer_withheld_private" else draw
		var asker = p.others[-1]
		var told: Dictionary = Withheld.answer_private(p.g.w, p.s, asker, {"role": role, "claimed_day": 1})
		check(told.outcome == "shared" and _made(p.s).size() == 1 and asker.ledger.has(Mind.info_eid(p.s.id, _made(p.s)[0])), "%s: asked in private, it tells the asker" % name)
		Podium.press_readings(p.g.w, p.s)
		check(_made(p.s).size() == 1 and _made(p.s)[0].shared, "%s: and tells the town the same one" % name)

	_magistrate()
	_psychologist()

	# To a Demonologist it trusts with the truth, the made-up reading isn't its own.
	f = _hiding("clerk", 2)
	Podium.press_readings(f.g.w, f.s)
	var gift: Dictionary = Mind.answer_gift(f.g.w, f.s, 4)
	check(gift.facts.any(func(x): return x.kind == "claim" and x.role == "seer") and not gift.facts.any(func(x): return x.kind == "info" and str(x.get("role", "")) == "clerk"), "telling the Demonologist the truth in private, it doesn't repeat the invention")

## A Magistrate's readings, one for each meeting: the first nomination each day is set by hand.
func _magistrate() -> void:
	var f: Dictionary = _hiding("magistrate", 3)
	var w = f.g.w
	var s = f.s
	var nominate := func(day: int, by, who) -> void:
		w.public_log.append({"day": day, "kind": "nomination", "subjects": [who.id], "by": by.id})
	var days := func() -> Array: return _made(s).map(func(e): return [int(e.day), e.get("shared", false)])
	Podium.press_readings(w, s)
	w.day = 4
	nominate.call(2, f.order[3], f.order[0])   # someone it doesn't believe in
	nominate.call(3, f.order[1], f.order[2])
	check(Lie.owes(w, s) == {"role": "magistrate", "day": 2}, "Magistrate: after two more meetings it has more to tell")
	var out: Dictionary = Podium.press_readings(w, s)
	check(out.outcome == "readings" and days.call() == [[1, true], [3, true]], "Magistrate: it tells of the pair it believes in, and not of the other (%s)" % [days.call()])
	check(_made(s).all(func(e): return e.data.same and Gifts.implicated(e).is_empty()), "Magistrate: always the same side")
	check(Podium.press_readings(w, s).outcome == "refused", "Magistrate: pressed for the other, it keeps it back")
	w.day = 5
	check(days.call().size() == 2 and int(Lie.owes(w, s).day) == 2, "Magistrate: a day nobody nominated, it has nothing new")
	nominate.call(5, s, f.order[1])
	w.day = 6
	check(Lie.readings(w, s).is_empty(), "Magistrate: nor for a nomination of its own")

## A Psychologist's readings, one for each day it heard enough. What it was told, and by whom, is set by hand.
func _psychologist() -> void:
	var f: Dictionary = _hiding("psychologist", 3)
	var w = f.g.w
	var s = f.s
	var says: Array = f.lines.map(func(l): return str(l.get("text", "")))
	check(says.size() == 2, "Psychologist: claiming it, it adds that nothing has come of it yet (%s)" % [says])
	check(_hiding("clerk", 2).lines.size() == 1, "and a Clerk adds nothing")
	_told(f, 2, [f.order[0], f.order[3]])   # one of them someone it doesn't believe in
	_told(f, 3, [f.order[2]])               # too little for a reading
	_told(f, 4, [f.order[1], f.order[2]])
	w.day = 5
	Podium.press_readings(w, s)
	check(_made(s).map(func(e): return int(e.day)) == [1, 4], "Psychologist: pressed, it tells of the days it believes in everyone it heard, and no others (%s)" % [_made(s).map(func(e): return int(e.day))])
	check(_made(s).all(func(e): return e.data.mode == "none_false" and e.data.day_heard == e.day), "Psychologist: always that nothing was false, never a pair")
	check(Podium.press_readings(w, s).outcome == "refused" and int(Lie.owes(w, s).day) == 2, "Psychologist: pressed for the rest, it keeps back the day it doesn't trust")
	# Having heard too little all along.
	f = _hiding("psychologist", 3)
	f.s.heard_statements.clear()
	check(Lie.owes(f.g.w, f.s).is_empty() and Podium.press_readings(f.g.w, f.s).outcome == "nothing_new", "Psychologist: having heard too little, it has nothing to tell, as a real one wouldn't")
