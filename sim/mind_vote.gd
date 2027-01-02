## Voting: how each NPC weighs a nomination, the dry run, and the lines that explain a no
## (split from `sim/mind_meeting.gd`).
extends "res://sim/mind_meeting_base.gd"


## One NPC's vote on a nomination. statement is always "" since Speak against / in defence
## was replaced by presenting a case (Michael, option (b), Nov 19): a case moves a voter through
## what it believes, not through a free nudge on the vote. Kept as a parameter for the callers.
## `refresh` false is for dry runs only (dry_vote): no `reconsider` first and no shadow, so the
## dry run leaves the voter as it found it. Play always refreshes.
static func vote(w, v, nominee: String, nominator: String, player_yes: bool, statement: String, yes_so_far: int, refresh: bool = true) -> bool:
	var id = w.dlog.decision(v.id, "vote", "start", null, {"nominator": nominator,
		"player_yes": player_yes, "statement": statement, "yes_so_far": yes_so_far,
		"route": "self" if v.id == nominee else "evil_strategy" if v.is_evil() else "good_threshold"}, nominee)
	var result = _vote_impl(w, v, nominee, nominator, player_yes, statement, yes_so_far, id, refresh)
	w.dlog.decision(v.id, "vote", "outcome", result, {}, nominee, id)
	return result

static func _vote_impl(w, v, nominee: String, nominator: String, player_yes: bool, statement: String, yes_so_far: int, trace_id: int, refresh: bool = true) -> bool:
	if v.id == nominee:
		w.dlog.think(v.id, "vote", "Votes no on own execution.", {"nominee": nominee, "yes": false})
		return false
	var holds: String = MartyrDeclare.holds_vote(w, v, nominee, nominator, yes_so_far + int(player_yes))
	if holds != "":
		# Lever (b) (Michael, Nov 29): one that means to declare for them can't have voted yes.
		w.dlog.think(v.id, "vote", "Votes no on %s, to keep the Martyr's declaration open%s." % [nominee, " (its bluff)" if holds == "bluff" else ""], {"martyr_holds": holds, "yes": false})
		return false
	if v.is_evil():
		var scion_safe: bool = Evil.scion_fallback_active(w)
		if C.is_demon(w.by_id[nominee].role) and not scion_safe:
			w.dlog.think(v.id, "team_survival", "Votes no on the Demon: later voters can make even an early vote decisive.")
			return false
		# Unless it has since been talked round aloud: then the check below has it vote as it spoke (Codex on #1268).
		if v.id == nominator and not Evil.is_teammate(w, v, nominee) and Evil.said_side(w, v, nominee) != "for":
			w.dlog.think(v.id, "vote", "YES on %s. Follows through on own nomination." % nominee, {"evil": true})
			return true
		var evil_yes: bool = Evil.evil_vote(w, v, nominee, yes_so_far, player_yes)
		if not C.SHADOW_SELF:
			return evil_yes
		var have = yes_so_far + (1 if player_yes else 0)
		var order: Array = w.vote_order(nominee)
		var my_idx: int = order.find(v.id)
		var expected_later: int = 0
		var remaining_possible: int = 0
		if my_idx >= 0:
			for k_idx in range(my_idx + 1, order.size()):
				var rem_id: String = order[k_idx]
				if rem_id == nominee:
					continue
				remaining_possible += 1
				if rem_id == "player" or not w.by_id.has(rem_id):
					continue
				var rem_n = w.by_id[rem_id]
				if rem_n.is_evil() and evil_yes:
					expected_later += 1
				elif w.stances.get(rem_id, {}).get("target", "") == nominee and int(w.stances.get(rem_id, {}).get("day", -1)) == w.day:
					expected_later += 1
		var target_votes: int = maxi(w.vote_threshold(), int(w.meeting.get("block_count", 0)))
		var cur_block: String = w.meeting.get("block", "")
		var demon_on_block: bool = cur_block != "" and cur_block == w.demon_id
		if v.id == w.demon_id and demon_on_block and not scion_safe and evil_yes and not Evil.is_teammate(w, v, nominee) and have + 1 + remaining_possible >= target_votes:
			w.dlog.think(v.id, "team_survival", "Demon on the block backs counter-nominee %s: survival overrides cover." % nominee)
			return true
		# Having spoken up for them at this meeting, a yes would be the odd thing out: its word is its cover
		# now (Michael, Dec 22; playtest 32927). Saving its Demon from the block still comes first.
		if Evil.said_side(w, v, nominee) == "for" and not (evil_yes and Evil.demon_needs_rescue(w)):
			w.dlog.think(v.id, "vote", "no on %s. Evil: spoke up for them at this meeting, and votes as it spoke." % nominee, {"evil": true, "use": "said_for"})
			return false
		if Evil.said_yes(w, v, nominee):
			w.dlog.think(v.id, "vote", "YES on %s. Evil: said at this meeting that it would vote to hang them, and does." % nominee, {"evil": true, "use": "said_yes"})
			return true
		# Shadow self (step 2): vote as their good self would, unless breaking cover is worth it.
		# A dry run (refresh false) doesn't wake the shadow, whose sync and creation would stay behind.
		var sh_yes = shadow_eval(w, v, func(sh): return vote(w, sh, nominee, nominator, player_yes, statement, yes_so_far)) if refresh else null
		if sh_yes == null or sh_yes == evil_yes:
			return evil_yes
		var projected: int = have + 1 + expected_later
		var pivot = 1.0 if (absi(have + 1 - target_votes) <= 1 or (projected >= target_votes - 1 and have + 1 <= target_votes + 1)) else 0.45
		var landslide: bool = have >= target_votes or projected >= target_votes + 2
		var mate_on_block: bool = cur_block != "" and w.by_id.has(cur_block) and w.by_id[cur_block].is_evil()
		var rescue: float = 0.0
		if demon_on_block:
			rescue = (Tuning.Meeting.EVIL_VOTE_RESCUE_MINION * (0.5 if v.role == "scion" else 1.0)) if scion_safe else Tuning.Meeting.EVIL_VOTE_RESCUE_DEMON
		elif mate_on_block:
			rescue = Tuning.Meeting.EVIL_VOTE_RESCUE_MINION
		var mate_pivot: float = 1.0 if pivot >= 1.0 else (Tuning.Meeting.EVIL_VOTE_LANDSLIDE_PIVOT if landslide else Tuning.Meeting.EVIL_VOTE_NONPIVOTAL_TEAMMATE)
		var stakes: float = _evil_vote_stakes(w, v, nominee, evil_yes, pivot, mate_pivot, rescue)
		if Evil.is_teammate(w, v, nominee) and not evil_yes:
			stakes = Evil.worth_saving(w, v, nominee, stakes, have, _cast_before(w, v, nominee), _would_block(w, have))
		var detail = "%s on %s (good self: %s)" % ["YES" if evil_yes else "no", nominee, "yes" if sh_yes else "no"]
		return evil_yes if evil_override(w, v, "vote", stakes, 0.6, detail) else sh_yes
	if refresh:
		reconsider(w, v, "thinking it over before the vote")
	var score := threshold_score(w, v, nominee, nominator, player_yes)
	var parts: Dictionary = score.parts
	var s: float = score.total
	var need: float = score.need
	var yes: bool = s >= need
	var conf_need: float = score.confidence
	var early_need: float = score.early
	var para_need: float = score.paranoia
	var urg_need: float = score.urgency
	var block: String = w.meeting["block"]
	var exact_parts: Dictionary = parts.duplicate()
	exact_parts["suspicion"] = susp(v, nominee) # pressure is reported separately
	w.dlog.decision(v.id, "vote", "evaluation", yes, {"parts": exact_parts,
		"score": s, "threshold": need, "comparison": ">=", "margin": s - need,
		"inputs": {"confidence": trait_of(v, "confidence"), "composure": trait_of(v, "composure"),
			"paranoia": paranoia(w, v), "trust": v.trust, "credibility": v.credibility, "trust_in_nominee": v.npc_trust.get(nominee, 0.5), "suspicion": susp(v, nominee)},
		"threshold_parts": {"base": Tuning.Meeting.VOTE_BASE_NEED,
			"confidence": conf_need, "early_day": early_need, "paranoia": para_need, "urgency": urg_need},
		"trust": v.trust, "block": block,
		"shared_execution_priority": execution_priority(v, nominee), "shared_execution_weight": C.SHARED_EXECUTION_PRIORITY_WEIGHT,
		"reluctance_rounding": "martyr contribution retains existing two-decimal rounding"}, nominee, trace_id)
	parts["total"] = snappedf(s, 0.01)
	parts["need"] = snappedf(need, 0.01)
	# The unrounded margin, so the sweep can tell which close no votes the block preference turned
	# (Codex on #1145; Michael, Dec 20). Log only.
	parts["exact_margin"] = s - need
	w.dlog.think(v.id, "vote", "%s on %s (score %.2f vs %.2f)." % ["YES" if yes else "no", nominee, s, need], parts)
	# The parts behind the vote, for the resistance lines (M2d). An evil voter's are its
	# good self's: the shadow runs this same path under the same id.
	if w.meeting.has("vote_parts"):
		w.meeting["vote_parts"][v.id] = {"parts": exact_parts, "margin": s - need, "yes": yes}
	return yes

