## A friend who was told the truth in private, and then hears a safer gift claimed before the town (workshop/withdrawn_claims.gd, confide;
## docs/design/good_lies.md, section 9; Beadle, Dec 25):
##   - they take the public claim for hiding, and go on believing what they were told, but suspect them a little more (Michael, Jan 1);
##   - where it doesn't look like hiding, they suspect them as for any false claim;
##   - anyone who heard both in public, or only the public one, goes on as before; so does everyone with the switch off;
##   - when it's taken back for the gift they knew of, they don't think worse of the teller, and someone who didn't know does.
## A real good Seer who lies to stay safe (sim/safety_lie.gd); the draw to lie, and whom it had confided in, are placed.
##   godot --headless --path . --script res://tools/test_confided_gift.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Withdrawn = preload("res://workshop/withdrawn_claims.gd")
const Solver = preload("res://workshop/solver.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Caches = preload("res://workshop/caches.gd")
const Mind = preload("res://sim/mind.gd")
const Meeting = preload("res://sim/mind_meeting.gd")
const Podium = preload("res://sim/mind_podium.gd")
const TakeBack = preload("res://sim/take_back.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_cards()
	for on in [true, false]:
		_town(on)
	print("A confided gift: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _c(id: String, kind: String, role: String, day: int, phase: String = "evening", d: Dictionary = {}) -> Dictionary:
	return {"id": id, "kind": kind, "source": "x", "subject": "x", "subjects": ["x"], "role": role, "night": -1, "data": d, "observed_at": {"day": day, "phase": phase}}


## The rule on made cards.
func _cards() -> void:
	var said := func(role: String, day: int) -> Array: return [{"kind": "public_claim", "by": "x", "subjects": ["x"], "at": {"day": day, "phase": "evening"}, "data": {"role": role}}]
	var quoted := func(cards: Array, events: Array) -> Array:
		Withdrawn.apply(cards)
		Withdrawn.confide(cards, events)
		return cards.filter(func(c): return c.get("quoted", false)).map(func(c): return c.id)
	var both: Array = [_c("told", "claim", "seer", 1, "afternoon"), _c("cover", "claim", "martyr", 2)]
	check(quoted.call(both, said.call("martyr", 2)) == ["cover"], "told of the Seer first, the public Martyr falls")
	check(Withdrawn.public_events(said.call("martyr", 2), both).is_empty(), "and the public record doesn't hold them to it")
	check(quoted.call([_c("told", "claim", "seer", 3, "afternoon"), _c("cover", "claim", "martyr", 2)], said.call("martyr", 2)) == [], "told another gift only afterwards, both stand and clash")
	var gone: Array = [_c("told", "claim", "seer", 1, "afternoon"), _c("cover", "claim", "martyr", 2), _c("w", Withdrawn.KIND, "", 3, "evening", {"was": "martyr", "now": "seer"})]
	check(quoted.call(gone, said.call("seer", 3)) == ["cover"] and Withdrawn.factors(gone).is_empty(), "taken back for the Seer, it's no news to them")
	var other: Array = [_c("told", "claim", "seer", 1, "afternoon"), _c("cover", "claim", "martyr", 2), _c("w", Withdrawn.KIND, "", 3, "evening", {"was": "martyr", "now": "dowser"})]
	quoted.call(other, said.call("dowser", 3))
	check(Withdrawn.factors(other).size() == 1, "taken back for some third gift, it is")
	# How much worse it looks (docs/design/private_and_public_claims.md; Michael, Jan 1).
	var odds := func(first: String, then: String, more: Array = []) -> float:
		var cards: Array = [_c("told", "claim", first, 1, "afternoon"), _c("cover", "claim", then, 2)] + more
		Withdrawn.confide(cards, said.call(then, 2))
		var fs: Array = Withdrawn.factors(cards)
		return pow(2.0, float(fs[0].log2_ratio)) if fs.size() == 1 and fs[0].target == "x" and fs[0].cards == ["cover"] else -1.0
	var W = Withdrawn.Tuning.Workshop
	check(is_equal_approx(odds.call("seer", "martyr"), W.WITHDRAWN_CLAIM_ODDS), "the Seer behind the Martyr looks like hiding: as much as owning up to a modest lie")
	check(is_equal_approx(odds.call("martyr", "seer"), W.GOOD_LIAR_ODDS) and is_equal_approx(odds.call("seer", "dowser"), W.GOOD_LIAR_ODDS), "the other way round, or between two such gifts, it's any false claim")
	check(is_equal_approx(odds.call("seer", "clerk"), W.GOOD_LIAR_ODDS), "and so is the Clerk, until good people may hide behind it")
	Withdrawn.SafetyLie.with_readings = true
	check(is_equal_approx(odds.call("seer", "clerk"), W.WITHDRAWN_CLAIM_ODDS), "once they may, it looks like hiding too")
	Withdrawn.SafetyLie.with_readings = false
	check((Withdrawn.SafetyLie.MODEST + Withdrawn.SafetyLie.WITH_READING).all(func(r): return not C.role_def(r).night_walk), "no gift good people hide behind walks, so one that explains a night out never looks like hiding")
	check(odds.call("seer", "seer") < 0.0, "told the same gift twice, there's nothing to notice")


func _town(on: bool) -> void:
	# Setup only: a good Seer who hasn't claimed at the second day's meeting, with the Martyr undealt, and two good listeners.
	var f: Dictionary = Seeds.search(2, func(g):
		var s = g.w.living_with_role("seer")
		if s == null or s.is_evil() or s.claim_public or not "martyr" in g.w.case_script.town or g.w.living_with_role("martyr") != null or g.w.public_claims.any(func(pc): return pc.role in ["martyr", "seer"]):
			return {}
		var ls: Array = g.w.living_good().filter(func(l): return l != s and not l.known_claims.has(s.id) and g._workshop_plans.get(l.id + ":good", {}).has("prepared"))
		return {"s": s, "friend": ls[0], "town": ls[1]} if ls.size() >= 2 else {})
	check(not f.is_empty(), "a good Seer nobody has heard of, and two listeners")
	if f.is_empty():
		return
	var g = f.g
	var w = g.w
	w.good_lies = true
	# Placed: it had told the friend that afternoon, as it does someone it trusts (Social.deliver's "role_claim").
	w.phase = C.AFTERNOON
	Mind.hear_claim(w, f.friend, f.s.id, "seer", 0.6, "relayed")
	w.phase = C.EVENING
	# Placed: it won't name its gift, and dares to lie.
	w.decision_draw_override = func(_d, _p, _who, topic, _t, _e, _draw, _n): return 0.0 if topic == "safety_lie" else (0 if topic == "safety_lie_as" else 0.999)
	Podium.press_role(w, f.s, true)
	w.decision_draw_override = Callable()
	check(f.s.claim_public and f.s.claimed_role == "martyr", "it claims the Martyr before the town")
	w.good_lies = on   # off here means only that the judge isn't told of it: the lie itself needs the switch
	var claim := func(c) -> bool: return str(c.get("source", "")) == f.s.id and str(c.kind) == "claim" and str(c.role) == "martyr"
	var evil := func(l) -> Dictionary: return Seeds.cards_effect(g, l.id, [f.s.id], claim)
	var friend: Dictionary = evil.call(f.friend)
	var town: Dictionary = evil.call(f.town)
	print("  switch %s: the friend %.3f evil with the public claim, %.3f without; the other %.3f and %.3f" % ["on" if on else "off", friend.with[f.s.id], friend.without[f.s.id], town.with[f.s.id], town.without[f.s.id]])
	var case_: Dictionary = _together(g, f.friend.id, f.s.id)
	print("  the two claims put together in one case: %.3f evil, from %.3f" % [case_.posterior, case_.prior])
	if not on:
		check(case_.posterior > 0.99, "with the judge not told of the switch, two gifts from one person are a certain lie, as before")
		return
	check(case_.posterior < 0.5, "put together in one case, the two claims don't convict them")
	check(friend.with[f.s.id] > friend.without[f.s.id] + 0.01 and friend.with[f.s.id] < friend.without[f.s.id] + 0.08, "the friend suspects them a little more")
	check(town.with[f.s.id] < 0.99, "nor does it look like a lie to anyone else")
	# Its secret comes out.
	TakeBack.take_back(w, f.s, "seer", "test", [], [])
	var back := func(c) -> bool: return str(c.kind) == Withdrawn.KIND
	var f2: Dictionary = Seeds.cards_effect(g, f.friend.id, [f.s.id], back)
	var t2: Dictionary = Seeds.cards_effect(g, f.town.id, [f.s.id], back)
	print("  taken back: the friend %.3f with it, %.3f without; the other %.3f and %.3f" % [f2.with[f.s.id], f2.without[f.s.id], t2.with[f.s.id], t2.without[f.s.id]])
	check(f2.dropped == 1 and f2.with[f.s.id] <= f2.without[f.s.id] + 1e-6, "taken back for the Seer, the friend thinks no worse of them")
	check(t2.dropped == 1 and t2.with[f.s.id] > t2.without[f.s.id], "someone who didn't know does")


## How a listener judges someone on a case made of their claims alone: a case reads its cards together, where everyday belief takes each
## claim by itself.
func _together(g, listener_id: String, who: String) -> Dictionary:
	var v: Dictionary = g._workshop_plans[listener_id + ":good"].prepared.view.duplicate(true)
	v.cards = v.cards.filter(func(c): return c.source == who and c.kind == "claim")
	v.world_options["roles"] = true
	var q: Dictionary = Solver.empty_case()
	q.cards = v.cards.map(func(c): return c.id)
	q.conclusion = {"type": "evil", "target": who, "at": v.get("alignment_epoch", "")}
	Caches.clear_all()
	var r: Dictionary = CaseEval.evaluate(v, q)
	check(v.cards.size() == 2, "they hold both claims")
	return r.people[who]
