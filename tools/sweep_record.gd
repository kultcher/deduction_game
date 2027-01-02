## One finished autoplay game as a flat `sweep_v1` record for the balance sweep
## (tools/autoplay.gd --results-jsonl, docs/balance_sweep.md). Reads finished state
## only: no RNG draws, no decisions, nothing written back to the game.
extends RefCounted

const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const VoteShape = preload("res://tools/vote_shape.gd")
const BreathStats = preload("res://tools/breath_stats.gd")
const EvidenceStats = preload("res://tools/evidence_stats.gd")
const Evil = preload("res://sim/evil.gd")
const VoteAttribution = preload("res://tools/vote_attribution.gd")
const CaseLift = preload("res://game/case_lift.gd")
const WP = preload("res://game/workshop_presentation.gd")
const SweepTaps = preload("res://tools/sweep_taps.gd")
const ValueTally = preload("res://sim/value_tally.gd")

const SafetyLie = preload("res://sim/safety_lie.gd")

const SCHEMA = "sweep_v1"

static func _tags(id: String) -> Array:
	return ScriptDef.tags_of(id)

static func _walks(id: String) -> bool:
	return "night_walker" in _tags(id)

## The role someone was dealt. Only the Scion changes role (it becomes "demon").
static func start_role(w, n) -> String:
	if C.is_demon(n.role) and n.id != w.first_demon_id and n.id in w.initial_minion_ids:
		return "scion"
	return n.role

## "Good townsfolk may lie" in this game (docs/balance_sweep.md). `claims`: for each gift a good person may hide behind, the claims of it
## before the town that were false, by whether the claimer was good or evil, and those that were true. Then the good liars (who claimed one
## to stay safe), and how many of them told the town a made-up reading; took the lie back; were hanged; and were killed at night.
static func good_lies(w) -> Dictionary:
	var out := {"claims": {}, "liars": 0, "made_up_told": 0, "took_back": 0, "hanged": 0, "killed_at_night": 0}
	var liars: Array = w.dlog.entries.filter(func(e): return e["type"] == "safety_lie").map(func(e): return str(e["actor"]))
	var back: Array = w.dlog.entries.filter(func(e): return e["type"] == "claim_withdrawn" and not e["data"].get("lie", false)).map(func(e): return str(e["actor"]))
	for pc in w.public_claims:
		var gift: String = str(pc.role)
		if gift in SafetyLie.MODEST + SafetyLie.WITH_READING:
			var n = w.by_id[pc.who]
			var row: Dictionary = out.claims.get_or_add(gift, {"good": 0, "evil": 0, "true": 0})
			# One turned evil keeps claiming its own gift, which is true. Evil from the start never holds one.
			row["evil" if n.id in w.initial_evil_ids else "true" if n.role == gift else "good"] += 1
	for n in w.npcs:
		if n.id in liars:
			out.liars += 1
			out.made_up_told += int(n.info_log.any(func(e): return SafetyLie.is_made_up(e) and e.get("shared", false)))
			out.took_back += int(n.id in back)
			out.hanged += int(n.death_cause == "executed")
			out.killed_at_night += int(n.death_cause == "demon")
	return out

