## Local counterfactual at the actual ballot. Keep the meeting and social history
## fixed. Assess exclusive disclosures on a detached plan (Michael, Dec 18).
extends RefCounted

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Vote = preload("res://sim/mind_vote.gd")
const Evidence = preload("res://game/influence_evidence.gd")
const CX = preload("res://workshop/connections.gd")
const Jury = preload("res://workshop/jury_consequences.gd")
const Eval = preload("res://workshop/case_eval.gd")
const Shared = preload("res://workshop/shared_ledger_evaluate.gd")
const Bands = preload("res://game/response_bundles.gd")


## Keep the evidence itself and the weights it had at this refresh. A card in
## two cases retains any lift independently granted by the remaining presenter.
static func posterior(cx: Dictionary, state: Dictionary, weigher: Dictionary, remove: bool) -> Dictionary:
	var ids: Array = cx.baseline.keys()
	var total := {}
	var lifted := {}
	var kept := state.duplicate()
	if remove:
		kept["cases"] = state.get("cases", []).filter(func(cs): return cs.get("presenter", "") != "player")
	var shares := CX.lift_shares(kept)
	var spared_shares := CX.lift_spared(kept)
	for item in cx.items:
		var lift := CX.lifted_shares(shares, spared_shares, item.cards, item.lean)
		for p in item.lean:
			total[p] = total.get(p, 0.0) + item.lean[p]
			if lift.has(p):
				lifted[p] = lifted.get(p, 0.0) + lift[p] * item.lean[p]
	var cases := {}
	for entry in cx.cases.entries:
		if remove and entry.presenter == "player":
			continue
		for p in entry.lean:
			cases[p] = cases.get(p, 0.0) + entry.lean[p]
	for p in cases:
		lifted[p] = lifted.get(p, 0.0) + cases[p]
	for lean in [cx.core.lean, cases, cx.withheld.lean, cx.spared.lean]:
		for p in lean:
			total[p] = total.get(p, 0.0) + lean[p]
	var settled := CX.combine(ids, cx.baseline, total, cx.core.proved)
	settled = CX.act_squash(ids, cx.get("squash_from", cx.prior), settled, cx.core.proved, lifted)
	if not remove:
		settled = CX.words_push(ids, settled, cx.core.proved, weigher, state)
	return settled.posterior


static func request(id: String, effect: Dictionary, post: float, ctx: Dictionary, listener: Dictionary, floors: Array) -> float:
	var shift := Eval.shift(effect.prior, post) if ctx.curse != id else 1.0
	var net: float = Tuning.Workshop.JURY_ALIGNMENT_COEFF * shift
	if effect.pattern_signal > absf(net):
		net = effect.pattern_signal
	if absf(effect.protection_signal) > absf(net):
		net = effect.protection_signal
	net = maxf(net, ctx.lie)
	var poison: float = ctx.poison
	for ch in floors:
		if ch.agreement < Tuning.Workshop.JURY_CHALLENGE_LYING_MIN_AGR:
			continue
		if ch.mode == "lying" and ch.source == id:
			net = maxf(net, Tuning.Workshop.JURY_CHALLENGE_LYING_SCALE * ch.agreement * ch.weight)
		var candidates: Dictionary = ch.get("candidates", {})
		if ch.mode == "impaired" and candidates.has(id):
			poison = maxf(poison, Tuning.Workshop.CHALLENGE_POISONER_SCALE * ch.agreement * ch.weight / float(candidates.size()))
	if poison > 0.0:
		net = Jury.poisoner_floor(net, poison)
	if ctx.fatal:
		net = 0.0
	var persistence: bool = listener.get("confidence_mode", "scale") == "persistence"
	var confidence: float = 1.0 if persistence else 1.4 - 0.8 * listener.confidence
	return Jury.requested_weight(id, {"prior": effect.prior, "posterior": post}, listener,
		net, net * ctx.scale, ctx.fatal, ctx.profile, ctx.curse, false, confidence, persistence)


