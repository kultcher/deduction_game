## Assessing the case's target: the headline assessment, its provisional confidence, the
## spoken response and objections, and what changed since last time (split from
## `workshop/jury.gd`; part of Jury's inheritance chain).
extends "res://workshop/jury_base.gd"

## A bounded listener who looked for no rival explanation ("provisional"), or who
## checked that the attended reports force it ("entailed_in_attention"), takes a
## coherent case on trust: model v5's provisional conviction, scaled by how far they
## trust each source (Support.source_quality) and each reading. Supplied factors still
## move them.
## entailed: the listener checked that the attended reports force the conclusion, so
## with every reading credible they're fully convinced.
static func _provisional(view: Dictionary, conclusion: Dictionary, ev: Dictionary, cards: Array, listener: Dictionary, eval_listener: Dictionary, entailed: bool = false, rivals_tested: int = 0) -> float:
	var ratio: float = Support._direct_ratio(ev.factors.filter(func(f): return not f.get("joint_live", false)), conclusion)
	if cards.is_empty():
		if ev.factors.any(func(f): return f.get("joint_live", false)):
			var shift_val: float = clampf(CaseEval.shift(ev.prior, ev.posterior), -1.0, 1.0)
			return shift_val * (2.0 * ratio / (1.0 + ratio)) if not is_equal_approx(ratio, 1.0) else shift_val
		return (2.0 if Movement.available(view) else 0.16) * (ratio / (1.0 + ratio) - 0.5)
	# Each source is credible with its quality; each of its readings, with that reading's
	# own reliability. Conviction is v5's for however many readings survive (two or
	# more: 0.76, one: 0.3), averaged over the chances.
	var by_source = {}
	for card in cards:
		if not by_source.has(card.source):
			by_source[card.source] = []
		by_source[card.source].append(minf(1.0, (1.0 - CaseEval.reading_error(view, card, eval_listener)) / (1.0 - CaseEval.DEFAULT_ERR)))
	var dist = PackedFloat64Array([1.0])  # chance of n credible readings
	for source in by_source:
		var quality: float = Support.source_quality(listener, source)
		var inner = PackedFloat64Array([1.0])  # given the source is credible
		for r in by_source[source]:
			var grown = PackedFloat64Array()
			grown.resize(inner.size() + 1)
			grown.fill(0.0)
			for n in range(inner.size()):
				grown[n] += inner[n] * (1.0 - r)
				grown[n + 1] += inner[n] * r
			inner = grown
		var next = PackedFloat64Array()
		next.resize(dist.size() + inner.size() - 1)
		next.fill(0.0)
		for a in range(dist.size()):
			next[a] += dist[a] * (1.0 - quality)
			for b in range(inner.size()):
				next[a + b] += dist[a] * quality * inner[b]
		dist = next
	var scale: float = 2.0 * ratio / (1.0 + ratio)
	var single_card_base: float = maxf(0.3, minf(0.76, CaseEval.shift(ev.prior, ev.posterior))) if cards.size() == 1 else 0.3
	var multi_card_base: float = 0.85 if rivals_tested > 3 else 0.76
	var conviction = 0.0
	for n in range(1, dist.size()):
		conviction += dist[n] * (1.0 if entailed and n == cards.size() else minf(0.95, (multi_card_base if n >= 2 else single_card_base) * scale))
	return conviction