static func build(g, ctx: Dictionary) -> Dictionary:
	var w = g.w
	var summary: Dictionary = ctx.get("metrics", {})
	var r: Dictionary = ctx.get("r", {})
	var rec := {"schema": SCHEMA}
	# ---- identity
	rec["seed"] = ctx.get("seed", w.seed_value)
	rec["npcs"] = w.n_npcs
	rec["mode"] = ctx.get("mode", "")
	rec["insight"] = ctx.get("insight", 1.0)
	rec["backend"] = "csharp"
	rec["sha"] = ctx.get("sha", "")
	rec["dynamic"] = ctx.get("dynamic", false)
	var sc = w.case_script
	rec["script_fingerprint"] = sc.fingerprint() if sc != null else ""
	rec["script"] = sc.to_dict() if sc != null else {}
	# ---- deal
	var town: Array = []
	var minions: Array = []
	var demon: Array = []
	for n in w.npcs:
		if n.id == w.first_demon_id:
			demon.append(n.role)
		elif n.id in w.initial_minion_ids:
			minions.append(start_role(w, n))
	town = w.initial_good_roles.duplicate()
	town.sort()
	minions.sort()
	rec["town_roles"] = town
	rec["minion_roles"] = minions
	rec["demon_roles"] = demon
	var secret := ""
	var secret_holders: Array = []
	for n in w.npcs:
		if n.secret_mod != "" and not n.id in w.initial_evil_ids:
			secret = n.secret_mod
			secret_holders.append(n.id)
	rec["secret"] = secret
	rec["scion_rose"] = w.npcs.any(func(n): return start_role(w, n) == "scion" and C.is_demon(n.role))
	rec["secret_holders"] = secret_holders
	var dealt: Array = town + minions
	var extra_walk: int = 1 if secret in ScriptDef.WALKING_SECRETS else 0
	var walkers: int = dealt.filter(func(x): return _walks(x)).size() + 1 + extra_walk  # the Demon + walking burden walk
	rec["night_walkers_dealt"] = walkers
	rec["start_knowledge_dealt"] = town.filter(func(x): return x in C.START_ROLES).size()
	rec["identifiers_dealt"] = town.filter(func(x): return x in C.IDENTIFIER_ROLES).size()
	var guaranteed: bool = rec["start_knowledge_dealt"] >= 2 and rec["identifiers_dealt"] >= 1
	rec["deal_fallback"] = not (guaranteed and ScriptDef.deal_ok(dealt, w.n_npcs, secret))
	# ---- outcome
	rec["winner"] = r.get("winner", w.winner)
	rec["reason"] = w.end_reason
	rec["days"] = w.day
	for k in ["exec_good", "exec_evil", "kills", "lies", "nominations", "clemency", "pairs", "shares",
			"evil_shares", "approaches", "deductions", "arguments", "workshop_cases", "hub_cases", "cross_cases",
			"declarations", "declarations_right", "vigils", "vigils_seen", "vigils_demon"]:
		rec[k] = r.get(k, 0)
	# ---- from case_summary
	rec["demon_evidence_on_board"] = not summary.get("demon_evidence_on_board", []).is_empty()
	rec["demon_evidence_reachable"] = not summary.get("demon_evidence_reachable", []).is_empty()
	rec["loss_hint"] = summary.get("loss_hint", "")
	rec["outcome"] = summary.get("outcome", "")
	rec["nights"] = summary.get("nights", {})
	rec["executions"] = summary.get("executions", [])
	rec["both_identified"] = summary.get("both_identified", false)
	rec["demon_identified"] = summary.get("demon_identified", false)
	rec["identified_but_lost"] = summary.get("identified_but_lost", false)
	rec["good_initial"] = summary.get("good_initial", 0)
	rec["good_surviving"] = summary.get("good_surviving", 0)
	rec["good_survival_fraction"] = summary.get("good_survival_fraction", 0.0)
	# ---- per NPC
	var claims_by_role := {}
	var first_claim := {}
	for pc in w.public_claims:
		var who: String = str(pc.get("who", ""))
		var role: String = str(pc.get("role", ""))
		if not claims_by_role.has(role):
			claims_by_role[role] = {}
		claims_by_role[role][who] = true
		if not first_claim.has(who):
			first_claim[who] = int(pc.get("day", -1))
	var executed_ids := {}
	for ex in w.executions:
		executed_ids[ex["id"]] = int(ex.get("day", -1))
	var people: Array = []
	for n in w.npcs:
		var evil_start: bool = n.id in w.initial_evil_ids
		var bluff: String = str(w.evil_plan.get("bluffs", {}).get(n.id, "")) if evil_start else ""
		var claimed: String = n.claimed_role if n.claimed_role != "none" else ""
		var contested: bool = claimed != "" and claims_by_role.get(claimed, {}).keys().filter(func(x): return x != n.id).size() > 0
		people.append({"id": n.id, "role": start_role(w, n), "role_now": n.role, "alignment": n.alignment, "evil_at_start": evil_start,
			"turned": n.turned, "alive": n.alive, "death_day": n.death_day, "death_cause": n.death_cause,
			"claimed_role": claimed, "claim_public": n.claim_public, "public_claim_day": first_claim.get(n.id, -1),
			"bluff": bluff, "claim_contested": contested, "secret": n.secret_mod,
			"executed_while_bluffing": evil_start and executed_ids.has(n.id) and claimed != "" and claimed != n.role})
	rec["people"] = people
	# ---- pace
	var exec_good_by_day := {}
	var exec_evil_by_day := {}
	var first_evil_exec := -1
	for ex in summary.get("executions", []):
		var d := str(ex.get("day", -1))
		if str(ex.get("alignment", "good")) == "evil":
			exec_evil_by_day[d] = exec_evil_by_day.get(d, 0) + 1
			if first_evil_exec < 0 or int(ex.get("day", -1)) < first_evil_exec:
				first_evil_exec = int(ex.get("day", -1))
		else:
			exec_good_by_day[d] = exec_good_by_day.get(d, 0) + 1
	rec["exec_good_by_day"] = exec_good_by_day
	rec["exec_evil_by_day"] = exec_evil_by_day
	rec["first_evil_exec_day"] = first_evil_exec
	var meetings := 0
	var noms_by_day := {}
	var kills_by_night := {}
	var player_noms := 0
	var player_nom_targets: Array = []
	for e in w.dlog.entries:
		match e["type"]:
			"nomination":
				var d := str(e.get("day", -1))
				noms_by_day[d] = noms_by_day.get(d, 0) + 1
				if e.get("actor", "") == "player":
					player_noms += 1
					player_nom_targets.append(e.get("target", ""))
			"kill":
				var dk := str(e.get("day", -1))
				kills_by_night[dk] = kills_by_night.get(dk, 0) + 1
			"vote_tally", "no_execution", "execution":
				pass
	# A meeting happens at the end of each completed day's evening (day 1 onward).
	var meeting_days := {}
	for e in w.dlog.entries:
		if e["type"] in ["vote_tally", "no_execution", "execution"] or (e["type"] == "nomination"):
			meeting_days[str(e.get("day", -1))] = true
	meetings = meeting_days.size()
	var exec_days := {}
	for ex in w.executions:
		exec_days[str(ex.get("day", -1))] = true
	var no_exec_meetings := 0
	for d in range(1, w.day + 1):
		var reached_meeting: bool = d < w.day or meeting_days.has(str(d)) or exec_days.has(str(d))
		if reached_meeting and not exec_days.has(str(d)):
			no_exec_meetings += 1
	rec["meetings_with_activity"] = meetings
	rec["meetings_without_execution"] = no_exec_meetings
	rec["nominations_by_day"] = noms_by_day
	rec["kills_by_night"] = kills_by_night
	# ---- vote shape (belief-model guardrail; tools/vote_shape.gd)
	rec.merge(VoteShape.build(w))
	rec.merge(BreathStats.build(w))
	# ---- night-walkers
	var gw_exec := 0
	var gw_exec_secret := 0
	for ex in summary.get("executions", []):
		# A Martyr substitution keeps the saved nominee in `id`; the one who hanged is
		# `martyr_died` (the Martyr, who doesn't walk). Count whoever actually died.
		var p = w.by_id.get(ex.get("martyr_died", ex.get("id", "")))
		if p == null or p.alignment != "good":
			continue
		if _walks(p.role):
			gw_exec += 1
		elif p.secret_mod in ["lovers", "sleepwalker"]:
			gw_exec_secret += 1
	rec["good_gift_walkers_executed"] = gw_exec
	rec["good_secret_walkers_executed"] = gw_exec_secret
	# ---- information
	var impaired := 0
	var impaired_shared := 0
	var fake := 0
	for n in w.npcs:
		for en in n.info_log:
			if en.has("true") and not bool(en.get("true", true)) and not n.is_evil():
				impaired += 1
				if en.get("shared", false):
					impaired_shared += 1
	for e in w.dlog.entries:
		if e["type"] == "fake_info":
			fake += 1
	rec["impaired_readings"] = impaired
	rec["impaired_readings_shared"] = impaired_shared
	rec["fake_info"] = fake
	# ---- bot only
	var player_exec_ok := 0
	var player_exec_wrong := 0
	for ex in summary.get("executions", []):
		if ex.get("player_nominated", false):
			if str(ex.get("alignment", "")) == "evil":
				player_exec_ok += 1
			else:
				player_exec_wrong += 1
	rec["player_commands"] = ctx.get("commands", 0)
	rec["player_nominations"] = player_noms
	rec["player_nominations_executed_evil"] = player_exec_ok
	rec["player_nominations_executed_good"] = player_exec_wrong
	# ---- the Marked watch (Michael, Nov 27): burden claims, the claimers' standing, and what
	# became of an evil Marked claimer once the real holder was hanged. Reads only.
	rec.merge(_marked_watch(w, ctx.get("marked_watch_samples", [])))
	# ---- evidence impact (tools/evidence_stats.gd): belief swings by single kind, combo, and case.
	rec.merge(EvidenceStats.finalize(ctx.get("evidence_stats", {})))
	# ---- the Storyteller during play (sim/storyteller.gd): its mode, the nights by lean, and its
	# choices by kind. Missing in records from before Phase 2.
	rec["storyteller"] = w.storyteller.summary() if w.storyteller != null else {}
	# ---- the watch list (docs/balance_sweep.md, "Watch in the next sweeps"; Michael, Dec 13).
	rec["watch"] = _watch(w)
	# ---- how each good vote was decided (tools/vote_attribution.gd; narrowing plan I3, Dec 14).
	rec["vote_attribution"] = VoteAttribution.summary(w)
	# ---- the belief model at the vote and the killer's traces (tools/sweep_taps.gd; Michael, Dec 20).
	# Acting value against the judge's on each good voter's nominee, from the refresh the vote read.
	rec["vote_gap"] = SweepTaps.vote_gap(SweepTaps.vote_gap_rows(g))
	rec["killer_traces"] = SweepTaps.killer_traces(g)
	# ---- where rapport, credibility and NPC trust came from (sim/value_tally.gd; Michael, Dec 20):
	# kind -> source -> [times, sum of changes, sum of absolute changes], this game only.
	rec["value_sources"] = ValueTally.rows.duplicate(true) if ValueTally.on else {}
	if w.good_lies:  # only then, so a record with the switch off is what it always was
		rec["good_lies"] = good_lies(w)
	# ---- health
	rec["wall_s"] = ctx.get("wall_s", 0.0)
	rec["guard"] = ctx.get("guard", 0)
	rec["stuck"] = bool(ctx.get("stuck", false))
	rec["unprepared_refreshes"] = summary.get("unprepared_refreshes", 0)
	rec["complete"] = summary.get("complete", w.game_over)
	return rec