## Rebuild the full calculation as a control. Skip an unsupported route instead
## of attributing a discrepancy in the reconstruction to the player.
## `words`, when given, keeps everything the player did and says only what their word would have weighed (without_picks).
static func projection(g, cache: Dictionary, v, plan: Dictionary, frozen_nominations = null, words = null) -> Dictionary:
	var proposal: Dictionary = cache.get("proposal", {})
	var cx: Dictionary = proposal.get("connections", {})
	var inputs: Array = cache.get("reason_ctx", {}).get("inputs", [])
	if not v.workshop_state.get("active", false) or cx.get("impossible", true) or inputs.size() < 10:
		return {}
	var ctx: Dictionary = inputs[9]
	if not ctx.has("vote_inputs") or not cx.has("withheld"):
		return {}
	var listener: Dictionary = inputs[5]
	var full := posterior(cx, ctx.state, ctx.weigher, false)
	var removed := Evidence.exclusive(v.workshop_state.get("owners", {})) if words == null else []
	var reassessed := {}
	var alt := {}
	if words != null:
		var said: Dictionary = ctx.state.duplicate()
		said["words"] = words
		alt = posterior(cx, said, ctx.weigher, false)
	elif removed.is_empty():
		alt = posterior(cx, ctx.state, ctx.weigher, true)
	else:
		if frozen_nominations == null and not Evidence.matches_control(Evidence.reassess(g, plan, v, []), proposal):
			return {}
		reassessed = Evidence.reassess(g, plan, v, removed, frozen_nominations)
		if reassessed.is_empty():
			return {}
	var player_keys := {}
	for entry in cx.cases.entries:
		if entry.presenter == "player" and words == null:
			player_keys[entry.key] = true
	var floors: Array = cx.cases.floors.filter(func(ch): return not player_keys.has(ch.case))
	var raw: Dictionary = v.suspicion.duplicate()
	var effects := {}
	var living := {}
	for person in inputs[0].people:
		if person.id != v.id and person.get("alive", true):
			living[person.id] = true
	for id in proposal.effects:
		var e: Dictionary = proposal.effects[id]
		effects[id] = {"posterior": e.posterior}
		if id == v.id or e.route == "public_fact":
			continue
		if not full.has(id) or absf(full[id] - e.posterior) > 0.000001 or not ctx.vote_inputs.has(id):
			return {}
		var data: Dictionary = ctx.vote_inputs[id]
		var control := request(id, e, full[id], data, listener, cx.cases.floors)
		if absf(control - e.requested) > 0.000001:
			return {}
		var desired := 0.0
		if removed.is_empty():
			effects[id].posterior = alt[id]
			desired = request(id, e, alt[id], data, listener, floors)
		elif reassessed.empty:
			effects.erase(id)
		else:
			if not reassessed.effects.has(id):
				return {}
			effects[id].posterior = reassessed.effects[id].posterior
			desired = reassessed.effects[id].requested
		if raw.has(id):
			raw[id] += desired - e.requested
	# A stale proposal or changed living set must never manufacture a crossing.
	var original: Dictionary = Shared.priority_for(proposal.effects, living).execution_priority
	if original != v.workshop_state.get("action", {}).get("execution_priority", {}):
		return {}
	var priorities: Dictionary = Shared.priority_for(effects, living).execution_priority
	var out := {"removed": removed, "action": {}, "priority": {}, "suspicion": {}}
	for id in raw:
		var priority: float = priorities.get(id, 0.0) * C.SHARED_EXECUTION_PRIORITY_WEIGHT
		out.priority[id] = priority
		out.action[id] = clampf(raw[id] + v.consensus_pressure.get(id, 0.0), 0.0, 1.5) + priority
		out.suspicion[id] = 0.0 if id in v.workshop_state.get("public_good", []) else clampf(raw[id], 0.0, Tuning.Mind.MAX_SUSPICION)
	return out


static func compare(g, v, nominee: String, by: String, actual: Dictionary) -> Dictionary:
	if v.is_evil() or v.is_shadow or v.id == nominee or (v.role == "martyr" and not v.gift_used):
		return {"known": false}
	var key: String = v.id + ":good"
	var alt := projection(g, g._workshop_evaluations.get(key, {}), v, g._workshop_plans.get(key, {}))
	if not alt.get("action", {}).has(nominee):
		return {"known": false}
	var control := Vote.threshold_score(g.w, v, nominee, by, actual.parts.has("player_votes_yes"))
	if absf(control.total - control.need - actual.margin) > 0.000001:
		return {"known": false}
	# Intermediate comparison holds beliefs fixed and removes just the public hand.
	# This is an ordered decomposition. Joint movement is counted only once.
	var neutral := Vote.threshold_score(g.w, v, nominee, by, false, {"neutral": true})
	var score := Vote.threshold_score(g.w, v, nominee, by, false, alt)
	return _comparison(actual, alt, neutral, score)


