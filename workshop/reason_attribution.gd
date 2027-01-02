## Suspicion attribution: which held cards an NPC cites for each person it suspects.
##
## Runs once per shared belief refresh on the listener's active suspects only, scoring
## held evidence through the shared model's own report tables, role constraints, movement
## likelihoods, reading challenges, and multi-card leave-one-out contradictions.
## Never consults referee truth or legacy `info_effects` / `night_sighting_scale`.
##
## Split across a chain (`reason_attribution_base` <- `reason_attribution_whys` <-
## `reason_attribution_loo` <- `reason_attribution_scoring` <- this file): this file keeps
## attribute_refresh and the owner, circumstantial and elimination passes; every function,
## const and static var still resolves through this file.
extends "res://workshop/reason_attribution_scoring.gd"
const Reasoner = preload("res://workshop/reasoner.gd")

static func attribute_refresh(
	view: Dictionary,
	scoped_case: Dictionary,
	attended: Array,
	held: Array,
	challenged: Dictionary,
	listener: Dictionary,
	eval_listener: Dictionary,
	ev: Dictionary,
	effects: Dictionary,
	cx: Dictionary = {}
) -> Dictionary:
	if not SolverBackend.profiling_enabled:
		return _attribute_refresh_impl(view, scoped_case, attended, held, challenged, listener, eval_listener, ev, effects, cx)
	var _st: int = SolverBackend.begin_stage("reason_attribution")
	var _res: Dictionary = _attribute_refresh_impl(view, scoped_case, attended, held, challenged, listener, eval_listener, ev, effects, cx)
	SolverBackend.end_stage(_st)
	return _res

static func _attribute_refresh_impl(
	view: Dictionary,
	scoped_case: Dictionary,
	attended: Array,
	held: Array,
	challenged: Dictionary,
	listener: Dictionary,
	eval_listener: Dictionary,
	ev: Dictionary,
	effects: Dictionary,
	cx: Dictionary = {}
) -> Dictionary:
	var prep: Dictionary = _prepare_refresh_impl(view, scoped_case, attended, held, challenged, listener, eval_listener, ev, effects, cx)
	if prep.is_empty():
		return {}
	var out: Dictionary = {}
	for pid in prep.suspect_ids:
		var one: Dictionary = _attribute_target_impl(prep, pid)
		if one.has(pid):
			out[pid] = one[pid]
	return out

## Suspects that clear the attribution thresholds for this listener.
static func suspect_ids_for(view: Dictionary, self_id: String, effects: Dictionary, cx: Dictionary = {}) -> Array:
	var suspect_ids: Array = []
	# The judge's own move from the same baseline, beside the acting one: the acting layer
	# (Michael, Dec 15) squashes what the NPC acts on, and a suspect the judge's deduction moves
	# far enough still gets its reasons (an unshared Seer yes had lost its stated reason).
	var cx_res: Dictionary = cx.get("result", {})
	var judge_post: Dictionary = cx_res.get("judge_posterior", {})
	var judge_prior: Dictionary = cx_res.get("prior", {})
	for person in view.get("people", []):
		var pid: String = str(person.get("id", ""))
		if pid == "" or pid == self_id or not effects.has(pid):
			continue
		var eff: Dictionary = effects[pid]
		var req: float = float(eff.get("requested", 0.0))
		var chg: float = float(eff.get("evil_change", 0.0))
		var judge_req: float = float(judge_post.get(pid, 0.0)) - float(judge_prior.get(pid, 0.0)) if judge_post.has(pid) and judge_prior.has(pid) else req
		if req >= MIN_SUSPECT_REQUESTED or judge_req >= MIN_SUSPECT_REQUESTED or (req > 0.005 and chg >= 0.05):
			suspect_ids.append(pid)
	return suspect_ids

## Shared setup for attributing reasons one target at a time (Argon, Dec 30; case_97629).
## Builds the exact same `attended` union and compiled `cc` as attribute_refresh so each
## attribute_target() call matches full attribution identically.
static func prepare_refresh(
	view: Dictionary,
	scoped_case: Dictionary,
	attended: Array,
	held: Array,
	challenged: Dictionary,
	listener: Dictionary,
	eval_listener: Dictionary,
	ev: Dictionary,
	effects: Dictionary,
	cx: Dictionary = {}
) -> Dictionary:
	if not SolverBackend.profiling_enabled:
		return _prepare_refresh_impl(view, scoped_case, attended, held, challenged, listener, eval_listener, ev, effects, cx)
	var _st: int = SolverBackend.begin_stage("reason_attribution")
	var _res: Dictionary = _prepare_refresh_impl(view, scoped_case, attended, held, challenged, listener, eval_listener, ev, effects, cx)
	SolverBackend.end_stage(_st)
	return _res