## Headline judgment on the CaseEval engine.
static func _assess_target_eval(view: Dictionary, case_data: Dictionary, listener: Dictionary, context: Dictionary = {}) -> Dictionary:
	var span = Profiler.open("headline")
	var original = case_data.duplicate(true)
	case_data = Graph.compile_case(view, case_data)
	var conclusion: Dictionary = case_data.conclusion
	var target: String = conclusion.target
	var before_suspicion: float = listener.suspicion.get(target, 0.1)
	var before_trust: float = listener.trust
	var old: Dictionary = listener.ledger.get(case_data.id, {})
	if not old.is_empty():
		listener.suspicion[old.target] = snappedf(listener.suspicion.get(old.target, 0.1) - old.applied, 0.000000001)
	var previous: Dictionary = listener.case_memory.get(case_data.id, {})
	var signature = _signature(view, case_data)
	var input_key = JSON.stringify(_canonical([signature, listener.get("reasoning_mode", "full"), listener.get("insight", 0.5),
		listener.get("confidence_mode", "scale"), listener.confidence, listener.trust, listener.get("player_credibility", listener.trust),
		listener.npc_trust, listener.suspicion, listener.get("lean", {}), listener.get("committed_requested", {}),
		listener.get("per_card_source_trust", false), listener.reading_reliability, listener.knowledge]))
	var repeated: bool = previous.get("input_key", "") == input_key
	var knowledge: Dictionary = listener.knowledge
	var full_case = case_data.duplicate(true)
	for id in knowledge.get("own_reports", []):
		if id not in full_case.cards:
			full_case.cards.append(id)
	# Live belief/attention/action never read the exhaustive minimal-conflict list.
	# Keep it available to the explicit diagnostic UI, out of every receipt refresh.
	var assessment = Solver.analyze(view, full_case, knowledge, false)
	var reasoning = Support.explain(view, original, listener)
	var bounded: bool = listener.get("reasoning_mode", "full") == "bounded"
	var shared: Dictionary = {} if bounded else Solver.analyze(view, case_data, {}, false)
	if bounded:
		var considered_facts: Array = reasoning.considered.map(func(id): return Solver.semantic_key(Solver.card_by_id(view, id)))
		considered_facts.sort()
		input_key += JSON.stringify([considered_facts, reasoning.connections])
		repeated = previous.get("input_key", "") == input_key
	var theory = Theory.prepare(view, case_data, listener, reasoning, input_key)
	var attention = Reasoner.prepare(view, original, listener)
	var scoped = _eval_case(view, case_data, attention, listener)
	var challenges = Support.ReadingChallenges.assess(view, attention.case, listener, Solver.selected(view, attention.case).filter(func(c): return c.id not in attention.private_checks.rejected))
	var eval_listener = _eval_listener(listener, knowledge.get("own_reports", []), challenges, attention)
	eval_listener["theory_bias"] = theory.bias
	var ev = _case_eval(view, scoped, eval_listener)
	var agreement: float = clampf(CaseEval.shift(ev.prior, ev.posterior), -1.0, 1.0)
	var contributing: Array = Solver.selected(view, scoped).filter(func(c): return Solver.tabled(c))
	if bounded and reasoning.status in ["provisional", "entailed_in_attention"] and ev.consistent and conclusion.type in ["evil", "good", "suspicious", "marked", "demon"]:
		agreement = clampf(_provisional(view, conclusion, ev, contributing, listener, eval_listener, reasoning.status == "entailed_in_attention", int(reasoning.get("rivals_tested", 0))), -1.0, 1.0)
	var pattern = _pattern(view, case_data, listener)
	if bounded:
		# Outings count only if the listener attended to them.
		var attended_case: Dictionary = attention.case.duplicate(true)
		attended_case.cards = attended_case.cards.filter(func(id): return id not in reasoning.private_checks.rejected)
		pattern = _pattern(view, attended_case, listener)
	var paths: Array = scoped.cards.filter(func(id): return Solver.tabled(Solver.card_by_id(view, id)))
	var best = {"weight": agreement, "agreement": agreement, "quality": 1.0, "cards": paths, "kind": "reading"}
	if conclusion.type == "suspicious" and pattern.weight > best.weight:
		best = pattern
	# The player's chosen answers and positions are a theory: if the conclusion follows
	# only once they're granted, say so. They never add evidence.
	if best.kind == "reading" and best.agreement < 0.6 and conclusion.type != "suspicious":
		var positions: Dictionary = case_data.positions.duplicate(true)
		positions.erase(target)
		var answers: Dictionary = case_data.answers.duplicate(true)
		if not positions.is_empty() or not answers.is_empty() or not case_data.get("temporal_positions", []).is_empty():
			var chosen = Solver.solve(view, Solver.selected(view, full_case).filter(func(c): return c.id not in reasoning.private_checks.rejected), positions, answers, knowledge, conclusion.at, case_data.get("temporal_positions", []))
			if not chosen.worlds.is_empty() and chosen.worlds.all(func(w): return Solver.holds(view, w, conclusion)):
				best.kind = "conditional"
	var conflict = assessment.status == "conflicting" or not ev.consistent
	if reasoning.private_checks.fatal or ev.impossible:
		best.weight = 0.0
		best.agreement = 0.0
	var player_factor: float = 0.5 + listener.trust
	var confidence_factor: float = 1.0 if listener.get("confidence_mode", "scale") == "persistence" else 1.4 - 0.8 * listener.confidence
	var strength: float = best.weight * player_factor * confidence_factor
	var coefficient: float = Tuning.Workshop.CONCLUSION_COEFFS.get(conclusion.type, 0.0)
	var effect: float = strength * coefficient
	var baseline: float = listener.suspicion.get(target, 0.1)
	listener.suspicion[target] = snappedf(clampf(baseline + effect, 0.0, 1.5), 0.000000001)
	var applied: float = snappedf(listener.suspicion[target] - baseline, 0.000000001)
	listener.ledger[case_data.id] = {"target": target, "applied": applied, "cards": best.cards.duplicate(), "version": case_data.version,
		"conclusion": conclusion.duplicate(true), "signature": signature, "report_acceptance": ev.acceptance.duplicate(true)}
	var changes = _changes(view, previous.get("case", {}), case_data)
	listener.case_memory[case_data.id] = {"signature": signature, "input_key": input_key, "version": case_data.version, "cards": case_data.cards.duplicate(), "strength": strength, "case": case_data.duplicate(true)}
	var objection: String = _bounded_objection(reasoning) if bounded else _objection(view, case_data, listener, shared, assessment, best, pattern)
	var stance = "accept" if best.agreement >= Tuning.Workshop.STANCE_ACCEPT else ("partial" if best.agreement >= Tuning.Workshop.STANCE_PARTIAL else "reject")
	var response = _eval_response(view, case_data, best, stance, ev, conflict, repeated)
	if bounded:
		# What a bounded listener says reflects their own search, never the referee's.
		if reasoning.private_checks.fatal:
			response = reasoning.private_checks.objections[0]
		elif best.kind == "pattern" and best.weight > 0:
			response = "That gives me a reason to be suspicious, though it does not establish evil."
		elif best.kind == "conditional":
			response = "That follows if I grant your extra choices. You still need to establish those choices."
		elif best.weight < 0:
			response = "The evidence I considered weighs against this conclusion; my search was limited."
		elif not reasoning.support.is_empty() and reasoning.status == "provisional":
			if reasoning.get("rivals_tested", 0) > 3:
				response = "Your explanation fits what I considered, and none of the alternatives I checked held up." if stance == "accept" else "I found your explanation coherent, though I am not yet convinced by its support."
			else:
				response = "Your explanation fits what I considered. I am provisionally persuaded, but I have not checked another explanation." if stance == "accept" else "I found your explanation coherent, but I am not convinced by its support. I have not checked another explanation."
		elif reasoning.status == "rival_found":
			var alternative = Solver.describe_world(view, reasoning.rival, conclusion.at)
			var marked_s2: String = ("; %s Marked" % Solver.person_name(view, alternative.marked)) if str(alternative.get("marked", "")) != "" else ""
			response = "I checked another explanation and it also fits: %s evil%s." % [", ".join(PackedStringArray(alternative.evil.map(func(id): return Solver.person_name(view, id)))), marked_s2]
			if alternative.has("demon"):
				var d_alive2: bool = preload("res://workshop/live_history.gd").alive_at_night(view, str(alternative.demon), maxi(0, int(view.get("day", 1))))
				response += (" In that explanation, %s is the Demon." if d_alive2 else " In that explanation, %s was the starting Demon.") % Solver.person_name(view, alternative.demon)
			if stance == "accept":
				response += accept_persuasion_tail("" if ev.movement.is_empty() else _movement_trace_kind(view, _cards_by_ids(view, reasoning.get("considered", case_data.get("cards", [])))))
		elif reasoning.status == "entailed_in_attention":
			response = "The reports I considered force this if they are accurate."
		elif reasoning.status == "inconsistent":
			response = "Those reports can't all be right together, so I'm weighing which of them to doubt." if best.weight > 0 else "The accounts I considered conflict with each other, and do not establish that conclusion."
		elif reasoning.status == "counterexample_found" and reasoning.get("support_exhausted", false):
			response = "The reports I considered point away from that conclusion."
		elif reasoning.status != "provisional":
			response = "I could not follow your explanation through within what I considered. That does not prove it wrong."
		var ignored_presented: bool = reasoning.ignored.any(func(id): return id in listener.knowledge.get("presented_reports", reasoning.ignored))
		if ignored_presented or not reasoning.ignored_lines.is_empty():
			response += " I did not combine all the evidence in this case."
		if ev.movement.any(func(label): return label.begins_with("Challenged home alibi")):
			response += " The linked observation challenges the home alibi; it does not by itself prove evil."
		if repeated:
			response = "That is the same case; I made the same checks. Repeating it adds no new reason."
	var target_prefix: String = (Solver.person_name(view, target) + "'s ") if target != "" else ""
	for note in ev.movement:
		if note.begins_with("Seen elsewhere:") or note.begins_with("Scattered sightings:"):
			if target_prefix == "" or note.contains(": " + target_prefix):
				response += " " + note
	if not reasoning.private_checks.objections.is_empty():
		objection = " ".join(PackedStringArray(reasoning.private_checks.objections))
	if theory.mode == "persistence" and not repeated:
		response += " " + theory.note
	if not previous.is_empty() and not repeated and not changes.is_empty():
		response += " " + " ".join(PackedStringArray(changes))
	if not case_data.get("faults", {}).is_empty():
		response += " Your explanation needs impairment in the selected interval. That remains a hypothesis; readings outside it keep their own support."
	Profiler.close(span)
	return {"listener": listener.id, "name": listener.name, "version": case_data.version, "stance": stance,
		"agreement": best.agreement, "quality": best.quality, "strength": strength, "path": best.cards,
		"path_kind": best.kind, "repeated": repeated, "response": response, "objection": objection, "changes": changes,
		"assessment": assessment,
		"reasoning": reasoning, "theory": theory, "case_eval": ev,
		"before_suspicion": before_suspicion, "after_suspicion": listener.suspicion[target], "suspicion_delta": listener.suspicion[target] - before_suspicion,
		"before_trust": before_trust, "after_trust": listener.trust, "trust_delta": 0.0,
		"calculation": {"agreement": best.agreement, "premise_quality": best.quality, "player_factor": player_factor,
			"confidence_factor": confidence_factor, "coefficient": coefficient, "old_case_effect": old.get("applied", 0.0), "new_case_effect": applied,
			"venue": context.get("venue", "private"), "prior": ev.prior, "posterior": ev.posterior,
			"rule": "Replace this case's prior effect; never add it again. Trust is held fixed for controlled comparisons."}}