## Shared arithmetic for a normal good ballot and the post-case estimate (Michael, Dec 17).
## The comparison keeps the actual meeting, removes the player's vote signal and supplies
## alternate suspicion and priority. No reconsideration, decision draws or logging here.
static func threshold_score(w, v, nominee: String, nominator: String, player_yes: bool, alternate: Dictionary = {}) -> Dictionary:
	var ctx := ballot_inputs(w, v, nominee, nominator, alternate)
	return score_ballot(ctx, player_yes, alternate)


## Freeze the social and meeting terms while the ballot is open (Michael, Dec 21).
## Only beliefs and the public hand vary in the influence comparison. The sole
## reluctance hook (Gravedigger) is independent of base and the other parts.
static func ballot_inputs(w, v, nominee: String, nominator: String, alternate: Dictionary = {}) -> Dictionary:
	var block: String = w.meeting["block"]
	var opposed := block != "" and block != nominee
	var base: float = action_susp(v, nominee)
	var reluctance := {}
	C.role_def(v.role).score_vote_reluctance(w, v, nominee, alternate.get("action", {}).get(nominee, base), paranoia(w, v), reluctance)
	var conf_need: float = -Tuning.Meeting.VOTE_CONFIDENCE_SCALE * (trait_of(v, "confidence") - 0.5) * 2.0
	var early_need: float = Tuning.Meeting.VOTE_DAY1_PENALTY if w.day <= 1 else 0.0
	var para_need: float = -Tuning.Meeting.VOTE_PARANOIA_WEIGHT * paranoia(w, v)
	var urg_need: float = -Tuning.Meeting.VOTE_URGENCY_PER_DEATH * w.npcs.filter(func(m): return not m.alive).size()
	return {"nominee": nominee, "nominator": nominator, "voter": v.id, "base": base,
		"susp": susp(v, nominee), "priority": execution_priority_contribution(v, nominee),
		"resent": _mind().resentment_toward(w, v, nominee), "credibility": v.credibility,
		"player_no": w.meeting.get("player_votes_no", false),
		"nominator_susp": susp(v, nominator) if nominator != "player" else 0.0,
		"block": block, "block_action": action_susp(v, block) if opposed else 0.0,
		"block_resent": _mind().resentment_toward(w, v, block) if opposed else 0.0,
		"spared": opposed and MartyrDeclare.spares(w, v, block), "reluctance": reluctance,
		"trust": v.npc_trust.get(nominee, 0.5), "omen": Burdens.omen_vote_cost(w, nominee, v),
		"confidence": conf_need, "early": early_need, "paranoia": para_need, "urgency": urg_need,
		"curse": revenant_fear_cost(w, v, nominee)}


static func score_ballot(ctx: Dictionary, player_yes: bool, alternate: Dictionary) -> Dictionary:
	var nominee: String = ctx.nominee
	var nominator: String = ctx.nominator
	var base: float = alternate.get("action", {}).get(nominee, ctx.base)
	var nominee_susp: float = alternate.get("suspicion", {}).get(nominee, ctx.susp)
	var priority: float = alternate.get("priority", {}).get(nominee, ctx.priority)
	var v_resent: float = ctx.resent
	var conf_need: float = ctx.confidence
	var early_need: float = ctx.early
	var para_need: float = ctx.paranoia
	var urg_need: float = ctx.urgency
	var s = base
	var parts = {"suspicion": snappedf(nominee_susp, 0.01), "town_pressure": base - priority - nominee_susp}
	if C.SHARED_EXECUTION_PRIORITY_WEIGHT != 0.0:
		parts["shared_execution_priority"] = priority
	if v_resent > 0.0:
		parts["resentment"] = v_resent
	if player_yes:
		parts["player_votes_yes"] = Tuning.Meeting.PLAYER_VOTE_YES_SLOPE * ctx.credibility + Tuning.Meeting.PLAYER_VOTE_YES_OFFSET
	elif alternate.is_empty() and ctx.player_no:
		# The player's no, mirrored at about two-thirds of the yes (Michael, Nov 19). Only a
		# real vote sets it, so would_vote and other dry runs stay neutral.
		parts["player_votes_no"] = -(Tuning.Meeting.PLAYER_VOTE_NO_SLOPE * ctx.credibility + Tuning.Meeting.PLAYER_VOTE_NO_OFFSET)
	if nominator != "player" and alternate.get("suspicion", {}).get(nominator, ctx.nominator_susp) > Tuning.Meeting.VOTE_DISTRUST_NOMINATOR_MIN_SUSP:
		parts["distrusts_nominator"] = Tuning.Meeting.VOTE_DISTRUST_NOMINATOR_OFFSET
	var block: String = ctx.block
	if block != "" and block != nominee and (alternate.get("action", {}).get(block, ctx.block_action) + ctx.block_resent) >= (base + v_resent) and not ctx.spared:
		parts["prefers_block"] = Tuning.Meeting.VOTE_PREFERS_BLOCK_OFFSET
	parts.merge(ctx.reluctance)
	# Strong trust in the nominee blunts the social push to hang them (Michael, Nov 22): the
	# town's consensus and the Demonologist's yes count for less, not the evidence.
	var t_nom: float = float(ctx.trust)
	if t_nom > Tuning.Meeting.VOTE_TRUST_DAMP_START:
		var damp: float = Tuning.Meeting.VOTE_TRUST_DAMP_MAX * minf(1.0, (t_nom - Tuning.Meeting.VOTE_TRUST_DAMP_START) / (1.0 - Tuning.Meeting.VOTE_TRUST_DAMP_START))
		var social: float = maxf(0.0, float(parts.get("town_pressure", 0.0))) + maxf(0.0, float(parts.get("player_votes_yes", 0.0)))
		if social > 0.0:
			parts["trusts_nominee"] = -damp * social
	var omen_cost: float = ctx.omen  # a claimed Ill-Omened (burdens prototype)
	if omen_cost != 0.0:
		parts["ill_omened_cost"] = omen_cost
	for k in parts:
		if k not in ["suspicion", "town_pressure", "shared_execution_priority"]:
			s += parts[k]
	var need: float = Tuning.Meeting.VOTE_BASE_NEED + conf_need + early_need + para_need + urg_need
	if ctx.voter == nominator and (block == "" or block == nominee or base > alternate.get("action", {}).get(block, ctx.block_action)) and s < need:
		var commit_gap: float = (need - s) + Tuning.Meeting.VOTE_SELF_NOMINATION_MARGIN
		parts["self_nomination"] = commit_gap
		s += commit_gap
	# They take the nominee for the Revenant while its totem may stand: the rope would curse one
	# of the town. A cost on the vote, not a veto (Michael, Dec 15: replaces the Dec 6 absolute
	# veto): a voter only moderately sure holds back, and says why; a very sure one still votes yes.
	var curse_cost: float = ctx.curse
	if curse_cost > 0.0:
		parts["revenant_curse"] = -curse_cost
		s -= curse_cost
	return {"parts": parts, "total": s, "need": need, "confidence": conf_need,
		"early": early_need, "paranoia": para_need, "urgency": urg_need}

