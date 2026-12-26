## Shared-model source and interval doubt (`workshop_state.source_doubt`).
##
## Replaces legacy `n.discounted` and `n.honesty` in shared mode without reading
## legacy `effects`, `_night_doubt`, or `_honesty`. Derived strictly from:
##   1. `ReadingChallenges.assess` report multipliers (`source:night`) and lying source penalties (`source:*`),
##   2. Caught lies and impossible claims in the listener's view (unique gift clash, false Night Watch
##      sighting of a home-staying listener, firsthand-contradicted night alibis, impossible Gravedigger
##      claims on a public Revenant),
##   3. Public proofs (Revenant curse, trusted/own Gravedigger execution readings, Martyr/Demon-victim sincerity),
##   4. Unowned template deduction metadata (`meta.conclusion` + `weight`, never `effects`) until Phase 4.
extends RefCounted
const Maniac = preload("res://workshop/maniac.gd")
const WatchReports = preload("res://workshop/watch_reports.gd")

const Tuning = preload("res://sim/tuning.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const C = preload("res://sim/content.gd")
const Solver = preload("res://workshop/solver.gd")
const PublicEvidence = preload("res://workshop/public_evidence.gd")
const ReadingChallenges = preload("res://workshop/reading_challenges.gd")
const TimeModel = preload("res://workshop/chronology.gd")
const History = preload("res://workshop/live_history.gd")
const Gifts = preload("res://sim/gifts.gd")

## The poison self-doubt (off for measuring and for tests of other doubt).
static var poison_self_doubt: bool = true

## Measurement switch (on in play): the poison doubt on other people's readings (derive;
## shared Delusion doubt, Michael, Nov 22). Tests turn it off to compare.
static var poison_others_doubt: bool = true

## Measurement switch (on in play): the player's "failed gift" call as testimony (derive,
## "Poisoned, not lying", option C).
static var player_failed_gift: bool = true
## Tests and tools only: whether the Rumormonger readings a listener holds move its "am I the
## Sleepwalker?" doubt (apply_sleepwalk_doubt). On in play.
static var rumour_sleep_doubt: bool = true

## How far a listener takes the player's word that a reading was a failed gift: one witness
## as accurate as the listener's trust in the player (c), against the chance the gift was
## poisoned that night (prior): prior.c / (prior.c + (1 - prior)(1 - c)). At c = 0.5 the call
## changes nothing; below it, it never lowers a doubt (the caller takes the max).
static func witness_doubt(prior: float, c: float) -> float:
	var num: float = prior * c
	var den: float = num + (1.0 - prior) * (1.0 - c)
	return num / den if den > 1e-12 else 0.0

static func lookup(source_doubt: Dictionary, src: String, night: int = -1, kind: String = "reading") -> float:
	if src == "":
		return 0.0
	var star: float = clampf(float(source_doubt.get(src + ":*", 0.0)), 0.0, 1.0)
	if kind != "reading" or night < 0:
		return star
	return clampf(maxf(float(source_doubt.get("%s:%d" % [src, night], 0.0)), star), 0.0, 1.0)


## The listener's chance that `who` is evil, its suspicion of them (0.5 when it holds none).
static func _evil_chance(listener: Dictionary, who: String) -> float:
	return clampf(float(listener.get("suspicion", {}).get(who, 0.5)), 0.0, 1.0)

static func derive(plan: Dictionary, ledger: Dictionary = {}, seed_doubt: Dictionary = {}) -> Dictionary:
	if not plan.get("ready", false) or not plan.has("prepared"):
		var seed_dishonest: Dictionary = {}
		for sk0 in seed_doubt:
			if str(sk0).ends_with(":*"):
				seed_dishonest[sk0] = float(seed_doubt[sk0])
		return {"pre_eval": seed_doubt.duplicate(true), "full": seed_doubt.duplicate(true), "settled_sincere": {}, "honest": {}, "dishonest": seed_dishonest}
	var prepared: Dictionary = plan.prepared
	var view: Dictionary = prepared.get("view", {})
	var listener: Dictionary = prepared.get("listener", {})
	var knowledge: Dictionary = listener.get("knowledge", {})
	var self_id: String = str(listener.get("id", ""))
	var cards: Array = view.get("cards", [])
	var input_snap: Dictionary = plan.get("input", {})
	var pub_events: Array = input_snap.get("public_events", [])
	var all_ids: Array = view.get("people", []).map(func(p): return str(p.get("id", "")))
	var owned_map: Dictionary = plan.get("owned", {})
	var owners_by_card: Dictionary = plan.get("owners", {})

	var settled_sincere: Dictionary = {}
	if self_id != "":
		settled_sincere[self_id] = true
	var public_good: Array = PublicEvidence.known_good(pub_events, all_ids)
	var has_curse: bool = view.get("chronology", {}).has("curse")
	var curse_active: bool = false
	if has_curse:
		var curse: Dictionary = view.chronology.curse
		curse_active = TimeModel.tick(input_snap.get("now", {"day": 1, "phase": "morning"})) < int(curse.get("until", 0))
		var proofs: Array = PublicEvidence.martyr_receipts(pub_events, all_ids)
		public_good = public_good.filter(func(person): return not curse_active or person not in curse.get("yes_voters", []) or proofs.any(func(proof): return person in proof.subjects and TimeModel.tick(proof.observed_at) >= int(curse.get("from", 0))))
	for pg in public_good:
		settled_sincere[str(pg)] = true
	if not has_curse:
		for dv in PublicEvidence.demon_victims(pub_events, all_ids):
			settled_sincere[str(dv)] = true

	var pre_eval: Dictionary = seed_doubt.duplicate(true)
	# Doubt that a teller is dishonest, on all its nights ("src:*"), kept apart from honest
	# error: the share of pre_eval/full that a caught lie, a proved-evil soul or a lying
	# argument put there (seeded doubt is the game's own caught lies, credibility.gd). An
	# unnamed account its teller passes on falls only with this (SharedLedger, #607).
	var dishonest: Dictionary = {}
	for sk in seed_doubt:
		if str(sk).ends_with(":*"):
			dishonest[sk] = float(seed_doubt[sk])
	var flag_dishonest := func(key: String, value: float) -> void:
		if key.ends_with(":*"):
			dishonest[key] = maxf(float(dishonest.get(key, 0.0)), clampf(value, 0.0, 1.0))
	# Honest-error doubt only, by "src:night" or "src:*": a reading the listener thinks was
	# wrong though its teller was sincere (a poisoned Night Watch, a misled or unreliable
	# argument). Caught lies and lying arguments stay out, and so do reading challenges: under
	# the connections model a challenge acts only inside its own case. CaseEval._doubted_role_fits
	# reads it (through reading_doubt).
	var honest: Dictionary = {}
	var proven_revenants: Dictionary = {}
	var curse_exec: String = str(view.get("chronology", {}).get("curse", {}).get("executed", ""))
	if curse_exec != "":
		proven_revenants[curse_exec] = true
		pre_eval[curse_exec + ":*"] = 1.0
		flag_dishonest.call(curse_exec + ":*", 1.0)
	for ev in pub_events:
		if str(ev.get("kind", "")) == "curse":
			for subj in ev.get("subjects", []):
				var sid: String = str(subj)
				if sid != "":
					proven_revenants[sid] = true
					pre_eval[sid + ":*"] = 1.0
					flag_dishonest.call(sid + ":*", 1.0)

	var own_role: String = str(knowledge.get("own_role", ""))
	var own_outings: Dictionary = knowledge.get("own_outings", {})
	var own_saw: Dictionary = {}
	for card in cards:
		if card.get("quoted", false):
			continue
		var ck: String = str(card.get("kind", ""))
		if ck == "sighting" and str(card.get("source", "")) == self_id:
			var c_owners: Array = owners_by_card.get(str(card.get("id", "")), ["learned"])
			if "learned" in c_owners:
				var sn: int = int(card.get("night", card.get("observed_at", {}).get("day", -1)))
				if sn >= 0:
					for who in card.get("subjects", [card.get("subject", "")]):
						if str(who) != "":
							own_saw["%s:%d" % [str(who), sn]] = true

	# Pass 1: direct caught lies (own role clash, false sighting of listener, impossible Revenant Gravedigger).
	for card in cards:
		if card.get("quoted", false):
			continue
		var csrc: String = str(card.get("source", ""))
		var ckind: String = str(card.get("kind", ""))
		var crole: String = str(card.get("role", ""))
		var cnight: int = int(card.get("night", card.get("observed_at", {}).get("day", -1)))
		if csrc == "" or csrc in ["player", "evidence", "town"]:
			continue
		if csrc == self_id:
			if ckind == "report" and crole in ["gravedigger", "executor"] and card.get("data", {}).has("role"):
				var ex_self: String = str(card.get("data", {}).get("executed" if crole == "gravedigger" else "target", ""))
				var role_self: String = str(card.get("data", {}).get("role", ""))
				var obs_day_self: int = int(card.get("observed_at", {}).get("day", cnight))
				var self_missing_exec: bool = view.has("timeline") and (not History.executed(view, ex_self, cnight) if crole == "gravedigger" else not History.died_before_morning(view, ex_self, obs_day_self))
				if not self_missing_exec and ex_self != "" and C.ROLES.has(role_self):
					if C.ROLES[role_self]["align"] == "evil":
						pre_eval[ex_self + ":*"] = 1.0
						flag_dishonest.call(ex_self + ":*", 1.0)
					elif not proven_revenants.has(ex_self):
						settled_sincere[ex_self] = true
			continue
		# An unnamed account of the listener's gift (testimony_only: someone else's reading
		# passed on, its source hidden) is no claim to hold the gift, so no lie (Nov 28).
		if own_role != "" and ckind in ["claim", "report"] and crole == own_role and not settled_sincere.has(csrc) and not card.get("testimony_only", false):
			pre_eval[csrc + ":*"] = 1.0
			flag_dishonest.call(csrc + ":*", 1.0)
		if ckind == "report" and crole == "nightwatch" and self_id != "" and self_id in card.get("data", {}).get("seen", []):
			var nd_key: String = str(cnight)
			if own_outings.has(nd_key) and not bool(own_outings[nd_key]) and not settled_sincere.has(csrc) and list_broken_chance(view, listener, card) <= 0.0:
				# A Night Watch list can be wrong without a lie (a poisoned watch): that night's
				# report is void, and the source is doubted in general, not written off. Only
				# where the list can't be weighed as sound or broken as a whole (a script with
				# neither Poisoner nor Delusional): otherwise the movement model mixes the two
				# (LiveActivity._list_mix) and the kept list counts against its watcher by fit.
				# With a Changeling on the script the watch may have seen the face it wore (Codex on
				# #780): the void and the doubt hold only in the share of worlds where it didn't.
				var nw_real: float = 1.0 - preload("res://workshop/live_activity_profiles.gd").view_face_chance(view, cnight, self_id)
				var nw_key: String = "%s:%d" % [csrc, cnight]
				pre_eval[nw_key] = maxf(float(pre_eval.get(nw_key, 0.0)), nw_real)
				honest[nw_key] = maxf(float(honest.get(nw_key, 0.0)), nw_real)
				pre_eval[csrc + ":*"] = maxf(float(pre_eval.get(csrc + ":*", 0.0)), Tuning.Workshop.DOUBT_FALSE_NW_GENERAL * nw_real)
				flag_dishonest.call(csrc + ":*", Tuning.Workshop.DOUBT_FALSE_NW_GENERAL * nw_real)
		if ckind == "report" and crole in ["gravedigger", "executor"] and card.get("data", {}).has("role"):
			var ex_id: String = str(card.get("data", {}).get("executed" if crole == "gravedigger" else "target", ""))
			var ex_role: String = str(card.get("data", {}).get("role", ""))
			var obs_day_e: int = int(card.get("observed_at", {}).get("day", cnight))
			var missing_exec: bool = view.has("timeline") and (not History.executed(view, ex_id, cnight) if crole == "gravedigger" else not History.died_before_morning(view, ex_id, obs_day_e))
			if (missing_exec or (proven_revenants.has(ex_id) and ex_role != "revenant")) and not settled_sincere.has(csrc):
				pre_eval[csrc + ":*"] = 1.0
				flag_dishonest.call(csrc + ":*", 1.0)
		if ckind == "alibi" and cnight >= 0:
			for subj in card.get("subjects", [card.get("subject", "")]):
				var s_id: String = str(subj)
				if s_id != "" and own_saw.has("%s:%d" % [s_id, cnight]) and not settled_sincere.has(s_id):
					# (The Sleepwalker's "I've been known to sleepwalk" excuse retired with the
					# burdens rework, docs/design/burdens.md.)
					var d_night: float = Tuning.Workshop.DOUBT_CAUGHT_ALIBI_NIGHT
					var d_general: float = Tuning.Workshop.DOUBT_CAUGHT_ALIBI_GENERAL
					if card.get("excuse_contradicted", false):
						# The excuse for this lie was contradicted (LiveAssessment._mark_excuses): a
						# second caught lie, at CONTRADICTED_EXCUSE_WEIGHT of the first (Michael, Nov 19).
						var w2: float = Tuning.Workshop.CONTRADICTED_EXCUSE_WEIGHT
						d_night = 1.0 - (1.0 - d_night) * (1.0 - w2 * Tuning.Workshop.DOUBT_CAUGHT_ALIBI_NIGHT)
						d_general = 1.0 - (1.0 - d_general) * (1.0 - w2 * Tuning.Workshop.DOUBT_CAUGHT_ALIBI_GENERAL)
					# My own glimpse may have been the Changeling in their face (Codex on #780): the
					# caught lie holds only in the share of worlds where it wasn't.
					var a_real: float = 1.0 - preload("res://workshop/live_activity_profiles.gd").view_face_chance(view, cnight, s_id)
					d_night *= a_real
					d_general *= a_real
					var nk_a: String = "%s:%d" % [s_id, cnight]
					pre_eval[nk_a] = maxf(float(pre_eval.get(nk_a, 0.0)), d_night)
					pre_eval[s_id + ":*"] = maxf(float(pre_eval.get(s_id + ":*", 0.0)), d_general)
					flag_dishonest.call(s_id + ":*", d_general)

	# A teller's own word that its gift may have been turned (BACKLOG "Saying 'my gift may
	# have been turned'", Michael, Nov 17-18), before pass 2 so a retracted Gravedigger reading
	# proves only as much as it is still credited (Codex on #245).
	var gift_doubt: Dictionary = _gift_self_doubt(pub_events, self_id, listener.get("suspicion", {}))
	# The player's "failed gift" calls (option C, _player_failed_gift) go in at the same points,
	# before the Gravedigger proofs and again after the sincere-teller pass, so a verdict called
	# poisoned doesn't keep proving at full strength (Codex on #270).
	var failed_gift: Dictionary = _player_failed_gift(view, listener, cards, self_id)
	for fg_key in failed_gift:
		gift_doubt[fg_key] = maxf(float(gift_doubt.get(fg_key, 0.0)), float(failed_gift[fg_key]))
	for sd_key in gift_doubt:
		pre_eval[sd_key] = maxf(float(pre_eval.get(sd_key, 0.0)), float(gift_doubt[sd_key]))
		honest[sd_key] = maxf(float(honest.get(sd_key, 0.0)), float(gift_doubt[sd_key]))

	# Pass 2: Gravedigger execution proofs from non-discredited other sources.
	var npc_trust: Dictionary = listener.get("npc_trust", {})
	for card in cards:
		var grole: String = str(card.get("role", ""))
		if card.get("quoted", false) or str(card.get("kind", "")) != "report" or grole not in ["gravedigger", "executor"] or not card.get("data", {}).has("role"):
			continue
		var gsrc: String = str(card.get("source", ""))
		if gsrc in ["", self_id, "player", "evidence", "town"]:
			continue
		if float(pre_eval.get(gsrc + ":*", 0.0)) >= Tuning.Workshop.DOUBT_GD_MAX_SOURCE_DOUBT:
			continue
		var ex2: String = str(card.get("data", {}).get("executed" if grole == "gravedigger" else "target", ""))
		var role2: String = str(card.get("data", {}).get("role", ""))
		if ex2 == "" or not C.ROLES.has(role2) or proven_revenants.has(ex2):
			continue
		# A reading the listener already doubts (misled that night, or the source in
		# general) proves only as much as they still credit it.
		var g_night: int = int(card.get("night", card.get("observed_at", {}).get("day", -1)))
		var g_doubt: float = maxf(float(pre_eval.get(gsrc + ":*", 0.0)), float(pre_eval.get("%s:%d" % [gsrc, g_night], 0.0)))
		g_doubt = maxf(g_doubt, _arg_doubt(ledger, owned_map, gsrc, g_night))
		var g_trust: float = clampf(float(npc_trust.get(gsrc, 0.5)), 0.0, 1.0) * (1.0 - clampf(g_doubt, 0.0, 1.0))
		if C.ROLES[role2]["align"] == "evil" and g_trust >= Tuning.Workshop.DOUBT_GD_EVIL_TRUST_MIN:
			pre_eval[ex2 + ":*"] = maxf(float(pre_eval.get(ex2 + ":*", 0.0)), clampf(Tuning.Workshop.DOUBT_GD_EVIL_SCALE * g_trust, 0.0, 0.95))
			flag_dishonest.call(ex2 + ":*", clampf(Tuning.Workshop.DOUBT_GD_EVIL_SCALE * g_trust, 0.0, 0.95))
		elif C.ROLES[role2]["align"] == "good" and g_trust >= Tuning.Workshop.DOUBT_GD_GOOD_TRUST_MIN:
			settled_sincere[ex2] = true

	# Pass 3: Unowned template deduction metadata (`meta.conclusion` + `weight`; never `effects`).
	for eid in ledger:
		if owned_map.has(eid):
			continue
		var entry: Dictionary = ledger[eid]
		var wgt: float = clampf(float(entry.get("weight", 0.0)), 0.0, 1.0)
		if wgt <= 0.01:
			continue
		var meta: Dictionary = entry.get("meta", {})
		if str(meta.get("kind", "")) != "arg" or not (meta.get("conclusion") is Dictionary):
			continue
		var conc: Dictionary = meta.conclusion
		var ctype: String = str(conc.get("type", ""))
		var ca: String = str(conc.get("a", ""))
		if ca == "":
			continue
		if ctype in ["misled", "unreliable"]:
			var cn: int = int(conc.get("night", -1))
			var k_arg: String = "%s:%s" % [ca, str(cn) if cn >= 0 else "*"]
			var d_val: float = (Tuning.Workshop.DOUBT_ARG_MISLED_SCALE if ctype == "misled" else Tuning.Workshop.DOUBT_ARG_UNRELIABLE_SCALE) * wgt
			pre_eval[k_arg] = minf(maxf(float(pre_eval.get(k_arg, 0.0)), d_val), Tuning.Workshop.DOUBT_ARG_CAP)
			honest[k_arg] = minf(maxf(float(honest.get(k_arg, 0.0)), d_val), Tuning.Workshop.DOUBT_ARG_CAP)
		elif ctype == "lied" and not settled_sincere.has(ca):
			var cn2: int = int(conc.get("night", -1))
			var k_lied: String = "%s:%s" % [ca, str(cn2) if cn2 >= 0 else "*"]
			pre_eval[k_lied] = minf(maxf(float(pre_eval.get(k_lied, 0.0)), Tuning.Workshop.DOUBT_ARG_UNRELIABLE_SCALE * wgt), Tuning.Workshop.DOUBT_ARG_CAP)
			flag_dishonest.call(k_lied, minf(Tuning.Workshop.DOUBT_ARG_UNRELIABLE_SCALE * wgt, Tuning.Workshop.DOUBT_ARG_CAP))
		# An argued "X carries a hidden burden: Delusional" reaches the listener as the player's
		# word (SharedLedger's word:secret card) and the judge's Delusional worlds do the rest; the
		# Pass 3 odds that once stood here never fired in play and were removed (Michael, Nov 27).

	for s_good in settled_sincere:
		if not seed_doubt.has(s_good + ":*"):
			pre_eval.erase(s_good + ":*")
			dishonest.erase(s_good + ":*")  # cleared with it (Codex on #607)

	# A teller's own word that its gift may have been turned, put back after the sincere-
	# teller pass on purpose: a teller known to be sincere can still have a broken gift.
	for sd_key in gift_doubt:
		pre_eval[sd_key] = maxf(float(pre_eval.get(sd_key, 0.0)), float(gift_doubt[sd_key]))
		honest[sd_key] = maxf(float(honest.get(sd_key, 0.0)), float(gift_doubt[sd_key]))

	# "Is my gift Delusional?" is no longer a per-night doubt here (shared Delusion doubt,
	# Michael, Nov 22): it's one hypothesis for all the listener's readings, its worlds as the
	# world's Delusional holder, weighted to Tuning.Workshop.OWN_DELUSION_PRIOR before any
	# evidence (CaseEval._own_counts), where its readings say anything. So agreement among its
	# readings, and with the town, lowers it for every night at once, and clashes raise it.

	# "Was my reading poisoned?" (Michael, Nov 17-18, with Quill). With a Poisoner possible, each
	# of the listener's own readings carries the chance that a Poisoner picked it that night
	# (ReadingChallenges.poison_chance: zero with no Poisoner on the script or one known dead)
	# as an honest doubt. Only the prior: the judge then weighs the reading as genuine or
	# broken by how well each fits the rest, so a reading that fits shrugs it off and one that
	# fights everything else gives way, more so against a trusted teller. Honest, so it reaches
	# the role check and the readings' weight, never a charge of lying. The Delusional
	# hypothesis sits in the world domain instead (above), so this is the poison alone.
	if poison_self_doubt and self_id != "" and ReadingChallenges.poisoner_possible(view):
		# A reading can't vouch for its own gift: poison_chance takes an own Gravedigger
		# reading's role as known, so a poisoned one naming a hanged good person as the
		# Poisoner would rule poison out for itself. That reading's own doubt is asked without
		# it (Codex on #232). For the listener's other readings it stands: that night only one
		# person is poisoned, and later nights need the reading wrong as well, about as
		# unlikely as the poisoning itself, so believing one's own reading is near enough
		# (Quill, Nov 18).
		var own_ids: Array = listener.get("knowledge", {}).get("own_reports", [])
		for c in cards:
			if c.get("quoted", false):
				continue
			var k_night: int = -1
			var p_night: int = -1
			if str(c.get("relay_source", "")) == self_id:
				# The listener's own Medium transmission: the dead person is the card's source and
				# the Medium its relay (LiveAssessment.medium_card). The gift works at night, so
				# the poison night is the night it heard them, keyed as the relay's reliability is
				# (Codex on #232).
				k_night = int(c.get("relay_observed_at", {}).get("day", -1))
				p_night = k_night
			elif str(c.get("kind", "")) == "report" and str(c.get("source", "")) == self_id and not c.has("relay_source"):
				k_night = int(c.get("observed_at", {}).get("day", c.get("night", -1)))
				# The night a Poisoner would have acted: a night reading's own, or for any reading
				# by day (a Martyr's or Sexton's evening one too, whose card carries the coming
				# night) the night before, whose poison still holds (Codex on #232). An Augur learns
				# its day that night, so that night's (Michael, Dec 23; History.poison_night).
				p_night = preload("res://workshop/live_history.gd").poison_night(c, k_night)
			if k_night < 0:
				continue
			# A Registrar's night-0 register can't be poisoned, only made wrong by Delusional
			# (sim/roles/registrar.gd: a blind first-night poison must not brick every later
			# check). It keeps any Delusional doubt (Codex on #232).
			if str(c.get("role", "")) == "registrar" and k_night == 0 and not c.has("relay_source"):
				continue
			var asker: Dictionary = listener
			if str(c.get("role", "")) == "gravedigger" and str(c.get("id", "")) in own_ids:
				asker = listener.duplicate(false)
				var k_without: Dictionary = listener.get("knowledge", {}).duplicate(false)
				k_without["own_reports"] = own_ids.filter(func(id): return str(id) != str(c.id))
				asker["knowledge"] = k_without
			var pi: float = ReadingChallenges.poison_chance(view, asker, p_night)
			if pi <= 0.0:
				continue
			var k_p: String = "%s:%d" % [self_id, k_night]
			pre_eval[k_p] = maxf(float(pre_eval.get(k_p, 0.0)), pi)
			honest[k_p] = maxf(float(honest.get(k_p, 0.0)), pi)

	# "Was their reading poisoned?" (shared Delusion doubt, Michael, Nov 22): another person's
	# gift reading carries the same per-night chance that a Poisoner picked them that night
	# (ReadingChallenges.poison_chance with them as the reader, so an outing near their home
	# counts), as an honest doubt: broken, never lying. Keyed by teller and night like any
	# other reading's doubt. A Night Watch list or a mixable count already weighs its poison
	# whole (_list_broken_base, count_broken_chance), a relayed card is the relay's business,
	# and a Registrar's night-0 register can't be poisoned (above).
	if poison_self_doubt and poison_others_doubt and ReadingChallenges.poisoner_possible(view):
		for c in cards:
			if c.get("quoted", false) or c.get("duty_only", false) or c.has("relay_source") or str(c.get("kind", "")) != "report":
				continue
			var o_src: String = str(c.get("source", ""))
			if o_src == "" or o_src == self_id or o_src in ["player", "evidence", "town"]:
				continue
			if str(c.get("role", "")) in WatchReports.ROLES or count_mixable(view, listener, c):
				continue
			var o_night: int = int(c.get("observed_at", {}).get("day", c.get("night", -1)))
			if o_night < 0 or (str(c.get("role", "")) == "registrar" and o_night == 0):
				continue
			var o_pnight: int = preload("res://workshop/live_history.gd").poison_night(c, o_night)
			var o_pi: float = ReadingChallenges.poison_chance(view, listener, o_pnight, o_src)
			if o_pi <= 0.0:
				continue
			var k_o: String = "%s:%d" % [o_src, o_night]
			pre_eval[k_o] = maxf(float(pre_eval.get(k_o, 0.0)), o_pi)
			honest[k_o] = maxf(float(honest.get(k_o, 0.0)), o_pi)

	var full_doubt: Dictionary = pre_eval.duplicate(true)
	var rc_case: Dictionary = prepared.get("case", {})
	if not rc_case.get("reading_challenges", {}).is_empty():
		var challenged: Dictionary = ReadingChallenges.assess(view, rc_case, listener, cards)
		for r in challenged.get("results", []):
			var r_cid: String = str(r.get("card", ""))
			var r_card: Dictionary = Solver.card_by_id(view, r_cid)
			var r_src: String = str(r.get("source", ""))
			# A challenge names its own night: a relay's passing-on is the Medium's night.
			var r_night: int = int(r.get("night", r_card.get("night", r_card.get("observed_at", {}).get("day", -1))))
			var mult: float = float(r.get("multiplier", 1.0))
			if r_src != "" and r_night >= 0 and mult < 1.0:
				var nk_rc: String = "%s:%d" % [r_src, r_night]
				full_doubt[nk_rc] = maxf(float(full_doubt.get(nk_rc, 0.0)), clampf(1.0 - mult, 0.0, 0.95))
			if str(r.get("mode", "")) == "lying" and float(r.get("agreement", 0.0)) >= Tuning.Workshop.DOUBT_CHALLENGE_LYING_MIN_AGR and r_src != "" and not settled_sincere.has(r_src):
				var agr: float = float(r.get("agreement", 0.0))
				var src_pen: float = clampf(1.0 - float(challenged.get("sources", {}).get(r_src, 1.0)), 0.0, 1.0)
				if agr >= Tuning.Workshop.DOUBT_CHALLENGE_STRONG_AGR:
					src_pen = maxf(src_pen, clampf(agr, 0.0, 0.95))
				full_doubt[r_src + ":*"] = maxf(float(full_doubt.get(r_src + ":*", 0.0)), src_pen)
				flag_dishonest.call(r_src + ":*", src_pen)

	return {"pre_eval": pre_eval, "full": full_doubt, "settled_sincere": settled_sincere, "honest": honest, "dishonest": dishonest}


## Honest doubt from public `self_doubt` events, "teller:*": a teller who said its gift may
## have been turned, at an unreliable argument's scale, as far as the listener believes it
## (1 - its suspicion of the teller). The listener's own line is its own business.
static func _gift_self_doubt(pub_events: Array, self_id: String, susp_map: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for ev in pub_events:
		if str(ev.get("kind", "")) != "self_doubt":
			continue
		var t_id: String = str(ev.get("by", ""))
		if t_id == "" or t_id == self_id:
			continue
		var believe: float = clampf(1.0 - float(susp_map.get(t_id, 0.0)), 0.0, 1.0)
		var sd_val: float = minf(Tuning.Workshop.DOUBT_ARG_UNRELIABLE_SCALE * believe, Tuning.Workshop.DOUBT_ARG_CAP)
		if sd_val > 0.0:
			out[t_id + ":*"] = maxf(float(out.get(t_id + ":*", 0.0)), sd_val)
	return out


## Night or general doubt about `src` from unowned template arguments (the same values
## pass 3 writes), so pass 2 can weigh a Gravedigger proof the listener already doubts.
static func _arg_doubt(ledger: Dictionary, owned_map: Dictionary, src: String, night: int) -> float:
	var out: float = 0.0
	for eid in ledger:
		if owned_map.has(eid):
			continue
		var entry: Dictionary = ledger[eid]
		var wgt: float = clampf(float(entry.get("weight", 0.0)), 0.0, 1.0)
		var meta: Dictionary = entry.get("meta", {})
		if wgt <= 0.01 or str(meta.get("kind", "")) != "arg" or not (meta.get("conclusion") is Dictionary):
			continue
		var conc: Dictionary = meta.conclusion
		if str(conc.get("a", "")) != src:
			continue
		var cn: int = int(conc.get("night", -1))
		if cn >= 0 and cn != night:
			continue
		match str(conc.get("type", "")):
			"misled":
				out = maxf(out, minf(0.8 * wgt, 0.9))
			"unreliable", "lied":
				out = maxf(out, minf(0.5 * wgt, 0.9))
	return out


## The listener's honest doubt about its own readings, by night: {night: doubt}, from the
## honest map's "<self>:<night>" keys (the poison self-doubt, Connections._poison_doubt, and
## the Delusional self-doubt). A self key "<self>:*" counts as night -1.
static func own_doubt(self_id: String, honest: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	if self_id == "":
		return out
	for k in honest:
		var key: String = str(k)
		if not key.begins_with(self_id + ":"):
			continue
		var rest: String = key.substr(self_id.length() + 1)
		var night: int = -1 if rest == "*" else int(rest)
		out[night] = maxf(float(out.get(night, 0.0)), float(honest[k]))
	return out


## An NPC's current doubt about each night of its own readings ({night: doubt}), as its last
## applied refresh left it: the judge's chance that night's own reading was wrong, from its
## clash with everything else the NPC holds, starting from the poison and Delusional prior
## (OwnGiftDoubt.posterior; Michael, Nov 19). For dialogue ("something seems off about my
## readings") and tools. A night whose readings the judge can't check has no entry.
static func self_doubt(n) -> Dictionary:
	# Loaded here, not preloaded: OwnGiftDoubt asks CaseEval, which preloads this script.
	return load("res://workshop/own_gift_doubt.gd").of(n)

## The prior the judge starts from: the poison and Delusional self-doubt alone, by night
## (own_doubt of the honest doubt SourceDoubt.derive gives the NPC's own readings).
static func self_doubt_prior(n) -> Dictionary:
	return n.workshop_state.get("self_doubt_prior", {}).duplicate()

## The nights, earliest first, on which the NPC doubts its own gift: its self_doubt at or above
## Tuning.Workshop.SELF_DOUBT_TRIGGER (Michael, Nov 19).
static func doubts_own_gift(n) -> Array:
	var d: Dictionary = self_doubt(n)
	var out: Array = d.keys().filter(func(k): return float(d[k]) >= Tuning.Workshop.SELF_DOUBT_TRIGGER)
	out.sort()
	return out

## Whether the deal's placement rules (ScriptDef.PLACEMENT_RULES) let a holder of `role`
## carry `secret`: a Chronicler or Rumormonger never holds the Delusional secret, so knowing
## its own gift rules out doubting itself that way. An unknown role could hold it.
## Diagnostics: off, every Night Watch list is scored name by name again, and one that
## wrongly names the listener is set aside and its night void (tests and tools only).
static var list_mix_enabled: bool = true

## The chance another's Night Watch list was broken that night, as a whole (BACKLOG "A Night
## Watch list that wrongly names the listener", Michael, Nov 18): the watcher's poison and
## Delusional priors, as independent ways the gift can fail, 1 - (1 - poison)(1 - delusional).
## No new number: the poison chance (ReadingChallenges.poison_chance, read with the night's
## outings) and the Delusional prior the listener applies to its own gift. Zero for the
## listener's own list, a quoted or duty-only card, a script with neither secret, or a view
## the live movement model doesn't read (`live_activity` off: the Workshop sandbox, whose
## movement factors never mix the list, so a kept list would be scored name by name and
## clear its watcher); there a list that wrongly names the listener stays set aside, and its
## night void, as before.
## At most this many lists in a view are mixed (the latest nights first): the movement
## factor is built once for every subset of them left out. A list beyond them gets no broken
## chance, so it keeps the old fallback (set aside and its night void when it wrongly names
## the listener) rather than being scored name by name (Codex on #273).
const LIST_MIX_MAX = 2

static func list_broken_chance(view: Dictionary, listener: Dictionary, card: Dictionary) -> float:
	var b: float = _list_broken_base(view, listener, card)
	if b <= 0.0:
		return 0.0
	return b if _mix_selected(view, listener, card) else 0.0

## Whether a Night Watch list is among the LIST_MIX_MAX mixed lists of the view (latest
## nights first). Counts take only the slots the lists leave, chosen among the judged cards
## (CaseEval._list_broken), so a town with both roles mixes no more subsets than before
## (Lantern, Nov 19) and the choice depends only on what's judged (the connections cache).
static func _mix_selected(view: Dictionary, listener: Dictionary, card: Dictionary) -> bool:
	var mixable: Array = view.get("cards", []).filter(func(c): return str(c.get("role", "")) == "nightwatch" and _list_broken_base(view, listener, c) > 0.0)
	mixable.sort_custom(func(a, b2): return int(a.get("night", -1)) > int(b2.get("night", -1)) or (int(a.get("night", -1)) == int(b2.get("night", -1)) and str(a.get("id", "")) < str(b2.get("id", ""))))
	var keep: Array = mixable.slice(0, LIST_MIX_MAX).map(func(c): return str(c.get("id", "")))
	if not view.get("cards", []).any(func(c): return str(c.get("id", "")) == str(card.get("id", ""))):
		return true
	return str(card.get("id", "")) in keep

## A Lamplighter's count mixed as sound or broken as a whole (Michael, Nov 19, the Lamplighter
## fix (b), step 1): another's count card, in a view the live movement model reads. It's mixed
## even with no broken chance, because in a world where its teller is evil it says nothing.
static func count_mixable(view: Dictionary, listener: Dictionary, card: Dictionary) -> bool:
	if not list_mix_enabled or not view.get("live_activity", false) or str(card.get("kind", "")) != "report" or str(card.get("role", "")) != "lamplighter" \
		or card.get("quoted", false) or card.get("duty_only", false) or not card.get("data", {}).has("count"):
		return false
	var src: String = str(card.get("source", ""))
	var me: String = str(listener.get("id", listener.get("knowledge", {}).get("self", "")))
	return src != "" and src != me and src not in ["player", "evidence", "town"]

## The chance a mixable count was broken that night: as a list's (_list_broken_base), for the
## Lamplighter's gift; -1 for a count that isn't mixable. The cap is CaseEval._list_broken's.
static func count_broken_chance(view: Dictionary, listener: Dictionary, card: Dictionary) -> float:
	if not count_mixable(view, listener, card):
		return -1.0
	var night: int = int(card.get("night", card.get("observed_at", {}).get("day", -1)))
	var src: String = str(card.get("source", ""))
	var poison: float = ReadingChallenges.poison_chance(view, listener, night, src)
	var delusional: float = _deal_delusion(view, src) if could_hold_secret("lamplighter", "delusional") else 0.0
	return 1.0 - (1.0 - poison) * (1.0 - delusional)

## The error a Night Watch list or Monitor report carries into the movement model where nothing
## mixes it whole: its watcher's poison chance that night, and for another's list the Delusional
## prior too (the judge weighs a Delusional Monitor, or the listener itself, world by world). With
## the flat 8% gone (Michael, Dec 21: a list's doubt comes only from its watcher's poison and
## Delusional chance), a list past the mixing cap, the listener's own, or a Monitor's report would
## otherwise carry none. 0 for a mixed list or any other card.
static func unmixed_error(view: Dictionary, listener: Dictionary, card: Dictionary) -> float:
	if not view.get("live_activity", false) or str(card.get("kind", "")) != "report" or card.get("quoted", false) or card.get("duty_only", false):
		return 0.0
	var role: String = str(card.get("role", ""))
	var src: String = str(card.get("source", ""))
	# On a script with a Maniac, whether a Sexton's bell worked and a Gravedigger read true bear on who did the killing
	# (Maniac.doubted; review of #1450). A Delusional one is weighed town by town there.
	if Maniac.doubted(view, card):
		var on: int = int(card.get("data", {}).get("night", card.get("night", -1))) if role == "sexton" else int(card.get("night", card.get("observed_at", {}).get("day", -1)))
		return maxf(ReadingChallenges.poison_chance(view, listener, on, "" if src == str(listener.get("id", "")) else src), _argued_doubt(listener, card))
	if not role in ["nightwatch", "wakeman", "monitor"] or src in ["", "player", "evidence", "town"] or list_broken_chance(view, listener, card) > 0.0:
		return 0.0
	var me: String = str(listener.get("id", listener.get("knowledge", {}).get("self", "")))
	if role == "nightwatch" and src != me:
		return _list_broken_base(view, listener, card)
	# A broken Wakeman's reading isn't empty: it's wrong about the one person it names SEER_BROKEN_WRONG of the time,
	# and true the rest (sim/roles/wakeman.gd; Michael, Dec 24). So that share of the chance it's broken is the chance
	# it's wrong, its own reader's and an argued one included: nothing to mix as a whole.
	var wrong: float = Tuning.Storyteller.SEER_BROKEN_WRONG if role == "wakeman" else 1.0
	if role == "wakeman" and src != me:
		return wrong * _watch_broken(view, listener, card, src)
	var night: int = int(card.get("night", card.get("observed_at", {}).get("day", -1)))
	return wrong * maxf(ReadingChallenges.poison_chance(view, listener, night, "" if src == me else src), _argued_doubt(listener, card))

static func _list_broken_base(view: Dictionary, listener: Dictionary, card: Dictionary) -> float:
	if not list_mix_enabled or not view.get("live_activity", false) or str(card.get("kind", "")) != "report" or str(card.get("role", "")) != "nightwatch" or card.get("quoted", false) or card.get("duty_only", false):
		return 0.0
	var src: String = str(card.get("source", ""))
	var me: String = str(listener.get("id", listener.get("knowledge", {}).get("self", "")))
	if src == "" or src == me or src in ["player", "evidence", "town"]:
		return 0.0
	return _watch_broken(view, listener, card, src)


## The chance another watcher's gift was broken that night: poison, Delusion, or what the listener was persuaded of.
static func _watch_broken(view: Dictionary, listener: Dictionary, card: Dictionary, src: String) -> float:
	var night: int = int(card.get("night", card.get("observed_at", {}).get("day", -1)))
	var poison: float = ReadingChallenges.poison_chance(view, listener, night, src)
	var delusional: float = _deal_delusion(view, src) if could_hold_secret(str(card.get("role", "")), "delusional") else 0.0
	return maxf(1.0 - (1.0 - poison) * (1.0 - delusional), _argued_doubt(listener, card))

## How sure the listener is, from arguments it took to heart ("their gift was turned that night"),
## that this reading's gift failed: its honest doubt of the reading (SharedLedger._doubt_adjusted),
## without how the reading reached it (CaseEval._with_reading_doubt keeps the two apart as
## "gift_doubt"). Without it a listener persuaded that a watcher was poisoned kept believing the
## list; the flat 8% had hidden that (Dec 22; test_beliefs).
static func _argued_doubt(listener: Dictionary, card: Dictionary) -> float:
	return clampf(float(listener.get("gift_doubt", listener.get("reading_doubt", {})).get(card.get("id", ""), 0.0)), 0.0, 1.0)

## Another reader's chance of being the Delusional by the deal alone (RoleConstraints._deal_share,
## over the worlds the listener's own-burden knowledge allows): the shared Delusion doubt's prior
## for anyone but the listener (Michael, Nov 22). 0 with the secret off the script.
static func _deal_delusion(view: Dictionary, src: String) -> float:
	if not "delusional" in view.get("world_options", {}).get("modifiers", []):
		return 0.0
	var who: int = Solver.person_index(view, src)
	if who < 0:
		return 0.0
	return preload("res://workshop/role_constraints.gd")._deal_share(view, who, "delusional")

## A lie about me that I know is false (docs/design/lied_about_me.md, part 1; Michael, Nov 30).
## The share of an honest explanation for `card`'s claim about `self_id`, given what `self_id`
## knows of its own night (view.own_home: the nights it spent at home), in [0, 1], or -1 when
## the claim isn't provable false from its own knowledge:
##   - a sighting of `self_id` out on a night it knows it was home (anyone's, a Lamplighter's or
##     a Warden's too): the Confessor's summons that night (LiveActivityBase.summon_share: the
##     summoned walks and sincerely believes it stayed home), 0 without a Confessor;
##   - a Night Watch list naming `self_id` on such a night: the summons, or the list's gift
##     broken that night (poison, or the teller's Delusion on the script);
##   - a sighting of `self_id` by someone whose own Confessor reading says it called `self_id` that
##     night, -1: the sighting is that summons, true or made up (playtest 84166; Lantern, Dec 22);
##   - anything else, -1: a Lamplighter's count names no one, a Monitor names a role, a
##     Confessor's summons is exactly that, and a reading about `self_id`'s alignment or role
##     is weighed by the role constraints. So are claims it can't pin on their teller: quoted,
##     inferred, anonymous, or relayed (relay_source: a Medium may have forged a dead witness's word).
## `listener` (optional) sharpens the poison chance with what the listener knows of the roles.
## Shared by the judge (knowledge.evil, SharedLedger) and behaviour (trust, rebuttals).
static func innocent_share_of_claim(view: Dictionary, card: Dictionary, self_id: String, listener: Dictionary = {}) -> float:
	if self_id == "" or card.get("quoted", false) or card.get("inferred", false) or card.get("testimony_only", false):
		return -1.0
	# The relayed copy (a Medium's word for the dead) carries relay_source; a direct copy carries
	# route_origin only because such a relay also exists, and stays the witness's own (Codex on #758).
	if card.has("relay_source"):
		return -1.0
	var src: String = str(card.get("source", ""))
	if src == "" or src == self_id or src in ["player", "evidence", "town"] or Solver.person_index(view, src) < 0:
		return -1.0
	var kind: String = str(card.get("kind", ""))
	var role: String = str(card.get("role", ""))
	var night: int = int(card.get("night", card.get("observed_at", {}).get("day", -1)))
	var named: bool = false
	var nightwatch: bool = false
	if kind == "sighting" and not card.get("duty_claim", false) and not card.get("duty_only", false):
		named = self_id in card.get("subjects", [card.get("subject", "")])
	elif WatchReports.is_watch(card) and not card.get("duty_only", false):
		named = self_id in WatchReports.seen(card)
		nightwatch = true
	if not named or night < 0:
		return -1.0
	if not nightwatch and _told_of_summons(view, src, self_id, night):
		return -1.0
	var own: Dictionary = view.get("own_home", {})
	if str(own.get("self", "")) != self_id or not own.get("nights", {}).has(str(night)):
		return -1.0
	var summon: float = clampf(preload("res://workshop/live_activity_base.gd").summon_share(view, night), 0.0, 1.0)
	var broken: float = 0.0
	if nightwatch:
		var lst: Dictionary = listener if not listener.is_empty() else {"id": self_id, "knowledge": {"self": self_id}}
		var poison: float = ReadingChallenges.poison_chance(view, lst, night, src)
		var delusional: float = _deal_delusion(view, src) if could_hold_secret(role, "delusional") else 0.0
		broken = 1.0 - (1.0 - poison) * (1.0 - delusional)
	# A Changeling's stolen face is priced by the judge itself (the movement model's face chance),
	# so the judge's own honest share for a sighting carries it (reading_false_share; Michael,
	# Dec 6: one estimate, from the rules and the listener's suspicion, no tuned rate).
	return clampf(1.0 - (1.0 - summon) * (1.0 - broken), 0.0, 1.0)

## Whether `src`'s own Confessor reading in the view says it called `self_id` out on `night`.
static func _told_of_summons(view: Dictionary, src: String, self_id: String, night: int) -> bool:
	for c in view.get("cards", []):
		if str(c.get("kind", "")) == "report" and str(c.get("role", "")) == "confessor" and str(c.get("source", "")) == src \
				and not c.get("quoted", false) and not c.has("relay_source") and c.get("data") is Dictionary \
				and str(c.data.get("target", "")) == self_id and int(c.get("night", c.get("observed_at", {}).get("day", -1))) == night:
			return true
	return false

## A reading the listener may know is false (Beadle's "readings proven false", part 2b of
## docs/design/lied_about_me.md; Michael, Dec 6): {p_false, honest_share, p_false_prior}, or {} when it can't
## be scored. Both come from the listener's own judge (its view and listener, public facts such
## as a Demon victim or a Martyr's save included), so behaviour and the judge agree:
## - p_false: the chance the reading's content is false, judged with the reading left out (it
##   can't vouch for itself). Content is checked as the role check reads it alone (content_only:
##   whoever told it, nobody registering falsely), with every gift's own rule; per world, so a
##   reading naming a specific Minion role counts as true wherever its person could hold it.
## - honest_share: once the reading is counted, the share of the listener's worlds in which its
##   teller is good: every innocent way it came to be told, the gift broken (poison, Delusion, a
##   Red Herring) or the listener's belief wrong (the person it names Marked and registering
##   evil, or evil after all). Guilt for the teller, p_false x (1 - honest_share), is then about
##   the listener's own judge of the teller once it has heard the reading.
## - p_false_prior: the same content's false chance with no evidence beyond the setup (the
##   listener knowing only itself; _blank_view), so a caller can tell a reading the evidence
##   disproves from one the base rate alone makes unlikely (Michael, Dec 6: the lift gate, #778).
##   Absent when the blank view's worlds don't line up with the view's.
## Not scored: anything but a role reading the role check weighs, a Night Watch route list
## (a sighting: innocent_share_of_claim), a relayed (a Medium may forge) or quoted copy, a card
## missing from the view, or a view without roles. `card` must be in view.cards.
static func reading_false_share(view: Dictionary, card: Dictionary, listener: Dictionary) -> Dictionary:
	if str(card.get("kind", "")) == "sighting":
		return _sighting_false_share(view, card, listener)
	if str(card.get("kind", "")) != "report" or bool(card.get("quoted", false)) or card.has("relay_source") \
			or str(card.get("role", "")) in ["", "nightwatch", "wakeman"] or not view.get("world_options", {}).get("roles", false):
		return {}
	var source: String = str(card.get("source", ""))
	var id: String = str(card.get("id", ""))
	if Solver.person_index(view, source) < 0 or not view.get("cards", []).any(func(c): return str(c.get("id", "")) == id):
		return {}
	var case_eval = load("res://workshop/case_eval.gd")
	# Without the reading: the card and any other copy of it (its teller, gift, night and
	# content, however its lists are ordered), so it can't vouch for itself.
	var without: Dictionary = view.duplicate()
	without["cards"] = view.cards.filter(func(c): return str(c.get("id", "")) != id and not _same_reading(c, card))
	var w0: PackedFloat64Array = _world_posterior(case_eval, without, listener, source)
	var w1: PackedFloat64Array = _world_posterior(case_eval, view, listener, source)
	# Content alone (_content_table): whether what the reading says holds, world by world.
	var universe: Array = Solver.universe(view)
	var table: PackedByteArray = _content_table(view, card, listener)
	if w0.size() != table.size() or w1.size() != table.size():
		return {}
	var total0: float = 0.0
	var false0: float = 0.0
	var total1: float = 0.0
	var honest1: float = 0.0
	for i in range(table.size()):
		total0 += w0[i]
		total1 += w1[i]
		if table[i] == 0:
			false0 += w0[i]
		if not Solver.position_holds(view, universe[i], source, "evil"):
			honest1 += w1[i]
	if total0 <= 0.0 or total1 <= 0.0:
		return {}
	var out: Dictionary = {"p_false": clampf(false0 / total0, 0.0, 1.0), "honest_share": clampf(honest1 / total1, 0.0, 1.0)}
	# The same content's false chance from the setup alone (Michael, Dec 6: the evidence lift for
	# a caught reading, #778): what the listener would think with nothing heard or seen.
	# Judged on the blank view throughout, its own worlds and content check, so nothing public
	# (a Revenant's curse pinning a role, a hanging a gift's rule reads) leaks into the baseline
	# (Codex on #782).
	var blank: Dictionary = _blank_view(view)
	var blank_listener: Dictionary = _blank_listener(listener)
	var wp: PackedFloat64Array = _world_posterior(case_eval, blank, blank_listener, source)
	var table_p: PackedByteArray = _content_table(blank, card, blank_listener)
	if wp.size() == table_p.size() and wp.size() > 0:
		var totalp: float = 0.0
		var falsep: float = 0.0
		for i in range(table_p.size()):
			totalp += wp[i]
			if table_p[i] == 0:
				falsep += wp[i]
		if totalp > 0.0:
			out["p_false_prior"] = clampf(falsep / totalp, 0.0, 1.0)
	return out

## Per world of Solver.universe(view), whether `card`'s content holds (1) or not (0): as the
## role check reads it alone (content_only: any teller, no gift broken, nobody registering
## falsely), so every gift's own rule counts (a Martyr's "evil" needs its target hanged, a
## Registrar's role must be on the script; Beadle, on #771), and false too where the report
## table says so (a Rumormonger's named burden; Codex on #771). A Seer's content is whether the
## Demon is in the pair, as the graded test reads it (Solver.reading_holds_table): a Red Herring
## standing for the Demon is an honest explanation for honest_share, not a true reading.
static func _content_table(view: Dictionary, card: Dictionary, listener: Dictionary) -> PackedByteArray:
	if str(card.get("role", "")) == "seer":
		# Worlds without identities have no Demon to find: unscored, not false (Beadle on #782).
		if not view.get("world_options", {}).get("identities", false):
			return PackedByteArray()
		return Solver.reading_holds_table(view, card)
	var universe: Array = Solver.universe(view)
	var content: Dictionary = card.duplicate()
	content["content_only"] = true
	# Together with the listener's own readings, taken as true: what it knows by its own gift is
	# part of what the content must fit (Michael, Dec 8: a Clerk's "one of you and B is the X" is
	# a known lie when the listener's own reading says B isn't). Its own role and public roles
	# come in through `knowledge` as before.
	var checked: Array = [content]
	var self_id: String = str(listener.get("id", listener.get("knowledge", {}).get("self", "")))
	if self_id != "" and str(card.get("source", "")) != self_id:
		for c in view.get("cards", []):
			if str(c.get("kind", "")) == "report" and str(c.get("source", "")) == self_id and not bool(c.get("quoted", false)) \
					and not c.has("relay_source") and str(c.get("role", "")) not in ["", "nightwatch", "wakeman"] and str(c.get("id", "")) != str(card.get("id", "")):
				var own: Dictionary = c.duplicate()
				own["content_only"] = true
				checked.append(own)
	var table: PackedByteArray = Solver.Roles.fits_table(view, universe, [content], listener.get("knowledge", {}), {}, Solver.Domain.live(view))
	if checked.size() > 1:
		# Only in worlds where the listener's own readings themselves fit: a broken gift of its own
		# can read the impossible (a poisoned Gravedigger naming another as the Gravedigger), and
		# that mustn't make every other teller's reading false (Codex on #883). Elsewhere the
		# content is judged alone, as before.
		var with_own: PackedByteArray = Solver.Roles.fits_table(view, universe, checked, listener.get("knowledge", {}), {}, Solver.Domain.live(view))
		var own_ok: PackedByteArray = Solver.Roles.fits_table(view, universe, checked.slice(1), listener.get("knowledge", {}), {}, Solver.Domain.live(view))
		if with_own.size() == table.size() and own_ok.size() == table.size():
			table = table.duplicate()
			for i in range(table.size()):
				if own_ok[i] != 0:
					table[i] = with_own[i]
	var reported: PackedByteArray = Solver.report_table(view, card, [], [], [], true)
	if reported.size() == table.size():
		table = table.duplicate()
		for i in range(table.size()):
			if reported[i] == 0:
				table[i] = 0
	return table

## Whether two readings' data say the same thing: equal once their unordered lists (a pair, a
## group, a Night Watch's seen list, a trio) are sorted, as Solver.semantic_key reads them.
static func same_content(a, b) -> bool:
	if not (a is Dictionary and b is Dictionary):
		return a == b
	return _sorted_lists(a) == _sorted_lists(b)

static func _sorted_lists(d: Dictionary) -> Dictionary:
	var out: Dictionary = d.duplicate(true)
	for key in ["pair", "group", "seen", "trio"]:
		if out.get(key) is Array:
			out[key].sort()
	return out

## Whether `c` is another copy of the reading `card`: the same teller, gift, night and content,
## told by them or passed on.
static func _same_reading(c: Dictionary, card: Dictionary) -> bool:
	return str(c.get("kind", "")) == "report" and str(c.get("source", "")) == str(card.get("source", "")) \
		and str(c.get("role", "")) == str(card.get("role", "")) \
		and int(c.get("observed_at", {}).get("day", -1)) == int(card.get("observed_at", {}).get("day", -2)) \
		and same_content(c.get("data", {}), card.get("data", {}))

## The listener's view with no evidence beyond the setup: the people, the script and its deal
## (the same worlds), and nothing heard, seen or happened since (no cards, deaths or public
## events). With _blank_listener, reading_false_share's p_false_prior.
static func _blank_view(view: Dictionary) -> Dictionary:
	var blank: Dictionary = view.duplicate()
	blank["cards"] = []
	blank["timeline"] = History.from_events([])
	blank["chronology"] = {}  # a Revenant's curse is public evidence, not setup (Codex on #782)
	for k in ["omen_windows", "own_home"]:
		blank.erase(k)
	blank["people"] = view.get("people", []).map(func(p):
		var q: Dictionary = p.duplicate()
		q["alive"] = true
		return q)
	return blank

## The listener knowing only itself: who it is, that it's good, and its own gift. Nobody else
## known good (a Martyr's public save is evidence, not setup; Codex on #782), and no learned
## suspicion, trust or doubt (each read at its neutral default).
static func _blank_listener(listener: Dictionary) -> Dictionary:
	var blank: Dictionary = listener.duplicate()
	var k: Dictionary = listener.get("knowledge", {})
	var me: String = str(k.get("self", listener.get("id", "")))
	blank["knowledge"] = {"self": me, "good": [me] if me != "" else [], "own_role": k.get("own_role", "")}
	for key in ["reading_doubt", "reading_reliability", "suspicion", "npc_trust"]:
		blank.erase(key)
	return blank

## A sighting of the listener on a night it knows it spent at home (view.own_home), told by its
## teller: p_false is the listener's certainty of its own night (1 - its own error), and
## honest_share the listener's judge's chance the teller is good once the sighting is counted.
## That honest share is the one estimate the judge and behaviour share of "it wasn't a lie": a
## Confessor's summons, or with a Changeling on the script its stolen face, which the movement
## model prices from the rules alone (the face chance among the living), weighed against the
## listener's own suspicion of the teller (Michael, Dec 6). {} for anything else.
static func _sighting_false_share(view: Dictionary, card: Dictionary, listener: Dictionary) -> Dictionary:
	var me: String = str(view.get("own_home", {}).get("self", listener.get("id", "")))
	var night: int = int(card.get("night", card.get("observed_at", {}).get("day", -1)))
	var nights: Dictionary = view.get("own_home", {}).get("nights", {})
	var source: String = str(card.get("source", ""))
	var id: String = str(card.get("id", ""))
	if me == "" or not me in card.get("subjects", [card.get("subject", "")]) or not nights.has(str(night)) or bool(card.get("quoted", false)) \
			or card.has("relay_source") or Solver.person_index(view, source) < 0 or source == me \
			or not view.get("cards", []).any(func(c): return str(c.get("id", "")) == id):
		return {}
	var shares: Dictionary = _honest_and_face(view, listener, source)
	if shares.is_empty():
		return {}
	return {"p_false": clampf(1.0 - float(nights[str(night)]), 0.0, 1.0), "honest_share": shares.honest_share, "face_share": shares.face_share}

## The listener's judge of `source` once the view's cards are counted: {honest_share, face_share},
## or {} with no weight. honest_share: the share of its worlds in which `source` is good.
## face_share: the part of that only a Changeling's stolen face explains, the honest share less
## the same judgement with the face taken away (every other honest way, the summons, the
## listener's own error, stays). 0 with no Changeling on the script.
static func _honest_and_face(view: Dictionary, listener: Dictionary, source: String) -> Dictionary:
	var w1: PackedFloat64Array = _world_posterior(load("res://workshop/case_eval.gd"), view, listener, source)
	var universe: Array = Solver.universe(view)
	if w1.size() != universe.size():
		return {}
	var honest: float = _good_share(view, universe, w1, source)
	if honest < 0.0:
		return {}
	var face: float = 0.0
	if preload("res://workshop/live_activity_base.gd").changeling_share(view) > 0.0:
		var off: Dictionary = view.duplicate()
		off["face_off"] = true
		var w0: PackedFloat64Array = _world_posterior(load("res://workshop/case_eval.gd"), off, listener, source)
		var honest_off: float = _good_share(off, universe, w0, source) if w0.size() == universe.size() else -1.0
		if honest_off >= 0.0:
			face = clampf(honest - honest_off, 0.0, honest)
	return {"honest_share": clampf(honest, 0.0, 1.0), "face_share": face}

## A heard sighting the listener's own knowledge contradicts, split by why an honest teller might
## have told it (Beadle's "caught lying about others" beside "lied about me"; Michael, Dec 12: a
## sighting your own eyes contradict is less than a hard fact under a Changeling, and no catch at
## all for a walking Lamplighter or Sexton). `known` is the contradicting fact:
## - {"kind": "home"}: the sighting names the listener on a night it knows it spent at home;
## - {"kind": "seen", "who": Y, "block": B}: the listener itself saw Y on block B that night, and
##   the sighting puts Y on another block, or the card is a vouch (an alibi: Y was home) and B isn't
##   Y's own block. For a vouch, face_share is the chance the listener's own glimpse was the
##   Changeling in Y's face, which would make the vouch true; walker_share is 0.
## Returns {} when nothing contradicts it (another night, the same block, a quoted or relayed copy,
## a teller unknown to the view, a card missing from the view). Otherwise:
## - p_false: the chance the sighting is false given the known fact (the listener's own error);
## - honest_share: the share of the listener's worlds, the sighting counted, in which its teller
##   is good (the judge's own estimate, as reading_false_share);
## - face_share: the part of honest_share only a Changeling's stolen face explains;
## - walker_share: 1 where Y may have walked past both places, a Lamplighter's round (claimed) or a
##   Sexton's tolling night (a toll claimed that night); else 0. Michael's no-catch case;
## - mistake_share: the rest of honest_share (the teller's honest error, a summons and the like).
## `card` must be in view.cards.
static func sighting_false_share(view: Dictionary, card: Dictionary, listener: Dictionary, known: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	match str(known.get("kind", "")):
		"home":
			out = _sighting_false_share(view, card, listener)
			if out.is_empty():
				return {}
			out["walker_share"] = 0.0
		"seen":
			var who: String = str(known.get("who", ""))
			var seen_block: String = str(known.get("block", ""))
			var me: String = str(listener.get("id", view.get("own_home", {}).get("self", "")))
			var source: String = str(card.get("source", ""))
			var id: String = str(card.get("id", ""))
			var block: String = str(card.get("block", card.get("content", {}).get("block", "")))
			# A vouch ("Y was home", "I saw Y go in and never come out": an alibi card about Y) is
			# contradicted by Y seen out off its own block; on its own block Y may only have been
			# leaving home (Beadle's vouch; Michael, Dec 12).
			var vouch: bool = str(card.get("kind", "")) == "alibi" and not bool(card.get("admitted", false))
			var y_home: String = ""
			for p in view.get("people", []):
				if str(p.get("id", "")) == who:
					y_home = str(p.get("home", ""))
			var contradicts: bool = (seen_block != y_home and y_home != "") if vouch else (block != "" and block != seen_block)
			if who == "" or seen_block == "" or not (vouch or str(card.get("kind", "")) == "sighting") or not who in card.get("subjects", [card.get("subject", "")]) \
					or not contradicts or bool(card.get("quoted", false)) or card.has("relay_source") \
					or source == "" or source == me or source == who or Solver.person_index(view, source) < 0 \
					or not view.get("cards", []).any(func(c): return str(c.get("id", "")) == id):
				return {}
			var shares: Dictionary = _honest_and_face(view, listener, source)
			if shares.is_empty():
				return {}
			var night: int = int(card.get("night", card.get("observed_at", {}).get("day", -1)))
			var face_part: float = float(shares.face_share)
			if vouch or seen_block != y_home:
				# An honest teller then needs the stolen face, on the listener's glimpse or on the
				# teller's own, or a slip: the face's part of the honest share is the face chance over
				# the two. The judgement with the face taken away can't isolate it here, since the sighter
				# contest reads the face on the teller's evil side too (Codex on #993, for a vouch; for a
				# sighting it came out as nothing at all in seed 100004, #1238). Seen on its own block, Y
				# may only have been leaving for the other, so the old difference stands.
				var fc: float = preload("res://workshop/live_activity_profiles.gd").view_face_chance(view, night, who)
				face_part = float(shares.honest_share) * fc / (fc + Tuning.Workshop.OWN_ERR) if fc > 0.0 else 0.0
			out = {"p_false": clampf(1.0 - Tuning.Workshop.OWN_ERR, 0.0, 1.0), "honest_share": shares.honest_share, "face_share": face_part,
				"walker_share": 0.0 if vouch else _walked_past_both(view, who, night)}
		_:
			return {}
	out["mistake_share"] = clampf(float(out.honest_share) - float(out.face_share), 0.0, 1.0)
	return out

## 1 where `who` may have walked past more than one block on `night` by a gift the listener has
## heard them claim: a Lamplighter's round, or a Sexton's toll told for that night; else 0.
static func _walked_past_both(view: Dictionary, who: String, night: int) -> float:
	for c in view.get("cards", []):
		if str(c.get("source", "")) != who or bool(c.get("quoted", false)):
			continue
		var role: String = str(c.get("role", ""))
		var kind: String = str(c.get("kind", ""))
		if role == "lamplighter" and kind in ["claim", "report"]:
			return 1.0
		if role == "sexton" and kind == "report" and int(c.get("night", c.get("data", {}).get("night", -1))) == night:
			return 1.0
	return 0.0

## The pre-filter for a heard reading about someone else (Beadle's "caught lying about others",
## readings; Michael, Dec 12): the people both it and one of the listener's own readings speak to,
## the listener itself aside (a reading naming it is "lied about me"). [] means nothing to check:
## its own readings can't contradict it, so behaviour skips the judge (reading_false_share, through
## LieGuilt.reading_false), which costs a whole judgement. Anything it returns still goes to that
## judge, which weighs the listener's own readings with their own doubt (the chance its gift was
## poisoned, the shared Delusion doubt, "my gift may have been turned"): the filter only says
## where to look, never how sure to be. `own` is the listener's own reading entries (its info_log,
## the made-up ones left out by the caller); `entry` the heard reading.
static func reading_clash_people(own: Array, entry: Dictionary, self_id: String) -> Array:
	var heard: Array = Gifts.subjects(entry).filter(func(x): return str(x) != self_id)
	if heard.is_empty():
		return []
	var out: Array = []
	for e in own:
		if not e is Dictionary:
			continue
		for x in Gifts.subjects(e):
			if str(x) != self_id and x in heard and not x in out:
				out.append(x)
	out.sort()
	return out

## The share of a world posterior in which `source` is good, or -1 with no weight.
static func _good_share(view: Dictionary, universe: Array, w: PackedFloat64Array, source: String) -> float:
	var total: float = 0.0
	var honest: float = 0.0
	for i in range(w.size()):
		total += w[i]
		if not Solver.position_holds(view, universe[i], source, "evil"):
			honest += w[i]
	return honest / total if total > 0.0 else -1.0

## The listener's posterior over every world (CaseEval's capture), on a case citing every card
## in the view: cited, they're in the judge's cache keys, so the views with and without the
## reading never share a cached answer (a case citing nothing did).
static func _world_posterior(case_eval, view: Dictionary, listener: Dictionary, target: String) -> PackedFloat64Array:
	var case_data: Dictionary = Solver.empty_case()
	case_data.cards = view.get("cards", []).map(func(c): return str(c.get("id", "")))
	case_data.conclusion = {"type": "evil", "target": target, "at": str(view.get("alignment_epoch", ""))}
	var was: bool = case_eval.capture_worlds
	var before: int = case_eval.captured.size()
	case_eval.capture_worlds = true
	case_eval.evaluate(view, case_data, listener)
	case_eval.capture_worlds = was
	if case_eval.captured.size() <= before:
		return PackedFloat64Array()
	var out: PackedFloat64Array = case_eval.captured[-1].worlds
	case_eval.captured.resize(before)
	return out

static func could_hold_secret(role: String, secret: String) -> bool:
	if role == "" or not C.has_role_def(role):
		return true
	var def = C.role_def(role)
	for rule in ScriptDef.PLACEMENT_RULES:
		if secret in rule.get("except", []) or (rule.has("only") and secret not in rule.only):
			continue
		if bool(def.get(str(rule.not_on_flag))):
			return false
	return true

## The player's "failed gift" calls as honest doubt, {"teller:night": doubt}: see derive.
## "Poisoned, not lying" (Michael, Nov 18, option C; docs/design/poisoned_not_lying.md): a
## "failed gift" challenge in one of the player's presented cases is the player's word that
## R's reading that night was poisoned, not a lie. The player is the expert, so the listener
## takes the call at its credibility in the player: a doubt from FAILED_GIFT_DOUBT_LOW at the
## lowest credibility to FAILED_GIFT_DOUBT_HIGH at the highest, in a straight line (Michael,
## Nov 18), or, where that is more, the call weighed as one witness as accurate as its trust
## in the player against the chance R was poisoned that night (ReadingChallenges.poison_chance
## with R as the reader, so an unexplained outing near R's home still strengthens a call;
## Quill). Honest doubt, so the clash reads as a broken gift rather than a lie, and
## whatever the reading held up moves to whoever the rest of the evidence favours; nothing
## spreads it on purpose. The one honest-mistake label (Michael, Nov 18, via Seneschal):
## "misled" is the same call, and it counts with no Poisoner possible too, at the
## credibility doubt alone (no poison chance to weigh). A wrong call costs the player
## through the track record ("R is good", Quill, game/credibility.gd), nothing more.
## The doubt a "failed gift" call carries by the listener's credibility in the player, before
## the one-witness weighing: FAILED_GIFT_DOUBT_LOW at Trust.CRED_MIN rising in a straight line
## to FAILED_GIFT_DOUBT_HIGH at Trust.CRED_MAX (clamped outside them).
static func call_doubt(c: float) -> float:
	var t: float = clampf((c - Tuning.Trust.CRED_MIN) / (Tuning.Trust.CRED_MAX - Tuning.Trust.CRED_MIN), 0.0, 1.0)
	return lerpf(Tuning.Workshop.FAILED_GIFT_DOUBT_LOW, Tuning.Workshop.FAILED_GIFT_DOUBT_HIGH, t)

static func _player_failed_gift(view: Dictionary, listener: Dictionary, cards: Array, self_id: String) -> Dictionary:
	var out: Dictionary = {}
	if not player_failed_gift:
		return out
	var poison_possible: bool = ReadingChallenges.poisoner_possible(view)
	var c_player: float = clampf(float(listener.get("player_credibility", listener.get("trust", 0.5))), 0.0, 1.0)
	var by_id: Dictionary = {}
	for card in cards:
		by_id[str(card.get("id", ""))] = card
	for cs in listener.get("connections", {}).get("cases", []):
		if str(cs.get("presenter", "")) != "player":
			continue
		var chs: Dictionary = cs.get("challenges", {})
		for rid in chs:
			var ch = chs[rid]
			if not ch is Dictionary or ReadingChallenges.canonical(ch.get("mode", "")) != ReadingChallenges.HONEST:
				continue
			var rc: Dictionary = by_id.get(str(rid), {})
			if rc.is_empty() or str(rc.get("kind", "")) != "report" or rc.get("quoted", false):
				continue
			# Only where some cause the script allows could have fooled this gift (Nov 18): with
			# none, a Mistaken call would wash a lie at no cost to the teller.
			if not ReadingChallenges.honest_allowed(view, rc, str(ch.get("attribution", ""))):
				continue
			# Whose gift: a challenge on a relayed reading names its side (ReadingChallenges.
			# RELAY_ATTRIBUTIONS). Its transmission is the Medium's, keyed as the relay's
			# reliability is; the original, and any unrelayed reading, is the teller's, by the
			# reading's day (Codex on #270).
			var transmission: bool = rc.has("relay_source") and str(ch.get("attribution", "")) == "transmission"
			var r_id: String = str(rc.get("relay_source", "")) if transmission else str(rc.get("source", ""))
			var r_day: int = int(rc.get("relay_observed_at", {}).get("day", -1)) if transmission else int(rc.get("observed_at", {}).get("day", rc.get("night", -1)))
			if r_id == "" or r_id == self_id or r_day < 0:
				continue
			# A Registrar's night-0 register can't be poisoned (sim/roles/registrar.gd), so a
			# call on it carries no poison chance, only the call; a Medium's transmission of it
			# can be poisoned (Codex on #270).
			var r_night: int = r_day if transmission else preload("res://workshop/live_history.gd").poison_night(rc, r_day)
			var no_poison: bool = not poison_possible or (not transmission and str(rc.get("role", "")) == "registrar" and r_day == 0)
			var prior: float = 0.0 if no_poison else ReadingChallenges.poison_chance(view, listener, r_night, r_id)
			var w_doubt: float = maxf(call_doubt(c_player), witness_doubt(prior, c_player))
			var k_r: String = "%s:%d" % [r_id, r_day]
			out[k_r] = maxf(float(out.get(k_r, 0.0)), w_doubt)
	return out


## How unsure a listener is that it is not the Sleepwalker, on a script that has one
## (Michael, Nov 20; #459). Without a Rumormonger reading it is SLEEPWALK_SELF_DOUBT. Each
## Rumormonger reading it holds, {"pair", "secret", "trust"}, moves its chance of carrying
## the secret, believed as far as `trust` (the card's route trust, SharedLedger): one naming
## it for the Sleepwalker makes it a coin flip with the other name, if true; any other
## (another pair, or another secret) rules it out, if true, since a case has one secret on
## one townsfolk. The doubt scales with that chance against the starting one (one secret of
## the script's, on one of the good), between the own-reading error and SLEEPWALK_CHANCE (a
## coin flip whether its home nights mean anything). A Rumormonger never names itself.
static func sleepwalk_doubt(view: Dictionary, readings: Array, self_id: String) -> float:
	var base: float = Tuning.Workshop.SLEEPWALK_SELF_DOUBT
	var secrets: Array = view.get("world_options", {}).get("modifiers", [])
	var goods: int = view.get("people", []).size() - int(view.get("evil_count", 0))
	if not rumour_sleep_doubt or readings.is_empty() or secrets.is_empty() or goods < 1:
		return base
	var p0: float = 1.0 / float(secrets.size()) / float(goods)
	var p: float = p0
	for r in readings:
		var c: float = clampf(float(r.get("trust", 0.5)), 0.0, 1.0)
		if self_id in r.get("pair", []) and str(r.get("secret", "")) == "sleepwalker":
			p = c * 0.5 + (1.0 - c) * p
		else:
			p = (1.0 - c) * p
	# Capped at the retired Tuning.Setup.SLEEPWALK_CHANCE (0.5); inert on the burdens prototype, where
	# the Sleepwalker 1.0 is retired and no script deals it.
	return clampf(base * p / p0, Tuning.Workshop.OWN_ERR, 0.5)


## Sets the listener's home nights (view.own_home) to sleepwalk_doubt, and "sleep_doubt",
## which the role fits' "am I the Sleepwalker?" mix reads (CaseEval). Only on a script with
## the Sleepwalker, and only when it holds a Rumormonger reading.
static func apply_sleepwalk_doubt(view: Dictionary, readings: Array, self_id: String) -> void:
	var own = view.get("own_home", {})
	if not own is Dictionary or own.is_empty() or readings.is_empty() or not "sleepwalker" in view.get("world_options", {}).get("modifiers", []):
		return
	var d: float = sleepwalk_doubt(view, readings, self_id)
	for k in own.get("nights", {}):
		own.nights[k] = d
	own["sleep_doubt"] = d
