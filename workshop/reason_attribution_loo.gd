## The joint leave-one-out pass: which multi-card contradictions carry a suspicion, in the
## same model (connections) or by refitting, and which cards were weighed together (split
## from `workshop/reason_attribution.gd`; part of its inheritance chain).
extends "res://workshop/reason_attribution_whys.gd"

static func _augment_joint_leave_one_out(
	items_by_id: Dictionary,
	view: Dictionary,
	reps: Array,
	attended: Array,
	loo_ctx: Dictionary,
	pid: String,
	p_idx: int,
	pr0: Dictionary,
	full_shift: float,
	self_id: String,
	belief_scale: float
) -> void:
	var pid_cards: Array = []
	for ac in attended:
		if not ac.get("quoted", false) and (str(ac.get("source", "")) == pid or pid in _mentions(ac)):
			pid_cards.append(str(ac.get("id", "")))

	# A) Movement-level leave-one-out: e.g., complete Vigil / coverage ruling out `pid`'s claimed duty walk.
	if LiveActivity.available(view):
		var t_person: Dictionary = view.people[p_idx]
		var pid_duty_cards: Array = attended.filter(func(c): return not c.get("quoted", false) and str(c.get("source", "")) == pid and str(c.get("kind", "")) == "report" and str(c.get("role", "")) in ["nightwatch", "warden", "medium", "lamplighter"])
		if not pid_duty_cards.is_empty():
			var full_lg: float = LiveActivity._likelihood(view, attended, t_person, "good")
			var full_ld: float = LiveActivity._likelihood(view, attended, t_person, "demon")
			var full_lm: float = LiveActivity._likelihood(view, attended, t_person, "minion")
			if full_lg <= 1e-12 and (full_ld > 1e-12 or full_lm > 1e-12):
				for dcard in pid_duty_cards:
					var d_night: int = int(dcard.get("night", -1))
					for obs in attended:
						if obs.get("quoted", false) or str(obs.get("id", "")) == str(dcard.get("id", "")):
							continue
						if int(obs.get("night", -1)) != d_night or str(obs.get("kind", "")) not in ["sighting", "coverage", "alibi"]:
							continue
						if not weighed_together(loo_ctx.get("combined", null), str(obs.get("id", "")), str(dcard.get("id", ""))):
							continue
						var without_obs: Array = attended.filter(func(x): return str(x.get("id", "")) != str(obs.get("id", "")))
						if LiveActivity._likelihood(view, without_obs, t_person, "good") > 1e-9:
							# Its weight is what its own card moved, as in part B, not the listener's whole case against them (Beadle, Dec 26; #1486).
							var own_obs: bool = str(obs.get("source", "")) == self_id
							var moved: Variant = _card_drop(loo_ctx, view, reps, obs if own_obs else dcard, pid, p_idx, pr0, full_shift)
							if moved == null or float(moved) < 0.08 or 0.45 * float(moved) * belief_scale < MIN_ITEM_CONTRIB:
								continue
							var obs_id: String = str(obs.get("id", ""))
							var d_id: String = str(dcard.get("id", ""))
							var d_blk: String = str(dcard.get("data", {}).get("block", dcard.get("block", "")))
							var txt: String = "their claimed %s duty on %s contradicts who was actually seen there" % [C.role_name(str(dcard.get("role", ""))), C.block_name(d_blk) if d_blk in C.BLOCKS else "that block"]
							_put_item(items_by_id, {
								"card_id": obs_id if own_obs else d_id,
								"card_kind": str(obs.get("kind", "sighting")) if own_obs else "report",
								"channel": "joint_contradiction",
								"source": str(obs.get("source", "")),
								"relay_source": "",
								"role": str(dcard.get("role", "")),
								"night": d_night,
								"block": d_blk,
								"contrib": 0.45 * float(moved) * belief_scale,
								"strength": _strength_from_shift(float(moved), 1.0, own_obs),
								"why_own": txt,
								"why_public": txt,
								"joint": true,
								"root_ids": [obs_id, d_id],
							})

	# B) Report / role-constraint leave-one-out across `attended` cards.
	# Test own cards first so an unshared firsthand reading (e.g. Hollis's Gravedigger vs. Odette's Archivist)
	# anchors the contradiction on the listener's own secret reading rather than the public claim alone.
	var candidates: Array = []
	for c in attended:
		if c.get("quoted", false) or str(c.get("kind", "")) not in ["report", "claim"]:
			continue
		var holder_src: String = str(c.get("relay_source", "")) if str(c.get("relay_source", "")) != "" else str(c.get("source", ""))
		if holder_src == self_id:
			candidates.append(c)
	# Other people's cards are tested only when they bear on `pid`: they mention them, or
	# concern a gift `pid` claims or reports with. Each test can re-solve role constraints,
	# so unrelated cards are skipped (purge 2a performance; same contradictions found).
	var pid_roles: Array = []
	for pc in attended:
		if not pc.get("quoted", false) and str(pc.get("source", "")) == pid and str(pc.get("kind", "")) in ["report", "claim"]:
			var pr_role: String = str(pc.get("role", ""))
			if pr_role != "" and pr_role not in pid_roles:
				pid_roles.append(pr_role)
	var others: Array = []
	for c in attended:
		if c.get("quoted", false) or str(c.get("kind", "")) not in ["report", "claim"]:
			continue
		var holder_src2: String = str(c.get("relay_source", "")) if str(c.get("relay_source", "")) != "" else str(c.get("source", ""))
		if holder_src2 == self_id or holder_src2 == pid:
			continue
		var c_role: String = str(c.get("role", ""))
		var c_data_role: String = str(c.get("data", {}).get("role", "")) if c.get("data", {}) is Dictionary else ""
		if pid in _mentions(c) or c_role in pid_roles or (c_data_role != "" and c_data_role in pid_roles):
			others.append(c)
	candidates.append_array(others.slice(0, LOO_MAX_OTHER_CARDS))

	var found_own_joint: bool = false
	for cand in candidates:
		var cid: String = str(cand.get("id", ""))
		var cand_rsrc: String = str(cand.get("relay_source", ""))
		var csrc: String = cand_rsrc if cand_rsrc != "" else str(cand.get("source", ""))
		if csrc != self_id and found_own_joint:
			break
		var crole: String = str(cand.get("role", ""))
		var measured: Variant = _card_drop(loo_ctx, view, reps, cand, pid, p_idx, pr0, full_shift)
		if measured == null:
			continue
		var drop: float = measured
		if drop < 0.08:
			continue
		var joint_contrib: float = 0.45 * drop * belief_scale
		if joint_contrib < MIN_ITEM_CONTRIB:
			continue

		if items_by_id.has(cid):
			var existing: Dictionary = items_by_id[cid]
			if joint_contrib > float(existing.get("contrib", 0.0)):
				existing["contrib"] = joint_contrib
				existing["strength"] = maxf(float(existing.get("strength", 0.3)), _strength_from_shift(drop, 1.0, csrc == self_id))
			continue

		# Its partners are the cards the belief model weighed together with it: the suspect's
		# own, else the other reports. With none, there is no joint reason to give.
		var groups = loo_ctx.get("combined", null)
		var roots: Array = [cid]
		for pc_id in pid_cards:
			if pc_id != cid and pc_id not in roots and weighed_together(groups, cid, pc_id):
				roots.append(pc_id)
		if roots.size() == 1:
			for oc in attended:
				var oc_id: String = str(oc.get("id", ""))
				if not oc.get("quoted", false) and oc_id != cid and str(oc.get("kind", "")) in ["report", "claim"] and weighed_together(groups, cid, oc_id):
					roots.append(oc_id)
		# With no partner the model weighed it with, it is still this card's own measured weight
		# in the belief: cited alone, in the card's own words, not as a pairing.
		var alone: bool = roots.size() == 1 and groups != null
		if csrc == self_id:
			found_own_joint = true
		var why_own: String
		var why_pub: String
		if alone and pid in _mentions(cand):
			# A reading that names them, cited alone in its own words.
			var single_why: Array = _report_why_pair(view, cand, pid, self_id)
			why_own = str(single_why[0])
			why_pub = str(single_why[1])
		else:
			# Taken together, or a reading that moves them only indirectly (one that clears
			# someone else leaves them among the likelier): say what it actually says (Codex on #444).
			var whys: Dictionary = joint_whys(view, cand, pid, csrc, self_id, crole, attended)
			why_own = whys.own
			why_pub = whys.public

		_put_item(items_by_id, {
			"card_id": cid,
			"card_kind": str(cand.get("kind", "report")),
			"channel": "report" if alone else "joint_contradiction",
			"source": csrc,
			"relay_source": cand_rsrc,
			"role": "medium" if cand_rsrc != "" else crole,
			"night": int(cand.get("relay_observed_at", {}).get("day", cand.get("night", -1))) if cand_rsrc != "" else int(cand.get("night", cand.get("observed_at", {}).get("day", -1))),
			"block": str(cand.get("block", "")),
			"contrib": joint_contrib,
			"strength": _strength_from_shift(drop, 1.0, csrc == self_id),
			"why_own": why_own,
			"why_public": why_pub,
			"joint": not alone,
			"root_ids": roots,
		})