## What the listener says about the headline, from how far the case moved them.
static func _eval_response(view: Dictionary, case_data: Dictionary, best: Dictionary, stance: String, ev: Dictionary, conflict: bool, repeated: bool) -> String:
	var conclusion: Dictionary = case_data.conclusion
	if repeated:
		return "That is the same case. Repeating it adds no new reason."
	if best.kind == "pattern" and best.weight > 0:
		return "That gives me a reason to be suspicious, though it does not establish evil."
	var response = ""
	if best.kind == "conditional":
		response = "That follows if I grant your extra choices. You still need to establish those choices."
	elif ev.impossible:
		response = "Your selected explanation does not fit what I know. The underlying reports can still change my assessments."
	elif conflict:
		response = "Those reports can't all be right together, so I'm weighing which of them to doubt."
	elif stance == "accept":
		response = "Taken together, those reports convince me." if ev.posterior >= 0.9 else "Those reports convince me, though another explanation is still possible."
	elif stance == "partial":
		response = "That moves me, but the reports also allow another explanation."
	elif best.agreement <= -0.2:
		response = "The supplied evidence weighs against that conclusion."
	elif best.agreement > 0.05:
		response = "I can see that possibility, but it doesn't settle much for me."
	else:
		response = "Those reports don't change my view of that."
	if stance != "accept" and not ev.rivals.is_empty():
		var rival: Dictionary = ev.rivals[0]
		if rival.shift > 0.2 and rival.posterior > 0.5:
			response += " If anything, it points me toward %s." % Solver.person_name(view, rival.id)
	if ev.movement.any(func(label): return label.begins_with("Movement / trace")):
		response += " " + _movement_trace_tail(view, _cards_by_ids(view, case_data.get("cards", [])))
	elif ev.movement.any(func(label): return label.begins_with("Challenged home alibi")):
		response += " If the linked observation is accurate, the home alibi is false. That is circumstantial evidence, not proof of deliberate deception or evil."
	elif not ev.movement.is_empty():
		response += " The supplied test factor changes which remaining explanation I favor; it does not prove it."
	return response