static func _prepare_refresh_impl(
	view: Dictionary,
	scoped_case: Dictionary,
	attended: Array,
	held: Array,
	challenged: Dictionary,
	listener: Dictionary,
	eval_listener: Dictionary,
	ev: Dictionary,
	effects: Dictionary,
	cx: Dictionary = {}
) -> Dictionary:
	if ev.get("impossible", false):
		return {}
	var self_id: String = str(listener.get("id", ""))
	var suspect_ids: Array = suspect_ids_for(view, self_id, effects, cx)
	if suspect_ids.is_empty():
		return {}

	var cx_res: Dictionary = cx.get("result", {})
	var knowledge: Dictionary = eval_listener.get("knowledge", {})
	var own_ids: Array = knowledge.get("own_reports", [])
	if own_ids.is_empty():
		own_ids = knowledge.get("attention_reports", [])
	# What this person can draw on for each suspect: what they attend to, and the clues that weighed most against that suspect (Michael, Dec 28). They still
	# give reasons from no more cards than they attend to (_within). The scoring below is set up once, over every card on any of the lists.
	var citable: Dictionary = {}
	var limit: int = attended.filter(func(c): return not _outside_limit(c, self_id, own_ids)).size()
	if cite_what_moved and cx_res.has("items"):
		var on_a_list: Dictionary = {}
		for pid in suspect_ids:
			citable[pid] = _citable(view, scoped_case, attended, held, cx_res, pid, self_id, own_ids)
			for c in citable[pid]:
				on_a_list[c.id] = true
		attended = held.filter(func(c): return on_a_list.has(c.id))
	var has_cx: bool = not cx.is_empty() and cx.get("result", {}).has("posterior")
	var cc_cards: Array = CaseEval._list_broken(view, CaseEval._route_trusted(attended, eval_listener), eval_listener)
	var cc: Dictionary = CaseEval.compile(view, cc_cards, scoped_case, [], has_cx)
	var universe: Array = Solver.universe(view)
	var nc: int = cc.team.size()
	if nc == 0 or universe.is_empty():
		return {}
	var reps: Array = []
	for c_idx in range(nc):
		reps.append(universe[cc.rep[c_idx]])
	var team_prior: PackedFloat64Array = CaseEval._team_prior(view, eval_listener)
	var fits_before: PackedFloat64Array = CaseEval._class_fits(view, cc, [], knowledge)
	var base_w: PackedFloat64Array = PackedFloat64Array()
	base_w.resize(nc)
	for c_idx in range(nc):
		base_w[c_idx] = cc.count[c_idx] * team_prior[cc.team[c_idx]] * fits_before[c_idx]

	var discredited_cards: Dictionary = {}
	var lying_by_source: Dictionary = {}
	for ch in challenged.get("results", []):
		var cid: String = str(ch.get("card", ""))
		var mult: float = float(ch.get("multiplier", 1.0))
		var mode: String = str(ch.get("mode", ""))
		var agr: float = float(ch.get("agreement", 0.0))
		if mult <= 0.5 or (mode == "lying" and agr >= 0.6):
			discredited_cards[cid] = true
		if mode == "lying" and agr >= 0.6:
			var csrc: String = str(ch.get("source", ""))
			if csrc != "":
				if not lying_by_source.has(csrc):
					lying_by_source[csrc] = []
				lying_by_source[csrc].append(ch)

	var belief_scale: float = Tuning.Workshop.JURY_BELIEF_SCALE if bool(listener.get("per_card_source_trust", false)) else 1.0

	# Compute full LOO baselines and single-report class weights lazily on demand: when
	# _connections_drop answers every LOO candidate and few reports match active suspects,
	# skipping the eager CaseEval._class_fits / _subset_fits passes avoids most of the cost.
	var single_report_pre: Dictionary = {}

	# Leave-one-out posteriors are computed lazily, once per card per refresh, and only
	# for suspects whose single-card reasons don't already explain the shift (each one
	# can re-solve role constraints, the dominant refresh cost).
	var loo_ctx: Dictionary = {"view": view, "cc": cc, "cc_cards": cc_cards, "scoped_case": scoped_case, "reps": reps, "attended": attended, "knowledge": knowledge,
		"eval_listener": eval_listener, "own_ids": own_ids, "team_prior": team_prior, "nc": nc, "memo": {}}
	loo_ctx["cx"] = cx  # the belief model's own inputs (Jury), for _connections_drop
	# The card sets the belief model weighed together, so a joint reason names only a pairing
	# the NPC actually put together (section 6; Beadle, Nov 20).
	loo_ctx["combined"] = combined_groups(cx)

	return {
		"view": view,
		"attended": attended,
		"held": held,
		"listener": listener,
		"eval_listener": eval_listener,
		"effects": effects,
		"self_id": self_id,
		"suspect_ids": suspect_ids,
		"knowledge": knowledge,
		"own_ids": own_ids,
		"citable": citable,
		"limit": limit,
		"cc": cc,
		"reps": reps,
		"nc": nc,
		"team_prior": team_prior,
		"base_w": base_w,
		"discredited_cards": discredited_cards,
		"lying_by_source": lying_by_source,
		"belief_scale": belief_scale,
		"single_report_pre": single_report_pre,
		"loo_ctx": loo_ctx,
	}

