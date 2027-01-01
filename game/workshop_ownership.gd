## Applies a shared belief refresh to a mind: ownership of its cards, the suspicion vector, reasons.
extends RefCounted
const Shared = preload("res://workshop/shared_ledger.gd")
const Bridge = preload("res://game/workshop_bridge.gd")
const Mind = preload("res://sim/mind.gd")
const Profiler = preload("res://workshop/profiler.gd")
const Circumstantial = preload("res://workshop/circumstantial.gd")
const ReasonAttribution = preload("res://workshop/reason_attribution.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")
const Connections = preload("res://workshop/connections.gd")
const Jury = preload("res://workshop/jury.gd")
const OwnGiftDoubt = preload("res://workshop/own_gift_doubt.gd")
const Gifts = preload("res://sim/gifts.gd")
const Chronology = preload("res://workshop/chronology.gd")
const Activity = preload("res://workshop/live_activity.gd")

## One shared belief refresh: prepare the plan ("before"), then re-prepare with its source
## doubt if that changed and apply it ("after"). One call since meeting plan M2's cleanup.
static func refresh(g, n) -> void:
	for phase in ["before", "after"]:
		var span = Profiler.open("ownership_" + phase)
		_refresh(g, n, phase)
		Profiler.close(span)

static func _candidate_outside(n, state: Dictionary) -> Dictionary:
	var out: Dictionary = n.suspicion.duplicate(true)
	if state.get("active", false):
		var outside: Dictionary = state.get("outside", {})
		var requested: Dictionary = state.get("requested", {})
		for id in outside:
			# Preserve direct assignments too (ordinary adjustments go through
			# Mind.adjust and already maintain the outside layer).
			var expected: float = outside[id] + requested.get(id, 0.0) + state.get("circumstantial_requested", {}).get(id, 0.0)
			var before: float = n.suspicion.get(id, expected)
			var external_change: float = before - expected
			# Preserve the exact stored baseline when nothing changed. Adding
			# then subtracting the same float introduced rounding drift, which
			# broke exact cache/repetition keys and fed priors on every refresh.
			out[id] = outside[id] if absf(external_change) < 0.000000001 else outside[id] + external_change
	return out

## Judges the readings the plan holds that this NPC hasn't judged yet (Social.reading_confirm_trust)
## on its chances from the previous refresh. True when its trust in a teller moved.
static func _confirm_readings(g, n, key: String, plan: Dictionary) -> bool:
	var prior_chances: Dictionary = g._workshop_evaluations.get(key, {}).get("proposal", {}).get("connections", {}).get("posterior", {})
	var know: Dictionary = plan.prepared.listener.get("knowledge", {})
	return load("res://sim/social.gd").reading_confirm_trust(g.w, n, plan.prepared.view,
		load("res://workshop/jury.gd")._eval_listener(plan.prepared.listener, know.get("own_reports", [])), prior_chances)

## True when a kept burden strength was worked out again (workshop/burden_case.gd `stale`).
static func _reweigh_burdens(plan: Dictionary, presentations: Dictionary, ledger: Dictionary, manual: Dictionary) -> bool:
	var changed := false
	for k in presentations:
		var kept: Dictionary = presentations[k].get("burden_strength", {})
		if kept.is_empty() or not Shared.BurdenCase.stale(plan, ledger, kept, manual):
			continue
		var claims: Array = Shared.secret_claims(presentations[k]).filter(func(c): return c.get("holds", false))
		presentations[k]["burden_strength"] = Shared.BurdenCase.strength(plan, str(k), claims, ledger, Shared.holder_word_id, kept, manual)
		changed = true
	return changed