static func _cards_by_ids(view: Dictionary, ids: Array) -> Array:
	return view.get("cards", []).filter(func(c): return c.get("id", "") in ids)

const ACCEPT_PERSUASION_PREFIX = " Even so, "

static func accept_persuasion_tail(kind: String) -> String:
	if kind == "":
		return ACCEPT_PERSUASION_PREFIX + "the evidence favors your explanation."
	return ACCEPT_PERSUASION_PREFIX + ("the %s evidence makes your explanation more convincing. This is persuasion, not a proof that the alternative is impossible." % kind)

static func strip_accept_persuasion_tail(text: String) -> String:
	var out: String = text
	for kind in ["", "movement", "trace", "movement and trace"]:
		out = out.replace(accept_persuasion_tail(kind), "")
	return out.strip_edges()

static func _movement_trace_kind(view: Dictionary, cards: Array) -> String:
	# Only what the case itself cites: scene traces assessed elsewhere on the board are not
	# "the trace evidence" of a case that never mentions one.
	var has_trace: bool = cards.any(func(c): return not c.get("quoted", false) and c.get("kind", "") == "trace")
	var has_move: bool = cards.any(func(c): return not c.get("quoted", false) and (c.get("kind", "") in ["sighting", "alibi", "coverage", "evening"] or Movement.Live.is_night_refusal(c) or (c.get("kind", "") == "report" and c.get("role", "") in ["nightwatch", "wakeman", "warden", "lamplighter", "veteran", "medium"])))
	if has_trace and has_move:
		return "movement and trace"
	if has_trace:
		return "trace"
	return "movement"

