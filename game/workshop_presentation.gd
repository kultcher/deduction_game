## One supported presentation path: assessment, the told-card receipt, social response.
## Runs only on a good mind (including evil's cover). No actual evil intelligence enters.
extends RefCounted
const GamePresentation = preload("res://game/game_presentation.gd")
const GameBoard = preload("res://game/game_board.gd")
const Tuning = preload("res://sim/tuning.gd")
const Bridge = preload("res://game/workshop_bridge.gd")
const Evidence = preload("res://workshop/live_evidence.gd")
const Shared = preload("res://workshop/shared_ledger.gd")
const Assess = preload("res://workshop/live_assessment.gd")
const Mind = preload("res://sim/mind.gd")
const Deduction = preload("res://sim/deduction.gd")
const ReplyReason = preload("res://workshop/reply_reason.gd")
const PresentationReply = preload("res://sim/presentation_reply.gd")
const Profiler = preload("res://workshop/profiler.gd")
const Recency = preload("res://sim/recency.gd")
const Ownership = preload("res://game/workshop_ownership.gd")
const Circumstantial = preload("res://workshop/circumstantial.gd")
const Presentations = preload("res://sim/dialogue_presentations.gd")
const Connections = preload("res://workshop/connections.gd")

## Pure capability check against the real listener and the proposed evidence union.
## Used for the entire audience before a command spends time or discloses secrets.
static func readiness(g, n, card: Dictionary, targets: Array, direction: String, venue: String) -> Dictionary:
	var detail := _readiness_detail(g, n, card, targets, direction, venue)
	return {"ready": detail.ready, "issues": detail.issues, "exit_point": detail.exit_point}

static func _readiness_detail(g, n, card: Dictionary, targets: Array, direction: String, venue: String) -> Dictionary:
	var snapshot = _snapshot(g, n, card, targets, direction, venue)
	if snapshot.is_empty():
		return {"ready": false, "issues": ["Card #%d is missing, stale, or has no supported target." % card.get("n", 0)], "exit_point": "snapshot"}
	var prepared = Assess.prepare(snapshot)
	if not prepared.ready:
		return {"ready": false, "issues": prepared.issues, "exit_point": "assessment"}
	var proposals: Dictionary = n.workshop_state.get("presentations", {}).duplicate(true)
	var withdrawn: Dictionary = n.workshop_state.get("withdrawn", {}).duplicate(true)
	var ancestor: int = card.get("revises", 0)
	while ancestor > 0 and ancestor <= g.board.size():
		for path in proposals.keys():
			if str(path).begins_with("direct:%d:" % ancestor):
				proposals.erase(path)
				withdrawn[path] = true
		proposals.erase(str(ancestor))
		withdrawn[str(ancestor)] = true
		ancestor = g.board[ancestor - 1].get("revises", 0)
	proposals[_key(card, targets, direction, snapshot)] = snapshot
	var plan = Shared.prepare(Bridge.capture(g, [], n.id, venue, n), proposals, n.ledger, withdrawn, snapshot.selected)
	return {"ready": plan.ready, "issues": plan.issues, "exit_point": "union", "snapshot": snapshot, "prepared": prepared, "proposals": proposals, "withdrawn": withdrawn}

## Has this case, already put to the town, faded for anyone since? A stored case loses
## weight by the day, and presenting it again restores it, so then it is assessed again
## instead of being waved off as already known.
static func faded(g, card: Dictionary) -> bool:
	if card.get("kind", "") != "deduction":
		return false
	for n in g.w.living():
		var mind = n.shadow if n.is_evil() and n.shadow != null else n
		var stored: Dictionary = mind.workshop_state.get("presentations", {}).get(str(card.get("n", 0)), {})
		if not stored.is_empty() and int(stored.get("now", {}).get("day", g.w.day)) != int(g.w.day):
			return true
	return false

static func _key(card: Dictionary, targets: Array, direction: String, snapshot: Dictionary) -> String:
	var ids: Array = snapshot.selected.duplicate()
	ids.sort()
	var people = targets.duplicate()
	people.sort()
	var origin = str(card.n) if card.get("n", 0) > 0 else JSON.stringify(ids).sha256_text()
	return str(card.n) if direction == "deduction" else "direct:%s:%s:%s" % [origin, direction, ",".join(PackedStringArray(people))]

## A listener who can't weigh this case refuses it with the reason; there is no other route
## (Michael, Nov 20). Only belief refreshes are recorded as unprepared (WorkshopOwnership).
static func _unavailable(g, n, card: Dictionary, point: String, issues: Array) -> Dictionary:
	return {"blocked": true, "lines": ["Cannot present card #%d: %s" % [card.get("n", 0), "; ".join(PackedStringArray(issues))]], "facts": [], "agreement": 0.0}

static func present(g, n, card: Dictionary, targets: Array, direction: String, venue: String, speak: bool) -> Dictionary:
	var span = Profiler.open("presentation")
	var result = _present(g, n, card, targets, direction, venue, speak)
	Profiler.close(span)
	return result

## Works out how far the case under `key` moves this listener on each burden it argues (workshop/burden_case.gd), and
## keeps it with the presentation. Nothing for any other case.
static func _weigh_burdens(g, n, proposals: Dictionary, key: String, venue: String, focus: Array, earlier: Dictionary) -> void:
	var claims: Array = Shared.secret_claims(proposals[key]).filter(func(c): return c.get("holds", false))
	if claims.is_empty():
		return
	proposals[key].erase("burden_strength")
	var plan: Dictionary = Shared.prepare(Bridge.capture(g, [], n.id, venue, n), proposals, n.ledger, n.workshop_state.get("withdrawn", {}), focus)
	proposals[key]["burden_strength"] = Shared.BurdenCase.strength(plan, key, claims, n.ledger, Shared.holder_word_id, earlier, n.workshop_state.get("manual_source_doubt", {}))

