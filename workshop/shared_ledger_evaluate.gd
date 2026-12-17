## Evaluating a prepared plan: evaluate and evaluate_question, the doubt-adjusted plan and
## its evaluation, and the last-run captures (split from `workshop/shared_ledger.gd`; part of
## SharedLedger's inheritance chain).
extends "res://workshop/shared_ledger_facts.gd"

## Inputs for deferred reason attribution from the most recent evaluate() call.
static var last_reason_ctx: Dictionary = {}
## The doubt-adjusted view and listener the last belief refresh started weighing with
## (_doubt_adjusted), kept only while `keep_adjusted` is set: for WorkshopOwnership's
## self-doubt to weigh a good NPC's own readings the same way without copying the whole plan
## again. {} when the last evaluate returned early.
static var last_adjusted: Dictionary = {}
static var keep_adjusted: bool = false

## honest_doubt: SourceDoubt.derive's "honest" map, for the role check (empty: none).
## dishonest_doubt: its "dishonest" map (doubt a teller is dishonest), for unnamed accounts;
## null: inferred from source_doubt less honest_doubt.
static func evaluate(plan: Dictionary, suspicion: Dictionary, source_doubt: Dictionary = {}, sighting_doubt: Dictionary = {}, honest_doubt: Dictionary = {}, dishonest_doubt = null) -> Dictionary:
	if not SolverBackend.profiling_enabled:
		return _evaluate_impl(plan, suspicion, source_doubt, sighting_doubt, honest_doubt, dishonest_doubt)
	var _st: int = SolverBackend.begin_stage("outer_prep")
	var _res: Dictionary = _evaluate_impl(plan, suspicion, source_doubt, sighting_doubt, honest_doubt, dishonest_doubt)
	SolverBackend.end_stage(_st)
	return _res

static func _evaluate_impl(plan: Dictionary, suspicion: Dictionary, source_doubt: Dictionary = {}, sighting_doubt: Dictionary = {}, honest_doubt: Dictionary = {}, dishonest_doubt = null) -> Dictionary:
	if not plan.ready:
		return {}
	if plan.empty:
		return {"effects": {}}
	var prepared: Dictionary = _doubt_adjusted(plan, suspicion, source_doubt, sighting_doubt, honest_doubt, dishonest_doubt)
	# Its listener before the evaluation updates it (the view isn't changed).
	if keep_adjusted:
		last_adjusted = {"view": prepared.view, "listener": prepared.listener.duplicate(true)}
	# No headline: the union only asks how every suspicion moves (Jury.refresh).
	return _evaluate_adjusted(plan, prepared, suspicion)

## One question (`conclusion`, e.g. a secret) asked of the listener's own evidence the way
## the belief refresh weighs it: the same doubt-adjusted cards, through the same attention
## and challenge machinery (Jury), not the raw prepared plan. Returns CaseEval's result
## ({prior, posterior, impossible, ...}), or {} when the plan isn't ready.
static func evaluate_question(plan: Dictionary, suspicion: Dictionary, source_doubt: Dictionary, sighting_doubt: Dictionary, conclusion: Dictionary, honest_doubt: Dictionary = {}, dishonest_doubt = null) -> Dictionary:
	if not plan.get("ready", false) or plan.get("empty", false):
		return {}
	var prepared: Dictionary = _doubt_adjusted(plan, suspicion, source_doubt, sighting_doubt, honest_doubt, dishonest_doubt)
	var question: Dictionary = prepared.case.duplicate(true)
	question.conclusion = conclusion.duplicate(true)
	var res: Dictionary = Jury.evaluate(prepared.view, question, prepared.listener, {"headline_only": true})
	return res.get("case_eval", {})

