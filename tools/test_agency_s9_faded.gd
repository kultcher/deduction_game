## Agency scenario 9 (Lantern's, Dec 15): a listener holding cards they're no longer reading. In
## the connections model, an item whose newest card is old has faded: its attention sits toward
## the floor, fastest for a low-Insight listener (Lantern, Dec 16: about 0.75 after one day, 0.62
## after two, 0.56 after three). Presenting the cards resets their age, so the faded items count in
## full again: the faded cards should move the listener by about (1 - attention) times their lean,
## on top of the case's own push and lift, landing between a reminder and a disclosure.
## Inorganic, by design: on a real deal's day-3 meeting, one good listener with no readings of
## their own has Insight set to 0.1 (so their old cards have faded), and a case is filed from up
## to two of their held cards that have faded most (attention below 0.8), that the player holds too,
## and that lean toward the same person. Two copies of the deal (deterministic from the seed):
##   - "faded": the case is presented as things stand;
##   - "fresh": the same cards are first brought back to that listener's mind
##     (Recency.refresh_cards, the game's own refresh, as a citation does), then presented.
## So the copies differ only in whether the cards had faded for the listener.
## Measured: that listener's suspicion of the case's target before and after.
##   today (no attention): the two copies move the listener alike (within 0.01)
##   under the lift: both copies end at the same belief (within 0.01), and the faded cards raise the
##   listener's suspicion of the target at least as much (faded >= fresh - 0.005), since they lean
##   toward the target and counted for less beforehand. Signed, not by size: a case can also lower
##   suspicion (seed 100000, Dec 24: Greta had only half believed that Edda claimed the Rumormonger,
##   and the case confirmed it). Measured on the mock: seed 100003, faded
##   0.181 -> 0.208, fresh 0.198 -> 0.208.
extends SceneTree

const S = preload("res://tools/agency_scenarios.gd")
const Connections = preload("res://workshop/connections.gd")
const CaseLift = preload("res://game/case_lift.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Mind = preload("res://sim/mind.gd")
const Recency = preload("res://sim/recency.gd")
const Caches = preload("res://workshop/caches.gd")

const NPCS = 10
const DAY = 3
const DEALS = 3
const SEARCH = 30
const FADED = 0.8

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + label)


func _init() -> void:
	# Both rules in one run (Lantern, Dec 16): today's judge with the acting layer off, then the
	# acting layer on (Connections.acting_layer, restored after).
	for layer in [false, true]:
		Connections.acting_layer = layer
		Caches.clear_all()
		CaseLift.clear_cache()
		_run()
	Connections.acting_layer = true
	quit(1 if fails else 0)


func _run() -> void:
	var used: int = 0
	var s: int = Seeds.SEEDS_FROM
	while used < DEALS and s < Seeds.SEEDS_FROM + SEARCH:
		if _deal(s):
			used += 1
		s += 1
	check(used > 0, "found at least one deal")
	print("Agency S9 (faded cards, lift %s): %d deals, %d checks, %d failures" % [S.lift_on(), used, checks, fails])


func _deal(seed_v: int) -> bool:
	var faded = _copy(seed_v, false)
	if faded == null:
		return false
	var fresh = _copy(seed_v, true)
	if fresh == null or fresh.a != faded.a or fresh.target != faded.target:
		check(false, "seed %d: the two copies set up the same way" % seed_v)
		return true
	var df: float = faded.after - faded.before
	var dr: float = fresh.after - fresh.before
	print("  seed %d: listener %s, target %s, %d cards at attention %s, badge %s; faded %.3f -> %.3f (%+.3f), fresh %.3f -> %.3f (%+.3f)" % [
		seed_v, faded.a, faded.target, faded.n, str(faded.att), faded.badge, faded.before, faded.after, df, fresh.before, fresh.after, dr])
	if S.lift_on():
		# Presenting resets the cards' age, so both end at the same belief; the faded copy gets there
		# from further away (by about (1 - attention) times the cards' lean).
		check(absf(faded.after - fresh.after) <= 0.01, "seed %d: faded and fresh end at the same belief (%.3f vs %.3f)" % [seed_v, faded.after, fresh.after])
		check(df >= dr - 0.005, "seed %d: the faded cards raise suspicion at least as much as fresh ones (%+.3f vs %+.3f)" % [seed_v, df, dr])
	else:
		check(absf(df - dr) <= 0.01, "seed %d: without attention, faded and fresh move the listener alike (%+.3f vs %+.3f)" % [seed_v, df, dr])
	return true


