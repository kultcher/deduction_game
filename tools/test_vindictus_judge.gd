## The judge's half of the Vindictus (experimental; Michael, Dec 24): after a Minion's hanging nobody can be seen out that
## night, and it's never announced. So a night after a hanging is weighed both ways:
##   - in towns where the hanged soul was a Minion, "nobody was seen" says nothing, and a good soul can't have seen anyone;
##   - where they were good, or the Demon, that night reads as any other; a Marked soul brings it at the usual rate;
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


## `v` as the script with only this Demon has it.
func _with(v: Dictionary, demon: String, scion: bool = false) -> Dictionary:
	var out: Dictionary = v.duplicate(true)
	out["script_demons"] = [demon]
	out["script_minions"] = ["changeling", "poisoner"] + (["scion"] if scion else [])
	return out


func _scores(v: Dictionary, cards: Array) -> PackedFloat64Array:
	Caches.clear_all()
	return LiveActivity.scores(towns, LiveActivity.factors(v, cards, {})[0])


func _run() -> void:
	var script := func():
		var s = ScriptDef.default_script()
		s.demons = ["vindictus"]
		return s
	# Setup only: a good listener with a judged view at the third day's meeting, and four others alive.
	var f: Dictionary = Seeds.search(3, func(g):
		for l in g.w.living_good():
			if g._workshop_plans.get(l.id + ":good", {}).has("prepared") and g.w.living().size() >= 5:
				return {"l": l.id}
		return {}, 7, Seeds.SEEDS_FROM, 30, script)
	check(not f.is_empty(), "a Vindictus town at its third meeting")
	if f.is_empty():
		return
	plan = f.g._workshop_plans[f.l + ":good"]
	view = plan.prepared.view.duplicate(true)
	check(view.script_demons == ["vindictus"], "the listener knows the script")
	var living: Array = view.people.filter(func(p): return p.alive and p.id != f.l).map(func(p): return str(p.id))
	hanged = living[0]
	watcher = living[1]
	other = living[2]
	seen = living[3]
	h = Solver.person_index(view, hanged)
	var events: Array = view.timeline.events.filter(func(e): return str(e.get("kind", "")) != "execution")
	view.timeline = History.from_events(events + [{"kind": "execution", "subjects": [hanged], "at": {"day": 2, "phase": "evening"}, "by": ""}])
	# Where the most of the others live: an empty street says little where hardly anyone would have passed.
	var where: Array = ["square", "market", "docks", "hill"].filter(func(b): return b != str(view.people.filter(func(p): return p.id == seen)[0].home))
	var lives := func(b: String) -> int: return view.people.filter(func(p): return str(p.home) == b).size()
	where.sort_custom(func(a, b): return lives.call(a) > lives.call(b) if lives.call(a) != lives.call(b) else str(a) < str(b))
	block = where[0]
	towns = Solver.universe(view)
	var empty: Dictionary = _card("empty", {"kind": "report", "source": watcher, "role": "nightwatch", "data": {"block": block, "who": seen, "out": false}})
	var saw: Dictionary = _card("saw", {"kind": "sighting", "source": other, "subject": seen, "subjects": [seen], "block": block})
	var lookout: Dictionary = _card("lookout", {"kind": "coverage", "source": "player", "block": block, "excluded": [], "hearing_weight": 1.0})
	var count: Dictionary = _card("count", {"kind": "report", "source": watcher, "role": "lamplighter", "data": {"count": 1}})
	_kinds(empty, saw, lookout, count)
	_nobody(empty, "an empty watch")
	_nobody(lookout, "an empty lookout")
	_seen(saw)
	_watched()
	_passed_on(empty, func(b: float) -> Dictionary: return _card("list", {"kind": "report", "source": watcher, "role": "nightwatch", "data": {"block": block, "who": seen, "out": true}}.merged({"report_error": b} if b > 0.0 else {})), "report")
	_other(empty, count)
	_two_demons(empty, saw)
	_martyr()
	_strict(empty, saw)
	_judged(empty, saw)