static func _refresh(g, n, phase: String) -> void:
	if g._workshop_busy:
		return
	var state: Dictionary = n.workshop_state
	var key = n.id + (":cover" if n.is_shadow else ":good")
	if phase == "before":
		g._workshop_plans.erase(key)
		var cand_outside: Dictionary = _candidate_outside(n, state)
		var input = Bridge.capture(g, [], n.id, "private", n)
		input.listener.suspicion = cand_outside.duplicate(true)
		var plan = Shared.prepare(input, state.get("presentations", {}), n.ledger, state.get("withdrawn", {}), state.get("attention_focus", []))
		# Confirming readings (Michael, Nov 19): each new reading is judged on the chances from
		# before this refresh, and the trust it earns counts in this refresh's solve, so a
		# repeated refresh changes nothing (test_workshop_action). Captured again only when
		# trust moved.
		if plan.ready and _confirm_readings(g, n, key, plan):
			input = Bridge.capture(g, [], n.id, "private", n)
			input.listener.suspicion = cand_outside.duplicate(true)
			plan = Shared.prepare(input, state.get("presentations", {}), n.ledger, state.get("withdrawn", {}), state.get("attention_focus", []))
		state.issues = plan.issues
		if plan.ready:
			g._workshop_plans[key] = plan
		else:
			# Unprepared refresh (legacy retirement phase 3, Nov 3): keep the last good shared vector and log the issue.
			unprepared(g, n, "ownership_before", plan.issues)
	else:
		if not g._workshop_plans.has(key):
			return
		var plan: Dictionary = g._workshop_plans[key]
		var cand_outside: Dictionary = _candidate_outside(n, state)
		var manual_sd: Dictionary = state.get("manual_source_doubt", {})
		var pre_bundle: Dictionary = SourceDoubt.derive(plan, n.ledger, manual_sd)
		# Re-prepare with the source doubt the first plan implies. When that doubt and the
		# candidate suspicion are exactly what the first plan was prepared with (the common
		# case), preparing again yields the same plan: reuse it (meeting plan M2 cleanup).
		var same_inputs: bool = plan.input.listener.get("source_doubt", {}) == pre_bundle.pre_eval \
			and plan.input.listener.get("suspicion", {}) == cand_outside
		if same_inputs:
			Profiler.count("ownership_prepare_reused")
		else:
			plan.input.listener.source_doubt = pre_bundle.pre_eval.duplicate(true)
			plan.input.listener.suspicion = cand_outside.duplicate(true)
			plan = Shared.prepare(plan.input, state.get("presentations", {}), n.ledger, state.get("withdrawn", {}), state.get("attention_focus", []))
		# "X holds a Burden": a case whose own cards this listener now weighs differently is weighed again.
		if plan.ready and _reweigh_burdens(plan, state.get("presentations", {}), n.ledger, manual_sd):
			plan = Shared.prepare(plan.input, state.get("presentations", {}), n.ledger, state.get("withdrawn", {}), state.get("attention_focus", []))
		state.issues = plan.issues
		if not plan.ready:
			g._workshop_plans.erase(key)
			unprepared(g, n, "ownership_after", plan.issues)
			return
		g._workshop_plans[key] = plan
		state.previous_owned = state.get("owned", {}).duplicate(true)
		if state.get("active", false):
			var removed = {}
			for id in cand_outside:
				var before: float = n.suspicion.get(id, cand_outside[id])
				n.suspicion[id] = cand_outside[id]
				if not is_equal_approx(before, n.suspicion[id]):
					removed[id] = {"from": before, "to": n.suspicion[id], "delta": n.suspicion[id] - before}
			g.w.dlog.trace_event("workshop_retraction", n.id, "", {"removed": removed,
				"previous_owned": state.previous_owned}, "Retract the entire previous joint vector before reassessment; independent suspicion remains.")
		else:
			n.suspicion = cand_outside.duplicate(true)
		state.facts = plan.facts
		state.owners = plan.owners
		state.quoted = plan.quotations.keys()
		state.reason_visibility = _visibility(n, plan.facts)
		state.owned = plan.owned
		var doubt_bundle: Dictionary = pre_bundle if same_inputs else SourceDoubt.derive(plan, n.ledger, manual_sd)
		state.source_doubt = doubt_bundle.full.duplicate(true)
		# Its starting doubt about each night of its own readings (poison and Delusional), the
		# prior the judge starts from (SourceDoubt.self_doubt_prior). What it says aloud reads the
		# judge's posterior, asked when first read (SourceDoubt.self_doubt; OwnGiftDoubt).
		state["self_doubt_prior"] = SourceDoubt.own_doubt(n.id, doubt_bundle.get("honest", {}))
		var started = Time.get_ticks_msec()
		var inputs = [plan.prepared, n.suspicion, doubt_bundle.pre_eval, doubt_bundle.full, plan.marked_questions, doubt_bundle.get("honest", {}), doubt_bundle.get("dishonest", {})]
		var cached: Dictionary = g._workshop_evaluations.get(key, {})
		var cache_hit = cached.get("input") == inputs
		var proposal: Dictionary
		var reason_ctx: Dictionary = {}
		var adjusted: Dictionary = {}
		if cache_hit:
			Profiler.count("union_cache_hit")
			proposal = cached.proposal
			reason_ctx = cached.get("reason_ctx", {})
		else:
			Profiler.count("union_cache_miss")
			var union_span = Profiler.open("joint_effects")
			Shared.last_adjusted = {}
			Shared.keep_adjusted = not (n.is_shadow or n.is_evil())
			proposal = Shared.evaluate(plan, n.suspicion, doubt_bundle.pre_eval, doubt_bundle.full, doubt_bundle.get("honest", {}), doubt_bundle.get("dishonest", null))
			Shared.keep_adjusted = false
			adjusted = Shared.last_adjusted
			Shared.last_adjusted = {}
			Profiler.close(union_span)
			# Deferred attribution inputs ride beside the proposal, never inside it (purge 2a).
			reason_ctx = Shared.last_reason_ctx
			Shared.last_reason_ctx = {}
		state.outside = n.suspicion.duplicate(true)
		# Only the applied total-evidence assessment commits theory memory. Scoped
		# replies and developer/ghost previews operate on copies.
		state.theories = proposal.get("theories", state.get("theories", {})).duplicate(true)
		state.reasoning = proposal.get("reasoning", {}).duplicate(true)
		state.reading_challenges = proposal.get("reading_challenges", []).duplicate(true)
		if proposal.get("action", {}).is_empty():
			state.erase("action")
		else:
			state["action"] = proposal.action.duplicate(true)
		if proposal.get("public_good", []).is_empty():
			state.erase("public_good")
		else:
			state["public_good"] = proposal.public_good.duplicate()
		# Theory commitment is idempotent for the same evidence/baseline. Cache the
		# post-commit input too, so parking a native receipt cannot redo the entire
		# union merely because the first pass filled in its own memory.
		var committed_inputs: Array = inputs.duplicate(true)
		committed_inputs[0].listener.theories = state.theories.duplicate(true)
		# The connections model's core memory is committed the same way: only by this applied
		# refresh (replies and previews read it and leave it alone), and the cached input
		# carries it, so the refresh after next isn't redone over the memory this one filled in.
		if proposal.has("connections") and committed_inputs[0].listener.has("connections"):
			if not state.has("connections"):
				state["connections"] = {}
			state.connections["core"] = proposal.connections.get("core_memory", {}).duplicate(true)
			committed_inputs[0].listener.connections.core = state.connections.core.duplicate(true)
			if proposal.connections.has("plots"):
				state.connections["plots"] = proposal.connections.plots.duplicate(true)
				committed_inputs[0].listener.connections["plots"] = state.connections.plots.duplicate(true)
		# "Was my gift turned?" (Michael, Nov 19): the judge's chance each night's own reading was
		# wrong, from its clash with every card this refresh held. Only its inputs are kept here
		# (OwnGiftDoubt.stage); the judge is asked when something first reads it
		# (SourceDoubt.self_doubt), at most once per refresh, so a refresh nothing asks about
		# costs nothing. A refresh that reuses the evaluation keeps the inputs it had.
		# Only a good NPC's own mind asks it: an evil NPC knows whether it lied, and its cover
		# mind (the good self it plays) never speaks it.
		if n.is_shadow or n.is_evil():
			_clear_own_gift_doubt(n)
		elif not cache_hit:
			_stage_own_gift_doubt(n, proposal, adjusted)
		g._workshop_evaluations[key] = {"input": committed_inputs, "proposal": proposal, "reason_ctx": reason_ctx, "cache_hit": cache_hit}
		state.requested = {}
		state.applied = {}
		for id in proposal.effects:
			if id == n.id or not n.suspicion.has(id):
				continue
			var desired: float = proposal.effects[id].requested
			state.requested[id] = desired
			var old: float = n.suspicion[id]
			n.suspicion[id] = old + desired
			state.applied[id] = n.suspicion[id] - old
			if not is_zero_approx(state.applied[id]):
				g.w.dlog.trace_event("value_change", n.id, id, {"quantity": "suspicion", "from": old,
					"to": n.suspicion[id], "requested_delta": desired, "applied_delta": state.applied[id],
				"ledger_id": "workshop:shared"}, "Shared original reading evidence")
		# Stage 2 Circumstantial Evidence Hub: evaluated once on the frozen post-Stage-1
		# snapshot and stored in its own separately retractable ownership vector.
		state.circumstantial_requested = {}
		state.circumstantial_applied = {}
		state.circumstantial_incidents = {}
		var chubs: Array = plan.get("circumstantial_hubs", [])
		if not chubs.is_empty():
			var post_stage1: Dictionary = {}
			for pid in n.suspicion:
				post_stage1[pid] = clampf(float(n.suspicion[pid]), 0.0, 1.5)
			var stage2: Dictionary = Circumstantial.evaluate_union(
				plan.prepared.view,
				chubs,
				state.outside,
				state.requested,
				post_stage1,
				n.npc_trust,
				n.credibility,
				n.id,
				state.get("public_good", []),
				plan.prepared.listener.knowledge,
				plan.prepared.case.get("disputes", [])
			)
			state.circumstantial_incidents = stage2.get("incidents", {}).duplicate(true)
			for id in stage2.get("requested", {}):
				if id == n.id or not n.suspicion.has(id):
					continue
				var c_des: float = float(stage2.requested[id])
				state.circumstantial_requested[id] = c_des
				var old_c: float = n.suspicion[id]
				n.suspicion[id] = old_c + c_des
				state.circumstantial_applied[id] = n.suspicion[id] - old_c
				if not is_zero_approx(state.circumstantial_applied[id]):
					g.w.dlog.trace_event("value_change", n.id, id, {"quantity": "suspicion", "from": old_c,
						"to": n.suspicion[id], "requested_delta": c_des, "applied_delta": state.circumstantial_applied[id],
						"ledger_id": "workshop:circumstantial"}, "Stage 2 circumstantial hub")
		# Reasons are attributed lazily (reasons_for): most refreshes are never asked for one.
		state.reasons = {}
		state.reasons_pending = true
		g._workshop_reason_ctx[key] = {
			"rctx": reason_ctx,
			"chubs": chubs,
			"view": plan.prepared.view,
			"reasons_done": {},
			"reasons_asked": false,
			# Snapshot live fields read by circumstantial/elimination passes so a suspect asked
			# later sees what it would have seen at the first ask (Lantern on per-target attribution).
			"frozen": {
				"circumstantial_incidents": state.get("circumstantial_incidents", {}).duplicate(true),
				"presentations": state.get("presentations", {}).duplicate(true),
				"requested": state.get("requested", {}).duplicate(true),
				"circumstantial_requested": state.get("circumstantial_requested", {}).duplicate(true),
				"considered": state.get("reasoning", {}).get("considered", []).duplicate(),
				"public_good": state.get("public_good", []).duplicate(),
			},
		}
		state.active = true
		var owned_trace: Dictionary = {"owned": state.owned, "facts": state.facts,
			"owners": state.owners, "requested": state.requested, "applied": state.applied,
			"reasoning": state.reasoning, "reasoning_mode": plan.prepared.listener.reasoning_mode,
			"confidence_mode": plan.prepared.listener.confidence_mode,
			"elapsed_ms": Time.get_ticks_msec() - started, "cache_hit": cache_hit}
		# The connections model: what each held card added, for the why tool.
		if proposal.has("connections"):
			owned_trace["connections"] = Connections.summary(proposal.connections)
		g.w.dlog.trace_event("workshop_ownership", n.id, "", owned_trace, "One joint vector sets suspicion; preferences and role beliefs keep their owners.")