## Attribute reasons for a single suspect `pid` using a `prep` dict from prepare_refresh().
## Returns `{pid: [...]}` (including `{pid: []}` when cite_what_moved emptied it) or `{}`.
static func attribute_target(prep: Dictionary, pid: String) -> Dictionary:
	if not SolverBackend.profiling_enabled:
		return _attribute_target_impl(prep, pid)
	var _st: int = SolverBackend.begin_stage("reason_attribution")
	var _res: Dictionary = _attribute_target_impl(prep, pid)
	SolverBackend.end_stage(_st)
	return _res

static func _attribute_target_impl(prep: Dictionary, pid: String) -> Dictionary:
	if prep.is_empty() or not (pid in prep.suspect_ids):
		return {}
	var view: Dictionary = prep.view
	var attended: Array = prep.attended
	var held: Array = prep.held
	var listener: Dictionary = prep.listener
	var eval_listener: Dictionary = prep.eval_listener
	var effects: Dictionary = prep.effects
	var self_id: String = prep.self_id
	var knowledge: Dictionary = prep.knowledge
	var own_ids: Array = prep.own_ids
	var citable: Dictionary = prep.citable
	var limit: int = prep.limit
	var cc: Dictionary = prep.cc
	var reps: Array = prep.reps
	var nc: int = prep.nc
	var team_prior: PackedFloat64Array = prep.team_prior
	var base_w: PackedFloat64Array = prep.base_w
	var discredited_cards: Dictionary = prep.discredited_cards
	var lying_by_source: Dictionary = prep.lying_by_source
	var belief_scale: float = prep.belief_scale
	var single_report_pre: Dictionary = prep.single_report_pre
	var loo_ctx: Dictionary = prep.loo_ctx
	var out: Dictionary = {}
	for _once in [pid]:
		var p_idx: int = Solver.person_index(view, pid)
		if p_idx < 0:
			continue
		var pr0: Dictionary = _person_probs(view, reps, base_w, p_idx)
		var items_by_id: Dictionary = {}
		var in_view: Array = citable.get(pid, attended)
		var attended_map: Dictionary = {}
		for ac in in_view:
			attended_map[str(ac.get("id", ""))] = ac

		# 1. Direct single-card report, claim, movement, trace, and challenge evaluation.
		for card in held:
			if card.get("quoted", false):
				continue
			var cid: String = str(card.get("id", ""))
			var ckind: String = str(card.get("kind", ""))
			var csrc: String = str(card.get("source", ""))

			if ckind == "report":
				var crole: String = str(card.get("role", ""))
				if crole in WatchReports.ROLES:
					var seen_list: Array = WatchReports.seen(card)
					if csrc == pid and self_id != "" and self_id in seen_list:
						var own_outings: Dictionary = knowledge.get("own_outings", {})
						var nd_str: String = str(int(card.get("night", card.get("observed_at", {}).get("day", -1))))
						if own_outings.has(nd_str) and not bool(own_outings[nd_str]):
							var lie_txt: String = "%s claims to have seen me out at night, which is a lie" % Solver.person_name(view, pid)
							_put_item(items_by_id, {
								"card_id": cid, "card_kind": "report", "channel": "challenge_lie",
								"source": csrc, "relay_source": str(card.get("relay_source", "")),
								"role": crole, "night": int(card.get("night", -1)), "block": str(card.get("data", {}).get("block", "")),
								"contrib": 0.42, "strength": 0.90,
								"why_own": lie_txt, "why_public": lie_txt,
								"joint": false, "root_ids": [cid],
							})
							continue
					if not card.get("duty_only", false) and pid in seen_list and not discredited_cards.has(cid):
						var nw_item: Dictionary = _score_movement_sighting(view, in_view, card, pid, p_idx, pr0, listener, self_id, belief_scale)
						if not nw_item.is_empty():
							_put_item(items_by_id, nw_item)
					continue
				if card.get("duty_only", false) or crole == "lamplighter":
					continue
				if discredited_cards.has(cid) and csrc != pid:
					continue
				if pid not in _mentions(card) and csrc != pid and crole not in ["surveyor", "veteran", "augur"]:
					continue
				if not attended_map.has(cid):
					# A report the listener isn't attending to isn't cited (purge 6a: the headline
					# route that let a duller listener cite one is gone).
					continue
				if not single_report_pre.has(cid):
					var acard: Dictionary = attended_map[cid]
					var r_tab: PackedByteArray = Solver.report_table(view, acard)
					var v_tab: PackedByteArray = CaseEval._valid_table(view, acard)
					var sc_err: float = CaseEval.reading_error(view, acard, eval_listener, own_ids)
					var sc_q: float = CaseEval.chance_content(view, acard)
					var f_one: PackedFloat64Array = _subset_fits(view, cc, [acard], knowledge)
					var w_one: PackedFloat64Array = PackedFloat64Array()
					w_one.resize(nc)
					for c_idx in range(nc):
						var u_idx: int = cc.rep[c_idx]
						var st: int = 0 if r_tab[u_idx] == 1 else (1 if v_tab[u_idx] == 1 else 2)
						w_one[c_idx] = cc.count[c_idx] * team_prior[cc.team[c_idx]] * f_one[c_idx] * CaseEval._factor(st, sc_err, sc_q)
					single_report_pre[cid] = {"w_one": w_one, "err": sc_err}
				var rep_item: Dictionary = _score_single_report(view, cc, reps, team_prior, card, pid, p_idx, pr0, listener, eval_listener, own_ids, knowledge, self_id, belief_scale, single_report_pre.get(cid, {}))
				if not rep_item.is_empty():
					_put_item(items_by_id, rep_item)

			elif ckind == "claim" and attended_map.has(cid):
				if csrc == pid:
					var clm_role: String = str(card.get("role", ""))
					var own_role: String = str(knowledge.get("own_role", ""))
					var hw: float = clampf(float(card.get("hearing_weight", 1.0)), 0.1, 1.0)
					if own_role != "" and clm_role == own_role and pid != self_id:
						_put_item(items_by_id, {
							"card_id": cid, "card_kind": "claim", "channel": "role_clash",
							"source": self_id, "relay_source": "", "role": own_role,
							"night": -1, "block": "",
							"contrib": 0.42 * hw, "strength": 0.88,
							"why_own": "they claimed my own gift, so they're lying",
							"why_public": "they claimed my own gift, so they're lying",
							"joint": false, "root_ids": [cid],
						})
					else:
						for other_c in held:
							if other_c.get("quoted", false) or str(other_c.get("id", "")) == cid:
								continue
							if str(other_c.get("kind", "")) in ["claim", "report"] and str(other_c.get("role", "")) == clm_role and str(other_c.get("source", "")) != pid and weighed_together(loo_ctx.combined, cid, str(other_c.get("id", ""))):
								var osrc: String = str(other_c.get("source", ""))
								var pair_fits: PackedFloat64Array = _subset_fits(view, cc, [card, other_c], knowledge)
								var pair_w: PackedFloat64Array = PackedFloat64Array()
								pair_w.resize(nc)
								for c_idx in range(nc):
									pair_w[c_idx] = cc.count[c_idx] * team_prior[cc.team[c_idx]] * pair_fits[c_idx]
								var pr_pair: Dictionary = _person_probs(view, reps, pair_w, p_idx)
								var s_clash: float = CaseEval.shift(pr0.evil, pr_pair.evil)
								var c_clash: float = 0.45 * s_clash * belief_scale
								if c_clash >= MIN_ITEM_CONTRIB:
									var anchor_own: bool = (osrc == self_id)
									var why_r: String = "they claimed my own gift, so they're lying" if anchor_own else ("they claim a gift %s claims" % Solver.person_name(view, osrc))
									_put_item(items_by_id, {
										"card_id": str(other_c.get("id", cid)) if anchor_own else cid,
										"card_kind": str(other_c.get("kind", "claim")) if anchor_own else "claim",
										"channel": "role_clash",
										"source": self_id if anchor_own else osrc,
										"relay_source": "", "role": clm_role, "night": -1, "block": "",
										"contrib": c_clash, "strength": clampf(0.45 + 0.55 * s_clash, 0.40, 0.90),
										"why_own": why_r, "why_public": ("they claim a gift another townsperson claims" if anchor_own else why_r),
										"joint": true, "root_ids": [cid, str(other_c.get("id", ""))],
									})
									break

			elif ckind == "sighting" and attended_map.has(cid):
				var subjs: Array = card.get("subjects", [card.get("subject", "")])
				if int(card.get("night", -1)) >= 0 and pid in subjs:
					var mov_item: Dictionary = _score_movement_sighting(view, in_view, card, pid, p_idx, pr0, listener, self_id, belief_scale)
					if not mov_item.is_empty():
						_put_item(items_by_id, mov_item)

			elif ckind == "trace" and attended_map.has(cid) and card.get("data", {}).has("family"):
				var tr_eval: Dictionary = LiveActivity.evaluate_trace_for_person(view, in_view, card, pid)
				# Worth what it did to this listener, on the other reasons' scale, and no reason at all when that's nothing or speaks for them. It was
				# a flat 0.14 whatever it did (playtest 69657: Finnegan led with two traces that had done nothing, or spoken slightly for Greta, and gave the
				# reading that had moved them last; Lantern, Dec 29).
				var tr_drop: float = _trace_drop(loo_ctx, cid, pid, pr0) if str(tr_eval.get("state", "")) == "matches" else 0.0
				var tr_contrib: float = 0.45 * tr_drop * belief_scale
				if tr_contrib >= MIN_ITEM_CONTRIB:
					var tr_reason: String = str(tr_eval.get("reason", ""))
					var tr_txt: String = ("a trace at the murder scene fits them (%s)" % tr_reason) if tr_reason != "" else "a trace at the murder scene fits them"
					_put_item(items_by_id, {
						"card_id": cid, "card_kind": "trace", "channel": "trace",
						"source": csrc, "relay_source": "", "role": "",
						"night": int(card.get("night", -1)), "block": str(card.get("data", {}).get("scene_block", card.get("block", ""))),
						"contrib": tr_contrib, "strength": _strength_from_shift(tr_drop, 1.0, false),
						"why_own": tr_txt, "why_public": tr_txt,
						"joint": false, "root_ids": [cid],
					})

		if lying_by_source.has(pid):
			for ch in lying_by_source[pid]:
				var ch_cid: String = str(ch.get("card", ""))
				var ch_card: Dictionary = Solver.card_by_id(view, ch_cid)
				var ch_role: String = str(ch_card.get("role", ""))
				var agr_val: float = float(ch.get("agreement", 0.6))
				var ch_txt: String = ("their %s report doesn't hold up against the other evidence" % C.role_name(ch_role)) if ch_role != "" else "their account was caught in a lie"
				_put_item(items_by_id, {
					"card_id": ch_cid if ch_cid != "" else ("challenge:" + pid),
					"card_kind": str(ch_card.get("kind", "report")),
					"channel": "challenge_lie",
					"source": pid, "relay_source": "", "role": ch_role,
					"night": int(ch_card.get("night", -1)), "block": str(ch_card.get("block", "")),
					"contrib": maxf(0.12 * agr_val * belief_scale, 0.10),
					"strength": clampf(agr_val, 0.55, 0.95),
					"why_own": ch_txt, "why_public": ch_txt,
					"joint": false, "root_ids": [ch_cid] if ch_cid != "" else [],
				})

		# 2. Leave-one-out contradiction & joint-inference pass when the joint model moved `pid`
		#    substantially or when the listener's own card collides with `pid`'s account.
		var full_shift: float = float(effects[pid].get("evil_change", 0.0))
		var direct_cover: float = 0.0
		for it in items_by_id.values():
			direct_cover += float(it.get("contrib", 0.0))
		if full_shift >= Tuning.Workshop.REASON_LOO_MIN_SHIFT and direct_cover < LOO_COVERED_SHARE * full_shift * belief_scale:
			_augment_joint_leave_one_out(
				items_by_id, view, reps, in_view, loo_ctx,
				pid, p_idx, pr0, full_shift, self_id, belief_scale
			)

		if not items_by_id.is_empty():
			var ranked: Array = items_by_id.values()
			if cite_what_moved:
				ranked = _that_moved_them(ranked, loo_ctx, pid, pr0, self_id, str(knowledge.get("own_role", "")), belief_scale)
				# Kept empty: they'd have had something to say, so they say it's everything together, however mild the suspicion.
			ranked.sort_custom(func(a, b): return float(a.get("contrib", 0.0)) > float(b.get("contrib", 0.0)))
			out[pid] = (_within(ranked, limit, attended, self_id, own_ids) if citable.has(pid) else ranked).slice(0, MAX_REASONS_PER_TARGET)
			var weightier: Array = outweighed_by(out[pid], loo_ctx.get("cx", {}).get("result", {}), pid)
			if cite_what_moved and not out[pid].is_empty() and not weightier.is_empty():
				out[pid][0]["outweighed_by"] = weightier
	return out