static func _movement_trace_tail(view: Dictionary, cards: Array) -> String:
	match _movement_trace_kind(view, cards):
		"trace":
			return "The crime-scene traces change which explanation I favor. Unknown habits and eligible passers remain alternatives; this is circumstantial evidence."
		"movement":
			return "The routes and observation coverage change which explanation I favor. Lawful activity and unrecorded outings remain alternatives; this is circumstantial evidence."
		_:
			return "The routes, observation coverage and traces change which explanation I favor. Lawful activity and eligible passers remain alternatives; this is circumstantial evidence."

static func _bounded_objection(reasoning: Dictionary) -> String:
	# Spoken objections use only this search, never the referee's alternative.
	var result: String = {"provisional": "I have not established that this is the only explanation.",
		"rival_found": "Both explanations fit the reports I granted for this comparison.",
		"entailed_in_attention": "This follows within the reports I considered, if they are accurate.",
		"inconsistent": "The accounts I checked cannot all be accurate together.",
		"counterexample_found": "I checked an alternative, but did not establish your proposed explanation.",
		"unresolved": "I could not make all the pieces fit, but I may be missing something."}.get(reasoning.status, "")
	if not reasoning.doubted.is_empty():
		result += " I still doubt these reports: " + ", ".join(PackedStringArray(reasoning.doubted)) + "."
	return result