## Whether the player's card picks (game/card_picks.gd) changed this vote on the one their case was about: "won" when reading the
## cards right brought it, "lost" when reading them wrong cost it, or "" (Michael, Dec 25: the reveal says so).
static func picks_effect(g, v, nominee: String, by: String, actual: Dictionary) -> String:
	if v.is_evil() or v.is_shadow or v.id == nominee or (v.role == "martyr" and not v.gift_used) or not v.case_merit.has(nominee):
		return ""
	var key: String = v.id + ":good"
	var alt := projection(g, g._workshop_evaluations.get(key, {}), v, g._workshop_plans.get(key, {}), null, v.player_words.duplicate(true))
	if not alt.get("action", {}).has(nominee):
		return ""
	var by_hand: bool = actual.parts.has("player_votes_yes")
	var control := Vote.threshold_score(g.w, v, nominee, by, by_hand)
	if absf(control.total - control.need - actual.margin) > 0.000001:
		return ""
	var score := Vote.threshold_score(g.w, v, nominee, by, by_hand, alt)
	if (score.total - score.need >= 0.0) == actual.yes:
		return ""
	var pushed: Array = preload("res://game/card_picks.gd").by_case(v, nominee, int(g.w.day)).filter(func(m): return (float(m.push) > 0.0) == bool(actual.yes) and float(m.push) != 0.0)
	if pushed.is_empty():
		return ""
	return "won" if pushed.any(func(m): return not m.cost) else "lost"


## Keep the live board out of the worker. Only trimming a nomination can require
## regrading it against that board, so resolve that dependency now (Michael, Dec 21).
## Cheap comparisons with no exclusive evidence stay synchronous.
static func capture(g, v, nominee: String, by: String, actual: Dictionary) -> Dictionary:
	if v.is_evil() or v.is_shadow or v.id == nominee or (v.role == "martyr" and not v.gift_used):
		return {}
	var state: Dictionary = v.workshop_state
	var removed := Evidence.exclusive(state.get("owners", {}))
	if removed.is_empty():
		return {}
	var key: String = v.id + ":good"
	var plan: Dictionary = g._workshop_plans.get(key, {})
	var cache: Dictionary = g._workshop_evaluations.get(key, {})
	var inputs: Array = cache.get("reason_ctx", {}).get("inputs", [])
	if not plan.get("ready", false) or inputs.size() < 10 or not plan.input.listener.has("connections"):
		return {}
	# The exact priority check belongs on the original vote path. A cold
	# rebuild on a different thread can differ in its last floating-point bits
	# (Dec 21 paired filed-case regression). Never weaken the control.
	if not Evidence.matches_control(Evidence.reassess(g, plan, v, []), cache.get("proposal", {})):
		return {"unsupported": true}
	var memory := {"nominations": plan.input.listener.connections.get("nominations", []).duplicate(true)}
	Evidence.trim_nominations(g, memory, removed)
	var voter := {"id": v.id, "ledger": v.ledger, "suspicion": v.suspicion,
		"consensus_pressure": v.consensus_pressure, "workshop_state": state}
	# Copy only the sections read by projection/reassess. In particular don't
	# retain a live reason context or its unrelated solver buffers.
	var frozen_inputs := []
	frozen_inputs.resize(10)
	frozen_inputs[0] = {"people": inputs[0].people}
	frozen_inputs[5] = inputs[5]
	frozen_inputs[9] = inputs[9]
	return {"vote": Vote.ballot_inputs(g.w, v, nominee, by), "actual": actual,
		"voter": voter, "nominations": memory.nominations,
		"plan": {"ready": true, "input": plan.input, "owners": plan.owners, "facts": plan.facts},
		"cache": {"proposal": cache.get("proposal", {}), "reason_ctx": {"inputs": frozen_inputs}}}.duplicate(true)


