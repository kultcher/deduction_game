## "Good townsfolk may lie", in the judge (workshop/good_liars.gd; docs/design/good_lies.md, section 11):
##   - someone whose modest claim can't be true may still be good, only evil does it more often (Tuning.Workshop.GOOD_LIAR_ODDS);
##   - someone who has stood by it through a whole meeting they could speak at, since another claimed the same gift, isn't given that;
##     They must have lived to it, and a listener goes by the claims they've heard as well as by a case's;
##   - a claim nothing contradicts, and a claim of any other gift, are weighed as ever; and so is everything with the switch off;
##   - a modest claim is no word on where its claimant spends their nights;
##   - a Registrar's answer that clashes with one may have caught someone good lying, too;
##   - the Clerk, Rumormonger and Surveyor are allowed for in the same way once good people may claim them (SafetyLie.with_readings), and a reading told as
##     one of them may be made up (Tuning.Workshop.GOOD_LIAR_READING_DOUBT). What a Medium says someone was is never taken for that person's lie.
## A real holder of the Martyr, and another good soul who claims it, as a safety lie would (sim/safety_lie.gd).
##   godot --headless --path . --script res://tools/test_good_liars.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const GoodLiars = preload("res://workshop/good_liars.gd")
const SafetyLie = preload("res://sim/safety_lie.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")
const Solver = preload("res://workshop/solver.gd")
const Connections = preload("res://workshop/connections.gd")
const Caches = preload("res://workshop/caches.gd")
const ScriptDef = preload("res://sim/script_def.gd")