## Measurement switch (on in play): a leave-one-out drop is measured within this model (see
## _augment_joint_leave_one_out). Off, it is measured against the belief's own shift, as
## before Nov 17, for showing what the fix changes on a replay.
static var same_model_loo: bool = true

## How far removing `cand` lowers the listener's shift against `pid`, for the weight of a "taken together" reason: by the belief model itself, else
## by the attribution's own refit (playtest 89077, note 3). Null where nothing fits without it.
static func _card_drop(loo_ctx: Dictionary, view: Dictionary, reps: Array, cand: Dictionary, pid: String, p_idx: int, pr0: Dictionary, full_shift: float) -> Variant:
	var cx_drop: Variant = _connections_drop(loo_ctx, str(cand.get("id", "")), pid, pr0)
	if cx_drop != null:
		return float(cx_drop)
	var post_wo: PackedFloat64Array = _loo_post(loo_ctx, cand)
	var use_reps: Array = loo_ctx.get("reps", reps)
	var pr_wo: Dictionary = _person_probs(view, use_reps, post_wo, p_idx)
	if pr_wo.total <= 1e-18:
		return null
	var with_shift: float = full_shift
	if same_model_loo:
		var base_id: String = LOO_NONE if _needs_fits_recheck(loo_ctx, cand) else LOO_FULL
		var pr_all: Dictionary = _person_probs(view, use_reps, _loo_post(loo_ctx, {"id": base_id}), p_idx)
		if pr_all.total <= 1e-18:
			return null
		with_shift = CaseEval.shift(pr0.evil, pr_all.evil)
	return with_shift - CaseEval.shift(pr0.evil, pr_wo.evil)