## What fearing the Revenant's curse costs `v`'s case for hanging `nominee` (Michael, Dec 15:
## replaces the Dec 6 absolute veto): Meeting.REVENANT_CURSE_FEAR while `v` fears it, else 0. The
## fear gives way when the rope would win: at four or fewer alive, the town's last days, or when
## `v` takes the nominee for the Demon (its Demon chance more likely than not). The vote and a
## good nomination both weigh it, so a nominator never calls for a hanging it would refuse.
static func revenant_fear_cost(w, v, nominee: String) -> float:
	if not revenant_curse_feared(w, v, nominee):
		return 0.0
	if w.living().size() <= Tuning.Meeting.REVENANT_FEAR_MAX_ALIVE_LIFTED:
		return 0.0
	if float(load("res://workshop/demon_candidates.gd").demon_chances_of_npc(v).get(nominee, 0.0)) >= Tuning.Meeting.REVENANT_FEAR_DEMON_CHANCE_LIFTED:
		return 0.0
	return Tuning.Meeting.REVENANT_CURSE_FEAR

## Whether `v` holds back from hanging `nominee` for fear of the Revenant's curse (Michael, Dec 6):
## the Revenant is on the script, `v` takes the nominee for it, and no totem has been burned today
## (the town hears when the Demonologist burns one). Imperfect on purpose: a reading naming the
## wrong pair, or a totem hidden again after the burning, still sways them.
static func revenant_curse_feared(w, v, nominee: String) -> bool:
	if w.case_script == null or not ("revenant" in w.case_script.minions):
		return false
	if int(w.totem_burned_day) == int(w.day):
		return false
	return takes_for_revenant(v, nominee, w)


## Whether `v` takes `id` for the Revenant: it believes so (after a curse), or a reading it holds
## names the Revenant among a group that includes them. A reading is held however it came:
## its own, one told to it, one inside a case another NPC relayed in full, or one in a case the
## Demonologist presented to it and hasn't withdrawn (Codex on #855).
static func takes_for_revenant(v, id: String, _w = null) -> bool:
	if str(v.believed_roles.get(id, "")) == "revenant":
		return true
	for e in v.info_log:
		if _names_revenant(str(e.get("role", "")), e.get("data", {}), id):
			return true
	for le in v.ledger.values():
		var meta: Dictionary = le.get("meta", {})
		var kind: String = str(meta.get("kind", ""))
		# A relayed case counts only when it arrived whole, as the shared ledger reads it.
		if kind != "reading" and not (kind == "shared_case" and meta.get("workshop_complete", false)):
			continue
		for r in meta.get("workshop_receipts", {}).values():
			if _receipt_names_revenant(r, id):
				return true
	# A presentation stores its own normalized cards (`evidence`), keyed by fact id; the cards it
	# puts before the listener are those selected and, for a deduction, those its root endorses.
	var st: Dictionary = v.workshop_state
	var withdrawn: Dictionary = st.get("withdrawn", {})
	for key in st.get("presentations", {}):
		if withdrawn.has(key) or withdrawn.has(str(key)):
			continue
		var snap: Dictionary = st.presentations[key]
		var ids: Array = snap.get("selected", []).duplicate()
		if snap.has("board_map") and int(snap.get("root", 0)) != 0:
			ids.append_array(WorkshopLedger.endorsed_facts(snap, int(snap.root)))
		for card in snap.get("evidence", []):
			if card is Dictionary and str(card.get("id", "")) in ids and _receipt_names_revenant(card, id):
				return true
	return false


static func _receipt_names_revenant(r, id: String) -> bool:
	if not (r is Dictionary):
		return false
	var content: Dictionary = r.get("content", r) if r.get("content", r) is Dictionary else r
	return _names_revenant(str(content.get("role", "")), content.get("data", {}), id)


static func _names_revenant(role: String, data: Dictionary, id: String, depth: int = 0) -> bool:
	# A Medium passes on a dead soul's reading wrapped in its own (data.item.entry), as
	# LiveEvidence.social_reading reads it: the reading inside counts (Codex on #855).
	if role == "medium" and depth < 8:
		var item = data.get("item", {})
		if item is Dictionary and str(item.get("type", "")) == "reading" and item.get("entry") is Dictionary:
			var inner: Dictionary = item.entry
			return _names_revenant(str(inner.get("role", "")), inner.get("data", {}) if inner.get("data", {}) is Dictionary else {}, id, depth + 1)
		return false
	if role == "" or not C.has_role_def(role):
		return false
	var rdef = C.role_def(role)
	if rdef.shape != "ROLE_IN_GROUP" or str(data.get("role", "")) != "revenant":
		return false
	var grp = data.get(rdef.role_group_key, [])
	return (grp is Array and id in grp) or str(grp) == id


