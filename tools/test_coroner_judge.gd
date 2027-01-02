## The judge's half of the Coroner (docs/roles/coroner.md; Michael, Dec 25): what a list does to the towns a listener thinks possible.
##   - the dead person's side is weighed as a Gravedigger's is, a Marked soul reading evil included;
##   - a role on the list is in play, so somebody holds it;
##   - a role missing from a whole list tells against whoever says they read that person: lying, or a broken gift. Not from a partial one;
##   - it chooses once: a second person, or a second day, is a clash;
##   - the Poisoner on the list raises the doubt on the dead person's own readings, and a whole list without it lowers it;
##   - the search agrees with the judge's table, town by town.
## The view is a real listener's at a real meeting, after a real death. The readings are set on top, from the real holders.
##   godot --headless --path . --script res://tools/test_coroner_judge.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Solver = preload("res://workshop/solver.gd")
const Roles = preload("res://workshop/role_constraints.gd")
const Caches = preload("res://workshop/caches.gd")
const Connections = preload("res://workshop/connections.gd")
const Challenges = preload("res://workshop/reading_challenges.gd")
const Whys = preload("res://workshop/reason_attribution_whys.gd")
const CoronerList = preload("res://workshop/coroner_list.gd")
const CaseEval = preload("res://workshop/case_eval.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_run()
	_listed_or_missing()
	_friend_heard()
	print("Coroner, the judge's half: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## Where listeners end up: a Seer the list names looks better than one it leaves out (Michael, Dec 25). Every good listener in the towns of a fixed
## cohort, the first 30 seeds: 16 listeners, about 15 points apart on average. (Ten seeds gave 8 until people held their gifts back longer, which changed who
## was alive and had heard enough to ask on day 2; Beadle, Jan 1.) Over 60 seeds, before that (32 listeners, 16 towns) the one left out was suspected about 14 points more, on
## average, with the Demon having to be alive and without; it came out level for 4 listeners, and the other way for one (100001's Edda, by 3 points: see
## _weighed) with it, none without (Lantern, Dec 30).
func _listed_or_missing() -> void:
	var gaps: Array = []
	var turned: Array = []
	for sd in range(Seeds.SEEDS_FROM, Seeds.SEEDS_FROM + 30):
		var g = Seeds.play_to_meeting(sd, 2, 7, dealt_from())
		if g == null:
			continue
		var c = g.w.living_with_role("coroner")
		var s = g.w.living_with_role("seer")
		var dead: Array = g.w.npcs.filter(func(m): return not m.alive and int(m.death_day) == 1)
		if c == null or s == null or c.is_evil() or s.is_evil() or dead.is_empty():
			continue
		for l in g.w.living_good():
			if l == c or l == s or not g._workshop_plans.get(l.id + ":good", {}).has("prepared"):
				continue
			var prepared: Dictionary = g._workshop_plans[l.id + ":good"].prepared
			var chance := func(roles: Array) -> float:
				Caches.clear_all()
				var v: Dictionary = prepared.view.duplicate(true)
				var other: String = v.people.filter(func(p): return not p.id in [c.id, s.id, l.id, dead[0].id])[0].id
				v.cards = v.cards.filter(func(x): return not str(x.get("source", "")) in [c.id, s.id]) + [
					{"id": "see", "fact_id": "see", "kind": "report", "source": s.id, "role": "seer", "data": {"pair": [dead[0].id, other], "yes": false}, "night": 1,
						"observed_at": {"day": 1, "phase": "night"}, "reported_at": {"day": 2, "phase": "evening"}, "text": "see"},
					{"id": "list", "fact_id": "list", "kind": "report", "source": c.id, "role": "coroner", "data": {"target": dead[0].id, "chosen": 1, "align": "good", "roles": roles}, "night": -1,
						"observed_at": {"day": 2, "phase": "morning"}, "reported_at": {"day": 2, "phase": "evening"}, "text": "list"}]
				var held: Array = v.cards.filter(func(x): return not x.get("context_only", false)).map(func(x): return str(x.id))
				return float(Connections.refresh(v, Solver.empty_case(), prepared.listener, held).posterior[s.id])
			var listed: float = chance.call(["demon", "seer"])
			var missing: float = chance.call(["demon"])
			gaps.append(missing - listed)
			if missing < listed - 0.0005:
				turned.append("%d %s: %.3f listed, %.3f missing" % [sd, l.id, listed, missing])
	check(gaps.size() >= 8, "listeners to ask in a fixed 30 seeds (%d)" % gaps.size())
	if gaps.is_empty():
		return
	var mean: float = gaps.reduce(func(a, b): return a + b, 0.0) / gaps.size()
	check(mean > 0.05, "listeners suspect a Seer more when the list leaves them out, by %.0f points on average (expected about 15 here)" % (100.0 * mean))
	check(turned.size() <= 1, "and at most one of them the other way: %s" % str(turned))


## The friend's word by the way it really travels: they speak after the list, a listener who had heard nothing of the choice remembers it as
## the friend's word, and only the friend is counted as having known (Codex on #1517). Placed: the choice, whom it was told to, and the list.
func _friend_heard() -> void:
	var f: Dictionary = Seeds.search(2, func(g):
		var c = g.w.living_with_role("coroner")
		var dead: Array = g.w.npcs.filter(func(m): return not m.alive and int(m.death_day) == 1)
		if c == null or c.is_evil() or c.claim_public or c.silenced or dead.is_empty():
			return {}
		var good: Array = g.w.living_good().filter(func(m): return m != c and not m.silenced)
		return {"c": c, "t": dead[0], "friend": good[0], "l": good[1]} if good.size() >= 2 else {}, 7, Seeds.SEEDS_FROM, 60, dealt_from)
	check(not f.is_empty(), "a deal with a Coroner who hasn't claimed, two good people and somebody dead")
	if f.is_empty():
		return
	var w = f.g.w
	var c = f.c
	c.coroner_target = f.t.id
	c.coroner_day = 1
	c.coroner_resolved = true
	var chose: Dictionary = {"role": "coroner", "day": 1, "phase": 2, "shared": false, "true": true, "data": {"target": f.t.id, "chosen": 1, "assigned": true}, "text": "test choice"}
	c.dialogue_memory["coroner_confided"] = {"to": f.friend.id, "day": 1, "entry": chose}
	f.friend.hearsay.append({"kind": "reading", "entry": chose, "about": "", "from": c.id, "key": "coroner_choice:" + c.id})
	check(load("res://sim/gifts.gd").may_pass_on(w, chose), "the person dead, the friend may speak of it")
	c.info_log = [{"role": "coroner", "day": 2, "phase": 0, "data": {"target": f.t.id, "chosen": 1, "align": "evil" if f.t.is_evil() else "good", "roles": ["demon"]}, "text": "test list", "shared": false, "true": true}]
	var lines: Array = []
	load("res://sim/mind_meeting.gd")._go_public(w, c, lines, [], true)
	check(lines.any(func(x): return str(x.get("speaker", "") if x is Dictionary else "") == f.friend.id) and chose.shared, "the friend backs them up, and the town has heard it")
	load("res://sim/mind.gd").refresh_beliefs(w, f.l, " (test)")
	var cards: Array = f.g._workshop_plans[f.l.id + ":good"].prepared.view.cards
	var word: Array = cards.filter(func(x): return str(x.get("role", "")) == "coroner" and x.get("data") is Dictionary and x.data.get("assigned", false))
	check(word.size() == 1 and word[0].get("passed_by", {}).keys() == [f.friend.id], "a listener holds it as the friend's word: %s" % str(word.map(func(x): return x.get("passed_by", {}))))
	check(CoronerList.vouched(cards, f.l.id) == [[c.id, [f.friend.id]]], "and only the friend knew beforehand, not the listener: %s" % str(CoronerList.vouched(cards, f.l.id)))
	check(not load("res://sim/gifts.gd").may_pass_on(w, chose), "told to the town, it isn't passed on in private again, which would make it the Coroner's own word to whoever hears it (Lantern on #1517)")


static func dealt_from():
	var sc = ScriptDef.default_script()
	sc.town.erase("sexton")
	sc.town.append("coroner")
	sc.forced = ["coroner", "seer"]
	return sc


func _run() -> void:
	# Setup only: a good Coroner and a good Seer alive at the second day's meeting, somebody dead since the first, and a good listener.
	var f: Dictionary = Seeds.search(2, func(g):
		var c = g.w.living_with_role("coroner")
		var s = g.w.living_with_role("seer")
		var dead: Array = g.w.npcs.filter(func(m): return not m.alive and int(m.death_day) == 1)
		if c == null or s == null or c.is_evil() or s.is_evil() or dead.is_empty():
			return {}
		for l in g.w.living_good():
			if l != c and l != s and g._workshop_plans.get(l.id + ":good", {}).has("prepared"):
				return {"c": c.id, "s": s.id, "l": l.id, "t": dead[0].id}
		return {}, 7, Seeds.SEEDS_FROM, 60, dealt_from)
	check(not f.is_empty(), "a deal with a Coroner, a Seer, a listener and somebody dead")
	if f.is_empty():
		return
	var plan: Dictionary = f.g._workshop_plans[f.l + ":good"]
	var view: Dictionary = plan.prepared.view.duplicate(true)
	view.cards = view.cards.filter(func(c): return not str(c.get("source", "")) in [f.c, f.s])
	var towns: Array = Solver.universe(view)
	var bit := func(p: String) -> int: return 1 << Solver.person_index(view, p)
	var other: String = view.people.filter(func(p): return not p.id in [f.c, f.s, f.l, f.t])[0].id
	var list := func(data: Dictionary, id: String = "list") -> Dictionary:
		return {"id": id, "fact_id": id, "kind": "report", "source": f.c, "role": "coroner", "data": {"target": f.t, "chosen": 1}.merged(data, true), "night": -1,
			"observed_at": {"day": 2, "phase": "morning"}, "reported_at": {"day": 2, "phase": "evening"}, "text": id}
	var seer: Dictionary = {"id": "see", "fact_id": "see", "kind": "report", "source": f.s, "role": "seer", "data": {"pair": [f.t, other], "yes": false}, "night": 1,
		"observed_at": {"day": 1, "phase": "night"}, "reported_at": {"day": 2, "phase": "evening"}, "text": "see"}
	var fits := func(cards: Array) -> PackedFloat64Array:
		Caches.clear_all()
		return Roles.fits_weights(view, towns, cards, {}, {}, true)
	var left := func(cards: Array, who: Callable) -> int:
		var w: PackedFloat64Array = fits.call(cards)
		return range(towns.size()).filter(func(i): return w[i] > 0.0 and who.call(towns[i])).size()
	var ct: int = bit.call(f.c)
	var st: int = bit.call(f.s)
	var tt: int = bit.call(f.t)
	var deluded := func(t, who: int) -> bool: return str(t.modifier) == "delusional" and int(t.holders) & who != 0
	var sound := func(t) -> bool: return int(t.evil) & (ct | st) == 0 and not deluded.call(t, ct | st)
	var marked := func(t) -> bool: return int(t.marked) >= 0 and (1 << int(t.marked)) == tt
	# Their side.
	check(left.call([list.call({"align": "good"})], func(t): return sound.call(t) and int(t.evil) & tt != 0) == 0, "\"good\" from a good, sound Coroner rules out every town where they were evil")
	check(left.call([list.call({"align": "evil"})], func(t): return sound.call(t) and int(t.evil) & tt == 0 and not marked.call(t)) == 0, "\"evil\" rules out every town where they were good and not Marked")
	check(left.call([list.call({"align": "evil"})], func(t): return sound.call(t) and marked.call(t) and int(t.evil) & tt == 0) > 0, "a Marked soul may have read evil")
	check(left.call([list.call({"align": "good"})], func(t): return int(t.evil) & ct != 0 and int(t.evil) & tt != 0) > 0, "an evil Coroner may be lying")
	check(left.call([list.call({"align": "good"})], func(t): return deluded.call(t, ct) and int(t.evil) & (ct | tt) == tt) > 0, "a Delusional one says nothing")
	# Missing from the list.
	var with_seer: Dictionary = list.call({"align": "good", "roles": ["demon", "seer"]})
	var without: Dictionary = list.call({"align": "good", "roles": ["demon"]})
	var empty: Dictionary = list.call({"align": "good", "roles": []})
	check(left.call([with_seer, seer], sound) > 0, "a Seer on the list fits a good Seer who read them")
	check(left.call([without, seer], sound) == 0 and left.call([empty, seer], sound) == 0, "a whole list without the Seer, an empty one too, doesn't fit a good, sound Seer who read them")
	check(left.call([list.call({"align": "good", "roles": ["demon"], "partial": true}), seer], sound) > 0, "a partial list proves nothing by what's missing")
	check(left.call([without, seer], func(t): return int(t.evil) & (ct | st) == st) > 0 and left.call([without, seer], func(t): return int(t.evil) & (ct | st) == ct) > 0, "either may be lying")
	check(left.call([without, seer], func(t): return int(t.evil) & (ct | st) == 0 and deluded.call(t, st)) > 0, "or the Seer Delusional")
	var elsewhere: Dictionary = seer.duplicate(true)
	elsewhere.data = {"pair": [f.l, other], "yes": false}
	check(left.call([without, elsewhere], sound) > 0, "a reading of somebody else isn't missing")
	var after: Dictionary = seer.duplicate(true)
	after.merge({"night": 2, "observed_at": {"day": 2, "phase": "night"}}, true)
	check(CoronerList.chose(view, after) == [other], "nor is one from after they died")
	# On the list: in play.
	var town_of: Array = view.people.map(func(p): return str(p.id)).filter(func(p): return p != f.c and p != f.s)
	var all_claim: Array = []
	var gifts: Array = ["clerk", "archivist", "gravedigger", "chronicler", "registrar", "martyr"]
	for i in range(town_of.size()):
		all_claim.append({"id": "cl%d" % i, "fact_id": "cl%d" % i, "kind": "claim", "source": town_of[i], "subject": town_of[i], "role": gifts[i], "data": {}, "night": -1,
			"observed_at": {"day": 1, "phase": "evening"}, "reported_at": {"day": 1, "phase": "evening"}, "text": ""})
	check(gifts.size() >= town_of.size(), "a gift for each of the rest to claim")
	var warden: Dictionary = list.call({"roles": ["warden"]})
	var honest := func(t) -> bool: return sound.call(t) and int(t.evil) & (ct | st) == 0
	var seer_claim: Dictionary = {"id": "sc", "fact_id": "sc", "kind": "claim", "source": f.s, "subject": f.s, "role": "seer", "data": {}, "night": -1, "observed_at": {"day": 1, "phase": "evening"}, "reported_at": {"day": 1, "phase": "evening"}, "text": ""}
	check(left.call(all_claim + [seer_claim, warden], honest) == 0 and left.call(all_claim + [seer_claim], honest) > 0, "with every good soul claiming another gift, nobody is left to be the Warden on the list")
	var two: int = left.call([list.call({"roles": ["poisoner", "changeling"]})], sound)
	check((two > 0) == (int(view.evil_count) >= 3), "two Minions on it need two Minions in town (%d evil: %d towns)" % [int(view.evil_count), two])
	# A listed gift backs whoever claims it (Michael, Dec 25): evil seldom claims one that's really in play.
	var weight := func(cards: Array, who: Callable) -> float:
		var w: PackedFloat64Array = fits.call(cards)
		var of: Array = range(towns.size()).filter(func(i): return w[i] > 0.0 and who.call(towns[i]) and str(towns[i].modifier) == "ill_omened")
		return of.map(func(i): return w[i]).reduce(func(a, b): return a + b, 0.0) / maxf(of.size(), 1.0)
	var liar := func(t) -> bool: return int(t.evil) & (ct | st) == st
	var truthful := func(t) -> bool: return int(t.evil) & (ct | st) == 0
	var backed: float = weight.call([seer_claim, list.call({"roles": ["seer"]})], liar) / weight.call([seer_claim, list.call({"roles": ["seer"]})], truthful)
	var alone: float = weight.call([seer_claim, list.call({"roles": ["warden"]})], liar) / weight.call([seer_claim, list.call({"roles": ["warden"]})], truthful)
	check(is_equal_approx(backed, alone * float(Roles.listed_bluff_odds)), "a Seer on the list is a third as likely to be lying about it as one who isn't (%.2f, %.2f)" % [backed, alone])
	var rival: Dictionary = seer_claim.duplicate(true)
	rival.merge({"id": "sc2", "fact_id": "sc2", "source": other, "subject": other}, true)
	var ot: int = bit.call(other)
	var one_lies: float = weight.call([seer_claim, rival, list.call({"roles": ["seer"]})], func(t): return int(t.evil) & (ct | st | ot) == ot)
	var other_lies: float = weight.call([seer_claim, rival, list.call({"roles": ["seer"]})], func(t): return int(t.evil) & (ct | st | ot) == st)
	check(is_equal_approx(one_lies, other_lies), "where two claim it, it says one of them holds it, not which")
	# It chooses once.
	var early := func(who: String, day: int) -> Dictionary:
		var c: Dictionary = list.call({}, "early")
		c.data = {"target": who, "chosen": day, "assigned": true}
		c.observed_at = {"day": 1, "phase": "evening"}
		return c
	check(left.call([early.call(f.t, 1), with_seer], sound) > 0, "its early word fits its reading")
	check(left.call([early.call(other, 1), with_seer], sound) == 0, "an early word about somebody else doesn't")
	check(left.call([early.call(f.t, 2), with_seer], sound) == 0, "nor one with another day")
	# The search agrees with the table.
	for data in [{"align": "good"}, {"align": "evil", "roles": ["poisoner"]}, {"roles": []}]:
		Caches.clear_all()
		var c: Dictionary = list.call(data)
		var table: PackedByteArray = Solver.report_table(view, c)
		var apart: int = range(towns.size()).filter(func(i): return (table[i] == 1) != Solver._report_holds(view, towns[i], c, {})).size()
		check(table.count(1) > 0 and apart == 0, "the search and the judge agree on %s (%d of %d towns fit, %d apart)" % [data, table.count(1), towns.size(), apart])
	# What a listener says of it (wording: Michael, Dec 25).
	var says := func(l: Dictionary, who: String) -> String:
		var v: Dictionary = view.duplicate(true)
		v.cards = v.cards + [seer, l]
		return str(Whys._report_why_pair(v, l, who, f.l)[1])
	check(says.call(without, f.s).ends_with("doesn't have their gift on it"), "of the Seer it leaves out: \"%s\"" % says.call(without, f.s))
	check(says.call(with_seer, f.s).ends_with("put them in a different light") and says.call(without, other).ends_with("put them in a different light"), "of a Seer who's on it, or anyone else: \"%s\"" % says.call(with_seer, f.s))
	check(says.call(without, f.t).ends_with("called them good"), "of the dead person: \"%s\"" % says.call(without, f.t))
	_poison(view, plan.prepared.listener, f, list)
	_weighed(view, plan, f, list, seer, other)


## How likely the dead person was poisoned on their last night, for a listener who trusts the Coroner, and one who doesn't.
func _poison(view: Dictionary, listener: Dictionary, f: Dictionary, list: Callable) -> void:
	var chance := func(card, trust: float) -> float:
		var v: Dictionary = view.duplicate(true)
		if card != null:
			v.cards = v.cards + [card]
		var l: Dictionary = listener.duplicate(true)
		l["npc_trust"] = {f.c: trust}
		return Challenges.poison_chance(v, l, 1, f.t)
	var plain: float = chance.call(null, 0.9)
	var on: float = chance.call(list.call({"roles": ["demon", "poisoner"]}), 0.9)
	var off: float = chance.call(list.call({"roles": ["demon"]}), 0.9)
	print("  poisoned on the first night of play: %.2f with no list, %.2f with the Poisoner on it, %.2f with it missing" % [plain, on, off])
	check(plain > 0.0 and on > plain and off < plain, "the Poisoner on a list raises the doubt on the dead person's readings, and missing from it lowers it")
	# A Coroner walks at night, so if they were seen out, any list of theirs says it wasn't to poison anyone, as with the Medium below.
	# So what a list says of the Poisoner is measured against one that says nothing of it, not against no list.
	var silent: float = chance.call(list.call({"roles": ["demon"], "partial": true}), 0.0)
	check(on > silent and off < silent, "and against a list that says nothing of the Poisoner")
	check(absf(chance.call(list.call({"roles": ["demon"]}), 0.0) - silent) < 1e-9, "not from a Coroner the listener doesn't trust")
	check(absf(chance.call(list.call({"roles": ["demon"], "partial": true}), 0.9) - silent) < 1e-9, "nor from a partial list with no Poisoner on it")
	# A list that came through somebody counts only as far as they're trusted too (Codex on #1517).
	var through := func(by: Dictionary, trusts: Dictionary) -> float:
		var v: Dictionary = view.duplicate(true)
		v.cards = v.cards + [list.call({"roles": ["demon"]}).merged(by, true)]
		var l: Dictionary = listener.duplicate(true)
		l["npc_trust"] = {f.c: 0.9}.merged(trusts, true)
		return Challenges.poison_chance(v, l, 1, f.t)
	# Whoever passes on the dead's words is a Medium, who walks at night: if they were seen out, that alone says it wasn't to poison anyone.
	# So the comparison has them pass on a list that says nothing of the Poisoner (Bailiff, Dec 27).
	var medium: Dictionary = {"relay_source": f.s}
	var says_nothing: float = through.call(medium.merged({"data": {"target": f.t, "chosen": 1, "roles": ["demon"], "partial": true}}), {f.s: 0.0})
	check(absf(through.call(medium, {f.s: 0.0}) - says_nothing) < 1e-9, "a Medium the listener doesn't trust can't clear the dead person of poison with a trusted Coroner's name")
	var half: float = through.call(medium, {f.s: 0.5})
	check(half > through.call(medium, {f.s: 1.0}) and half < says_nothing, "one half trusted, partly")
	check(absf(through.call({"passed_by": {f.s: {"day": 2, "phase": "evening"}}}, {f.s: 0.0}) - silent) < 1e-9, "nor can someone distrusted who passed it on")
	check(absf(through.call({"passed_by": {f.s: {"day": 2, "phase": "evening"}, f.l: {"day": 2, "phase": "evening"}}}, {f.s: 0.0, f.l: 1.0}) - off) < 1e-9, "unless someone trusted passed it on as well")


## The whole judgement a listener makes: the list is read beside the Seer's reading, and the Seer is suspected more where it's missing.
func _weighed(view: Dictionary, plan: Dictionary, f: Dictionary, list: Callable, seer: Dictionary, _other: String) -> void:
	var susp := func(cards: Array, alone: bool = false) -> Dictionary:
		Caches.clear_all()
		var v: Dictionary = view.duplicate(true)
		if alone:
			v.cards = v.cards.filter(func(c): return c.get("context_only", false))
		v.cards = v.cards + cards
		var held: Array = v.cards.filter(func(c): return not c.get("context_only", false)).map(func(c): return str(c.id))
		return Connections.refresh(v, Solver.empty_case(), plan.prepared.listener, held)
	var on: Dictionary = susp.call([seer, list.call({"align": "good", "roles": ["demon", "seer"]})])
	var off: Dictionary = susp.call([seer, list.call({"align": "good", "roles": ["demon"]})])
	var bare: Dictionary = susp.call([seer])
	print("  the Seer evil: %s with no list, %s listed, %s missing; the Coroner: %s listed, %s missing" % [bare.posterior[f.s], on.posterior[f.s], off.posterior[f.s], on.posterior[f.c], off.posterior[f.c]])
	# What the list itself says of the Seer, and then everything weighed at once. Where listeners end up is _listed_or_missing's, over several towns: they
	# weigh in pieces, and this one weighs the list naming the Seer together with their own clues, but not quite the one leaving them out (Lantern, Dec 30).
	var says := func(r: Dictionary) -> float: return float(r["items"].filter(func(it): return "list" in it.cards)[0].lean[f.s])
	check(says.call(off) > says.call(on), "to a listener the list says worse of a Seer it leaves out than of one on it (%+.2f, %+.2f)" % [says.call(off), says.call(on)])
	var at_once := func(cards: Array) -> float:
		Caches.clear_all()
		var v: Dictionary = view.duplicate(true)
		v.cards = v.cards + cards
		var q: Dictionary = Solver.empty_case()
		q.cards = v.cards.filter(func(c): return not c.get("context_only", false)).map(func(c): return str(c.id))
		q.conclusion = {"type": "evil", "target": f.s, "at": v.get("alignment_epoch", "")}
		return float(CaseEval.evaluate(v, q, plan.prepared.listener).people[f.s].posterior)
	var named: float = at_once.call([seer, list.call({"align": "good", "roles": ["demon", "seer"]})])
	var left_out: float = at_once.call([seer, list.call({"align": "good", "roles": ["demon"]})])
	check(left_out > named, "and everything weighed at once, a Seer looks worse for being left out (%.3f, %.3f)" % [left_out, named])
	# Against no list at all, not against the Seer being on it: suspicions add up to the evil count, so what a listed Seer is
	# spared falls on everyone else, a Coroner this listener already doubts among them.
	check(float(off.posterior[f.c]) > float(bare.posterior[f.c]), "and the Coroner, whose word clashes with theirs (%.3f, from %.3f)" % [off.posterior[f.c], bare.posterior[f.c]])
	# For a listener with nothing else to weigh. In a whole town's talk the list moves suspicion among everyone, and a Seer can end up with a little more of it:
	# in 2 towns of 14, where with nothing else it cleared them by about a tenth in all 14 (#1633, which gave this town's listener Agnes's Marked claim to remember).
	var on_alone: Dictionary = susp.call([seer, list.call({"align": "good", "roles": ["demon", "seer"]})], true)
	var bare_alone: Dictionary = susp.call([seer], true)
	check(float(on_alone.posterior[f.s]) < float(bare_alone.posterior[f.s]), "and suspects a Seer less for being on it (%.3f, from %.3f)" % [on_alone.posterior[f.s], bare_alone.posterior[f.s]])
	# The friend the Coroner told whom they'd chosen backs them up when the list is told (sim/roles/coroner.gd, _friend_speaks; Michael, Dec 26).
	var good: Dictionary = list.call({"align": "good", "roles": ["demon", "seer"]})
	var word := func(target: String, by: String, told_on: int = 2) -> Dictionary:
		var c: Dictionary = list.call({}, "early")
		c.data = {"target": target, "chosen": 1, "assigned": true}
		c.observed_at = {"day": 1, "phase": "morning"}
		c.reported_at = {"day": told_on, "phase": "morning" if by == "" else "evening"}
		if by != "":
			c["passed_by"] = {by: {"day": told_on, "phase": "evening"}}
		return c
	var friend: String = view.people.map(func(p): return str(p.id)).filter(func(p): return not p in [f.c, f.s, f.l, f.t])[0]
	var alone: float = susp.call([seer, good]).posterior[f.c]
	var backed: float = susp.call([seer, good, word.call(f.t, friend)]).posterior[f.c]
	var heard: float = susp.call([seer, good, word.call(f.t, "", 1)]).posterior[f.c]
	var nobody: float = susp.call([seer, word.call(f.t, friend)]).posterior[f.c]
	var none: float = susp.call([seer]).posterior[f.c]
	print("  the Coroner evil: %.3f on their list alone, %.3f with a friend's word, %.3f told so themselves beforehand" % [alone, backed, heard])
	check(backed < alone and heard < alone, "a friend's word that they'd chosen that person makes the Coroner more believable, and so does having been told")
	check(heard <= backed + 1e-6, "one's own memory at least as much as somebody else's word")
	check(absf(nobody - none) < 0.02, "it says nothing with no list to back up (%.3f, %.3f)" % [nobody, none])
	check(CoronerList.vouched([good, word.call(_other, friend)], f.l).is_empty() and CoronerList.vouched([good, word.call(f.t, "", 3)], f.l).is_empty(), "nor about somebody else, nor heard from the Coroner only once the list was out")
	# Town by town: only a good friend's word counts.
	Caches.clear_all()
	var v2: Dictionary = view.duplicate(true)
	v2.cards = [good, word.call(f.t, friend)]
	var ids: Array = Solver.person_ids(v2)
	var ws := func(odds: float) -> PackedFloat64Array:
		CaseEval.vouched_odds = odds
		CaseEval.capture_worlds = true
		CaseEval.captured = []
		Caches.clear_all()
		var q: Dictionary = Solver.empty_case()
		q.cards = v2.cards.map(func(c): return c.id)
		q.conclusion = {"type": "evil", "target": f.c, "at": v2.get("alignment_epoch", "")}
		CaseEval.evaluate(v2, q)
		CaseEval.capture_worlds = false
		CaseEval.vouched_odds = CaseEval.Tuning.Workshop.VOUCHED_LIST_ODDS
		return CaseEval.captured[-1].worlds
	var plain: PackedFloat64Array = ws.call(1.0)
	var with_word: PackedFloat64Array = ws.call(0.5)
	var towns: Array = Solver.universe(v2)
	var cb: int = 1 << ids.find(f.c)
	var fb: int = 1 << ids.find(friend)
	check(range(towns.size()).all(func(i): return absf(with_word[i] - plain[i] * (0.5 if int(towns[i].evil) & cb != 0 and int(towns[i].evil) & fb == 0 else 1.0)) <= 1e-9 * maxf(1.0, plain[i])), "only in a town where the Coroner is evil and the friend good, so an evil friend's word is worth nothing")