func _kinds(empty: Dictionary, saw: Dictionary, lookout: Dictionary, count: Dictionary) -> void:
	var mine: Dictionary = _card("mine", {"kind": "sighting", "source": other, "subject": other, "subjects": [other], "admitted": true, "block": block})
	var vouch: Dictionary = _card("vouch", {"kind": "alibi", "source": other, "subject": seen})
	var home: Dictionary = _card("home", {"kind": "alibi", "source": seen, "subject": seen})
	check([empty, lookout].all(func(c): return DarkNights.says(c) == "nobody") and [saw, vouch].all(func(c): return DarkNights.says(c) == "seen")
		and [mine, home, count].all(func(c): return DarkNights.says(c) == ""), "a watch that saw nobody, a glimpse or a window's word, and what isn't about seeing")


func _group(ok: Callable) -> Array:
	return range(towns.size()).filter(func(i): return ok.call(towns[i]))


func _minion(w: Dictionary) -> bool: return int(w.evil) & (1 << h) != 0 and int(w.demon) != h
func _plain(w: Dictionary) -> bool: return (int(w.evil) & (1 << h) == 0 and int(w.get("marked", -1)) != h) or int(w.demon) == h
func _is_marked(w: Dictionary) -> bool: return int(w.evil) & (1 << h) == 0 and int(w.get("marked", -1)) == h


func _nobody(card: Dictionary, what: String) -> void:
	var usual: PackedFloat64Array = _scores(_with(view, "demon"), [card])
	var dark: PackedFloat64Array = _scores(_with(view, "vindictus"), [card])
	# What the same cards score with the watch saying nothing, on an ordinary night's scale.
	var said_nothing: Dictionary = LiveActivity.factors(_with(view, "demon"), DarkNights.unseen([card], 2), {})[0]
	var ordinary: Dictionary = LiveActivity.factors(_with(view, "demon"), [card], {})[0]
	var scale: float = 1.0
	for i in range(view.people.size()):
		scale *= float(said_nothing.profiles[i].good) / float(ordinary.profiles[i].good)
	var blind: PackedFloat64Array = LiveActivity.scores(towns, said_nothing)
	var plain: Array = _group(_plain)
	check(not plain.is_empty() and plain.all(func(i): return absf(dark[i] - usual[i]) <= 1e-9 * absf(usual[i])), "%s: an ordinary night where the hanged soul was good, or the Demon" % what)
	var minion: Array = _group(_minion)
	check(not minion.is_empty() and minion.all(func(i): return absf(dark[i] - blind[i] * scale) <= 1e-6 * absf(dark[i])), "%s: it says nothing where they were a Minion" % what)
	# (Not where the listener itself is evil or a walker: it knows it was home.)
	var me: int = 1 << Solver.person_index(view, str(plan.prepared.listener.id))
	minion = minion.filter(func(i): return int(towns[i].evil) & me == 0 and str(towns[i].get("modifier", "")) != "unrequited")
	check(not minion.is_empty() and minion.all(func(i): return dark[i] > usual[i]), "so such a town fits it better than it would with another Demon")
	var marked: Array = _group(_is_marked)
	var p: float = Tuning.Setup.MARKED_CHECK_CHANCE
	check(not marked.is_empty() and marked.all(func(i): return absf(dark[i] - ((1.0 - p) * usual[i] + p * blind[i] * scale)) <= 1e-6 * absf(dark[i])), "%s: a Marked soul brings the dark at the usual rate" % what)
	var heir: PackedFloat64Array = _scores(_with(view, "vindictus", true), [card])
	var heir_usual: PackedFloat64Array = _scores(_with(view, "demon", true), [card])
	var alive: int = view.people.filter(func(q): return int(view.timeline.death_ticks.get(q.id, 2147483647)) >= 10).size()
	var could: Array = minion.filter(func(i): return int(view.timeline.death_ticks.get(view.people[int(towns[i].demon)].id, 2147483647)) > 10)
	check(alive >= 5 and not could.is_empty() and could.all(func(i): return heir[i] > heir_usual[i] and heir[i] < dark[i]), "with a Scion on the script the hanged soul may have been the Demon: in between")


