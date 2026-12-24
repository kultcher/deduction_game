## The Confessor rework (docs/design/confessor_rework.md; Michael, Nov 22 and 28): the judge
## side. A forgotten confession names where it was heard, the summoned's workplace or one of
## their two haunts, so someone evil (or the Marked soul) who could have met the Confessor
## there gave it: who works there, who the listener knows haunts it, and anyone whose haunts
## the listener doesn't fully know. Never the Confessor, and only the living that night.
##   godot --headless --path . --script res://tools/test_confessor_rework.gd
extends SceneTree

const Solver = preload("res://workshop/solver.gd")
const Activity = preload("res://workshop/live_activity.gd")

var checks = 0
var fails = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS " if ok else "FAIL ") + label)


func _init() -> void:
	# a: the Confessor. b works at the smithy; c's two haunts are known (tavern, well); d's
	# are known (smithy, chapel); e's aren't known at all; f was dead by the second night.
	var people: Array = [
		{"id": "a", "name": "a", "home": "square", "work": "mill"},
		{"id": "b", "name": "b", "home": "square", "work": "smithy"},
		{"id": "c", "name": "c", "home": "docks", "work": "wharf"},
		{"id": "d", "name": "d", "home": "docks", "work": "wharf"},
		{"id": "e", "name": "e", "home": "market", "work": "stalls"},
		{"id": "f", "name": "f", "home": "market", "work": "smithy"},
	]
	var view: Dictionary = {"people": people, "regular_haunts": {"c": ["tavern", "well"], "d": ["smithy", "chapel"]},
		"timeline": {"events": [], "deaths": {"f": 2}, "death_ticks": {}, "executions": {}}}
	var card: Dictionary = {"id": "cf", "kind": "report", "role": "confessor", "source": "a", "night": 2,
		"observed_at": {"day": 2, "phase": "night"}, "data": {"forgot": true, "loc": "smithy"}}
	var m: int = Solver.confessor_meet_mask(view, card)
	var who: Array = []
	for i in range(people.size()):
		if (m & (1 << i)) != 0:
			who.append(people[i].id)
	check(who == ["a", "b", "d", "e"], "who could meet at the smithy: its worker, a known regular, one whose haunts aren't known, not the dead (%s)" % str(who))
	var holds = func(evil: int, marked: int, ans: Array = []) -> bool:
		return Solver._report_content(view, {"evil": evil, "marked": marked, "demon": -1}, card, {"positive": ans})
	check(holds.call(1 << 1, -1), "an evil smithy worker gave it")
	check(not holds.call(1 << 2, -1), "not when the only evil soul is known never to be at the smithy")
	check(holds.call(1 << 4, -1), "one whose haunts the listener doesn't know may have")
	check(not holds.call(1 << 0, -1), "never the Confessor itself")
	check(not holds.call(1 << 5, -1), "not someone dead by that night")
	check(holds.call(1 << 2, 3), "a Marked regular registering evil may have")
	check(holds.call((1 << 1) | (1 << 2), -1, ["b"]) and not holds.call((1 << 1) | (1 << 2), -1, ["c"]),
		"a named giver must be one who could meet there")
	# A soul the Revenant's curse turned counts once turned (Codex on #614): e, unknown haunts,
	# converted, is the only evil soul who could have met at the smithy on the second night.
	var cv: Dictionary = view.duplicate(true)
	cv["chronology"] = {"curse": {"from": 0, "until": 100}, "epochs": {}}
	var conv_world: Dictionary = {"evil": 1 << 2, "marked": -1, "demon": -1, "converted": 4}
	check(Solver._report_content(cv, conv_world, card, {"positive": []}), "a turned soul who could have met there gave it, while the curse holds")
	cv.chronology.curse = {"from": 50, "until": 100}
	check(not Solver._report_content(cv, conv_world, card, {"positive": []}), "but not before the curse took them")
	var no_loc: Dictionary = card.duplicate(true)
	no_loc.data.erase("loc")
	check(Solver.confessor_meet_mask(view, no_loc) == -1 and Solver._report_content(view, {"evil": 1 << 2, "marked": -1, "demon": -1}, no_loc, {"positive": []}),
		"without a place the reading narrows nothing, as before")
	# The shared report table follows each listener's haunt knowledge (Codex on #614): c known
	# never at the smithy for one listener, unknown for another.
	var tv: Dictionary = {"people": people, "evil_count": 2, "day": 3, "alignment_epoch": "Original alignment",
		"live_activity": true, "world_options": {"roles": true, "identities": true, "modifiers": ["marked"]}, "regular_haunts": {"c": ["tavern", "well"], "d": ["smithy", "chapel"]},
		"timeline": view.timeline.duplicate(true), "cards": []}
	var tv2: Dictionary = tv.duplicate(true)
	tv2.regular_haunts = {}
	var t1: PackedByteArray = Solver.report_table(tv, card)
	var t2: PackedByteArray = Solver.report_table(tv2, card)
	var u: Array = Solver.universe(tv)
	var agree: bool = t1.size() == u.size() and t2.size() == u.size()
	var differs: bool = false
	for i in range(u.size()):
		var want1: bool = Solver.source_valid(tv, u[i], card) and Solver._report_content(tv, u[i], card, {"positive": []})
		var want2: bool = Solver.source_valid(tv2, u[i], card) and Solver._report_content(tv2, u[i], card, {"positive": []})
		agree = agree and (t1[i] != 0) == want1 and (t2[i] != 0) == want2
		differs = differs or t1[i] != t2[i]
	check(agree and differs, "the report table follows each listener's haunt knowledge, not the first listener's (%d worlds)" % u.size())
	_summons()
	_anyone_summoned()
	_forgot_weight()
	_forgot_in_judgement()
	_one_reading_one_night()
	print("Confessor rework: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## Part 2: the summons in the movement model. On a script that can deal a Confessor, a good
## person seen out on its workplace's block, who sincerely says it was home, is less likely to
## be lying than without one; nothing changes off such scripts.
func _mview(cards: Array, share: float) -> Dictionary:
	var people: Array = []
	var homes: Dictionary = {"a": "hill", "b": "docks", "c": "market", "d": "square", "e": "market", "f": "square", "g": "docks"}
	var works: Dictionary = {"a": "smithy", "b": "wharf", "c": "stalls", "d": "tavern", "e": "chapel", "f": "mill", "g": "well"}
	for id in ["a", "b", "c", "d", "e", "f", "g"]:
		people.append({"id": id, "name": id, "home": homes[id], "alive": true, "work": works[id]})
	return {"people": people, "cards": cards, "evil_count": 2, "day": 4, "alignment_epoch": "Original alignment", "live_activity": true,
		"world_options": {"roles": true, "identities": true, "modifiers": ["marked"]}, "confessor_share": share,
		"regular_haunts": {"a": ["tavern", "chapel"], "c": ["wharf"]},
		"timeline": {"events": [], "deaths": {}, "death_ticks": {}, "executions": {}}}


func _summons() -> void:
	# a (home on the hill, works at the smithy in the market) seen out in the market on night 2,
	# and says it was home.
	var seen: Dictionary = {"id": "s1", "fact_id": "s1", "kind": "sighting", "source": "player", "subject": "a", "subjects": ["a"], "night": 2,
		"block": "market", "data": {}, "role": "", "hearing_weight": 1.0, "observed_at": {"day": 2, "phase": "night"}}
	var home: Dictionary = {"id": "h1", "fact_id": "h1", "kind": "alibi", "source": "a", "subject": "a", "subjects": ["a"], "night": 2,
		"block": "hill", "data": {}, "observed_at": {"day": 3, "phase": "morning"}}
	var cards: Array = [seen, home]
	var a: Dictionary = _mview(cards, 0.0).people[0]
	var ratio = func(share: float) -> float:
		var v: Dictionary = _mview(cards, share)
		return Activity._likelihood(v, cards, a, "good") / maxf(Activity._likelihood(v, cards, a, "minion"), 1e-12)
	var r0: float = ratio.call(0.0)
	var r1: float = ratio.call(0.5)
	print("seen out at its workplace's block, says home: good against Minion x%.3f without a Confessor, x%.3f with one dealt half the time" % [r0, r1])
	check(r1 > r0 * 1.05, "a Confessor on the script makes a good person seen at its workplace's block, saying home, likelier good (x%.3f against x%.3f)" % [r1, r0])
	var v0: Dictionary = _mview(cards, 0.0)
	check(Activity._likelihood(v0, cards, a, "good") == Activity._likelihood(_mview(cards, 0.0), cards, a, "good"), "(fixture) stable")
	# The Confessor's reading places people: d (the Confessor, home in the square) heard a's
	# confession at the smithy (the market) on night 2.
	var rd: Dictionary = {"id": "cf2", "fact_id": "cf2", "kind": "report", "role": "confessor", "source": "d", "night": 2,
		"data": {"target": "a", "good": true, "loc": "smithy"}, "observed_at": {"day": 2, "phase": "night"}}
	var d_seen_docks: Dictionary = seen.duplicate(true)
	d_seen_docks.merge({"id": "s2", "fact_id": "s2", "subject": "d", "subjects": ["d"], "block": "docks"}, true)
	var a_docks: Dictionary = seen.duplicate(true)
	a_docks.merge({"id": "s3", "fact_id": "s3", "block": "docks"}, true)
	var vm: Dictionary = _mview([seen, rd], 0.5)
	var at_mk: float = Activity._likelihood(vm, [seen, rd], a, "good")
	var at_dk: float = Activity._likelihood(_mview([a_docks, rd], 0.5), [a_docks, rd], a, "good")
	check(at_mk > at_dk * 2.0, "the soul a Confessor names fits being seen on the meeting place's block (%.4f) far better than elsewhere (%.4f)" % [at_mk, at_dk])
	var d_p: Dictionary = vm.people[3]
	var d_with: float = Activity._likelihood(_mview([d_seen_docks, rd], 0.5), [d_seen_docks, rd], d_p, "good")
	var d_without: float = Activity._likelihood(_mview([d_seen_docks], 0.5), [d_seen_docks], d_p, "good")
	check(d_with < d_without * 0.5, "a good Confessor seen on another block that night is contradicted by its own reading (%.4f against %.4f)" % [d_with, d_without])
	# An evil teller can invent the placement (Codex on #617): it's contested by its teller, so
	# in a world where the Confessor claimant is evil it says nothing of the named soul's route.
	var fac: Array = Activity._factors_core(vm, [seen, rd], [seen, rd])
	var contested: bool = false
	for ct in fac[0].get("contests", []):
		if int(ct.person) == 0 and 3 in ct.get("sighters", []):
			contested = true
	check(contested, "the soul a Confessor names is contested by the Confessor, as a sighting by its sighter")
	# Steward A11: 0 haunts with workplace goes strictly to workplace; 0 haunts with no workplace
	# summons at home (not spread across all 4 blocks); 1 haunt splits remainder on that haunt/unknown.
	var Base = load("res://workshop/live_activity_base.gd")
	var v_no_haunt: Dictionary = {"people": [
		{"id": "w", "name": "w", "home": "hill", "alive": true, "work": "smithy", "haunt_count": 0},
		{"id": "z", "name": "z", "home": "docks", "alive": true, "work": "", "haunt_count": 0},
		{"id": "o", "name": "o", "home": "square", "alive": true, "work": "smithy", "haunt_count": 1},
	], "confessor_share": 0.5, "regular_haunts": {"o": ["wharf"]}, "timeline": {"events": [], "deaths": {}, "death_ticks": {}, "executions": {}}, "cards": []}
	check(Base.summon_blocks(v_no_haunt, v_no_haunt.people[0]) == [["market", 1.0]], "0-haunt worker summon puts 100% weight at workplace block")
	check(Base.summon_blocks(v_no_haunt, v_no_haunt.people[1]) == [["docks", 1.0]], "0-haunt jobless summon stays on home block")
	var one_b: Array = Base.summon_blocks(v_no_haunt, v_no_haunt.people[2])
	check(one_b.size() == 2 and is_equal_approx(one_b.filter(func(x): return x[0] == "market")[0][1], 1.0 / 3.0) and is_equal_approx(one_b.filter(func(x): return x[0] == "docks")[0][1], 2.0 / 3.0), "1-haunt worker with known haunt concentrates on workplace+haunt block without unknown-slot leakage")
	# Verify C# KindSummon matches Base.summon_blocks: 0-haunt jobless person 'z' at docks, seen on
	# hill with alibi at docks -> C# does not invent a hill detour when regular_haunts lacks 'z'.
	var s_z: Dictionary = {"id": "sz", "fact_id": "sz", "kind": "sighting", "source": "w", "subject": "z", "subjects": ["z"], "night": 2,
		"block": "hill", "data": {}, "role": "", "hearing_weight": 1.0, "observed_at": {"day": 2, "phase": "night"}}
	var h_z: Dictionary = {"id": "hz", "fact_id": "hz", "kind": "alibi", "source": "z", "subject": "z", "subjects": ["z"], "night": 2,
		"block": "docks", "data": {}, "observed_at": {"day": 3, "phase": "morning"}}
	var v_cs0: Dictionary = v_no_haunt.duplicate(true)
	v_cs0.merge({"evil_count": 1, "day": 3, "alignment_epoch": "Original alignment", "live_activity": true,
		"world_options": {"roles": true, "identities": true, "modifiers": ["marked"]}, "cards": [s_z, h_z]}, true)
	var v_cs2: Dictionary = v_cs0.duplicate(true)
	v_cs2.people[1]["haunt_count"] = 2
	var ratio0: float = Activity._likelihood(v_cs0, [s_z, h_z], v_cs0.people[1], "good") / maxf(Activity._likelihood(v_cs0, [s_z, h_z], v_cs0.people[1], "minion"), 1e-12)
	var ratio2: float = Activity._likelihood(v_cs2, [s_z, h_z], v_cs2.people[1], "good") / maxf(Activity._likelihood(v_cs2, [s_z, h_z], v_cs2.people[1], "minion"), 1e-12)
	check(ratio0 < ratio2, "C# KindSummon gives 0-haunt jobless z no off-home hill summons path (ratio %.4f < %.4f)" % [ratio0, ratio2])


## Anyone may be summoned, the Demon too, and then goes on with its own night (Michael, Nov 28:
## "an evil person summoned still acts that night"; Dec 10). a (home on the hill, works in the
## market) is the Demon of the night g died in the docks: without a Confessor it can be seen only
## on the hill or in the docks.
func _anyone_summoned() -> void:
	var at := func(id: String, block: String) -> Dictionary:
		return {"id": id, "fact_id": id, "kind": "sighting", "source": "player", "subject": "a", "subjects": ["a"], "night": 2,
			"block": block, "data": {}, "role": "", "hearing_weight": 1.0, "observed_at": {"day": 2, "phase": "night"}}
	var like := func(cards: Array, share: float, align: String) -> float:
		var v: Dictionary = _mview(cards, share)
		v.timeline = {"events": [{"kind": "demon_death", "subjects": ["g"], "at": {"day": 2, "phase": "night"}}], "deaths": {"g": 3}, "death_ticks": {}, "executions": {}}
		return Activity._likelihood(v, cards, v.people[0], align)
	var market: Array = [at.call("dm", "market")]
	var docks: Array = [at.call("dd", "docks")]
	var d0: float = like.call(market, 0.0, "demon")
	var d1: float = like.call(market, 0.5, "demon")
	var g1: float = like.call(market, 0.5, "good")
	print("seen in the market while the Demon killed in the docks: as the Demon %.4f without a Confessor, %.4f with one dealt half the time (good %.4f)" % [d0, d1, g1])
	check(d1 > 0.01 and d1 > d0 * 3.0, "a Demon seen on a third block may have been summoned there first (%.4f against %.4f)" % [d1, d0])
	check(g1 < d1 * 10.0, "so the third block no longer all but clears it (good %.4f, Demon %.4f)" % [g1, d1])
	check(is_equal_approx(like.call(docks, 0.5, "demon"), like.call(docks, 0.0, "demon")), "summoned or not, it still reaches the victim's block")
	check(like.call(docks, 0.5, "demon") > d1 * 3.0, "being seen at the kill still tells far more than a third block")
	check(like.call(market, 0.5, "minion") > like.call(market, 0.0, "minion"), "a Minion may be summoned too")
	# Two far blocks in one night: a summons on the way explains it, with no hidden Lamplighter.
	var claim: Dictionary = {"id": "cl", "fact_id": "cl", "kind": "claim", "source": "a", "subject": "a", "role": "seer", "data": {},
		"hearing_weight": 1.0, "observed_at": {"day": 1, "phase": "morning"}}
	var both: Array = [claim] + market + docks
	check(not bool(Activity.routes(_mview(both, 0.0), both).get("okay", true)), "(fixture) without a Confessor, a Seer can't be in the market and the docks in one night")
	var rt: Dictionary = Activity.routes(_mview(both, 0.5), both)
	check(bool(rt.get("okay", false)) and rt.get("forced_lamp", []).is_empty(), "with one, the summons and then an errand reach both (%s)" % [rt])
	# An errand on the walker's own block counts too: home, the summons, home (Lantern on #914).
	# Here d, the Warden, guards its neighbour f on the square and is also seen in the market.
	var guard: Dictionary = {"id": "wg", "fact_id": "wg", "kind": "report", "role": "warden", "source": "d", "subject": "f", "subjects": ["f"],
		"night": 2, "block": "square", "data": {"target": "f", "attacked": false}, "hearing_weight": 1.0, "observed_at": {"day": 3, "phase": "morning"}}
	var wclaim: Dictionary = {"id": "wc", "fact_id": "wc", "kind": "claim", "source": "d", "subject": "d", "role": "warden", "data": {},
		"hearing_weight": 1.0, "observed_at": {"day": 1, "phase": "morning"}}
	var seen_d: Dictionary = at.call("dmk", "market")
	seen_d.subject = "d"
	seen_d.subjects = ["d"]
	var ward: Array = [wclaim, guard, seen_d]
	check(not bool(Activity.routes(_mview(ward, 0.0), ward).get("okay", true)), "(fixture) without a Confessor, a Warden guarding on its own block can't be seen in the market")
	check(bool(Activity.routes(_mview(ward, 0.5), ward).get("okay", false)), "with one, the summons to the market and home again fit (%s)" % [Activity.routes(_mview(ward, 0.5), ward)])
	# The role fit keeps its own answers: one reached without a Confessor mustn't be reused with one
	# (Codex on #914).
	var fit := func(share: float) -> int:
		var v: Dictionary = _mview(both, share)
		return Array(Solver.Roles.fits_weights(v, Solver.universe(v), both, {})).filter(func(x): return x > 0.0).size()
	var f0: int = fit.call(0.0)
	var f1: int = fit.call(0.5)
	check(f0 == 0 and f1 > 0 and fit.call(0.0) == 0, "both sightings and the Seer claim fit no world without a Confessor, some with one, whichever is asked first (%d, %d)" % [f0, f1])
	var known: Dictionary = _mview(both, 0.5)
	var other: Dictionary = _mview(both, 0.5)
	other.regular_haunts = {"a": ["smithy", "smithy"]}
	check(Activity.summon_reach(known) != Activity.summon_reach(other) and Activity.summon_reach(_mview(both, 0.0)).is_empty(), "and it tells apart listeners who know different haunts")
	# The listener remembers its errand, not the summons on the way.
	var mine: Dictionary = {"own_home": {"self": "a", "block": "hill", "nights": {}, "out_nights": {"2": ["hill", "docks"]}}}
	var own := func(share: float) -> float:
		var v: Dictionary = _mview([], share)
		v.merge(mine)
		var cards: Array = market + Activity.own_home_cards(v)
		return Activity._likelihood(v, cards, v.people[0], "good")
	check(own.call(0.5) > own.call(0.0) * 2.0, "a listener sure of its errand to the docks may have been summoned to the market first (%.6f against %.6f)" % [own.call(0.5), own.call(0.0)])


## The weighted forgotten reading (Michael, Nov 29): the place points at who's tied to it. A
## person's share is the chance the Confessor met them there: a third at their workplace, a third
## at each haunt the listener knows, and an unknown haunt spread thinly over the town's places.
func _forgot_weight() -> void:
	var people: Array = [
		{"id": "a", "name": "a", "home": "square", "work": "mill"},
		{"id": "b", "name": "b", "home": "square", "work": "smithy"},
		{"id": "c", "name": "c", "home": "docks", "work": "wharf"},
		{"id": "d", "name": "d", "home": "docks", "work": "wharf"},
		{"id": "e", "name": "e", "home": "market", "work": "bakery"},
	]
	var view: Dictionary = {"people": people, "evil_count": 2, "regular_haunts": {"c": ["tavern", "well"], "d": ["smithy", "chapel"]},
		"timeline": {"events": [], "deaths": {}, "death_ticks": {}, "executions": {}}}
	var card: Dictionary = {"id": "cfw", "kind": "report", "role": "confessor", "source": "a", "night": 1,
		"observed_at": {"day": 1, "phase": "night"}, "data": {"forgot": true, "loc": "smithy"}}
	var s: PackedFloat64Array = Solver.confessor_place_shares(view, card)
	var third: float = 1.0 / 3.0
	check(s.size() == 5 and s[0] < 0.0 and is_equal_approx(s[1], third) and is_equal_approx(s[2], 0.0) and is_equal_approx(s[3], third),
		"shares: the Confessor can't be summoned, a third for the smithy's worker and for one known to haunt it, none for one known never there (%s)" % str(s))
	check(s[4] > 0.0 and s[4] < 0.5 * third, "one whose haunts aren't known gets a thin share, an unknown haunt spread over the other places (%.4f)" % s[4])
	var w_at = Solver.confessor_forgot_weight(view, {"evil": (1 << 1) | (1 << 2), "marked": -1}, card, s)
	var w_away = Solver.confessor_forgot_weight(view, {"evil": (1 << 2) | (1 << 4), "marked": -1}, card, s)
	check(w_at > 1.0 and w_away < 1.0 and w_at > 3.0 * w_away, "a world whose evil soul works at the place fits it far better than one whose evil souls are strangers to it (%.4f against %.4f)" % [w_at, w_away])
	var w_mk = Solver.confessor_forgot_weight(view, {"evil": 1 << 2, "marked": 1}, card, s)
	check(w_mk > w_away and w_mk < w_at, "a Marked worker counts at its chance of registering evil, between the two (%.4f)" % w_mk)
	# It's a likelihood ratio: over every place a forgotten reading could name, it averages 1, so
	# it never by itself favours the reading being honest or not.
	var total := 0.0
	var C2 = load("res://sim/content.gd")
	var wd: Dictionary = {"evil": (1 << 1) | (1 << 4), "marked": -1}
	for l in C2.LOCATIONS.keys():
		var cl: Dictionary = card.duplicate(true)
		cl.data.loc = l
		total += Solver.confessor_forgot_weight(view, wd, cl)
	check(absf(total / C2.LOCATIONS.size() - 1.0) < 1e-9, "it averages 1 over the places a reading could name (%.4f)" % (total / C2.LOCATIONS.size()))
	var no_loc: Dictionary = card.duplicate(true)
	no_loc.data.erase("loc")
	check(Solver.confessor_forgot_weight(view, {"evil": 1 << 2, "marked": -1}, no_loc) == 1.0, "without a place there's no weight, as before")
	# A lying teller's place says nothing: the evaluator weighs only a good reader's.
	var CaseEvalClasses = load("res://workshop/case_eval_classes.gd")
	var lv: Dictionary = view.duplicate(true)
	lv.merge({"alignment_epoch": "Original alignment", "world_options": {"roles": true, "identities": true, "modifiers": ["marked"]}, "cards": []}, true)
	check(CaseEvalClasses._confessor_weight(lv, {"evil": (1 << 0) | (1 << 2), "marked": -1, "demon": 2, "roles": {}}, card, "", s) == 1.0, "an evil Confessor's place weighs nothing")
	# Where the reading doesn't hold as said (the only evil soul is known never to be there), the
	# error model gives the world its honest-mistake chance; the place mustn't erase it (Codex on #659).
	var w_none: Dictionary = {"evil": 1 << 2, "marked": -1, "demon": 2, "roles": {}}
	check(Solver.confessor_forgot_weight(view, w_none, card, s) == 0.0 and CaseEvalClasses._confessor_weight(lv, w_none, card, "", s) == 1.0,
		"a world where the reading can't hold as said keeps its error chance: weight 1, not 0")
	# Relayed by a Medium (c) from the dead Confessor: an evil Medium invented it (Codex on #659).
	var relayed: Dictionary = card.duplicate(true)
	relayed["relay_source"] = "c"
	relayed["relay_observed_at"] = {"day": 2, "phase": "night"}
	var w_good_medium: float = CaseEvalClasses._confessor_weight(lv, {"evil": (1 << 1) | (1 << 4), "marked": -1, "demon": 1, "roles": {}}, relayed, "", s)
	var w_evil_medium: float = CaseEvalClasses._confessor_weight(lv, {"evil": (1 << 1) | (1 << 2), "marked": -1, "demon": 1, "roles": {}}, relayed, "", s)
	check(w_good_medium != 1.0 and w_evil_medium == 1.0, "a relayed place weighs where the Medium is good (%.4f), not where it's evil and invented the relay (%.4f)" % [w_good_medium, w_evil_medium])


## The weight through the evaluator (Codex on #659): worlds with different Marked holders aren't
## lumped into one class, and a listener's haunt knowledge keys the cached fits.
func _forgot_in_judgement() -> void:
	var CaseEval = load("res://workshop/case_eval.gd")
	var Caches = load("res://workshop/caches.gd")
	# g (the Confessor) heard a forgotten confession at the tavern on night 2: d works there.
	var card: Dictionary = {"id": "cfj", "fact_id": "cfj", "kind": "report", "role": "confessor", "source": "g", "night": 2,
		"data": {"forgot": true, "loc": "tavern"}, "observed_at": {"day": 2, "phase": "night"}}
	var ask = func(v: Dictionary, cards: Array, concl: Dictionary) -> float:
		var cd: Dictionary = Solver.empty_case()
		cd.cards = cards.map(func(c): return c.id)
		cd.conclusion = concl
		return float(CaseEval.evaluate(v, cd).get("posterior", -1.0))
	var marked_d: Dictionary = {"type": "secret_mod", "mod": "marked", "target": "d", "at": "Original alignment"}
	Caches.clear_all()
	var m0: float = ask.call(_mview([], 0.5), [], marked_d)
	var m1: float = ask.call(_mview([card], 0.5), [card], marked_d)
	# Without the old x4.44 Confessor self-conviction bug (which inflated Marked on others by
	# pushing g to ~65% evil), the genuine place-weight lift on d is ~1.5% (0.1429 -> 0.1450;
	# lumped Marked holders would leave m1 == m0).
	check(m1 > m0 * 1.01, "a forgotten reading at the tavern makes its worker likelier the Marked soul (%.4f against %.4f): Marked holders aren't lumped in one class" % [m1, m0])
	# Two listeners alike but for one haunt: e known to haunt the tavern, or not.
	var v_plain: Dictionary = _mview([card], 0.5)
	var v_knows: Dictionary = _mview([card], 0.5)
	v_knows.regular_haunts["e"] = ["tavern", "bakery"]
	var evil_e: Dictionary = {"type": "evil", "target": "e", "at": "Original alignment"}
	Caches.clear_all()
	var alone: float = ask.call(v_knows, [card], evil_e)
	Caches.clear_all()
	ask.call(v_plain, [card], evil_e)
	var after: float = ask.call(v_knows, [card], evil_e)
	var plain: float = ask.call(v_plain, [card], evil_e)
	check(absf(after - alone) < 1e-9 and absf(alone - plain) > 1e-4, "a listener who knows e haunts the tavern judges e the same whoever was judged first (%.5f, %.5f; %.5f without that knowledge)" % [after, alone, plain])
	# The Confessor's own private reading weighs its place too, as case evidence does (Codex on
	# #659): g, the Confessor, judges d (the tavern's worker) from its own reading alone.
	var evil_d: Dictionary = {"type": "evil", "target": "d", "at": "Original alignment"}
	var vo: Dictionary = _mview([card], 0.5)
	var me: Dictionary = CaseEval.neutral_listener(vo)
	me.knowledge["self"] = "g"
	me.knowledge["own_role"] = "confessor"
	var me_own: Dictionary = me.duplicate(true)
	me_own.knowledge["own_reports"] = [card.id]
	var cd0: Dictionary = Solver.empty_case()
	cd0.cards = []
	cd0.conclusion = evil_d
	Caches.clear_all()
	var p_plain: float = float(CaseEval.evaluate(vo, cd0, me).get("posterior", -1.0))
	var p_own: float = float(CaseEval.evaluate(vo, cd0, me_own).get("posterior", -1.0))
	check(p_own > p_plain * 1.05, "the Confessor's own forgotten reading at the tavern makes its worker likelier evil (%.4f against %.4f)" % [p_own, p_plain])
	# Regression: a Confessor's own reading must not convict the Confessor itself (was x4.2-4.4
	# Strong evil before conditioning ProfGift on the claimed meeting block).
	var good_card: Dictionary = {"id": "cfg", "fact_id": "cfg", "kind": "report", "role": "confessor", "source": "g", "night": 2,
		"data": {"target": "d", "good": true, "loc": "tavern"}, "observed_at": {"day": 2, "phase": "night"}}
	for pair in [["forgot", card], ["good", good_card]]:
		Caches.clear_all()
		var v_sc: Dictionary = _mview([pair[1]], 0.5)
		var cd_sc: Dictionary = Solver.empty_case()
		cd_sc.cards = [pair[1].id]
		cd_sc.conclusion = {"type": "evil", "target": "g", "at": "Original alignment"}
		var ev_sc: Dictionary = CaseEval.evaluate(v_sc, cd_sc)
		check(float(ev_sc.lr) < 1.25, "Confessor %s reading does not self-convict the teller (LR=x%.3f < 1.25)" % [pair[0], float(ev_sc.lr)])
	# C# RoleConstraintsKernel.ConfessorForgotWeights vs GDScript _confessor_weight exact parity
	# (including testimony_only reports and live self-sourced readings with Delusional worlds):
	var v_par: Dictionary = _mview([card], 0.5)
	var u_par: Array = Solver.universe(v_par)
	var sh_par: PackedFloat64Array = Solver.confessor_place_shares(v_par, card)
	var card_to: Dictionary = card.duplicate(true)
	card_to["testimony_only"] = true
	var cs_cf: PackedFloat64Array = CaseEval._confessor_forgot_weights_cs(v_par, u_par, [card], "", true, -1, PackedInt32Array())
	var cs_cf_self: PackedFloat64Array = CaseEval._confessor_forgot_weights_cs(v_par, u_par, [card], "g", true, -1, PackedInt32Array())
	var cs_cf_to: PackedFloat64Array = CaseEval._confessor_forgot_weights_cs(v_par, u_par, [card_to], "", true, -1, PackedInt32Array())
	var max_cf_diff: float = 0.0
	for i in range(u_par.size()):
		max_cf_diff = maxf(max_cf_diff, absf(float(cs_cf[i]) - CaseEval._confessor_weight(v_par, u_par[i], card, "", sh_par)))
		max_cf_diff = maxf(max_cf_diff, absf(float(cs_cf_self[i]) - CaseEval._confessor_weight(v_par, u_par[i], card, "g", sh_par)))
		max_cf_diff = maxf(max_cf_diff, absf(float(cs_cf_to[i]) - CaseEval._confessor_weight(v_par, u_par[i], card_to, "", sh_par)))
	# Explicit Delusional self-sourced check on a live view:
	var v_del: Dictionary = v_par.duplicate(true)
	v_del["world_options"] = v_del.world_options.duplicate(true)
	v_del.world_options["modifiers"] = ["delusional"]
	var g_idx: int = Solver.person_index(v_del, "g")
	var w_del: Dictionary = {"evil": 1, "demon": 0, "marked": -1, "modifier": "delusional", "holders": 1 << g_idx}
	var cs_del: PackedFloat64Array = CaseEval._confessor_forgot_weights_cs(v_del, [w_del], [card], "g", true, -1, PackedInt32Array())
	var gd_del: float = CaseEval._confessor_weight(v_del, w_del, card, "g", sh_par)
	max_cf_diff = maxf(max_cf_diff, absf(float(cs_del[0]) - gd_del))
	check(max_cf_diff < 1e-12 and absf(float(cs_del[0]) - 1.0) < 1e-12, "C# ConfessorForgotWeights matches GDScript _confessor_weight across %d worlds + testimony_only + Delusional self (max_diff=%.12f)" % [u_par.size(), max_cf_diff])


## A Confessor's reading is read with that night's movements (playtest 84166; Michael, Dec 22). d knows
## it was home on night 2. g, the Confessor, says it called d to the wharf, across town; it may also
## say it saw d there; and the player's lookout may have d out there. Read apart, the sighting counted "I was home"
## against g a second time, and the lookout never spoke for the reading.
func _one_reading_one_night() -> void:
	var Connections = load("res://workshop/connections.gd")
	var CaseEval = load("res://workshop/case_eval.gd")
	var Caches = load("res://workshop/caches.gd")
	var at: Dictionary = {"day": 2, "phase": "night"}
	var reading: Dictionary = {"id": "cr", "fact_id": "cr", "kind": "report", "role": "confessor", "source": "g", "night": 2,
		"data": {"target": "d", "good": true, "loc": "wharf"}, "observed_at": at}
	var block: String = load("res://sim/content.gd").loc_block("wharf")
	var sighting: Dictionary = {"id": "cs", "fact_id": "cs", "kind": "sighting", "source": "g", "subject": "d", "subjects": ["d"], "night": 2, "block": block, "role": "", "data": {}, "observed_at": at}
	var lookout: Dictionary = {"id": "cl", "fact_id": "cl", "kind": "sighting", "source": "player", "subject": "d", "subjects": ["d"], "night": 2, "block": block, "role": "", "data": {}, "observed_at": at}
	var suspects = func(cards: Array) -> float:
		Caches.clear_all()
		var v: Dictionary = _mview(cards, 0.5)
		v["own_home"] = {"self": "d", "block": "square", "nights": {"2": 0.002}}
		var me: Dictionary = CaseEval.neutral_listener(v)
		me["id"] = "d"
		me.knowledge["self"] = "d"
		me.knowledge["good"] = ["d"]
		var p: float = float(Connections.refresh(v, Solver.empty_case(), me, cards.map(func(c): return c.id)).posterior.get("g", -1.0))
		return log(p / (1.0 - p))
	var one: float = suspects.call([reading])
	var both: float = suspects.call([reading, sighting])
	var seen: float = suspects.call([reading, lookout])
	print("d on the Confessor (log-odds of evil): the reading %.3f; and its own sighting %.3f; or a lookout %.3f" % [one, both, seen])
	check(absf(both - one) < 0.25, "the Confessor's own sighting of the soul it called adds almost nothing (%+.3f)" % (both - one))
	check(seen < one - 0.25, "a lookout that has them out there speaks for the reading (%+.3f)" % (seen - one))