static func _present(g, n, card: Dictionary, targets: Array, direction: String, venue: String, speak: bool) -> Dictionary:
	if n.is_evil():
		return {}
	var capability = _readiness_detail(g, n, card, targets, direction, venue)
	if not capability.ready:
		return _unavailable(g, n, card, capability.exit_point, capability.issues)
	var retired := false
	if card.has("workshop_case"):
		retired = GamePresentation.workshop_canvas_retire(g, n, card)
	var snapshot: Dictionary = _snapshot(g, n, card, targets, direction, venue) if retired else capability.snapshot
	if retired and (snapshot.is_empty() or not Assess.prepare(snapshot).ready):
		return _unavailable(g, n, card, "snapshot", ["Evidence changed after the readiness check."])
	var state: Dictionary = n.workshop_state
	var signature = _signature(snapshot)
	var listener_key = n.id + (":cover" if n.is_shadow else ":good")
	var repeat_key = listener_key + "|" + signature
	var cached_repeat: Dictionary = g._workshop_repeats.get(repeat_key, {})
	var existing: Dictionary = state.get("presentations", {}).get(_key(card, targets, direction, snapshot), {})
	# A stored case fades by the day, and presenting it again on a later day restores its
	# weight, so that repeat is assessed, not waved off.
	var restores: bool = not existing.is_empty() and int(existing.get("now", {}).get("day", g.w.day)) != int(g.w.day)
	if state.get("active", false) and not existing.is_empty() and not restores and cached_repeat.get("input", "") == _discussion_inputs(g, n, snapshot) and not (existing.venue == "private" and venue != "private"):
		Profiler.count("repeat_no_assessment")
		var result: Dictionary = cached_repeat.result.duplicate(true)
		var text = "I heard you say that at the meeting. My assessment is unchanged." if existing.venue != "private" else "You've heard this from me already. My assessment is unchanged."
		var rep_tic_mem: Dictionary = Mind._tic_memory(n) if (speak and not n.silenced and not n.is_shadow) else {}
		var rep_line: Dictionary = Presentations.render_repeat(n, existing.venue != "private", text, rep_tic_mem, "good" if direction == "defend" else PresentationReply.Deduction.spoken_type(card.get("conclusion", {})))
		result.lines = [rep_line] if speak and not n.silenced else []
		result.repeated = true
		result.dialogue.special = text
		result.dialogue["voiced_text"] = rep_line["text"]
		result["causes"] = {}   # "same as before" gives no reason, whichever self says it
		result.dialogue["same_again"] = true   # an evil listener told twice about itself answers with this (PresentationReply._evil)
		g.w.dlog.trace_event("workshop_repeat", n.id, "", {"card": card.get("n", 0), "venue": venue}, "Reuse an unchanged discussion without evaluating or rewarding it again.")
		return result
	# Keep the pre-refresh value even for responses that skip the voiced stance (Michael, Dec 17).
	var headline: Dictionary = snapshot.arguments.filter(func(a): return a.board_number == snapshot.root)[0]
	var influence_before: Dictionary = Mind.suspicion_view(n)
	var original_ids: Array = snapshot.selected.duplicate()
	original_ids.sort()
	var target_ids = targets.duplicate()
	target_ids.sort()
	var origin = str(card.n) if card.get("n", 0) > 0 else JSON.stringify(original_ids).sha256_text()
	var key = str(card.n) if direction == "deduction" else "direct:%s:%s:%s" % [origin, direction, ",".join(PackedStringArray(target_ids))]
	var previous: Dictionary = state.get("presentations", {}).duplicate(true)
	var proposals: Dictionary = previous.duplicate(true)
	# The badge the case's lift reads (Michael, Dec 16: lift by badge; game/case_lift.gd).
	snapshot["lift_cat"] = preload("res://game/case_lift.gd").presentation_cat(g, card)
	# Re-presenting moves the case to the end: the stored cases' order is the order they were
	# last presented, and the connections model's replacement rule reads it (Codex on #150).
	proposals.erase(key)
	proposals[key] = snapshot
	# Recency: the presented cards are back on this listener's mind, and a case argued at a
	# meeting puts its subject on the town's topic (sim/recency.gd). Settled before the
	# capture, so this presentation is judged with the attention it creates and an
	# unchanged repeat finds the same inputs.
	Recency.refresh_cards(g.w, n, snapshot.selected, Shared.accused_by(snapshot))
	if venue != "private":
		var argued_root: Array = snapshot.arguments.filter(func(a): return a.board_number == snapshot.root)
		var argued: String = str(argued_root[0].conclusion.get("a", argued_root[0].conclusion.get("target", ""))) if not argued_root.is_empty() else ""
		if argued != "" and not g.w.meeting_arguments.any(func(e): return e.day == g.w.day and e.target == argued):
			g.w.meeting_arguments.append({"day": g.w.day, "target": argued})
	# "X holds a Burden": how far this case's evidence moves this listener on it, kept with the case.
	_weigh_burdens(g, n, proposals, key, venue, snapshot.selected, previous.get(key, {}).get("burden_strength", {}))
	if retired or previous.has(key) or capability.proposals.keys() != proposals.keys() or capability.get("withdrawn", {}) != state.get("withdrawn", {}):
		var current = Bridge.capture(g, [], n.id, venue, n)
		var proposed = Shared.prepare(current, proposals, n.ledger, state.get("withdrawn", {}), snapshot.selected)
		if not proposed.ready:
			return _unavailable(g, n, card, "proposals", proposed.issues)
	var earlier: Array = state.get("facts", []).duplicate()
	var novelty_ids = Shared.endorsed_facts(snapshot, snapshot.root)
	var fresh: Array = novelty_ids.filter(func(id): return id not in earlier and not state.get("rewarded_facts", {}).has(id))
	var previous_focus: Array = state.get("attention_focus", []).duplicate()
	state["attention_focus"] = original_ids.duplicate()
	state.presentations = proposals
	state.get("withdrawn", {}).erase(key)
	if not state.has("disclosures"):
		state.disclosures = {}
	for id in snapshot.selected:
		if not state.disclosures.has(id):
			state.disclosures[id] = {"player": true, "public": false}
		if venue != "private":
			state.disclosures[id].public = true
	# What they say follows what the case did to their belief (see _belief_stance_text).
	var stance_subject: String = headline.conclusion.get("a", "")
	var stance_before: float = bounded_suspicion(n, stance_subject)
	# Log only: the stored suspicion before the 0 floor, and the chance it acts on, beside the
	# bounded value the stance reads (Michael, Dec 21; playtest 35941: strong cases logged
	# 0.000 -> 0.000 while the listener's chance moved 13% -> 18%, below the prior).
	# Whether they already meant to hang the case's subject, before it (_vote_beside_answer; Michael, Dec 22).
	var hang_before: bool = _hang_vote(g, n, headline.conclusion, []).get("yes", false)
	var raw_before: float = float(n.suspicion.get(stance_subject, 0.1))
	var acting_before: float = _acting_chance(g, listener_key, stance_subject)
	# What they believed before this case, for its claims' credibility snapshot (Muse #6; Codex on #959).
	var beliefs_then: Dictionary = preload("res://game/credibility.gd").beliefs_now(n)
	var items_before: Array = _judged_items(g, listener_key)
	var judged_before: Dictionary = _judged(g, listener_key)
	var initial_span = Profiler.open("initial_refresh")
	Mind.refresh_beliefs(g.w, n, " (interpreted presentation)")
	Profiler.close(initial_span)
	if not state.get("active", false) or not g._workshop_plans.has(listener_key):
		# An interval-derived budget can change during refresh. Do not leave
		# an unsupported endorsement behind when blocking the presentation.
		state.presentations = previous
		state.attention_focus = previous_focus
		Mind.refresh_beliefs(g.w, n, " (presentation refused: no shared plan)")
		return _unavailable(g, n, card, "ownership", state.get("issues", ["Ownership was not activated."]))
	var judged_after: Dictionary = _judged(g, listener_key)
	var items_after: Array = _judged_items(g, listener_key)   # read here: later refreshes in this command move them again
	var plan: Dictionary = g._workshop_plans[listener_key]
	var next_sd: Dictionary = state.get("source_doubt", {})
	var next_th: Dictionary = state.get("theories", {})
	if plan.input.listener.get("source_doubt", {}) != next_sd \
			or plan.input.listener.get("theories", {}) != next_th \
			or state.get("attention_focus", []) != snapshot.selected:
		# Rebuild against final interval reliability, matching the applied union.
		plan.input.listener.source_doubt = next_sd.duplicate(true)
		plan.input.listener.theories = next_th.duplicate(true)
		plan = Shared.prepare(plan.input, proposals, n.ledger, state.get("withdrawn", {}), snapshot.selected)
	var response_input = [plan.prepared, snapshot.arguments, snapshot.root, snapshot.board_map, snapshot.selected,
		snapshot.evidence.filter(func(e): return e.id in snapshot.selected), state.outside]
	var cached: Dictionary = g._workshop_responses.get(listener_key, {})
	var assessment: Dictionary
	if cached.get("input") == response_input:
		Profiler.count("response_cache_hit")
		assessment = cached.assessment
	else:
		Profiler.count("response_cache_miss")
		var response_span = Profiler.open("scoped_response")
		assessment = Shared.response(plan, snapshot, state.outside)
		Profiler.close(response_span)
		g._workshop_responses[listener_key] = {"input": response_input.duplicate(true), "assessment": assessment}
	if assessment.is_empty():
		return _unavailable(g, n, card, "response", ["The shared response could not be assessed."])
	var root: Dictionary = snapshot.arguments.filter(func(a): return a.board_number == snapshot.root)[0]
	var cognitive_inputs = [plan.prepared.listener.reasoning_mode, plan.prepared.listener.insight,
		plan.prepared.listener.confidence_mode, plan.prepared.listener.confidence]
	var inputs = _discussion_inputs(g, n, snapshot)
	var discussion: Dictionary = state.get("discussion", {})
	var repeated: bool = discussion.get(signature, "") == inputs
	var audience = "player" if venue == "private" else "town"
	var delivery_key = signature + "|" + audience
	var text: String = assessment.response
	var trapped_out: bool = false
	var trapped_night: int = -1
	var trapped_canonical: String = ""
	var trapped_voiced: String = ""
	if not repeated and not n.is_shadow and n.secret_mod != "sleepwalker":
		for dispute in snapshot.arguments[0].get("workshop_case", {}).get("disputes", []):
			var alibis: Array = snapshot.evidence.filter(func(e): return e.id == dispute.challenged and e.kind == "alibi" and n.id in e.subjects)
			if not alibis.is_empty() and str(n.history.get(g.w.time_key(alibis[0].observed_at.day, 3), "")).begins_with("night:") and dispute.preferred in assessment.reasoning.considered:
				trapped_canonical = "Fine, I was out. Doesn't mean I was doing anything wrong."
				trapped_voiced = Mind.Dialogue.voice_line(n.id, "trapped_night_out", trapped_canonical)
				text = trapped_voiced
				trapped_out = true
				trapped_night = int(alibis[0].observed_at.day)
				break
	# A later day's repeat restores the case's weight (it had faded), so it is answered on its
	# merits, never as "the same reports, unchanged" (BACKLOG "The spoken reply to a later-day
	# repeat", Nov 20).
	var repeated_same_audience: bool = repeated and not restores and state.get("delivered", {}).get(delivery_key, "") == inputs
	if repeated_same_audience:
		text = "Those are the same reports. My assessment is unchanged."
	elif targets.size() > 1:
		for claim in assessment.claims:
			if claim.conclusion.target in targets.slice(1):
				text += " About %s: %s" % [g.w.by_id[claim.conclusion.target].name, claim.note]
	# A "failed gift" (or "misled") call on a reading says its teller is good but was wrong:
	# it goes in the track record as "R is good", so a wrong call costs credibility at dawn
	# ("poisoned, not lying", Michael, Nov 18). Never over a conclusion the case states about
	# the same person: those are recorded already (GamePresentation._evaluate_deduction) or
	# just below, and stand (Codex on #252).
	var stated: Array = targets.duplicate()
	for conc in [card.get("conclusion", {}), root.get("conclusion", {})]:
		if conc is Dictionary:
			for k in ["a", "target"]:
				if str(conc.get(k, "")) != "":
					stated.append(str(conc.get(k, "")))
	for rc in assessment.get("reading_challenges", []):
		var rc_src: String = str(rc.get("source", ""))
		if str(rc.get("mode", "")) in ["impaired", "misled"] and rc_src != "" and g.w.by_id.has(rc_src) and rc_src not in stated:
			preload("res://game/credibility.gd").record(n, "good", rc_src, g.w.day, Tuning.Trust.CRED_WEIGHT_FORMAL, int(card.get("n", 0)) if card.get("kind", "") == "deduction" else 0, true, beliefs_then, "doubted reading's teller is good")
	if direction != "deduction":
		var was_def_hear: bool = g.w.defer_beliefs
		if targets.size() > 1:
			g.w.defer_beliefs = true
		for target in targets:
			preload("res://game/credibility.gd").record(n, "good" if direction == "defend" else "evil", target, g.w.day, Tuning.Trust.CRED_WEIGHT_FORMAL,
				int(card.get("n", 0)) if card.get("kind", "") == "deduction" else 0, true, beliefs_then, "direct claim (accuse or defend)")  # a cited case owns the claim (Codex on #262)
			var eid = "workshop:tell:%s:%s" % [key, target]
			var meta = {"kind": "tell", "workshop_card": Evidence.normalize_card(card), "text": card.get("text", ""), "conclusion": root.conclusion.duplicate(true)}
			if card.get("kind") == "deduction":
				meta = {"kind": "arg", "workshop_conclusion": root.conclusion.type, "conclusion": root.conclusion.duplicate(true), "workshop_roots": Shared.roots([card], GameBoard.all_receipts(g)),
					"workshop_case": key, "supports": PresentationReply.support_refs([card], GameBoard.all_receipts(g))}
			var scoped: Array = assessment.claims.filter(func(c): return c.conclusion.target == target and c.conclusion.type == root.conclusion.type)
			var agreement: float = scoped[0].agreement if not scoped.is_empty() else assessment.agreement
			Mind.ledger_hear(g.w, n, eid, [], maxf(0.0, agreement), Mind.support_ref(card), meta)
		if targets.size() > 1:
			g.w.defer_beliefs = was_def_hear
			if not was_def_hear:
				Mind.flush_beliefs(g.w, n)
	var voiced_stance: String = assessment.stance
	var argued_as: String = PresentationReply.Deduction.spoken_type(headline.conclusion)
	if not n.is_shadow:
		g.influence.presentation(g.w, n, headline.conclusion, targets if direction != "deduction" else [],
			influence_before, {"venue": venue, "card": card.get("n", 0), "key": key, "repeat": repeated,
			"selected": original_ids, "newly_endorsed": fresh})
	var already_aligned: bool = false
	var unmoved: bool = false  # agreement kept though the case moved their belief no further
	var fell: bool = false  # the case moved their belief away from the claim
	var stance_after: float = -1.0  # the belief the voiced stance was read from, for the log
	# The stored and acting values beside it, snapshotted here: the trust, wrong-premise and
	# backlash refreshes below move beliefs again after the stance is chosen (Codex on #1220).
	var raw_after: float = -1.0
	var acting_after: float = -1.0
	if not repeated and text == assessment.response and stance_subject != "" and g.w.by_id.has(stance_subject):
		var after_susp: float = bounded_suspicion(n, stance_subject)
		stance_after = after_susp
		raw_after = float(n.suspicion.get(stance_subject, 0.1))
		acting_after = _acting_chance(g, listener_key, stance_subject)
		already_aligned = holds_claim(argued_as, stance_before)
		text = _belief_stance_text(g, n, argued_as, stance_subject, stance_before, assessment.stance, text, fresh.is_empty())
		if argued_as in ["evil", "demon", "suspicious", "good", "marked"]:
			var b_stance: String = belief_stance(argued_as, stance_before, after_susp)
			# Nothing new (or already convinced) keeps an accepting reply, but only if their belief
			# didn't move away: a case that lowered their suspicion isn't voiced as agreement
			# (Dorian, playtest 12926 day 4: "it changes how I see Kiran", then a no vote).
			var toward: float = belief_toward(argued_as, stance_before, after_susp)
			fell = toward <= -STANCE_MOVE.partial
			# Agreement kept for nothing new only if their belief didn't slip at all (triage
			# 2.6: Agnes said "I'm convinced" as her suspicion fell slightly).
			var slipped: bool = toward < -STANCE_SLIP
			voiced_stance = assessment.stance if (b_stance == "reject" and not fell and not slipped and (fresh.is_empty() or already_aligned) and assessment.stance == "accept") else b_stance
			unmoved = voiced_stance == "accept" and b_stance == "reject"
	if not state.has("rewarded_facts"):
		state.rewarded_facts = {}
	for id in snapshot.selected:
		state.rewarded_facts[id] = true
	var trust_before: float = n.trust
	var pressure_before: float = n.pressure
	var self_support: bool = direction == "defend" and targets == [n.id] and venue == "private"
	var self_support_variant: String = ""
	var was_def_trust: bool = g.w.defer_beliefs
	g.w.defer_beliefs = true
	var trust_refresh_notes: Array = []
	if self_support:
		# Beliefs use the shared receipts; appreciation remains the original social
		# response. Knowing oneself good supplies no evidential agreement bonus.
		var support_key = "support_self:" + Mind.fact_id(card)
		var already: bool = n.heard.has(support_key)
		n.heard[support_key] = n.heard.get(support_key, 0) + 1
		if already:
			self_support_variant = "repeat"
			text = "You've told me that already. Thank you."
		elif Mind.card_clears(card, n.id, true):
			Mind.set_trust(g.w, n, n.trust + Tuning.Trust.SELF_SUPPORT_BONUS, "the Demonologist spoke up for me")
			trust_refresh_notes.append("self-support rapport")
			self_support_variant = "thanks"
			text = "Thank you for believing me."
		else:
			self_support_variant = "weak"
			text = "I appreciate the support, but I'm not sure that explains it."
	elif not repeated:
		# Premises pass step 1: a well-supported premise earns trust, a clearly wrong one
		# costs the same. Both are judged on the case plus the listener's own readings.
		var reward_span = Profiler.open("trust_reward")
		# Always judged on the narrower pass: the broader assessment's sign doesn't bound it
		# (hearsay can lift a case its own cards and the listener's readings argue against;
		# Codex review of PR #92).
		var narrow_cache: Dictionary = {}
		var judged: float = _reward_agreement(plan, snapshot, state.outside, assessment, narrow_cache)
		if not fresh.is_empty() and judged >= 0.6:
			Mind.set_trust(g.w, n, n.trust + Tuning.Trust.PRESENTATION_REWARD, "the presented reports support the argument")
			trust_refresh_notes.append("presentation trust reward")
		elif judged <= Tuning.Trust.PRESENTATION_WRONG_AGREEMENT:
			Mind.set_trust(g.w, n, n.trust - Tuning.Trust.PRESENTATION_WRONG_COST, "the presented reports argue against the claim")
			trust_refresh_notes.append("presentation wrong-premise cost")
		if _challenge_backfired(plan, snapshot, state.outside, assessment, narrow_cache):
			# Premises step 3: doubting a reading the evidence backs up costs the same; a
			# neutral challenge costs nothing. Judged on the case plus own readings.
			Mind.set_trust(g.w, n, n.trust - Tuning.Trust.PRESENTATION_WRONG_COST, "the doubted reading holds up")
			trust_refresh_notes.append("challenge backfire cost")
		Profiler.close(reward_span)
	# The premise's agreement gates its protect / believed-role preference (Mind).
	if not state.has("presentation_agreement"):
		state.presentation_agreement = {}
	state.presentation_agreement[key] = float(assessment.agreement)
	g.w.defer_beliefs = was_def_trust
	if not trust_refresh_notes.is_empty():
		if not was_def_trust:
			g.w.pending_beliefs = g.w.pending_beliefs.filter(func(p): return not is_same(p[0], n) and (n.shadow == null or not is_same(p[0], n.shadow)))
		Mind.refresh_beliefs(g.w, n, " (%s)" % ", ".join(PackedStringArray(trust_refresh_notes)))
		if n.is_evil() or was_def_trust:
			Mind._refresh_ledger_preferences(g.w, n)
	else:
		Mind._refresh_ledger_preferences(g.w, n)
	var presented_hubs: Array = root.get("workshop_case", {}).get("circumstantial", [])
	var hub_canonical_tail: String = ""
	var hub_voiced_tail: String = ""
	if not presented_hubs.is_empty() and not self_support and not repeated:
		var post_s1_view: Dictionary = {}
		for pid in state.outside:
			post_s1_view[pid] = clampf(float(state.outside[pid]) + float(state.requested.get(pid, 0.0)), 0.0, 1.5)
		var smear: Dictionary = Circumstantial.evaluate_smear_backlash(
			plan.prepared.view,
			presented_hubs,
			state.outside,
			state.requested,
			post_s1_view,
			n.npc_trust,
			n.id,
			state.get("public_good", []),
			root.get("workshop_case", {}).get("disputes", [])
		)
		if smear.penalty > 0.0:
			if not state.has("smear_penalized"):
				state.smear_penalized = {}
			if not state.smear_penalized.has(signature):
				state.smear_penalized[signature] = true
				var was_def_smear: bool = g.w.defer_beliefs
				g.w.defer_beliefs = true
				Mind.set_trust(g.w, n, n.trust - smear.penalty, "the Demonologist padded a case with thin circumstantial smears")
				g.w.defer_beliefs = was_def_smear
				if not was_def_smear:
					g.w.pending_beliefs = g.w.pending_beliefs.filter(func(p): return not is_same(p[0], n) and (n.shadow == null or not is_same(p[0], n.shadow)))
				Mind.refresh_beliefs(g.w, n, " (circumstantial smear backlash)")
			var smear_fb: String = "Thin guilt-by-association doesn't make a case for me."
			if stance_subject != n.id:   # about themselves, the denial stands alone, as evil's does (playtest 38229, finding 1)
				hub_canonical_tail = " " + smear_fb
				hub_voiced_tail = " " + Mind.Dialogue.voice_line(n.id, "circumstantial_smear_pushback", smear_fb)
				text += hub_voiced_tail
		elif stance_subject != "" and float(state.get("circumstantial_applied", {}).get(stance_subject, 0.0)) > 0.0 and g.w.by_id.has(stance_subject):
			var s_name: String = g.w.by_id[stance_subject].name
			var hub_fb: String = "Taken with the rest of your case, those surrounding circumstances make %s harder to wave away." % s_name
			hub_canonical_tail = " " + hub_fb
			hub_voiced_tail = " " + Mind.Dialogue.voice_line(n.id, "circumstantial_hub_landed", "Taken with the rest of your case, those surrounding circumstances make {target} harder to wave away.", {"target": s_name})
			text += hub_voiced_tail
	if root.conclusion.type == "suspicious" and direction == "deduction" and not self_support:
		_suspicious_pressure(g, n, root, snapshot, venue, listener_key, key)
	if not state.has("discussion"):
		state.discussion = {}
	# Trust rewards are part of the new starting inputs on a repeat.
	state.discussion[signature] = _discussion_inputs(g, n, snapshot)
	if speak and not n.silenced:
		if not state.has("delivered"):
			state.delivered = {}
		state.delivered[delivery_key] = state.discussion[signature]
	var base_canonical: String = text
	if hub_voiced_tail != "" and base_canonical.ends_with(hub_voiced_tail):
		base_canonical = base_canonical.substr(0, base_canonical.length() - hub_voiced_tail.length()) + hub_canonical_tail
	if trapped_out and base_canonical.begins_with(trapped_voiced):
		base_canonical = trapped_canonical + base_canonical.substr(trapped_voiced.length())
	var tic_mem: Dictionary = Mind._tic_memory(n) if (speak and not n.silenced and not n.is_shadow) else {}
	var spoken_line: Dictionary
	var causes: Dictionary = {}
	var reason: Dictionary = {}
	if trapped_out:
		spoken_line = {"speaker": n.id, "name": n.name, "text": text, "statement": base_canonical}
	elif self_support:
		spoken_line = Presentations.render_self_support(n, self_support_variant, base_canonical, tic_mem)
	elif repeated_same_audience:
		spoken_line = Presentations.render_repeat(n, venue != "private", base_canonical, tic_mem, PresentationReply.Deduction.spoken_type(root.conclusion))
	else:
		reason = _reply_reason(judged_before, judged_after, plan.prepared.view, stance_subject, stance_before, stance_after, snapshot.selected)
		var answer := func(why: Dictionary) -> Dictionary:
			return Presentations.render_workshop_reply(g.w, n, Presentations.with_cause(root.conclusion, root.get("workshop_case", {})), targets, assessment, plan.prepared.view, snapshot, voiced_stance, already_aligned and not fell, fresh.is_empty() and not fell, base_canonical, tic_mem, _partial_vote_gap(g, n, root.conclusion, targets, voiced_stance),
				_vote_beside_answer(g, n, root.conclusion, targets, voiced_stance, hang_before),
				why, unmoved)
		spoken_line = answer.call(reason)
		if n.is_shadow:   # for its evil self, should it answer otherwise (Presentations.render_evil_override)
			causes = _causes_each_way(judged_before, judged_after, plan.prepared.view, stance_subject, snapshot.selected)
			if str(reason.get("kind", "")) == "beside_own":
				causes["unexplained"] = str(answer.call({}).text)   # without it (PresentationReply.hides_what_it_knew)
		if hub_voiced_tail != "":
			spoken_line["text"] = str(spoken_line["text"]) + Mind.Dialogue.apply_tics(n.id, hub_voiced_tail, tic_mem)
			if causes.has("unexplained"):
				causes.unexplained += Mind.Dialogue.apply_tics(n.id, hub_voiced_tail, tic_mem)
	var descriptor_special: String = text if trapped_out else base_canonical
	var descriptor = {"kind": "argument", "key": signature, "facts": snapshot.selected, "stance": voiced_stance,
		"claim": card.get("text", "the presented case"), "target_id": root.conclusion.get("a", ""), "special": descriptor_special, "voiced_text": spoken_line["text"],
		"voiced_reply_key": str(spoken_line.get("reply_key", "")), "voiced_named": spoken_line.get("reply_named", []), "voiced_vote": str(spoken_line.get("vote_reply", "")),
		"voiced_reason": bool(spoken_line.get("gave_reason", false))}
	if repeated_same_audience:
		descriptor["same_again"] = true
	var lines: Array = [spoken_line] if speak and not n.silenced else []
	var trapped_facts: Array = []
	if trapped_out and speak and not n.silenced:
		# "Fine, I was out", then why, if they're open enough (Michael, Nov 18): the day's
		# disclosure tier, no new number. Tier 1, or no honest reason, and the line stands alone.
		var tier: int = Mind._target_tier(g.w, n)
		var why: Dictionary = {}
		if tier >= 2:
			why = preload("res://sim/mind_podium.gd").press_night(g.w, n, trapped_night, true, true) if venue != "private" else Mind.MindPress.trapped_explanation(g.w, n, trapped_night)
			if venue != "private":
				load("res://sim/own_face.gd").tell_now(g.w, n, why.lines, why.facts)
				load("res://sim/stayed_in.gd").answer_now(g.w, n, why.lines, why.facts)
		g.w.dlog.think(n.id, "admit_out", "Caught out of a home alibi (tier %d): %s." % [tier, "explains the night" if not why.get("lines", []).is_empty() else "says only that being out isn't wicked"])
		lines.append_array(why.get("lines", []))
		trapped_facts = why.get("facts", [])
	g.w.dlog.trace_event("workshop_presentation", n.id, root.conclusion.get("a", ""),
		{"venue": venue, "key": key, "agreement": assessment.agreement, "stance": assessment.stance,
		"reading_challenges": assessment.get("reading_challenges", []),
		"repeated": repeated, "fresh": fresh, "claims": assessment.claims, "response": text,
		"reasoning": assessment.reasoning, "theory": assessment.theory, "cognition": cognitive_inputs,
		"quoted": state.get("quoted", []), "trust_before": trust_before, "trust_after": n.trust,
		"pressure_delta": n.pressure - pressure_before, "requested": state.requested,
		"circumstantial_requested": state.get("circumstantial_requested", {})}, "One assessment controls supported presentation and shared belief ownership.")
	# The badge the player saw and the claim's type, for the sweep's case-reach counter (Michael,
	# Dec 20: case reach by badge, with Lantern's "read backwards"). Log only; nothing reads it back.
	# `reply_key`: the reply's voice key, so the sweep can count "I lost the thread" answers
	# (`present_lost_thread`, Presentations.render_workshop_reply; Michael, Dec 20, with Quill). Log only.
	var stance_data: Dictionary = {"key": signature, "stance": voiced_stance, "scoped_stance": assessment.stance,
		"evil": false, "repeat": repeated, "model": "shared", "badge": str(snapshot.get("lift_cat", "")),
		"claim": str(root.conclusion.get("type", "")), "reply_key": str(spoken_line.get("reply_key", "")),
		"reason": str(reason.get("kind", "")) if bool(spoken_line.get("gave_reason", false)) else ""}   # log only
	# The case's own stored push on its target, as this listener weighs its cards (Lantern, Dec 20:
	# "cases the town reads backwards" — the cards' say, apart from the refresh's other terms). Log only.
	var push_target: String = str(root.conclusion.get("a", root.conclusion.get("target", "")))
	for ce in g._workshop_evaluations.get(listener_key, {}).get("proposal", {}).get("connections", {}).get("cases", {}).get("entries", []):
		if str(ce.get("key", "")) == "case:" + str(key):
			stance_data["case_push"] = float(ce.get("lean", {}).get(push_target, 0.0))
	# How far the case's own cards moved the listener on its target. `case_push` is only what the case adds
	# beyond them, so it's 0 for a case made of sightings, traces and kills, which are always judged
	# together: that read as "this case did nothing" (playtest 38229, case #156; Lantern and Quill). Log only.
	if push_target != n.id:
		stance_data["cards_push"] = cards_push(items_before, items_after, snapshot.selected, push_target)
	if stance_after >= 0.0:
		# The values the voiced stance was read from, before later refreshes in this command (the
		# trust cost, a smear's backlash) move the belief again: the I2 probe's reject_reason reads
		# them (Codex on #1036). Log only; nothing reads it back.
		stance_data.merge({"belief_before": stance_before, "belief_after": stance_after, "nothing_new": fresh.is_empty(),
			"stored_before": raw_before, "stored_after": raw_after,
			"chance_before": acting_before, "chance_after": acting_after})
	g.w.dlog.add("argument_stance", n.id, root.conclusion.get("a", ""), stance_data)
	# A public case they said they accepted: if they then vote no on that person, they say
	# why (meeting plan M2d, vote resistance lines).
	var ctype: String = str(root.conclusion.get("type", ""))
	var ctarget: String = str(root.conclusion.get("a", root.conclusion.get("target", "")))
	if venue != "private" and voiced_stance == "accept" and ctarget != "" and ctype in ["evil", "demon", "suspicious"]:
		if not n.dialogue_memory.has("accepted_cases"):
			n.dialogue_memory["accepted_cases"] = {}
		n.dialogue_memory["accepted_cases"][ctarget] = {"day": g.w.day, "key": key}
	# A public case that caught the target in a home lie, which they granted (accepted, or
	# took partly): if they then vote no, they say they believe the lie but won't hang for it
	# (lie severity, the vote side; since #210 a caught home lie is evidence, not proof).
	if venue != "private" and voiced_stance in ["accept", "partial"] and ctarget != "" and ctype in ["evil", "demon", "suspicious"] \
			and Mind.catches_home_lie(plan.prepared.view, _weighed(assessment), ctarget):
		if not n.dialogue_memory.has("granted_lies"):
			n.dialogue_memory["granted_lies"] = {}
		# The case's key, so a withdrawn case takes the grant with it (Codex P2 on #215).
		n.dialogue_memory["granted_lies"][ctarget] = {"day": g.w.day, "key": key}
	var result = {"lines": lines, "facts": trapped_facts, "agreement": assessment.agreement, "repeated": repeated,
		"dialogue": descriptor, "workshop": true, "assessment": assessment, "causes": causes}
	g._workshop_repeats[repeat_key] = {"input": state.discussion[signature], "result": result.duplicate(true)}
	return result

