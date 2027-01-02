## Scoring single cards: one report or movement sighting against a suspect, and a disclosed
## fact or reading scored in a live world for evil planning (split from
## `workshop/reason_attribution.gd`; part of its inheritance chain).
extends "res://workshop/reason_attribution_loo.gd"

## Public-only view built directly from `w` (`w.npcs` public identity/home/alive + `w.public_log`)
## so podium helpers (`_disclosed_items_against`, `_go_public`) can score newly spoken cards
## through the shared model without `Game` or legacy `reading_strength` / `night_sighting_scale`.
##
## `supposed_victim`: the view as it would stand if the Demon killed this person tonight (what a
## Demon weighs before it strikes, Evil._weigh_kill_proof). The world itself isn't touched.
static func public_view_from_world(w, supposed_victim: String = "") -> Dictionary:
	var people: Array = []
	for p in w.npcs:
		people.append({"id": p.id, "name": p.name, "home": p.home_block, "alive": p.alive and p.id != supposed_victim, "haunt_count": p.haunts.size()})
	var pub_events: Array = []
	var public_log: Array = w.public_log
	if supposed_victim != "":
		public_log = w.public_log + [{"day": w.day, "kind": "demon_death", "subjects": [supposed_victim], "by": "town"}]
	for ev in public_log:
		var item: Dictionary = {
			"kind": ev.kind,
			"subjects": ev.get("subjects", []).duplicate(),
			"by": ev.get("by", ""),
			"at": {"day": ev.day, "phase": "night" if ev.kind == "demon_death" else ("evening" if ev.kind in ["silenced", "vote"] else "unknown")},
		}
		if ev.kind in ["curse", "curse_lifted"] and ev.has("phase"):
			item["at"] = Evidence.stamp({"day": ev.day, "phase": ev.phase})
		if ev.kind == "ward_announced":
			item["data"] = {"night": int(ev.get("data", {}).get("night", -1))}
		if ev.kind == "vote":
			item["data"] = preload("res://workshop/public_evidence.gd").vote_record(ev.get("data", {}))
		pub_events.append(item)
	# The town's hangings are public, but the world never publishes them as events: it keeps
	# them in `w.executions` (playtest 94541, Coroner, Nov 29). Without them no hanging was
	# known here, so a Gravedigger reading couldn't be honest and a curse had no execution.
	# Same shape as the player's board gives the bridge (game/workshop_bridge.gd). A Martyr's
	# death is its own public "martyr" event and isn't an execution: its `w.executions` entry
	# is marked "martyr" (sim/roles/martyr.gd) and skipped (Codex on #630).
	for ex in w.executions:
		if ex.get("martyr", false):
			continue
		pub_events.append({"kind": "execution", "subjects": [str(ex.id)], "by": "town",
			"at": Evidence.stamp({"day": int(ex.day), "phase": "evening"})})
	var now: Dictionary = {"day": w.day, "phase": "evening"}
	var hist: Dictionary = History.chronology(pub_events, people, now)
	# A warded soul's "the Demon came for me" places the Demon at its home that night, as in
	# the Workshop's view (Codex on #636).
	pub_events.append_array(preload("res://workshop/public_evidence.gd").ward_attacks(pub_events))
	var sc = w.case_script
	var view: Dictionary = {
		"people": people,
		"cards": [],
		"evil_count": 1 + int(C.SETUPS.get(w.n_npcs, {"minions": 1}).minions),
		"alignment_epoch": "Current alignment" if hist.value.has("curse") else "Original alignment",
		"live_activity": true,
		"script_town": (sc.town if sc != null and not sc.town.is_empty() else ScriptDef.DEFAULT_TOWN).duplicate(),
		"script_minions": (sc.minions if sc != null else ScriptDef.default_minions()).duplicate(),
		"script_demons": (sc.demons if sc != null and not sc.demons.is_empty() else ["demon"]).duplicate(),
		"timeline": History.from_events(pub_events),
		"chronology": hist.value,
		"world_options": {
			# The secrets this game's script can deal, as the town's own view reads them
			# (WorkshopBridge), not every secret on the roster (Lantern's bug, Nov 20).
			"modifiers": w.case_script.secrets.duplicate() if w.case_script != null else C.SECRET_MOD_LIST.duplicate(),
			"roles": true,
			"identities": true,
			"demon_lives": not (w.game_over and w.winner == "good"),
		},
	}
	return view