## A public claim's worth to the Demon's kill, bucketed for the watch list. Uses the public
## record's worth (Evil.public_claim_value: the role and the night only), since the finished game
## no longer holds the live state Evil.kill_claim_value reads. The Warden is kept apart.
static func claim_bucket(role: String, night: int) -> String:
	if role == "":
		return "unclaimed"
	if role == "warden":
		return "warden"
	var v: float = Evil.public_claim_value(role, night)
	if v >= 4.0:
		return "strong"
	if v >= 3.0:
		return "mid"
	if v > 0.0:
		return "low"
	return "zero"

## The latest role `who` had claimed publicly by day `day` ("" if none).
static func _claim_by(w, who: String, day: int) -> String:
	var role: String = ""
	for pc in w.public_claims:
		if str(pc.get("who", "")) == who and int(pc.get("day", -1)) <= day:
			role = str(pc.get("role", ""))
	return role

static func _first_claim(w, who: String) -> Dictionary:
	for pc in w.public_claims:
		if str(pc.get("who", "")) == who:
			return pc
	return {}

## Alignment over time: the Revenant's curse turns a good soul evil at a hanging ("turned"), and
## burning the totem frees it ("freed"). {id: [[day, phase index, evil]]}, in log order.
static func _turns(w) -> Dictionary:
	var out := {}
	for e in w.dlog.entries:
		if e["type"] in ["turned", "freed"]:
			var id: String = str(e.get("target", ""))
			if not out.has(id):
				out[id] = []
			out[id].append([int(e.get("day", -1)), maxi(0, C.PHASES.find(str(e.get("phase", "")))), e["type"] == "turned"])
	return out

## Was `id` evil at (day, phase index)? Its case-start alignment, then each turn or freeing up to then.
static func _evil_at(w, turns: Dictionary, id: String, day: int, phase: int) -> bool:
	var evil: bool = id in w.initial_evil_ids
	for t in turns.get(id, []):
		if t[0] < day or (t[0] == day and t[1] <= phase):
			evil = t[2]
	return evil

## Counts for the watch list, from the finished game and its log only (no draws, no decisions).
## Each is a raw tally so the report can sum across games.
static func _watch(w) -> Dictionary:
	var out := {}
	# Good at case start; a soul the Revenant turned is left out of each sample while it's evil
	# (Codex on #1022).
	var good: Array = w.npcs.filter(func(n): return not n.id in w.initial_evil_ids)
	var turns: Dictionary = _turns(w)
	# Kill nights: nights the Demon killed someone. A night-n kill has death_day n.
	var kill_nights: Dictionary = {}
	for n in w.npcs:
		if str(n.death_cause) == "demon" and n.death_day >= 0:
			kill_nights[int(n.death_day)] = true
	# (1) The Demon's pick per kill night, by the claim value of each living good soul that night.
	var kill_pick := {}
	for night in kill_nights:
		for n in good:
			var alive_then: bool = n.alive or n.death_day > night or (n.death_day == night and str(n.death_cause) == "demon")
			if not alive_then or _evil_at(w, turns, n.id, night, C.NIGHT):
				continue
			var b: String = claim_bucket(_claim_by(w, n.id, night), night)
			if not kill_pick.has(b):
				kill_pick[b] = [0, 0]
			kill_pick[b][0] += 1
			if n.death_day == night and str(n.death_cause) == "demon":
				kill_pick[b][1] += 1
	out["kill_pick"] = kill_pick  # bucket -> [living good exposed, killed]
	# (2) Strong good claimants: how many, how many hanged. (3) The spared frame: each day such a
	# claimant is alive after claiming, by kill nights survived since the claim (0, 1, 2+), and
	# whether evil held it as the Demon frame that day.
	var fh: Dictionary = w.evil_plan.get("frame_history", {})
	var framed_as := func(id: String, day: int) -> Array:
		var kinds: Array = []
		for e in fh.get(day, fh.get(str(day), [])):
			if str(e.get("id", "")) == id and not str(e.get("kind", "")) in kinds:
				kinds.append(str(e.get("kind", "")))
		return kinds
	# A timeout ends in start_new_day after its day += 1, so that last day is never played
	# (Codex on #1022).
	var last_day: int = w.day - 1 if w.day > w.max_days else w.day
	var strong := [0, 0]
	var spared := {"0": [0, 0], "1": [0, 0], "2": [0, 0]}  # nights -> [claimant-days, Demon-framed]
	for n in good:
		var pc: Dictionary = _first_claim(w, n.id)
		if pc.is_empty():
			continue
		var cd: int = int(pc.get("day", -1))
		if claim_bucket(str(pc.get("role", "")), cd) != "strong":
			continue
		strong[0] += 1
		if str(n.death_cause) == "executed" and not n.is_evil():
			strong[1] += 1
		for d in range(cd + 1, last_day + 1):
			if not (n.alive or n.death_day >= d):
				break
			if _evil_at(w, turns, n.id, d, C.MORNING):
				continue
			var nights: int = 0
			for kn in kill_nights:
				if cd <= kn and kn < d:
					nights += 1
			var key: String = str(mini(nights, 2))
			spared[key][0] += 1
			if "demon" in framed_as.call(n.id, d):
				spared[key][1] += 1
	out["strong_claimants"] = strong  # [good strong public claimants, hanged]
	out["spared_frame"] = spared
	# (4) Wrongful hangings by the frame evil held on the hanged soul that day.
	var wrongful := {"demon": 0, "minion": 0, "both": 0, "unframed": 0}
	for ex in w.executions:
		var p = w.by_id.get(ex.get("martyr_died", ex.get("id", "")))
		# Good when hanged, as autoplay's exec_good counts it: a soul the Revenant turned is a
		# rightful hanging (Codex on #1022).
		if p == null or p.is_evil():
			continue
		var kinds: Array = framed_as.call(p.id, int(ex.get("day", -1)))
		var k: String = "both" if kinds.size() > 1 else (kinds[0] if kinds.size() == 1 else "unframed")
		wrongful[k] = wrongful.get(k, 0) + 1
	out["wrongful_by_frame"] = wrongful
	# (5) The Demon's opening bluff against the dealt bluff pool (the grimoire's record).
	var pool: Array = []
	var demon_bluff: String = ""
	for e in w.dlog.entries:
		if e["type"] == "grimoire":
			pool = e["data"].get("bluffs", [])
			demon_bluff = str(e["data"].get("plan", {}).get("bluffs", {}).get(w.first_demon_id, ""))
			break
	var pool_walkers: Array = pool.filter(func(x): return _walks(str(x)))
	out["bluff_pool"] = {"pool": pool, "pool_walkers": pool_walkers.size(), "demon_bluff": demon_bluff,
		"demon_bluff_walks": demon_bluff != "" and _walks(demon_bluff)}
	# (6) Logged behaviours: Lookout asks, vouches and catches, doubted readings, confrontations,
	# alibi lies. Confrontation lies are counted apart from the lies total.
	var c := {"lookout_asks": 0, "lookout_asks_good": 0, "lookout_asks_good_on_evil": 0,
		"vouches": 0, "exonerate_alibi": 0, "exonerate_other": 0, "vouch_catches": 0, "vouches_caught": 0,
		"rebut_lie_other": 0, "readings_doubted": 0, "confronts": 0, "confront_honest": 0, "confront_lies": 0,
		"confront_admissions": 0, "alibi_lies": 0}
	var caught: Dictionary = {}
	for e in w.dlog.entries:
		var data: Dictionary = e.get("data", {})
		match e["type"]:
			"think":
				match str(data.get("topic", "")):
					"lookout_ask":
						c.lookout_asks += 1
						if not str(e.get("actor", "")) in w.initial_evil_ids:
							c.lookout_asks_good += 1
							var t = w.by_id.get(str(data.get("suspect", "")))
							if t != null and t.id in w.initial_evil_ids:
								c.lookout_asks_good_on_evil += 1
					# A confrontation (sim/confront.gd) ends in one of three logged answers: an honest
					# denial or guess (`confront` think), an evil denial (a `lie` think carrying its
					# `answer`; a podium denial has none), or an admission of the Mark, real or
					# bluffed (a private `burden_claim` to the player, below). All three count.
					"confront":
						c.confront_honest += 1
					"lie":
						if data.has("answer") and str(data.get("why", "")).begins_with("denying a"):
							c.confront_lies += 1
			"burden_claim":
				if str(e.get("target", "")) == "player" and not bool(data.get("public", true)) \
						and str(data.get("kind", "")) == "marked" and str(data.get("why", "")).begins_with("a reading that named"):
					c.confront_admissions += 1
			"supporter":
				match str(data.get("move", "")):
					"vouch":
						c.vouches += 1
					"exonerate":
						if str(data.get("how", "")) == "alibi":
							c.exonerate_alibi += 1
						else:
							c.exonerate_other += 1
			"npc_trust":
				match str(data.get("why", "")):
					"caught_lying_about_other":
						if bool(data.get("vouch", false)):
							c.vouch_catches += 1
							caught["%s|%s|%s" % [e.get("target", ""), data.get("subject", ""), data.get("night", "")]] = true
					"caught_lying_reading_other":
						c.readings_doubted += 1
			"rebut_lie_other":
				c.rebut_lie_other += 1
			"alibi_lie":
				c.alibi_lies += 1
	c.vouches_caught = caught.size()
	c.confronts = c.confront_honest + c.confront_lies + c.confront_admissions
	out["counts"] = c
	out.merge(_watch_dec20(w, turns))
	out.merge(_evidence_watch(w))
	return out