## What this mind's suspicion of `target` really rests on, for the words it gives `audience` (SuspicionCause.of). Worked out when asked, once a refresh.
static func cause_for(g, n, target: String, audience: String, tests: bool, told: Callable, walked: Callable) -> Dictionary:
	var rctx: Dictionary = g._workshop_reason_ctx.get(n.id + (":cover" if n.is_shadow else ":good"), {}).get("rctx", {})
	var ins: Array = rctx.get("inputs", [])
	if ins.size() < 10 or ins[9].is_empty():
		return {}
	if not rctx.has("causes"):
		rctx["causes"] = {}
	var key: String = "%s:%s:%s" % [target, audience, tests]
	if not rctx.causes.has(key):
		rctx.causes[key] = preload("res://workshop/suspicion_cause.gd").of(ins[9], target, n.id, tests, told, walked)
	return rctx.causes[key]

## What eases this mind about `target` (SuspicionCause.easing).
static func easing_for(g, n, target: String, told: Callable) -> Dictionary:
	var ins: Array = g._workshop_reason_ctx.get(n.id + (":cover" if n.is_shadow else ":good"), {}).get("rctx", {}).get("inputs", [])
	return preload("res://workshop/suspicion_cause.gd").easing(ins[9], target, n.id, told) if ins.size() >= 10 and not ins[9].is_empty() else {}

