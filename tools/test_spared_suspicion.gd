## Spared suspicion (docs/design/spared_suspicion.md; Michael, Dec 13): a living soul who claimed a
## gift the Demon wants dead, passed over on nights it killed someone else, looks a little more
## likely evil to good listeners (Connections.spared), by the gift's worth on the Demon's own kill
## list (Evil.public_claim_value; evil's own view is Evil.kill_claim_value), from the kill nights the town saw (WorkshopBridge.spared_nights).
##   - The worth follows the kill list: Seer 4.0, Night Watch 4.5, Medium 3.0, Lamplighter 2.0, a
##     first-night gift 0 once the day comes, the Martyr 0.
##   - The reading: grows with each kill night survived, up to the cap; nothing for a soul worth
##     nothing extra; less with another strong claimant alive; skips nights before the claim.
##   - In a real game: each kill night lists its victim among the living and leaves out a soul
##     hanged that day, and a surviving strong claimant draws the lift in a listener's refresh.
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Connections = preload("res://workshop/connections.gd")
const Bridge = preload("res://game/workshop_bridge.gd")
const Evil = preload("res://sim/evil.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	_kill_values()
	_public_values()
	_reading()
	_in_game()
	print("Spared suspicion: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## Each gift's real holder claims it before the town, on a real deal, after the first night.
func _kill_values() -> void:
	var want: Dictionary = {"seer": 4.0, "nightwatch": 4.5, "medium": 3.0, "lamplighter": 2.0, "archivist": 0.0, "martyr": 0.0}
	for role in want:
		var found: Dictionary = Seeds.search_deal(func(g):
			for n in g.w.living_good():
				if n.role == role:
					return {"n": n}
			return {})
		if found.is_empty():
			check(false, "a deal in %d..%d deals the %s" % [Seeds.SEEDS_FROM, Seeds.SEEDS_FROM + Seeds.SEEDS_COUNT - 1, role])
			continue
		var w = found.g.w
		w.resolve_night()
		w.start_new_day()
		var n = found.n
		var before: float = Evil.kill_claim_value(w, n)
		Seeds.inject_claim(n, role)
		var v: float = Evil.kill_claim_value(w, n)
		check(before == 0.0 and is_equal_approx(v, float(want[role])), "the %s's claim is worth %.2f to the Demon on day %d (%.2f; %.2f unclaimed; seed %d)" % [role, want[role], w.day, v, before, int(found.seed)])


## The judge's worth, from the claimed gift and the night alone (Codex on #1012): never the
## holder's private state, and a past night's worth never changes.
func _public_values() -> void:
	var cases: Array = [["seer", 1, 4.0], ["seer", 5, 4.0], ["nightwatch", 2, 4.5], ["sexton", 2, 2.0],
		["archivist", 1, 0.0], ["martyr", 2, 0.0], ["", 2, 0.0], ["chronicler", 2, 3.0], ["chronicler", 3, 0.0], ["executor", 4, 3.0]]
	var ok: bool = true
	var got: Array = []
	for c in cases:
		var v: float = Evil.public_claim_value(str(c[0]), int(c[1]))
		got.append("%s night %d: %.2f" % [c[0], c[1], v])
		ok = ok and is_equal_approx(v, float(c[2]))
	check(ok, "the judge's worth follows the public list, night by night (%s)" % ", ".join(PackedStringArray(got)))


## The reading itself, on kill nights shaped as WorkshopBridge.spared_nights gives them.
func _reading() -> void:
	var town: Dictionary = {"a": 0.0, "b": 0.0, "c": 0.0, "d": 0.0, "e": 0.0, "f": 0.0}
	var night := func(n: int, extra: Dictionary) -> Dictionary:
		var values: Dictionary = town.duplicate()
		values.merge(extra, true)
		return {"night": n, "values": values}
	var others: Array = ["a", "b", "c", "d", "e", "f", "seer", "lamp", "arch"]
	var one: Dictionary = Connections.spared({"id": "me", "spared": [night.call(1, {"seer": 4.0, "lamp": 2.0, "arch": 0.0})]}, others)
	var beta: float = Tuning.Workshop.SPARED_THREAT_BETA
	var rest: float = 6.0 + exp(beta * 2.0) + 1.0
	var expect: float = Tuning.Workshop.SPARED_CREDIT * log(1.0 + (exp(beta * 4.0) - 1.0) / rest)
	check(is_equal_approx(float(one.lean.get("seer", 0.0)), expect), "a Seer passed over one kill night: %.3f log-odds (expected %.3f)" % [float(one.lean.get("seer", 0.0)), expect])
	check(float(one.lean.get("lamp", 0.0)) > 0.0 and float(one.lean.get("lamp", 0.0)) < float(one.lean.seer), "a Lamplighter draws less (%.3f)" % float(one.lean.get("lamp", 0.0)))
	check(not one.lean.has("arch") and not one.lean.has("a"), "a spent first-night gift and an unclaimed soul draw nothing")
	var nights: Array = [night.call(1, {"seer": 4.0}), night.call(2, {"seer": 4.0})]
	var two: Dictionary = Connections.spared({"id": "me", "spared": nights}, others)
	nights.append(night.call(3, {"seer": 4.0}))
	nights.append(night.call(4, {"seer": 4.0}))
	var four: Dictionary = Connections.spared({"id": "me", "spared": nights}, others)
	var alone: float = float(Connections.spared({"id": "me", "spared": [night.call(1, {"seer": 4.0})]}, others).lean.seer)
	check(float(two.lean.seer) > alone and is_equal_approx(float(four.lean.seer), Tuning.Workshop.SPARED_CAP),
		"it grows with each kill night survived (%.3f, %.3f) and stops at the cap (%.3f after four)" % [alone, float(two.lean.seer), float(four.lean.seer)])
	var shared: Dictionary = Connections.spared({"id": "me", "spared": [night.call(1, {"seer": 4.0, "nw": 4.5})]}, others + ["nw"])
	check(float(shared.lean.seer) < alone, "another strong claimant alive shares the risk (%.3f against %.3f alone)" % [float(shared.lean.seer), alone])
	var late: Dictionary = Connections.spared({"id": "me", "spared": [night.call(1, {}), night.call(2, {"seer": 4.0})]}, others)
	check(is_equal_approx(float(late.lean.seer), alone), "a night before the claim says nothing (%.3f)" % float(late.lean.seer))
	var mine: Dictionary = Connections.spared({"id": "seer", "spared": [night.call(1, {"seer": 4.0})]}, others)
	check(not mine.lean.has("seer"), "never about the listener itself")
	check(Connections.spared({"id": "me"}, others).lean.is_empty(), "nothing without kill nights")


## A real 7-NPC game: kill nights from the public record, and the lift in a good listener's refresh.
func _in_game() -> void:
	var found: Dictionary = Seeds.search(3, func(g):
		var w = g.w
		var nights: Array = Bridge.spared_nights(w)
		for n in w.living():
			if nights.any(func(k): return float(k.values.get(n.id, 0.0)) >= 3.0):
				for l in w.living_good():
					if l != n:
						return {"claimant": n, "listener": l, "nights": nights}
		return {})
	if found.is_empty():
		check(false, "a game in %d..%d has a strong claimant alive after a kill night" % [Seeds.SEEDS_FROM, Seeds.SEEDS_FROM + Seeds.SEEDS_COUNT - 1])
		return
	var w = found.g.w
	var tag: String = "seed %d, %s (%s) to %s" % [int(found.seed), found.claimant.id, found.claimant.claimed_role, found.listener.id]
	var ok: bool = true
	for k in found.nights:
		for n in w.npcs:
			if not n.alive and str(n.death_cause) == "demon" and int(n.death_day) == int(k.night):
				ok = ok and k.values.has(n.id)
			if not n.alive and str(n.death_cause) in ["executed", "martyr"] and int(n.death_day) <= int(k.night):
				ok = ok and not k.values.has(n.id)
	check(ok, "each kill night lists its victim among the living and leaves out anyone hanged by then (%s)" % tag)
	var key: String = found.listener.id + ":good"
	found.g._workshop_evaluations.erase(key)
	var was_defer: bool = w.defer_beliefs
	w.defer_beliefs = false
	preload("res://sim/mind.gd").refresh_beliefs(w, found.listener, " (test)")
	w.defer_beliefs = was_defer
	var cx: Dictionary = found.g._workshop_evaluations.get(key, {}).get("proposal", {}).get("connections", {})
	var lift: float = float(cx.get("spared", {}).get("lean", {}).get(found.claimant.id, 0.0))
	check(lift > 0.0 and lift <= Tuning.Workshop.SPARED_CAP, "a strong claimant the Demon passed over draws the lift in a good listener's refresh (%+.3f log-odds; %s)" % [lift, tag])