## Michael's Dec 20 additions to the watch list, read from the log and the finished game only (no
## draws, no decisions):
## - `kill_switch`: per kill choice (the Demon's `kill_choice` think, whose scores carry each
##   candidate's parts), whether taking out one part would have changed the pick: `proof` (what the
##   kill would prove: it would lend credence to a reading against the Demon, Evil._weigh_kill_proof)
##   and `frame` (sparing the Demon frame, `keep_demon_frame`). An unpredictable choice (`zag`)
##   is counted apart, not tested.
## - `lie_rework`: every made-up reading in an evil soul's log at the end, by its last vet outcome
##   (FabricationCheck: ok, slipped, reworked, held, truth); `unvetted` never went through the check.
##   `shielded` counts lies kept from being swapped for the truth because they shield a teammate.
## - `cant_follow`: listeners hearing a presented case afresh (`argument_stance`, not a repeat), and
##   how many answered "I lost the thread" (`present_lost_thread`); "that doesn't square with what I
##   know" (`present_clashes_own`) is counted apart (Quill).
## - `block_pref`: good voters' ballots (the `vote` think, with its parts, total and need) carrying
##   the "rather hang the one on the block" part, and the no votes it turned from a yes.
static func _watch_dec20(w, turns: Dictionary) -> Dictionary:
	var ks := {"choices": 0, "zag": 0, "proof": 0, "frame": 0}
	# A failed kill's penalty lifted once its protector was gone (Michael, Dec 21; playtest 73956):
	# candidates it was lifted for, per kill choice, and kills that went back for them.
	var fk := {"lifted": 0, "reattempted": 0}
	# Spare the Delusional (Michael, Dec 20; smarter evil 3.1): per kill choice, each candidate evil
	# took to be Delusional, by whether it really is; the real Delusional it didn't; picks the spare
	# changed (as `frame` above); and inferred souls killed all the same.
	var sd := {"inferred_real": 0, "inferred_wrong": 0, "missed_real": 0, "changed_pick": 0, "killed_inferred": 0}
	# Reading an unclaimed walker (Michael, Dec 20; smarter evil 3.5): per kill choice, each unclaimed
	# candidate given the walker bonus, by what it really is (a walking gift: the read matched; the
	# Unrequited; anything else), whether its real gift was among those evil weighed, picks the bonus
	# changed, and those killed.
	var uw := {"given": 0, "real_gift": 0, "real_unrequited": 0, "other": 0, "in_candidates": 0, "changed_pick": 0, "killed": 0}
	var bp := {"votes": 0, "with_pref": 0, "withheld": 0}
	var cf := {"heard": 0, "lost_thread": 0, "clashes_own": 0}
	# Alignment as the log goes: a curse at a hanging turns its victim only after that vote (Codex on #1145).
	var evil_now: Dictionary = {}
	for id in w.initial_evil_ids:
		evil_now[id] = true
	for e in w.dlog.entries:
		var data: Dictionary = e.get("data", {})
		if e["type"] in ["turned", "freed"]:
			evil_now[str(e.get("target", ""))] = e["type"] == "turned"
			continue
		if e["type"] == "argument_stance":
			# One listener hearing one case (Quill): a fresh hearing, not a repeat. An evil listener
			# counts only when it voiced its good self's reply, the only replies that carry a key
			# (Quill on #1145: evil's own override can never lose the thread).
			if bool(data.get("repeat", false)) or (bool(data.get("evil", false)) and str(data.get("reply_key", "")) == ""):
				continue
			cf.heard += 1
			match str(data.get("reply_key", "")):
				"present_lost_thread":
					cf.lost_thread += 1
				"present_clashes_own":
					cf.clashes_own += 1
			continue
		if e["type"] != "think":
			continue
		match str(data.get("topic", "")):
			"kill_choice":
				var scores: Dictionary = data.get("scores", {})
				if scores.is_empty():
					continue
				ks.choices += 1
				# Lifted failed-kill penalties, counted on every choice, an unpredictable one too, against
				# the target really chosen (Codex on #1199).
				var chosen: String = str(data.get("chosen", data.get("pick", "")))
				for fid in scores:
					if scores[fid].get("parts", {}).has("failed_explained_away"):
						fk.lifted += 1
						if fid == chosen:
							fk.reattempted += 1
				if bool(data.get("zag", false)):
					ks.zag += 1
					continue
				# The logged picks where the record has them (Codex on #1145): the proof weighing changed
				# the pick when the two differ. Sparing the Demon frame changed it when, with that part
				# taken out of the logged totals, someone strictly beats the actual pick (a tie keeps it;
				# this ignores how the proof weighing would then treat the new leader).
				var pick: String = str(data.get("pick", _best_without(scores, "")))
				var before: String = str(data.get("pick_before_proof", _best_without(scores, "what_it_proves")))
				if before != pick:
					ks.proof += 1
				if _beaten_without(scores, "keep_demon_frame", pick):
					ks.frame += 1
				for id in scores:
					var real: bool = w.by_id.has(id) and str(w.by_id[id].secret_mod) == "delusional"
					if scores[id].get("parts", {}).has("inferred_delusional"):
						sd["inferred_real" if real else "inferred_wrong"] += 1
						if id == pick:
							sd.killed_inferred += 1
					elif real:
						sd.missed_real += 1
				if _beaten_without(scores, "inferred_delusional", pick):
					sd.changed_pick += 1
				for id in scores:
					if not scores[id].get("parts", {}).has("unclaimed_walker") or not w.by_id.has(id):
						continue
					var o = w.by_id[id]
					uw.given += 1
					var rdef = C.role_def(str(o.role))
					if rdef != null and rdef.night_walk:
						uw.real_gift += 1
						if not str(o.role) in w.bluffs:
							uw.in_candidates += 1
					elif str(o.secret_mod) == "unrequited":
						uw.real_unrequited += 1
					else:
						uw.other += 1
					if id == pick:
						uw.killed += 1
				if _beaten_without(scores, "unclaimed_walker", pick):
					uw.changed_pick += 1
			"vote":
				if bool(evil_now.get(str(e.get("actor", "")), false)):
					continue
				# Every good ballot counts, an early no (the nominee itself, or holding for a Martyr)
				# too, though only a scored one can carry the preference (Codex on #1145).
				bp.votes += 1
				if not data.has("prefers_block") or not data.has("total") or not data.has("need"):
					continue
				bp.with_pref += 1
				# The unrounded margin where the record has it (Codex on #1145), the rounded one before.
				var margin: float = float(data.get("exact_margin", float(data.total) - float(data.need)))
				if margin < 0.0 and margin - float(data.prefers_block) >= 0.0:
					bp.withheld += 1
	# Bare accusations (#1106's target: evil at about 1.5x good's rate per living NPC-evening). A
	# meeting accusation's kind (`accusation_line`) and a floor speaker's unease (`supporter` with
	# `bare`), by the speaker's alignment then; evil's borrowed reasons and held tongues.
	var ba := {"evil_bare": 0, "good_bare": 0, "evil_accusations": 0, "good_accusations": 0,
		"evil_evenings": 0, "good_evenings": 0, "borrowed": 0, "held": 0}
	for e in w.dlog.entries:
		var data: Dictionary = e.get("data", {})
		var side: String = ""
		var bare: bool = false
		match str(e["type"]):
			"accusation_line":
				bare = str(data.get("kind", "")) == "bare"
				side = "evil" if bool(data.get("evil", false)) else "good"
			"supporter":
				# A pile-on's accusation is already its `accusation_line` (Codex on #1145).
				if str(data.get("side", "")) != "against" or not data.has("bare") or str(data.get("move", "")) == "pile_on":
					continue
				bare = bool(data.get("bare", false))
				side = "evil" if bool(data.get("evil", false)) else "good"
			"think":
				match str(data.get("use", "")):
					"borrowed_reason":
						ba.borrowed += 1
					"bare_accuse_held":
						ba.held += 1
				continue
			_:
				continue
		ba[side + "_accusations"] += 1
		if bare:
			ba[side + "_bare"] += 1
	# Each day's alignment at the meeting, from the log in order (Codex on #1145, twice): frozen at the
	# day's hanging, since a Revenant's curse turns its victim only after it, while a totem burned
	# earlier that day has already freed them; a day with no hanging keeps its last state.
	var at_meeting: Dictionary = {}
	var cur: Dictionary = {}
	for id in w.initial_evil_ids:
		cur[id] = true
	for e in w.dlog.entries:
		var ed: int = int(e.get("day", -1))
		if e["type"] == "execution" and not at_meeting.has(ed):
			at_meeting[ed] = cur.duplicate()
		elif e["type"] in ["turned", "freed"]:
			cur[str(e.get("target", ""))] = e["type"] == "turned"
		if not at_meeting.has(ed):
			at_meeting["last:%d" % ed] = cur.duplicate()
	var last_day: int = w.day - 1 if w.day > w.max_days else w.day
	for d in range(1, last_day + 1):
		var snap: Dictionary = at_meeting.get(d, at_meeting.get("last:%d" % d, {}))
		for n in w.npcs:
			if n.alive or n.death_day >= d:
				var evil_then: bool = bool(snap.get(n.id, n.id in w.initial_evil_ids)) if not snap.is_empty() else _evil_at(w, turns, n.id, d, C.EVENING - 1)
				ba["evil_evenings" if evil_then else "good_evenings"] += 1
	# The Revenant as evil's Minion frame (#1107): dealt, switched to (`revenant_frame_on`), hanged,
	# hanged with its curse ready (a `turned` entry the day it hanged), and evil's win.
	var rv := {"dealt": 0, "frame_on": 0, "hanged": 0, "hanged_cursed": 0, "evil_won": 0}
	var rv_ids: Array = w.npcs.filter(func(n): return n.id in w.initial_evil_ids and str(n.role) == "revenant").map(func(n): return n.id)
	if not rv_ids.is_empty():
		rv.dealt = 1
		rv.frame_on = 1 if w.dlog.entries.any(func(e): return e["type"] == "think" and str(e.get("data", {}).get("use", "")) == "revenant_frame_on") else 0
		for ex in w.executions:
			if str(ex.get("id", "")) in rv_ids:
				rv.hanged = 1
				var hd: int = int(ex.get("day", -1))
				if w.dlog.entries.any(func(e): return e["type"] == "turned" and int(e.get("day", -1)) == hd):
					rv.hanged_cursed = 1
		rv.evil_won = 1 if str(w.winner) == "evil" else 0
	var lr := {"readings": 0, "unvetted": 0, "ok": 0, "slipped": 0, "reworked": 0, "held": 0, "truth": 0, "shielded": 0}
	for n in w.npcs:
		for entry in n.info_log:
			if not entry.get("fake", false):
				continue
			lr.readings += 1
			var o: String = str(entry.get("vet", {}).get("outcome", ""))
			if lr.has(o) and not o in ["readings", "unvetted", "shielded"]:
				lr[o] += 1
			else:
				lr.unvetted += 1
	# Lies that would have been swapped for the truth, kept because they shield a teammate (Michael, Dec 21).
	lr.shielded = w.dlog.entries.filter(func(e): return str(e.get("data", {}).get("use", "")) == "lie_shields").size()
	return {"kill_switch": ks, "lie_rework": lr, "block_pref": bp, "cant_follow": cf, "bare_accuse": ba, "revenant_frame": rv, "spare_delusional": sd, "poison_keep": _poison_keep_watch(w), "failed_kill": fk, "walker_read": uw, "dead_invention": _dead_invention_watch(w), "relay_contest": _relay_contest_watch(w), "fake_quiet": _fake_quiet_watch(w), "walk_backing": _walk_backing_watch(w)}

