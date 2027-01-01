## A Medium's own claim is kept once they pass on a reading, and passing one on declares the gift too (Lantern; playtest 54238, finding 6). Told Nisha's
## reading in private, Isobel forgot Nisha had claimed to be a Medium, and then held it against them that they'd been out on the night their gift takes them out.
##   - memory: a claim heard before or after a reading of the same gift is held beside it;
##   - the judge: a Medium known only by what they've passed on is as likely to walk as one who has claimed it, as far as they were believed.
##   godot --headless --path . --script res://tools/test_medium_claim_kept.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Mind = preload("res://sim/mind.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_memory()
	_walks()
	print("A Medium's claim is kept: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## Setup only: a town dealt a good Medium. What they pass on is hand-made, in the form the game gives a feeling heard at a victim's hearth.
func _memory() -> void:
	var f: Dictionary = Seeds.search_deal(func(g):
		for n in g.w.living_good():
			if n.role == "medium":
				return {"medium": n.id}
		return {})
	check(not f.is_empty(), "a town with a good Medium")
	if f.is_empty():
		return
	var w = f.g.w
	var med = w.by_id[f.medium]
	var others: Array = w.living_good().filter(func(n): return n.id != med.id)
	var entry: Dictionary = {"role": "medium", "day": 1, "true": true, "data": {"dead": others[2].id, "item": {"type": "suspicion", "about": others[1].id}}, "text": "communing with the dead, I felt their distrust"}
	var reading: Dictionary = Mind.WorkshopLedger.reading(med.id, entry, med.id)
	var eid: String = Mind.claim_eid(med.id, "medium")
	var held := func(l) -> String: return str(l.ledger.get(eid, {}).get("meta", {}).get("workshop_card", {}).get("kind", ""))
	for l in others.slice(0, 2):
		l.ledger.erase(eid)
	Mind.hear_claim(w, others[0], med.id, "medium", 0.6, "public")
	Mind.hear_claim(w, others[0], med.id, "medium", 0.5, "relayed", reading)
	check(held.call(others[0]) == "claim", "someone who heard the claim still holds it after a private reading")
	Mind.hear_claim(w, others[1], med.id, "medium", 0.5, "relayed", reading)
	check(held.call(others[1]) == "info", "told the reading first, they know the gift by that")
	Mind.hear_claim(w, others[1], med.id, "medium", 0.6, "public")
	check(held.call(others[1]) == "claim", "and the claim counts once they hear it")


## Hand-made cards: one claimed Medium, or one who has only passed on the dead's word, and a street sighting of their own.
func _walks() -> void:
	var saw: Dictionary = {"id": "s", "kind": "sighting", "source": "m", "subject": "x", "subjects": ["x"], "block": "market", "night": 2, "hearing_weight": 0.8}
	var claim: Dictionary = {"id": "c", "kind": "claim", "source": "m", "subject": "m", "role": "medium", "night": -1, "hearing_weight": 0.8}
	var passed: Dictionary = {"id": "r", "kind": "alibi", "source": "d", "subject": "d", "night": 1, "hearing_weight": 0.8, "relay_source": "m", "relay_observed_at": {"day": 2, "phase": "night"}}
	var none: float = LiveActivity.good_walk_chance([saw], "m")
	var claimed: float = LiveActivity.good_walk_chance([claim, saw], "m")
	check(claimed > none + 0.3, "a claimed Medium is likely to be out (%.2f, against %.2f with no claim)" % [claimed, none])
	check(is_equal_approx(LiveActivity.good_walk_chance([passed, saw], "m"), claimed), "and so is one who has passed on the dead's word, believed as far")
	check(is_equal_approx(LiveActivity.good_walk_chance([passed.merged({"quoted": true}, true), saw], "m"), none), "but not for a reading only quoted")
	# The judge itself: how well being out that night fits a good soul, with each.
	var view: Dictionary = {"people": ["m", "x", "d", "y"].map(func(p): return {"id": p, "name": p, "home": {"m": "docks", "x": "hill", "d": "market", "y": "square"}[p], "alive": p != "d", "haunt_count": 1}),
		"evil_count": 1, "script_town": ["medium", "seer"], "script_minions": ["poisoner"], "script_demons": ["demon"], "timeline": {"deaths": {"d": 2}, "executions": {}, "death_ticks": {},
			"events": [{"kind": "demon_death", "subjects": ["d"], "at": {"day": 1, "phase": "night"}}]}, "chronology": {}}
	var ids: Array = view.people.map(func(p): return p.id)
	var env: Dictionary = LiveActivity._pack_view_env(view, ids)
	var fits := func(cards: Array) -> float:
		var packed: Dictionary = LiveActivity._pack_activity_cards(ids, env.homes, cards, {}, {})
		return preload("res://workshop/solver_backend.gd")._bridge().LiveAllProfiles(false, env.homes, env.deaths, env.demon_events, false, 0, 0, packed.ints, packed.doubles)[0]
	var bare: float = fits.call([saw])
	check(fits.call([claim, saw]) > 1.5 * bare, "the judge finds a claimed Medium's night out at the victim's home a good deal likelier than anyone's (%.3f, against %.3f)" % [fits.call([claim, saw]), bare])
	check(is_equal_approx(fits.call([passed, saw]), fits.call([claim, saw])), "and the same for one who has only passed on the dead's word (%.3f)" % fits.call([passed, saw]))
	# Told they're the Medium and half believing it, hearing more from them doesn't make it likelier (seed 100004, where it cleared the Demon's bluff).
	var half: Dictionary = claim.merged({"hearing_weight": 0.5}, true)
	var surely: Dictionary = passed.duplicate()
	surely.erase("hearing_weight")
	check(is_equal_approx(fits.call([half, surely, saw]), fits.call([half, saw])) and is_equal_approx(LiveActivity.good_walk_chance([half, surely, saw], "m"), LiveActivity.good_walk_chance([half, saw], "m")),
		"someone who only half believes their claim doesn't believe it more for what they pass on")
	var sig := func(cards: Array) -> Array: return LiveActivity._profile_weights_sig_packed(ids.size(), LiveActivity._pack_activity_cards(ids, env.homes, cards, {}, {}))[0]
	check(sig.call([passed, saw]) != sig.call([passed.merged({"hearing_weight": 0.4}, true), saw]), "the crossing cache tells apart how far they were believed")
