## Public-case interpretation -> assessment -> replaceable ledger effect -> response.
## Deliberately keeps the existing game's trust/suspicion/confidence/stance vocabulary.
## This is a workshop adapter, not a balance change to Mind or Argue.
##
## Split across a chain (`jury_base` <- `jury_target` <- `jury_consequences` <- this file):
## this file keeps the public entry points (evaluate, refresh); every Jury.<fn>, const and
## static var still resolves here.
extends "res://workshop/jury_consequences.gd"

static func evaluate(view: Dictionary, case_data: Dictionary, listener: Dictionary, context: Dictionary = {}) -> Dictionary:
	# A case put to a juror reads the town's public claims (Michael, Dec 7); a refresh doesn't.
	view = preload("res://workshop/public_evidence.gd").presented(view)
	case_data = Solver.with_hanged_refuters(view, case_data)  # "was the Demon when hanged" refuted alike (Lantern)
	_eval_memo = {}
	var span = Profiler.open("jury")
	var st: int = SolverBackend.begin_stage("outer_prep") if SolverBackend.profiling_enabled else -1
	var result = _evaluate(view, case_data, listener, context)
	if st >= 0:
		SolverBackend.end_stage(st)
	Profiler.close(span)
	return result

## The shared-union belief refresh: "given everything I hold, how do my suspicions
## move?" There is no headline claim, so no reply is built and every person,
## including the first in the list, gets the same per-person theory path. Returns
## effects, theories (also written to listener), reasoning (the attention used) and
## reading challenges.
static func refresh(view: Dictionary, case_data: Dictionary, listener: Dictionary) -> Dictionary:
	case_data = Solver.with_hanged_refuters(view, case_data)  # "was the Demon when hanged" refuted alike (Lantern)
	if not SolverBackend.profiling_enabled:
		return _refresh_impl(view, case_data, listener)
	var _st: int = SolverBackend.begin_stage("outer_prep")
	var _res: Dictionary = _refresh_impl(view, case_data, listener)
	SolverBackend.end_stage(_st)
	return _res

static func _refresh_impl(view: Dictionary, case_data: Dictionary, listener: Dictionary) -> Dictionary:
	var span = Profiler.open("jury_refresh")
	_eval_memo = {}
	# The union has no claim: clear the placeholder target, so attention ranks cards
	# neutrally and no "you're accusing me" check fires on whoever is first in the list.
	case_data = case_data.duplicate(true)
	case_data.conclusion = case_data.conclusion.duplicate()
	case_data.conclusion.target = ""
	var old: Dictionary = listener.ledger.get(case_data.id, {})
	var old_effects: Dictionary = old.get("effects", {})
	if not old.is_empty() and old_effects.is_empty():
		old_effects = {old.target: {"applied": old.applied}}
	var before: Dictionary = listener.suspicion.duplicate(true)
	var baseline = listener.duplicate(true)
	# Taking back the earlier effect exactly, without a clamp: the stored suspicion is an exact,
	# reversible sum and may go below 0; consumers read it bounded (Mind.susp,
	# WorkshopPresentation.bounded_suspicion; agency narrative check B5, Dec 15).
	for person in old_effects:
		baseline.suspicion[person] = snappedf(baseline.suspicion.get(person, 0.1) - old_effects[person].applied, 0.000000001)
	baseline.ledger = {}
	var common_key: String = ""
	if baseline.get("confidence_mode", "scale") == "persistence":
		var signature_case = Graph.compile_case(view, case_data)
		signature_case.conclusion = {"type": "evil", "target": "all", "at": case_data.conclusion.at}
		common_key = JSON.stringify(_canonical([_signature(view, signature_case), baseline.suspicion, baseline.npc_trust,
			baseline.knowledge, baseline.reading_reliability, baseline.trust, baseline.get("player_credibility", baseline.trust),
			baseline.get("lean", {}), baseline.get("committed_requested", {}), baseline.get("per_card_source_trust", false),
			baseline.confidence, baseline.get("confidence_mode"), baseline.get("reasoning_mode"), baseline.get("insight")]))
	var consequences = _consequences_eval(view, case_data, baseline, {}, common_key, [], true)
	var effects = {}
	for person in view.people:
		var id: String = person.id
		if not consequences.effects.has(id):
			continue
		var entry: Dictionary = consequences.effects[id].duplicate(true)
		entry["baseline"] = baseline.suspicion.get(id, 0.1)
		entry["before"] = snappedf(before.get(id, 0.1), 0.000000001)
		entry["after"] = snappedf(clampf(entry.baseline + entry.requested, 0.0, 1.5), 0.000000001)
		entry["applied"] = snappedf(entry.after - entry.baseline, 0.000000001)
		entry["delta"] = snappedf(entry.after - entry.before, 0.000000001)
		entry["previous"] = old_effects.get(id, {}).get("applied", 0.0)
		effects[id] = entry
		listener.suspicion[id] = entry.after
	listener.ledger[case_data.id] = {"effects": effects.duplicate(true)}
	listener.theories = consequences.theories
	Profiler.close(span)
	var result: Dictionary = {"effects": effects, "reasons": consequences.get("reasons", {}), "reason_inputs": consequences.get("reason_inputs", []), "reasoning": consequences.reasoning, "reading_challenges": consequences.reading_challenges,
		"effect_rule": consequences.rule}
	if consequences.has("connections"):
		result["connections"] = consequences.connections
	return result