## Measurement only (Michael, Nov 19: how a case moves votes; Quill's case slate): how the
## good townsfolk would vote on `nominee` if it were nominated now, by `nominator` ("" for a
## neutral nominator), with the player's vote and statement left out. Each good, living voter
## other than the nominee runs the real vote (`_vote_impl`), including its reconsideration, so
## its beliefs refresh as at a real meeting. Nothing else is left behind: no random draw, no
## log entry (nor detailed trace event, nor live-feed record), and the meeting state as it was. Evil voters are left out.
## Returns {yes: [ids], no: [ids], voters, threshold, crosses}. `voters` and `threshold` are
## the real meeting's (World.vote_threshold, the player counted among the voters); `crosses`
## is whether the good yes votes alone reach it.
static func would_vote(w, nominee: String, nominator: String = "") -> Dictionary:
	var rng_state = w.rng.state
	# Run on a copy, and the real one put back, so whoever holds it (the pending nomination, the day's results) still does (found on #1576).
	var meeting_was: Dictionary = w.meeting
	w.meeting = meeting_was.duplicate(true)
	var log_size: int = w.dlog.entries.size()
	var log_seq = w.dlog._seq
	# The detailed trace and the live decision feed don't take these votes either (Codex on #347).
	var was_detailed: bool = w.dlog.detailed
	var was_feed = w.dlog.live_feed
	var was_echo: bool = w.dlog.echo
	w.dlog.detailed = false
	w.dlog.live_feed = null
	w.dlog.echo = false
	if not w.meeting.has("block"):
		w.meeting["block"] = ""
	var yes: Array = []
	var no: Array = []
	for v in w.living():
		if v.id == nominee or v.is_evil():
			continue
		if _vote_impl(w, v, nominee, nominator, false, "", 0, 0):
			yes.append(v.id)
		else:
			no.append(v.id)
	w.rng.state = rng_state
	w.meeting = meeting_was
	w.dlog.entries.resize(log_size)
	w.dlog._seq = log_seq
	w.dlog.detailed = was_detailed
	w.dlog.live_feed = was_feed
	w.dlog.echo = was_echo
	var threshold: int = w.vote_threshold()
	return {"yes": yes, "no": no, "voters": w.voter_count(), "threshold": threshold, "crosses": yes.size() >= threshold}

## How far one voter's vote on `nominee` would sit from its yes line right now (score - need),
## as a dry run: nothing is logged, the world's random stream and the meeting are restored.
## The player's vote isn't known yet, so it isn't counted.
static func dry_margin(w, v, nominee: String, nominator: String = "") -> float:
	var rng_state = w.rng.state
	var meeting_was: Dictionary = w.meeting
	w.meeting = meeting_was.duplicate(true)
	# A switch of evil's Revenant frame noted in here would lose its log line with the rest: put back, so
	# the next real look notes and logs it (Steward A3, Dec 21).
	var frame_was = w.evil_plan.get("revenant_frame", null)
	var log_size: int = w.dlog.entries.size()
	var log_seq = w.dlog._seq
	var was_detailed: bool = w.dlog.detailed
	var was_feed = w.dlog.live_feed
	var was_echo: bool = w.dlog.echo
	w.dlog.detailed = false
	w.dlog.live_feed = null
	w.dlog.echo = false
	if not w.meeting.has("block"):
		w.meeting["block"] = ""
	if not w.meeting.has("block_count"):
		w.meeting["block_count"] = 0
	if not w.meeting.has("vote_parts"):
		w.meeting["vote_parts"] = {}
	_vote_impl(w, v, nominee, nominator, false, "", 0, 0)
	var margin: float = float(w.meeting.get("vote_parts", {}).get(v.id, {}).get("margin", -99.0))
	w.rng.state = rng_state
	w.meeting = meeting_was
	if frame_was != null:
		w.evil_plan["revenant_frame"] = frame_was
	else:
		w.evil_plan.erase("revenant_frame")
	w.dlog.entries.resize(log_size)
	w.dlog._seq = log_seq
	w.dlog.detailed = was_detailed
	w.dlog.live_feed = was_feed
	w.dlog.echo = was_echo
	return margin

## One voter's vote on `nominee` right now, as a pure dry run (narrowing and agency plan, I3;
## Michael, Dec 14): {yes, margin, parts, evil[, early]}. Unlike dry_margin and would_vote it
## doesn't refresh the voter's beliefs first, so it leaves the voter, the world's random stream,
## the log and the meeting exactly as it found them, and a probe can call it mid-game without
## drift. It reads the voter's beliefs as they stand. An evil voter's `yes` is its evil strategy's
## choice without the shadow override, and its margin is null. `early`: decided before any scoring
## (a Martyr keeping its declaration open; margin null). `player_yes`: null leaves the player's
## vote undeclared, as in dry_margin. {} for a dead voter or the nominee.
static func dry_vote(w, v, nominee: String, nominator: String = "", player_yes = null) -> Dictionary:
	if v == null or not v.alive or v.id == nominee:
		return {}
	var rng_state = w.rng.state
	var meeting_was: Dictionary = w.meeting
	w.meeting = meeting_was.duplicate(true)
	# Evil's plan holds caches a vote can fill (a Martyr bluff's intent for the day and nominee,
	# drawn once): restored in place, so a real vote that follows draws as it would have (Codex on #1031).
	var plan_was: Dictionary = w.evil_plan.duplicate(true)
	var log_size: int = w.dlog.entries.size()
	var log_seq = w.dlog._seq
	var was_detailed: bool = w.dlog.detailed
	var was_feed = w.dlog.live_feed
	var was_echo: bool = w.dlog.echo
	w.dlog.detailed = false
	w.dlog.live_feed = null
	w.dlog.echo = false
	if not w.meeting.has("block"):
		w.meeting["block"] = ""
	if not w.meeting.has("block_count"):
		w.meeting["block_count"] = 0
	if not w.meeting.has("vote_parts"):
		w.meeting["vote_parts"] = {}
	if player_yes == false:
		w.meeting["player_votes_no"] = true
	w.meeting["vote_parts"].erase(v.id)
	var cast: bool = _vote_impl(w, v, nominee, nominator, player_yes == true, "", 0, 0, false)
	var vp: Dictionary = w.meeting.get("vote_parts", {}).get(v.id, {}).duplicate(true)
	var evil: bool = v.is_evil()
	w.rng.state = rng_state
	w.meeting = meeting_was
	w.evil_plan.clear()
	w.evil_plan.merge(plan_was)
	w.dlog.entries.resize(log_size)
	w.dlog._seq = log_seq
	w.dlog.detailed = was_detailed
	w.dlog.live_feed = was_feed
	w.dlog.echo = was_echo
	if evil:
		return {"yes": cast, "margin": null, "parts": {}, "evil": true}
	if vp.is_empty():
		return {"yes": cast, "margin": null, "parts": {}, "evil": false, "early": true}
	return {"yes": bool(vp.get("yes", false)), "margin": float(vp.get("margin", 0.0)), "parts": vp.get("parts", {}), "evil": false}

# ---------------------------------------------------------------- raised hands (presentation)

## Who raises a hand before the count (Michael, Dec 23; docs/design/voting.md, step 1): ids in the
## order the hands go up, the nominator's first, then the surest. Someone well past their bar
## (Tuning.Meeting.EARLY_HAND_MARGIN) whether the Demonologist votes yes or no. The nominator's hand
## is up whatever their margin, unless they may vote no. Evil raises one only when its good self
## would and its real vote is a sure yes however the count goes.
##
## For the screen only, called once the vote is open. It decides nothing and leaves no trace: no
## draw, no log entry, no belief refresh and no field on the meeting (golden compares that record).
## It reads beliefs as they stand, and the vote refreshes them first, so now and then someone thinks
## again: the screen takes that hand down as the count reaches them.
static func early_hands(w) -> Array:
	var nm: Dictionary = w.meeting.get("pending", {})
	var nominee: String = str(nm.get("nominee", ""))
	if not w.by_id.has(nominee):
		return []
	var by: String = str(nm.get("by", ""))
	# A scripted vote (the tutorial): nobody up early who then votes no.
	var scripted = _scripted_case().scripted_yes(w, nominee, false)
	if scripted != null:
		var also: Array = _scripted_case().scripted_yes(w, nominee, true)
		scripted = scripted.filter(func(id): return id in also)
	var found: Array = []   # [[margin, place in the order, id]]
	_untraced(w, func():
		var order: Array = w.vote_order(nominee)
		for i in range(order.size()):
			var id: String = str(order[i])
			if id == nominee or not w.by_id.has(id) or (scripted != null and not (id in scripted)):
				continue
			var v = w.by_id[id]
			var m: float = _sure_margin(w, v, nominee, by, scripted != null)
			if id == by and (m >= 0.0 or scripted != null):
				found.append([INF, i, id])
			elif m >= Tuning.Meeting.EARLY_HAND_MARGIN:
				found.append([m, i, id]))
	found.sort_custom(func(a, b): return a[0] > b[0] if a[0] != b[0] else a[1] < b[1])
	# Nobody who may yet take it down for tactics: tactical voters count on a raised hand (docs/design/voting.md, section 6; Michael, Jan 1).
	var ids: Array = found.map(func(f): return f[2])
	return ids if scripted != null else ids.filter(func(id): return id == by or load("res://sim/tactical_vote.gd").rather(w, w.by_id[id], nominee, by).is_empty())


