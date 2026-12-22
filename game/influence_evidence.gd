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


## A badge grades the whole argument. Keep it only if the grounds are
## unchanged. The caller owns a detached copy of the nomination memory.
static func trim_nominations(g, memory: Dictionary, removed: Array) -> void:
	for cs in memory.nominations:
		var kept: Array = cs.cards.filter(func(id): return id not in removed)
		if kept.size() == cs.cards.size():
			continue
		cs.cards = kept
		if not kept.is_empty():
			cs.lift_cat = preload("res://game/case_lift.gd").grade_nomination(g, cs).cat
	memory.nominations = memory.nominations.filter(func(cs): return not cs.cards.is_empty())


## A hidden-burden claim adds a synthetic player word to owners and the
## prepared case only. Check the exact surviving ledger facts independently
## of those words (Codex on #1086).
static func facts_match(original: Array, removed: Array, surviving: Array) -> bool:
	var expected := {}
	for id in original:
		expected[id] = true
	for id in removed:
		expected.erase(id)
	for id in surviving:
		if not expected.erase(id):
			return false
	return expected.is_empty()


## Both sides pass through the same preparation and evaluation. A no-removal
## rebuild must reproduce every vote input before any difference earns credit.
static func matches_control(control: Dictionary, proposal: Dictionary) -> bool:
	if control.get("empty", true) or control.effects.size() != proposal.effects.size():
		return false
	if control.priority != proposal.get("action", {}).get("execution_priority", {}):
		return false
	for id in proposal.effects:
		var actual: Dictionary = proposal.effects[id]
		var rebuilt: Dictionary = control.effects.get(id, {})
		for field in ["posterior", "requested"]:
			if not rebuilt.has(field) or not actual.has(field):
				return false
			var delta: float = rebuilt[field] - actual[field]
			if not is_finite(delta) or absf(delta) > 0.000001:
				return false
	return true


static func reassess(g, plan: Dictionary, v, removed: Array, frozen_nominations = null) -> Dictionary:
	if not plan.get("ready", false) or plan.owners != v.workshop_state.owners:
		return {}
	var state: Dictionary = v.workshop_state
	var input: Dictionary = plan.input.duplicate(true)
	var ledger: Dictionary = v.ledger.duplicate(true)
	var presentations := {}
	var withdrawn := {}
	var focus: Array = []
	if removed.is_empty():
		presentations = state.get("presentations", {}).duplicate(true)
		withdrawn = state.get("withdrawn", {}).duplicate(true)
		focus = state.get("attention_focus", []).duplicate()
	else:
		var memory: Dictionary = input.listener.connections
		memory.erase("words")
		# NPC cases keep their independent grounds. Citing the player's fact does
		# not establish another way of having heard it.
		if frozen_nominations == null:
			trim_nominations(g, memory, removed)
		else:
			memory.nominations = frozen_nominations.duplicate(true)
		for eid in ledger.keys():
			var kind: String = ledger[eid].get("meta", {}).get("kind", "")
			if eid.begins_with("workshop:tell:") or (kind == "shared_case" and eid.begins_with("relayed-case:")) \
					or (kind == "arg" and eid.begins_with("arg:")):
				ledger.erase(eid)
	var base: Dictionary = state.outside.duplicate(true)
	var manual: Dictionary = state.get("manual_source_doubt", {})
	var alt := Shared.prepare(input, presentations, ledger, withdrawn, focus)
	if not alt.ready:
		return {}
	var doubt := Doubt.derive(alt, ledger, manual)
	if input.listener.get("source_doubt", {}) != doubt.pre_eval:
		input.listener.source_doubt = doubt.pre_eval
		alt = Shared.prepare(input, presentations, ledger, withdrawn, focus)
		if not alt.ready:
			return {}
		doubt = Doubt.derive(alt, ledger, manual)
	# Refuse stale inputs or an unexpected change of ownership. In particular,
	# the empty union is valid and contributes zero suspicion and priority.
	if not facts_match(plan.facts, removed, alt.facts):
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
	return {"effects": result.effects, "empty": false, "priority": result.action.execution_priority}
