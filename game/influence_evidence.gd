## What this voter could still weigh without player-supplied evidence (Michael, Dec 18).
## Rebuild the joint assessment only when an entire fact would disappear. No live
## withdrawal, mind refresh, social decision or memory commit.
extends RefCounted

const Shared = preload("res://workshop/shared_ledger.gd")
const Doubt = preload("res://workshop/source_doubt.gd")


## Social passes s.player_cases as relayed-case entries. A direct group hearing
## also writes one workshop:tell per subject. Neither is independent testimony.
static func player_route(route: String) -> bool:
	return route.begins_with("case:") or route.begins_with("share:relayed-case:") \
		or route.begins_with("testimony:workshop:tell:")


static func exclusive(owners: Dictionary) -> Array:
	var ids: Array = []
	for id in owners:
		var routes: Array = owners[id]
		if not routes.is_empty() and routes.all(player_route):
			ids.append(id)
	return ids


static func reassess(plan: Dictionary, v, removed: Array) -> Dictionary:
	if not plan.get("ready", false) or plan.owners != v.workshop_state.owners:
		return {}
	var state: Dictionary = v.workshop_state
	var input: Dictionary = plan.input.duplicate(true)
	var memory: Dictionary = input.listener.connections
	memory.erase("words")
	# NPC cases keep their independent grounds. Citing the player's fact does
	# not establish another way of having heard it.
	for cs in memory.nominations:
		cs.cards = cs.cards.filter(func(id): return id not in removed)
	memory.nominations = memory.nominations.filter(func(cs): return not cs.cards.is_empty())
	var ledger: Dictionary = v.ledger.duplicate(true)
	for eid in ledger.keys():
		var kind: String = ledger[eid].get("meta", {}).get("kind", "")
		if eid.begins_with("workshop:tell:") or (kind == "shared_case" and eid.begins_with("relayed-case:")) \
				or (kind == "arg" and eid.begins_with("arg:")):
			ledger.erase(eid)
	var base: Dictionary = state.outside.duplicate(true)
	var manual: Dictionary = state.get("manual_source_doubt", {})
	var alt := Shared.prepare(input, {}, ledger)
	if not alt.ready:
		return {}
	var doubt := Doubt.derive(alt, ledger, manual)
	if input.listener.get("source_doubt", {}) != doubt.pre_eval:
		input.listener.source_doubt = doubt.pre_eval
		alt = Shared.prepare(input, {}, ledger)
		if not alt.ready:
			return {}
		doubt = Doubt.derive(alt, ledger, manual)
	# Refuse stale inputs or an unexpected change of ownership. In particular,
	# the empty union is valid and contributes zero suspicion and priority.
	if alt.facts.size() + removed.size() != plan.facts.size():
		return {}
	for id in alt.facts:
		if id in removed or not plan.owners.has(id):
			return {}
	if alt.empty:
		return {"effects": {}, "empty": true}
	# Shared.evaluate leaves scratch results for its caller. Preserve the live
	# caller's slots, including any deferred explanation waiting to be read.
	var previous := Shared.last_reason_ctx
	var capture := Shared.keep_adjusted
	Shared.keep_adjusted = false
	var result := Shared.evaluate(alt, base, doubt.pre_eval, doubt.full, doubt.honest, doubt.dishonest)
	Shared.last_reason_ctx = previous
	Shared.keep_adjusted = capture
	if result.get("connections", {}).get("impossible", true):
		return {}
	return {"effects": result.effects, "empty": false}