static func replay(job: Dictionary) -> Dictionary:
	var actual: Dictionary = job.actual
	var control := Vote.score_ballot(job.vote, actual.parts.has("player_votes_yes"), {})
	if absf(control.total - control.need - actual.margin) > 0.000001:
		return {"known": false}
	var alt := projection(null, job.cache, job.voter, job.plan, job.nominations)
	if not alt.get("action", {}).has(job.vote.nominee):
		return {"known": false}
	return _comparison(actual, alt, Vote.score_ballot(job.vote, false, {"neutral": true}),
		Vote.score_ballot(job.vote, false, alt))


static func _comparison(actual: Dictionary, alt: Dictionary, neutral: Dictionary, score: Dictionary) -> Dictionary:
	var margin: float = score.total - score.need
	return {"known": true, "removed": alt.removed, "without": margin >= 0.0, "margin": margin,
		"changed": actual.yes != (margin >= 0.0), "actual": actual.yes,
		"actual_margin": actual.margin, "neutral_margin": neutral.total - neutral.need,
		"commitment": score.parts.get("self_nomination", 0.0)}

## Recount only hands for which we have evidence. Keep the player's own hand in
## both tallies. A later tie can undo an apparent save or switch the execution.
static func recount(ballots: Array) -> String:
	var block := ""
	var high := 0
	for b in ballots:
		var count: int = b.count
		for row in b.comparisons.values():
			if row.known and row.changed:
				count += 1 if row.without else -1
		# Those who dropped out with enough without them would have made up the number (sim/tactical_vote.gd).
		var need: int = maxi(int(b.threshold), high + 1)
		if count < need:
			count = mini(need, count + b.get("dropped", []).size())
		if count >= b.threshold and count >= high:
			block = b.nominee if count > high else ""
			high = count
	return block


static func _movement(best: Dictionary, event: Dictionary, listener: String, d: Dictionary) -> void:
	if d.claim not in ["evil", "demon", "suspicious", "good", "marked"]:
		return
	var delta: float = d.after - d.before
	var toward: float = -delta if d.claim in ["good", "marked"] else delta
	var band := Bands.movement_band(absf(delta))
	if band == "still":
		return
	var key := "%s/%s/%d" % [listener, d.subject, event.day]
	if best.has(key) and absf(best[key].delta) >= absf(delta):
		return
	best[key] = {"event": event.id, "day": event.day, "listener": listener, "subject": d.subject,
		"delta": delta, "band": "won_over" if band == "rose_lot" else "nudged",
		"backfired": toward < 0.0, "correct": (delta > 0.0) == d.evil, "source": event.kind}


static func summarize(events: Array) -> Dictionary:
	var best := {}
	var votes := []
	var ballots := []
	var decisive := {}
	var unknown := 0
	var complete := true
	for event in events:
		var d: Dictionary = event.data
		match event.kind:
			"presentation":
				_movement(best, event, d.listener, d)
			"answer":
				# A later disclosure can share this refresh. Keep the observation for
				# the story without awarding the whole change to a private answer.
				if d.get("disclosed", false):
					continue
				for move in d.moves:
					_movement(best, event, d.listener, move)
			"ballot":
				ballots.append(d)
				for voter in d.eligible:
					var row: Dictionary = d.comparisons.get(voter, {})
					if not row.get("known", false):
						unknown += 1
						complete = false
						continue
					if not row.changed:
						continue
					var neutral_yes: bool = row.neutral_margin >= 0.0
					votes.append({"event": event.id, "source": "belief" if neutral_yes == row.actual else "hand", "day": event.day, "listener": voter, "subject": d.nominee,
						"yes": row.actual, "correct": row.actual == d.evil, "with_player": row.actual == d.player_yes,
						"band": ("tipped" if absf(row.margin) < Tuning.InfluenceReport.TIPPED_MARGIN else "won_over") if row.actual else "held_back"})
			"resolution":
				var alternative := recount(ballots)
				if complete and d.saved == "" and alternative != d.condemned and not ballots.is_empty():
					decisive = {"day": event.day, "actual": d.condemned, "alternative": alternative}
				ballots.clear()
				complete = true
	var people := {}
	for move in best.values():
		people[move.listener] = true
	return {"movements": best.values(), "people": people.size(), "votes": votes, "unknown": unknown, "decisive": decisive}