## For a listener the case moved only partway: how far its vote to hang the case's one subject
## still falls short, right after the case (MindVote.dry_vote's margin, below zero), or null when
## it would vote yes, the vote can't be read, or the case isn't an accusation of one person. Picks
## the partial reply that says the vote hasn't moved (Michael, Dec 15). The dry vote reads beliefs
## as they stand and restores the random stream, the log and the meeting, so nothing changes but
## the words.
static func _partial_vote_gap(g, n, conclusion: Dictionary, targets: Array, voiced_stance: String):
	if voiced_stance != "partial":
		return null
	var dv: Dictionary = _hang_vote(g, n, conclusion, targets)
	if dv.is_empty() or bool(dv.get("yes", false)) or dv.get("margin") == null:
		return null
	if _evil_means_otherwise(g, n, conclusion, targets, false):
		return null
	return float(dv.margin)

## Whether evil, speaking through its good self `n`, means to vote other than that good self would (`good_yes`) on the
## case's subject. It then doesn't say how it will vote: it gives the plain answer (Michael, Dec 27; playtest 70821).
static func _evil_means_otherwise(g, n, conclusion: Dictionary, targets: Array, good_yes: bool) -> bool:
	var host = g.w.by_id.get(n.id) if n.is_shadow else null
	if host == null or not host.is_evil():
		return false
	var subject: String = str(targets[0]) if targets.size() == 1 else str(conclusion.get("a", conclusion.get("target", "")))
	return preload("res://sim/mind_vote.gd").evil_means_to_hang(g.w, host, subject, good_yes) != good_yes