## Someone was seen that night. Where it was dark, a good teller says so only by mistake (`wrong`), and an evil one as often as
## on any night (review of #1411). What they said tells nothing more: each is one figure for every town with that teller
## good, or evil, against the words left out.
func _said(card: Dictionary, wrong: float, what: String) -> void:
	var usual: PackedFloat64Array = _scores(_with(view, "demon"), [card])
	var dark: PackedFloat64Array = _scores(_with(view, "vindictus"), [card])
	Caches.clear_all()
	var blind: PackedFloat64Array = LiveActivity.scores(towns, LiveActivity.factors(_with(view, "demon"), DarkNights.dark([card], 2), {})[0])
	var t: int = 1 << Solver.person_index(view, str(card.source))
	var good: Array = _group(func(w): return _minion(w) and int(w.evil) & t == 0)
	var evil: Array = _group(func(w): return _minion(w) and int(w.evil) & t != 0)
	var near := func(a: float, b: float) -> bool: return absf(a - b) <= 1e-6 * maxf(absf(a), absf(b))
	var rate: float = dark[good[0]] / blind[good[0]]
	var lie: float = dark[evil[0]] / blind[evil[0]]
	check(good.all(func(i): return near.call(dark[i], rate * blind[i])) and evil.all(func(i): return near.call(dark[i], lie * blind[i])), "%s: in the dark it tells nothing of who was out" % what)
	# Over the towns where the teller lies, against an ordinary night. (Town by town an evil teller is sometimes truthful there.)
	var sum := func(w: PackedFloat64Array, of: Array) -> float: return of.reduce(func(a, i): return a + w[i], 0.0)
	var ratio: float = sum.call(dark, evil) / sum.call(usual, evil)
	print("  %s: a good teller %.4f, an evil one %.4f, which is %.2f of an ordinary night" % [what, rate, lie, ratio])
	check(ratio > 0.7 and ratio < 1.4, "an evil one says so as often as on any night")
	check(rate <= wrong * 1.001 and rate < lie, "a good one no more often than it's wrong")
	check(_group(_plain).all(func(i): return absf(dark[i] - usual[i]) <= 1e-9 * absf(usual[i])), "and nothing changes where the hanged soul was good")


func _seen(saw: Dictionary) -> void:
	_said(saw, Tuning.Workshop.OWN_ERR, "a glimpse")
	var hearsay: Dictionary = saw.duplicate(true)
	hearsay["hearing_weight"] = 0.6
	_said(hearsay, 0.4, "a glimpse heard at 60%")
	# One they said was home, and a word that someone stayed in.
	_said(_card("vouch", {"kind": "alibi", "source": other, "subject": seen}), Tuning.Workshop.OWN_ERR, "a window's word")


func _other(empty: Dictionary, count: Dictionary) -> void:
	Caches.clear_all()
	var v: Dictionary = _with(view, "vindictus")
	check(LiveActivity.factors(v, [empty], {})[0].has("dark_mix") and not LiveActivity.factors(_with(view, "demon"), [empty], {})[0].has("dark_mix"), "only with the Vindictus on the script")
	check(not LiveActivity.factors(v, [count], {})[0].has("dark_mix"), "a Lamplighter counts in the dark as ever")
	var before: Dictionary = empty.duplicate(true)
	before.night = 1
	before.observed_at.day = 1
	check(not LiveActivity.factors(v, [before], {})[0].has("dark_mix"), "nor is a night with no hanging before it")