static func _scripted_case():
	return load("res://sim/scripted_case.gd")


## How far past their bar `v` is, on the worse for the nomination of the player's two votes; -INF when
## a yes isn't sure. An evil voter's is its good self's. `scripted`: the script casts the vote, so only
## how sure they look counts.
static func _sure_margin(w, v, nominee: String, by: String, scripted: bool) -> float:
	var mind = v
	if v.is_evil():
		if not scripted and not _evil_surely_yes(w, v, nominee, by):
			return -INF
		if v.id == by and not scripted:
			return 0.0   # it follows through on its own nomination, or its good self does
		mind = v.shadow
		if mind == null:
			return -INF
	# Someone who fears the Revenant's curse isn't sure. Their score would also need a Demon chance no
	# one has worked out since the last refresh, a second or so of waiting as the vote buttons appear.
	if w.living().size() > 4 and revenant_curse_feared(w, mind, nominee):
		return -INF
	var least: float = INF
	for player_yes in [false, true]:
		w.meeting["player_votes_no"] = not player_yes
		if not scripted and MartyrDeclare.holds_vote(w, mind, nominee, by) != "":
			return -INF
		var score: Dictionary = threshold_score(w, mind, nominee, by, player_yes)
		least = minf(least, float(score.total) - float(score.need))
	return least


## Whether evil `v`'s real vote (`_vote_impl`) is yes however the count goes and whatever it draws.
static func _evil_surely_yes(w, v, nominee: String, by: String) -> bool:
	# With every draw against it: whether a Martyr bluffer means to declare may not be drawn yet.
	var holds: bool = _with_draws(w, 0.0, func(): return MartyrDeclare.holds_vote(w, v, nominee, by) != "")
	if holds:
		return false
	var scion_safe: bool = Evil.scion_fallback_active(w)
	if C.is_demon(w.by_id[nominee].role) and not scion_safe:
		return false
	if Evil.said_side(w, v, nominee) == "for":
		return false
	if Evil.said_yes(w, v, nominee):
		return true
	var mate: bool = Evil.is_teammate(w, v, nominee)
	if v.id == by and not mate:
		return true
	if v.shadow == null:
		return false
	if w.living().size() > 4 and revenant_curse_feared(w, v.shadow, nominee):
		return false   # as in _sure_margin
	# Its good self has to vote yes too; then a yes is sure if evil's own choice is yes with no votes in
	# and every draw against it, or if it wouldn't break cover for a no even at the most it could gain.
	for player_yes in [false, true]:
		w.meeting["player_votes_no"] = not player_yes
		var score: Dictionary = threshold_score(w, v.shadow, nominee, by, player_yes)
		if float(score.total) < float(score.need):
			return false
	if _with_draws(w, 1.0, func(): return Evil.evil_vote(w, v, nominee, 0, false)):
		return true
	var stakes: float = 0.3
	if mate or C.is_demon(w.by_id[nominee].role):
		stakes = Evil.teammate_value(w, nominee)
	return not evil_override(w, v, "vote", stakes, 0.6, "whether its yes is sure")


## What evil `v` has at stake in voting its own way on `nominee`, where that differs from its good self's vote.
## `pivot` and `mate_pivot`: how likely its vote is to decide it, for a good nominee and for a teammate.
static func _evil_vote_stakes(w, v, nominee: String, evil_yes: bool, pivot: float, mate_pivot: float, rescue: float) -> float:
	if Evil.is_teammate(w, v, nominee) or C.is_demon(w.by_id[nominee].role):
		if evil_yes:
			return 0.75
		var stakes: float = Evil.teammate_value(w, nominee) * mate_pivot
		if Evil.scion_fallback_active(w) and C.is_demon(w.by_id[nominee].role) and v.role == "scion":
			stakes *= Tuning.Meeting.EVIL_VOTE_SCION_COVER_MULT
		return stakes
	if evil_yes:
		var omen_push: float = Tuning.Evil.OMEN_PUSH_STAKES if Burdens.omen_push(w, v, nominee) else 0.0  # a real Ill-Omened (Michael, Nov 21)
		return (0.55 + (0.30 if Evil.EvilFrames.is_frame(w, nominee) else 0.0) + omen_push) * pivot + rescue
	return 0.3


## How evil `v` means to vote on `nominee`, settled before it says anything about its vote (Michael, Dec 27; playtest
## 70821, case #91: "Not convinced. Voting to hang anyway" was its good self's vote, on a teammate). `good_yes`: its good
## self's vote. It weighs its vote as if it were the one that hangs them, since the count isn't known yet: so a yes it
## announces is one it can keep however the count goes. Leaves no trace.
static func evil_means_to_hang(w, v, nominee: String, good_yes: bool) -> bool:
	var box := {"yes": false}
	_untraced(w, func():
		w.meeting.get_or_add("block", "")
		w.meeting.get_or_add("block_count", 0)
		box.yes = _evil_means_to_hang(w, v, nominee, good_yes))
	return box.yes


static func _evil_means_to_hang(w, v, nominee: String, good_yes: bool) -> bool:
	if C.is_demon(w.by_id[nominee].role) and not Evil.scion_fallback_active(w):
		return false
	if _with_draws(w, 0.0, func(): return MartyrDeclare.holds_vote(w, v, nominee, "") != ""):
		return false
	var evil_yes: bool = _with_draws(w, 1.0, func(): return Evil.evil_vote(w, v, nominee, 0, false))
	if evil_yes == good_yes:
		return good_yes
	var stakes: float = _evil_vote_stakes(w, v, nominee, evil_yes, 1.0, 1.0, 0.0)
	if Evil.is_teammate(w, v, nominee) and not evil_yes:
		stakes = Evil.worth_saving(w, v, nominee, stakes)   # so that what it says fits how it will vote
	return evil_yes if evil_override(w, v, "vote", stakes, 0.6, "what it means to do") else good_yes


## How many votes are in when it comes to `v`: everyone counted before them, and the player's, which is declared first wherever their seat is (Codex on #1802).
static func _cast_before(w, v, nominee: String) -> int:
	var order: Array = w.vote_order(nominee)
	var at: int = order.find(v.id)
	return order.slice(0, at).filter(func(id): return id != "player").size() + 1 if at >= 0 else 0


## Whether `count` votes put a nominee on the block. Level with whoever is there, nobody hangs (World.vote_pending; Codex on #1802).
static func _would_block(w, count: int) -> bool:
	return count >= w.vote_threshold() and count > int(w.meeting.get("block_count", 0))