## The clues that did more against `pid` than everything in `reasons` put together, where one of the judge's groups did and none of `reasons` rests on
## it; else []. Such a group can't be named (a reading that only clears somebody else), so a faint clue that names them was given as if it were the
## cause: Odette nominated Edda over a Clerk's reading when a Dowser's readings, which never name Edda, had done it (playtest 80217, note 7). They say
## it's everything together first, and the clue after it (append_elimination_fallbacks). Read from the refresh: no judgement is run.
static func outweighed_by(reasons: Array, result: Dictionary, pid: String) -> Array:
	var named: Dictionary = {}
	for r in reasons:
		named.merge(_id_set([r.get("card_id", "")] + r.get("root_ids", [])))
	var core: Dictionary = result.get("core", {})
	var core_ids: Array = core.get("firsthand", []).duplicate()
	var most: float = 0.0
	var ids: Array = []
	var said: float = 0.0
	for it in result.get("items", []):
		if it.get("kind", "") == "day":
			continue   # its cards are weighed with their night
		if it.get("key", "") in core.get("seed", []) + core.get("members", []):
			core_ids.append_array(it.get("cards", []))
		var push: float = maxf(0.0, float(it.get("lean", {}).get(pid, 0.0)))
		if it.get("cards", []).any(func(id): return named.has(str(id))):
			said += push
		elif push > most:
			most = push
			ids = it.cards
	if core_ids.any(func(id): return named.has(str(id))):
		said += maxf(0.0, float(core.get("lean", {}).get(pid, 0.0)))
	return ids.duplicate() if most > said else []