## Everyone's chance of being evil without card `cid`, by the refresh `cx` came from. Kept with it, for every suspect and for the words given
## (SuspicionCause), so a card is only ever left out once a refresh.
static func without_card(cx: Dictionary, cid: String) -> Dictionary:
	if not cx.has("without"):
		cx["without"] = {}
		cx["without_memo"] = {}
	if not cx.without.has(cid):
		cx.without[cid] = load("res://workshop/connections.gd").drop_card_posterior(cx.view, cx.value, cx.weigher, cx.held, cx.state, cx.result, cid, cx.without_memo)
	return cx.without[cid]


## What leaving card `cid` out changes in the belief model itself (the connections refresh
## that formed this belief, Jury's inputs in ctx.cx): the shift in `pid`'s chance of being
## evil from the prior with every held card, less the same without this one. null when the
## inputs aren't there (a Test juror or ghost listener, tools), so the caller falls back to its own model.
## One connections refresh per card, memoised for every suspect.
static func _connections_drop(ctx: Dictionary, cid: String, pid: String, pr0: Dictionary) -> Variant:
	var cx: Dictionary = ctx.get("cx", {})
	if cx.is_empty() or not cx.get("result", {}).has("posterior") or cid not in cx.get("held", []):
		return null
	var without: Dictionary = without_card(cx, cid)
	# The judge's scale on both sides (Connections.drop_card_posterior; the acting layer, Michael,
	# Dec 15, squashes only what the NPC acts on).
	var full_p: float = float(cx.result.get("judge_posterior", cx.result.posterior).get(pid, -1.0))
	var wo_p: float = float(without.get(pid, -1.0))
	if full_p < 0.0 or wo_p < 0.0:
		return null
	return CaseEval.shift(pr0.evil, full_p) - CaseEval.shift(pr0.evil, wo_p)