static func score_disclosed_fact_in_world(w, defender_mind, fact: Dictionary, target_id: String) -> Dictionary:
	if not SolverBackend.profiling_enabled:
		return _score_disclosed_fact_in_world_impl(w, defender_mind, fact, target_id)
	var _st: int = SolverBackend.begin_stage("reason_attribution")
	var _res: Dictionary = _score_disclosed_fact_in_world_impl(w, defender_mind, fact, target_id)
	SolverBackend.end_stage(_st)
	return _res

static func _score_disclosed_fact_in_world_impl(w, defender_mind, fact: Dictionary, target_id: String) -> Dictionary:
	var view: Dictionary = public_view_from_world(w)
	var t_idx: int = Solver.person_index(view, target_id)
	if t_idx < 0:
		return {"contrib": 0.25, "strength": 0.30}
	var fkind: String = str(fact.get("kind", ""))
	if fkind == "sighting":
		var nd: int = int(fact.get("day", -1))
		var blk: String = str(fact.get("block", ""))
		if nd < 0 or blk == "":
			return {"contrib": 0.0, "strength": 0.0}
		var scard: Dictionary = {
			"id": "disclosed:sighting:%s:%d:%s" % [str(fact.get("source", "")), nd, blk],
			"kind": "sighting",
			"source": str(fact.get("source", "")),
			"subject": target_id,
			"subjects": [target_id],
			"night": nd,
			"block": blk,
			"observed_at": {"day": nd, "phase": "night"},
			"data": {},
		}
		var context_cards: Array = [scard]
		if defender_mind != null and defender_mind.claim_public and C.ROLES.get(defender_mind.claimed_role, {}).get("night_walk", false):
			context_cards.append({
				"id": "claim:%s:%s" % [target_id, defender_mind.claimed_role],
				"kind": "claim",
				"source": target_id,
				"role": defender_mind.claimed_role,
				"hearing_weight": 0.5,
				"observed_at": {"day": w.day, "phase": "evening"},
				"data": {},
			})
		var t_person: Dictionary = view.people[t_idx]
		var l_good: float = LiveActivity._likelihood(view, context_cards, t_person, "good")
		var l_minion: float = LiveActivity._likelihood(view, context_cards, t_person, "minion")
		var l_demon: float = LiveActivity._likelihood(view, context_cards, t_person, "demon")
		var d_share: float = 1.0 / float(maxi(1, view.evil_count))
		var l_evil: float = d_share * l_demon + (1.0 - d_share) * l_minion
		if l_evil <= l_good * 1.05:
			return {"contrib": 0.04, "strength": 0.15}
		var p0: float = float(view.evil_count) / float(maxi(1, view.people.size() - 1))
		var lr: float = l_evil / maxf(l_good, 1e-12)
		var p1: float = (p0 * lr) / ((1.0 - p0) + p0 * lr)
		var s_mov: float = CaseEval.shift(p0, p1)
		var d_ratio: float = l_demon / maxf(l_good, 1e-12)
		return {
			"contrib": clampf(0.45 * s_mov * Tuning.Workshop.JURY_BELIEF_SCALE, 0.05, 0.40),
			"strength": _strength_from_shift(s_mov, d_ratio, false),
		}
	elif fkind == "info":
		return score_reading_entry_in_world(w, str(fact.get("source", "")), {"role": fact.get("role", ""), "day": int(fact.get("day", 0)), "phase": fact.get("phase", C.NIGHT), "data": fact.get("data", {})}, target_id)
	return {"contrib": 0.20, "strength": 0.30}