## The plan's prepared view and listener with source and sighting doubt applied.
static func _doubt_adjusted(plan: Dictionary, suspicion: Dictionary, source_doubt: Dictionary, sighting_doubt: Dictionary, honest_doubt: Dictionary = {}, dishonest_doubt = null) -> Dictionary:
	var eff_sighting_doubt: Dictionary = sighting_doubt if not sighting_doubt.is_empty() else source_doubt
	var prev_doubt: Dictionary = plan.input.listener.get("source_doubt", plan.input.listener.get("discounted", {}))
	var prepared: Dictionary = plan.prepared.duplicate(true)
	prepared.listener.suspicion = suspicion.duplicate(true)
	# The listener's honest doubt about each reading itself (honest_doubt: SourceDoubt's
	# "honest" map, by the reading's night or its source in general), which the role check
	# reads (CaseEval._doubted_role_fits). Caught lies, lying arguments and challenges, and
	# trust in the teller aren't in it: the role check already lets an evil teller lie in the
	# worlds where they are evil.
	var honest: Dictionary = {}
	prepared.listener["reading_doubt"] = honest
	var route_of: Dictionary = {}
	var source_of: Dictionary = {}
	prepared.listener["reading_route"] = route_of
	prepared.listener["reading_source_doubt"] = source_of
	for card in prepared.view.cards:
		if card.get("known_lie", false):
			continue # heard at full weight whatever its teller's doubt (lied_about_me)
		if card.get("testimony_only", false):
			# The teller's account is not a gift that poison can break, so a night's gift doubt
			# doesn't touch it (#599). A teller discredited outright (":*": caught lying, proved
			# evil, converted) is: its account counts for nothing it can't stand on (Beadle's
			# hidden sources, Nov 28).
			# Only the doubt that the teller is dishonest: an honest-error doubt on all its nights
			# (its own gift turned, a misled or unreliable argument: the "honest" map) says
			# nothing of someone else's account it passes on (Codex on #607).
			# derive keeps the dishonest share apart (its "dishonest" map: a caught lie stays even
			# under a stronger honest doubt, Codex on #607); without it, the doubt above the honest.
			var t_key: String = str(card.source) + ":*"
			var t_now: float = 0.0
			if dishonest_doubt is Dictionary:
				t_now = clampf(float(dishonest_doubt.get(t_key, 0.0)), 0.0, 1.0)
			else:
				t_now = clampf(float(source_doubt.get(t_key, 0.0)), 0.0, 1.0)
				if card.kind == "sighting":
					t_now = maxf(t_now, clampf(float(eff_sighting_doubt.get(t_key, 0.0)), 0.0, 1.0))
				if float(honest_doubt.get(t_key, 0.0)) >= t_now - 1e-9:
					t_now = 0.0
			if card.kind != "report":
				# A passed-on sighting, meeting or evening account (LiveAssessment.activity_card)
				# is weighed through its hearing weight (DayPresence, the evening model, the
				# night movement model; Codex on #607). A private one has none of its own (1.0);
				# a discredited teller's still falls with it (Beadle's hidden sources).
				card["hearing_weight"] = clampf(float(card.get("hearing_weight", 1.0)) * (1.0 - t_now), 0.0, 1.0)
			if prepared.listener.reading_reliability.has(card.id):
				# The prepared reliability carries no teller doubt (the route cap and the relay
				# weight only, combined by min in prepare), so it's applied here once (Codex, #607).
				prepared.listener.reading_reliability[card.id] = clampf(float(prepared.listener.reading_reliability[card.id]) * (1.0 - t_now), 0.0, 1.0)
			continue
		if card.has("relay_source"):
			prepared.listener.reading_reliability[card.accuracy_origin] = 1.0 - maxf(float(source_doubt.get("%s:%d" % [card.source, card.observed_at.day], 0.0)), float(source_doubt.get(card.source + ":*", 0.0)))
			var night_doubt: float = SourceDoubt.lookup(honest_doubt, str(card.source), int(card.observed_at.day))
			if night_doubt > 0.0:
				honest[card.id] = night_doubt
			var relay_source: String = card.relay_source
			var relay_day: int = card.relay_observed_at.day
			var relay_before: float = maxf(float(prev_doubt.get("%s:%d" % [relay_source, relay_day], 0.0)), float(prev_doubt.get(relay_source + ":*", 0.0)))
			var relay_after: float = maxf(float(source_doubt.get("%s:%d" % [relay_source, relay_day], 0.0)), float(source_doubt.get(relay_source + ":*", 0.0)))
			prepared.listener.reading_reliability[card.id] = prepared.listener.reading_reliability[card.id] * (1.0 - relay_after) / (1.0 - relay_before) if relay_before < 1.0 else 0.0
			continue
		if card.has("route_origin"):
			prepared.listener.reading_reliability[card.accuracy_origin] = 1.0 - maxf(float(source_doubt.get("%s:%d" % [card.source, card.observed_at.day], 0.0)), float(source_doubt.get(card.source + ":*", 0.0)))
			var night_doubt: float = SourceDoubt.lookup(honest_doubt, str(card.source), int(card.observed_at.day))
			if night_doubt > 0.0:
				honest[card.id] = night_doubt
			continue
		if card.kind == "sighting" and card.source not in ["", prepared.listener.id, "player", "evidence", "town"] and card.has("hearing_weight"):
			var s_now: float = maxf(float(eff_sighting_doubt.get("%s:%d" % [card.source, card.observed_at.day], 0.0)), float(eff_sighting_doubt.get(card.source + ":*", 0.0)))
			if card.has("base_hearing_weight"):
				card["hearing_weight"] = clampf(float(card.base_hearing_weight) * (1.0 - s_now), 0.0, 1.0)
			else:
				var s_prev: float = maxf(float(prev_doubt.get("%s:%d" % [card.source, card.observed_at.day], 0.0)), float(prev_doubt.get(card.source + ":*", 0.0)))
				var base_hw: float = float(card.hearing_weight) / (1.0 - s_prev) if s_prev < 1.0 else 0.0
				card["hearing_weight"] = clampf(base_hw * (1.0 - s_now), 0.0, 1.0)
			continue
		if card.kind != "report":
			continue # Impairment does not invalidate ordinary testimony/role claims.
		var doubt = maxf(float(source_doubt.get("%s:%d" % [card.source, card.observed_at.day], 0.0)), float(source_doubt.get(card.source + ":*", 0.0)))
		var honest_night: float = SourceDoubt.lookup(honest_doubt, str(card.source), int(card.observed_at.day))
		if honest_night > 0.0:
			honest[card.id] = honest_night
		# Keep hearing-route discount, replacing only the stale interval reliability.
		var previous = maxf(float(prev_doubt.get("%s:%d" % [card.source, card.observed_at.day], 0.0)), float(prev_doubt.get(card.source + ":*", 0.0)))
		var route_weight = prepared.listener.reading_reliability[card.id] / (1.0 - previous) if previous < 1.0 else 0.0
		prepared.listener.reading_reliability[card.id] = route_weight * (1.0 - doubt)
		# The two kept apart for CaseEval._with_reading_doubt: the route is how the reading was
		# heard, the source doubt what the listener holds against its teller.
		route_of[card.id] = route_weight
		source_of[card.id] = doubt
	return prepared