## What a trace at a murder scene did to the listener's shift against `pid`, as _connections_drop. 0 where there's no belief to ask (a Test juror,
## tools), or they don't hold it.
static func _trace_drop(ctx: Dictionary, cid: String, pid: String, pr0: Dictionary) -> float:
	var drop: Variant = _connections_drop(ctx, cid, pid, pr0)
	return float(drop) if drop != null else 0.0


## The ids `_loo_post` takes for "remove nothing": LOO_FULL with the full fits, LOO_NONE with
## the role fits re-checked over every card, as for a removal that needs the re-check.
const LOO_FULL: String = "__loo_full__"
const LOO_NONE: String = "__loo_none__"

## Whether leaving `cand` out changes the role fits enough to re-check them.
static func _needs_fits_recheck(ctx: Dictionary, cand: Dictionary) -> bool:
	var l_cid: String = str(cand.get("id", ""))
	var l_role: String = str(cand.get("role", ""))
	return (
		str(cand.get("kind", "")) == "claim"
		or l_role in ["gainsayer", "gravedigger", "archivist", "clerk", "seer", "martyr", "veteran", "chronicler", "augur", "magistrate", "surveyor", "coroner", "registrar"]
		or ctx.attended.any(func(o): return not o.get("quoted", false) and str(o.get("id", "")) != l_cid and str(o.get("role", "")) == l_role)
		or (l_role in CoronerList.NAMES and ctx.attended.any(func(o): return not o.get("quoted", false) and CoronerList.told(o)))
	)

## The card sets the belief model weighed together in this refresh (Jury's `cx`): each item
## (a unit, the movement connection, the day connection), the core (its seed and member items
## and the firsthand cards, judged jointly), and each stored case it counted. Null when there
## is no belief result to read (tests, tools): then nothing is filtered.
static func combined_groups(cx: Dictionary):
	var result: Dictionary = cx.get("result", {})
	if cx.is_empty() or not result.has("items"):
		return null
	var groups: Array = []
	var by_key: Dictionary = {}
	for it in result.get("items", []):
		var ids: Array = it.get("cards", [])
		by_key[str(it.get("key", ""))] = ids
		if ids.size() > 1:
			groups.append(_id_set(ids))
	var core: Dictionary = result.get("core", {})
	var core_ids: Array = core.get("firsthand", []).duplicate()
	for key in core.get("seed", []) + core.get("members", []):
		core_ids.append_array(by_key.get(str(key), []))
	if core_ids.size() > 1:
		groups.append(_id_set(core_ids))
	var counted: Array = []
	for entry in result.get("cases", {}).get("entries", []):
		counted.append(str(entry.get("key", "")))
	for cs in cx.get("state", {}).get("cases", []):
		if str(cs.get("key", "")) in counted and cs.get("cards", []).size() > 1:
			groups.append(_id_set(cs.cards))
	return groups