## Attribute this mind's reasons from its latest refresh, once per target when `target` is given
## or across all suspects when empty (purge 2a, deferred; per-target: Argon, Dec 30; case_97629).
## `mode == "if_asked"` returns immediately unless the mind was already asked since its last refresh,
## keeping unasked minds empty for card_weight_against / card_already_weighed and golden captures.
static func reasons_for(g, n, target: String = "", mode: String = "") -> void:
	var state: Dictionary = n.workshop_state
	if not state.get("reasons_pending", false):
		return
	var key = n.id + (":cover" if n.is_shadow else ":good")
	var ctx: Dictionary = g._workshop_reason_ctx.get(key, {})
	if ctx.is_empty():
		if target == "" and mode != "if_asked":
			state.reasons_pending = false
		return
	if mode == "if_asked" and not ctx.get("reasons_asked", false):
		return
	if mode != "if_asked":
		ctx["reasons_asked"] = true
	if not ctx.has("reasons_done"):
		ctx["reasons_done"] = {}
	var done_map: Dictionary = ctx["reasons_done"]
	if target != "" and done_map.has(target):
		return
	var rctx: Dictionary = ctx.rctx
	var ins: Array = rctx.get("inputs", [])
	var pub_good: Array = rctx.get("public_good", [])
	var owners: Dictionary = rctx.get("owners", {})
	var frozen: Dictionary = ctx.get("frozen", {})
	var circ_inc: Dictionary = frozen.get("circumstantial_incidents", state.get("circumstantial_incidents", {}))
	var presentations: Dictionary = frozen.get("presentations", state.get("presentations", {}))
	var requested: Dictionary = frozen.get("requested", state.get("requested", {}))
	var circ_req: Dictionary = frozen.get("circumstantial_requested", state.get("circumstantial_requested", {}))
	var considered: Array = frozen.get("considered", state.get("reasoning", {}).get("considered", []))
	var state_pub_good: Array = frozen.get("public_good", state.get("public_good", []))
	# If a test or caller cleared `computed`, reset per-target tracking too.
	if not rctx.has("computed"):
		rctx["computed"] = {}
		rctx["computed_targets"] = {}
		rctx["computed_all"] = false
		rctx.erase("prep")
		done_map = {}
		ctx["reasons_done"] = done_map
	if target != "":
		if not rctx.get("computed_all", false) and not rctx.computed_targets.has(target):
			if ins.size() >= 9 and not (target in pub_good):
				var ev: Dictionary = ins[7]
				var cx: Dictionary = ins[9] if ins.size() >= 10 else {}
				var self_id: String = str(ins[5].get("id", ""))
				var suspects: Array = ReasonAttribution.suspect_ids_for(ins[0], self_id, ins[8], cx) if not ev.get("impossible", false) else []
				if target in suspects:
					if not rctx.has("prep"):
						rctx["prep"] = ReasonAttribution.prepare_refresh(ins[0], ins[1], ins[2], ins[3], ins[4], ins[5], ins[6], ins[7], ins[8], cx)
					if not rctx.prep.is_empty():
						var raw_one: Dictionary = ReasonAttribution.attribute_target(rctx.prep, target)
						var attached: Dictionary = ReasonAttribution.attach_owners(raw_one, owners, pub_good)
						if attached.has(target):
							rctx.computed[target] = attached[target]
			rctx.computed_targets[target] = true
		var one: Dictionary = {}
		if rctx.computed.has(target):
			one[target] = rctx.computed[target].duplicate(true)
		if circ_inc.has(target):
			ReasonAttribution.append_circumstantial(one, {target: circ_inc[target]}, ctx.chubs, presentations)
		if requested.has(target):
			ReasonAttribution.append_elimination_fallbacks(
				one,
				{target: requested[target]},
				circ_req,
				considered,
				ctx.view,
				n.id,
				state_pub_good
			)
		if one.has(target):
			state.reasons[target] = one[target]
		done_map[target] = true
		ctx["reasons_done"] = done_map
		return
	state.reasons_pending = false
	if not rctx.get("computed_all", false):
		if ins.size() >= 9:
			var cx: Dictionary = ins[9] if ins.size() >= 10 else {}
			if not rctx.has("prep"):
				rctx["prep"] = ReasonAttribution.prepare_refresh(ins[0], ins[1], ins[2], ins[3], ins[4], ins[5], ins[6], ins[7], ins[8], cx)
			if not rctx.prep.is_empty():
				for pid in rctx.prep.suspect_ids:
					if rctx.computed_targets.has(pid):
						continue
					var raw_one: Dictionary = ReasonAttribution.attribute_target(rctx.prep, pid)
					var attached: Dictionary = ReasonAttribution.attach_owners(raw_one, owners, pub_good)
					if attached.has(pid):
						rctx.computed[pid] = attached[pid]
					rctx.computed_targets[pid] = true
		rctx["computed_all"] = true
	var refresh_reasons: Dictionary = rctx.computed.duplicate(true)
	if not circ_inc.is_empty():
		ReasonAttribution.append_circumstantial(refresh_reasons, circ_inc, ctx.chubs, presentations)
	ReasonAttribution.append_elimination_fallbacks(
		refresh_reasons,
		requested,
		circ_req,
		considered,
		ctx.view,
		n.id,
		state_pub_good
	)
	state.reasons = refresh_reasons
	ctx["reasons_done"] = {}