static func _evaluate(view: Dictionary, case_data: Dictionary, listener: Dictionary, context: Dictionary = {}) -> Dictionary:
	var before: Dictionary = listener.suspicion.duplicate(true)
	var old: Dictionary = listener.ledger.get(case_data.id, {})
	var old_effects: Dictionary = old.get("effects", {})
	if not old.is_empty() and old_effects.is_empty():
		old_effects = {old.target: {"applied": old.applied}}
	# Retract the ENTIRE previous vector before evaluating any conclusion. Every
	# projection sees this same snapshot, including source credibility and priors.
	var baseline = listener.duplicate(true)
	# Taking back the earlier effect exactly, without a clamp: the stored suspicion is an exact,
	# reversible sum and may go below 0; consumers read it bounded (Mind.susp,
	# WorkshopPresentation.bounded_suspicion; agency narrative check B5, Dec 15).
	for person in old_effects:
		baseline.suspicion[person] = snappedf(baseline.suspicion.get(person, 0.1) - old_effects[person].applied, 0.000000001)
	baseline.ledger = {}
	var primary_listener = baseline.duplicate(true)
	var result = _assess_target_eval(view, case_data, primary_listener, context)
	var signature_case = Graph.compile_case(view, case_data)
	signature_case.conclusion = {"type": "evil", "target": "all", "at": case_data.conclusion.at}
	var common_key: String = ""
	if baseline.get("confidence_mode", "scale") == "persistence":
		common_key = JSON.stringify(_canonical([_signature(view, signature_case), baseline.suspicion, baseline.npc_trust,
			baseline.knowledge, baseline.reading_reliability, baseline.trust, baseline.get("player_credibility", baseline.trust),
			baseline.get("lean", {}), baseline.get("committed_requested", {}), baseline.get("per_card_source_trust", false),
			baseline.confidence, baseline.get("confidence_mode"), baseline.get("reasoning_mode"), baseline.get("insight")]))
	# context.headline_only: a scoped reply whose effects are never applied (the shared
	# union owns belief changes). Only the headline target's effect is computed; every
	# other person's projection, theory and CaseEval re-run is skipped.
	var only: Array = [case_data.conclusion.target] if context.get("headline_only", false) and view.people.any(func(p): return p.id == case_data.conclusion.target) else []
	var consequences = _consequences_eval(view, case_data, baseline, result, common_key, only)
	var effects = {}
	for person in view.people:
		var id: String = person.id
		if not consequences.effects.has(id):
			continue
		var entry: Dictionary = consequences.effects[id].duplicate(true)
		entry["baseline"] = baseline.suspicion.get(id, 0.1)
		entry["before"] = snappedf(before.get(id, 0.1), 0.000000001)
		entry["after"] = snappedf(clampf(entry.baseline + entry.requested, 0.0, 1.5), 0.000000001)
		entry["applied"] = snappedf(entry.after - entry.baseline, 0.000000001)
		entry["delta"] = snappedf(entry.after - entry.before, 0.000000001)
		entry["previous"] = old_effects.get(id, {}).get("applied", 0.0)
		effects[id] = entry
		listener.suspicion[id] = entry.after
	var target: String = case_data.conclusion.target
	listener.ledger[case_data.id] = primary_listener.ledger[case_data.id].duplicate(true)
	listener.ledger[case_data.id].effects = effects.duplicate(true)
	listener.ledger[case_data.id].applied = effects[target].applied
	listener.case_memory = primary_listener.case_memory.duplicate(true)
	listener.theories = consequences.theories
	# The headline's original confidence decision remains the reported decision.
	var theory_key: String = target + "|" + case_data.conclusion.at
	if case_data.conclusion.type in ["marked", "demon"]:
		theory_key += "|" + case_data.conclusion.type
	if primary_listener.theories.has(theory_key):
		listener.theories[theory_key] = primary_listener.theories[theory_key].duplicate(true)
	result["effects"] = effects
	var challenges = Support.ReadingChallenges.assess(view, case_data, baseline, Solver.selected(view, signature_case).filter(func(c): return c.id in result.reasoning.considered and c.id not in result.reasoning.private_checks.rejected))
	result["reading_challenges"] = challenges.results
	for challenge in challenges.results:
		result.response += " " + challenge.note
	result["claims"] = consequences.claims
	result["effect_rule"] = consequences.rule
	result.before_suspicion = effects[target].before
	result.after_suspicion = effects[target].after
	result.suspicion_delta = effects[target].delta
	result.calculation.old_case_effect = effects[target].previous
	result.calculation.new_case_effect = effects[target].applied
	result.calculation.rule = consequences.rule
	# Speak about accepted intermediate inferences separately from the headline.
	if not result.repeated:
		if effects[target].get("protection_signal", 0.0) < 0:
			result.response += " The quiet night gives that protection claim some support, though other explanations remain."
		for claim in consequences.claims:
			if claim.conclusion.target != target and claim.conclusion.type == "evil" and claim.status == "entailed_in_attention" and claim.forced_mass > 0:
				result.response += " The reports I granted implicate %s, if sound. That conclusion does not by itself settle %s's alignment." % [Solver.person_name(view, claim.conclusion.target), Solver.person_name(view, target)]
				break
	return result