## Whether taking `part` out of a `kill_choice` think's totals lets someone strictly beat the actual
## `pick`: a candidate must carry the part, and a tie keeps the pick (Codex on #1145).
static func _beaten_without(scores: Dictionary, part: String, pick: String) -> bool:
	if not scores.has(pick) or not scores.values().any(func(sc): return float(sc.get("parts", {}).get(part, 0.0)) != 0.0):
		return false
	var without := func(id) -> float: return float(scores[id].get("total", 0.0)) - float(scores[id].get("parts", {}).get(part, 0.0))
	var bar: float = without.call(pick)
	return scores.keys().any(func(id): return id != pick and without.call(id) > bar)

## The candidate with the highest total in a `kill_choice` think's scores once `part` is taken out
## ("" for none): the first strictly higher in the scores' own order, as the Demon's first pass chooses.
static func _best_without(scores: Dictionary, part: String) -> String:
	var best: String = ""
	var best_s: float = -INF
	for id in scores.keys():
		var t: float = float(scores[id].get("total", 0.0)) - float(scores[id].get("parts", {}).get(part, 0.0))
		if t > best_s:
			best_s = t
			best = id
	return best



## The evidence side's watch counters (Michael, Dec 20; Quill). Read the log and the badge cache;
## no solver or judge calls.
##   case_reach    each listener's first hearing of a presented case (repeats left out), by the
##                 badge the player saw ("ungraded" when none): hearings; the voiced accept, partial
##                 and reject; move_sum, the summed belief move toward the claim; moved_against, the
##                 hearings whose belief moved against the claim by more than
##                 WorkshopPresentation.STANCE_SLIP; push_n and push_against, the hearings with a
##                 stored case push and those whose push on the target points against the claim
##                 (Lantern's "read backwards": what the cards themselves say to that listener); and
##                 the near-line stand-in (no dry votes): voted, the hearings followed by that
##                 listener's vote on the target the same day, voted_yes, and close, those votes
##                 within VoteAttribution.CLOSE of the line
##   nomination_grades  NPC nominations by the grade case_lift gave their cited cards ("none": bare,
##                 or never graded): [nominations, yes votes drawn]
##   fake_truth    evil's made-up readings, the latest version of each, by gift: [judged, true,
##                 summed chance a random answer is true, readings with such a chance]
static func _evidence_watch(w) -> Dictionary:
	var reach := {}
	var fakes := {}
	var votes := {}
	for vr in VoteAttribution.rows(w):
		votes["%d|%s|%s" % [int(vr.day), str(vr.voter), str(vr.nominee)]] = vr
	# Where each day's ballot on a nominee sits in the log: a hearing counts toward the vote only
	# if it came first (a case presented after the ballot didn't carry it; Codex on #1148).
	var tally_at := {}
	for i in range(w.dlog.entries.size()):
		var te: Dictionary = w.dlog.entries[i]
		if te["type"] == "vote_tally":
			var tk: String = "%d|%s" % [int(te.get("day", -1)), str(te.get("data", {}).get("nominee", ""))]
			if not tally_at.has(tk):
				tally_at[tk] = i
	var noms: Array = []
	var yes_by := {}
	# Listener|case pairs already counted: `repeat` only says the assessment was reused, so a case
	# re-presented after the listener's beliefs moved logs repeat false again (Codex on #1148).
	var heard := {}
	for i in range(w.dlog.entries.size()):
		var e: Dictionary = w.dlog.entries[i]
		var d: Dictionary = e.get("data", {}) if e.get("data") is Dictionary else {}
		match e["type"]:
			"argument_stance":
				if bool(d.get("repeat", false)) or not d.has("belief_before"):
					continue
				var hk: String = str(e.get("actor", "")) + "|" + str(d.get("key", ""))
				if heard.has(hk):
					continue
				heard[hk] = true
				var badge: String = str(d.get("badge", ""))
				badge = badge if badge != "" else "ungraded"
				if not reach.has(badge):
					reach[badge] = {"hearings": 0, "accept": 0, "partial": 0, "reject": 0, "move_sum": 0.0, "moved_against": 0,
						"push_n": 0, "push_against": 0, "voted": 0, "voted_yes": 0, "close": 0}
				var row: Dictionary = reach[badge]
				row.hearings += 1
				var st: String = str(d.get("stance", ""))
				row[st if st in ["accept", "partial"] else "reject"] += 1
				var sign: float = -1.0 if str(d.get("claim", "")) in ["good", "marked"] else 1.0
				var toward: float = sign * (float(d.belief_after) - float(d.belief_before))
				row.move_sum += toward
				if toward < -WP.STANCE_SLIP:
					row.moved_against += 1
				if d.has("case_push"):
					row.push_n += 1
					if sign * float(d.case_push) < 0.0:
						row.push_against += 1
				var vr: Dictionary = votes.get("%d|%s|%s" % [int(e.get("day", -1)), str(e.get("actor", "")), str(e.get("target", ""))], {})
				if not vr.is_empty() and int(tally_at.get("%d|%s" % [int(e.get("day", -1)), str(e.get("target", ""))], -1)) > i:
					row.voted += 1
					row.voted_yes += int(bool(vr.yes))
					row.close += int(bool(vr.close))
			"nomination":
				if str(e.get("actor", "")) != "player":
					noms.append([str(e.get("actor", "")), str(e.get("target", "")), int(e.get("day", -1))])
			"vote_tally":
				# `count` holds every yes, the player's ballot included; `yes` leaves the player out
				# (World.vote_pending; Codex on #1148).
				yes_by["%s:%s:%d" % [str(d.get("by", "")), str(d.get("nominee", "")), int(e.get("day", -1))]] = int(d.get("count", d.get("yes", []).size()))
			"fake_truth":
				# Each reading keeps the verdict it had when evil first made it. Told later and
				# unchanged, it isn't judged again: its night's walkers are gone, and a Revenant turn
				# since may have changed who is evil now. Only a rework, which changes what it
				# says, replaces the verdict (Codex on #1148, twice).
				var fk: String = "%s:%s:%d" % [str(e.get("actor", "")), str(d.get("role", "")), int(d.get("night", -1))]
				if not fakes.has(fk) or str(d.get("kind", "")) == "fake_info_reworked":
					fakes[fk] = d
	var grades := {}
	var cache: Dictionary = CaseLift._cache
	for nm in noms:
		var prefix: String = "n:nomination:%s:%s:%d:" % [nm[0], nm[1], nm[2]]
		var cat: String = "none"
		for k in cache:
			if str(k).begins_with(prefix) and cache[k] is Dictionary and str(cache[k].get("cat", "")) != "":
				cat = str(cache[k].cat)
		if not grades.has(cat):
			grades[cat] = [0, 0]
		grades[cat][0] += 1
		grades[cat][1] += int(yes_by.get("%s:%s:%d" % nm, 0))
	var truth := {}
	for k in fakes:
		var d: Dictionary = fakes[k]
		if d.get("truth") == null:
			continue
		var role: String = str(d.get("role", ""))
		if not truth.has(role):
			truth[role] = [0, 0, 0.0, 0]
		truth[role][0] += 1
		truth[role][1] += int(bool(d.truth))
		if float(d.get("chance", -1.0)) >= 0.0:
			truth[role][2] += float(d.chance)
			truth[role][3] += 1
	return {"case_reach": reach, "nomination_grades": grades, "fake_truth": truth}