static func unprepared(g, n, point: String, issues: Array, card: int = 0) -> void:
	var entry = {"listener": n.id, "point": point, "issues": issues.duplicate(true), "card": card, "day": g.w.day, "phase": g.w.phase}
	# Count each distinct unprepared refresh once per listener per day, so the totals mean
	# "things not tested", not "how often a refresh ran".
	var seen: bool = g.unprepared_refreshes.any(func(f): return f.listener == entry.listener and f.point == entry.point and f.issues == entry.issues and f.card == entry.card and f.day == entry.day)
	if not seen:
		g.unprepared_refreshes.append(entry)
		g.w.dlog.add("unprepared_refresh", n.id, "", entry, "Shared refresh kept last good vector (%s): %s" % [point, "; ".join(PackedStringArray(issues))])
	g.w.dlog.trace_event("workshop_unprepared", n.id, "", {"listener": n.id,
		"card": card, "exit_point": point, "issues": issues.duplicate(true)},
		"Shared evaluation unavailable: " + "; ".join(PackedStringArray(issues)))

## Conservative disclosure: a joint inference is not automatically this NPC's
## own gift to reveal. Only explicit presentations/disclosures make roots citable.
static func _visibility(n, facts: Array) -> String:
	var public = {}
	var player = {}
	for id in n.workshop_state.get("disclosures", {}):
		var disclosure: Dictionary = n.workshop_state.disclosures[id]
		if disclosure.get("player", false):
			player[id] = true
		if disclosure.get("public", false):
			public[id] = true
	for snapshot in n.workshop_state.get("presentations", {}).values():
		for id in snapshot.selected:
			player[id] = true
			if snapshot.venue != "private":
				public[id] = true
	for entry in n.ledger.values():
		var meta: Dictionary = entry.get("meta", {})
		for receipt in meta.get("workshop_receipts", {}).values():
			if receipt.get("heard_in_public", false):
				public[receipt.id] = true
		if meta.get("workshop_public", false) and meta.has("workshop_card"):
			public[meta.workshop_card.id] = true
	for i in range(n.info_log.size()):
		var entry: Dictionary = n.info_log[i]
		var id: String = Shared.reading(n.id, entry).id
		if entry.get("shared", false):
			public[id] = true
		if i < n.told_readings:
			player[id] = true
	if not facts.is_empty() and facts.all(func(id): return public.has(id)):
		return "public"
	if not facts.is_empty() and facts.all(func(id): return public.has(id) or player.has(id)):
		return "shared_player"
	return "shared_private"