## `f` with every decision draw fixed at `draw`, and only for `f`: the next voter is looked at with the
## draws as they were (Codex on #1390).
static func _with_draws(w, draw: float, f: Callable) -> bool:
	var was: Callable = w.decision_draw_override
	w.decision_draw_override = func(_d, _p, _who, _topic, _target, _event, _draw, _n): return draw
	var out: bool = f.call()
	w.decision_draw_override = was
	return out


## Who wavers as the count reaches them (Michael, Dec 23; the same note): {id: 0 to 1, how plainly it
## shows, from low Composure}. Those nearest their bar on either side, within
## Tuning.Meeting.WAFFLE_MARGIN, at most WAFFLERS_MAX. Never the nominator, whom the game nudges just
## over their own bar. `res`: the finished vote (vote_pending); an evil voter's margin there is its
## good self's. A scripted vote keeps no margins, so nobody wavers.
static func wafflers(w, res: Dictionary) -> Dictionary:
	var near: Array = []
	var parts: Dictionary = res.get("voter_parts", {})
	var order: Array = res.get("order", [])
	for i in range(order.size()):
		var id: String = str(order[i])
		if id in [str(res.get("by", "")), str(res.get("nominee", ""))] or not parts.has(id) or not w.by_id.has(id):
			continue
		var m: float = absf(float(parts[id].get("margin", INF)))
		if m < Tuning.Meeting.WAFFLE_MARGIN:
			near.append([m, i, id])
	near.sort_custom(func(a, b): return a[0] < b[0] if a[0] != b[0] else a[1] < b[1])
	var out: Dictionary = {}
	for f in near.slice(0, Tuning.Meeting.WAFFLERS_MAX):
		out[f[2]] = clampf(1.0 - trait_of(w.by_id[f[2]], "composure"), 0.0, 1.0)
	return out


## Run `f` with the world put back exactly as it was: its random stream, meeting, evil's plan
## and log. The meeting and the plan are swapped for copies, so whoever holds the real ones
## (the pending nomination) still does.
static func _untraced(w, f: Callable) -> void:
	var rng_state = w.rng.state
	var meeting_was: Dictionary = w.meeting
	var plan_was: Dictionary = w.evil_plan
	var log_size: int = w.dlog.entries.size()
	var log_seq = w.dlog._seq
	var was_detailed: bool = w.dlog.detailed
	var was_feed = w.dlog.live_feed
	var was_echo: bool = w.dlog.echo
	w.meeting = meeting_was.duplicate(true)
	w.evil_plan = plan_was.duplicate(true)
	w.dlog.detailed = false
	w.dlog.live_feed = null
	w.dlog.echo = false
	f.call()
	w.rng.state = rng_state
	w.meeting = meeting_was
	w.evil_plan = plan_was
	w.dlog.entries.resize(log_size)
	w.dlog._seq = log_seq
	w.dlog.detailed = was_detailed
	w.dlog.live_feed = was_feed
	w.dlog.echo = was_echo

## Whether a case catches `target` in a home lie: among `ids`, their own "I was home"
## for a night and something that puts them out that night (a sighting, a Night Watch
## report, their own walking gift's reading). The judge's own dispute rule
## (`CaseGraph.valid_dispute`). Lie severity (BACKLOG, Michael Nov 17): since #210 the
## judge reads that as evidence, not proof, so a listener can accept it and still not hang.
static func catches_home_lie(view: Dictionary, ids: Array, target: String) -> bool:
	if target == "":
		return false
	for aid in ids:
		var alibi: Dictionary = CaseGraph.find_card(view, aid)
		if alibi.is_empty() or str(alibi.get("kind", "")) != "alibi" or str(alibi.get("subject", "")) != target:
			continue
		for oid in ids:
			if oid == aid:
				continue
			if CaseGraph.valid_dispute(view, {"reports": [aid, oid], "challenged": aid, "preferred": oid}):
				return true
	return false

## Vote explanations at a meeting (Michael, Dec 20; playtest 58715: two speakers gave the same
## reason word for word, back to back). No one repeats a wording already heard at the meeting (the
## voting sequence). The hyper-specific explanations below are said once a sequence, by their first
## speaker, and a later voter with the same reason keeps quiet. The general ones have a second
## wording (VOTE_LINE_ALTS; Michael, Dec 20 evening: approved as templates), so a second voter
## with that reason gives it in the other words; a third keeps quiet.
const VOTE_LINES_ONCE = ["vote_no_revenant_curse", "vote_no_prefers_block", "vote_no_lie_not_rope",
	"vote_resist_readings_agree", "vote_no_distrust_nominator", "vote_yes_doubtful_friend"]
## The general explanations' second wordings: {nominee}, {nominator} and {reason} are filled in.
## Voices may give their own under "<key>_alt"; until then every voice says these.
const VOTE_LINE_ALTS = {
	"vote_no_reluctant": "I've heard it all, and still my hand won't rise against {nominee}. Not tonight.",
	"vote_no_short_of_rope": "You've given me reason to wonder about {nominee}, Demonologist, but wondering isn't hanging.",
	"vote_no_short_of_rope_town": "{nominator} may be onto something with {nominee}, but I need more before a rope.",
	"vote_yes_swing": "My hand went up against {nominee}, and here's why: {reason}.",
	"vote_yes_swing_close": "It was a near thing, but I voted to hang {nominee}: {reason}.",
	"vote_yes_close": "Aye, though I wavered.",
}


## Which wording `v` may give the explanation `base` in at this meeting, marking it said: 0 the
## first, 1 the second (VOTE_LINE_ALTS), or -1 when it's spent. `said_key` names the explanation
## in the meeting's record ("vote:" + said_key); it defaults to `base`.
static func _vote_line_use(w, v, base: String, said_key: String = "") -> int:
	var k: String = "vote:" + (said_key if said_key != "" else base)
	var said: Dictionary = w.meeting.get("said", {})
	if not said.has(k):
		_meeting()._note_said(w, v, k)
		return 0
	if base in VOTE_LINES_ONCE or not VOTE_LINE_ALTS.has(base) or said.has(k + "#2"):
		return -1
	_meeting()._note_said(w, v, k + "#2")
	return 1


## Whether `v` may give the explanation `key` at this meeting in its first wording (the
## hyper-specific ones, which have only the one).
static func _vote_line_fresh(w, v, key: String) -> bool:
	return _vote_line_use(w, v, key) == 0


## A general explanation in its second wording, in `v`'s own voice where it has one.
static func _alt_line(v, key: String, slots: Dictionary) -> Dictionary:
	var text: String = str(VOTE_LINE_ALTS.get(key, ""))
	for s in slots:
		text = text.replace("{%s}" % s, str(slots[s]))
	return say_voiced(v, key + "_alt", text, slots)


