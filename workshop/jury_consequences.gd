## The case's consequences for the listener's ledger: directional confidence, the
## consequence evaluation and each root claim's evaluation (split from `workshop/jury.gd`;
## part of Jury's inheritance chain).
extends "res://workshop/jury_target.gd"

static func _directional(confidence: float, step: float, lean: float, persistence: bool) -> float:
	if persistence or absf(lean) < Tuning.Workshop.LEAN_MIN:
		return 1.0 if not persistence else confidence
	return confidence if (step > 0.0) != (lean > 0.0) else 1.0

## Effects on everyone from one CaseEval pass over the same attended evidence, plus the
## intermediate claims.
## headline is {} for a belief refresh: no person is special, and refresh skips the
## intermediate claims and link diagnostics (they only explain a presented case).
static func _consequences_eval(view: Dictionary, value: Dictionary, baseline: Dictionary, headline: Dictionary, common_key: String, only: Array = [], refresh: bool = false) -> Dictionary:
	var span = Profiler.open("consequences")
	var attention = Reasoner.prepare(view, value, baseline)
	var compiled = Graph.compile_case(view, value)
	var scoped = _eval_case(view, compiled, attention, baseline)
	var attended: Array = Solver.selected(view, attention.case).filter(func(c): return c.id not in attention.private_checks.rejected)
	# Source trust reads everything the listener holds, not just what this run
	# attends to, so re-presenting held evidence (which shifts attention) can't move them.
	var held: Array = Solver.selected(view, value).filter(func(c): return c.id not in attention.private_checks.rejected)
	var challenged = Support.ReadingChallenges.assess(view, attention.case, baseline, attended)
	# The connections model believes from every held card (purge phase 6b, Michael Nov 17):
	# on its refresh, the quiet-night protection signal, the circumstantial pattern, the floor
	# of a challenge made outside any case and the direct checks read the held cards, not just
	# the attended ones. Attention still picks what is cited (`challenged` and `attended` stay
	# for reasons).
	var believe_held: bool = refresh
	var belief_case: Dictionary = attention.case
	var belief_cards: Array = attended
	var floor_challenges: Dictionary = challenged
	if believe_held:
		belief_case = attention.case.duplicate(true)
		belief_case.cards = held.map(func(c): return c.id)
		belief_cards = held
		floor_challenges = Support.ReadingChallenges.assess(view, belief_case, baseline, belief_cards)
	var self_doubt_floors: Array = Support.ReadingChallenges.self_doubt_floors(view, belief_case, baseline, belief_cards)
	var eval_listener = _eval_listener(baseline, baseline.knowledge.get("own_reports", []), challenged, attention)
	# The connections model (workshop/connections.gd): on a belief refresh every held card
	# counts at the value it has alone, whatever attention picked, and the chances it gives
	# replace this pass's. Attention still decides what can be cited.
	var connections: Dictionary = {}
	var ev: Dictionary = {}
	var cx_args: Dictionary = {}
	if refresh:
		# A stored case weighs what its presenter does, so the model's listener also carries
		# the listener's trust in the Demonologist.
		var weigher: Dictionary = _eval_listener(baseline, baseline.knowledge.get("own_reports", []))
		weigher["trust"] = baseline.get("trust", 0.5)
		weigher["insight"] = baseline.get("insight", 0.5)  # the core's joining bar (Connections.join_bar)
		weigher["withheld"] = baseline.get("withheld", [])  # refusals it saw (Connections.withheld)
		weigher["spared"] = baseline.get("spared", [])  # the Demon's kill nights (Connections.spared)
		weigher["recency"] = baseline.get("recency", {})  # card ages, for attention (Connections.attention)
		if baseline.has("player_credibility"):
			weigher["player_credibility"] = baseline.player_credibility
		connections = Connections.refresh(view, value, weigher, held.map(func(c): return c.id), baseline.get("connections", {}))
		if baseline.get("connections", {}).has("plots"):
			connections = load("res://workshop/plots.gd").apply(view, value, weigher, held.map(func(c): return c.id), baseline.connections, connections)
		ev = Connections.overlay({"impossible": false, "people": {}}, connections)
		# Kept for reason attribution: a "taken together" reason is weighed by what leaving its
		# card out changes in this same model (ReasonAttribution._connections_drop).
		cx_args = {"vote_inputs": {}, "view": view, "value": value, "weigher": weigher, "held": held.map(func(c): return c.id),
			"state": baseline.get("connections", {}), "result": connections}
	else:
		ev = _case_eval(view, scoped, eval_listener)
	var protection = Protection.assess(view, belief_cards, baseline)
	# The headline's own fatal check (say, accusing the listener) doesn't void what the
	# evidence says about everyone else: each person gets their own direct check.
	var invalid: bool = not attention.case.get("graph_errors", []).is_empty() or not Solver.validate_answers(view, attention.case).is_empty()
	var persistence: bool = baseline.get("confidence_mode", "scale") == "persistence"
	var confidence: float = 1.0 if persistence else 1.4 - 0.8 * baseline.confidence
	var theories: Dictionary = baseline.get("theories", {}).duplicate(true)
	var base_direct_fatal: bool = invalid or ev.impossible
	if not base_direct_fatal:
		var base_own_check: Dictionary = belief_case.duplicate(false)
		base_own_check.conclusion = {"type": "", "target": "", "at": value.conclusion.at}
		base_direct_fatal = Reasoner.direct_checks(view, base_own_check, baseline.knowledge).fatal
	var per_card_trust: bool = bool(baseline.get("per_card_source_trust", false))
	var curse_origin: String = str(view.get("chronology", {}).get("curse", {}).get("executed", ""))
	var trust_player_tells: bool = not refresh
	var empty_trust: float = clampf(float(baseline.get("trust", 0.5)), 0.0, 1.0) if trust_player_tells else 1.0
	var spoken_trust_sum := 0.0
	var spoken_trust_count := 0
	var about_trust_sum := {}
	var about_trust_count := {}
	var has_global_noncontext := false
	var mentioned_noncontext := {}
	for c in held:
		var mentions_c: Array = _mentions(c)
		if c.kind != "context":
			if c.kind in ["trace", "coverage", "totem", "town_hall"]:
				has_global_noncontext = true
			for pid in mentions_c:
				mentioned_noncontext[pid] = true
		if _spoken(c):
			var ct: float = _card_trust(c, baseline, trust_player_tells)
			spoken_trust_sum += ct
			spoken_trust_count += 1
			var seen_p := {}
			for pid in mentions_c:
				if not seen_p.has(pid):
					seen_p[pid] = true
					about_trust_sum[pid] = float(about_trust_sum.get(pid, 0.0)) + ct
					about_trust_count[pid] = int(about_trust_count.get(pid, 0)) + 1
	var default_source_trust: float = (spoken_trust_sum / float(spoken_trust_count)) if spoken_trust_count > 0 else empty_trust
	var effects = {}
	for person in view.people:
		var id: String = person.id
		if not only.is_empty() and id not in only:
			continue
		var is_headline: bool = not headline.is_empty() and id == value.conclusion.target
		var theory: Dictionary = headline.theory if is_headline else {}
		# A refresh has no headline search; its effects all report the refresh itself.
		var status: String = headline.reasoning.status if not headline.is_empty() else "belief_refresh"
		var person_ev: Dictionary = ev
		# The connections model doesn't read through a working theory yet, so a committed
		# (persistence) listener keeps its result instead of the old joint model on the
		# attended cards (Codex, #141). Only Workshop listeners use persistence; NPCs don't.
		if persistence and connections.is_empty():
			# A committed listener keeps a working theory per person and reads the
			# evidence through it (Theory bias), as the headline does.
			# Shallow copy: only the conclusion differs per person, and nothing below writes
			# into the shared case (meeting plan M2 cleanup; was a deep copy per person).
			var evil_case: Dictionary = attention.case.duplicate(false)
			evil_case.conclusion = {"type": "evil", "target": id, "at": value.conclusion.at}
			# The explanation search only feeds Theory.prepare. Skip it when its result
			# would be unused: the headline's own theory, or a decision Theory already
			# has (unchanged inputs, or the fixed commitments a scoped reply inherits).
			if not is_headline or value.conclusion.type not in ["evil", "good", "suspicious"]:
				var known: Dictionary = Theory.cached(view, evil_case, baseline, common_key + id)
				if not known.is_empty():
					theory = known
				else:
					var clone = baseline.duplicate(true)
					var reasoning = Support.explain(view, evil_case, clone, Consequences._prepared(view, attention, evil_case, baseline))
					theory = Theory.prepare(view, evil_case, clone, reasoning, common_key + id)
					for key in clone.get("theories", {}):
						if key.begins_with(id + "|"):
							theories[key] = clone.theories[key]
			if not theory.get("bias", {}).is_empty():
				var biased = eval_listener.duplicate(true)
				biased["theory_bias"] = theory.bias
				person_ev = _case_eval(view, scoped, biased)
		var odds: Dictionary = person_ev.people.get(id, {"prior": 0.0, "posterior": 0.0})
		var s: float = CaseEval.shift(odds.prior, odds.posterior) if not ev.impossible else 0.0
		# The public curse proves its executed Revenant evil in every world, before the case
		# as much as after, so prior and posterior are both 1 and the shift is 0. Pin it here:
		# the chronology is the proof (the old direct +1.0 adjust is gone, purge 2b).
		if not ev.impossible and str(view.get("chronology", {}).get("curse", {}).get("executed", "")) == id:
			s = 1.0
		var alignment: float = Tuning.Workshop.JURY_ALIGNMENT_COEFF * s
		var circumstantial = 0.0
		if not Movement.available(view):
			var pattern_case = belief_case.duplicate(true)
			pattern_case.conclusion = {"type": "suspicious", "target": id, "at": value.conclusion.at}
			pattern_case.cards = pattern_case.cards.filter(func(c): return c not in attention.private_checks.rejected)
			circumstantial = 0.3 * _pattern(view, pattern_case, baseline).weight
		var net_weight: float = circumstantial if circumstantial > absf(alignment) else alignment
		var protection_signal: float = -protection.get(id, {}).get("weight", 0.0)
		if absf(protection_signal) > absf(net_weight):
			net_weight = protection_signal
		# The Poisoner floors (Mistaken calls and self-doubt) are gathered and the strongest
		# applied once, after the lie floors, so their order doesn't matter and repeats don't
		# stack (Codex on #455).
		var lie_floor: float = -INF
		var poison_w: float = 0.0
		for challenge in floor_challenges.results:
			# The connections model: a challenge a stored case makes acts through that case
			# alone, below. One made outside any case (an NPC's defence) keeps its floor.
			if not connections.is_empty() and challenge.card in connections.cases.challenged:
				continue
			if challenge.mode == "lying" and challenge.source == id and challenge.agreement >= Tuning.Workshop.JURY_CHALLENGE_LYING_MIN_AGR:
				lie_floor = maxf(lie_floor, Tuning.Workshop.JURY_CHALLENGE_LYING_SCALE * challenge.agreement)
				net_weight = maxf(net_weight, lie_floor)
			# Premises step 3: an accepted failed-gift challenge points at the Poisoner candidates.
			var cands: Dictionary = challenge.get("candidates", {})
			if challenge.mode == "impaired" and cands.has(id) and challenge.agreement >= Tuning.Workshop.JURY_CHALLENGE_LYING_MIN_AGR:
				poison_w = maxf(poison_w, Tuning.Workshop.CHALLENGE_POISONER_SCALE * challenge.agreement / float(cands.size()))
		# An NPC's own word that its gift may have been turned points at the same candidates
		# (Michael, Nov 20), at the same scale, as far as the listener believes the reader.
		for sd in self_doubt_floors:
			if sd.candidates.has(id) and float(sd.agreement) >= Tuning.Workshop.JURY_CHALLENGE_LYING_MIN_AGR:
				poison_w = maxf(poison_w, Tuning.Workshop.CHALLENGE_POISONER_SCALE * float(sd.agreement) / float(sd.candidates.size()))
		if not connections.is_empty():
			# Preserve the independent floors for post-game attribution, before adding
			# challenges carried by stored cases (Michael, Dec 17). Never fed to the solver.
			cx_args.vote_inputs[id] = {"lie": lie_floor, "poison": poison_w}
			# The same two floors for a stored case's challenges, as assessed inside the case
			# and scaled by its weight, so they fade with it.
			for challenge in connections.cases.floors:
				if float(challenge.agreement) < Tuning.Workshop.JURY_CHALLENGE_LYING_MIN_AGR:
					continue
				if challenge.mode == "lying" and challenge.source == id:
					net_weight = maxf(net_weight, Tuning.Workshop.JURY_CHALLENGE_LYING_SCALE * challenge.agreement * float(challenge.weight))
				var case_cands: Dictionary = challenge.get("candidates", {})
				if challenge.mode == "impaired" and case_cands.has(id):
					poison_w = maxf(poison_w, Tuning.Workshop.CHALLENGE_POISONER_SCALE * challenge.agreement * float(challenge.weight) / float(case_cands.size()))
		if poison_w > 0.0:
			net_weight = poisoner_floor(net_weight, poison_w)
		var direct_fatal: bool = base_direct_fatal or TimeModel.known_good(view, baseline.knowledge, id, value.conclusion.at)
		if direct_fatal:
			net_weight = 0.0
		var source_trust: float = (float(about_trust_sum[id]) / float(about_trust_count[id])) if about_trust_count.has(id) else default_source_trust
		var outer_scale: float = Tuning.Workshop.JURY_BELIEF_SCALE if per_card_trust else (0.5 + source_trust)
		var raw_req: float = net_weight * outer_scale
		var profile_only: bool = not has_global_noncontext and not mentioned_noncontext.has(id)
		if not connections.is_empty():
			cx_args.vote_inputs[id].merge({"fatal": direct_fatal, "scale": outer_scale, "profile": profile_only, "curse": curse_origin})
		var final_req := requested_weight(id, odds, baseline, net_weight, raw_req, direct_fatal, profile_only, curse_origin, ev.impossible, confidence, persistence)
		effects[id] = {"requested": final_req, "raw_requested": raw_req, "source_trust": source_trust, "alignment_signal": alignment, "pattern_signal": circumstantial,
			"circumstantial_signal": 0.0, "circumstantial_incidents": [],
			"route": "protection" if protection_signal != 0.0 and net_weight == protection_signal else ("circumstantial" if circumstantial > absf(alignment) else "alignment"),
			"protection_signal": protection_signal, "evil_agreement": odds.posterior, "good_agreement": 1.0 - odds.posterior,
			"evil_change": s, "good_change": -s, "prior": odds.prior, "posterior": odds.posterior,
			"cards": attention.considered.duplicate(), "theory": theory, "reasoning": status}
	if not refresh and not value.get("circumstantial", []).is_empty():
		var circ_preview: Dictionary = Circumstantial.evaluate_case(view, value, baseline, effects)
		for cid_t in circ_preview.get("requested", {}):
			if effects.has(cid_t):
				var c_sig: float = float(circ_preview.requested[cid_t])
				effects[cid_t]["circumstantial_signal"] = c_sig
				effects[cid_t]["circumstantial_incidents"] = circ_preview.get("incidents", {}).get(cid_t, [])
				if only.is_empty():
					effects[cid_t]["requested"] += c_sig
	var claims: Array = []
	var by_id = {}
	var arguments: Array = [] if refresh else Consequences._arguments(view, value)
	for argument in arguments:
		var claim_case = Consequences._scope(view, argument.case, attention.considered)
		claims.append(_eval_claim(view, argument, claim_case, attention, baseline, eval_listener))
		by_id[argument.id] = claims[-1]
	# Links: how the parent claim fares without the evidence only this branch brings.
	for argument in arguments:
		var child: Dictionary = by_id[argument.id]
		for parent_id in argument.parents:
			if not by_id.has(parent_id):
				continue
			var parent: Dictionary = by_id[parent_id]
			var parent_argument: Dictionary = arguments.filter(func(a): return a.id == parent_id)[0]
			var retained: Array = argument.get("without", {}).get(parent_id, [])
			if not argument.has("without"):
				for input in parent_argument.get("inputs", []):
					if input.id != argument.id:
						retained.append_array(input.cards)
			var exclusive: Array = child.cards.filter(func(id): return id not in retained)
			var without = Consequences._scope(view, parent_argument.case, parent.cards.filter(func(id): return id not in exclusive))
			var reduced = _eval_claim(view, parent_argument, without, attention, baseline, eval_listener)
			var contribution: float = parent.agreement - reduced.agreement
			var relation = "shared" if exclusive.is_empty() else ("strengthens" if contribution > 0.0000001 else ("weakens" if contribution < -0.0000001 else "no_preference"))
			var remaining: bool = not parent.reasoning.get("rival", {}).is_empty()
			var note = {"shared": "These original sources are already included through another connection.",
				"strengthens": "This branch's evidence strengthens the parent claim.",
				"weakens": "This branch's evidence weighs against the parent claim.",
				"no_preference": "This branch does not add a preference for the parent claim."}[relation]
			if child.stance == "reject":
				note += " I do not accept the intermediate claim; its label supplies no extra evidence."
			if remaining:
				note += " An alternative to the parent claim still fits what I checked."
			child.links.append({"parent": parent_id, "parent_label": parent.label, "relation": relation,
				"evidence_difference": contribution, "exclusive_cards": exclusive, "alternative_remains": remaining, "note": note})
	# Reason attribution is deferred (purge 2a): the inputs are kept and attribution runs
	# only when a meeting or conversation first asks for a reason after this refresh.
	var refresh_reasons: Dictionary = {}
	var reason_inputs: Array = [view, scoped, attended, held, challenged, baseline, eval_listener, ev, effects, cx_args] if refresh else []
	Profiler.close(span)
	var out: Dictionary = {"effects": effects, "reasons": refresh_reasons, "reason_inputs": reason_inputs, "claims": claims, "theories": theories, "considered": attention.considered,
		"reading_challenges": challenged.results,
		"reasoning": {"status": "belief_refresh", "impossible": ev.impossible, "profile": attention.profile, "considered": attention.considered.duplicate(),
			"ignored": attention.ignored.duplicate(), "ignored_lines": attention.ignored_lines.duplicate(), "private_checks": attention.private_checks.duplicate(true)},
		"rule": "One CaseEval pass over the attended evidence gives every person's change; intermediate claims add no evidence."}
	if not connections.is_empty():
		out["connections"] = connections
		out.rule = "Connections: every held card counts at the value it has alone; the listener's own knowledge is weighed together with what bears on it, and a case someone presented with its own cards, at trust in the presenter."
	return out