static func _objection(view: Dictionary, case_data: Dictionary, listener: Dictionary, shared: Dictionary, assessment: Dictionary, best: Dictionary, pattern: Dictionary) -> String:
	if best.kind == "pattern" and best.weight > 0:
		if not pattern.alibi_conflicts.is_empty():
			return "The outing conflicts with the home alibi. Someone's account is wrong; that adds suspicion but does not identify evil."
		return "These are %d distinct outings. A credible night gift can explain an outing; seeing someone twice on one night is one incident." % pattern.incidents
	if assessment.status == "conflicting":
		if not assessment.errors.is_empty():
			return assessment.errors[0]
		if shared.status != "conflicting":
			return "That conflicts with my own gift or my knowledge that I am good."
		return "The asserted reports, answers or home alibis cannot all hold together. Remove or challenge a premise."
	if best.kind == "conditional":
		return "Your selected people narrow the world; choosing an answer does not establish it."
	if best.quality < 0.45 and not best.cards.is_empty():
		var weakest = ""
		var lowest = 2.0
		for id in best.cards:
			var q = _quality(view, [id], listener)
			if q < lowest:
				lowest = q
				weakest = id
		return "I am least convinced by %s's report (%s); its source and health assumptions still matter." % [Solver.person_name(view, Solver.card_by_id(view, weakest).source), weakest]
	if not assessment.alternative.is_empty() and assessment.entailment == "possible":
		var a: Dictionary = assessment.alternative
		if a.has("demon"):
			return "An alternative still fits with %s as the Demon; the other evil residents could be minions." % Solver.person_name(view, a.demon)
		return "An alternative still fits: %s evil; %s Marked." % [", ".join(PackedStringArray(a.evil.map(func(id): return Solver.person_name(view, id)))), Solver.person_name(view, a.marked)]
	if assessment.entailment == "unsupported":
		return "The accepted reports exclude that conclusion."
	return "This depends on the named sources being honest, holding their claimed gifts and being healthy at the reported times."

static func _changes(view: Dictionary, previous: Dictionary, current: Dictionary) -> Array:
	var changes: Array = []
	if previous.is_empty():
		return changes
	for id in current.cards:
		if id not in previous.cards:
			var card = Solver.card_by_id(view, id)
			changes.append("You added %s's %s." % [Solver.person_name(view, card.source), card.get("role", card.kind)])
	for id in previous.cards:
		if id not in current.cards:
			var card = Solver.card_by_id(view, id)
			if card.is_empty():
				changes.append("You removed a previously cited report.")
			else:
				changes.append("You removed %s's %s." % [Solver.person_name(view, card.source), card.get("role", card.kind)])
	if previous.positions != current.positions:
		changes.append("You changed the assumed alignments or Marked identity.")
	if previous.answers != current.answers:
		changes.append("You changed the answers on your cards.")
	if previous.reasons != current.reasons:
		changes.append("You changed the explanations for the outings.")
	if previous.conclusion != current.conclusion:
		changes.append("You changed the conclusion.")
	return changes
