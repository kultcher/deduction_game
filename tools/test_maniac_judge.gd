## The Maniac in the judge, beside the ordinary Demon (docs/design/maniac_judge.md; Michael, Dec 24): a Minion who hunts in
## the Demon's place until they're hanged, the Demon at home meanwhile. Each possible evil team is weighed as having none,
## or with each of its Minions as the Maniac. What it should do:
##   - where a Minion is surely the Maniac, they're read as the Demon would be, and the Demon as someone at home;
##   - one trace is never the Maniac's, two are likelier theirs than the Demon's, and three take one;
##   - a hanging hands the kills back to the Demon, and a bell the good Sexton rang gives it that night;
##   - an honest Veteran attacked by the Maniac isn't a liar, but may be mistaken for one who saw the Demon;
##   - a Gravedigger who names the hanged Minion's part settles who it was;
##   - beside a Breathstealer, silences show whose each killing was, once for the whole town;
##   - beside a Vindictus, the night the Maniac hangs is dark and the killing changes hands on it;
##   - scripts without one, or with a Demon the judge isn't ready for, are weighed as before.
## The view is a real listener's in a real town with the Maniac on its script. Deaths, hangings and what's said of those nights
## are set on top, so each is there alone. The third trace is Michael's rule for its scenes, which the town doesn't leave yet.
##   godot --headless --path . --script res://tools/test_maniac_judge.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const ScriptBuilder = preload("res://sim/script_builder.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Protection = preload("res://workshop/live_protection.gd")
const Solver = preload("res://workshop/solver.gd")
const History = preload("res://workshop/live_history.gd")
const Roles = preload("res://workshop/role_constraints.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")
const Maniac = preload("res://workshop/maniac.gd")
const Connections = preload("res://workshop/connections.gd")
const Bridge = preload("res://game/workshop_bridge.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")
const Caches = preload("res://workshop/caches.gd")