## The listener's vote to hang the one person a case accuses, as a dry run (MindVote.dry_vote), or {}
## when the case isn't an accusation of one living person other than them.
static func _hang_vote(g, n, conclusion: Dictionary, targets: Array) -> Dictionary:
	# An evil listener speaking through its cover reaches here as its shadow (its good self), and
	# uses the same lines, from the good self's vote (Michael, Dec 16: evil speaking through cover
	# uses the same partial-move replies). Only a bare evil mind, which never voices a good reply,
	# is left out.
	if targets.size() > 1 or (n.is_evil() and not n.is_shadow):
		return {}
	if str(conclusion.get("type", "")) not in Presentations.PARTIAL_VOTE_TYPES:
		return {}
	# A filed case comes with no targets: its subject is the conclusion's.
	var subject: String = str(targets[0]) if targets.size() == 1 else str(conclusion.get("a", conclusion.get("target", "")))
	var t = g.w.by_id.get(subject)
	if t == null or not t.alive or subject == n.id:
		return {}
	return preload("res://sim/mind_vote.gd").dry_vote(g.w, n, subject)

## What holds a vote back that no better case would change: fear of the Revenant's curse, a claimed
## Ill-Omened, or someone they'd sooner hang on the block.
const VOTE_COSTS_NOT_EVIDENCE = ["revenant_curse", "ill_omened_cost", "prefers_block"]

