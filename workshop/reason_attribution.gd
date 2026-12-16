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
	if ev.get("impossible", false):
		return {}
	var self_id: String = str(listener.get("id", ""))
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
	if suspect_ids.is_empty():
		return {}

	var knowledge: Dictionary = eval_listener.get("knowledge", {})
	var own_ids: Array = knowledge.get("own_reports", [])
	if own_ids.is_empty():
		own_ids = knowledge.get("attention_reports", [])
	var cc: Dictionary = CaseEval.compile(view, CaseEval._list_broken(view, CaseEval._route_trusted(attended, eval_listener), eval_listener), scoped_case, [])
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

	# Precompute full posterior weights, single-report class weights, and leave-one-out
	# class posteriors ONCE per refresh rather than repeating role-table solves per suspect.
	var errs: Array = []
	for r_card in cc.reports:
		errs.append(CaseEval.reading_error(view, r_card, eval_listener, own_ids))
	var fits_full: PackedFloat64Array = _apply_curse_good(view, cc, CaseEval._class_fits(view, cc, attended, knowledge), knowledge)
	var like_full: PackedFloat64Array = CaseEval._class_like(cc, errs, -1)
	var move_full: PackedFloat64Array = cc.move if cc.movement_ok else PackedFloat64Array()
	if not cc.movement_ok:
		move_full.resize(nc)
		move_full.fill(0.0)
	var test_full: PackedFloat64Array = CaseEval._test_like(view, cc, eval_listener, own_ids)

	var attended_map: Dictionary = {}
	for ac in attended:
		attended_map[str(ac.get("id", ""))] = true

	var single_report_pre: Dictionary = {}
	for card in attended:
		if card.get("quoted", false) or str(card.get("kind", "")) != "report":
			continue
		var sc_role: String = str(card.get("role", ""))
		if sc_role in ["nightwatch", "lamplighter"] or card.get("duty_only", false):
			continue
		var sc_id: String = str(card.get("id", ""))
		var r_tab: PackedByteArray = Solver.report_table(view, card)
		var v_tab: PackedByteArray = CaseEval._valid_table(view, card)
		var sc_err: float = CaseEval.reading_error(view, card, eval_listener, own_ids)
		var sc_q: float = CaseEval.chance_content(view, card)
		var f_one: PackedFloat64Array = _subset_fits(view, cc, [card], knowledge)
		var w_one: PackedFloat64Array = PackedFloat64Array()
		w_one.resize(nc)
		for c_idx in range(nc):
			var u_idx: int = cc.rep[c_idx]
			var st: int = 0 if r_tab[u_idx] == 1 else (1 if v_tab[u_idx] == 1 else 2)
			w_one[c_idx] = cc.count[c_idx] * team_prior[cc.team[c_idx]] * f_one[c_idx] * CaseEval._factor(st, sc_err, sc_q)
		single_report_pre[sc_id] = {"w_one": w_one, "err": sc_err}

	# Leave-one-out posteriors are computed lazily, once per card per refresh, and only
	# for suspects whose single-card reasons don't already explain the shift (each one
	# can re-solve role constraints, the dominant refresh cost).
	var loo_ctx: Dictionary = {"view": view, "cc": cc, "attended": attended, "knowledge": knowledge,
		"errs": errs, "team_prior": team_prior, "fits_full": fits_full, "like_full": like_full,
		"move_full": move_full, "test_full": test_full, "nc": nc, "memo": {}}
	loo_ctx["cx"] = cx  # the belief model's own inputs (Jury), for _connections_drop
	loo_ctx["cx_memo"] = {}
	# The card sets the belief model weighed together, so a joint reason names only a pairing
	# the NPC actually put together (section 6; Beadle, Nov 20).
	loo_ctx["combined"] = combined_groups(cx)

	var out: Dictionary = {}
	for pid in suspect_ids:
		var p_idx: int = Solver.person_index(view, pid)
		if p_idx < 0:
			continue
		var pr0: Dictionary = _person_probs(view, reps, base_w, p_idx)
		var items_by_id: Dictionary = {}

		# 1. Direct single-card report, claim, movement, trace, and challenge evaluation.
		for card in held:
			if card.get("quoted", false):
				continue
			var cid: String = str(card.get("id", ""))
			var ckind: String = str(card.get("kind", ""))
			var csrc: String = str(card.get("source", ""))

			if ckind == "report":
				var crole: String = str(card.get("role", ""))
				if crole == "nightwatch":
					var seen_list: Array = card.get("data", {}).get("seen", [])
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
						var nw_item: Dictionary = _score_movement_sighting(view, attended, card, pid, p_idx, pr0, listener, self_id, belief_scale)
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
					var mov_item: Dictionary = _score_movement_sighting(view, attended, card, pid, p_idx, pr0, listener, self_id, belief_scale)
					if not mov_item.is_empty():
						_put_item(items_by_id, mov_item)

			elif ckind == "trace" and attended_map.has(cid) and card.get("data", {}).has("family"):
				var tr_eval: Dictionary = LiveActivity.evaluate_trace_for_person(view, attended, card, pid)
				if str(tr_eval.get("state", "")) == "matches":
					var tr_reason: String = str(tr_eval.get("reason", ""))
					var tr_txt: String = ("a trace at the murder scene fits them (%s)" % tr_reason) if tr_reason != "" else "a trace at the murder scene fits them"
					_put_item(items_by_id, {
						"card_id": cid, "card_kind": "trace", "channel": "trace",
						"source": csrc, "relay_source": "", "role": "",
						"night": int(card.get("night", -1)), "block": str(card.get("data", {}).get("scene_block", card.get("block", ""))),
						"contrib": 0.14, "strength": 0.48,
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
				items_by_id, view, reps, attended, loo_ctx,
				pid, p_idx, pr0, full_shift, self_id, belief_scale
			)

		if not items_by_id.is_empty():
			var ranked: Array = items_by_id.values()
			ranked.sort_custom(func(a, b): return float(a.get("contrib", 0.0)) > float(b.get("contrib", 0.0)))
			out[pid] = ranked.slice(0, MAX_REASONS_PER_TARGET)
	return out


static func attach_owners(reasons: Dictionary, owners: Dictionary, public_good: Array = []) -> Dictionary:
	var out: Dictionary = {}
	for pid in reasons:
		if pid in public_good:
			continue
		var copy_list: Array = []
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
		if not reasons.get(pid, []).is_empty():
			continue
		var total_req: float = float(requested.get(pid, 0.0)) + float(circ_requested.get(pid, 0.0))
		if total_req < Tuning.Workshop.REASON_ELIMINATION_MIN_REQ:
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
			"root_ids": non_ctx_roots.duplicate(),
			"owners": [],
		}]
