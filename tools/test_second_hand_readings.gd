## A reading heard only second-hand (Michael, Dec 23; SharedLedger.passers): where everyone who passed it on
## is evil, they may have made it up, whoever it's about, so it says nothing of its reader.
## Checks:
##   - who the listener heard it from: a late relay before the town, in private, from two people, from the
##     reader first and then someone else, from the reader last, and through the player;
##   - the judge gets it on the card, and a reading heard from its reader is judged as before;
##   - with two passers, it's made up only where both are evil, and each says so in the role check too;
##   - across the judge's whole weighing, a reading made up by its passer tells no two towns apart (not its
##     words, its reader's gift, or its reader having claimed one; Codex on #1376);
##   - seed 3003: the Demon tells the town the late Nisha gave them an Augur reading, and the real Augur,
##     Isolde, no longer takes Nisha for the liar.
##   godot --headless --path . --script res://tools/test_second_hand_readings.gd
extends SceneTree

const Social = preload("res://sim/social.gd")
const Mind = preload("res://sim/mind.gd")
const C = preload("res://sim/content.gd")
const Ledger = preload("res://workshop/shared_ledger.gd")
const Roles = preload("res://workshop/role_constraints.gd")
const Connections = preload("res://workshop/connections.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Solver = preload("res://workshop/solver.gd")
const Caches = preload("res://workshop/caches.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_heard_from()
	_masks()
	_night_watch()
	_wakeman()
	_counts_and_monitors()
	_seed_3003()
	print("Second-hand readings: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


static func _passers(l, eid: String, presentations: Dictionary = {}, owners: Array = []) -> Dictionary:
	var receipts: Dictionary = l.ledger[eid].meta.workshop_receipts
	var fact: Dictionary = receipts.values()[0]
	return Ledger.passers(fact, ["reading:" + eid] + owners, l.ledger, presentations, l.id)


## The card for reading `eid` as the judge holds it for `l`.
static func _card(g, l, eid: String) -> Dictionary:
	var rid: String = str(l.ledger[eid].meta.workshop_receipts.keys()[0])
	var found: Array = g._workshop_plans.get(l.id + ":good", {}).get("prepared", {}).get("view", {}).get("cards", []).filter(func(c): return str(c.id) == rid)
	return found[0] if not found.is_empty() else {}


## Setup only: a living good soul with a true reading of its own that one living good soul hasn't heard, and an
## evil soul and another good one who could pass it on.
func _heard_from() -> void:
	var f: Dictionary = Seeds.search(2, func(g):
		var w = g.w
		var evil: Array = w.living().filter(func(x): return x.is_evil())
		for r in w.living_good():
			if not (str(r.role) in ["surveyor", "dowser", "augur", "chronicler", "seer", "archivist"]) or r.info_log.is_empty():
				continue
			var e: Dictionary = r.info_log[-1]
			if str(e.get("role", "")) != str(r.role) or bool(e.get("shared", false)):
				continue
			var rest: Array = w.living_good().filter(func(x): return x != r)
			for l in rest:
				if not l.ledger.has(Mind.info_eid(r.id, e)) and not evil.is_empty() and rest.size() >= 2:
					return {"reader": r.id, "listener": l.id, "evil": evil[0].id, "good": rest.filter(func(x): return x != l)[0].id}
		return {})
	check(not f.is_empty(), "a deal with a reading to pass on")
	if f.is_empty():
		return
	var g = f.g
	var w = g.w
	var r = w.by_id[f.reader]
	var l = w.by_id[f.listener]
	var a = w.by_id[f.evil]
	var b = w.by_id[f.good]
	var e: Dictionary = r.info_log[-1]
	var eid: String = Mind.info_eid(r.id, e)
	var blank: Dictionary = l.ledger.duplicate(true)

	Mind.apply_info(w, l, r, e, 0.5, a.id, false, true)
	check(_passers(l, eid).keys() == [a.id], "a late relay before the town, never heard from the reader: heard only from the one who told it")
	var eff: Dictionary = Seeds.cards_effect(g, l.id, [r.id, a.id], func(c): return str(c.id) == str(l.ledger[eid].meta.workshop_receipts.keys()[0]), func(c): c.erase("passed_by"))
	check(_card(g, l, eid).get("passed_by", {}).keys() == [a.id], "the judge's card says who passed it on")
	check(not eff.is_empty() and int(eff.dropped) == 1, "the judge holds it")
	Mind.apply_info(w, l, r, e, 0.5, b.id)
	check(_passers(l, eid).size() == 2, "passed on by a second person: both")
	var first_day: int = w.day
	w.day += 1
	Mind.apply_info(w, l, r, e, 0.5, a.id)
	var again: Dictionary = _passers(l, eid)
	w.day = first_day
	check(int(again[a.id].day) == first_day and int(again[a.id].get("last", {}).get("day", -1)) == first_day + 1 and not again[b.id].has("last"), "repeated the day after: when they first said it and when they last did")
	Mind.apply_info(w, l, r, e, 0.5, r.id)
	check(_passers(l, eid).is_empty(), "then told by the reader too: heard from its reader")
	Seeds.cards_effect(g, l.id, [r.id], func(_c): return false)
	check(not _card(g, l, eid).is_empty() and not _card(g, l, eid).has("passed_by"), "and the judge's card is as it was before the rule")

	l.ledger = blank.duplicate(true)
	Mind.apply_info(w, l, r, e, 0.5, "", false, true)
	Mind.apply_info(w, l, r, e, 0.5, a.id, false, true)
	check(_passers(l, eid).is_empty(), "told the town by the reader, then repeated by someone else: heard from its reader")

	# Told unnamed by two people first, then named by a third: one reading, passed on by all three (Codex on #1376).
	var third: Array = w.living_good().filter(func(x): return not x in [r, l, b])
	if not third.is_empty():
		l.ledger = blank.duplicate(true)
		Mind.apply_info(w, l, r, e, 0.5, b.id, true)
		Mind.apply_info(w, l, r, e, 0.5, third[0].id, true)
		Mind.apply_info(w, l, r, e, 0.5, a.id, false, true)
		var all: Dictionary = _passers(l, eid)
		check(all.size() == 3 and all.has(a.id) and all.has(b.id) and all.has(third[0].id), "told unnamed by two people, then named by a third: all three passed it on")
		Mind.apply_info(w, l, r, e, 0.5, r.id)
		check(_passers(l, eid).is_empty(), "and once the reader tells it, it's theirs")
		# Each unnamed teller keeps their own times: one that afternoon, another that evening and again the day after.
		l.ledger = blank.duplicate(true)
		var phase: int = w.phase
		w.phase = C.AFTERNOON
		Mind.apply_info(w, l, r, e, 0.5, b.id, true)
		w.phase = C.EVENING
		Mind.apply_info(w, l, r, e, 0.5, third[0].id, true)
		w.day += 1
		Mind.apply_info(w, l, r, e, 0.5, third[0].id, true)
		Mind.apply_info(w, l, r, e, 0.5, a.id, false, true)
		var times: Dictionary = _passers(l, eid)
		w.day = first_day
		w.phase = phase
		check([int(times[b.id].day), str(times[b.id].phase), times[b.id].has("last")] == [first_day, "afternoon", false]
			and [int(times[third[0].id].day), str(times[third[0].id].phase), int(times[third[0].id].get("last", {}).get("day", -1))] == [first_day, "evening", first_day + 1]
			and int(times[a.id].day) == first_day + 1, "named later, each unnamed teller keeps when they first and last said it")

	# Private gossip, down the game's own path: it tells the reader's gift too, as the same receipt (Codex on #1376).
	# The reader is made dead for the telling, as only a dead reader's name goes with a reading passed on.
	l.ledger = blank.duplicate(true)
	var item := {"kind": "reading", "entry": e, "from": r.id, "about": r.id, "key": "relay:reading:%s:%s:%d" % [r.id, e.role, int(e.day)], "relay": true}
	r.alive = false
	Social._deliver(w, a, l, item)
	r.alive = true
	var claim_eid: String = "claim:" + Mind.claim_eid(r.id, str(e.role))
	check(l.ledger.has(eid) and l.ledger.has(Mind.claim_eid(r.id, str(e.role))) and _passers(l, eid, {}, [claim_eid]).keys() == [a.id], "gossip about the dead: heard only from the one who told it, though it tells their gift too")
	l.ledger = blank.duplicate(true)
	Social._deliver(w, r, l, {"kind": "reading", "entry": e, "from": r.id, "about": r.id, "key": "reading:%s:%s:%d" % [r.id, e.role, int(e.day)]})
	check(l.ledger.has(eid) and _passers(l, eid, {}, [claim_eid]).is_empty(), "told in private by the reader: theirs")

	l.ledger = blank.duplicate(true)
	Mind.apply_info(w, l, r, e, 0.5, a.id)
	var fact: Dictionary = l.ledger[eid].meta.workshop_receipts.values()[0]
	var heard := func(via: String) -> Dictionary:
		var shown: Dictionary = fact.duplicate(true)
		shown["disclosures"] = [{"at": {"day": w.day, "phase": "afternoon"}, "via": via, "public": false}]
		return {"5": {"evidence": [shown]}}
	check(_passers(l, eid, heard.call(b.id), ["case:5"]).size() == 2, "the player heard it from a third person: two passers")
	# The player heard the same person say it on two later days, the later one listed first.
	var twice: Dictionary = heard.call(a.id)
	twice["5"].evidence[0].disclosures = [{"at": {"day": w.day + 2, "phase": "evening"}, "via": a.id, "public": true}, {"at": {"day": w.day + 1, "phase": "evening"}, "via": a.id, "public": true}]
	var told: Dictionary = _passers(l, eid, twice, ["case:5"])
	check(told.keys() == [a.id] and int(told[a.id].day) == w.day and int(told[a.id].get("last", {}).get("day", -1)) == w.day + 2, "the same person, heard by the player on two later days: their first telling and their last")
	check(_passers(l, eid, heard.call(r.id), ["case:5"]).is_empty(), "the player heard it from the reader: not second-hand")


## Two passers: made up only where both are evil, and someone turned by a curse counts only if they said it then.
func _masks() -> void:
	var people: Array = ["p", "q", "r"].map(func(i): return {"id": i})
	var card := {"kind": "report", "source": "r", "passed_by": {"p": {"day": 2, "phase": "evening"}, "q": {"day": 3, "phase": "evening"}}}
	var plain: PackedInt32Array = Roles.passed_masks({"people": people}, card)
	check(not Roles.passers_evil({"evil": 1}, plain) and not Roles.passers_evil({"evil": 6}, plain) and Roles.passers_evil({"evil": 3}, plain), "made up only where every passer is evil")
	var cursed: PackedInt32Array = Roles.passed_masks({"people": people, "chronology": {"curse": {"from": 12, "until": 16}}}, card)
	check(Roles.passers_evil({"evil": 1, "converted": 1}, cursed) and not Roles.passers_evil({"evil": 2, "converted": 0}, cursed), "a turned soul could make it up only while turned")
	# The same person telling it twice, once while turned: either way round, they also told it as themselves.
	var twice := func(first: int, last: int) -> bool:
		var c := {"kind": "report", "source": "r", "passed_by": {"p": {"day": first, "phase": "evening", "last": {"day": last, "phase": "evening"}}}}
		return Roles.passers_evil({"evil": 0, "converted": 0}, Roles.passed_masks({"people": people, "chronology": {"curse": {"from": 12, "until": 16}}}, c))
	check(not twice.call(3, 4) and not twice.call(2, 3) and Roles.passers_evil({"evil": 0, "converted": 0}, Roles.passed_masks({"people": people, "chronology": {"curse": {"from": 12, "until": 20}}}, {"kind": "report", "source": "r", "passed_by": {"p": {"day": 3, "phase": "evening", "last": {"day": 4, "phase": "evening"}}}})),
		"told while turned and again as themselves, in either order: not made up; told only while turned: made up")
	check(Roles.passed_masks({"people": people}, {"kind": "report", "source": "r"})[0] == 0, "a reading heard from its reader has no passers")


## A Night Watch list passed on (Michael, Dec 23): where whoever passed it on is evil, it's theirs, so an innocent
## it names is suspected less and they're suspected more. Built by hand: the judge's arithmetic on one night, with
## nobody else's word in it.
func _night_watch() -> void:
	var homes := {"a": "hill", "b": "docks", "c": "market", "d": "square", "e": "market", "f": "square", "g": "docks"}
	var view := {"people": homes.keys().map(func(id): return {"id": id, "name": id, "home": homes[id], "alive": true, "work": ""}),
		"evil_count": 2, "day": 3, "live_activity": true, "world_options": {"roles": true, "identities": true, "modifiers": ["marked"]},
		"script_town": ["dowser", "nightwatch", "seer", "archivist", "warden", "medium", "surveyor"], "script_minions": ["poisoner"], "script_demons": ["demon"],
		"timeline": {"events": [], "deaths": {}, "death_ticks": {}, "executions": {}}}
	var night := {"day": 1, "phase": "night"}
	var list := {"id": "nw", "fact_id": "nw", "kind": "report", "source": "e", "role": "nightwatch", "subject": "", "subjects": [], "night": 1, "block": "docks",
		"data": {"block": "docks", "seen": ["c"]}, "observed_at": night, "reported_at": night}
	var home := {"id": "hc", "fact_id": "hc", "kind": "alibi", "source": "c", "role": "", "subject": "c", "subjects": ["c"], "night": 1, "block": "market", "data": {}, "observed_at": night}
	var chance := func(who: String, passed_by: Dictionary) -> float:
		Caches.clear_all()
		var l: Dictionary = list.duplicate(true)
		if not passed_by.is_empty():
			l["passed_by"] = passed_by
		var v: Dictionary = view.duplicate()
		v["cards"] = [l, home]
		var q: Dictionary = Solver.empty_case()
		q.cards = ["nw", "hc"]
		q.conclusion = {"type": "evil", "target": who, "at": ""}
		return float(CaseEval.evaluate(v, q, {"id": "a", "suspicion": {}, "knowledge": {"self": "a", "own_role": "archivist"}, "reading_reliability": {}}).posterior)
	var said := {"day": 2, "phase": "evening"}
	var own := {"c": chance.call("c", {}), "b": chance.call("b", {})}
	var on := {"c": chance.call("c", {"b": said}), "b": chance.call("b", {"b": said})}
	print("  a list naming c out, c saying home: heard from its watcher %s; only from b %s" % [own, on])
	check(on.b > own.b + 0.01 and on.c < own.c - 0.01, "a list heard only from b: some of the suspicion of the one it names moves to b, whom it no longer clears")
	# The passer is doubted beside the watcher, never in their place: where the watcher is evil the list still says nothing, of
	# someone it leaves out as of someone it names, whoever passed it on (Codex on #1406).
	var towns: Array = Solver.universe(view)
	var weigh := func(who: Array, passed_by: Dictionary) -> PackedFloat64Array:
		Caches.clear_all()
		var l: Dictionary = list.duplicate(true)
		l.data.seen = who
		if not passed_by.is_empty():
			l["passed_by"] = passed_by
		var v: Dictionary = view.duplicate()
		v["cards"] = [l, home]
		var q: Dictionary = Solver.empty_case()
		q.cards = ["nw", "hc"]
		q.conclusion = {"type": "evil", "target": "c", "at": ""}
		CaseEval.capture_worlds = true
		CaseEval.captured = []
		CaseEval.evaluate(v, q, {"id": "a", "suspicion": {}, "knowledge": {"self": "a", "own_role": "archivist"}, "reading_reliability": {}})
		CaseEval.capture_worlds = false
		var out: PackedFloat64Array = CaseEval.captured[-1].worlds
		CaseEval.captured = []
		return out
	for who in [[], ["c"]]:
		var first: PackedFloat64Array = weigh.call(who, {})
		var second: PackedFloat64Array = weigh.call(who, {"b": said})
		var apart: int = range(towns.size()).filter(func(i): return int(towns[i].evil) & 2 == 0 and absf(first[i] - second[i]) > 1e-9 * absf(first[i])).size()
		check(apart == 0, "a list naming %s, passed on by an honest b: as first-hand in every town, the watcher evil or not (%d apart)" % [str(who), apart])


## A Wakeman's reading passed on, "saw c" and "didn't see c" (Michael, Dec 23 and 24): an evil passer may have made up either,
## an honest one can't have. Built by hand, as above, on the movement model.
func _wakeman() -> void:
	var homes := {"a": "hill", "b": "docks", "c": "market", "d": "square", "e": "market", "f": "square", "g": "docks"}
	var view := {"people": homes.keys().map(func(id): return {"id": id, "name": id, "home": homes[id], "alive": true, "work": ""}),
		"evil_count": 2, "day": 3, "live_activity": true, "world_options": {"roles": true, "identities": true, "modifiers": ["marked"]},
		"script_town": ["dowser", "wakeman", "seer", "archivist", "warden", "medium", "surveyor"], "script_minions": ["poisoner"], "script_demons": ["demon"],
		"timeline": {"events": [], "deaths": {}, "death_ticks": {}, "executions": {}}}
	var night := {"day": 1, "phase": "night"}
	var weigh := func(data: Dictionary, passed_by: Dictionary, duty: bool = false) -> PackedFloat64Array:
		Caches.clear_all()
		var card := {"id": "wk", "fact_id": "wk", "kind": "report", "source": "e", "role": "wakeman", "subject": "", "subjects": [], "night": 1, "data": data, "observed_at": night, "reported_at": night}
		if not passed_by.is_empty():
			card["passed_by"] = passed_by
		if duty:
			card["duty_only"] = true
		var v: Dictionary = view.duplicate()
		v["cards"] = [card]
		var q: Dictionary = Solver.empty_case()
		q.cards = ["wk"]
		q.conclusion = {"type": "evil", "target": "c", "at": ""}
		CaseEval.capture_worlds = true
		CaseEval.captured = []
		CaseEval.evaluate(v, q, {"id": "a", "suspicion": {}, "knowledge": {"self": "a", "own_role": "archivist"}, "reading_reliability": {}})
		CaseEval.capture_worlds = false
		var out: PackedFloat64Array = CaseEval.captured[-1].worlds
		CaseEval.captured = []
		return out
	var towns: Array = Solver.universe(view)
	# How unevenly a reading moves the towns where e is good and b evil, from what the same gift saying nothing does.
	var spread := func(w: PackedFloat64Array, blank: PackedFloat64Array) -> float:
		var lo: float = INF
		var hi: float = 0.0
		for i in range(towns.size()):
			if int(towns[i].evil) & 2 != 0 and int(towns[i].evil) & 16 == 0 and blank[i] > 0.0:
				lo = minf(lo, w[i] / blank[i])
				hi = maxf(hi, w[i] / blank[i])
		return hi / lo - 1.0 if lo > 0.0 else INF
	var by := {"b": {"day": 2, "phase": "evening"}}
	for out in [true, false]:
		var said: Dictionary = {"block": "docks", "who": "c", "out": out}
		var own: PackedFloat64Array = weigh.call(said, {})
		var on: PackedFloat64Array = weigh.call(said, by)
		var apart: int = range(towns.size()).filter(func(i): return int(towns[i].evil) & 2 == 0 and absf(own[i] - on[i]) > 1e-9 * absf(own[i])).size()
		var real: float = spread.call(own, weigh.call(said, {}, true))
		var made_up: float = spread.call(on, weigh.call(said, by, true))
		var what: String = "a Wakeman who %s c" % ("saw" if out else "didn't see")
		print("  %s, honest: tells towns apart by %.3f; passed on by an evil b, %.3f" % [what, real, made_up])
		check(apart == 0, "%s, passed on by an honest b: as first-hand in every town (%d apart)" % [what, apart])
		check(real > 0.01 and made_up < 0.4 * real, "%s, passed on by an evil b: b may have made it up, so it tells little of c" % what)


## A Lamplighter's count and a Monitor's night passed on (Michael, Dec 23): where whoever passed one on is evil, what it says
## of who was out is theirs, and weighs nothing (the reader's own round that night still counts). The listener saw c out itself. Built by
## hand, as above.
func _counts_and_monitors() -> void:
	var homes := {"a": "hill", "b": "docks", "c": "market", "d": "square", "e": "market", "f": "square", "g": "docks"}
	var view := {"people": homes.keys().map(func(id): return {"id": id, "name": id, "home": homes[id], "alive": true, "work": ""}),
		"evil_count": 2, "day": 3, "live_activity": true, "world_options": {"roles": true, "identities": true, "modifiers": ["marked"]},
		"script_town": ["dowser", "lamplighter", "seer", "archivist", "monitor", "medium", "surveyor"], "script_minions": ["poisoner"], "script_demons": ["demon"],
		"timeline": {"events": [], "deaths": {}, "death_ticks": {}, "executions": {}}}
	var night := {"day": 1, "phase": "night"}
	var seen := {"id": "sc", "fact_id": "sc", "kind": "sighting", "source": "a", "role": "", "subject": "c", "subjects": ["c"], "night": 1, "block": "docks", "data": {}, "observed_at": night}
	var told := func(role: String, data: Dictionary, passed_by: Dictionary) -> Dictionary:
		var c := {"id": "told", "fact_id": "told", "kind": "report", "source": "e", "role": role, "subject": "", "subjects": [], "night": 1, "data": data, "observed_at": night, "reported_at": night}
		if not passed_by.is_empty():
			c["passed_by"] = passed_by
		return c
	var weigh := func(card: Dictionary) -> PackedFloat64Array:
		Caches.clear_all()
		var v: Dictionary = view.duplicate()
		v["cards"] = [card, seen]
		var q: Dictionary = Solver.empty_case()
		q.cards = ["told", "sc"]
		q.conclusion = {"type": "evil", "target": "c", "at": ""}
		CaseEval.capture_worlds = true
		CaseEval.captured = []
		CaseEval.evaluate(v, q, {"id": "a", "suspicion": {}, "knowledge": {"self": "a", "own_role": "archivist"}, "reading_reliability": {}})
		CaseEval.capture_worlds = false
		var out: PackedFloat64Array = CaseEval.captured[-1].worlds
		CaseEval.captured = []
		return out
	var towns: Array = Solver.universe(view)
	var by: Dictionary = {"b": {"day": 2, "phase": "evening"}}
	# How unevenly `w` moves the towns `ok` takes from what the same gift told of doing its duty alone (saying nothing) does.
	var spread := func(w: PackedFloat64Array, blank: PackedFloat64Array, ok: Callable) -> float:
		var lo: float = INF
		var hi: float = 0.0
		for i in range(towns.size()):
			if ok.call(int(towns[i].evil)) and blank[i] > 0.0:
				lo = minf(lo, w[i] / blank[i])
				hi = maxf(hi, w[i] / blank[i])
		return hi / lo - 1.0 if lo > 0.0 else INF
	for way in [["a count of nobody out", "lamplighter", {"count": 0}], ["a count of everyone out", "lamplighter", {"count": 6}],
			["\"a Seer walked by my house\"", "monitor", {"walked": true, "role": "seer", "block": "market"}]]:
		var on: PackedFloat64Array = weigh.call(told.call(way[1], way[2], by))
		var own: PackedFloat64Array = weigh.call(told.call(way[1], way[2], {}))
		var duty: Dictionary = told.call(way[1], way[2], by)
		duty["duty_only"] = true
		var blank: PackedFloat64Array = weigh.call(duty)
		var made_up: float = spread.call(on, blank, func(ev): return ev & 2 != 0)
		var real: float = spread.call(on, own, func(ev): return ev & 2 == 0)
		var says: float = spread.call(own, blank, func(ev): return ev & 2 != 0)
		check(made_up < 1e-6 and real < 1e-6 and says > 0.01, "%s, heard only from b: b's invention where b is evil (%s apart, %.2f if believed), as good as first-hand where they're not (%s)" % [way[0], String.num_scientific(made_up), says, String.num_scientific(real)])


## Historical (Quill, Dec 23; seed 3003 at d7861dd8): Isolde's own judgement at the height of her suspicion of Nisha.
func _seed_3003() -> void:
	var packed: PackedByteArray = FileAccess.get_file_as_bytes("res://tests/fixtures/seed_3003/isolde_day3_judge_inputs.bin.gz").decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP)
	var path: String = "user://seed_3003_inputs.bin"
	var o = FileAccess.open(path, FileAccess.WRITE)
	o.store_buffer(packed)
	o.close()
	var i = FileAccess.open(path, FileAccess.READ)
	var a: Array = i.get_var()
	i.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var told: Array = a[0].cards.filter(func(c): return c.kind == "report" and str(c.source) == "nisha" and str(c.get("provenance", {}).get("via", "")) == "lian")
	_weights(a, told[0] if not told.is_empty() else {})
	_says_nothing(a)
	check(told.size() == 1, "seed 3003 still holds the late Nisha's Augur reading, told by Lian")
	if told.size() != 1:
		return
	var before: Dictionary = _judge(a)
	told[0]["passed_by"] = {"lian": {"day": 3, "phase": "evening"}}
	var after: Dictionary = _judge(a)
	told[0]["passed_by"] = {"lian": {"day": 3, "phase": "evening"}, "dorian": {"day": 3, "phase": "evening"}}
	var both: Dictionary = _judge(a)
	print("  Nisha %.2f -> %.2f, Lian %.2f -> %.2f; also passed on by Desmond: Nisha %.2f, Lian %.2f, Desmond %.2f" % [before.nisha, after.nisha, before.lian, after.lian, both.nisha, both.lian, both.dorian])
	check(before.nisha > 0.7, "taken as Nisha's own words, Isobel blames Nisha")
	check(after.nisha < 0.2, "heard only from Lian, Isobel no longer does")
	check(after.lian > before.lian, "and suspects Lian more")
	check(both.nisha > after.nisha, "with an unlikely liar passing it on as well, Nisha is suspected more than with Lian alone")


## A count's or a forgotten place's own weight (who may be Marked, whose street it is) says nothing either where the
## reading was made up. The weight here is a stand-in: only which towns it reaches is checked.
func _weights(a: Array, card: Dictionary) -> void:
	if card.is_empty():
		return
	var cc: Dictionary = CaseEval.compile(a[0], a[0].cards.filter(func(c): return c.id == card.id), a[1])
	var which: Array = range(cc.rep.size())
	var weigh := func(cards: Array) -> PackedFloat64Array:
		var w := PackedFloat64Array()
		w.resize(which.size())
		w.fill(pow(0.35, cards.size()))
		return w
	# The Augur's own factor, read with that day's sightings (Codex on #1376).
	var day_cards: Array = a[0].cards.filter(func(c): return c.id == card.id or (c.kind == "location" and int(c.get("day", -1)) == int(card.observed_at.day)))
	var moved := func(passed_by: Dictionary, held: Array) -> Dictionary:
		var cs: Array = held.duplicate(true)
		for c in cs:
			if c.id == card.id and not passed_by.is_empty():
				c["passed_by"] = passed_by
		var dc: Dictionary = CaseEval.compile(a[0], cs, a[1])
		return dc
	# Each town's weight from where people were seen, with the reading, with it passed on, and without it.
	var own_words: Dictionary = moved.call({}, day_cards)
	var passed_on: Dictionary = moved.call({"lian": {"day": 3, "phase": "evening"}}, day_cards)
	var without: Dictionary = moved.call({}, day_cards.filter(func(c): return c.id != card.id))
	var towns: Array = Solver.universe(a[0])
	var bit: int = 1 << Solver.person_index(a[0], "lian")
	var at := func(dc: Dictionary, i: int) -> float:
		return float(dc.move[dc.class_of[i]])
	var some: bool = false
	var right: bool = true
	for i in range(towns.size()):
		if absf(at.call(own_words, i) - at.call(without, i)) > 1e-9:
			some = true
		right = right and absf(at.call(passed_on, i) - at.call(without if int(towns[i].evil) & bit != 0 else own_words, i)) < 1e-9
	check(some and right, "an Augur's reading passed on says nothing of where evil was in the towns where Lian is evil, and all it did elsewhere")
	var second: Dictionary = card.duplicate()
	second["passed_by"] = {"lian": {"day": 3, "phase": "evening"}}
	var got: PackedFloat64Array = CaseEval._weigh_heard(a[0], cc, which, [card, second], weigh)
	var lian: int = 1 << Solver.person_index(a[0], "lian")
	var u: Array = Solver.universe(a[0])
	var made_up: int = which.filter(func(x): return int(u[cc.rep[x]].evil) & lian != 0).size()
	check(made_up > 0 and made_up < which.size() and which.all(func(x): return absf(got[x] - (0.35 if int(u[cc.rep[x]].evil) & lian != 0 else 0.35 * 0.35)) < 1e-9),
		"a second-hand reading's own weight counts for nothing in the towns where Lian is evil, and the first-hand one's always does")


## Every kind of reading, as if one other person had passed it on: among the towns where that person is evil, the judge
## weighs every one the same as if the reading had never been heard, and so it does where the reader is evil and told it
## themselves. Held alone, or with the one card that could clash with it, since what one reading rules out changes how
## likely the others were by chance. Night Watch lists, Lamplighter counts, Monitor reports, Warden guards and Confessor
## summonses are held to the role check only: where people walked is weighed apart, and doesn't know who passed a reading
## on yet. The readings are made up for the test, one of each kind the game deals, on seed 3003's own town.
func _says_nothing(a: Array) -> void:
	var view: Dictionary = a[0]
	var me: String = str(a[2].get("id", a[2].get("knowledge", {}).get("self", "")))
	var towns: Array = Solver.universe(view)
	var others: Array = view.people.map(func(p): return str(p.id)).filter(func(p): return p != me)
	var hanged: String = ""
	for d in view.timeline.executions:
		hanged = str(view.timeline.executions[d][0]) if int(d) == 2 else hanged
	var living: Array = others.filter(func(p): return int(view.timeline.deaths.get(p, 99)) > 3)
	var src: String = living[0]
	var by: String = living[1]
	var x: String = living[2]
	var y: String = living[3]
	var night := {"day": 2, "phase": "night"}
	# A night the Demon killed nobody, so a Veteran could tell of one block and not another.
	var quiet: int = range(1, 4).filter(func(d): return not view.timeline.events.any(func(e): return str(e.kind) in ["demon_death", "demon_attack"] and int(e.at.day) == d)).front()
	var kinds: Dictionary = {
		"surveyor": [{"block": "square", "same": true}, night], "dowser": [{"group": [x, y], "count": 1, "block": "square"}, {"day": 2, "phase": "afternoon"}],
		"diviner": [{"group": [x, y], "yes": true, "block": "square"}, {"day": 2, "phase": "afternoon"}],
		"rumormonger": [{"pair": [x, y], "secret": str(view.world_options.modifiers[0])}, {"day": 0, "phase": "night"}],
		"gainsayer": [{"minion": str(view.script_minions[0]), "secret": str(view.world_options.modifiers[0]), "person": x}, {"day": 0, "phase": "night"}],
		"seer": [{"pair": [x, y], "yes": true}, night], "archivist": [{"pair": [x, y], "role": str(view.script_minions[0])}, {"day": 0, "phase": "night"}],
		"clerk": [{"pair": [x, y], "role": "seer"}, {"day": 0, "phase": "night"}], "gravedigger": [{"executed": hanged, "role": "clerk"}, night],
		"veteran": [{"attacked": quiet, "block": "square"}, {"day": quiet, "phase": "night"}], "martyr": [{"target": x, "evil": true}, {"day": 2, "phase": "evening"}],
		"sexton": [{"night": 2}, {"day": 2, "phase": "evening"}], "chronicler": [{"trio": [x, y, living[4]]}, {"day": 1, "phase": "night"}],
		"augur": [{"level": "hot", "phase": 0, "loc": "tavern"}, {"day": 2, "phase": "evening"}],
		"magistrate": [{"nominator": x, "nominee": y, "same": false}, night], "coroner": [{"target": x, "chosen": 1, "assigned": true}, {"day": 1, "phase": "evening"}],
		"registrar": [{"roles": ["seer", "clerk", str(view.script_minions[0])], "target": x, "yes": true}, night],
		"nightwatch": [{"block": "square", "seen": [x, x]}, night], "wakeman": [{"block": "square", "who": x, "out": true}, night],
		"lamplighter": [{"count": 2}, night], "warden": [{"target": x}, night],
		"monitor": [{"block": "square", "walked": true, "role": "scion"}, night], "confessor": [{"target": x, "good": true, "loc": "chapel"}, night],
	}
	# A Medium's account of what the hanged soul read. In the reader's own case, the Medium is the evil one.
	kinds["medium"] = [{"pair": [x, y], "role": str(view.script_minions[0])}, {"day": 0, "phase": "night"}]
	# Two people's words, one of them false: weighed by who may be lying, so it tells towns apart unless it's made up.
	kinds["psychologist"] = [{"mode": "pair", "day_heard": 2, "statements": [x, y].map(func(p): return {"fact_id": "said_" + p, "kind": "info", "source": p, "role": "dowser", "day": 1, "phase": "afternoon", "data": {"group": [src, living[4]], "count": 0}})}, night]
	var missing: Array = C.GOOD_ROLES.filter(func(r): return C.has_readings(r) and not kinds.has(r))
	check(missing.is_empty(), "every kind of reading is tried %s" % str(missing))
	var walks: Array = ["nightwatch", "wakeman", "lamplighter", "warden", "monitor", "confessor"]
	var kept: Array = view.cards
	var wrong: Dictionary = {"passed on": [], "the reader's own": []}
	var said: int = 0
	for role in kinds:
		var card: Dictionary = {"id": "made_up", "fact_id": "made_up", "kind": "report", "source": src, "role": role, "data": kinds[role][0],
			"night": int(kinds[role][1].day) if str(kinds[role][1].phase) == "night" or role in ["martyr", "sexton"] else -1, "observed_at": kinds[role][1], "block": "square" if role in ["nightwatch", "wakeman", "monitor", "warden"] else "", "text": role}
		if role == "medium":
			card.merge({"role": "archivist", "source": hanged, "relay_source": src, "relay_observed_at": night}, true)
		var first: Dictionary = card.duplicate(true)
		first.merge({"id": "first", "fact_id": "first", "source": y, "data": {"night": 1}, "night": 1, "observed_at": {"day": 1, "phase": "evening"}}, true)
		# Beside it: a second Sexton's reading of another night, or someone else claiming to be the Medium.
		var beside: Array = [first] if role == "sexton" else ([{"id": "rival", "fact_id": "rival", "kind": "claim", "source": y, "subject": y, "role": "medium", "data": {}, "observed_at": {"day": 1, "phase": "evening"}, "text": "medium"}] if role == "medium" else [])
		for how in wrong:
			card.erase("passed_by")
			if how == "passed on":
				card["passed_by"] = {by: {"day": 3, "phase": "evening"}}
			var bit: int = 1 << Solver.person_index(view, by if how == "passed on" else src)
			for pair in ([[], beside] if not beside.is_empty() else [[]]):
				view.cards = kept + [card] + pair
				var theirs: Array = range(towns.size()).filter(func(i): return int(towns[i].evil) & bit != 0)
				var named: String = role + (" (two)" if not pair.is_empty() else "")
				# The role check: no town may change at all.
				Caches.clear_all()
				var check_with: PackedFloat64Array = Roles.fits_weights(view, towns, [card] + pair, {}, {}, true)
				var check_never: PackedFloat64Array = Roles.fits_weights(view, towns, pair, {}, {}, true)
				var lost: int = theirs.filter(func(i): return absf(check_with[i] - check_never[i]) > 1e-9).size()
				if lost > 0:
					wrong[how].append("%s: the role check changes %d of %d towns" % [named, lost, theirs.size()])
				said += 1
				if role in walks:
					continue
				var got: PackedFloat64Array = _worlds(a, ["made_up"] + pair.map(func(c): return c.id))
				var never: PackedFloat64Array = _worlds(a, pair.map(func(c): return c.id))
				var lo: float = INF
				var hi: float = 0.0
				for i in theirs:
					if never[i] > 0.0:
						lo = minf(lo, got[i] / never[i])
						hi = maxf(hi, got[i] / never[i])
				if hi <= 0.0 or hi - lo > 1e-6 * hi:
					wrong[how].append("%s: %.4f to %.4f" % [named, lo, hi])
	view.cards = kept
	check(said == 2 * (kinds.size() + 2) and wrong["passed on"].is_empty(), "a reading its passer made up tells no two towns apart %s" % str(wrong["passed on"]))
	# A Medium's account of a dead person's reading included, since Dec 28 (Michael: "Fix the Medium"): there the Medium made it up.
	check(wrong["the reader's own"].is_empty(), "nor does one an evil reader told, or an evil Medium passed on from the dead %s" % str(wrong["the reader's own"]))
	# Where people walked is weighed apart. An evil Medium's account of a dead Monitor's night, or a dead Lamplighter's count, says nothing either
	# (Lantern, Dec 29: the Monitor's told towns apart by up to six times). A tenth is allowed, for the walk the count itself says its reader made.
	# Not the Night Watch, Wakeman or Confessor: whom they name is contested one person at a time, and an evil reader's own varies as much.
	for told in [["monitor", {"block": "square", "walked": true, "role": "scion"}], ["lamplighter", {"count": 0}], ["lamplighter", {"count": 5}]]:
		var dead_word: Dictionary = {"id": "made_up", "fact_id": "made_up", "kind": "report", "source": hanged, "role": told[0], "data": told[1], "night": 1, "observed_at": {"day": 1, "phase": "night"},
			"block": "square" if told[0] == "monitor" else "", "text": told[0], "relay_source": src, "relay_observed_at": night}
		view.cards = kept + [dead_word]
		var got: PackedFloat64Array = _worlds(a, ["made_up"])
		var never: PackedFloat64Array = _worlds(a, [])
		var lo: float = INF
		var hi: float = 0.0
		for i in range(towns.size()):
			if int(towns[i].evil) & (1 << Solver.person_index(view, src)) != 0 and never[i] > 0.0:
				lo = minf(lo, got[i] / never[i])
				hi = maxf(hi, got[i] / never[i])
		check(hi > 0.0 and hi <= 1.1 * lo, "nor does a dead %s's account from an evil Medium %s (%.3f to %.3f)" % [told[0], str(told[1]), lo, hi])
	view.cards = kept


## The judge's weight on every town, holding `held`.
func _worlds(a: Array, held: Array) -> PackedFloat64Array:
	Caches.clear_all()
	var q: Dictionary = Solver.empty_case()
	q.cards = held.duplicate()
	q.conclusion = {"type": "evil", "target": str(a[0].people[0].id), "at": a[0].get("alignment_epoch", "")}
	CaseEval.capture_worlds = true
	CaseEval.captured = []
	CaseEval.evaluate(a[0], q, a[2])
	CaseEval.capture_worlds = false
	var out: PackedFloat64Array = CaseEval.captured[-1].worlds if not CaseEval.captured.is_empty() else PackedFloat64Array()
	CaseEval.captured = []
	return out


func _judge(a: Array) -> Dictionary:
	Caches.clear_all()
	var b: Array = a.duplicate(true)
	return Connections.refresh(b[0], b[1], b[2], b[3], b[4]).judge_posterior