## One claim (the headline or an intermediate) judged on the attended evidence it cites.
static func _eval_claim(view: Dictionary, argument: Dictionary, claim_case: Dictionary, attention: Dictionary, baseline: Dictionary, eval_listener: Dictionary) -> Dictionary:
	var checks = Reasoner.direct_checks(view, claim_case, baseline.knowledge)
	var scoped: Dictionary = claim_case.duplicate(true)
	var own: Array = baseline.knowledge.get("own_reports", [])
	scoped.cards = scoped.cards.filter(func(id): return id not in checks.rejected and id not in own)
	if scoped.conclusion.type == "suspicious":
		scoped.conclusion.type = "evil"
	var ev = _case_eval(view, scoped, eval_listener)
	# The logical layer (what follows if the attended reports are sound) is the
	# reasoner's; how much the listener believes it is CaseEval's.
	var thought = Support.explain(view, claim_case, baseline, Consequences._prepared(view, attention, claim_case, baseline))
	var status: String = thought.status
	var agreement: float = clampf(CaseEval.shift(ev.prior, ev.posterior), -1.0, 1.0)
	var pattern: Dictionary = {"weight": 0.0}
	if claim_case.conclusion.type == "suspicious":
		var pattern_case = claim_case.duplicate(true)
		pattern_case.cards = pattern_case.cards.filter(func(id): return id not in checks.rejected)
		pattern = _pattern(view, pattern_case, baseline)
		agreement = maxf(agreement, pattern.agreement if pattern.weight > 0 else 0.0)
	if checks.fatal or ev.impossible:
		agreement = 0.0
	var note = "Another explanation remains possible."
	if claim_case.cards.is_empty():
		note = "No attended evidence was offered for this claim."
	elif checks.fatal:
		note = " ".join(PackedStringArray(checks.objections))
	elif claim_case.conclusion.type == "suspicious" and pattern.weight > 0:
		note = "The observations give a circumstantial reason for suspicion; they do not establish evil."
	elif claim_case.conclusion.type == "suspicious" and not ev.movement.is_empty() and agreement > 0:
		note = "The joint movement and trace comparison gives a circumstantial reason for suspicion; it does not establish evil."
	elif status == "inconsistent" or not ev.consistent:
		note = "The premises I checked cannot all hold together."
	elif status == "entailed_in_attention":
		note = "This follows from the reports I granted, if those reports are sound."
	elif agreement >= 0.6:
		note = "The evidence favors this, though another explanation is still possible."
	elif status == "provisional":
		note = "This fits the evidence I checked; I have not checked another explanation."
	elif agreement <= -0.2:
		note = "The evidence weighs against this."
	var scoped_protection = Protection.assess(view, Solver.selected(view, claim_case).filter(func(c): return c.id not in checks.rejected), baseline)
	if claim_case.conclusion.type == "good" and scoped_protection.has(claim_case.conclusion.target) and not checks.fatal:
		agreement = maxf(agreement, minf(0.55, 0.35 + scoped_protection[claim_case.conclusion.target].weight))
		note = "A quiet night fits this protection claim, but it does not establish that an attack targeted their protection. Other explanations remain."
	return {"id": argument.id, "label": argument.label, "conclusion": claim_case.conclusion.duplicate(true),
		"parents": argument.parents.duplicate(), "cards": claim_case.cards.duplicate(),
		"ignored": Graph.compile_case(view, argument.case).cards.filter(func(id): return id not in claim_case.cards),
		"agreement": agreement, "stance": Consequences._stance(agreement), "status": status,
		"forced_mass": 1.0 if status == "entailed_in_attention" and ev.consistent else 0.0,
		"note": note, "links": [],
		"reasoning": thought}