var checks := 0
var fails := 0
var view: Dictionary
var ids: Array
var towns: Array
var me: String
var a: String   # lives apart from b and from the victim
var b: String
var victim: String
var teller: String
var haunt: Dictionary
var town


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_run()
	print("The Maniac in the judge: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _home(id: String) -> String:
	return str(view.people.filter(func(p): return p.id == id)[0].home)


func _with(deaths: Array, hangings: Array, minions: Array = ["maniac", "poisoner", "revenant"], demons: Array = ["demon"], silenced: Array = []) -> Dictionary:
	var v: Dictionary = view.duplicate(true)
	v["script_minions"] = minions
	v["script_demons"] = demons
	# A script with one kind of Demon starts with it declared (World.setup).
	var hexers: int = demons.filter(func(d): return d == "daykiller").size()
	v["declared_demon_type"] = "walker" if hexers == 0 else ("hexer" if hexers == demons.size() else "")
	var events: Array = []
	for d in deaths:
		events.append({"kind": "demon_death", "subjects": [d[0]], "at": {"day": d[1], "phase": "night"}, "by": ""})
	for m in silenced:
		events.append({"kind": "silenced", "subjects": [m[0]], "at": {"day": m[1], "phase": "evening"}, "by": ""})
	for h in hangings:
		events.append({"kind": "execution", "subjects": [h[0]], "at": {"day": h[1], "phase": "evening"}, "by": ""})
	v.timeline = History.from_events(events)
	return v


func _card(id: String, night: int, d: Dictionary) -> Dictionary:
	var c: Dictionary = {"id": id, "fact_id": id, "night": night, "observed_at": {"day": night, "phase": "night"}, "reported_at": {"day": night + 1, "phase": "evening"}, "text": id}
	c.merge(d, true)
	return c


func _saw(id: String, night: int, who: String, block: String) -> Dictionary:
	return _card(id, night, {"kind": "sighting", "source": "player", "subject": who, "subjects": [who], "block": block})


## The town with this Demon and this Minion, nobody turned.
func _town(demon: String, minion: String) -> int:
	var d: int = ids.find(demon)
	var both: int = (1 << d) | (1 << ids.find(minion))
	for i in range(towns.size()):
		if int(towns[i].get("demon", -1)) == d and int(towns[i].evil) == both and int(towns[i].get("converted", -1)) < 0:
			return i
	return -1


func _scores(v: Dictionary, cards: Array) -> PackedFloat64Array:
	Caches.clear_all()
	var f: Array = LiveActivity.factors(v, cards, {})
	return LiveActivity.scores(towns, f[0])


## A Coroner's list names whoever came for the dead (docs/roles/coroner.md): someone seen at the victim's door that night is then the
## Maniac, or the Demon. Someone hanged says nothing of who was hunting.
func _listed() -> void:
	var v: Dictionary = _with([[victim, 1]], [])
	var seen: Dictionary = _saw("s", 1, a, _home(victim))
	var list := func(roles: Array) -> Dictionary:
		return _card("list", -1, {"kind": "report", "source": teller, "role": "coroner", "data": {"target": victim, "chosen": 1, "align": "good", "roles": roles}, "observed_at": {"day": 2, "phase": "morning"}, "reported_at": {"day": 2, "phase": "evening"}})
	var none: float = _odds(v, [seen], b, a)
	var by_maniac: float = _odds(v, [seen, list.call(["maniac"])], b, a)
	var by_demon: float = _odds(v, [seen, list.call(["demon"])], b, a)
	print("  the one seen at the door the Minion rather than the Demon: x%.2f with no list, x%.2f with the Maniac on it, x%.2f with the Demon" % [none, by_maniac, by_demon])
	check(by_maniac > none and by_demon < none, "a Coroner's list says whether the one at the door was the Maniac or the Demon")
	check(is_equal_approx(_odds(v, [seen, list.call(["demon", "maniac"])], b, a), none), "with both on it, it doesn't")
	# Hanged the day after the killing, they were still hunting the night of it.
	var late: Dictionary = _with([[victim, 1]], [[a, 2]])
	var after: float = _odds(late, [seen, list.call(["maniac"])], b, a)
	print("  the same one hanged the next day: x%.2f with no list, x%.2f with the Maniac on it" % [_odds(late, [seen], b, a), after])
	check(after > 3.0 * _odds(late, [seen], b, a), "nor does it matter that they hanged the day after")
	# A Breathstealer's victim dies the night after it came for them. A bell told of on the night it came agrees with the list.
	var bs: Dictionary = _with([[victim, 2], [me, 3]], [], ["maniac", "poisoner", "revenant"], ["breathstealer"], [[victim, 2]])
	check(Maniac.came_on(bs, victim) == 1 and Maniac.came_on(bs, me) == 3 and Maniac.came_on(v, victim) == 1 and Maniac.came_on(bs, a) == -1, "the Demon came for a silenced victim the night before they died, and the Maniac the night they did")
	var rung: Array = [_saw("s3", 3, a, _home(me)), _card("bell", 1, {"kind": "report", "source": victim, "role": "sexton", "data": {"night": 1}})]
	var untold: float = _odds(bs, rung, b, a)
	var told: float = _odds(bs, rung + [list.call(["breathstealer"])], b, a)
	print("  the one at the door of the Maniac's victim the Maniac, with a bell the night the Demon came for another: x%.2f, x%.2f with the Demon on that one's list" % [untold, told])
	check(told > 0.95 * untold, "so a list naming the Demon doesn't tell against a Maniac hunting by the night of the death")
	var h: Dictionary = _with([], [[victim, 1]])
	check(is_equal_approx(_odds(h, [seen, list.call(["demon"])], b, a), _odds(h, [seen], b, a)), "nor does the list of someone hanged")
	# A Martyr who died in someone's place, having been attacked on an earlier night: the event is the game's own (Martyr.on_substitute_execution).
	var m: Dictionary = _with([], [])
	m.timeline = load("res://workshop/live_history.gd").from_events([{"kind": "martyr", "subjects": [victim, b], "by": victim, "at": {"day": 2, "phase": "evening"}}])
	check(not Maniac.killed_at_night(m, victim) and Maniac.killed_at_night(v, victim), "a Martyr who died in someone's place wasn't killed at night")
	check(is_equal_approx(_odds(m, [seen, list.call(["demon"])], b, a), _odds(m, [seen], b, a)) and is_equal_approx(_odds(m, [seen, list.call(["maniac"])], b, a), _odds(m, [seen], b, a)), "so their list doesn't say who was hunting the night before (Codex on #1517)")


## How much likelier the town with this Demon and Minion is than the one with them the other way round.
func _odds(v: Dictionary, cards: Array, demon: String, minion: String) -> float:
	var s: PackedFloat64Array = _scores(v, cards)
	return s[_town(demon, minion)] / maxf(s[_town(minion, demon)], 1e-300)


func _run() -> void:
	var script := func():
		var s = ScriptDef.default_script()
		s.minions = ["maniac", "poisoner", "revenant", "changeling"]
		return s
	# Setup only: a listener with a judged view, and three others whose homes are on three blocks.
	var f: Dictionary = Seeds.search(2, func(g):
		for l in g.w.living_good():
			if not g._workshop_plans.get(l.id + ":good", {}).has("prepared"):
				continue
			var others: Array = g.w.npcs.filter(func(n): return n.id != l.id)
			for x in others:
				for y in others:
					for z in others:
						if x.home_block != y.home_block and y.home_block != z.home_block and x.home_block != z.home_block:
							var t: Array = others.filter(func(n): return not n in [x, y, z])
							return {"l": l.id, "a": x.id, "b": y.id, "v": z.id, "t": t[0].id}
		return {}, 7, Seeds.SEEDS_FROM, 30, script)
	check(not f.is_empty(), "a town with the Maniac on its script")
	if f.is_empty():
		return
	view = f.g._workshop_plans[f.l + ":good"].prepared.view.duplicate(true)
	view.erase("trace_assessments")
	view.erase("own_home")
	check("maniac" in view.script_minions, "the listener knows the script")
	me = f.l
	town = f.g.w
	a = f.a
	b = f.b
	victim = f.v
	teller = f.t
	view.people = view.people.map(func(p): return p.merged({"alive": true}, true))
	# Where each is a regular, as a listener from there would know, so a trace can point at one of them.
	haunt = {a: "chapel", b: "mill", teller: "tavern"}
	view["regular_haunts"] = {a: [haunt[a]], b: [haunt[b]], teller: [haunt[teller]]}
	towns = Solver.universe(view)
	ids = view.people.map(func(p): return str(p.id))
	check(_town(a, b) >= 0 and _town(b, a) >= 0, "both ways round are possible towns")
	_listed()
	_nothing_said()
	_movement()
	_alibi()
	_traces()
	_hanging()
	_bell()
	_veteran()
	_gravedigger()
	_spared()
	_words()
	_breathstealer()
	_vindictus()
	_hexer()
	_two_demons()
	_others()


## With nothing said of who went where, every town is as likely as it was: a Minion killed at night was some other kind, and
## that isn't held against the town each time a card is read (town 730021: a Veteran's honest word counted against them).
func _nothing_said() -> void:
	var v: Dictionary = _with([[victim, 1], [teller, 2]], [[a, 2]], ["maniac", "poisoner", "revenant", "changeling"])
	var s: PackedFloat64Array = _scores(v, [_card("vet", 3, {"kind": "report", "source": me, "role": "veteran", "data": {"attacked": 3, "block": _home(b)}})])
	var here: Array = [_town(b, a), _town(b, teller), _town(b, victim)]
	check(here.all(func(i): return absf(s[i] - 1.0) < 0.02), "a Veteran's word moves the town in the role check alone, whoever died (%s)" % [here.map(func(i): return s[i])])
	var fits: PackedFloat64Array = _fits(v, [_card("vet", 3, {"kind": "report", "source": me, "role": "veteran", "data": {"attacked": 3, "block": _home(b)}})])
	check(absf(s[_town(a, teller)] - 1.0) < 0.02, "and says nothing of a town where it can't be true: its gift was broken there, which the role check weighs (%.3f)" % s[_town(a, teller)])
	check(is_equal_approx(fits[_town(b, a)], fits[_town(b, teller)]), "a dead Minion wasn't out that night, hanged or killed: the attacker was the Demon (%.3f, %.3f)" % [fits[_town(b, a)], fits[_town(b, teller)]])


## Where the only Minion kind is the Maniac, b with a as the Maniac moves as a town with a as the Demon does, b at home.
func _movement() -> void:
	var cards: Array = [_saw("s1", 1, a, _home(victim)), _saw("s2", 2, a, _home(a))]
	var sure: PackedFloat64Array = _scores(_with([[victim, 1]], [], ["maniac"]), cards)
	var plain: PackedFloat64Array = _scores(_with([[victim, 1]], [], ["revenant"]), cards)
	var got: float = sure[_town(b, a)] / plain[_town(a, b)]
	check(absf(got - 1.0) < 0.05, "a Minion who is surely the Maniac is weighed as the Demon would be (%.3f of it)" % got)
	# With words either may have made up of the other, and a Warden's guard on a quiet night, which the hunter may have met.
	var told := func(id: String, night: int, by: String, who: String, block: String) -> Dictionary:
		var c: Dictionary = _saw(id, night, who, block)
		c.source = by
		return c
	var more: Array = cards.slice(0, 1) + [told.call("t1", 1, b, a, _home(victim)), told.call("t2", 1, a, b, _home(victim)), told.call("t3", 2, b, a, _home(teller)),
		_card("w2", 2, {"kind": "report", "source": me, "role": "warden", "data": {"target": teller}})]
	var f: Dictionary = LiveActivity.factors(_with([[victim, 1]], [], ["maniac"]), more, {})[0]
	check(not f.contests.is_empty() and f.has("guards") and not f.maniac.variants.is_empty() and f.maniac.variants.all(func(v): return v.has("guards") and not v.contests.is_empty()), "the words and the guard are weighed for whoever kept home too")
	# One Minion kind of two, so half of it is the town where a is the other and the Demon did it all. (Both of these
	# scripts have another Minion keep home, so an invented word weighs the same on each.)
	var half: PackedFloat64Array = _scores(_with([[victim, 1]], [], ["maniac", "revenant"]), more)
	plain = _scores(_with([[victim, 1]], [], ["revenant"]), more)
	got = (2.0 * half[_town(b, a)] - plain[_town(b, a)]) / plain[_town(a, b)]
	check(absf(got - 1.0) < 0.05, "and so with words either could have made up, and a guard on a quiet night (%.3f of it)" % got)


## A Demon who was home on a killing night looks better, and isn't cleared.
func _alibi() -> void:
	var on: PackedFloat64Array = _scores(_with([[victim, 1]], []), [_kept_home(1, b)])
	var off: PackedFloat64Array = _scores(_with([[victim, 1]], [], ["poisoner", "revenant"]), [_kept_home(1, b)])
	check(off[_town(b, a)] < 1e-6, "without a Maniac on the script, someone at home on a killing night isn't the Demon")
	check(on[_town(b, a)] > 0.1 and on[_town(b, a)] < on[_town(a, teller)] / 2.0, "with one they may be, though it's likelier someone else is (%.3f against %.3f)" % [on[_town(b, a)], on[_town(a, teller)]])


func _kept_home(night: int, who: String) -> Dictionary:
	return _card("home%d" % night, night, {"kind": "alibi", "source": "player", "subject": who, "block": _home(who), "hearing_weight": 1.0, "vigil": true})


func _trace(id: String, night: int, slot: int, count: int, whose: String) -> Dictionary:
	return _card(id, night, {"kind": "trace", "source": "evidence", "subjects": [], "block": _home(victim),
		"data": {"family": "locations", "scene": "scene_" + victim, "scene_block": _home(victim), "victim": victim, "slot": slot, "scene_trace_count": count, "locs": [haunt[whose]]}})


func _traces() -> void:
	var v: Dictionary = _with([[victim, 1]], [])
	var walked: Dictionary = _saw("s1", 1, a, _home(victim))
	var by_count: Array = [1, 2, 3].map(func(n): return _odds(v, [walked, _trace("t1", 1, 0, n, a)], b, a))
	print("  a walked to the victim's; b the Demon and a the Minion, against the other way round, by traces: %s" % [by_count])
	check(by_count[0] < by_count[1] and by_count[1] < by_count[2], "the more traces, the likelier the one who walked there was the Maniac")
	var one: PackedFloat64Array = _scores(v, [walked, _kept_home(1, b), _trace("t1", 1, 0, 1, a)])
	var two: PackedFloat64Array = _scores(v, [walked, _kept_home(1, b), _trace("t1", 1, 0, 2, a)])
	var three: PackedFloat64Array = _scores(v, [_trace("t1", 1, 0, 3, a), _trace("t2", 1, 1, 3, a), _trace("t3", 1, 2, 3, b)])
	check(one[_town(b, a)] < 1e-6 and two[_town(b, a)] > 1.0, "one trace is never the Maniac's: with b at home, the Demon must be someone else; two are (%s, %s)" % [one[_town(b, a)], two[_town(b, a)]])
	check(three[_town(b, a)] / three[_town(b, teller)] > 1.5, "three traces are the Maniac's two and a passer's: the one two of them fit is the likelier Maniac (%.1f times)" % (three[_town(b, a)] / three[_town(b, teller)]))
	var plain3: PackedFloat64Array = _scores(_with([[victim, 1]], [], ["poisoner", "revenant"]), [_kept_home(1, b), _trace("t1", 1, 0, 3, a), _trace("t2", 1, 1, 3, a), _trace("t3", 1, 2, 3, b)])
	check(plain3[_town(b, a)] < 1e-6, "which a Demon who kept home could never have left")
	# The same scene from the player's Trace Chain (TraceSolver's compiled scenes, which carry the third as w3; Quill, #1448).
	var chain: Dictionary = v.duplicate(true)
	var fits := func(who: String) -> Array: return ids.map(func(id): return 1.0 if id == who else 0.2)
	var scene: Dictionary = {"scene": "scene_" + victim, "night": 1, "scene_block": _home(victim), "victim_id": victim, "selected_trace_id": "",
		"two_cited": true, "scene_trace_count": 3, "w1": fits.call(b), "w2": fits.call(a), "w3": fits.call(a)}
	chain["trace_assessments"] = [{"digest": "three", "scenes": [scene]}]
	# Against the same Demon with someone the traces don't fit as the Minion.
	var over := func(view_: Dictionary) -> float:
		var s: PackedFloat64Array = _scores(view_, [_kept_home(1, me)])
		return s[_town(b, a)] / s[_town(b, teller)]
	var with_third: float = over.call(chain)
	var blind: Dictionary = chain.duplicate(true)
	blind.trace_assessments[0].digest = "two"
	blind.trace_assessments[0].scenes[0].erase("w3")
	var without: float = over.call(blind)
	check(with_third > without, "a Trace Chain's third trace is read too: two that fit a make a likelier the Maniac (%s against %s)" % [with_third, without])


## b walks to the second victim's after a's hanging. With a hanged as the Maniac that's the Demon's own first kill.
func _hanging() -> void:
	var second: String = teller
	var cards: Array = [_saw("s1", 1, a, _home(victim)), _kept_home(1, b), _saw("s2", 3, b, _home(second))]
	var s: PackedFloat64Array = _scores(_with([[victim, 1], [second, 3]], [[a, 2]]), cards)
	var plain: PackedFloat64Array = _scores(_with([[victim, 1], [second, 3]], [[a, 2]], ["poisoner", "revenant"]), cards)
	check(s[_town(b, a)] > 1.0 and plain[_town(b, a)] < 1e-6, "the kills change hands at the hanging: a before it, b after (%s with a Maniac on the script, %s without)" % [s[_town(b, a)], plain[_town(b, a)]])
	var stayed: PackedFloat64Array = _scores(_with([[victim, 1], [second, 3]], [[me, 2]]), cards)
	# A hanging takes the Maniac off that same night: the kill hours later is the Demon's.
	var same: Array = [_saw("s1", 1, a, _home(victim)), _kept_home(1, b), _saw("s2", 2, b, _home(second))]
	var night_of: PackedFloat64Array = _scores(_with([[victim, 1], [second, 2]], [[a, 2]]), same)
	var next_day: PackedFloat64Array = _scores(_with([[victim, 1], [second, 2]], [[a, 3]]), same)
	check(night_of[_town(b, a)] > 1.0 and next_day[_town(b, a)] < 1e-6, "from the night of the hanging itself (%s; hanged a day later, %s)" % [night_of[_town(b, a)], next_day[_town(b, a)]])
	check(stayed[_town(b, a)] < 1e-6, "someone else's hanging doesn't hand them over (%s)" % stayed[_town(b, a)])


func _bell() -> void:
	var toll: Dictionary = _card("toll", 1, {"kind": "report", "source": teller, "role": "sexton", "data": {"night": 1}})
	var cards: Array = [_saw("s1", 1, b, _home(victim)), _saw("s2", 2, a, _home(a))]
	var v: Dictionary = _with([[victim, 1]], [], ["maniac"])
	var rung: float = _scores(v, cards + [toll])[_town(b, a)]
	var quiet: float = _scores(v, cards)[_town(b, a)]
	check(rung > 10.0 * quiet, "a night the bell rang was the Demon's: b out at the victim's then fits (%s against %s)" % [rung, quiet])
	var lie: float = _scores(v, cards + [toll])[_town(b, teller)]
	var without: float = _scores(v, cards)[_town(b, teller)]
	var poisoned: Dictionary = toll.duplicate(true)
	poisoned["report_error"] = 0.4
	var hunted: Array = [_saw("s1", 1, a, _home(victim)), _kept_home(1, b)]
	var worked: float = _scores(v, hunted + [toll])[_town(b, a)]
	var failed: float = _scores(v, hunted + [poisoned])[_town(b, a)]
	var none: float = _scores(v, hunted)[_town(b, a)]
	check(worked < 1e-6 and failed > 0.3 * none and failed < 0.5 * none, "a bell that may have been poisoned may have stopped nobody (%s, %s, %s with no toll)" % [worked, failed, none])
	var relayed: Dictionary = toll.duplicate(true)
	relayed.merge({"relay_source": b, "relay_observed_at": {"day": 2, "phase": "night"}}, true)
	var from_evil: float = _scores(v, hunted + [relayed])[_town(b, a)]
	check(from_evil > 0.2 * none, "one an evil Medium claims the dead told of doesn't keep the Maniac home (%s)" % from_evil)
	check(lie < 10.0 * maxf(without, 1e-12), "a toll its own teller made up hands over nothing (%s against %s)" % [lie, without])


func _fits(v: Dictionary, cards: Array) -> PackedFloat64Array:
	Caches.clear_all()
	return Roles.fits_weights(v, towns, cards, {}, {}, true)


## The honest Veteran attacked by the Maniac: before, a town was impossible unless the Demon lived where the attacker came from.
func _veteran() -> void:
	var said: Dictionary = _card("vet", 2, {"kind": "report", "source": teller, "role": "veteran", "data": {"attacked": true, "block": _home(a)}})
	var on: PackedFloat64Array = _fits(_with([[victim, 1]], []), [said])
	var off: PackedFloat64Array = _fits(_with([[victim, 1]], [], ["poisoner", "revenant"]), [said])
	check(off[_town(b, a)] == 0.0, "without a Maniac on the script the attacker was the Demon")
	check(is_equal_approx(on[_town(b, a)], on[_town(a, b)] / 2.0) and on[_town(b, a)] > 0.0, "with one, a Minion living there may have been it: one kind in three, against two in three for the Demon (%.3f, %.3f)" % [on[_town(b, a)], on[_town(a, b)]])
	var gone: PackedFloat64Array = _fits(_with([[victim, 1]], [[a, 1]]), [said])
	check(gone[_town(b, a)] == 0.0, "not one hanged before that night")
	var v: Dictionary = _with([[victim, 1]], [])
	var walked: Array = [_saw("s1", 1, a, _home(victim))]
	var with_v: float = _odds(v, walked + [said], b, a) * on[_town(b, a)] / on[_town(a, b)]
	check(with_v > 0.0 and is_finite(with_v), "the two together stay possible (%.3f)" % with_v)


func _gravedigger() -> void:
	var v: Dictionary = _with([[victim, 1]], [[a, 2]])
	var walked: Array = [_saw("s1", 1, a, _home(victim))]
	var read := func(role: String) -> float: return _scores(v, walked + [_card("gd", 2, {"kind": "report", "source": teller, "role": "gravedigger", "data": {"executed": a, "role": role}})])[_town(b, a)]
	var none: float = _scores(v, walked)[_town(b, a)]
	check(read.call("maniac") > 2.0 * none and read.call("poisoner") < none, "a Gravedigger who finds the Maniac says who did the killing, and one who finds the Poisoner says who didn't (%s, %s; %s with neither)" % [read.call("maniac"), read.call("poisoner"), none])


## "The Demon spared them" counts as much as the Demon may have been the one choosing.
func _spared() -> void:
	var night := func(extra: Dictionary) -> Dictionary: return {"night": 1, "values": {"x": 4.0, "y": 0.0, "z": 0.0}}.merged(extra)
	var all: float = Connections.spared({"id": "me", "spared": [night.call({})]}, ["x", "y", "z"]).lean.x
	var part: float = Connections.spared({"id": "me", "spared": [night.call({"chose": 0.75})]}, ["x", "y", "z"]).lean.x
	check(is_equal_approx(part, 0.75 * all), "someone the killer passed over is suspected less for it (%.3f, against %.3f)" % [part, all])
	var nights: Array = Bridge.spared_nights(town)
	check(not nights.is_empty() and nights.all(func(n): return is_equal_approx(float(n.get("chose", 1.0)), 0.75)), "in play too: one Minion dealt out of four kinds leaves three in four (%d killing nights)" % nights.size())


## The review of #1450: whose word a reading is, and how far it's believed, reach the Maniac's weighing.
func _words() -> void:
	var v: Dictionary = _with([[victim, 1]], [[a, 2]])
	var walked: Array = [_saw("s1", 1, a, _home(victim))]
	var gd := func(role: String, more: Dictionary = {}) -> Dictionary: return _card("gd", 2, {"kind": "report", "source": teller, "role": "gravedigger", "data": {"executed": a, "role": role}}.merged(more))
	var at: int = _town(b, a)
	var none: float = _scores(v, walked)[at]
	for role in ["maniac", "poisoner"]:
		var by_evil: float = _scores(v, walked + [gd.call(role, {"relay_source": b, "relay_observed_at": {"day": 3, "phase": "night"}})])[at]
		check(is_equal_approx(by_evil, none), "the dead Gravedigger's %s, from an evil Medium, says nothing (%.3f, %.3f)" % [role, by_evil, none])
		var honest: float = _scores(v, walked + [gd.call(role)])[at]
		var doubted: float = _scores(v, walked + [gd.call(role, {"report_error": 0.9})])[at]
		check(absf(doubted - none) < 0.15 * absf(honest - none), "doubted nine parts in ten, it says next to nothing (%.3f against %.3f and %.3f)" % [doubted, honest, none])
	# The same card heard first-hand and then only through an evil soul, with nothing cleared between.
	Caches.clear_all()
	var at_first: float = LiveActivity.scores(towns, LiveActivity.factors(v, walked + [gd.call("poisoner")], {})[0])[at]
	var second_hand: Array = walked + [gd.call("poisoner", {"passed_by": {b: {"day": 3, "phase": "evening"}}})]
	var kept: float = LiveActivity.scores(towns, LiveActivity.factors(v, second_hand, {})[0])[at]
	check(is_equal_approx(kept, _scores(v, second_hand)[at]) and not is_equal_approx(kept, at_first), "how it was heard isn't mixed up between judgements (%.3f, %.3f)" % [kept, at_first])
	# A listener's own doubt, through the judge's.
	var own := v.duplicate(true)
	own["live_activity"] = true
	var card: Dictionary = gd.call("maniac")
	check(is_equal_approx(SourceDoubt.unmixed_error(own, {"id": me, "reading_doubt": {"gd": 0.9}}, card), 0.9) and Maniac.doubted(own, card) \
		and not Maniac.doubted(_with([[victim, 1]], [[a, 2]], ["poisoner", "revenant"]), card), "a listener persuaded the gift was turned carries it there, on these scripts only")
	# A Monitor who names the Maniac on the block they hunted on.
	var mon := func(role: String) -> Dictionary: return _card("mon", 1, {"kind": "report", "source": teller, "role": "monitor", "data": {"block": _home(victim), "walked": true, "role": role}})
	var w: Dictionary = _with([[victim, 1]], [])
	var named: float = _odds(w, walked + [mon.call("maniac")], b, a)
	var demon: float = _odds(w, walked + [mon.call("demon")], b, a)
	check(named > demon, "a Monitor who felt the Maniac pass says it wasn't the Demon who walked there (%.3f, %.3f if it was the Demon)" % [named, demon])


## Beside a Breathstealer, whose victim wakes silenced the day after its visit and dies the night after that. The Maniac's victims die at
## once, so every killing shows whose it was.
func _breathstealer() -> void:
	var bs := func(deaths: Array, hangings: Array, silenced: Array) -> Dictionary: return _with(deaths, hangings, ["maniac", "poisoner", "revenant"], ["breathstealer"], silenced)
	var handed: Dictionary = bs.call([[victim, 1]], [[a, 2]], [[teller, 3]])
	check(Maniac.possible(handed) and Maniac.hunted(handed) == {"maniac": 1 << 1, "demon": 1 << 2}, "a death with no silence is the Maniac's night, and a silence is the Demon's the night before")
	check(Maniac.hunted(bs.call([[victim, 1], [teller, 3]], [[a, 2]], [[teller, 3]])) == {"maniac": 1 << 1, "demon": 1 << 2}, "and the silenced one's death a night later isn't another visit")
	check(Maniac.hunted(_with([[victim, 1]], [[a, 2]])) == {"maniac": 0, "demon": 0}, "an ordinary Demon's killings show nothing")
	var odds: Dictionary = Maniac.hanged_odds(handed)
	var early: Dictionary = Maniac.hanged_odds(bs.call([[victim, 3]], [[a, 2]], []))
	print("  odds the one hanged was a Minion: x%.2f where the killings changed hands after it, x%.2f where the Maniac killed again" % [odds[a], early[a]])
	check(odds[a] > 3.0 and early[a] < 0.5, "killings that change when someone hangs point at them, and another of the Maniac's clears them of it")
	# As a listener judges it, with no card at all: a public fact.
	var blank := func(v: Dictionary) -> float:
		v.cards = []
		var q: Dictionary = Solver.empty_case()
		q.conclusion = {"type": "evil", "target": a, "at": v.get("alignment_epoch", "")}
		Caches.clear_all()
		return float(CaseEval.evaluate(v, q).people[a].posterior)
	check(blank.call(handed) > blank.call(_with([[victim, 1]], [[a, 2]])) and blank.call(handed) < 0.99, "before any card, they look worse than the same hanging beside an ordinary Demon, not proven")
	# It isn't counted again by the walks of a night: a sighting of somebody else entirely leaves the hanged soul's towns as they were.
	var lean := func(v: Dictionary) -> float:
		var w: PackedFloat64Array = _scores(v, [_saw("s", 1, me, _home(me))])
		return w[_town(b, a)] / w[_town(b, teller)]
	check(absf(lean.call(handed) - 1.0) < 0.05, "nor is it counted again with every night's walks (x%.3f)" % lean.call(handed))
	# Who walked. Seen at the victim's door on the Maniac's night, then hanged: the Maniac, not the Demon.
	var seen: Array = [_saw("s", 1, a, _home(victim))]
	check(_odds(bs.call([[victim, 1]], [], []), seen, b, a) > 3.0, "someone at the door of a victim who was never silenced is the Maniac, not the Demon")
	var visit: Dictionary = bs.call([], [], [[victim, 2]])
	check(_odds(visit, seen, b, a) < 0.5, "at the door of one who woke silenced, they're likelier the Demon")
	# On the first night the Demon visits only if there's no Maniac to do it.
	var first: Array = [_saw("s0", 0, a, _home(victim))]
	var plain: float = _odds(bs.call([[victim, 1]], [], []), first, a, b)
	var marked: float = _odds(bs.call([], [], [[victim, 1]]), first, a, b)
	print("  seen at a door on the first night, the Demon rather than the Minion: x%.2f where the Maniac killed next, x%.2f where the victim woke silenced" % [plain, marked])
	check(marked > 2.0 * plain, "being out on the first night says less of the Demon where a Maniac was to hunt")
	# A bell gives its night to the Demon.
	var tolled: Dictionary = bs.call([[victim, 1], [me, 3]], [], [[teller, 3]])
	var walks: Array = [_saw("s1", 1, a, _home(victim)), _saw("s3", 3, a, _home(me))]
	var bell: Dictionary = _card("bell", 2, {"kind": "report", "source": victim, "role": "sexton", "data": {"night": 2}})
	var no_bell: float = _odds(tolled, walks, b, a)
	var with_bell: float = _odds(tolled, walks + [bell], b, a)
	print("  the one at both doors the Maniac: x%.2f, x%.2f with a bell told of on the night between" % [no_bell, with_bell])
	check(with_bell > no_bell, "a bell explains the Demon's visit between the Maniac's killings")
	# A believed bell changes what the killings say of whoever hanged (review of #1478): each town's own weight, not one soul against another.
	# A town where the teller is good and sound believes it.
	var hanged_evil := func(v: Dictionary, cards: Array, who: String) -> float:
		v.cards = cards
		v["live_activity"] = true
		v.world_options["roles"] = true
		# Whoever hanged is dead, so no longer the Demon: the game would be over.
		v.people = v.people.map(func(p): return p.merged({"alive": p.id != who}, true))
		var q: Dictionary = Solver.empty_case()
		q.cards = cards.map(func(c): return c.id)
		q.conclusion = {"type": "evil", "target": who, "at": v.get("alignment_epoch", "")}
		Caches.clear_all()
		CaseEval.capture_worlds = true
		CaseEval.captured = []
		CaseEval.evaluate(v, q)
		CaseEval.capture_worlds = false
		var w: PackedFloat64Array = CaseEval.captured[-1].worlds
		CaseEval.captured = []
		var tb: int = 1 << ids.find(teller)
		var now: Array = Solver.universe(v)
		var all: float = 0.0
		var hit: float = 0.0
		for i in range(now.size()):
			if int(now[i].evil) & tb != 0 or (str(now[i].modifier) == "delusional" and int(now[i].holders) & tb != 0) or int(now[i].demon) == ids.find(who):
				continue
			all += w[i]
			hit += w[i] if int(now[i].evil) & (1 << ids.find(who)) != 0 else 0.0
		return hit / all
	var toll: Dictionary = _card("toll", 2, {"kind": "report", "source": teller, "role": "sexton", "data": {"night": 2}})
	var hanged_before: Dictionary = bs.call([[victim, 1]], [[a, 2]], [[b, 3]])
	var blamed: float = hanged_evil.call(hanged_before.duplicate(true), [], a)
	var excused: float = hanged_evil.call(hanged_before.duplicate(true), [toll], a)
	var hanged_after: Dictionary = bs.call([[victim, 1], [me, 3], [b, 3]], [[a, 4]], [[b, 3], [teller, 5]])
	var muddled: float = hanged_evil.call(hanged_after.duplicate(true), [], a)
	var restored: float = hanged_evil.call(hanged_after.duplicate(true), [toll], a)
	var even: float = hanged_evil.call(bs.call([[victim, 1]], [[a, 2]], []), [], a)
	print("  the one hanged evil, their teller believed: %.3f then %.3f with a bell that night; hanged after a bell, %.3f then %.3f; %.3f with nothing after" % [blamed, excused, muddled, restored, even])
	check(blamed > even + 0.1 and absf(excused - even) < 0.05, "a believed bell on the night they hanged takes back the blame, with no other card")
	check(restored > muddled + 0.1, "and one between the Maniac's killings restores the case against a Maniac hanged later")
	# Nothing kept from one judgement to the next.
	Caches.clear_all()
	var twice := func(v: Dictionary, cards: Array) -> float:
		v.cards = cards
		var q: Dictionary = Solver.empty_case()
		q.cards = cards.map(func(c): return c.id)
		q.conclusion = {"type": "evil", "target": a, "at": v.get("alignment_epoch", "")}
		return float(CaseEval.evaluate(v, q).people[a].posterior)
	var warm: Array = [hanged_before, hanged_after, _with([[victim, 1]], [[a, 2]]), hanged_before].map(func(v): return twice.call(v.duplicate(true), [toll]))
	var fresh: Array = [hanged_before, hanged_after, _with([[victim, 1]], [[a, 2]]), hanged_before].map(func(v):
		Caches.clear_all()
		return twice.call(v.duplicate(true), [toll]))
	check(range(4).all(func(i): return is_equal_approx(warm[i], fresh[i])), "judged one after another, each comes out as it does afresh")
	# A quiet night after the Maniac's killing has no guard of the night before to thank.
	var quiet: Dictionary = bs.call([[victim, 1]], [[a, 2]], [[b, 3]])
	check(Protection.cause_nights(quiet, 2) == [2] and Protection.cause_nights(quiet, 4) == [3, 4], "a quiet night when the killing changes hands credits nobody for the night before")
	var s = ScriptDef.default_script()
	s.minions = ["maniac", "poisoner", "revenant", "changeling"]
	s.demons = ["breathstealer"]
	check(s.check(7).errors.is_empty(), "a script may pair the two now")


## Beside a Vindictus, hanging the Maniac does two things that night: the killing changes hands, and nobody can be seen. Whether it was dark goes by
## whether the hanged soul was a Minion, whichever Minion hunted, so the two are weighed together without getting in each other's way.
func _vindictus() -> void:
	var on := func(demons: Array) -> Dictionary: return _with([[victim, 1], [teller, 2]], [[a, 2]], ["maniac", "poisoner", "revenant"], demons)
	var dark: Dictionary = on.call(["vindictus"])
	var plain: Dictionary = on.call(["demon"])
	check(Maniac.possible(dark) and LiveActivity.factors(dark, [_saw("s1", 1, a, _home(victim))], {})[0].has("maniac"), "a Maniac is weighed beside a Vindictus")
	var before: Array = [_saw("s1", 1, a, _home(victim)), _kept_home(1, b)]
	# The player watched the second victim's block the night a hanged, and saw nobody.
	var nobody: Dictionary = _card("watch", 2, {"kind": "coverage", "source": "player", "block": _home(teller), "excluded": []})
	var at: int = _town(b, a)
	var unseen_dark: float = _scores(dark, before + [nobody])[at]
	var unseen_plain: float = _scores(plain, before + [nobody])[at]
	print("  a the Maniac and b the Demon, nobody seen at the new victim's the night a hanged: %.3f beside a Vindictus, %.3f beside an ordinary Demon" % [unseen_dark, unseen_plain])
	check(unseen_dark > 2.0 * unseen_plain, "nobody seen on the night the killing changes hands fits a hanged Maniac beside a Vindictus")
	# Seen there after all, by the player's own eyes: it wasn't dark, so a was no Minion, let alone the Maniac.
	var walked: Dictionary = _saw("s2", 2, b, _home(teller))
	check(_scores(dark, before + [walked])[at] < 0.05 * _scores(plain, before + [walked])[at], "and somebody seen that night doesn't")
	# The nights after are ordinary ones, with the Demon hunting.
	var later := func(demons: Array) -> Dictionary: return _with([[victim, 1], [me, 3]], [[a, 2]], ["maniac", "poisoner", "revenant"], demons)
	var cards: Array = before + [_saw("s3", 3, b, _home(me))]
	check(is_equal_approx(_scores(later.call(["vindictus"]), cards)[at], _scores(later.call(["demon"]), cards)[at]), "the nights before and after are read as beside an ordinary Demon")
	# Someone good hanged, not Marked: no dark, and the Maniac hunts on.
	var good: int = _town(b, me)
	check(is_equal_approx(_scores(dark, before + [walked])[good], _scores(plain, before + [walked])[good]), "nor does it change a town where the one hanged was good")
	var s = ScriptDef.default_script()
	s.minions = ["maniac", "poisoner", "revenant", "changeling"]
	s.demons = ["vindictus"]
	check(s.check(7).errors.is_empty(), "a script may pair the two now")


## Beside a Hexer, nothing marks whose a killing was. The Maniac walks to the door and the hex accounts for nothing on its nights; on the others
## nobody walks, and where the Demon spent the day is what tells (LiveActivityKernel.HexFactor).
func _hexer() -> void:
	var on := func(deaths: Array, hangings: Array, minions: Array = ["maniac"]) -> Dictionary: return _with(deaths, hangings, minions, ["daykiller"])
	var one: Dictionary = on.call([[victim, 1]], [])
	check(Maniac.possible(one) and Maniac.hunted(one) == {"maniac": 0, "demon": 0}, "a Maniac is weighed beside a Hexer, and no killing shows whose it was")
	# At the victim's door. The Maniac moves there as a walking Demon does; a Hexer's Minion has no reason to be there.
	var door: Array = [_saw("s1", 1, a, _home(victim))]
	var at: int = _town(b, a)
	var hunts: float = _scores(one, door)[at]
	var walks: float = _scores(_with([[victim, 1]], [], ["revenant"]), door)[_town(a, b)]
	var idle: float = _scores(on.call([[victim, 1]], [], ["revenant"]), door)[at]
	print("  seen at the victim's door: x%.2f as the Maniac beside a Hexer, x%.2f as a walking Demon, x%.2f as a Hexer's other Minion" % [hunts, walks, idle])
	check(is_equal_approx(hunts, walks) and hunts > 2.0 * idle, "at the victim's door, they fit the Maniac beside a Hexer as they'd fit a walking Demon")
	# Where b spent the day: at the victim's workplace all day, or never near it.
	var work: String = str(view.people.filter(func(p): return p.id == victim)[0].work)
	var day := func(d: int, who: String, loc: String) -> Array:
		return range(3).map(func(p): return _card("day%d%d%s" % [d, p, who], -1, {"kind": "location", "source": "player", "subject": who, "loc": loc, "day": d, "phase": ["morning", "afternoon", "evening"][p], "observed_at": {"day": d, "phase": ["morning", "afternoon", "evening"][p]}}))
	var elsewhere: String = "graveyard" if work != "graveyard" else "well"
	var tells := func(v: Dictionary, d: int, extra: Array = []) -> float:
		return _scores(v, day.call(d, b, work) + extra)[at] / _scores(v, day.call(d, b, elsewhere) + extra)[at]
	var plain: float = tells.call(on.call([[victim, 1]], [], ["revenant"]), 1)
	var living: float = tells.call(one, 1)
	# The same killing on the second night, after the Maniac hanged that day, or with a bell told of.
	var after: float = tells.call(on.call([[victim, 2]], [[a, 2]]), 2)
	var bell: Dictionary = _card("bell", 2, {"kind": "report", "source": teller, "role": "sexton", "data": {"night": 2}})
	var rung: float = tells.call(on.call([[victim, 2]], []), 2, [bell])
	var unsure: float = tells.call(on.call([[victim, 1]], [], ["maniac", "poisoner", "revenant"]), 1)
	print("  the Hexer by the victim's workplace all day, against nowhere near: x%.2f with no Maniac, x%.2f with one hunting, x%.2f after it hangs, x%.2f on a bell night, x%.2f where it may have been dealt" % [plain, living, after, rung, unsure])
	check(plain > 2.0, "with no Maniac, a Hexer's day by the victim tells against it")
	check(is_equal_approx(living, 1.0), "on a Maniac's night it says nothing, since no hex did it")
	check(is_equal_approx(after, plain) and is_equal_approx(rung, plain), "after the Maniac hangs, and on a night the bell rang, it says as much as ever")
	check(unsure > 1.2 and unsure < plain, "and where a Maniac may have been dealt, it says something in between")
	# A Hexer keeps no particular night at home: being seen out says no more of it than of any Minion.
	var out: Array = [_saw("s2", 1, b, _home(teller))]
	check(is_equal_approx(_scores(one, out)[at], _scores(on.call([], [], ["maniac"]), out)[at]), "a Hexer out on the Maniac's night is no stranger than on a quiet one")
	# Two traces are the Maniac's, and the killings after it hangs leave one.
	var pair: Array = [_trace("t1", 1, 0, 2, a), _trace("t2", 1, 1, 2, a)]
	var many: Dictionary = on.call([[victim, 1]], [], ["maniac", "poisoner", "revenant"])
	check(_odds(many, pair, b, a) > 1.5 * _odds(many, [_trace("t1", 1, 0, 1, a)], b, a), "two traces of one soul say the Minion more than one trace does")
	# The same soul walks every one of its nights, so a listener reads them together, beside the days.
	check(Connections.row(one) == "hunted" and Connections.row(on.call([], [], ["revenant"])) == "hexer", "its nights are read together, not one by one as a lone Hexer's are")
	var by_id: Dictionary = {}
	for c in [_saw("s1", 1, a, _home(victim)), _saw("s3", 3, a, _home(teller))] + day.call(1, b, work):
		by_id[c.id] = c
	var kinds: Array = Connections.items(by_id, by_id.keys(), ids, "hunted").map(func(it): return it.kind)
	check(kinds.count("movement") == 1 and kinds.count("day") == 1 and not "unit" in kinds, "with the days counted once beside them (%s)" % [kinds])
	# As a listener weighs it, connection by connection: a told bell reaches the walks and the days (Codex on #1483).
	var gained := func(v: Dictionary, cards: Array, key: String) -> Dictionary:
		v = v.duplicate(true)
		v.cards = cards
		v["live_activity"] = true
		v.world_options["roles"] = true
		Caches.clear_all()
		var run: Dictionary = Connections.begin(v, Solver.empty_case(), CaseEval.neutral_listener(v))
		var by: Dictionary = {}
		for c in cards:
			by[c.id] = c
		var it: Array = Connections.items(by, by.keys(), run.people, run.row, Maniac.possible(v)).filter(func(x): return x.key == key)
		return Connections.value(run, it[0]).lean
	var quiet_day: Dictionary = gained.call(on.call([[victim, 2]], []), day.call(2, b, work), "day")
	var bell_day: Dictionary = gained.call(on.call([[victim, 2]], []), day.call(2, b, work) + [bell], "day")
	print("  a day by the victim's workplace, as a listener weighs it: %+.2f on b, %+.2f with a bell told of that night" % [quiet_day.get(b, 0.0), bell_day.get(b, 0.0)])
	check(bell_day.get(b, 0.0) > quiet_day.get(b, 0.0) + 0.3, "a listener told of the bell counts that day against a Hexer")
	# One at the door of each killing, and the first of them home for the second: only a bell lets them be the Maniac and the Demon.
	var steps: Array = [_saw("s1", 1, a, _home(teller)), _kept_home(2, a), _saw("s2", 2, b, _home(victim))]
	var two: Dictionary = _with([[teller, 1], [victim, 2]], [], ["maniac"])
	bell["source"] = me
	var walk_alone: Dictionary = gained.call(two, steps, "movement")
	var walk_bell: Dictionary = gained.call(two, steps + [bell], "movement")
	print("  one at each door, beside an ordinary Demon, as a listener weighs it: %+.2f and %+.2f, or %+.2f and %+.2f with the bell" % [walk_alone.get(a, 0.0), walk_alone.get(b, 0.0), walk_bell.get(a, 0.0), walk_bell.get(b, 0.0)])
	check(walk_bell.get(a, 0.0) + walk_bell.get(b, 0.0) > walk_alone.get(a, 0.0) + walk_alone.get(b, 0.0) + 0.3, "and can take both walkers for the killers, one on each night")
	check(Connections.items(by_id.merged({"bell": bell}), by_id.keys() + ["bell"], ids, "hunted", true).filter(func(it): return "bell" in it.ids).size() == 1, "the bell itself still counts once")
	# A quiet night: a Hexer's hex may find nobody, but a Maniac always comes.
	var rivals := func(v: Dictionary, night: int) -> float: return LiveActivity.quiet_rivals(v, {}, teller, night)
	var hung: Dictionary = on.call([], [[a, 1]], ["maniac", "poisoner"])
	print("  what else explains a quiet night: %.2f with a lone Hexer, %.2f beside a Maniac, %.2f once somebody has hanged" % [rivals.call(on.call([], [], ["poisoner", "revenant"]), 1), rivals.call(on.call([], [], ["maniac", "poisoner"]), 1), rivals.call(hung, 2)])
	check(rivals.call(on.call([], [], ["maniac", "poisoner"]), 1) < rivals.call(hung, 2) and rivals.call(hung, 2) < rivals.call(on.call([], [], ["poisoner", "revenant"]), 1), "a guard explains a quiet night better where a Maniac may hunt, and less so once somebody has hanged")
	var s = ScriptDef.default_script()
	s.minions = ["maniac", "poisoner", "revenant", "changeling"]
	s.demons = ["daykiller"]
	check(s.check(7).errors.is_empty() and not ScriptBuilder.jinxed("maniac", ["daykiller"]), "a script may pair the two now")


## Two kinds of Demon on the script: which it is stays one hidden fact for the whole game, and each is weighed with its own Maniac.
func _two_demons() -> void:
	var minions: Array = ["maniac", "poisoner", "revenant"]
	var on := func(demons: Array, deaths: Array, hangings: Array, silenced: Array = []) -> Dictionary: return _with(deaths, hangings, minions, demons, silenced)
	var cards: Array = [_saw("s1", 1, a, _home(victim)), _trace("t1", 1, 0, 2, a), _saw("s2", 2, b, _home(teller))]
	var near := func(x: PackedFloat64Array, y: PackedFloat64Array) -> bool: return x.size() == y.size() and range(x.size()).all(func(i): return absf(x[i] - y[i]) <= 1e-6 * maxf(1.0, absf(y[i])))
	for other in ["vindictus", "daykiller"]:
		var one: PackedFloat64Array = _scores(on.call(["demon"], [[victim, 1], [teller, 2]], [[a, 2]]), cards)
		var two: PackedFloat64Array = _scores(on.call([other], [[victim, 1], [teller, 2]], [[a, 2]]), cards)
		var both: PackedFloat64Array = _scores(on.call(["demon", other], [[victim, 1], [teller, 2]], [[a, 2]]), cards)
		check(Maniac.possible(on.call(["demon", other], [], [])) and near.call(both, PackedFloat64Array(range(one.size()).map(func(i): return 0.5 * (one[i] + two[i])))), "beside an ordinary Demon or a %s, a town is weighed halfway between the two" % other)
	var said: Dictionary = on.call(["demon", "daykiller"], [[victim, 1], [teller, 2]], [[a, 2]])
	said["declared_demon_type"] = "hexer"
	check(near.call(_scores(said, cards), _scores(on.call(["daykiller"], [[victim, 1], [teller, 2]], [[a, 2]]), cards)) and Connections.row(said) == "hunted", "and once the town declares a Hexer, as beside a Hexer alone")
	# A Breathstealer beside another. Nothing says whose a killing was until someone wakes silenced; then it's the Breathstealer, and was all along.
	for other in ["demon", "vindictus", "daykiller"]:
		var pair: Array = [other, "breathstealer"]
		check(Maniac.hunted(on.call(pair, [[victim, 1]], [[a, 2]])) == {"maniac": 0, "demon": 0}, "beside a %s or a Breathstealer, a killing shows nothing by itself" % other)
		var told: Dictionary = on.call(pair, [[victim, 1]], [[a, 2]], [[b, 3]])
		var alone: Dictionary = on.call(["breathstealer"], [[victim, 1]], [[a, 2]], [[b, 3]])
		check(Maniac.hunted(told) == Maniac.hunted(alone) and Maniac.hanged_odds(told) == Maniac.hanged_odds(alone) and near.call(_scores(told, cards), _scores(alone, cards)), "until someone wakes silenced: then the first killing was the Maniac's, and the one hanged is blamed as beside a Breathstealer alone")
	# So it is on a script with no Maniac.
	var quiet: Array = ["poisoner", "revenant"]
	check(near.call(_scores(_with([[victim, 2]], [], quiet, ["daykiller", "breathstealer"], [[victim, 2]]), cards), _scores(_with([[victim, 2]], [], quiet, ["breathstealer"], [[victim, 2]]), cards)), "with no Maniac either, someone silenced means it's no Hexer")
	# Undeclared, a listener reads each night by itself, with what it's been told of who hunted beside it.
	var bell: Dictionary = _card("bell", 2, {"kind": "report", "source": teller, "role": "sexton", "data": {"night": 2}})
	var by_id: Dictionary = {}
	for c in cards + [bell]:
		by_id[c.id] = c
	var nights: Array = Connections.items(by_id, by_id.keys(), ids, Connections.row(on.call(["demon", "daykiller"], [], [])), true).filter(func(it): return str(it.key).begins_with("night:") or str(it.key).begins_with("trace:"))
	check(nights.size() == 3 and nights.all(func(it): return "bell" in it.ctx), "undeclared, a told bell is read beside every night and trace")
	var s = ScriptDef.default_script()
	s.minions = ["maniac", "poisoner", "revenant", "changeling"]
	s.demons = ["demon", "daykiller", "breathstealer", "vindictus"]
	check(s.jinx_problems().is_empty() and not ScriptBuilder.jinxed("maniac", s.demons), "a script may hold a Maniac with any Demons")


func _others() -> void:
	var cards: Array = [_saw("s1", 1, a, _home(victim)), _trace("t1", 1, 0, 2, a)]
	check(not LiveActivity.factors(_with([[victim, 1]], [], ["poisoner", "scion"]), cards, {})[0].has("maniac"), "nor on a script without one")
	check(not LiveActivity.factors(_with([[victim, 1]], [], []), cards, {})[0].has("maniac"), "nor where the script isn't known")