## Measurement and test switch, on in play: off, what a person can cite is what they attended to, whatever moved them, as before Dec 29.
static var cite_what_moved: bool = true

## A card attention's limit doesn't count: their own readings, the player's word to them and what everybody knows, as in Reasoner._prepare.
static func _outside_limit(c: Dictionary, self_id: String, own_ids: Array) -> bool:
	return str(c.get("source", "")) == self_id or c.id in own_ids or c.get("player_word", false) or Reasoner.common_knowledge(c)

## The cards a person can draw on for reasons against `pid`: what they attend to, and as many again of the clues about `pid` that weighed most. Attention
## limits what someone can explain, not what they believe (Michael, Oct 23 to 25), but it doesn't look at what moved them: Finnegan couldn't say what had
## turned them against Greta (playtest 69657; Michael, Dec 28: "Build and measure"). The heaviest don't take the others' places, or someone whose
## heaviest clues can't be put into words has nothing to say (playtest 90566, Day 4: Finnegan on Greta). Only for the reasons they give: what they attend
## to is left as it was.
static func _citable(view: Dictionary, scoped_case: Dictionary, attended: Array, held: Array, result: Dictionary, pid: String, self_id: String, own_ids: Array) -> Array:
	var picked: Array = attended.filter(func(c): return not _outside_limit(c, self_id, own_ids))
	var weights: Dictionary = _weights_on(result, pid)
	var about := func(c: Dictionary) -> bool:
		return pid in _mentions(c) or str(c.get("source", "")) == pid
	var heaviest := func(a, b) -> bool:
		var x: float = float(weights.get(a.id, 0.0))
		var y: float = float(weights.get(b.id, 0.0))
		return x > y if not is_equal_approx(x, y) else str(a.id) < str(b.id)
	# One that points at them only by clearing somebody else is no reason to give against them, however much it weighed.
	var first: Array = held.filter(func(c): return str(c.get("kind", "")) in CITED_KINDS and not c.get("quoted", false) and not _outside_limit(c, self_id, own_ids) and float(weights.get(c.id, 0.0)) > 0.0 and about.call(c))
	first.sort_custom(heaviest)
	var ids: Array = first.slice(0, picked.size()).map(func(c): return c.id)
	for c in attended:
		if not c.id in ids:
			ids.append(c.id)
	# Never without the card that answers it, as in Reasoner._prepare.
	var held_ids: Array = held.map(func(c): return c.id)
	for id in ids.duplicate():
		for partner in Reasoner._linked_counterparts(view, scoped_case, id, held_ids):
			if not partner in ids:
				ids.append(partner)
	return held.filter(func(c): return c.id in ids)