## Claims that answer something that named the claimer (Burdens.claim's `why`): a reading, a
## nomination, the town turning on them, or a sighting that caught them out.
const REACTIVE_WHY = ["reading", "nominated", "turning on me", "caught out", "someone else claimed"]

static func _marked_watch(w, samples: Array) -> Dictionary:
	var claims: Array = []
	var claimers: Dictionary = {}
	for e in w.dlog.entries:
		if e["type"] != "burden_claim":
			continue
		var d: Dictionary = e.get("data", {})
		var who: String = str(e.get("actor", ""))
		var why: String = str(d.get("why", ""))
		var n = w.by_id.get(who)
		claims.append({"who": who, "kind": str(d.get("kind", "")), "day": int(e.get("day", -1)), "phase": str(e.get("phase", "")),
			"public": bool(d.get("public", false)), "alignment_at_claim": "evil" if bool(d.get("evil", false)) else "good",
			"role": start_role(w, n) if n != null else "", "reactive": REACTIVE_WHY.any(func(x): return x in why), "why": why})
		claimers[who] = true
	var standing: Dictionary = {}
	for who in claimers:
		var series: Array = []
		for smp in samples:
			if smp.get("mean_evil", {}).has(who):
				series.append({"day": smp.day, "phase": smp.phase, "mean_evil": smp.mean_evil[who]})
		standing[who] = series
	var holder: String = ""
	for n in w.npcs:
		if n.secret_mod == "marked" and not n.id in w.initial_evil_ids:
			holder = n.id
	var hanged_day: int = -1
	for ex in w.executions:
		if str(ex.get("id", "")) == holder and holder != "":
			hanged_day = int(ex.get("day", -1))
	var evil_claimers: Array = []
	if hanged_day >= 0:
		var seen: Dictionary = {}
		for c in claims:
			if c.kind != "marked" or c.alignment_at_claim != "evil" or seen.has(c.who):
				continue
			seen[c.who] = true
			var n = w.by_id.get(c.who)
			# Only claimers still alive when the holder hanged (Codex on #578): one hanged or
			# killed before it can't show what exposing the holder did to the bluff. A night
			# kill is stamped with the day before the night, so death_day == the hanging's day
			# means it died after.
			if n == null or (int(n.death_day) >= 0 and int(n.death_day) < hanged_day):
				continue
			var first_nom: int = -1
			for e in w.dlog.entries:
				if e["type"] == "nomination" and str(e.get("target", "")) == c.who and int(e.get("day", -1)) > hanged_day:
					first_nom = int(e.get("day", -1))
					break
			var hanged: bool = w.executions.any(func(ex): return str(ex.get("id", "")) == c.who and int(ex.get("day", -1)) > hanged_day)
			evil_claimers.append({"id": c.who, "role": start_role(w, n), "demon": n.id == w.first_demon_id,
				"first_nominated_after": first_nom, "hanged": hanged, "survived": n.alive})
	return {"burden_claims": claims, "claimer_suspicion": standing,
		"after_holder": {"holder": holder, "holder_hanged_day": hanged_day, "evil_claimers": evil_claimers}}