## One copy: {a, target, n, att, badge, before, after}, or null when the deal doesn't fit.
func _copy(seed_v: int, refresh: bool):
	Caches.clear_all()
	var g = Seeds.play_to_meeting(seed_v, DAY, NPCS)
	if g == null:
		return null
	g.w.defer_beliefs = false
	var quiet: Array = g.w.living_good().filter(func(n): return n.info_log.is_empty())
	var layer: bool = Connections.acting_layer
	for a in quiet:
		a.traits["insight"] = 0.1
		# Which cards have faded is read with the layer on (only it tracks attention), in both runs.
		Connections.acting_layer = true
		g._workshop_evaluations.erase(a.id + ":good")
		Mind.refresh_beliefs(g.w, a, " (s9)")
		var pick: Dictionary = _faded_cards(g, a)
		Connections.acting_layer = layer
		g._workshop_evaluations.erase(a.id + ":good")
		Mind.refresh_beliefs(g.w, a, " (s9)")
		if pick.is_empty():
			continue
		var filed: Dictionary = S.file_case(g, pick.ids, pick.target)
		if int(filed.num) <= 0:
			continue
		check(pick.ids.all(func(id): return id in filed.compiled.get("cards", [])), "seed %d: the case cites every card it was built from" % seed_v)
		if refresh:
			# The control: the same cards brought back to this listener's mind first.
			Recency.refresh_cards(g.w, a, pick.ids)
			g._workshop_evaluations.erase(a.id + ":good")
			Mind.refresh_beliefs(g.w, a, " (s9 fresh)")
		var r: Dictionary = S.present(g, filed.num, pick.target, [a.id])
		return {"a": a.id, "target": pick.target, "n": pick.ids.size(), "att": pick.att, "badge": S.badge(g, filed.compiled),
			"before": r[a.id].susp_before, "after": r[a.id].susp_after}
	return null


## Up to two of the listener's held card items that the player can cite, that have faded (attention below FADED) and lean
## most toward one living person (not the listener): {target, ids, att}, or {} if none.
func _faded_cards(g, a) -> Dictionary:
	var items: Array = g._workshop_evaluations.get(a.id + ":good", {}).get("proposal", {}).get("connections", {}).get("items", [])
	# A card only the listener was told isn't on the board, so a case can't cite it or bring it back to mind (#1737: seed 100004,
	# a confessed errand told to Merritt alone).
	var board: Array = S.WorkshopCanvas.view(g).get("cards", []).map(func(c): return str(c.id))
	var by_target: Dictionary = {}
	for it in items:
		if str(it.get("kind", "")) != "card" or float(it.get("attention", 1.0)) >= FADED or it.get("cards", []).size() != 1 \
				or not str(it.cards[0]) in board:
			continue
		for t in it.get("lean", {}):
			var l: float = float(it.lean[t])
			if l <= 0.05 or t == a.id or not g.w.by_id.has(t) or not g.w.by_id[t].alive:
				continue
			if not by_target.has(t):
				by_target[t] = []
			by_target[t].append({"id": str(it.cards[0]), "lean": l, "att": snappedf(float(it.attention), 0.01)})
	var best: String = ""
	var best_sum: float = 0.0
	for t in by_target:
		by_target[t].sort_custom(func(x, y): return x.lean > y.lean)
		var sum: float = by_target[t].slice(0, 2).reduce(func(acc, x): return acc + x.lean, 0.0)
		if sum > best_sum:
			best = t
			best_sum = sum
	if best == "":
		return {}
	var top: Array = by_target[best].slice(0, 2)
	return {"target": best, "ids": top.map(func(x): return x.id), "att": top.map(func(x): return x.att)}