## `ranked` reasons, strongest first, as far as `limit` cards go: one that would need more is left out. Attention's limit, on what's said.
static func _within(ranked: Array, limit: int, cards: Array, self_id: String, own_ids: Array) -> Array:
	var counted: Dictionary = {}
	for c in cards:
		if not _outside_limit(c, self_id, own_ids):
			counted[str(c.id)] = true
	var used: Dictionary = {}
	var out: Array = []
	for r in ranked:
		var more: Array = ([r.get("card_id", "")] + r.get("root_ids", [])).map(func(id): return str(id)).filter(func(id): return counted.has(id) and not used.has(id))
		var fresh: Dictionary = _id_set(more)
		if used.size() + fresh.size() > limit:
			continue
		used.merge(fresh)
		out.append(r)
	return out

## The reasons that moved them against `pid`, each worth what it did, as a trace is: how much less they'd suspect `pid` without the clue it rests on
## most. One worth less than the least a reason may be (REASON_MIN_ITEM_CONTRIB, about five points of suspicion) isn't given, however well it reads, so
## nobody gives a reason that didn't move them (Michael, Dec 29), unless it did most of what little there is (_did_most). With none left they say it's everything taken together (append_elimination_fallbacks).
static func _that_moved_them(reasons: Array, ctx: Dictionary, pid: String, pr0: Dictionary, self_id: String, own_role: String, belief_scale: float) -> Array:
	var out: Array = []
	for r in reasons:
		# A reason taken together was only found by trying its card, and is worth what that did already.
		if str(r.channel) == "joint_contradiction":
			out.append(r)
			continue
		var did: Variant = _own_gift_lie_drop(ctx, pid, pr0, own_role) if str(r.channel) == "role_clash" and str(r.role) == own_role and own_role != "" else _heaviest_drop(r, ctx, pid, pr0)
		# No belief to ask (a Test juror, tools): as it was scored.
		if did != null:
			r["contrib"] = 0.45 * float(did) * belief_scale
			if r.contrib < MIN_ITEM_CONTRIB and not _did_most(ctx, pid, pr0, float(did)):
				continue
		out.append(r)
	# Their report not fitting what the listener knows, and the listener's own reading it doesn't fit, are one contradiction, and the reading is the
	# reason for it. It leads, as it did, so someone still brings out a reading they've kept back (test_meeting_reasons, Howell's Gravedigger).
	for own in out.filter(func(r): return str(r.channel) == "joint_contradiction" and str(r.source) == self_id):
		for r in out:
			if str(r.channel) == "role_clash" and str(r.card_id) in own.root_ids:
				r["contrib"] = minf(r.contrib, own.contrib * 0.99)
	return out


