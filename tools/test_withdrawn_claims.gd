## Taking a claim back, the judge's half (workshop/withdrawn_claims.gd; docs/design/good_lies.md, section 4; Michael, Dec 24).
##   - whoever heard it stops weighing the old claim and every reading told under it; the cards stay, asserting nothing;
##   - whoever didn't goes on as before;
##   - it makes them look worse, not guilty: more so if the lie touched someone, or the new gift explains a night out;
##   - without such a card nothing changes.
## A real town and a real public claim with its readings. The withdrawal is made here, on Beadle's agreed record, until the
## town can make one itself: the person claims a spare gift nobody has claimed, as an evil soul would.
##   godot --headless --path . --script res://tools/test_withdrawn_claims.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Withdrawn = preload("res://workshop/withdrawn_claims.gd")
const Evidence = preload("res://workshop/live_evidence.gd")
const Speech = preload("res://workshop/public_evidence.gd")
const Gifts = preload("res://sim/gifts.gd")
const Solver = preload("res://workshop/solver.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Caches = preload("res://workshop/caches.gd")
const Mind = preload("res://sim/mind.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_cards()
	_town()
	print("Claims taken back: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _c(id: String, kind: String, who: String, role: String, day: int, d: Dictionary = {}) -> Dictionary:
	return {"id": id, "kind": kind, "source": who, "subject": who, "subjects": [who], "role": role, "night": -1, "data": d, "observed_at": {"day": day, "phase": "evening"}}


## The rules on their own, on made cards.
func _cards() -> void:
	var took: Callable = func(now: String) -> Dictionary: return _c("w", Withdrawn.KIND, "x", "", 3, {"was": "seer", "now": now})
	var out: Dictionary = _c("s", "sighting", "y", "", 1)
	out.merge({"subjects": ["x"], "night": 1}, true)
	var town := func(now: String, extra: Array) -> Array:
		var cards: Array = [_c("claim", "claim", "x", "seer", 1), took.call(now), _c("later", "claim", "x", "seer", 4), _c("new", "claim", "x", "nightwatch", 3), _c("other", "claim", "y", "seer", 1)] + extra
		Withdrawn.apply(cards)
		return cards
	var odds := func(cards: Array) -> float: return pow(2.0, float(Withdrawn.factors(cards)[0].log2_ratio))
	var read: Dictionary = _c("read", "report", "x", "seer", 2, {"pair": ["y", "z"], "yes": true})
	var plain: Array = town.call("dowser", [])
	check(plain.filter(func(c): return c.get("quoted", false)).map(func(c): return c.id) == ["claim"], "only that person's old claim falls: not their new one, a later one of the same gift, or anyone else's")
	var both: Array = town.call("dowser", [read])
	check(both.filter(func(c): return c.get("quoted", false)).map(func(c): return c.id) == ["claim", "read"], "so does the reading told under it")
	var modest: float = odds.call(plain)
	var harm: float = odds.call(both)
	var excuse: float = odds.call(town.call("nightwatch", [out]))
	print("  odds of evil: %.2f for a modest lie, %.2f if it touched someone, %.2f if the new gift explains a night out" % [modest, harm, excuse])
	check(modest > 1.0 and harm > modest and excuse > modest, "a lie that touched someone, or a new gift that explains a night out, looks worse than a modest one")
	check(is_equal_approx(odds.call(town.call("dowser", [out])), modest), "a new gift that stays home explains nothing")
	# Readings that had told this listener nothing new (TakeBack.already_held; Michael, Dec 29).
	var second: Dictionary = _c("read2", "report", "x", "seer", 2, {"pair": ["y", "q"], "yes": true})
	var knowing := func(readings: Array, repeated: Array) -> float:
		var w: Dictionary = took.call("dowser")
		w.data["repeated"] = repeated
		var cards: Array = [_c("claim", "claim", "x", "seer", 1), w] + readings.map(func(r): return r.duplicate(true))
		Withdrawn.apply(cards)
		return odds.call(cards)
	check(is_equal_approx(knowing.call([read], ["read"]), modest) and modest > 1.0, "one that only repeated what they already believed costs what a modest lie does, and still something")
	check(is_equal_approx(knowing.call([read, second], ["read"]), harm), "a second one that told them something still costs in full")
	# A Medium has nowhere to go until the Demon's first victim is a night dead.
	var medium := func(died: int) -> bool:
		var cards: Array = [_c("claim", "claim", "x", "medium", 1), _c("w", Withdrawn.KIND, "x", "", 3, {"was": "medium", "now": "warden"}), out]
		Withdrawn.apply(cards, [{"kind": "demon_death", "subjects": ["z"], "at": {"day": died, "phase": "night"}}])
		return cards[1].data.excuse
	check(medium.call(1) and not medium.call(0), "a Medium seen out before anyone had died is excused by a new gift, and not once someone had")
	var early: Dictionary = out.duplicate(true)
	early.night = 0
	check(is_equal_approx(odds.call(town.call("warden", [early])), modest) and is_equal_approx(odds.call(town.call("warden", [out])), excuse), "nor does one that wasn't yet out on that night")
	var evs: Array = [{"kind": Speech.PUBLIC_CLAIM, "by": "x", "subjects": ["x"], "at": {"day": 1, "phase": "evening"}, "data": {"role": "seer"}}]
	check(Withdrawn.public_events(evs, plain).is_empty() and Withdrawn.public_events(evs, []).size() == 1, "nor does the public record hold them to it, for whoever heard")
	check(Withdrawn.factors([_c("claim", "claim", "x", "seer", 1)]).is_empty(), "nobody looks worse without one")


func _town() -> void:
	var f: Dictionary = Seeds.search(3, func(g):
		var w = g.w
		for pc in w.public_claims:
			var x = w.by_id[pc.who]
			if not x.alive:
				continue
			for l in w.living_good():
				if l == x or not g._workshop_plans.get(l.id + ":good", {}).has("prepared"):
					continue
				var cards: Array = g._workshop_plans[l.id + ":good"].prepared.view.cards
				if not cards.any(func(c): return c.kind == "claim" and c.source == x.id and c.role == pc.role):
					continue
				for c in cards:
					if c.kind == "report" and c.source == x.id and c.role == pc.role and not c.get("testimony_only", false):
						var named: Array = (Gifts.implicated(c) + Gifts.clears(c)).filter(func(p): return p != l.id and p != x.id and w.by_id[p].alive)
						if not named.is_empty():
							return {"x": x.id, "l": l.id, "role": pc.role, "named": named[0], "against": named[0] in Gifts.implicated(c)}
		return {})
	check(not f.is_empty(), "a town where someone's public gift has spoken of another")
	if f.is_empty():
		return
	var g = f.g
	var w = g.w
	var spare: String = "sexton" if f.role != "sexton" else "martyr"
	var no_card := func(c) -> bool: return str(c.kind) == Withdrawn.KIND
	var before: Dictionary = Seeds.cards_effect(g, f.l, [f.x, f.named], no_card)
	var others: Array = w.living_good().filter(func(n): return n.id != f.l and n.id != f.x)
	var deaf: String = others[0].id
	var deaf_before: Dictionary = Seeds.cards_effect(g, deaf, [f.x, f.named], no_card)
	# First as if all it told them was what they already believed (Michael, Dec 29), and then for the real thing, below. Injected: this reading may have
	# pointed at someone, which TakeBack.already_held never lets by. It's here to see the judge take the ids from the card.
	var told: Array = g._workshop_plans[f.l + ":good"].prepared.view.cards.filter(func(c): return c.kind == "report" and c.source == f.x and c.role == f.role).map(func(c): return c.id)
	Mind.ledger_hear(w, w.by_id[f.l], "withdrawn:%s" % f.x, [], 1.0, [f.x, -1, "role"], {"kind": Withdrawn.KIND, "workshop_card": Evidence.normalize_card({"kind": Withdrawn.KIND, "source": f.x,
		"subject": [f.x], "role": f.role, "now": spare, "day": w.day, "phase": 2, "text": "I take it back.", "repeated": told})})
	var lightly: Dictionary = Seeds.cards_effect(g, f.l, [f.x, f.named], no_card)
	w.by_id[f.l].ledger.erase("withdrawn:%s" % f.x)
	var receipt: Dictionary = Evidence.normalize_card({"kind": Withdrawn.KIND, "source": f.x, "subject": [f.x], "role": f.role, "now": spare, "day": w.day, "phase": 2, "text": "I take it back."})
	Mind.ledger_hear(w, w.by_id[f.l], "withdrawn:%s" % f.x, [], 1.0, [f.x, -1, "role"], {"kind": Withdrawn.KIND, "workshop_card": receipt})
	var after: Dictionary = Seeds.cards_effect(g, f.l, [f.x, f.named], no_card)
	var view: Dictionary = g._workshop_plans[f.l + ":good"].prepared.view
	var old: Array = view.cards.filter(func(c): return c.source == f.x and str(c.get("role", "")) == f.role and c.kind in ["claim", "report"])
	check(after.dropped == 1, "the listener weighs the withdrawal (seed %d: %s tells %s they weren't the %s)" % [f.seed, f.x, f.l, f.role])
	check(not old.is_empty() and old.all(func(c): return c.get("quoted", false)), "and holds all %d of the old cards as asserting nothing" % old.size())
	print("  %s: %.3f before, %.3f with the old claim gone, %.3f for having lied" % [f.x, before.with[f.x], after.without[f.x], after.with[f.x]])
	print("  %s, whom it spoke %s: %.3f before, %.3f after" % [f.named, "against" if f.against else "for", before.with[f.named], after.without[f.named]])
	check(after.with[f.x] > after.without[f.x] and after.with[f.x] < 0.999, "they look worse for it, not guilty")
	print("  %s: %.3f if it had only told them what they already believed" % [f.x, lightly.with[f.x]])
	check(lightly.dropped == 1 and lightly.with[f.x] > lightly.without[f.x] and lightly.with[f.x] < after.with[f.x], "if it only told them what they already believed, they look worse, and less so")
	check(not is_equal_approx(after.without[f.named], before.with[f.named]), "and whoever the reading spoke of is judged without it")
	# The new gift may be one someone else has claimed (Michael, Dec 25): two claims of one gift, with the changer the likelier liar.
	var rival: String = w.living().filter(func(n): return not n.id in [f.x, f.l])[0].id
	var clash := func(taken_back: bool) -> Dictionary:
		var cards: Array = [_c("w", Withdrawn.KIND, f.x, "", 2, {"was": "dowser", "now": "sexton"})] if taken_back else []
		cards += [_c("old", "claim", f.x, "dowser", 1), _c("new", "claim", f.x, "sexton", 2), _c("theirs", "claim", rival, "sexton", 1)]
		Withdrawn.apply(cards)
		var v: Dictionary = view.duplicate(true)
		v.cards = cards
		v.world_options["roles"] = true
		var q: Dictionary = Solver.empty_case()
		q.cards = cards.map(func(c): return c.id)
		q.conclusion = {"type": "evil", "target": f.x, "at": v.get("alignment_epoch", "")}
		Caches.clear_all()
		var r: Dictionary = CaseEval.evaluate(v, q)
		return {"x": float(r.people[f.x].posterior), "rival": float(r.people[rival].posterior), "lone": float(r.people[f.x].prior)}
	var c2: Dictionary = clash.call(true)
	print("  changed to a gift someone else had claimed: %.3f evil, %.3f for the other, from %.3f" % [c2.x, c2.rival, c2.lone])
	check(c2.x > c2.rival and c2.rival > c2.lone and c2.x < 0.999, "two people then claim one gift: both are suspected, the one who changed the more")
	var deaf_after: Dictionary = Seeds.cards_effect(g, deaf, [f.x, f.named], no_card)
	check(deaf_after.with == deaf_before.with, "someone who hasn't heard goes on as before")
