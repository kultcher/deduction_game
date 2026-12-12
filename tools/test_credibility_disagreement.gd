## Credibility tempered by each listener's own view (Muse #6, playtest 73881; Michael, Dec 11,
## option b): when the player's claim is proven wrong, it costs less with a listener who
## believed the same thing when the player made it, and proven right earns less with one who
## already did. The claim keeps the listener's belief then ("p_then", its connections
## posterior); the dawn check scales the claim's verdict by CRED_AGREED_FLOOR + (1 - floor) x
## disagreement. A yes vote's third weight stays outside the factor.
##   godot --headless --path . --script res://tools/test_credibility_disagreement.gd
extends SceneTree

const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Credibility = preload("res://game/credibility.gd")
const OwnGiftDoubt = preload("res://workshop/own_gift_doubt.gd")
const MindShadow = preload("res://sim/mind_shadow.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks = 0
var fails = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS " if ok else "FAIL ") + label)


func _init() -> void:
	call_deferred("_main")


func _posterior(n) -> Dictionary:
	return n.get_meta(OwnGiftDoubt.META).get("posterior", {}) if n.has_meta(OwnGiftDoubt.META) else {}


func _main() -> void:
	var floor_f: float = Tuning.Trust.CRED_AGREED_FLOOR
	check(is_equal_approx(Credibility.disagreement_factor({"type": "evil"}), 1.0), "a claim with no snapshot counts in full")
	check(is_equal_approx(Credibility.disagreement_factor({"type": "evil", "p_then": 1.0}), floor_f), "an accusation the listener fully shared counts at the floor")
	check(is_equal_approx(Credibility.disagreement_factor({"type": "evil", "p_then": 0.0}), 1.0), "one it fully doubted counts in full")
	check(is_equal_approx(Credibility.disagreement_factor({"type": "good", "p_then": 0.0}), floor_f), "a vouch the listener fully shared counts at the floor")
	check(is_equal_approx(Credibility.disagreement_factor({"type": "good", "p_then": 0.5}), floor_f + 0.5 * (1.0 - floor_f)), "and halfway in between")

	# A real day-2 game: two good listeners with a staged refresh, a third good soul to accuse,
	# and an evil one with a shadow.
	var found: Dictionary = FixtureSeeds.search(2, func(g):
		var goods: Array = g.w.living_good().filter(func(n): return not _posterior(n).is_empty())
		var evils: Array = g.w.living().filter(func(n): return n.is_evil() and n.shadow != null)
		if goods.size() < 3 or evils.is_empty():
			return {}
		return {"goods": goods, "evil": evils[0]}, 10)
	check(not found.is_empty(), "(fixture) a day-2 game with staged listeners and an evil soul with a shadow")
	if found.is_empty():
		_finish()
		return
	var g = found.g
	var listener = found.goods[0]
	var target = found.goods[2]
	listener.claim_record = {}
	Credibility.record(listener, "evil", target.id, g.w.day)
	var p_now: float = float(_posterior(listener).get(target.id, -1.0))
	check(is_equal_approx(float(listener.claim_record[target.id].get("p_then", -2.0)), p_now), "the claim keeps the listener's belief then (%.3f)" % p_now)
	# A restated accusation keeps the first snapshot.
	listener.claim_record[target.id]["p_then"] = 0.77
	Credibility.record(listener, "evil", target.id, g.w.day, Tuning.Trust.CRED_WEIGHT_STATEMENT)
	check(is_equal_approx(float(listener.claim_record[target.id].p_then), 0.77), "restating the same accusation keeps the first snapshot")
	Credibility.record(listener, "good", target.id, g.w.day)
	check(is_equal_approx(float(listener.claim_record[target.id].get("p_then", -2.0)), p_now), "turning it into a vouch takes a fresh one")

	# A presented case records after it is taken in: its belief from before stands (Codex on #959).
	listener.claim_record = {}
	Credibility.record(listener, "evil", target.id, g.w.day, Tuning.Trust.CRED_WEIGHT_FORMAL, 0, true, {"real": {target.id: 0.42}, "shadow": {}})
	check(is_equal_approx(float(listener.claim_record[target.id].get("p_then", -2.0)), 0.42), "a belief taken before the presentation is the one kept")

	# Proven wrong: the Demon kills the accused that night (a public Demon death proves them
	# good, as in play). The same accusation, two listeners' beliefs then.
	g.w.public_event("demon_death", [target.id], "town")
	var drops: Array = []
	for p_then in [0.9, 0.1]:
		listener.claim_record = {target.id: {"type": "evil", "day": 1, "weight": Tuning.Trust.CRED_WEIGHT_FORMAL, "p_then": p_then}}
		listener.credibility = 0.5
		Credibility.dawn(g)
		drops.append(0.5 - listener.credibility)
	check(drops[1] > 0.0, "an accusation proven wrong costs a listener who doubted it then (%.3f)" % drops[1])
	check(drops[0] > 0.0 and drops[0] < drops[1] * 0.6, "and costs one who believed it too much less (%.3f against %.3f)" % [drops[0], drops[1]])
	var gains: Array = []
	for p_then in [0.9, 0.1]:
		listener.claim_record = {target.id: {"type": "good", "day": 1, "weight": Tuning.Trust.CRED_WEIGHT_FORMAL, "p_then": 1.0 - p_then}}
		listener.credibility = 0.5
		Credibility.dawn(g)
		gains.append(listener.credibility - 0.5)
	check(gains[1] > 0.0 and gains[0] > 0.0 and gains[0] < gains[1] * 0.6, "a vouch proven right earns less with a listener who already believed it (%.3f against %.3f)" % [gains[0], gains[1]])

	# A scorched sigil shown in private, with nothing public yet: it is its own proof (Codex on #959).
	var shown_to = found.goods[1]
	listener.claim_record = {}
	Credibility.record_sigil(listener, shown_to.id, g.w.day)
	listener.credibility = 0.5
	Credibility.dawn(g)
	check(listener.credibility > 0.5, "a sigil shown in private raises credibility at dawn, before any announcement (%.3f)" % listener.credibility)

	# A scorched sigil announced (Michael, Dec 12): the warded soul is a public Demon victim, and
	# each listener's record of it, in full, raises credibility at dawn.
	var warded = found.goods[1]
	g.w.public_event("ward_announced", [warded.id], warded.id, {"night": g.w.day - 1})
	listener.claim_record = {}
	Credibility.record_sigil(listener, warded.id, g.w.day)
	check(not listener.claim_record[warded.id].has("p_then"), "the sigil's claim carries no snapshot, so it counts in full")
	listener.credibility = 0.5
	Credibility.dawn(g)
	check(listener.credibility > 0.5, "an announced sigil raises credibility at dawn (%.3f)" % listener.credibility)

	# An evil soul's real mind knows its team: the shadow keeps its own snapshot through a sync,
	# never the real one's.
	var e = found.evil
	e.claim_record = {}
	e.shadow.claim_record = {}
	Credibility.record(e, "evil", target.id, g.w.day)
	var shadow_p: float = float(_posterior(e.shadow).get(target.id, -1.0))
	var real_entry: Dictionary = e.claim_record[target.id]
	real_entry["p_then"] = 0.123
	MindShadow._shadow_sync(g.w, e, e.shadow)
	var synced: Dictionary = e.shadow.claim_record[target.id]
	if shadow_p >= 0.0:
		check(is_equal_approx(float(synced.get("p_then", -2.0)), shadow_p), "the shadow keeps its own snapshot through a sync (%.3f)" % shadow_p)
	else:
		check(not synced.has("p_then"), "a shadow with no refresh of its own takes no snapshot from the real mind")
	_finish()


func _finish() -> void:
	print("Credibility disagreement: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