func _wake(out: bool, b: float = 0.0) -> Dictionary:
	return _card("wake", {"kind": "report", "source": watcher, "role": "nightwatch", "data": {"block": block, "who": seen, "out": out}}.merged({"report_error": b} if b > 0.0 else {}))


## A Night Watch speaks of one person: "didn't see them" is what a dark night always brings, and "saw them" can't be sound then.
func _watched() -> void:
	check(DarkNights.says(_wake(true)) == "seen" and DarkNights.says(_wake(false)) == "nobody", "a Night Watch's word is a glimpse, or a watch in vain")
	_nobody(_wake(false), "a Night Watch who didn't see them")
	for b in [0.05, 0.3]:
		_said(_wake(true, b), b, "a Night Watch who saw them, broken %d in 100" % roundi(b * 100))


## A list heard only second-hand is its passer's invention where they're evil (#1406), and in the dark an evil soul's word is
## as common as on any night, whoever the list's reader is.
func _passed_on(empty: Dictionary, seeing: Callable, what: String) -> void:
	var by: Dictionary = {other: {"day": 3, "phase": "evening"}}
	var first: Dictionary = seeing.call(0.05)
	var second: Dictionary = first.duplicate(true)
	second["passed_by"] = by
	var own: PackedFloat64Array = _scores(_with(view, "vindictus"), [first])
	var on: PackedFloat64Array = _scores(_with(view, "vindictus"), [second])
	Caches.clear_all()
	var blind: PackedFloat64Array = LiveActivity.scores(towns, LiveActivity.factors(_with(view, "demon"), DarkNights.dark([second], 2), {})[0])
	var w: int = 1 << Solver.person_index(view, watcher)
	var p: int = 1 << Solver.person_index(view, other)
	var near := func(a: float, b: float) -> bool: return absf(a - b) <= 1e-6 * maxf(absf(a), absf(b))
	var lied: Array = _group(func(t): return _minion(t) and int(t.evil) & w != 0 and int(t.evil) & p == 0)
	var theirs: Array = _group(func(t): return _minion(t) and int(t.evil) & w == 0 and int(t.evil) & p != 0)
	var sound: Array = _group(func(t): return _minion(t) and int(t.evil) & p == 0)
	var lie: float = own[lied[0]] / blind[lied[0]]
	check(not theirs.is_empty() and theirs.all(func(i): return near.call(on[i], lie * blind[i])), "an honest watcher's %s, passed on by an evil soul: as common in the dark as the watcher's own lie" % what)
	check(theirs.all(func(i): return on[i] > 5.0 * own[i]), "where heard from the watcher it would have been a rare mistake")
	check(sound.all(func(i): return near.call(on[i], own[i])), "passed on by an honest one, it's as first-hand")
	var none: Dictionary = empty.duplicate(true)
	none["passed_by"] = by
	var a: PackedFloat64Array = _scores(_with(view, "vindictus"), [empty])
	var b: PackedFloat64Array = _scores(_with(view, "vindictus"), [none])
	check(_group(_minion).all(func(i): return near.call(a[i], b[i])), "\"I saw nobody\", passed on (%s): it says nothing in the dark, whoever made it up" % what)