## Where the answer alone would mislead about the vote (Michael, Dec 22): "no_hang" when they accept the
## case but wouldn't hang its subject on it, "would_hang" when they turn it down but meant to hang them
## before it and still do, else "". "Not enough to hang them" asks for more evidence, so it's not said when
## evidence isn't what holds them back: one of the costs above, or a Martyr keeping its declaration open
## (no margin). Nothing changes but the words.
static func _vote_beside_answer(g, n, conclusion: Dictionary, targets: Array, voiced_stance: String, hang_before: bool) -> String:
	if voiced_stance not in ["accept", "reject"]:
		return ""
	var dv: Dictionary = _hang_vote(g, n, conclusion, targets)
	if dv.is_empty():
		return ""
	var yes: bool = bool(dv.get("yes", false))
	if voiced_stance == "reject":
		return "would_hang" if hang_before and yes and not _evil_means_otherwise(g, n, conclusion, targets, true) else ""
	if yes or dv.get("margin") == null:
		return ""
	var margin: float = float(dv.margin)
	for k in VOTE_COSTS_NOT_EVIDENCE:
		margin -= float(dv.get("parts", {}).get(k, 0.0))
	return "no_hang" if margin < 0.0 and not _evil_means_otherwise(g, n, conclusion, targets, false) else ""