## Poison rather than kill (Michael, Dec 20; smarter evil 3.2), from evil's plan and the log: claimants
## evil drew for (committed, by case, or declined), commitments broken off; nights a committed
## claimant was really poisoned, the readings they shared from those nights and how many were
## false; and committed claimants the Demon killed all the same.
static func _poison_keep_watch(w) -> Dictionary:
	var out := {"committed_wrong": 0, "committed_clears": 0, "declined": 0, "broken": 0, "kept_nights": 0,
		"readings_shared": 0, "readings_misled": 0, "killed_while_kept": 0}
	if w.evil_plan.is_empty():
		return out
	var keep: Dictionary = w.evil_plan.get("poison_keep", {})
	var kept_on := func(id: String, night: int) -> bool:
		var rec: Dictionary = keep.get(id, {})
		var committed: bool = bool(rec.get("on", false)) or rec.has("broken")
		return committed and night >= int(rec.get("drawn", 99)) and (not rec.has("broken_day") or night < int(rec["broken_day"]))
	# A Poisoner alive on night `night`: hanged on day d, gone from night d (day d comes first); killed
	# on night d, there for it.
	var poisoner_alive := func(night: int) -> bool:
		for p in w.npcs:
			if str(p.role) != "poisoner":
				continue
			if p.alive or (str(p.death_cause) == "demon" and int(p.death_day) >= night) or (str(p.death_cause) != "demon" and int(p.death_day) > night):
				return true
		return false
	for id in keep:
		var rec: Dictionary = keep[id]
		if bool(rec.get("on", false)) or rec.has("broken"):
			out["committed_" + str(rec.get("why", "wrong"))] += 1
		else:
			out.declined += 1
		if rec.has("broken"):
			out.broken += 1
		var n = w.by_id.get(id)
		# Only while a Poisoner lived: without one the Demon's spare lifts and the plan is moot (Codex on #1187).
		if n != null and str(n.death_cause) == "demon" and kept_on.call(id, int(n.death_day)) and poisoner_alive.call(int(n.death_day)):
			out.killed_while_kept += 1
	for e in w.dlog.entries:
		if e["type"] != "poison" or not kept_on.call(str(e["target"]), int(e["day"])):
			continue
		out.kept_nights += 1
		var n = w.by_id.get(str(e["target"]))
		var night: int = int(e["day"])
		for r in n.info_log:
			var rd: int = int(r.get("day", -1))
			# A night reading on that night; a day reading the day after (day D follows night D-1;
			# as Evil.evil_poisoned_reading; Codex on #1187).
			if not bool(r.get("shared", false)) or not ((rd == night + 1) if r.has("phase") else (rd == night)):
				continue
			out.readings_shared += 1
			if not bool(r.get("true", true)):
				out.readings_misled += 1
	return out