## Whether a clue did most of what there is to a faint suspicion: then it's the reason, however little that is (test_defence_repeats: a Seer's own reading,
## the only thing against someone, has to be said or they can't answer it). The share is the one a reply names its cause by (Michael, Dec 23).
static func _did_most(ctx: Dictionary, pid: String, pr0: Dictionary, did: float) -> bool:
	var res: Dictionary = ctx.get("cx", {}).get("result", {})
	var rise: float = CaseEval.shift(pr0.evil, float(res.get("judge_posterior", res.get("posterior", {})).get(pid, 0.0)))
	return did > 0.0 and rise > 0.0 and did >= Tuning.Workshop.REPLY_MAIN_CAUSE * rise


static func _heaviest_drop(reason: Dictionary, ctx: Dictionary, pid: String, pr0: Dictionary) -> Variant:
	var best: Variant = null
	for id in _id_set([str(reason.get("card_id", ""))] + reason.get("root_ids", [])):
		var drop: Variant = _connections_drop(ctx, id, pid, pr0)
		if drop != null and (best == null or drop > best):
			best = drop
	return best


## What `pid` taking the listener's own gift did: all they've said under it left out at once. One at a time each would seem to do nothing, as the
## claim and every reading given under it are the same lie.
static func _own_gift_lie_drop(ctx: Dictionary, pid: String, pr0: Dictionary, own_role: String) -> Variant:
	var cx: Dictionary = ctx.get("cx", {})
	if cx.is_empty() or not cx.get("result", {}).has("posterior"):
		return null
	var theirs: Array = cx.held.filter(func(id):
		var c: Dictionary = Solver.card_by_id(cx.view, str(id))
		return str(c.get("kind", "")) in ["claim", "report"] and str(c.get("source", "")) == pid and str(c.get("role", "")) == own_role)
	if theirs.is_empty():
		return null
	var key: String = "own_gift:" + pid
	if theirs.size() == 1:
		return _connections_drop(ctx, str(theirs[0]), pid, pr0)
	if not cx.has("without"):
		cx["without"] = {}
		cx["without_memo"] = {}
	if not cx.without.has(key):
		var res: Dictionary = load("res://workshop/connections.gd").refresh(cx.view, cx.value, cx.weigher, cx.held.filter(func(id): return not id in theirs), cx.state)
		cx.without[key] = res.get("judge_posterior", res.get("posterior", {}))
	var full_p: float = float(cx.result.get("judge_posterior", cx.result.posterior).get(pid, -1.0))
	var wo_p: float = float(cx.without[key].get(pid, -1.0))
	return CaseEval.shift(pr0.evil, full_p) - CaseEval.shift(pr0.evil, wo_p) if full_p >= 0.0 and wo_p >= 0.0 else null


## The kinds of card a reason is ever given from.
const CITED_KINDS: Array = ["report", "claim", "sighting", "trace"]

## About how much each held card weighed against `pid` in the belief itself: its share of every item it's in, and of what the core adds. No judge runs.
static func _weights_on(result: Dictionary, pid: String) -> Dictionary:
	var out: Dictionary = {}
	var core: Dictionary = result.get("core", {})
	var in_core: Dictionary = _id_set(core.get("firsthand", []))
	for it in result.get("items", []):
		var share: float = float(it.lean.get(pid, 0.0)) / maxi(1, it.cards.size())
		for id in it.cards:
			out[id] = float(out.get(id, 0.0)) + share
			if it.key in core.get("seed", []) or it.key in core.get("members", []):
				in_core[id] = true
	for id in in_core:
		out[id] = float(out.get(id, 0.0)) + float(core.get("lean", {}).get(pid, 0.0)) / in_core.size()
	return out


static func attach_owners(reasons: Dictionary, owners: Dictionary, public_good: Array = []) -> Dictionary:
	var out: Dictionary = {}
	for pid in reasons:
		if pid in public_good:
			continue
		var copy_list: Array = []
		if reasons[pid].is_empty():
			out[pid] = []
			continue
		for item in reasons[pid]:
			var icopy: Dictionary = item.duplicate(true)
			var cid: String = str(icopy.get("card_id", ""))
			icopy["owners"] = owners.get(cid, []).duplicate()
			copy_list.append(icopy)
		if not copy_list.is_empty():
			out[pid] = copy_list
	return out


