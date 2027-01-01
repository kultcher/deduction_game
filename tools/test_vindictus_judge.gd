## The judge's half of the Vindictus (experimental; Michael, Dec 24): after a Minion's hanging the Demon can't be seen out that night, and
## it's never announced. Everyone else is seen as usual (Michael, Dec 29: "let's hide only the demon"). So a night after a hanging is
## weighed both ways:
##   - in towns where the hanged soul was a Minion, not seeing the Demon says nothing, and a good soul can't have seen it;
##   - what's said of anybody but the Demon reads as on any night, whoever was hanged;
##   - where the hanged soul was good, or the Demon, that night reads as any other; a Marked soul brings it at the usual rate;
##   - where a Scion could have risen after them, as likely as not they were the Demon, and it was an ordinary night;
##   - the Lamplighter's count and other Demons' scripts aren't touched.
## The view is a real listener's in a real Vindictus town. The hanging is set on top (a real public event), and the night's
## watch reports and sightings, so each is there alone.
##   godot --headless --path . --script res://tools/test_vindictus_judge.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Solver = preload("res://workshop/solver.gd")
const History = preload("res://workshop/live_history.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")
const DarkNights = preload("res://workshop/dark_nights.gd")
const Caches = preload("res://workshop/caches.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks := 0
var fails := 0
var view: Dictionary
var plan: Dictionary
var towns: Array
var hanged: String
var h: int
var watcher: String
var other: String
var seen: String
var block: String


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_run()
	print("Vindictus, the judge's half: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _card(id: String, d: Dictionary) -> Dictionary:
	var c: Dictionary = {"id": id, "fact_id": id, "night": 2, "observed_at": {"day": 2, "phase": "night"}, "reported_at": {"day": 3, "phase": "evening"}, "text": id}
	c.merge(d, true)
	return c


## `v` as the script with only this Demon has it. No Changeling, whose stolen face could be the Demon's, unless `also` has it.
func _with(v: Dictionary, demon: String, also: Array = []) -> Dictionary:
	var out: Dictionary = v.duplicate(true)
	out["script_demons"] = [demon]
	out["script_minions"] = ["poisoner"] + also
	return out


func _scores(v: Dictionary, cards: Array) -> PackedFloat64Array:
	Caches.clear_all()
	return LiveActivity.scores(towns, LiveActivity.factors(v, cards, {})[0])


func _run() -> void:
	var script := func():
		var s = ScriptDef.default_script()
		s.demons = ["vindictus"]
		return s
	# Setup only: a good listener with a judged view at the third day's meeting, someone killed the night before, and four others alive who
	# don't live where they were killed. Ten people, so that a third evil soul can be the one telling.
	var f: Dictionary = Seeds.search(3, func(g):
		var dead: Array = g.w.npcs.filter(func(p): return not p.alive and p.death_cause == "demon" and p.death_day == 2)
		for l in g.w.living_good():
			if dead.size() == 1 and g._workshop_plans.get(l.id + ":good", {}).has("prepared") and g.w.living().filter(func(p): return p != l and p.home_block != dead[0].home_block).size() >= 4:
				return {"l": l.id, "victim": dead[0].id}
		return {}, 10, Seeds.SEEDS_FROM, 30, script)
	check(not f.is_empty(), "a Vindictus town at its third meeting")
	if f.is_empty():
		return
	plan = f.g._workshop_plans[f.l + ":good"]
	view = plan.prepared.view.duplicate(true)
	check(view.script_demons == ["vindictus"], "the listener knows the script")
	var away: String = str(view.people.filter(func(p): return p.id == f.victim)[0].home)
	var living: Array = view.people.filter(func(p): return p.alive and p.id != f.l and str(p.home) != away).map(func(p): return str(p.id))
	hanged = living[0]
	watcher = living[1]
	other = living[2]
	seen = living[3]
	h = Solver.person_index(view, hanged)
	var events: Array = view.timeline.events.filter(func(e): return str(e.get("kind", "")) != "execution")
	view.timeline = History.from_events(events + [{"kind": "execution", "subjects": [hanged], "at": {"day": 2, "phase": "evening"}, "by": ""}])
	# Where the Demon went that night: seen or missed anywhere else, it says as little of them as of anyone.
	block = str(view.people.filter(func(p): return p.id == f.victim)[0].home)
	towns = Solver.universe(view)
	var empty: Dictionary = _card("empty", {"kind": "report", "source": watcher, "role": "nightwatch", "data": {"block": block, "who": seen, "out": false}})
	var saw: Dictionary = _card("saw", {"kind": "sighting", "source": other, "subject": seen, "subjects": [seen], "block": block})
	var lookout: Dictionary = _card("lookout", {"kind": "coverage", "source": "player", "block": block, "excluded": [], "hearing_weight": 1.0})
	var count: Dictionary = _card("count", {"kind": "report", "source": watcher, "role": "lamplighter", "data": {"count": 1}})
	_kinds(empty, saw, lookout, count)
	_unseen(empty, seen, "a watch that didn't see them")
	# Someone who lives where the player watched.
	lookout.block = str(view.people.filter(func(p): return p.id == seen)[0].home)
	_unseen(lookout, seen, "an empty lookout")
	_seen(saw)
	_other(empty, count)
	_two_demons(empty, saw)
	_martyr()
	_strict(empty, saw)
	_judged(empty, saw)


func _kinds(empty: Dictionary, saw: Dictionary, lookout: Dictionary, count: Dictionary) -> void:
	var mine: Dictionary = _card("mine", {"kind": "sighting", "source": other, "subject": other, "subjects": [other], "admitted": true, "block": block})
	var vouch: Dictionary = _card("vouch", {"kind": "alibi", "source": other, "subject": seen})
	var home: Dictionary = _card("home", {"kind": "alibi", "source": seen, "subject": seen})
	check([empty, lookout, saw, _wake(true)].all(func(c): return DarkNights.watched(c)) and [vouch, mine, home, count].all(func(c): return not DarkNights.watched(c)),
		"a glimpse, a watch and the lookout turn on who could be seen; staying in, one's own word and a count don't")


func _group(ok: Callable) -> Array:
	return range(towns.size()).filter(func(i): return ok.call(towns[i]))


func _minion(w: Dictionary) -> bool: return int(w.evil) & (1 << h) != 0 and int(w.demon) != h
func _plain(w: Dictionary) -> bool: return (int(w.evil) & (1 << h) == 0 and int(w.get("marked", -1)) != h) or int(w.demon) == h
func _is_marked(w: Dictionary) -> bool: return int(w.evil) & (1 << h) == 0 and int(w.get("marked", -1)) == h


func _near(a: float, b: float) -> bool: return absf(a - b) <= 1e-6 * maxf(absf(a), absf(b))


## `who` wasn't seen that night. If they were the Demon and hidden, it says nothing.
func _unseen(card: Dictionary, who: String, what: String) -> void:
	var usual: PackedFloat64Array = _scores(_with(view, "demon"), [card])
	var dark: PackedFloat64Array = _scores(_with(view, "vindictus"), [card])
	var w: int = Solver.person_index(view, who)
	# What the same words score saying nothing of them, on an ordinary night's scale.
	var said_nothing: Dictionary = LiveActivity.factors(_with(view, "demon"), DarkNights.missed([card], [2], who), {})[0]
	var ordinary: Dictionary = LiveActivity.factors(_with(view, "demon"), [card], {})[0]
	var scale: float = float(said_nothing.profiles[w].good) / float(ordinary.profiles[w].good)
	var blind: PackedFloat64Array = LiveActivity.scores(towns, said_nothing)
	# A watch is now and then wrong about somebody at home, too.
	var close := func(a: float, b: float) -> bool: return absf(a - b) <= 0.01 * b
	var t: int = 0 if card.source == "player" else 1 << Solver.person_index(view, str(card.source))
	check(_group(_plain).all(func(i): return absf(dark[i] - usual[i]) <= 1e-9 * absf(usual[i])), "%s: an ordinary night where the hanged soul was good, or the Demon" % what)
	var minion: Array = _group(_minion)
	var theirs: Array = minion.filter(func(i): return int(towns[i].demon) == w)
	check(not theirs.is_empty() and theirs.all(func(i): return dark[i] > usual[i] and (int(towns[i].evil) & t != 0 or close.call(dark[i], blind[i] * scale))), "%s: it says nothing where the hanged soul was a Minion and they're the Demon" % what)
	if str(card.kind) == "report":
		var rest: Array = minion.filter(func(i): return int(towns[i].demon) != w)
		check(not rest.is_empty() and rest.all(func(i): return _near(dark[i], usual[i])), "%s: with anyone else the Demon, it says what it always does" % what)
	var marked: Array = _group(_is_marked).filter(func(i): return int(towns[i].demon) == w and int(towns[i].evil) & t == 0)
	var p: float = Tuning.Setup.MARKED_CHECK_CHANCE
	check(not marked.is_empty() and marked.all(func(i): return close.call(dark[i], (1.0 - p) * usual[i] + p * blind[i] * scale)), "%s: a Marked soul's hanging hides the Demon at the usual rate" % what)
	var heir: PackedFloat64Array = _scores(_with(view, "vindictus", ["scion"]), [card])
	var heir_usual: PackedFloat64Array = _scores(_with(view, "demon", ["scion"]), [card])
	# (Where a script of one kind of Minion allows the town at all.)
	var could: Array = theirs.filter(func(i): return dark[i] > 0.5)
	check(not could.is_empty() and could.all(func(i): return heir[i] > heir_usual[i] and heir[i] < dark[i]), "%s: with a Scion on the script the hanged soul may have been the Demon, so it's in between" % what)


## Someone was seen that night: a good teller can only have been wrong if they were the hidden Demon. An evil one says it as often as on
## any night.
func _seen(saw: Dictionary) -> void:
	var hearsay: Dictionary = saw.duplicate(true)
	hearsay["hearing_weight"] = 0.6
	for it in [[saw, 0.01, "a glimpse"], [hearsay, 0.6, "a glimpse heard at 60%"], [_wake(true, 0.05), 0.2, "a watch's word that they were out"]]:
		var card: Dictionary = it[0]
		var usual: PackedFloat64Array = _scores(_with(view, "demon"), [card])
		var dark: PackedFloat64Array = _scores(_with(view, "vindictus"), [card])
		var w: int = Solver.person_index(view, seen)
		var t: int = 1 << Solver.person_index(view, str(card.source))
		var minion: Array = _group(_minion)
		var good: Array = minion.filter(func(i): return int(towns[i].demon) == w and int(towns[i].evil) & t == 0)
		var evil: Array = minion.filter(func(i): return int(towns[i].demon) == w and int(towns[i].evil) & t != 0)
		var ratio := func(of: Array) -> float: return of.reduce(func(a, i): return a + dark[i], 0.0) / of.reduce(func(a, i): return a + usual[i], 0.0)
		print("  %s: where they're the Demon, %.4f of an ordinary night from a good teller, %.4f from an evil one" % [it[2], ratio.call(good), ratio.call(evil)])
		check(ratio.call(good) < it[1], "%s: an honest one all but clears them of being the Demon" % it[2])
		check(ratio.call(evil) > 0.5 and ratio.call(evil) < 1.5, "%s: an evil one says it as often as on any night" % it[2])
		check(minion.filter(func(i): return int(towns[i].demon) != w).all(func(i): return _near(dark[i], usual[i])), "%s: with anyone else the Demon, it says what it always does" % it[2])
		check(_group(_plain).all(func(i): return absf(dark[i] - usual[i]) <= 1e-9 * absf(usual[i])), "%s: and nothing changes where the hanged soul was good" % it[2])
	# With a Changeling about, the face they saw may have been stolen, so it clears them by less.
	var ways: Array = [_scores(_with(view, "demon", ["changeling"]), [saw]), _scores(_with(view, "vindictus", ["changeling"]), [saw])]
	var it_was: Array = _group(_minion).filter(func(i): return int(towns[i].demon) == Solver.person_index(view, seen) and ways[0][i] > 0.0)
	var left: float = it_was.reduce(func(a, i): return a + ways[1][i], 0.0) / it_was.reduce(func(a, i): return a + ways[0][i], 0.0)
	print("  a glimpse, with a Changeling on the script: %.4f" % left)
	check(left > 0.02 and left < 0.6, "a glimpse clears them by less where a Changeling could have worn their face")
	# That they were seen going in for the night and staying in tells what it always does.
	var vouch: Dictionary = _card("vouch", {"kind": "alibi", "source": other, "subject": seen})
	Caches.clear_all()
	check(not LiveActivity.factors(_with(view, "vindictus"), [vouch], {})[0].has("dark_mix"), "a word that they stayed in is read as ever")


func _other(empty: Dictionary, count: Dictionary) -> void:
	Caches.clear_all()
	var v: Dictionary = _with(view, "vindictus")
	check(LiveActivity.factors(v, [empty], {})[0].has("dark_mix") and not LiveActivity.factors(_with(view, "demon"), [empty], {})[0].has("dark_mix"), "only with the Vindictus on the script")
	check(not LiveActivity.factors(v, [count], {})[0].has("dark_mix"), "a Lamplighter counts as ever")
	var before: Dictionary = empty.duplicate(true)
	before.night = 1
	before.observed_at.day = 1
	check(not LiveActivity.factors(v, [before], {})[0].has("dark_mix"), "nor is a night with no hanging before it")


func _wake(out: bool, b: float = 0.0) -> Dictionary:
	return _card("wake", {"kind": "report", "source": watcher, "role": "nightwatch", "data": {"block": block, "who": seen, "out": out}}.merged({"report_error": b} if b > 0.0 else {}))


## Which Demon it is, is one fact for the whole game: what one night after a hanging says of it bears on every other (review of #1411).
func _two_demons(empty: Dictionary, saw: Dictionary) -> void:
	var v: Dictionary = view.duplicate(true)
	v.timeline = History.from_events(v.timeline.events + [{"kind": "execution", "subjects": [watcher], "at": {"day": 1, "phase": "evening"}, "by": ""}])
	var first: Dictionary = saw.duplicate(true)
	first.merge({"id": "first", "fact_id": "first", "subject": hanged, "subjects": [hanged], "night": 1, "observed_at": {"day": 1, "phase": "night"}}, true)
	var second: Dictionary = empty.duplicate(true)
	second.source = other
	var one: PackedFloat64Array = _scores(_with(v, "demon"), [first, second])
	var that: PackedFloat64Array = _scores(_with(v, "vindictus"), [first, second])
	var both: Dictionary = _with(v, "vindictus")
	both.script_demons = ["demon", "vindictus"]
	var mixed: PackedFloat64Array = _scores(both, [first, second])
	check(range(towns.size()).all(func(i): return absf(mixed[i] - 0.5 * (one[i] + that[i])) <= 1e-6 * absf(mixed[i])) and range(towns.size()).any(func(i): return that[i] > 100.0 * one[i]),
		"with two Demons on the script, two nights are weighed as one Demon's or the other's")
	both.script_demons = ["daykiller", "vindictus"]
	both["declared_demon_type"] = "hexer"
	check(DarkNights.share(both) == 0.0, "a town that takes it for a Hexer allows for no such night")
	both["declared_demon_type"] = "walker"
	check(DarkNights.share(both) == 1.0, "and one that takes it for a walker, for the Vindictus alone")


func _martyr() -> void:
	var v: Dictionary = _with(view, "vindictus")
	v.timeline = History.from_events(v.timeline.events.filter(func(e): return str(e.get("kind", "")) != "execution")
		+ [{"kind": "martyr", "subjects": [hanged, seen], "at": {"day": 2, "phase": "evening"}, "by": hanged}])
	check(DarkNights.nights(v) == {2: [hanged]}, "a Martyr hanged in another's place counts as the day's hanging")


func _strict(empty: Dictionary, saw: Dictionary) -> void:
	Caches.clear_all()
	var ok := func(cards: Array, knowledge: Dictionary = {}, burdens: Array = ["marked"], minions: Array = ["poisoner"], timeline: Dictionary = {}) -> Array:
		return ["demon", "vindictus"].map(func(d):
			Caches.clear_all()
			var v: Dictionary = _with(view, d)
			v.script_minions = minions
			if not timeline.is_empty():
				v.timeline = timeline
			v.world_options["modifiers"] = burdens
			return bool(LiveActivity.routes(v, cards, {}, knowledge).okay))
	var out: Dictionary = _card("out", {"kind": "report", "source": other, "role": "nightwatch", "duty_only": true, "data": {"block": block}})
	# It speaks of one person: here, of the other one who says they watched there.
	var missed: Dictionary = empty.duplicate(true)
	missed.data.who = other
	check(ok.call([missed, out]) == [false, true], "\"I didn't see them out\" and their own word that they watched there too can both be true, if they were the Demon")
	check(ok.call([empty, saw]) == [false, false], "but not an empty watch and a glimpse there: one is false, dark or not")
	var own: Dictionary = saw.duplicate(true)
	own.source = watcher
	check(ok.call([empty, own]) == [false, false], "nor one watcher's own two words")
	var twice: Dictionary = missed.duplicate(true)
	twice.merge({"id": "twice", "fact_id": "twice"}, true)
	twice.data.who = seen
	var also: Dictionary = out.duplicate(true)
	also.merge({"id": "also", "fact_id": "also", "source": seen}, true)
	check(ok.call([twice, also]) == [false, true] and ok.call([missed, out, twice, also]) == [false, false], "of one of them at a time: two people can't both have been the Demon")
	check(ok.call([missed, out], {"good": [other]}) == [false, false], "nor someone known to be good")
	# Seen the night after another hanging, missed the night after this one: they may have been hidden on one and not the other (Codex on #1660).
	var two: Dictionary = History.from_events(view.timeline.events + [{"kind": "execution", "subjects": [watcher], "at": {"day": 1, "phase": "evening"}, "by": ""}])
	var before: Dictionary = saw.duplicate(true)
	before.merge({"id": "before", "fact_id": "before", "source": seen, "subject": other, "subjects": [other], "night": 1, "observed_at": {"day": 1, "phase": "night"}}, true)
	check(ok.call([before, missed, out], {}, ["marked"], ["poisoner"], two) == [false, true], "somebody seen after one hanging can still have been hidden after another")
	# A glimpse of them elsewhere that same night: with a Changeling about it may have been their stolen face (Codex on #1660).
	var glimpse: Dictionary = before.duplicate(true)
	glimpse.merge({"id": "glimpse", "fact_id": "glimpse", "night": 2, "observed_at": {"day": 2, "phase": "night"}}, true)
	check(ok.call([missed, out, glimpse], {}, ["marked"], ["poisoner", "changeling"]) == [false, true] and ok.call([missed, out, glimpse]) == [false, false],
		"and a glimpse of them that night rules it out, unless a Changeling could have worn their face")
	var sure: Dictionary = {"good": [hanged]}
	check(ok.call([missed, out], sure) == [false, true] and ok.call([missed, out], sure, []) == [false, false], "the hanged soul known good, only if they may have been Marked")


## The whole judge: per town, what the Vindictus changes is what the movement model says it should.
func _judged(empty: Dictionary, saw: Dictionary) -> void:
	var weigh := func(v: Dictionary, cards: Array) -> Array:
		Caches.clear_all()
		v = v.duplicate(true)
		v.cards = cards
		v["live_activity"] = true
		var q: Dictionary = Solver.empty_case()
		q.cards = cards.map(func(c): return c.id)
		q.conclusion = {"type": "demon", "target": seen, "at": v.get("alignment_epoch", "")}
		CaseEval.capture_worlds = true
		CaseEval.captured = []
		var p: float = float(CaseEval.evaluate(v, q, plan.prepared.listener).posterior)
		CaseEval.capture_worlds = false
		var w: PackedFloat64Array = CaseEval.captured[-1].worlds
		CaseEval.captured = []
		return [p, w, v]
	for card in [empty, saw]:
		var a: Array = weigh.call(_with(view, "demon"), [card])
		var b: Array = weigh.call(_with(view, "vindictus"), [card])
		# As the judge has the card: with the chance its teller's gift was broken.
		var held: Array = CaseEval._list_broken(b[2], [card], plan.prepared.listener)
		var sa: PackedFloat64Array = _scores(_with(view, "demon"), held)
		var sb: PackedFloat64Array = _scores(_with(view, "vindictus"), held)
		var off: int = range(towns.size()).filter(func(i): return a[1][i] > 0.0 and absf(b[1][i] / a[1][i] - sb[i] / sa[i]) > 1e-6 * maxf(1.0, sb[i] / sa[i])).size()
		check(off == 0, "%s: every town the judge weighs moves as its night does (%d apart)" % [card.id, off])
		print("  the chance that person is the Demon, after %s: %.3f with another Demon, %.3f with the Vindictus" % ["a watch that didn't see them" if card.id == "empty" else "a glimpse of them", a[0], b[0]])
		check(b[0] > a[0] if card.id == "empty" else b[0] < a[0], "so missing them clears them of it less" if card.id == "empty" else "and seeing them makes them less likely to be it")