## A reading invented for the dead (Michael, Dec 20; smarter evil 3.3), from evil's plan and the log:
## evil souls in the game; times an evil soul met the conditions for a dead soul (an opportunity,
## drawn once each) and how many it took; tellings by gossip and at the meeting; and listeners who
## noticed a swap, split by whether the teller was evil (an invention) or good (an honest relay that
## clashed).
static func _dead_invention_watch(w) -> Dictionary:
	var out := {"evil_souls": w.initial_evil_ids.size(), "opportunities": 0, "fabricated": 0, "told_gossip": 0, "told_meeting": 0,
		"caught_evil_teller": 0, "caught_good_teller": 0}
	if not w.evil_plan.is_empty():
		for k in w.evil_plan.get("dead_inventions", {}):
			out.opportunities += 1
			if bool(w.evil_plan["dead_inventions"][k].get("on", false)):
				out.fabricated += 1
	for e in w.dlog.entries:
		var data: Dictionary = e.get("data", {})
		if e["type"] == "think" and str(data.get("topic", "")) == "lie" and str(data.get("use", "")) == "dead_invention":
			out["told_" + str(data.get("route", "gossip"))] += 1
		elif e["type"] == "npc_trust" and str(data.get("why", "")) == "caught_dead_reading_swap":
			var teller: String = str(e.get("target", ""))
			out["caught_evil_teller" if teller in w.initial_evil_ids else "caught_good_teller"] += 1
	return out

## Backing the Demon's walking claim (Michael, Dec 22; smarter evil 3.6; Evil.back_walking_claim): the
## games where the Demon told the town a walking story, the nights a Minion could have backed one, how
## many it did, how many it told the town, how many good souls caught it lying about it, and whether the
## Demon and the Minion were hanged in a game with a backing.
static func _walk_backing_watch(w) -> Dictionary:
	var out := {"claim_games": 0, "chances": 0, "backed": 0, "told_town": 0, "caught": 0, "demon_hanged": 0, "backer_hanged": 0}
	var d = w.demon()
	if w.evil_plan.is_empty() or d == null:
		return out
	out.claim_games = int(not preload("res://sim/evil.gd").told_walks(w, d).is_empty())
	var recs: Dictionary = w.evil_plan.get("walk_backing", {})
	for k in recs:
		out.chances += 1
		if not bool(recs[k]):
			continue
		out.backed += 1
		var m = w.by_id[str(k).get_slice(":", 0)]
		var nd: int = int(str(k).get_slice(":", 1))
		out.told_town += int(m.beliefs.any(func(b): return b.get("backs", false) and int(b.get("day", -1)) == nd and m.told_to.has("town|sighting:%s:%s:%d:%d:%s" % [m.id, b.who, nd, C.NIGHT, b.block])))
		out.caught += w.dlog.entries.filter(func(e): return e["type"] == "npc_trust" and str(e.get("target", "")) == m.id and str(e["data"].get("why", "")) == "caught_lying_about_other" and int(e["data"].get("night", -1)) == nd).size()
		# Once a game, however many nights it backed (Codex on #1246).
		if str(m.death_cause) == "executed":
			out.backer_hanged = 1
	if out.backed > 0:
		out.demon_hanged = int(str(d.death_cause) == "executed")
	return out

## A faked quiet night (Michael, Dec 22; smarter evil 3.4; Evil.fake_quiet_target): the games where evil
## held a Warden or Veteran bluff, the nights the Demon could have faked, whether it did and for which
## bluff, whether the bluffer claimed the gift before the town, how suspicious and how trusted it was
## among the living good at the fake and at the game's end (means, in hundredths), whether it was hanged
## within two days, and who won.
static func _fake_quiet_watch(w) -> Dictionary:
	var out := {"bluff_games": 0, "chances": 0, "faked": 0, "for_warden": 0, "for_veteran": 0, "own_bluff": 0, "claimed": 0, "hanged_2d": 0, "evil_won": 0,
		"susp_then": 0, "susp_end": 0, "trust_then": 0, "trust_end": 0}
	if w.evil_plan.is_empty():
		return out
	out.bluff_games = int(w.evil_plan.get("bluffs", {}).values().any(func(r): return str(r) in ["warden", "veteran"]))
	out.chances = int(w.evil_plan.get("fake_quiet_chances", 0))
	var fq: Dictionary = w.evil_plan.get("fake_quiet", {})
	if fq.is_empty() or not w.by_id.has(fq.get("who", "")):
		return out
	var m = w.by_id[fq.who]
	out.faked = 1
	out["for_" + str(fq.role)] = 1
	out.own_bluff = int(m.id == w.demon_id)
	out.claimed = int(m.claim_public and str(m.claimed_role) == str(fq.role))
	out.hanged_2d = int(str(m.death_cause) == "executed" and int(m.death_day) in [int(fq.night) + 1, int(fq.night) + 2])
	out.evil_won = int(str(w.winner) == "evil")
	var now: Dictionary = preload("res://sim/evil.gd").standing_among_good(w, m)
	out.susp_then = int(round(100.0 * float(fq.get("susp", 0.0))))
	out.trust_then = int(round(100.0 * float(fq.get("trust", 0.0))))
	out.susp_end = int(round(100.0 * float(now.susp)))
	out.trust_end = int(round(100.0 * float(now.trust)))
	return out

## Contesting a relayed dead reading (Michael, Dec 21; sim/relay_contest.gd): answers given at the late
## relay, split by who answered (good or evil) and whether the relay was true; for each split, how
## many listeners sided with the teller, with the answer, or with neither. Evil's draws: chances it had
## to answer, and how many it took.
static func _relay_contest_watch(w) -> Dictionary:
	var out := {"evil_chances": 0, "evil_took": 0}
	for c in ["good", "evil"]:
		for r in ["true", "false"]:
			for f in ["answers", "sided_teller", "sided_answer", "sided_neither"]:
				out["%s_%s_%s" % [c, r, f]] = 0
	if not w.evil_plan.is_empty():
		for k in w.evil_plan.get("relay_contests", {}):
			out.evil_chances += 1
			if bool(w.evil_plan["relay_contests"][k].get("on", false)):
				out.evil_took += 1
	for e in w.dlog.entries:
		if e["type"] != "relay_contest":
			continue
		var data: Dictionary = e.get("data", {})
		var pre: String = "%s_%s_" % ["evil" if bool(data.get("contester_evil", false)) else "good", "true" if bool(data.get("relay_true", false)) else "false"]
		out[pre + "answers"] += 1
		var sided: Dictionary = data.get("sided", {})
		out[pre + "sided_teller"] += int(sided.get("teller", 0))
		out[pre + "sided_answer"] += int(sided.get("contester", 0))
		out[pre + "sided_neither"] += int(sided.get("neither", 0))
	return out