## The cards a listener weighed and believed: what they attended to, less the reports their
## own knowledge rejected (as the jury drops them; Codex P2 on #215).
static func _weighed(assessment: Dictionary) -> Array:
	var reasoning: Dictionary = assessment.get("reasoning", {})
	var rejected: Array = reasoning.get("private_checks", {}).get("rejected", [])
	return reasoning.get("considered", []).filter(func(id): return not (id in rejected))

## Replies must match beliefs (BACKLOG, decided Oct 26). The scoped reply and the belief
## refresh are separate assessments with different attention, so a listener could say
## "I couldn't follow it" while their suspicion moved as if convinced (54875). The stance
## they voice now comes from how far the refresh actually moved the subject; the scoped
## reply only supplies the reasons. Nothing here changes a belief, only the words.
const STANCE_MOVE = Tuning.Workshop.STANCE_MOVE   # suspicion moved toward the claim
const STANCE_SLIP = 0.005  # a fall this small is noise, not a change of mind
const STANCE_RANK = {"reject": 0, "partial": 1, "accept": 2}
## Scoped openings that only state a stance (dropped when the belief says otherwise). Any
## other opening is a reason, and stays.
const STANCE_ONLY = [
	"Taken together, those reports convince me.",
	"Those reports convince me, though another explanation is still possible.",
	"That moves me, but the reports also allow another explanation.",
	"I can see that possibility, but it doesn't settle much for me.",
	"I can see that possibility, but the reports also allow another explanation.",
	"Those reports don't change my view of that.",
	"These observations make your explanation convincing to me, though an alternative remains logically possible.",
	"Your explanation fits what I considered. I am provisionally persuaded, but I have not checked another explanation.",
	"I found your explanation coherent, but I am not convinced by its support. I have not checked another explanation.",
	"Your explanation fits what I considered, and none of the alternatives I checked held up.",
	"I found your explanation coherent, though I am not yet convinced by its support.",
	"The supplied evidence weighs against that conclusion.",
	"The evidence I considered weighs against this conclusion; my search was limited.",
	"The reports I considered point away from that conclusion.",
	"The accounts I considered conflict with each other, and do not establish that conclusion.",
	"I checked another explanation that also fits, but the movement evidence makes your explanation more convincing. This is persuasion, not a proof that the alternative is impossible.",
	"I checked another explanation that also fits, but the trace evidence makes your explanation more convincing. This is persuasion, not a proof that the alternative is impossible.",
	"I checked another explanation that also fits, but the movement and trace evidence makes your explanation more convincing. This is persuasion, not a proof that the alternative is impossible.",
]