static func _evaluate_adjusted(plan: Dictionary, prepared: Dictionary, suspicion: Dictionary) -> Dictionary:
	var result = Jury.refresh(prepared.view, prepared.case, prepared.listener)
	var public_good: Array = preload("res://workshop/public_evidence.gd").known_good(plan.input.public_events, plan.input.people.map(func(p): return p.id))
	if prepared.view.get("chronology", {}).has("curse"):
		var curse: Dictionary = prepared.view.chronology.curse
		var active: bool = TimeModel.tick(plan.input.now) < curse.until
		var proofs: Array = preload("res://workshop/public_evidence.gd").martyr_receipts(plan.input.public_events, plan.input.people.map(func(p): return p.id))
		public_good = public_good.filter(func(person): return not active or person not in curse.yes_voters or proofs.any(func(proof): return person in proof.subjects and TimeModel.tick(proof.observed_at) >= curse.from))
	if not public_good.is_empty():
		result["public_good"] = public_good
	# A witnessed proof replaces its old native clear exactly. It is not another
	# capped .45 inference; the complete independent baseline stays retractable.
	for person in public_good:
		if person == prepared.listener.id or not result.effects.has(person):
			continue
		var effect: Dictionary = result.effects[person]
		effect.requested = -float(suspicion.get(person, 0.0))
		effect.after = 0.0
		effect.applied = effect.requested
		effect.delta = -effect.before
		effect.route = "public_fact"
		effect.posterior = 0.0
		effect.evil_agreement = 0.0
		effect.good_agreement = 1.0
	if prepared.listener.get("confidence_mode") == "persistence":
		# Registration is a separate theory, never an asserted identity or another
		# suspicion award. Retain questions already considered as evidence changes.
		prepared.listener.suspicion = suspicion.duplicate(true)
		var attention = Reasoner.prepare(prepared.view, prepared.case, prepared.listener)
		var targets: Array = plan.get("marked_questions", []).duplicate()
		var fact_key: Array = plan.facts.duplicate()
		fact_key.sort()
		for key in prepared.listener.theories:
			if key.ends_with("|marked") and key.get_slice("|", 0) not in targets:
				targets.append(key.get_slice("|", 0))
		for target in targets:
			var question: Dictionary = attention.case.duplicate(true)
			question.conclusion = {"type": "marked", "target": target, "at": prepared.case.conclusion.at}
			var scoped = attention.duplicate(true)
			scoped.case = question
			var reasoning = Support.explain(prepared.view, question, prepared.listener, scoped)
			var key = JSON.stringify(Evidence.canonical([fact_key, suspicion, prepared.listener.npc_trust,
				prepared.listener.reading_reliability, prepared.listener.knowledge, prepared.listener.insight,
				prepared.listener.confidence, target, reasoning.considered]))
			Theory.prepare(prepared.view, question, prepared.listener, reasoning, key)
	# Deferred reason attribution (purge 2a): the inputs go to a side slot, not the result,
	# so results stay comparable values. The caller reads it straight after evaluate().
	result["reasons"] = {}
	last_reason_ctx = {"inputs": result.get("reason_inputs", []), "owners": plan.get("owners", {}), "public_good": public_good}
	result.erase("reason_inputs")
	result["theories"] = prepared.listener.theories.duplicate(true)
	# Listener-mean-centered execution priority: bystanders at or below the listener's
	# live average receive 0.0, while joint-world standouts above listener_mean (plus at
	# most two non-tied top standouts clearing listener_mean + TOP_MARGIN) gain priority.
	var self_id: String = str(prepared.listener.get("id", ""))
	var people_list: Array = plan.get("input", {}).get("people", prepared.view.get("people", []))
	var alive_other_ids: Dictionary = {}
	for p in people_list:
		var pid: String = str(p.get("id", ""))
		if pid != "" and pid != self_id and bool(p.get("alive", true)):
			alive_other_ids[pid] = true
	result["action"] = priority_for(result.effects, alive_other_ids)
	return result