static func score_reading_entry_in_world(w, src_id: String, entry: Dictionary, target_id: String) -> Dictionary:
	if not SolverBackend.profiling_enabled:
		return _score_reading_entry_in_world_impl(w, src_id, entry, target_id)
	var _st: int = SolverBackend.begin_stage("reason_attribution")
	var _res: Dictionary = _score_reading_entry_in_world_impl(w, src_id, entry, target_id)
	SolverBackend.end_stage(_st)
	return _res

static func _score_reading_entry_in_world_impl(w, src_id: String, entry: Dictionary, target_id: String) -> Dictionary:
	var role: String = str(entry.get("role", ""))
	var data: Dictionary = entry.get("data", {})
	var nd: int = int(entry.get("day", 0))
	var view: Dictionary = public_view_from_world(w)
	var t_idx: int = Solver.person_index(view, target_id)
	if t_idx < 0:
		return {"contrib": 0.15, "strength": 0.30}
	if role in WatchReports.ROLES:
		if target_id in WatchReports.seen_in(role, data):
			return score_disclosed_fact_in_world(w, w.by_id.get(target_id), {"kind": "sighting", "source": src_id, "day": nd, "block": str(data.get("block", ""))}, target_id)
		return {"contrib": 0.0, "strength": 0.0}
	if role == "medium":
		var item: Dictionary = data.get("item", {})
		if str(item.get("type", "")) == "sighting" and str(item.get("who", "")) == target_id:
			return score_disclosed_fact_in_world(w, w.by_id.get(target_id), {"kind": "sighting", "source": src_id, "day": int(item.get("night", nd)), "block": str(item.get("block", ""))}, target_id)
		if str(item.get("type", "")) == "reading" and item.get("entry") is Dictionary:
			return score_reading_entry_in_world(w, str(data.get("dead", src_id)), item.entry, target_id)
		return {"contrib": 0.20, "strength": 0.45}
	var phase_name: String = "night"
	if entry.has("phase") and int(entry.get("phase", C.NIGHT)) != C.NIGHT:
		phase_name = str(C.PHASES[int(entry.phase)]).to_lower()
	var rcard: Dictionary = {
		"id": "probe:%s:%d:%s" % [src_id, nd, role],
		"kind": "report",
		"source": src_id,
		"role": role,
		"night": nd if phase_name == "night" or C.gift_has(role, "evening_or_night") else -1,
		"observed_at": {"day": nd, "phase": phase_name},
		"data": data.duplicate(true),
		"subject": "",
		"subjects": [],
	}
	view.cards = [rcard]
	var empty_case: Dictionary = Solver.empty_case()
	empty_case.cards = [rcard.id]
	empty_case.conclusion = {"type": "evil", "target": target_id, "at": view.alignment_epoch}
	var neutral: Dictionary = CaseEval.neutral_listener(view)
	var cc: Dictionary = CaseEval.compile(view, [rcard], empty_case, [])
	var universe: Array = Solver.universe(view)
	var nc: int = cc.team.size()
	if nc == 0 or universe.is_empty():
		return {"contrib": 0.20, "strength": 0.35}
	var reps: Array = []
	for c_idx in range(nc):
		reps.append(universe[cc.rep[c_idx]])
	var team_prior: PackedFloat64Array = CaseEval._team_prior(view, neutral)
	var base_w: PackedFloat64Array = PackedFloat64Array()
	base_w.resize(nc)
	for c_idx in range(nc):
		base_w[c_idx] = cc.count[c_idx] * team_prior[cc.team[c_idx]]
	var pr0: Dictionary = _person_probs(view, reps, base_w, t_idx)
	var scored: Dictionary = _score_single_report(view, cc, reps, team_prior, rcard, target_id, t_idx, pr0, neutral, neutral, [], {}, "", Tuning.Workshop.JURY_BELIEF_SCALE)
	if scored.is_empty():
		return {"contrib": 0.10, "strength": 0.25}
	return {"contrib": float(scored.contrib), "strength": float(scored.strength)}