## Step 6 (meeting plan M2d): after the tally, at most MAX_VOTE_RESISTANCE_SPEAKERS voters
## say why they voted as they did. First, anyone who accepted the Demonologist's public case
## against the nominee today (or granted that it caught them in a home lie) and still voted
## no, voicing the vote part that held them back;
## failing that, on a count within one of what was needed, the voter who swung it. An evil
## voter speaks from its good self's parts (the shadow's), never from the override.
static func vote_resistance_lines(w, res: Dictionary) -> Array:
	var out: Array = []
	var nominee: String = str(res.get("nominee", ""))
	if not w.by_id.has(nominee):
		return out
	var t = w.by_id[nominee]
	var parts_map: Dictionary = res.get("voter_parts", {})
	var picked: Array = []
	# Someone who dropped out says why before anyone else speaks, so the others have what room is left (docs/design/voting.md, sections 10 and 11).
	if not res.get("dropped", {}).is_empty() or not res.get("filled", {}).is_empty():
		out.append_array(load("res://sim/tactical_vote.gd").lines(w, res, Tuning.Meeting.TACTICAL_VOTE_SPEAKERS))
		if out.size() >= Tuning.Meeting.MAX_VOTE_RESISTANCE_SPEAKERS:
			return out
		picked.append_array(res.get("dropped", {}).keys())
	for vid in res.get("no", []):
		if picked.size() >= Tuning.Meeting.MAX_VOTE_RESISTANCE_SPEAKERS:
			break
		# Nor whoever is on the block (playtest 51795: the Demon on the block spoke up for the
		# counter-nominee): its "no" speaks for itself.
		# Nor whoever dropped out, who has said why, or had no room to (Codex on #1810).
		if vid == nominee or vid == str(res.get("prev_block", "")) or not w.by_id.has(vid) or res.get("dropped", {}).has(vid):
			continue
		var v = w.by_id[vid]
		if v.silenced or not v.alive:
			continue
		var acc: Dictionary = v.dialogue_memory.get("accepted_cases", {}).get(nominee, {})
		var accepted: bool = not acc.is_empty() and int(acc.get("day", -1)) == w.day
		var mind = v.shadow if v.is_evil() and v.shadow != null else v
		if accepted and mind.workshop_state.get("withdrawn", {}).has(str(acc.get("key", ""))):
			accepted = false
		# Granted today that the nominee lied about being home (lie severity, the vote side).
		var grant: Dictionary = v.dialogue_memory.get("granted_lies", {}).get(nominee, {})
		var lie: bool = int(grant.get("day", -1)) == w.day and not mind.workshop_state.get("withdrawn", {}).has(str(grant.get("key", "")))
		var agree: Dictionary = load("res://sim/social.gd").readings_agree_record(v, nominee)
		# The curse is its reason only when it turned a yes into this no: lifting the cost would
		# have carried the vote (Codex on #1052). A voter short of the line anyway says its own reason.
		var vp: Dictionary = parts_map.get(vid, {})
		var curse_cost: float = -float(vp.get("parts", {}).get("revenant_curse", 0.0))
		var curse: bool = curse_cost > 0.0 and float(vp.get("margin", -INF)) + curse_cost >= 0.0
		if curse:
			if not _vote_line_fresh(w, v, "vote_no_revenant_curse"):
				continue   # once a sequence (Michael, Dec 20)
			out.append(_resistance_line(w, v, t, "vote_no_revenant_curse", res))
			picked.append(vid)
			continue
		if not accepted and not lie and agree.is_empty():
			continue
		var key: String = _resistance_key(w, v, parts_map.get(vid, {}), res, lie) if (accepted or lie) else ""
		# Their readings confirm what I know (Michael, Nov 19): the reason, ahead of the
		# generic ones; a card for the player (res.resistance_facts).
		if not agree.is_empty() and key in ["", "vote_no_reluctant", "vote_no_short_of_rope"]:
			key = "vote_resist_readings_agree"
		var use: int = _vote_line_use(w, v, key) if key != "" else -1
		if use < 0:
			continue
		# The card only for a voter who says it: a silent one discloses nothing (Codex on #1164).
		if key == "vote_resist_readings_agree":
			var rf: Array = res.get("resistance_facts", [])
			rf.append(load("res://sim/social.gd").readings_agree_fact(v, t, agree))
			res["resistance_facts"] = rf
		out.append(_resistance_line(w, v, t, key, res, use == 1))
		picked.append(vid)
	# A friend who voted to hang them, only just (Michael, Nov 22): at most one, said to them.
	var reluctant = _reluctant_friend_yes(w, res, parts_map)
	if reluctant != null and not _vote_line_fresh(w, reluctant, "vote_yes_doubtful_friend"):
		reluctant = null
	if reluctant != null:
		out.append(say_voiced(reluctant, "vote_yes_doubtful_friend", "Forgive me, %s. I've known you a long time... but I can't look away from this." % t.name, {"nominee": t.name}))
	# An uncertain yes is voiced at most once a ballot (Michael, Dec 18): the friend's reluctant
	# yes counts as one.
	var hedged: bool = reluctant != null
	var yes_swing_spoke: bool = false
	if picked.is_empty():
		var needed: int = maxi(int(res.get("threshold", 0)), int(res.get("prev_block_count", 0)) + 1)
		if absi(int(res.get("count", 0)) - needed) <= 1:
			var swing = _swing_voter(w, res, parts_map, picked)
			if swing != null and swing[0] == reluctant:
				swing = null  # already spoke, as the friend
			if swing != null:
				var sv = swing[0]
				var skey: String = swing[1]
				if skey == "yes":
					var why: String = _meeting().citable_reason(w, sv, nominee)
					var swing_key: String = "vote_yes_swing_close" if not hedged and _close_yes(parts_map.get(sv.id, {})) else "vote_yes_swing"
					var swing_use: int = _vote_line_use(w, sv, swing_key, swing_key + ":" + why) if why != "" else -1
					if swing_use >= 0:
						yes_swing_spoke = true
						why = _meeting()._spoken(w, sv, t, why, "town", why)
						var slots: Dictionary = {"nominee": t.name, "reason": why}
						# Only just over the line: the reason, and that it was close (Michael, Dec 18).
						if swing_key == "vote_yes_swing_close":
							hedged = true
						if swing_use == 1:
							out.append(_alt_line(sv, swing_key, slots))
						elif swing_key == "vote_yes_swing_close":
							out.append(say_voiced(sv, "vote_yes_swing_close", "I voted to hang %s, though only just: %s." % [t.name, why], slots))
						else:
							out.append(say_voiced(sv, "vote_yes_swing", "I voted to hang %s: %s." % [t.name, why], slots))
				else:
					var no_use: int = _vote_line_use(w, sv, skey)
					if no_use >= 0:
						out.append(_resistance_line(w, sv, t, skey, res, no_use == 1))
	# No yes was explained: the closest yes only just over the line says so (Michael, Dec 18).
	# Only when the vote carried: "Aye! Just about." after a failed vote reads as the count, not
	# the voter (playtest 58715; Michael, Dec 20).
	if not hedged and not yes_swing_spoke and str(res.get("outcome", "")) == "on_block":
		var close = _closest_close_yes(w, res, parts_map)
		var close_use: int = _vote_line_use(w, close, "vote_yes_close") if close != null else -1
		if close_use == 1:
			out.append(_alt_line(close, "vote_yes_close", {"nominee": t.name}))
		elif close_use == 0:
			out.append(say_voiced(close, "vote_yes_close", "Aye, though it was a close thing for me.", {"nominee": t.name}))
	return out


## Whether a voter's yes was only just over the line: within the closeness the reluctant friend's
## yes uses (Tuning.Meeting.VOTE_RESISTANCE_CLOSE_MARGIN). An evil voter's parts are its good
## self's, so it hedges as its cover would (Michael, Dec 18).
static func _close_yes(vp: Dictionary) -> bool:
	if vp.is_empty() or not vp.has("margin") or vp.get("margin") == null:
		return false
	var m: float = float(vp.margin)
	return m >= 0.0 and m < Tuning.Meeting.VOTE_RESISTANCE_CLOSE_MARGIN