static func priority_for(effects: Dictionary, alive_other_ids: Dictionary) -> Dictionary:
	var raw_posteriors = {}
	var sum_post: float = 0.0
	var count_post: int = 0
	for person in effects:
		var effect: Dictionary = effects[person]
		if effect.has("posterior"):
			var post_v: float = clampf(float(effect.posterior), 0.0, 1.0)
			raw_posteriors[person] = post_v
			if alive_other_ids.has(person):
				sum_post += post_v
				count_post += 1
	var listener_mean: float = sum_post / float(maxi(1, count_post))
	var top_margin: float = Tuning.Workshop.EXECUTION_PRIORITY_TOP_MARGIN
	var top_bonus: float = Tuning.Workshop.EXECUTION_PRIORITY_TOP_BONUS
	var qualifying_posts: Array = []
	for person in raw_posteriors:
		if alive_other_ids.has(person) and float(raw_posteriors[person]) >= listener_mean + top_margin:
			qualifying_posts.append(float(raw_posteriors[person]))
	qualifying_posts.sort()
	qualifying_posts.reverse()
	var bonus_floor: float = INF
	if not qualifying_posts.is_empty():
		var second_cut: float = float(qualifying_posts[mini(1, qualifying_posts.size() - 1)])
		var at_or_above: int = qualifying_posts.filter(func(v): return float(v) >= second_cut - 1e-6).size()
		bonus_floor = second_cut - 1e-6 if at_or_above <= 2 else second_cut + 1e-6
	var priorities = {}
	for person in raw_posteriors:
		var post_v: float = float(raw_posteriors[person])
		if not alive_other_ids.has(person) or post_v <= listener_mean + 1e-6:
			priorities[person] = 0.0
		else:
			var tb: float = top_bonus if post_v >= bonus_floor else 0.0
			priorities[person] = clampf((post_v - listener_mean) + tb, 0.0, 1.0)
	return {
		"execution_priority": priorities,
		"listener_mean": listener_mean,
		"raw_posterior": raw_posteriors,
		"basis": "listener_mean_centered",
		"tuned": true,
	}