static func _score_single_report(
	view: Dictionary,
	cc: Dictionary,
	reps: Array,
	team_prior: PackedFloat64Array,
	card: Dictionary,
	pid: String,
	p_idx: int,
	pr0: Dictionary,
	listener: Dictionary,
	eval_listener: Dictionary,
	own_ids: Array,
	knowledge: Dictionary,
	self_id: String,
	belief_scale: float,
	precomputed: Dictionary = {}
) -> Dictionary:
	var err: float
	var w_one: PackedFloat64Array
	if precomputed.has("w_one"):
		w_one = precomputed["w_one"]
		err = float(precomputed["err"])
	else:
		var nc: int = reps.size()
		var r_tab: PackedByteArray = Solver.report_table(view, card)
		var v_tab: PackedByteArray = CaseEval._valid_table(view, card)
		err = CaseEval.reading_error(view, card, eval_listener, own_ids)
		var q: float = CaseEval.chance_content(view, card)
		var f_one: PackedFloat64Array = _subset_fits(view, cc, [card], knowledge)
		w_one = PackedFloat64Array()
		w_one.resize(nc)
		for c_idx in range(nc):
			var u_idx: int = cc.rep[c_idx]
			var st: int = 0 if r_tab[u_idx] == 1 else (1 if v_tab[u_idx] == 1 else 2)
			w_one[c_idx] = cc.count[c_idx] * team_prior[cc.team[c_idx]] * f_one[c_idx] * CaseEval._factor(st, err, q)
	var pr1: Dictionary = _person_probs(view, reps, w_one, p_idx)
	if pr1.total <= 1e-18:
		return {}
	var s_evil: float = CaseEval.shift(pr0.evil, pr1.evil)
	var csrc: String = str(card.get("source", ""))
	var crole: String = str(card.get("role", ""))
	var align_c: float = 0.45 * s_evil
	# How strongly the reading names this person on its face (a Seer's "yes" names each of two
	# by half): it makes the reason feel stronger when cited, for every listener. It no longer
	# moves anyone's suspicion (purge 6a removed the headline nudge that did).
	var face_p: float = 0.0
	if csrc != pid and not (crole == "archivist" and C.ROLES.get(str(card.get("data", {}).get("role", "")), {}).get("align", "good") != "evil"):
		face_p = _face_value(card, pid)
	var contrib: float = align_c * belief_scale
	if contrib < MIN_ITEM_CONTRIB:
		return {}
	var d_ratio: float = (pr1.demon / maxf(1.0 - pr1.demon, 1e-6)) / maxf(pr0.demon / maxf(1.0 - pr0.demon, 1e-6), 1e-6)
	var strength: float = _strength_from_shift(s_evil, d_ratio, csrc == pid and str(knowledge.get("own_role", "")) == crole, face_p)
	var cid: String = str(card.get("id", ""))
	var rsrc_rep: String = str(card.get("relay_source", ""))
	var eff_src: String = rsrc_rep if rsrc_rep != "" else csrc
	var eff_role: String = "medium" if rsrc_rep != "" else crole
	var eff_night: int = int(card.get("relay_observed_at", {}).get("day", card.get("night", -1))) if rsrc_rep != "" else int(card.get("night", card.get("observed_at", {}).get("day", -1)))
	var channel: String = "role_clash" if eff_src == pid else "report"
	var why_pair: Array = _report_why_pair(view, card, pid, self_id)
	return {
		"card_id": cid,
		"card_kind": "report",
		"channel": channel,
		"source": eff_src,
		"relay_source": rsrc_rep,
		"role": eff_role,
		"night": eff_night,
		"block": str(card.get("block", "")),
		"contrib": contrib,
		"strength": strength,
		"why_own": str(why_pair[0]),
		"why_public": str(why_pair[1]),
		"joint": false,
		"root_ids": [cid],
	}