var checks := 0
var fails := 0
var view: Dictionary
var listener: Dictionary


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_run()
	print("Good liars in the judge: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _event(kind: String, who: String, day: int, role: String) -> Dictionary:
	return {"kind": kind, "by": who, "subjects": [who], "at": {"day": day, "phase": "evening"}, "data": {"role": role}}


## What the listener makes of everyone, with these public claims and cards besides what they held.
func _judge(on: bool, claims: Array, cards: Array = [], day: int = 2) -> Dictionary:
	var v: Dictionary = view.duplicate(true)
	v.day = day
	v.erase("good_lies")
	if on:
		v["good_lies"] = true
	v.timeline.events = v.timeline.events.filter(func(e): return str(e.kind) != "public_claim") + claims
	v.cards = v.cards.filter(func(c): return not str(c.kind) in ["claim", "report", "sighting", "alibi"]) + cards
	Caches.clear_all()
	var held: Array = v.cards.filter(func(c): return not c.get("context_only", false)).map(func(c): return str(c.id))
	return Connections.refresh(v, Solver.empty_case(), listener, held).posterior


func _claim(who: String, role: String, day: int = 2) -> Dictionary:
	return {"id": "said:%s:%s" % [who, role], "fact_id": "said:%s:%s" % [who, role], "kind": "claim", "source": who, "subject": who, "subjects": [who], "role": role, "data": {}, "night": -1,
		"observed_at": {"day": day, "phase": "evening"}, "text": "claims"}


func _run() -> void:
	var script := func():
		var s = ScriptDef.default_script()
		s.forced = ["martyr"]
		s.town.append("registrar")   # for its answer, below
		return s
	# Setup only: a good Martyr with a judged view, and two others living.
	var f: Dictionary = Seeds.search(2, func(g):
		var m = g.w.living_with_role("martyr")
		if m == null or m.is_evil() or not g._workshop_plans.get(m.id + ":good", {}).has("prepared"):
			return {}
		var others: Array = g.w.living_good().filter(func(n): return n != m)
		return {"m": m, "x": others[0], "y": others[1]} if others.size() >= 2 else {}, 7, Seeds.SEEDS_FROM, 40, script)
	check(not f.is_empty(), "a good Martyr and two others")
	if f.is_empty():
		return
	view = f.g._workshop_plans[f.m.id + ":good"].prepared.view
	listener = f.g._workshop_plans[f.m.id + ":good"].prepared.listener
	var me: String = f.m.id
	var x: String = f.x.id
	var y: String = f.y.id
	var said: Array = [_event("public_claim", x, 2, "martyr")]
	var bare: float = _judge(true, [])[x]
	var off: float = _judge(false, said)[x]
	var by := {}
	for odds in [10.0, 4.0, 2.5, 1.5]:
		GoodLiars.odds = odds
		by[odds] = _judge(true, said)[x]
	GoodLiars.odds = GoodLiars.Tuning.Workshop.GOOD_LIAR_ODDS
	print("  the real Martyr on someone else who claims it: %.3f before, %.3f with the switch off; on, evil likelier by 10, 4, 2.5 and 1.5: %s" % [bare, off, by.values().map(func(p): return snappedf(p, 0.001))])
	check(off > 0.9, "with the switch off, a rival for their own gift is all but certainly evil")
	check(by[10.0] < off and by[4.0] < by[10.0] and by[2.5] < by[4.0] and by[1.5] < by[2.5] and by[1.5] > bare, "with it on they may be good and lying, the likelier the less evil does it, but look worse for it")
	# Standing by it.
	var both: Array = [_event("public_claim", x, 2, "martyr"), _event("public_claim", me, 2, "martyr")]
	var same_day: float = _judge(true, both)[x]
	var next_day: float = _judge(true, both, [], 3)[x]
	var stood: float = _judge(true, both, [], 4)[x]
	check(same_day < 0.9 and next_day < 0.9 and stood > 0.9, "but not once they've stood by it through the next meeting (%.3f, %.3f, then %.3f)" % [same_day, next_day, stood])
	var mute: Array = both + [_event("silenced", x, 3, "")]
	check(_judge(true, mute, [], 4)[x] < 0.9 and _judge(true, mute, [], 5)[x] > 0.9, "one at which they were silenced doesn't count")
	# Heard by townsfolk, with no case before them: their own judgement holds the public claims apart from the record.
	var heard := func(day: int) -> float:
		view["public_claim_events"] = both
		var p: float = _judge(true, [], [_claim(x, "martyr")], day)[x]
		view.erase("public_claim_events")
		return p
	var fresh: float = heard.call(3)
	var kept: float = heard.call(4)
	check(fresh < 0.9 and kept > 0.9, "and so it is for someone judging by what they've heard (%.3f, then %.3f)" % [fresh, kept])
	# Dead before they could answer.
	var ticks: Dictionary = view.timeline.death_ticks
	view.timeline["death_ticks"] = ticks.merged({x: 2 * 4 + 3}, true)
	var dead: float = _judge(true, both, [], 5)[x]
	view.timeline["death_ticks"] = ticks
	check(dead < 0.9, "one who died before the next meeting never had the chance to take it back (%.3f)" % dead)
	# Another gift, or nothing against it.
	var seer: Array = [_event("public_claim", x, 2, "seer")]
	check(is_equal_approx(_judge(true, seer)[x], _judge(false, seer)[x]), "a claim of the Seer is weighed as ever")
	var sexton: Array = [_event("public_claim", x, 2, "sexton")]
	check(is_equal_approx(_judge(true, sexton)[x], _judge(false, sexton)[x]), "and so is a modest claim nothing contradicts")
	# Two others claiming it, to someone who holds neither: at most one lies.
	var theirs: String = str(listener.knowledge.own_role)
	listener = listener.duplicate(true)
	listener.knowledge["own_role"] = ""
	var pair: Array = [_event("public_claim", x, 2, "sexton"), _event("public_claim", y, 2, "sexton")]
	var on_pair: Dictionary = _judge(true, pair)
	var off_pair: Dictionary = _judge(false, pair)
	print("  two others claiming the Sexton: %.3f and %.3f with the switch off, %.3f and %.3f on" % [off_pair[x], off_pair[y], on_pair[x], on_pair[y]])
	check(on_pair[x] < off_pair[x] and on_pair[y] < off_pair[y], "two rival claims say less against either")
	listener.knowledge["own_role"] = theirs
	# Out at night.
	var home: String = str(view.people.filter(func(p): return p.id == y)[0].home)
	var seen: Dictionary = {"id": "saw", "fact_id": "saw", "kind": "sighting", "source": "player", "subject": x, "subjects": [x], "block": home, "night": 1, "observed_at": {"day": 1, "phase": "night"}, "text": "saw"}
	var out: Array = [_claim(x, "sexton"), seen]
	var out_on: float = _judge(true, sexton, out)[x]
	var out_off: float = _judge(false, sexton, out)[x]
	print("  a claimed Sexton seen out: %.3f with the switch off, %.3f on" % [out_off, out_on])
	check(out_on < out_off, "seen out, a modest claimant may be hiding a gift that walks")
	# A Registrar's answer. Injected: y may not be one, but claims it.
	var denies: Dictionary = {"id": "reg", "fact_id": "reg", "kind": "report", "source": y, "subject": y, "subjects": [x], "role": "registrar", "data": {"roles": ["sexton", "martyr", "seer"], "target": x, "yes": false}, "night": 1,
		"observed_at": {"day": 1, "phase": "night"}, "text": "no Sexton"}
	var both_said: Array = sexton + [_event("public_claim", y, 2, "registrar")]
	var reg_on: float = _judge(true, both_said, [_claim(x, "sexton"), denies])[x]
	var reg_off: float = _judge(false, both_said, [_claim(x, "sexton"), denies])[x]
	print("  a claimed Sexton a Registrar denies: %.3f with the switch off, %.3f on" % [reg_off, reg_on])
	check(reg_on < reg_off - 0.01, "a Registrar's denial may have caught someone good lying")

	# The gifts with a reading.
	for role in SafetyLie.WITH_READING:
		listener.knowledge["own_role"] = ""
		var rivals: Array = [_event("public_claim", x, 2, role), _event("public_claim", y, 2, role)]
		var before: float = _judge(true, rivals)[x]
		var usual: float = _judge(false, rivals)[x]
		SafetyLie.with_readings = true
		var after: float = _judge(true, rivals)[x]
		var off_still: float = _judge(false, rivals)[x]
		SafetyLie.with_readings = false
		print("  two others claiming the %s: %.3f, %.3f once good people may" % [role, before, after])
		check(is_equal_approx(before, usual) and is_equal_approx(off_still, usual) and after < usual, "%s: a contested claim may be a good person's lie, only once they may tell one, with the switch on" % role)
	listener.knowledge["own_role"] = theirs
	# The real holder of one of them, and the same of a gift with none.
	listener.knowledge["own_role"] = "clerk"
	SafetyLie.with_readings = true
	var clerk: float = _judge(true, [_event("public_claim", x, 2, "clerk")])[x]
	SafetyLie.with_readings = false
	listener.knowledge["own_role"] = theirs
	print("  a real Clerk on someone else who claims it: %.3f" % clerk)
	check(clerk > by[4.0] + 0.05 and clerk < off, "a false claim of a gift with a reading looks worse than a modest one, as evil makes more of them, but not certain")
	# Their readings.
	var plan: Dictionary = f.g._workshop_plans[me + ":good"]
	var doubt := func(on: bool, role: String, relay: bool = false) -> float:
		var p: Dictionary = plan.duplicate(false)
		p["prepared"] = plan.prepared.duplicate(false)
		var v: Dictionary = view.duplicate(true)
		v.erase("good_lies")
		if on:
			v["good_lies"] = true
		var card: Dictionary = {"id": "told", "fact_id": "told", "kind": "report", "source": x, "subject": x, "subjects": [x], "role": role, "data": {}, "night": 0, "observed_at": {"day": 0, "phase": "night"}, "text": "told"}
		if relay:
			card["relay_source"] = y
		v.cards = [card]
		p.prepared["view"] = v
		return float(SourceDoubt.derive(p).honest.get(x + ":0", 0.0))
	SafetyLie.with_readings = true
	for role in SafetyLie.WITH_READING:
		var base: float = doubt.call(false, role)
		var now: float = doubt.call(true, role)
		check(is_equal_approx(now, 1.0 - (1.0 - base) * (1.0 - GoodLiars.made_up)) and now > base, "%s: its reading may be made up, on top of any poison (%.3f, then %.3f)" % [role, base, now])
	check(is_equal_approx(doubt.call(true, "seer"), doubt.call(false, "seer")), "a Seer's is doubted as ever")
	check(is_equal_approx(doubt.call(true, "clerk", true), doubt.call(false, "clerk", true)), "and so is one a Medium passes on from the dead")
	var told: Dictionary = _claim(x, "clerk")
	var passed: Dictionary = told.merged({"relay_source": y})
	check(GoodLiars.modest(told) and not GoodLiars.modest(passed) and GoodLiars.without([told, passed], [x, "clerk"]) == [passed], "what a Medium says someone was isn't that person's lie")
	SafetyLie.with_readings = false
	check(not GoodLiars.modest(told) and is_equal_approx(doubt.call(true, "clerk"), doubt.call(false, "clerk")), "until good people may claim these gifts, none of that applies")