## Premises pass step 2: a "suspicious" filing heard at half weight puts the other half on
## its target as pressure, once per filing (target and cards): the average full-weight rise
## across everyone who heard it, scaled by venue. Each new listener updates the average;
## the target gets only the change, so a meeting gives the average and a refiling nothing.
static func _suspicious_pressure(g, n, root: Dictionary, snapshot: Dictionary, venue: String, listener_key: String, key: String = "") -> void:
	var target_id: String = str(root.conclusion.get("a", root.conclusion.get("target", "")))
	if target_id == "" or target_id == n.id or not g.w.by_id.has(target_id):
		return
	var rise: float = _connections_rise(g, listener_key, key, target_id)
	var ids: Array = snapshot.selected.duplicate()
	ids.sort()
	var filing: String = target_id + "|" + ",".join(PackedStringArray(ids))
	var book: Dictionary = g.w.suspicious_pressure
	var entry: Dictionary = book.get(filing, {"sum": 0.0, "count": 0, "applied": 0.0, "venue": venue, "heard": []})
	if n.id in entry.heard:
		return
	if entry.count > 0 and entry.venue != venue:
		return  # pressure comes from the first hearing; telling another audience adds none
	entry.heard.append(n.id)
	entry.sum += rise
	entry.count += 1
	var scale: float = float(Tuning.Workshop.SUSPICIOUS_PRESSURE_PER_RISE.get("private" if venue == "private" else "meeting", 1.0))
	var due: float = scale * connections_pressure(entry.sum / float(entry.count))
	var delta: float = due - float(entry.applied)
	entry.applied = due
	book[filing] = entry
	var target = g.w.by_id[target_id]
	if not is_zero_approx(delta):
		target.pressure = maxf(0.0, target.pressure + delta)
		g.w.dlog.trace_event("value_change", target_id, n.id, {"quantity": "pressure", "delta": delta, "rise": rise, "filing": filing, "venue": venue},
			"A suspicious case presses its subject to explain (premises step 2)")

## The pressure (at a meeting) for an average rise, under the connections model.
static func connections_pressure(average_rise: float) -> float:
	return minf(Tuning.Workshop.SUSPICIOUS_PRESSURE_CONNECTIONS_CAP, Tuning.Workshop.SUSPICIOUS_PRESSURE_CONNECTIONS_SCALE * maxf(0.0, average_rise))

## The rise under the connections model (workshop/connections.gd): how far the case's
## cards, alone and together, lift its subject for this listener. It is their chance now
## against their chance with what those cards say taken away (the entry's "points").
## It doesn't depend on the case's weight, so the same cards under "suspicious" press
## whether or not an earlier case already argued them. Read from the applied refresh.
static func _connections_rise(g, listener_key: String, key: String, target_id: String) -> float:
	var res: Dictionary = g._workshop_evaluations.get(listener_key, {}).get("proposal", {}).get("connections", {})
	if not res.get("posterior", {}).has(target_id):
		return 0.0
	for entry in res.get("cases", {}).get("entries", []):
		if str(entry.key) == "case:" + key:
			var chance: float = float(res.posterior[target_id])
			if chance <= Connections.FIXED or chance >= 1.0 - Connections.FIXED:
				return 0.0
			var without: Dictionary = {}
			for p in entry.get("points", {}):
				without[p] = -float(entry.points[p])
			return maxf(0.0, chance - held_back_chance(res.posterior, without, target_id))
	return 0.0

## The target's chance with leans added for everyone (`withheld`), renormalised as
## Connections.combine does: one common shift over the people still in question keeps their
## chances summing as before (the evil count); settled people stay put (Codex on #153).
static func held_back_chance(posterior: Dictionary, withheld: Dictionary, target_id: String) -> float:
	var open: Array = posterior.keys().filter(func(p): return float(posterior[p]) > Connections.FIXED and float(posterior[p]) < 1.0 - Connections.FIXED)
	if target_id not in open:
		return float(posterior.get(target_id, 0.0))
	var total: float = 0.0
	var scores: Array = []
	for p in open:
		total += float(posterior[p])
		scores.append(Connections.logit(float(posterior[p])) + float(withheld.get(p, 0.0)))
	var shift: float = Connections.common_shift(scores, total)
	return Connections.chance(scores[open.find(target_id)] + shift)

## The belief a stance is read from: the listener's stored suspicion bounded as every consumer
## sees it (Mind.susp). The stored vector is an exact, reversible sum and may sit below 0 when a
## case's earlier effect is taken back (workshop/jury.gd), so a move from -0.11 to -0.05 read raw
## would count as 6 points toward evil though the belief stayed at 0 (agency narrative check B5,
## Coroner, Dec 15). Unlike Mind.susp, a Workshop "public good" listener's view isn't zeroed here:
## the stance is about what the case did to their belief.
## The listener's acting chance that `subject` is evil, from its last connections refresh
## (proposal.connections.posterior), or -1 if it has none. Log only.
static func _acting_chance(g, listener_key: String, subject: String) -> float:
	return float(g._workshop_evaluations.get(listener_key, {}).get("proposal", {}).get("connections", {}).get("posterior", {}).get(subject, -1.0))

## The items the listener's last connections refresh judged (each [{"key", "cards", "lean"}]). Log only.
static func _judged_items(g, listener_key: String) -> Array:
	return _judged(g, listener_key).get("items", [])

## The listener's last connections refresh, whole.
static func _judged(g, listener_key: String) -> Dictionary:
	return g._workshop_evaluations.get(listener_key, {}).get("proposal", {}).get("connections", {})

## What moved this listener, for its reply (ReplyReason.of), or {}: `stance_after` is below 0 when no belief was read.
static func _reply_reason(before: Dictionary, after: Dictionary, view: Dictionary, subject: String, stance_before: float, stance_after: float, cited: Array) -> Dictionary:
	if stance_after < 0.0:
		return {}
	return ReplyReason.of(before, after, view, subject, stance_after - stance_before, cited)

static func _causes_each_way(before: Dictionary, after: Dictionary, view: Dictionary, subject: String, cited: Array) -> Dictionary:
	return {"up": ReplyReason.toward(before, after, view, subject, true, cited), "down": ReplyReason.toward(before, after, view, subject, false, cited),
		"held": {"up": ReplyReason.held(after, view, subject, true, cited), "down": ReplyReason.held(after, view, subject, false, cited)}}

## How much more the items connected to these cards say against `target` in `after` than in `before`, in
## the judge's log-odds (attention included, the acting squash not). A card the listener already held
## counts only for what hearing it again adds. Items are matched by card, not by key, and the set of cards
## grows until it holds every item it touches on either side, so whatever didn't change cancels: a
## teller's second reading makes a new item of both, and a Hexer's "day" item overlaps the ordinary items
## of its cards (Codex on #1301, twice). Log only.
static func cards_push(before: Array, after: Array, ids: Array, target: String) -> float:
	var touched: Dictionary = {}
	for it in after:
		if it.cards.any(func(id): return id in ids):
			for id in it.cards:
				touched[id] = true
	var size: int = -1
	while size != touched.size():
		size = touched.size()
		for it in before + after:
			if it.cards.any(func(id): return touched.has(id)):
				for id in it.cards:
					touched[id] = true
	var out: float = 0.0
	for it in after:
		if it.cards.any(func(id): return touched.has(id)):
			out += float(it.lean.get(target, 0.0))
	for it in before:
		if it.cards.any(func(id): return touched.has(id)):
			out -= float(it.lean.get(target, 0.0))
	return out

static func bounded_suspicion(n, subject: String, missing: float = 0.1) -> float:
	return clampf(float(n.suspicion.get(subject, missing)), 0.0, Tuning.Mind.MAX_SUSPICION)

## How far the belief moved toward the claim (negative: away from it).
static func belief_toward(kind: String, before: float, after: float) -> float:
	return (before - after) if kind in ["good", "marked"] else (after - before)

## Whether someone with this suspicion of the subject already believes a claim of this kind.
static func holds_claim(kind: String, suspicion: float) -> bool:
	return suspicion <= 0.15 if kind in ["good", "marked"] else suspicion >= 0.48

## Whether a listener already believed a case and believes it now, for the room strip. Only a
## claim about someone's alignment can be read off their suspicion: "X is not the Demon" isn't
## believed because X looks evil (Codex on #898). An evil listener whose public answer departs
## from their good cover's stands where they said they stand, not where the cover does: their
## rejection of a case against a teammate mustn't read as "I thought as much" (Codex on #898).
static func room_standing(kind: String, before: float, after: float, masked: bool = false) -> Dictionary:
	if masked or kind not in ["evil", "demon", "suspicious", "good", "marked"]:
		return {"held": false, "holds": false}
	return {"held": holds_claim(kind, before), "holds": holds_claim(kind, after)}