## Measurement switch (off in play): workshop_state.own_delusion and delusion_of each refresh.
static var delusion_exposed: bool = false

## Keeps what OwnGiftDoubt needs to answer, for this refresh: every card the connections
## refresh held, and the doubt-adjusted view and listener the evaluation started from
## (Shared.last_adjusted), so the poison and Delusional prior reaches the role check and the
## readings' weight there as it did here (Codex on #320). None without a connections refresh.
static func _clear_own_gift_doubt(n) -> void:
	OwnGiftDoubt.clear(n)
	n.workshop_state.erase("own_delusion")
	n.workshop_state.erase("delusion_of")

static func _stage_own_gift_doubt(n, proposal: Dictionary, adjusted: Dictionary) -> void:
	var cx: Dictionary = proposal.get("connections", {})
	if cx.is_empty() or adjusted.is_empty():
		_clear_own_gift_doubt(n)
		return
	var held: Array = []
	for it in cx.get("items", []):
		for id in it.get("cards", []):
			if not (str(id) in held):
				held.append(str(id))
	var listener: Dictionary = adjusted.listener
	var weigher: Dictionary = Jury._eval_listener(listener, listener.get("knowledge", {}).get("own_reports", []))
	weigher["trust"] = listener.get("trust", 0.5)
	weigher["insight"] = listener.get("insight", 0.5)
	OwnGiftDoubt.stage(n, adjusted.view, weigher, held, cx.get("posterior", {}).duplicate())
	# Each reader's chance of being the Delusional, for Quill (shared Delusion doubt, Nov 22):
	# own_delusion for a good listener holding its own readings, delusion_of for the others.
	# It costs one judgement per refresh (measured Nov 22: about a third of a ten-NPC game's
	# time); off, OwnGiftDoubt.delusion_of_npc asks it when first read instead.
	if not delusion_exposed:
		n.workshop_state.erase("own_delusion")
		n.workshop_state.erase("delusion_of")
		return
	var dl: Dictionary = OwnGiftDoubt.delusion_of_npc(n)
	if float(dl.own) >= 0.0:
		n.workshop_state["own_delusion"] = float(dl.own)
	else:
		n.workshop_state.erase("own_delusion")
	n.workshop_state["delusion_of"] = dl.of