static func append_circumstantial(
	reasons: Dictionary,
	incidents_by_target: Dictionary,
	hubs: Array,
	presentations: Dictionary
) -> void:
	for pid in incidents_by_target:
		var incs: Array = incidents_by_target[pid]
		if incs.is_empty():
			continue
		var any_public_hub: bool = false
		for h in hubs:
			if str(h.get("target", "")) != pid:
				continue
			var pkey: String = str(h.get("presentation_key", ""))
			if presentations.has(pkey) and str(presentations[pkey].get("venue", "private")) != "private":
				any_public_hub = true
			elif presentations.has(int(pkey)) and str(presentations[int(pkey)].get("venue", "private")) != "private":
				any_public_hub = true
		var list: Array = reasons.get(pid, [])
		for inc in incs:
			var app: float = float(inc.get("applied", 0.0))
			if app < Tuning.Workshop.REASON_CIRCUMSTANTIAL_MIN_APPLIED:
				continue
			var clause: String = _circumstantial_clause(str(inc.get("label", "")))
			if clause == "":
				continue
			list.append({
				"card_id": "workshop:circ:" + str(inc.get("key", pid)),
				"card_kind": "circumstantial",
				"channel": "circumstantial",
				"source": "player",
				"relay_source": "",
				"role": "",
				"night": -1,
				"block": "",
				"contrib": app,
				"strength": clampf(app * 8.0, 0.20, 0.55),
				"why_own": clause,
				"why_public": clause,
				"circ_visibility": "public" if any_public_hub else "shared_player",
				"joint": false,
				"root_ids": [],
				"owners": [],
			})
		if not list.is_empty():
			list.sort_custom(func(a, b): return float(a.get("contrib", 0.0)) > float(b.get("contrib", 0.0)))
			reasons[pid] = list.slice(0, MAX_REASONS_PER_TARGET)


## Tuning.Workshop.REASON_FAINT_SHARE; tests raise it to have more lists to look at.
static var faint_share: float = Tuning.Workshop.REASON_FAINT_SHARE

static func _union_ids(a: Array, b: Array) -> Array:
	return a + b.filter(func(id): return not id in a)


static func append_elimination_fallbacks(
	reasons: Dictionary,
	requested: Dictionary,
	circ_requested: Dictionary,
	attended_ids: Array,
	view: Dictionary,
	self_id: String,
	public_good: Array = []
) -> void:
	var non_ctx_roots: Array = []
	for cid in attended_ids:
		var c: Dictionary = Solver.card_by_id(view, str(cid))
		if c.is_empty() or c.get("quoted", false):
			continue
		if str(c.get("kind", "")) == "context" and str(c.get("context_kind", "")) != "unattributed_report":
			continue
		non_ctx_roots.append(str(cid))
	for pid in requested:
		if pid == self_id or pid in public_good:
			continue
		var given: Array = reasons.get(pid, [])
		var weightier: Array = []
		for r in given:
			weightier = _union_ids(weightier, r.get("outweighed_by", []))
			r.erase("outweighed_by")   # only a note to here
		# Only how they carried themselves, where the clues did more: two that each settle it alone are both dropped, as taking out either changes
		# nothing, and "they refused to share information" was left as the cause of near certainty (seed 300007).
		if weightier.is_empty() and not given.is_empty() and given.all(func(r): return str(r.get("channel", "")) == "circumstantial"):
			var clues: float = float(requested.get(pid, 0.0))
			if clues >= Tuning.Workshop.REASON_ELIMINATION_MIN_REQ:
				weightier = non_ctx_roots
		var total_req: float = float(requested.get(pid, 0.0)) + float(circ_requested.get(pid, 0.0))
		# Someone whose every reason fell short of the minimum still says this much: never silent, never a false reason (Michael, Dec 29).
		if not given.is_empty():
			# Only over a faint reason: a clue that did a fair part of it says more than "the reports considered together".
			var best: float = given.reduce(func(most, r): return maxf(most, float(r.get("contrib", 0.0))), 0.0)
			if weightier.is_empty() or best >= faint_share * total_req:
				continue
		elif reasons.has(pid):
			total_req = maxf(total_req, MIN_SUSPECT_REQUESTED)   # however faint: the judge may suspect them where what's acted on hardly does
		elif total_req < Tuning.Workshop.REASON_ELIMINATION_MIN_REQ:
			continue
		var txt: String = "the reports considered together point toward them" if not non_ctx_roots.is_empty() else "narrowing down who hasn't been cleared points toward them"
		reasons[pid] = [{
			"card_id": "workshop:joint:" + pid,
			"card_kind": "joint",
			"channel": "elimination",
			"source": "",
			"relay_source": "",
			"role": "",
			"night": -1,
			"block": "",
			"contrib": total_req,
			"strength": clampf(total_req * 1.4, 0.25, 0.70),
			"why_own": txt,
			"why_public": txt,
			"joint": true,
			"root_ids": weightier.duplicate() if not given.is_empty() else non_ctx_roots.duplicate(),
			"owners": [],
			"fell_short": reasons.has(pid),
		}] + given.slice(0, MAX_REASONS_PER_TARGET - 1)