static func belief_stance(kind: String, before: float, after: float) -> String:
	var toward: float = belief_toward(kind, before, after)
	if toward >= STANCE_MOVE.accept:
		return "accept"
	return "partial" if toward >= STANCE_MOVE.partial else "reject"

static func _belief_stance_text(g, n, kind: String, subject: String, before: float, scoped: String, text: String, nothing_new: bool = false) -> String:
	if kind not in ["evil", "demon", "suspicious", "good", "marked"]:
		return text  # lie calls and the like say nothing about one person's alignment
	var after: float = bounded_suspicion(n, subject)
	var believed: String = belief_stance(kind, before, after)
	g.w.dlog.trace_event("stance_from_belief", n.id, subject, {"kind": kind, "before": before, "after": after,
		"scoped": scoped, "believed": believed}, "The voiced stance follows the belief refresh; the scoped reply gives the reasons.")
	if believed == scoped:
		return text
	var reasons: String = text
	for lead_s in STANCE_ONLY:
		if reasons.begins_with(lead_s):
			reasons = reasons.substr(lead_s.length()).strip_edges()
			break
	if believed == "reject":
		reasons = Shared.Jury.strip_accept_persuasion_tail(reasons)
	var name: String = g.w.by_id[subject].name
	var lead: String
	match believed:
		"accept":
			lead = "it does change how I see %s." % name
		"partial":
			lead = "it moves me a little on %s." % name
		_:
			var already: bool = before <= 0.15 if kind in ["good", "marked"] else before >= 0.48
			if nothing_new and belief_toward(kind, before, after) > -STANCE_MOVE.partial:
				lead = "I'd already taken that into account."
			elif already:
				lead = "I'd already come to that about %s." % name
			else:
				lead = "it doesn't change my mind about %s." % name
	if reasons == "":
		return lead[0].to_upper() + lead.substr(1) if believed != "reject" or lead.begins_with("I'd") else "It holds together, but " + lead
	if STANCE_RANK[believed] > STANCE_RANK[scoped]:
		return reasons + " Even so, " + lead
	return reasons + (" " + lead if lead.begins_with("I'd") else " So " + lead)

static func _signature(snapshot: Dictionary) -> String:
	var root: Dictionary = snapshot.arguments.filter(func(a): return a.board_number == snapshot.root)[0]
	var choices: Dictionary = root.get("workshop_case", {}).duplicate(true)
	choices.erase("version")
	var ids: Array = snapshot.selected.duplicate()
	ids.sort()
	return JSON.stringify(Evidence.canonical([root.conclusion, ids, choices])).sha256_text()

static func _discussion_inputs(g, n, snapshot: Dictionary) -> String:
	var state: Dictionary = n.workshop_state
	var cognition = [state.get("reasoning_mode", "bounded"), n.traits.get("insight", 0.5),
		state.get("confidence_mode", "scale"), n.traits.get("confidence", 0.5)]
	# An evil soul's good self takes its trust from the real soul each time (MindShadow._shadow_sync), so
	# what this case itself did to that trust is gone by the next telling: read the real soul's, or the
	# same case told twice looks new to it (playtest 38229, finding 1).
	var trust: float = g.w.by_id[n.id].trust if n.is_shadow else n.trust
	return JSON.stringify(Evidence.canonical([state.get("outside", n.suspicion), state.get("facts", []),
		state.get("attention_focus", []), state.get("source_doubt", {}), trust, n.npc_trust, n.role, snapshot.public_events, cognition])).sha256_text()

static func _snapshot(g, n, card: Dictionary, targets: Array, direction: String, venue: String) -> Dictionary:
	if direction == "deduction":
		if card.get("n", 0) <= 0 or card.n > g.board.size():
			return {}
		if g.board[card.n - 1].get("conclusion", {}) != card.conclusion or g.board[card.n - 1].get("supports", []) != card.supports or g.board[card.n - 1].get("workshop_case", {}) != card.get("workshop_case", {}):
			return {} # Do not assess a stale wrapper as though it were the current filed case.
		return Bridge.capture(g, [card.n], n.id, venue, n)
	if targets.is_empty():
		return {}
	if card.get("kind") == "deduction":
		if card.get("n", 0) <= 0 or card.n > g.board.size() or g.board[card.n - 1].get("supports", []) != card.get("supports", []) or g.board[card.n - 1].get("conclusion", {}) != card.get("conclusion", {}) or g.board[card.n - 1].get("workshop_case", {}) != card.get("workshop_case", {}):
			return {} # A relay of an old wrapper must not learn a later board revision.
		var cited = Bridge.capture(g, [card.n], n.id, venue, n)
		cited.root = -1
		cited.arguments.append({"board_number": -1, "conclusion": {"type": "good" if direction == "defend" else "suspicious", "a": targets[0]}, "supports": [card.n]})
		for i in range(1, targets.size()):
			cited.arguments.append({"board_number": -2 - i, "conclusion": {"type": "good" if direction == "defend" else "suspicious", "a": targets[i]}, "supports": [card.n]})
		return cited
	var input = Bridge.capture(g, [], n.id, venue, n)
	var receipt = Evidence.normalize_card(card)
	input.evidence.append(receipt)
	input.selected = [receipt.id]
	input.board_map[str(card.get("n", 0))] = receipt.id
	input.root = -1
	input.arguments = [{"board_number": -1, "conclusion": {"type": "good" if direction == "defend" else "suspicious", "a": targets[0]}, "supports": [card.get("n", 0)]}]
	for i in range(1, targets.size()):
		input.arguments.append({"board_number": -2 - i, "conclusion": {"type": "good" if direction == "defend" else "suspicious", "a": targets[i]}, "supports": [card.get("n", 0)]})
	return input

## Premises step 3: did a challenge in this case backfire for this listener, judged like the
## trust reward on the case cards plus their own readings?
static func _challenge_backfired(plan: Dictionary, snapshot: Dictionary, outside: Dictionary, assessment: Dictionary, narrow_cache: Dictionary = {}) -> bool:
	var broad: Array = assessment.get("reading_challenges", [])
	if broad.is_empty():
		return false
	# Always the narrower pass (as for the wrong-premise cost): hearsay can't decide it.
	if not narrow_cache.has("res"):
		narrow_cache["res"] = Shared.response(plan, snapshot, outside, true)
	var narrow: Dictionary = narrow_cache["res"]
	var results: Array = narrow.get("reading_challenges", broad) if not narrow.is_empty() else broad
	return results.any(func(r): return r.get("backfire", false))

## Agreement for the trust reward: the case cards plus the listener's own readings only, not
## hearsay the player may never have heard (premises pass, step 0b). A listener with no
## hearsay in view gets the same number as the reply, so skip the second pass then.
static func _reward_agreement(plan: Dictionary, snapshot: Dictionary, outside: Dictionary, assessment: Dictionary, narrow_cache: Dictionary = {}) -> float:
	var me: String = str(plan.prepared.listener.get("id", ""))
	var considered: Array = assessment.get("reasoning", {}).get("considered", [])
	var extra: bool = plan.prepared.view.cards.any(func(c): return c.id in considered and c.id not in snapshot.selected and not (str(c.get("kind", "")) == "report" and str(c.get("source", "")) == me))
	if not extra:
		return float(assessment.agreement)
	if not narrow_cache.has("res"):
		narrow_cache["res"] = Shared.response(plan, snapshot, outside, true)
	var narrow: Dictionary = narrow_cache["res"]
	return float(narrow.get("agreement", 0.0)) if not narrow.is_empty() else float(assessment.agreement)