## Which Demon it is, is one fact for the whole game: a night someone was seen on after a Minion's hanging bears on every
## other night (review of #1411).
func _two_demons(empty: Dictionary, saw: Dictionary) -> void:
	var v: Dictionary = view.duplicate(true)
	v.timeline = History.from_events(v.timeline.events + [{"kind": "execution", "subjects": [watcher], "at": {"day": 1, "phase": "evening"}, "by": ""}])
	var first: Dictionary = saw.duplicate(true)
	first.merge({"id": "first", "fact_id": "first", "night": 1, "observed_at": {"day": 1, "phase": "night"}}, true)
	var second: Dictionary = empty.duplicate(true)
	second.source = other
	var one: PackedFloat64Array = _scores(_with(v, "demon"), [first, second])
	var that: PackedFloat64Array = _scores(_with(v, "vindictus"), [first, second])
	var both: Dictionary = _with(v, "vindictus")
	both.script_demons = ["demon", "vindictus"]
	var mixed: PackedFloat64Array = _scores(both, [first, second])
	check(range(towns.size()).all(func(i): return absf(mixed[i] - 0.5 * (one[i] + that[i])) <= 1e-6 * absf(mixed[i])) and range(towns.size()).any(func(i): return one[i] > 100.0 * that[i]),
		"with two Demons on the script, two nights are weighed as one Demon's or the other's")
	both.script_demons = ["daykiller", "vindictus"]
	both["declared_demon_type"] = "hexer"
	check(DarkNights.share(both) == 0.0, "a town that takes it for a Hexer allows for no dark night")
	both["declared_demon_type"] = "walker"
	check(DarkNights.share(both) == 1.0, "and one that takes it for a walker, for the Vindictus alone")


func _martyr() -> void:
	var v: Dictionary = _with(view, "vindictus")
	v.timeline = History.from_events(v.timeline.events.filter(func(e): return str(e.get("kind", "")) != "execution")
		+ [{"kind": "martyr", "subjects": [hanged, seen], "at": {"day": 2, "phase": "evening"}, "by": hanged}])
	check(DarkNights.nights(v) == {2: [hanged]}, "a Martyr hanged in another's place counts as the day's hanging")


func _strict(empty: Dictionary, saw: Dictionary) -> void:
	Caches.clear_all()
	# (Without a Changeling, whose stolen face could be the one seen.)
	var ok := func(cards: Array, knowledge: Dictionary = {}, burdens: Array = ["marked"]) -> Array:
		return ["demon", "vindictus"].map(func(d):
			Caches.clear_all()
			var v: Dictionary = _with(view, d)
			v.script_minions = ["poisoner"]
			v.world_options["modifiers"] = burdens
			return bool(LiveActivity.routes(v, cards, {}, knowledge).okay))
	var out: Dictionary = _card("out", {"kind": "report", "source": other, "role": "nightwatch", "duty_only": true, "data": {"block": block}})
	# It speaks of one person: here, of the other one who says they watched there.
	var missed: Dictionary = empty.duplicate(true)
	missed.data.who = other
	check(ok.call([missed, out]) == [false, true], "\"I didn't see them out\" and their own word that they watched there too can both be true of such a night")
	check(ok.call([empty, saw]) == [false, false], "but not an empty watch and a glimpse there: one is false, dark or not")
	var own: Dictionary = saw.duplicate(true)
	own.source = watcher
	check(ok.call([empty, own]) == [false, false], "nor one watcher's own two words")
	var sure: Dictionary = {"good": [hanged]}
	check(ok.call([missed, out], sure) == [false, true] and ok.call([missed, out], sure, []) == [false, false], "known good, the hanged soul brings the dark only if they may have been Marked")


## The whole judge: per town, what the Vindictus changes is what the movement model says it should.
func _judged(empty: Dictionary, saw: Dictionary) -> void:
	var weigh := func(v: Dictionary, cards: Array) -> Array:
		Caches.clear_all()
		v = v.duplicate(true)
		v.cards = cards
		v["live_activity"] = true
		var q: Dictionary = Solver.empty_case()
		q.cards = cards.map(func(c): return c.id)
		q.conclusion = {"type": "evil", "target": hanged, "at": v.get("alignment_epoch", "")}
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
		print("  the hanged soul evil, after %s: %.3f with another Demon, %.3f with the Vindictus" % ["an empty watch" if card.id == "empty" else "a glimpse", a[0], b[0]])
		check(b[0] > a[0] if card.id == "empty" else b[0] < a[0], "and an empty watch makes them likelier evil, a glimpse less" if card.id == "empty" else "a glimpse makes them less likely evil")
