## Controlled disclosure of an actual first-night reading. No meeting, pressure,
## extra testimony or changes of day between the control and the comparison.
extends SceneTree
const Fixtures = preload("res://tools/fixture_seeds.gd")
const Attr = preload("res://game/influence_attribution.gd")
const Mind = preload("res://sim/mind.gd")
const CX = preload("res://workshop/connections.gd")
const Board = preload("res://game/game_board.gd")


var failures := 0


func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1


func _script():
	var sc = preload("res://sim/script_def.gd").default_script()
	sc.forced = ["seer"]
	return sc


func _pick(g) -> Dictionary:
	var seer = g.w.living_with_role("seer")
	if seer == null or seer.info_log.is_empty():
		return {}
	var entry: Dictionary = seer.info_log[0]
	if entry.data.get("pair", []).size() != 2 or entry.shared:
		return {}
	for n in g.w.living_good():
		if n != seer and n.id not in entry.data.pair and n.role != "martyr":
			return {"seer": seer, "entry": entry, "listener": n}
	return {}


func _init() -> void:
	var setup := Fixtures.search_deal(_pick, 7, Fixtures.SEEDS_FROM, 6, _script)
	if setup.is_empty():
		print("FAIL no private reading")
		quit(1)
		return
	var g = setup.g
	var n = setup.listener
	var entry: Dictionary = setup.entry
	var pair: Array = entry.data.pair
	var number := Board.add_card(g, {"kind": "info", "role": "seer", "source": setup.seer.id,
		"subject": pair, "day": entry.day, "data": entry.data, "text": entry.text})
	var key: String = n.id + ":good"
	var group: Array = pair.map(func(id): return g.w.by_id[id])
	Mind.refresh_beliefs(g.w, n, " (private evidence control)")
	var fact: String = preload("res://game/workshop_canvas.gd").Evidence.normalize_card(g.board[number - 1]).id
	var before := Mind.suspicion_view(n)
	check(not n.workshop_state.owners.has(fact), "the reading starts private")
	Mind.hear_group_case(g.w, n, group, g.board[number - 1])
	var digest: Dictionary = g.w.state_digest()
	var state: Dictionary = n.workshop_state.duplicate(true)
	var plan: Dictionary = g._workshop_plans[key]
	var original := plan.duplicate(true)
	var cache: Dictionary = g._workshop_evaluations[key]
	var previous := CX.cache_verify
	CX.cache_verify = true
	var stats := CX.cache_stats.duplicate()
	var alt := Attr.projection(g, cache, n, plan)
	check(alt.get("removed", []) == [fact], "both direct routes and the case supply just one fact")
	check(not alt.is_empty() and before.keys().all(func(id): return is_equal_approx(before[id], alt.suspicion.get(id, 0.0))),
		"removing the private reading restores the control suspicion across the cast")
	check(alt == Attr.projection(g, cache, n, plan) and state == n.workshop_state and digest == g.w.state_digest()
		and original == plan, "repeated comparison preserves the mind, plan and game")
	check(Attr.projection(g, cache, n, {}).is_empty(), "missing evidence plan cannot silently fall back to persuasion alone")
	# Change only the detached rebuild input. The cached proposal and its
	# original arithmetic still agree, so only the new control catches this.
	var stale := plan.duplicate(true)
	var words := {}
	for id in before:
		words[id] = {"push": 1.0, "day": g.w.day}
	stale.input.listener.connections.words = words
	var control := Attr.Evidence.reassess(g, stale, n, [])
	check(not control.is_empty() and not Attr.Evidence.matches_control(control, cache.proposal),
		"a fresh assessment can disagree even when the cached arithmetic is sound")
	var probe := {"_workshop_plans": {}, "_workshop_evaluations": {}}
	probe._workshop_plans[key] = stale
	probe._workshop_evaluations[key] = cache
	check(Attr.compare(probe, n, pair[0], "player", {}) == {"known": false},
		"a failed rebuild control suppresses the comparison before scoring the vote")
	Mind._go_public(g.w, setup.seer, [], [], true)
	Mind.refresh_beliefs(g.w, n, " (independent confirmation)")
	var confirmed := Attr.projection(g, g._workshop_evaluations[key], n, g._workshop_plans[key])
	check(confirmed.has("removed") and fact not in confirmed.removed and n.workshop_state.owners.has(fact),
		"when the Seer speaks independently, the report survives removing the player")
	CX.cache_verify = previous
	check(CX.cache_stats.hits > stats.hits and CX.cache_stats.wrong == stats.wrong,
		"cached judgements match fresh solves through reassessment and the next real refresh")
	quit(1 if failures else 0)