static func _score_movement_sighting(
	view: Dictionary,
	attended: Array,
	card: Dictionary,
	pid: String,
	p_idx: int,
	pr0: Dictionary,
	listener: Dictionary,
	self_id: String,
	belief_scale: float
) -> Dictionary:
	if not LiveActivity.available(view):
		return {}
	var t_person: Dictionary = view.people[p_idx]
	var nd: int = int(card.get("night", card.get("observed_at", {}).get("day", -1)))
	var context_cards: Array = [card]
	var has_alibi: bool = false
	for ac in attended:
		if ac.get("quoted", false) and str(ac.get("kind", "")) != "alibi":
			continue
		var akind: String = str(ac.get("kind", ""))
		if akind in ["claim", "report"] and str(ac.get("source", "")) == pid and str(ac.get("id", "")) != str(card.get("id", "")):
			context_cards.append(ac)
		elif akind == "secret_claim" and str(ac.get("subject", "")) == pid:
			context_cards.append(ac)
		elif akind == "alibi" and str(ac.get("subject", "")) == pid and int(ac.get("night", -1)) == nd:
			context_cards.append(ac)
			has_alibi = true
		elif LiveActivity.is_night_refusal(ac) and str(ac.get("subject", "")) == pid and int(ac.get("night", -1)) == nd:
			context_cards.append(ac)  # a refusal that night is an answer about it (REFUSAL_ANSWER_WEIGHT)

	var l_good: float = LiveActivity._likelihood(view, context_cards, t_person, "good")
	var l_minion: float = LiveActivity._likelihood(view, context_cards, t_person, "minion")
	var l_demon: float = LiveActivity._likelihood(view, context_cards, t_person, "demon")
	var d_share: float = clampf(pr0.demon / maxf(pr0.evil, 1e-6), 0.25, 0.60)
	var l_evil: float = d_share * l_demon + (1.0 - d_share) * l_minion
	var ct: float = _card_trust(card, listener, bool(card.get("via_player_only", false)))

	var s_mov: float = 0.0
	if l_good <= 1e-12 and l_evil > 1e-12:
		s_mov = 0.85 * ct
	elif l_evil > l_good * 1.08:
		var lr_mov: float = 1.0 + ct * ((l_evil / maxf(l_good, 1e-12)) - 1.0)
		var p_post: float = (pr0.evil * lr_mov) / ((1.0 - pr0.evil) + pr0.evil * lr_mov)
		s_mov = CaseEval.shift(pr0.evil, p_post)
	else:
		return {}

	var contrib: float = 0.45 * s_mov * belief_scale
	if contrib < MIN_ITEM_CONTRIB:
		return {}
	var d_ratio_mov: float = 1.0 + ct * ((l_demon / maxf(l_good, 1e-12)) - 1.0) if l_good > 1e-12 else 6.0
	var strength: float = _strength_from_shift(s_mov, d_ratio_mov, false)
	var cid: String = str(card.get("id", ""))
	var csrc: String = str(card.get("source", ""))
	var rsrc: String = str(card.get("relay_source", ""))
	var blk: String = str(card.get("data", {}).get("block", "")) if str(card.get("kind", "")) == "report" else str(card.get("block", ""))
	var why_pair: Array = _movement_why_pair(view, card, pid, self_id, blk, nd, has_alibi)
	return {
		"card_id": cid,
		"card_kind": "report" if rsrc != "" or str(card.get("kind", "")) == "report" else "sighting",
		"channel": "alibi_contradiction" if has_alibi else "movement_out",
		"source": rsrc if rsrc != "" else csrc,
		"relay_source": rsrc,
		"role": "medium" if rsrc != "" else str(card.get("role", "")),
		"night": nd,
		"block": blk,
		"contrib": contrib,
		"strength": strength,
		"why_own": str(why_pair[0]),
		"why_public": str(why_pair[1]),
		"joint": false,
		"root_ids": [cid],
	}