## The yes-voter nearest the line among those only just over it, or null. Never the nominee, the
## nominator, the one on the block, the silenced or the dead.
static func _closest_close_yes(w, res: Dictionary, parts_map: Dictionary):
	var best = null
	var best_m: float = 1e9
	for vid in res.get("yes", []):
		if vid in [str(res.get("nominee", "")), str(res.get("by", "")), str(res.get("prev_block", ""))] or not w.by_id.has(vid):
			continue
		var v = w.by_id[vid]
		if v.silenced or not v.alive or not _close_yes(parts_map.get(vid, {})):
			continue
		var m: float = float(parts_map[vid].margin)
		if m < best_m:
			best_m = m
			best = v
	return best


## The good friend of the nominee whose yes was closest to the line, within the close margin, or
## null: the reluctant yes (vote_yes_doubtful_friend). Never evil's cover vote, never the one
## on the block, never the nominee.
static func _reluctant_friend_yes(w, res: Dictionary, parts_map: Dictionary):
	var nominee: String = str(res.get("nominee", ""))
	var best = null
	var best_m: float = 1e9
	for vid in res.get("yes", []):
		if vid == nominee or vid == str(res.get("prev_block", "")) or not w.by_id.has(vid) or not parts_map.has(vid):
			continue
		var v = w.by_id[vid]
		if v.is_evil() or v.silenced or not v.alive or not (nominee in v.friends):
			continue
		var m: float = float(parts_map[vid].get("margin", -1.0))
		if m >= 0.0 and m < Tuning.Meeting.VOTE_RESISTANCE_CLOSE_MARGIN and m < best_m:
			best_m = m
			best = v
	return best

## Which reason a no-voter gives, from the parts their vote actually had.
static func _resistance_key(w, v, vp: Dictionary, res: Dictionary, granted_lie: bool = false) -> String:
	var parts: Dictionary = vp.get("parts", {})
	if v.is_evil() and bool(vp.get("yes", false)):
		# Their good self would have voted yes: the no came from cover-breaking, which is
		# never voiced. Say what any reluctant townsperson would.
		return "vote_no_prefers_block" if str(res.get("prev_block", "")) not in ["", res.get("nominee", "")] else "vote_no_short_of_rope"
	if vp.is_empty():
		return "" # no record of how they weighed it (an evil voter's team rule, say)
	if float(parts.get("prefers_block", 0.0)) < 0.0 and str(res.get("prev_block", "")) not in ["", res.get("nominee", "")]:
		return "vote_no_prefers_block"
	# They granted a case that caught the nominee in a home lie, and still voted no: they
	# believe the lie and say it isn't enough to hang (lie severity, the vote side).
	if granted_lie:
		return "vote_no_lie_not_rope"
	var known: Array = ["suspicion", "town_pressure", "shared_execution_priority", "resentment", "player_votes_yes",
		"player_votes_no", "distrusts_nominator", "prefers_block", "self_nomination"]
	if parts.keys().any(func(k): return k not in known and float(parts[k]) < 0.0):
		return "vote_no_reluctant"
	if float(parts.get("distrusts_nominator", 0.0)) < 0.0 and str(res.get("by", "")) != "player":
		return "vote_no_distrust_nominator"
	if float(vp.get("margin", -99.0)) > -Tuning.Meeting.VOTE_RESISTANCE_CLOSE_MARGIN:
		return "vote_no_short_of_rope"
	return ""


static func _resistance_line(w, v, t, key: String, res: Dictionary, alt: bool = false) -> Dictionary:
	var block_id: String = str(res.get("prev_block", ""))
	var block_name: String = w.by_id[block_id].name if w.by_id.has(block_id) else ""
	var nom_id: String = str(res.get("by", ""))
	var nom_name: String = "the Demonologist" if nom_id == "player" else (w.by_id[nom_id].name if w.by_id.has(nom_id) else "")
	match key:
		"vote_no_revenant_curse":
			# Approved by Michael (Dec 7).
			return say_voiced(v, key, "I'd hang %s if I could, but if they're the Revenant the rope curses one of us. Not while their totem may still be out there." % t.name, {"nominee": t.name})
		"vote_resist_readings_agree":
			return say_voiced(v, key, "I won't hang %s: their readings agree with what I know." % t.name, {"nominee": t.name})
		"vote_no_prefers_block":
			return say_voiced(v, key, "I take your point about %s, truly, but %s is already on the block and I'd sooner hang %s tonight." % [t.name, block_name, block_name],
				{"nominee": t.name, "block": block_name})
		"vote_no_reluctant":
			if alt:
				return _alt_line(v, key, {"nominee": t.name})
			return say_voiced(v, key, "Even with what you laid out, I'm not ready to put a rope on %s tonight." % t.name, {"nominee": t.name})
		"vote_no_lie_not_rope":
			return say_voiced(v, key, "I'll grant %s wasn't home that night, whatever they've told us. But there's many a reason to be abroad at night that isn't the Demon's work, and I won't hang them for it." % t.name,
				{"nominee": t.name})
		"vote_no_distrust_nominator":
			return say_voiced(v, key, "The case against %s troubles me, yes, though I don't trust %s's hand in pushing it." % [t.name, nom_name],
				{"nominee": t.name, "nominator": nom_name})
	if nom_id != "player":
		# Not the Demonologist's nomination: don't hand them a case they never made.
		if alt:
			return _alt_line(v, "vote_no_short_of_rope_town", {"nominee": t.name, "nominator": nom_name if nom_name != "" else "the accuser"})
		return say_voiced(v, "vote_no_short_of_rope_town", "There's something in what %s says about %s, but not enough to hang them today." % [nom_name if nom_name != "" else "the accuser", t.name],
			{"nominee": t.name, "nominator": nom_name})
	if alt:
		return _alt_line(v, "vote_no_short_of_rope", {"nominee": t.name})
	return say_voiced(v, "vote_no_short_of_rope", "Your case against %s has merit, Demonologist, just not enough to hang them today." % t.name, {"nominee": t.name})


## The voter who swung a close count: on a narrow block or tie, the yes-voter nearest the
## line; on a one-vote miss, the no-voter the Demonologist has the most rapport with.
## Returns [voter, key] (key "yes", or a resistance key), or null.
static func _swing_voter(w, res: Dictionary, parts_map: Dictionary, skip: Array):
	var outcome: String = str(res.get("outcome", ""))
	var best = null
	var best_score: float = 1e9
	if outcome in ["on_block", "tie"]:
		for vid in res.get("yes", []):
			if vid in skip or vid == res.get("by", "") or not w.by_id.has(vid) or not parts_map.has(vid):
				continue
			var v = w.by_id[vid]
			if v.silenced:
				continue
			var m: float = absf(float(parts_map[vid].get("margin", 0.0)))
			if m < best_score:
				best_score = m
				best = [v, "yes"]
		return best
	for vid in res.get("no", []):
		if vid in skip or vid == res.get("nominee", "") or not w.by_id.has(vid) or not parts_map.has(vid):
			continue
		var v = w.by_id[vid]
		if v.silenced:
			continue
		var key: String = _resistance_key(w, v, parts_map[vid], res)
		if key == "":
			continue
		var score: float = -float(v.trust)
		if score < best_score:
			best_score = score
			best = [v, key]
	return best