## A heard reading `n` may know is false (LieGuilt.reading_false; SourceDoubt.reading_false_share),
## judged on n's latest plan with its source doubt applied, as its belief refresh judges: the plan's own copy of the reading when it holds one (heard before
## this refresh), else a card built from the entry as a reading told directly is (a report in the
## teller's name). {} for an evil mind, before its first plan, or when it can't be scored. Cached
## on the plan, which a refresh replaces.
static func reading_false(g, n, teller_id: String, entry: Dictionary) -> Dictionary:
	# Evil asks through its cover mind (its shadow's ":cover" plan), as its good self would; never
	# its real mind (Codex on #981: an evil observer of a lie about someone else).
	if n == null or (n.is_evil() and not n.is_shadow):
		return {}
	var plan: Dictionary = g._workshop_plans.get(n.id + (":cover" if n.is_shadow else ":good"), {})
	if plan.is_empty() or not plan.get("ready", false) or plan.get("empty", false):
		return {}
	var role: String = str(entry.get("role", ""))
	var day: int = int(entry.get("day", -1))
	var phase: String = ["morning", "afternoon", "evening", "night"][clampi(int(entry.get("phase", 3)), 0, 3)]
	var data: Dictionary = entry.get("data", {}) if entry.get("data") is Dictionary else {}
	# A sighting of someone else (entry.who) the listener's own knowledge contradicts (entry.known,
	# SourceDoubt.sighting_false_share: Beadle's "caught lying about others"; Michael, Dec 12).
	var who: String = str(entry.get("who", n.id))
	var known: Dictionary = entry.get("known", {}) if entry.get("known") is Dictionary else {}
	var key: String = "%s:%s:%s:%d:%s:%s" % [str(entry.get("kind", "reading")), teller_id, role, day, phase, str(data) + str(entry.get("block", "")) + ("" if known.is_empty() else who + str(known))]
	if not plan.has("reading_false"):
		plan["reading_false"] = {}
	if plan.reading_false.has(key):
		return plan.reading_false[key]
	# The plan's own copy of the reading, or a card built from the entry and added to a copy of
	# the plan before its doubt is applied, so the listener's doubt about that teller reaches a
	# new reading too (Codex on #771); heard straight from its teller, its route is whole.
	var judged: Dictionary = plan
	var card: Dictionary = {}
	# A sighting of `n` ({"kind": "sighting", "day": night, "block"}): the Changeling's face and
	# the summons are in the judge's own honest share (SourceDoubt._sighting_false_share).
	var sighting: bool = str(entry.get("kind", "")) in ["sighting", "alibi"]
	# A vouch about someone else ({"kind": "alibi", "who": Y, "known": ...}: Y was home that night),
	# scored as a sighting the listener's own glimpse contradicts (Beadle's vouch; Michael, Dec 12).
	var vouch: bool = str(entry.get("kind", "")) == "alibi"
	for c in plan.prepared.view.get("cards", []):
		var same: bool = (str(c.get("kind", "")) == ("alibi" if vouch else "sighting") and who in c.get("subjects", [c.get("subject", "")]) and int(c.get("night", -1)) == day and (vouch or known.is_empty() or str(c.get("block", "")) == str(entry.get("block", "")))) if sighting \
			else (str(c.get("kind", "")) == "report" and str(c.get("role", "")) == role and int(c.get("observed_at", {}).get("day", -1)) == day and SourceDoubt.same_content(c.get("data", {}), data))
		if same and str(c.get("source", "")) == teller_id and not c.has("relay_source") and not bool(c.get("quoted", false)):
			card = c
			break
	if card.is_empty() and sighting:
		var at_block: String = str(entry.get("block", ""))
		if vouch:
			for p in plan.prepared.view.get("people", []):
				if str(p.get("id", "")) == who:
					at_block = str(p.get("home", ""))
		card = {"id": "heard-sighting:" + key, "fact_id": "heard-sighting:" + key, "kind": "alibi" if vouch else "sighting", "source": teller_id, "subject": who, "subjects": [who],
			"block": at_block, "night": day, "observed_at": {"day": day, "phase": "night"},
			"hearing_weight": 1.0, "base_hearing_weight": 1.0, "known_lie": true}
		judged = plan.duplicate()
		judged["prepared"] = plan.prepared.duplicate()
		judged.prepared["view"] = plan.prepared.view.duplicate()
		judged.prepared.view["cards"] = plan.prepared.view.get("cards", []) + [card]
	elif card.is_empty():
		card = {"id": "heard-reading:" + key, "fact_id": "heard-reading:" + key, "kind": "report", "source": teller_id, "role": role,
			"data": data.duplicate(true), "subject": "", "subjects": Gifts.implicated(entry),
			"night": day if phase == "night" or role in ["martyr", "sexton"] else -1,
			"observed_at": {"day": day, "phase": phase}, "reported_at": {"day": g.w.day, "phase": ["morning", "afternoon", "evening", "night"][clampi(int(g.w.phase), 0, 3)]}}
		# A Warden's guard walks to its target's home block, as LiveAssessment gives its reports
		# (Codex on #771): the movement model reads the guard route from it.
		if role == "warden":
			for p in plan.prepared.view.get("people", []):
				if str(p.get("id", "")) == str(data.get("target", "")):
					card["block"] = str(p.get("home", ""))
			# What else could explain the quiet night, as LiveAssessment.prepare weighs it.
			var gifts: Dictionary = Activity.claimed_gifts(plan.prepared.view)
			gifts[n.id] = [n.role]
			Activity.mark_guards(plan.prepared.view, [card], gifts)
		# A reading observed inside a fallen Ill-Omened window carries the claimants it could
		# have fallen under, as LiveAssessment.prepare marks them (Codex on #771), so the role
		# check reads its poisoning in the worlds where one of them held the burden.
		var t: int = Chronology.tick(preload("res://workshop/live_history.gd").learned_at(card))
		var under: Array = plan.prepared.view.get("omen_windows", []).filter(func(o): return t >= int(o.from) and t < int(o.until)).map(func(o): return o.claimant)
		if not under.is_empty():
			card["omen_claimants"] = under
		judged = plan.duplicate()
		judged["prepared"] = plan.prepared.duplicate()
		judged.prepared["view"] = plan.prepared.view.duplicate()
		judged.prepared.view["cards"] = plan.prepared.view.get("cards", []) + [card]
		# The worlds a reading needs, as LiveAssessment.prepare opens them for the plan's own: a
		# role reading needs roles, and one that names a Demon, a Minion's role or a whole team
		# needs identities, or a Seer's "the Demon is in the pair" holds in no world at all
		# (Beadle on #782: seed 2's first meeting, before anyone told a Seer reading).
		var opts: Dictionary = plan.prepared.view.get("world_options", {}).duplicate()
		opts["roles"] = true
		if role in preload("res://workshop/live_assessment_validity.gd").IDENTITY_GIFTS:
			opts["identities"] = true
		judged.prepared.view["world_options"] = opts
		judged.prepared["listener"] = plan.prepared.listener.duplicate()
		judged.prepared.listener["reading_reliability"] = plan.prepared.listener.get("reading_reliability", {}).duplicate()
		# Heard straight from its teller, its route is whole; the plan's existing source doubt
		# about that teller is already folded in, as LiveAssessment folds it into the plan's own
		# reports, so _doubt_adjusted's swap of the old doubt for the new one keeps it (Codex on #771).
		var prev_doubt: Dictionary = plan.input.listener.get("source_doubt", plan.input.listener.get("discounted", {}))
		var previous: float = maxf(float(prev_doubt.get("%s:%d" % [teller_id, day], 0.0)), float(prev_doubt.get(teller_id + ":*", 0.0)))
		judged.prepared.listener.reading_reliability[card.id] = 1.0 - previous
	# Judged as the belief refresh judges: with the listener's source doubt applied, so its
	# honest doubt about a reading (poison, Delusion argued) reaches the role check, from the
	# refresh's independent suspicion baseline, without its own effects (Codex on #771).
	var bundle: Dictionary = SourceDoubt.derive(judged, n.ledger, n.workshop_state.get("manual_source_doubt", {}))
	var baseline: Dictionary = _candidate_outside(n, n.workshop_state)
	var adjusted: Dictionary = Shared._doubt_adjusted(judged, baseline, bundle.pre_eval, bundle.full, bundle.get("honest", {}), bundle.get("dishonest", null))
	var view: Dictionary = adjusted.view
	for c in view.get("cards", []):
		if str(c.get("id", "")) == str(card.get("id", "")):
			card = c
			break
	var out: Dictionary = SourceDoubt.sighting_false_share(view, card, adjusted.listener, known) if sighting and not known.is_empty() \
		else SourceDoubt.reading_false_share(view, card, adjusted.listener)
	plan.reading_false[key] = out
	return out