static func _id_set(ids: Array) -> Dictionary:
	var out: Dictionary = {}
	for id in ids:
		out[str(id)] = true
	return out

## Whether the belief model weighed cards `a` and `b` together (combined_groups); always true
## when there is no belief result to read.
static func weighed_together(groups, a: String, b: String) -> bool:
	if groups == null:
		return true
	for g in groups:
		if g.has(a) and g.has(b):
			return true
	return false


## The class posterior without one report or claim (memoised per refresh). With LOO_NONE,
## nothing is left out but the role fits are re-checked as for a removal.
static func _loo_post(ctx: Dictionary, cand: Dictionary) -> PackedFloat64Array:
	var l_cid: String = str(cand.get("id", ""))
	if ctx.memo.has(l_cid):
		return ctx.memo[l_cid]
	if ctx.cc.get("no_move", false) and ctx.has("cc_cards"):
		# Rare fallback: _connections_drop returned null, so recompile with movement before reading cc.move.
		ctx.cc = CaseEval.compile(ctx.view, ctx.cc_cards, ctx.scoped_case, [], false)
		ctx.nc = ctx.cc.team.size()
		var u_fb: Array = Solver.universe(ctx.view)
		var fb_reps: Array = []
		for ci in range(ctx.nc):
			fb_reps.append(u_fb[ctx.cc.rep[ci]])
		ctx.reps = fb_reps
		ctx.erase("fits_full")
		ctx.erase("like_full")
		ctx.erase("move_full")
		ctx.erase("test_full")
		ctx.memo.clear()
	var cc: Dictionary = ctx.cc
	var attended: Array = ctx.attended
	if not ctx.has("fits_full"):
		var errs: Array = []
		for r_card in cc.reports:
			errs.append(CaseEval.reading_error(ctx.view, r_card, ctx.eval_listener, ctx.own_ids))
		var fits_full: PackedFloat64Array = _apply_curse_good(ctx.view, cc, CaseEval._class_fits(ctx.view, cc, attended, ctx.knowledge), ctx.knowledge)
		var like_full: PackedFloat64Array = CaseEval._class_like(cc, errs, -1)
		var move_full: PackedFloat64Array = cc.move if cc.movement_ok else PackedFloat64Array()
		if not cc.movement_ok:
			move_full.resize(ctx.nc)
			move_full.fill(0.0)
		ctx["errs"] = errs
		ctx["fits_full"] = fits_full
		ctx["like_full"] = like_full
		ctx["move_full"] = move_full
		ctx["test_full"] = CaseEval._test_like(ctx.view, cc, ctx.eval_listener, ctx.own_ids)
	var rep_idx: int = -1
	for j in range(cc.reports.size()):
		if str(cc.reports[j].get("id", "")) == l_cid:
			rep_idx = j
			break
	var like_wo: PackedFloat64Array = CaseEval._class_like(cc, ctx.errs, rep_idx) if rep_idx >= 0 else ctx.like_full
	var fits_wo: PackedFloat64Array = ctx.fits_full
	if l_cid == LOO_NONE or (l_cid != LOO_FULL and _needs_fits_recheck(ctx, cand)):
		fits_wo = _subset_fits(ctx.view, cc, attended.filter(func(o): return str(o.get("id", "")) != l_cid), ctx.knowledge)
	var post_wo: PackedFloat64Array = PackedFloat64Array()
	post_wo.resize(ctx.nc)
	for c_idx in range(ctx.nc):
		post_wo[c_idx] = cc.count[c_idx] * ctx.team_prior[cc.team[c_idx]] * fits_wo[c_idx] * like_wo[c_idx] * ctx.move_full[c_idx] * ctx.test_full[c_idx]
	ctx.memo[l_cid] = post_wo
	return post_wo