## Used by both the applied refresh and its read-only ballot comparison.
static func requested_weight(id: String, odds: Dictionary, baseline: Dictionary, net_weight: float, raw_req: float,
		direct_fatal: bool, profile_only: bool, curse_origin: String, impossible: bool, confidence: float, persistence: bool) -> float:
	var hard_proof: bool = direct_fatal or curse_origin == id or (not impossible and float(odds.prior) > 0.01 and (float(odds.posterior) <= 0.0005 or float(odds.posterior) >= 0.9995))
	# A lie about the listener it knows is false (knowledge.evil): its own memory, not an
	# argument, so confidence doesn't resist it once it has carried the judge (about 99.8%
	# with no honest explanation; docs/design/lied_about_me.md, part 1).
	if not hard_proof and not impossible and float(odds.posterior) >= 0.99 and baseline.get("knowledge", {}).get("evil", []).any(func(l): return str(l.get("person", "")) == id):
		hard_proof = true
	# Profile context supplies premises to other evidence, but no standalone Stage 1 contribution.
	var withdrawn_empty: bool = is_zero_approx(raw_req) and profile_only
	var lean_map: Dictionary = baseline.get("lean", {})
	var lean_val: float = float(lean_map.get(id, 0.0))
	var final_req: float = raw_req
	if direct_fatal or withdrawn_empty:
		final_req = 0.0
	elif not hard_proof:
		if not lean_map.is_empty():
			var comm_req: float = float(baseline.get("committed_requested", {}).get(id, 0.0))
			var delta_req: float = raw_req - comm_req
			var delta_resist: float = _directional(clampf(confidence, 0.0, 1.0), delta_req, lean_val, persistence)
			final_req = comm_req + delta_resist * delta_req
		else:
			var base_resist: float = _directional(confidence, net_weight, lean_val, persistence)
			final_req = raw_req * base_resist
	return final_req
