## Portable shared ownership plan. No NPC/World references and no additive case awards.
##
## Split across a chain (`shared_ledger_facts` <- `shared_ledger_evaluate` <- this file): this
## file keeps the receipts (reading, roots, supported, endorsed_facts), prepare and response;
## every function, const and static var still resolves through this file.
extends "res://workshop/shared_ledger_evaluate.gd"

## `hearing` "private": an anonymous account passed on in private, not told at the meeting
## (live_assessment counts it in full; the ledger's trust in the teller is its discount).
## The most anyone's word for their own stolen face is believed, however trusted: a belief of 1 marks the
## witness's own memory (LiveActivityBase.face_told).
const TOLD_NEVER_CERTAIN = 0.999
const Withdrawn = preload("res://workshop/withdrawn_claims.gd")

static func reading(source: String, entry: Dictionary, via: String = "", anonymous: bool = false, hearing: String = "") -> Dictionary:
	var card = {"kind": "info", "source": source, "role": entry.get("role", ""),
		"day": entry.get("day", -1), "data": entry.get("data", {}), "text": entry.get("text", "")}
	if entry.has("phase"):
		card.phase = entry.phase
	if via != "":
		card["via"] = via
	if anonymous:
		card["anonymous"] = true
		if hearing != "":
			card["hearing"] = hearing
	return Evidence.normalize_card(card)

## Exact original reading, independently of how many times or through which
## tellers it was heard. Source/day/role alone can alias different contents.
static func reading_key(receipt: Dictionary) -> String:
	return Evidence.reading_key(receipt)

## Exact original receipts, independent of legacy source/night support references.
static func roots(cards: Array, board: Array, path: Array = []) -> Dictionary:
	var result = {"complete": true, "receipts": {}}
	for card in cards:
		if card.get("kind") == "deduction":
			var number = card.get("n", 0)
			if number in path or path.size() >= 64:
				result.complete = false
				continue
			var children: Array = []
			for support in card.get("supports", []):
				var found = board.filter(func(c): return c.get("n") == support and not c.get("deleted", false))
				if found.is_empty():
					result.complete = false
				else:
					children.append(found[0])
			var nested = roots(children, board, path + [number])
			result.complete = result.complete and nested.complete
			result.receipts.merge(nested.receipts)
		elif supported(Evidence.normalize_card(card)):
			var receipt = Evidence.normalize_card(card)
			result.receipts[receipt.id] = receipt
		elif card.get("kind") not in ["claim", "home", "work", "haunt", "trait", "bond"]:
			result.complete = false
	return result

static func ordinary(target: String) -> bool:
	return not target.begins_with("disc:") and not target.begins_with("pref:") and not target.begins_with("role:")

## A presentation is an endorsement path, not an additional copy of its facts.
## Removing it removes only roots with no remaining learned/endorsed owner.
## Two presented challenges on the same reading that can't be read as one: a different mode,
## or, on a Medium's relay, a different side (Codex, #195). They need separate alternatives,
## never one silently replacing the other.
## Two calls on one reading conflict when they name different causes or sides. "misled" and
## "impaired" are one Mistaken call (Nov 18; Codex on #296), so they never conflict.
static func challenges_conflict(a: Dictionary, b: Dictionary) -> bool:
	var RC = preload("res://workshop/reading_challenges.gd")
	return RC.canonical(a.get("mode", "")) != RC.canonical(b.get("mode", "")) or str(a.get("attribution", "")) != str(b.get("attribution", ""))

static func prepare(current: Dictionary, presentations: Dictionary, ledger: Dictionary, withdrawn: Dictionary = {}, focus: Array = []) -> Dictionary:
	if not SolverBackend.profiling_enabled:
		return _prepare_impl(current, presentations, ledger, withdrawn, focus)
	var _st: int = SolverBackend.begin_stage("outer_prep")
	var _res: Dictionary = _prepare_impl(current, presentations, ledger, withdrawn, focus)
	SolverBackend.end_stage(_st)
	return _res

## How well the listener heard a gift claimed in private (WithdrawnClaims.as_heard): 1.0 from the claimant, or from the player whom they told. Passed on
## at the meeting by whoever was told (sim/two_gifts.gd), as far as that was heard; the player can't make more of it by showing it in a case.
static func _told_of_gift(fact: Dictionary, paths: Array, ledger: Dictionary) -> float:
	var best: float = 0.0
	for path in paths:
		if str(path).begins_with("claim:"):
			var entry: Dictionary = ledger.get(str(path).trim_prefix("claim:"), {})
			if str(entry.get("meta", {}).get("how", "")) != "passed_on":
				return 1.0
			best = maxf(best, clampf(float(entry.get("weight", 0.0)), 0.0, 1.0))
		elif str(path).begins_with("case:") and str(fact.get("provenance", {}).get("via", "")) not in ["", str(fact.get("source", ""))]:
			best = maxf(best, Tuning.Meeting.RELAY_WEIGHT * Tuning.Mind.HEARD_READING_WEIGHT)
		else:
			return 1.0
	return best

static func _prepare_impl(current: Dictionary, presentations: Dictionary, ledger: Dictionary, withdrawn: Dictionary = {}, focus: Array = []) -> Dictionary:
	var input = current.duplicate(true)
	var facts = {}
	var owners = {}
	var quotations = {}
	var issues: Array = []
	var marked_questions: Array = []
	var disputes: Array = []
	var circumstantial_hubs: Array = []
	var trace_assessments_by_digest: Dictionary = {}
	var reading_challenges = {}
	for receipt in preload("res://workshop/public_evidence.gd").martyr_receipts(input.public_events, input.people.map(func(p): return p.id)):
		_add(facts, owners, receipt, "public")
	for receipt in input.evidence:
		if receipt.id in input.private_evidence and supported(receipt):
			_add(facts, owners, receipt, "learned")
	for eid in ledger:
		var entry: Dictionary = ledger[eid]
		if entry.get("meta", {}).get("kind") == "reading":
			for receipt in entry.meta.get("workshop_receipts", {}).values():
				if supported(receipt):
					_add(facts, owners, receipt, "reading:" + eid)
		if entry.get("meta", {}).get("kind") == "tell" and entry.meta.has("workshop_card") and supported(entry.meta.workshop_card):
			_add(facts, owners, entry.meta.workshop_card, "testimony:" + eid)
		if entry.get("meta", {}).get("kind") == "shared_case" and entry.meta.get("workshop_complete", false):
			for receipt in entry.meta.get("workshop_receipts", {}).values():
				if supported(receipt):
					_add(facts, owners, receipt, "share:" + eid)
		if entry.get("meta", {}).get("kind") == "defence" and entry.meta.has("workshop_card") and supported(entry.meta.workshop_card):
			_add(facts, owners, entry.meta.workshop_card, "defence:" + eid)
		if entry.get("meta", {}).get("kind") in ["role_claim", "role_counter", "claim_withdrawn"] and entry.meta.get("how") != "own" and entry.meta.has("workshop_card") and supported(entry.meta.workshop_card):
			_add(facts, owners, entry.meta.workshop_card, "claim:" + eid)
	# The connections model (workshop/connections.gd): each presentation is a
	# stored case, with its own cards, premise, challenges and the day it was presented.
	var stored_cases: Array = []
	var with_cases: bool = input.get("listener", {}).has("connections")
	for key in presentations:
		if withdrawn.has(key) or withdrawn.has(str(key)):
			continue
		var presented: Dictionary = presentations[key]
		var own_challenges: Dictionary = {}
		for argument in presented.arguments:
			for id in argument.get("workshop_case", {}).get("reading_challenges", {}):
				var challenge: Dictionary = argument.workshop_case.reading_challenges[id]
				if with_cases and not own_challenges.has(id):
					own_challenges[id] = challenge.duplicate(true)
				if reading_challenges.has(id) and challenges_conflict(reading_challenges[id], challenge):
					issues.append("Conflicting reading challenges need separate alternatives.")
				else:
					reading_challenges[id] = challenge.duplicate(true)
			for dispute in argument.get("workshop_case", {}).get("disputes", []):
				if dispute not in disputes:
					disputes.append(dispute.duplicate(true))
			for chub in argument.get("workshop_case", {}).get("circumstantial", []):
				var hcopy: Dictionary = chub.duplicate(true)
				hcopy["presentation_key"] = str(key)
				circumstantial_hubs.append(hcopy)
			for ta in argument.get("workshop_case", {}).get("trace_assessments", []):
				if ta is Dictionary and str(ta.get("digest", "")) != "":
					# Keyed by digest here; LiveActivity._build_scene_tables deduplicates per scene so newer revisions replace older ones.
					trace_assessments_by_digest[str(ta.digest)] = ta.duplicate(true)
			if argument.conclusion.get("type") == "marked":
				var target: String = Assess._target(argument.conclusion)
				if target not in marked_questions:
					marked_questions.append(target)
			for claim in argument.get("workshop_case", {}).get("arguments", []):
				if claim.case.conclusion.get("type") == "marked" and claim.case.conclusion.target not in marked_questions:
					marked_questions.append(claim.case.conclusion.target)
			if argument.conclusion.get("type") not in Assess.CONCLUSIONS:
				issues.append("Unsupported endorsed claim: " + str(argument.conclusion.get("type")))
		for issue in presented.issues:
			if issue.code in ["missing_card", "cyclic_argument", "argument_depth"]:
				issues.append("Incomplete endorsement: " + issue.code)
		var endorsed = endorsed_facts(presented, presented.root)
		var own_cards: Array = []
		for receipt in presented.evidence:
			if receipt.id in presented.selected:
				if receipt.id in endorsed:
					_add(facts, owners, receipt, "case:" + str(key))
					own_cards.append(receipt.id)
				else:
					quotations[receipt.id] = receipt.duplicate(true)
		if with_cases:
			var premise: Array = premise_targets(str(key), presented)
			# A "suspicious" premise hedges, so the whole case counts at half weight.
			stored_cases.append({"key": "case:" + str(key), "presenter": "player", "day": int(presented.get("now", {}).get("day", -1)),
				"cards": own_cards, "type": _root_type(presented), "target": str(premise[0]) if not premise.is_empty() else "", "targets": premise.duplicate(),
				"suspicious": _root_type(presented) == "suspicious" and not str(key).begins_with("direct:"), "challenges": own_challenges,
				"accuses": accused_by(presented), "lift_cat": str(presented.get("lift_cat", ""))})  # its badge, for the lift (Michael, Dec 16; Connections.lift_shares)
	if with_cases:
		input.listener.connections["cases"] = input.listener.connections.get("nominations", []).duplicate(true) + stored_cases
		input.listener.connections["brought"] = brought_by_premise(owners, stored_cases)
		if input.listener.has("recency"):
			input.listener.recency["brought_against"] = brought_against(owners, presentations)
	for entry in ledger.values():
		var meta: Dictionary = entry.get("meta", {})
		if meta.get("kind") != "defence" or meta.get("scope", {}).get("type") != "challenge":
			continue
		var scope: Dictionary = meta.scope
		if not facts.has(scope.reading):
			continue # A bare objection cannot invent the report or grounds for it.
		var hearing: float = clampf(entry.weight * meta.get("hearing_scale", 1.0), 0.0, 1.0)
		# A defence cites no grounds unless its scope names some. It must not borrow every fact
		# the listener holds as grounds: Reasoner never attends a challenged report without its
		# grounds, so that turned a bounded listener into a full-attention one for the rest of
		# the game (case 13910: Constance 8 -> 22 cards; premises pass, step 0).
		var grounds: Array = scope.get("supports", []).filter(func(id): return id != scope.reading and facts.has(id))
		if not reading_challenges.has(scope.reading) or hearing > reading_challenges[scope.reading].get("weight", 1.0):
			# bare: an NPC's word with no grounds. It brings nothing new to weigh, so the graded
			# test (does the rest of the evidence make the reading look wrong?) is left out:
			# the listener's beliefs already rest on that same evidence (Nov 7, with Michael).
			# npc_defence: an NPC's own call, which the player's judgement doesn't back
			# (ReadingChallenges.judgement_boost).
			reading_challenges[scope.reading] = {"mode": scope.mode, "weight": hearing, "supports": grounds, "bare": grounds.is_empty(), "npc_defence": true}
	input.evidence = facts.values()
	input.selected = facts.keys()
	input.private_evidence = input.private_evidence.filter(func(id): return facts.has(id))
	input.board_map = {}
	var numbers: Array = []
	for i in range(input.evidence.size()):
		var number = -2 - i
		input.board_map[str(number)] = input.evidence[i].id
		numbers.append(number)
	# Claim labels are questions, never extra evidence. All consequences project the
	# same union; the actual presentation retains its separately scoped diagnostics.
	input.root = -1
	input.arguments = [{"board_number": -1, "conclusion": {"type": "evil", "a": input.people[0].id}, "supports": numbers}]
	var prepared = Assess.prepare(input)
	if not trace_assessments_by_digest.is_empty():
		prepared.view["trace_assessments"] = trace_assessments_by_digest.values()
	issues.append_array(prepared.issues.filter(func(issue): return not facts.is_empty() or issue != "No supported reading is presented."))
	var aliases = {}
	var coarse_aliases = {}
	for receipt in input.evidence:
		if receipt.kind != "info":
			continue
		var coarse = "info:%s:%d:%s" % [receipt.source, receipt.observed_at.day, receipt.content.role]
		aliases[reading_key(receipt)] = receipt.id
		if not coarse_aliases.has(coarse):
			coarse_aliases[coarse] = []
		coarse_aliases[coarse].append(receipt.id)
	for coarse in coarse_aliases:
		if coarse_aliases[coarse].size() == 1:
			aliases[coarse] = coarse_aliases[coarse][0]
	var owned = {}
	var public_keys: Array = preload("res://workshop/public_evidence.gd").factors(prepared.view).map(func(f): return f.key)
	for eid in ledger:
		var entry: Dictionary = ledger[eid]
		var meta: Dictionary = entry.get("meta", {})
		var kind: String = meta.get("kind", "")
		if kind in ["role_claim", "role_counter"] and (meta.get("how") == "own" or facts.has(meta.get("workshop_card", {}).get("id", ""))):
			owned[eid] = true # Private role knowledge or one canonical declaration.
			continue
		if kind == "shared_case":
			# Incomplete relays are explicitly excluded by the delivery log. Neither
			# their wrapper label nor its native +.1 may masquerade as evidence.
			owned[eid] = true
			continue
		if kind == "defence":
			owned[eid] = true # Claims/challenges are judged above; pleas/rivals are speech.
			continue
		var curse: Dictionary = prepared.view.get("chronology", {}).get("curse", {})
		if kind == "event" and not curse.is_empty() and eid == "curse:%d" % (int(curse.from) / 4) and entry.get("effects", []).all(func(effect): return effect[0] in curse.yes_voters and is_equal_approx(float(effect[1]), 0.15)):
			owned[eid] = true
			continue
		if kind in ["martyr", "proof"] and input.evidence.any(func(receipt): return receipt.kind == "martyr" and eid == "martyr:%d" % receipt.observed_at.day and entry.get("effects", []).all(func(effect): return effect[0] in receipt.subjects and is_equal_approx(float(effect[1]), -2.0))):
			owned[eid] = true
			continue
		if kind in ["demon_death", "silenced"] and eid in public_keys:
			owned[eid] = true
			continue
		if preload("res://workshop/live_protection.gd").owns(entry, prepared.view.get("cards", []), prepared.view):
			owned[eid] = true
			continue
		if kind == "tell" and meta.get("workshop_card", {}).get("kind") == "deduction" and not facts.is_empty():
			issues.append("Unresolved deduction wrapper in old card testimony: " + eid)
		var reading_receipts: Dictionary = meta.get("workshop_receipts", {})
		if kind == "reading" and reading_receipts.values().any(func(receipt): return receipt.get("content", {}).get("anonymous", false)):
			if reading_receipts.keys().all(func(id): return facts.has(id)):
				owned[eid] = true # Exact receipt proof; do not infer the redacted source.
			else:
				issues.append("An anonymous hearing has an unresolved original receipt.")
		elif kind == "reading" and coarse_aliases.has(eid) and reading_receipts.size() == 1 and reading_receipts.keys()[0] in coarse_aliases[eid]:
			# Even an old coarse key is unambiguous when its original receipt was
			# recorded exactly. Other statements on that day do not erase this proof.
			owned[eid] = true
		elif kind == "reading" and aliases.has(eid):
			var receipts: Dictionary = meta.get("workshop_receipts", {})
			if receipts.size() != 1 or not receipts.has(aliases[eid]):
				issues.append("Reading ownership lacks an exact receipt: " + eid)
			else:
				owned[eid] = true
		elif kind == "reading" and coarse_aliases.has(eid):
			issues.append("Unresolved original reading identity: " + eid)
		elif kind == "arg" and (_overlaps(entry, input.evidence) or _withdrawn(entry, withdrawn) or _presented(entry, presentations)):
			var justifications: Array = entry.get("justs", [])
			var certified = not justifications.is_empty() and meta.get("workshop_conclusion", "") in Assess.CONCLUSIONS
			for justification in justifications:
				certified = certified and not justification.get("workshop_uncertified", false)
				var routes: Dictionary = justification.get("workshop_cases", {})
				certified = certified and not routes.is_empty()
				for number in routes:
					if withdrawn.has(number):
						continue
					var proof: Dictionary = routes[number]
					certified = certified and proof.get("complete", false) and not proof.get("receipts", {}).is_empty()
					for id in proof.get("receipts", {}):
						# A re-presented board argument replaces its old endorsement.
						certified = certified and (presentations.has(number) or facts.has(id))
			if certified:
				owned[eid] = true
			else:
				issues.append("Mixed or uncertified argument ownership: " + eid)
		elif kind == "tell" and _overlaps(entry, input.evidence):
			if meta.has("workshop_card") and supported(meta.workshop_card) and facts.has(meta.workshop_card.id):
				owned[eid] = true
			elif meta.has("workshop_card") and entry.get("effects", []).is_empty():
				# The same card, told as well as cited, but it weighs nothing (a Medium who "learned nothing they hadn't already told us"):
				# context only. Refusing it used to refuse everything else the listener held (Dec 27, found planning "why you lost").
				owned[eid] = true
			else:
				issues.append("Overlapping card testimony lacks an exact original receipt: " + eid)
	# Unsupported effects can coexist only when their reading source is separate.
	# Two claimed gifts from one source share role/credibility uncertainty that the
	# restricted model cannot safely split between independent owners.
	for eid in ledger:
		var entry: Dictionary = ledger[eid]
		if owned.has(eid) or entry.get("meta", {}).get("kind") != "reading" or entry.get("weight", 0.0) <= 0.01:
			continue
		if entry.get("effects", []).is_empty():
			continue # Opinion/context-only readings have no competing native effect.
		var relation: Array = entry.get("rel", [])
		if not relation.is_empty() and input.evidence.any(func(e): return e.kind in ["info", "claim"] and supported(e) and e.source == relation[0]):
			issues.append("Unsupported reading shares a source with owned reports: " + eid)
	if prepared.ready or (facts.is_empty() and issues.is_empty()):
		# TOTAL learned evidence, not the marginal value of a presentation over private
		# reports. Self/role/public good knowledge remains; reports move into the union.
		prepared.case.cards = facts.keys()
		prepared.case.id = "shared:" + input.case_id
		prepared.case.arguments = []
		prepared.case.disputes = disputes
		prepared.case.reading_challenges = reading_challenges
		prepared.listener.knowledge.own_reports = []
		# Personally received gifts stay available outside the attention budget.
		# Other learned testimony competes for attention like presented reports.
		# Keep this separate from the private-only subtraction: the union owns the
		# TOTAL effect, including the listener's own native gift contribution.
		prepared.listener.knowledge["attention_reports"] = input.private_evidence.filter(func(id): return facts.has(id) and facts[id].source == input.listener.id)
		if not focus.is_empty():
			prepared.listener.knowledge["presented_reports"] = focus.filter(func(id): return facts.has(id))
			prepared.listener.knowledge.presented_reports.sort()
		# Per-card source reliability (Phase 3.2): each spoken card carries its own
		# source/teller/player trust into CaseEval individually, so a low-trust
		# rumor never dilutes a firsthand clue and a firsthand clue never launders a rumor.
		# Raw NPC discoveries never depend on player credibility unless heard solely via player.
		var player_cred: float = clampf(float(prepared.listener.trust), 0.0, 1.0)
		var rel_base: float = Assess.Tuning.Workshop.SOURCE_REL_BASE
		var rel_slope: float = Assess.Tuning.Workshop.SOURCE_REL_SLOPE
		var player_weight: float = clampf(rel_base + rel_slope * player_cred, rel_base, 1.0)
		prepared.listener.trust = 0.5
		prepared.listener["player_credibility"] = player_cred
		if input.listener.has("believes_lies"):
			prepared.listener["believes_lies"] = input.listener.believes_lies.duplicate()   # the grade's "if the town believes X lied"
		prepared.listener["per_card_source_trust"] = true
		var adapted = {}
		for card in prepared.view.cards:
			adapted[card.id] = card
		var seed_doubt: Dictionary = input.listener.get("source_doubt", input.listener.get("discounted", {}))
		var prep_doubt: Dictionary = SourceDoubt.derive({"ready": true, "prepared": prepared, "input": input, "owned": owned, "owners": owners}, ledger, seed_doubt).full
		Withdrawn.as_heard(prepared.view.cards, func(id): return _told_of_gift(facts.get(id, {}), owners.get(id, []), ledger))
		var rumours: Dictionary = {}
		for id in facts:
			var card_ref: Dictionary = adapted.get(id, {})
			if str(card_ref.get("kind", "")) == "report" and not card_ref.get("testimony_only", false):
				var passed_by: Dictionary = passers(facts[id], owners[id], ledger, presentations, str(input.listener.id))
				if not passed_by.is_empty():
					card_ref["passed_by"] = passed_by
			var route_info: Dictionary = _card_route_trust(facts[id], card_ref, owners[id], ledger, input.listener.id, prepared.listener.npc_trust, player_cred)
			var best_trust: float = float(route_info.trust)
			# A Rumormonger reading moves the listener's Sleepwalker doubt as far as its route
			# is trusted, however it was learned (Codex on #459): heard, presented, or shared.
			if str(card_ref.get("role", "")) == "rumormonger" and str(card_ref.get("source", "")) != str(input.listener.id) and card_ref.get("data", {}) is Dictionary and card_ref.data.has("pair"):
				rumours[id] = {"pair": card_ref.data.pair, "secret": str(card_ref.data.get("secret", "")), "trust": best_trust,
					"origin": str(card_ref.get("logical_origin", id))}
			if not card_ref.is_empty() and bool(route_info.via_player_only):
				card_ref["via_player_only"] = true
			var claim_hearing = -1.0
			for owner in owners[id]:
				if owner.begins_with("claim:"):
					claim_hearing = maxf(claim_hearing, clampf(ledger[owner.trim_prefix("claim:")].weight, 0.0, 1.0))
			if claim_hearing >= 0.0 and adapted.has(id) and owners[id].all(func(owner): return owner.begins_with("claim:")):
				adapted[id]["hearing_weight"] = claim_hearing
			for owner in owners[id]:
				if owner.begins_with("defence:") and owners[id].size() == 1:
					var entry: Dictionary = ledger[owner.trim_prefix("defence:")]
					if adapted.has(id):
						adapted[id]["hearing_weight"] = clampf(entry.weight * entry.meta.get("hearing_scale", 1.0), 0.0, 1.0)
			var hearing = 0.0
			var shared: bool = false
			for owner in owners[id]:
				if owner.begins_with("share:") or owner.begins_with("testimony:"):
					var eid: String = owner.substr(owner.find(":") + 1)
					if ledger[eid].meta.has("workshop_teller"):
						shared = true
						hearing = maxf(hearing, clampf(ledger[eid].weight, 0.0, 1.0))
			# An admitted outing ("Fine, I was out") is an alibi fact the view reads as a sighting
			# of its teller (LiveAssessment.activity_card), so it is heard like one (Codex on #372).
			# An unnamed meeting is heard like an unnamed sighting (Codex on #602): seen in the
			# evening, it's an evening card the movement model weighs by its hearing weight.
			var anon_meeting: bool = facts[id].kind == "conversation" and card_ref.get("testimony_only", false)
			# What the player saw, or watched for and didn't: heard nearly in full, by the listener's
			# credibility in the player (Michael, Dec 21). Passed on by someone else, it's never heard above
			# the player's own word; heard from both, the player's own word counts (review of #1249).
			var player_saw: bool = str(facts[id].source) == "player" and facts[id].kind in ["sighting", "vigil"] and not card_ref.get("testimony_only", false)
			if player_saw and adapted.has(id):
				var player_says: float = clampf(float(adapted[id].get("hearing_weight", 1.0)) * (Tuning.Workshop.PLAYER_SIGHTING_BASE + Tuning.Workshop.PLAYER_SIGHTING_SLOPE * player_cred),
					Tuning.Workshop.SIGHTING_HEARING_FLOOR, 1.0)
				# Evidence kept from a case the player withdrew (GamePresentation._keep_receipts) names no
				# teller: it's still the player's own word.
				if shared and owners[id].all(func(owner): return (owner.begins_with("share:") or owner.begins_with("testimony:")) \
						and ledger[owner.substr(owner.find(":") + 1)].meta.has("workshop_teller")):
					player_says = minf(player_says, hearing)
				if shared:
					adapted[id]["base_hearing_weight"] = player_says
				adapted[id]["hearing_weight"] = player_says
			elif shared and (facts[id].kind in ["sighting", "own_face"] or anon_meeting or card_ref.get("admitted", false)):
				var base_sighting_hw: float = 1.0 if ("learned" in owners[id] and facts[id].source == input.listener.id) else hearing
				hearing = base_sighting_hw
				if not ("learned" in owners[id] and facts[id].source == input.listener.id) and facts[id].source not in ["", "player", "evidence", "town"]:
					var s_doubt: float = maxf(float(prep_doubt.get("%s:%d" % [facts[id].source, facts[id].observed_at.day], 0.0)), float(prep_doubt.get(facts[id].source + ":*", 0.0)))
					hearing *= clampf(1.0 - s_doubt, 0.0, 1.0)
				# An unnamed account told at the meeting stays at most at RELAY_WEIGHT, as its
				# reading's reliability does (the minf below); the ledger weight can't lift it.
				if card_ref.get("testimony_only", false) and card_ref.has("hearing_weight"):
					var told_cap: float = float(card_ref.hearing_weight)
					base_sighting_hw = minf(base_sighting_hw, told_cap)
					hearing = minf(hearing, told_cap)
				if adapted.has(id):
					adapted[id]["base_hearing_weight"] = base_sighting_hw
					adapted[id]["hearing_weight"] = hearing
			elif not shared and (facts[id].kind in ["sighting", "alibi", "own_face"] or anon_meeting) and adapted.has(id):
				if not ("learned" in owners[id] and facts[id].source == input.listener.id):
					var heard_as: float = Tuning.Workshop.SIGHTING_TRUST_BASE + Tuning.Workshop.SIGHTING_TRUST_SLOPE * best_trust
					adapted[id]["hearing_weight"] = clampf(float(adapted[id].get("hearing_weight", 1.0)) * heard_as, Tuning.Workshop.SIGHTING_HEARING_FLOOR, 1.0)
			# "I saw my own face" excuses its teller whoever they turn out to be, so only trust holds it back:
			# it's believed as far as they're trusted, and by someone who doesn't trust them, not at all
			# (Michael, Dec 23). The weight above gives half to anyone's word. Only the witness is certain.
			if facts[id].kind == "own_face" and adapted.has(id) and bool(adapted[id].get("no_face", false)):
				adapted[id]["base_hearing_weight"] = 0.0   # no face was worn that night (LiveActivity.mark_unworn_faces)
				adapted[id]["hearing_weight"] = 0.0
			elif facts[id].kind == "own_face" and adapted.has(id) and not ("learned" in owners[id] and facts[id].source == input.listener.id):
				var whole: float = float(adapted[id].get("base_hearing_weight", 0.0))
				if shared and whole > 0.0:
					# Trust when it was told (MindPodium._town_hears), less the doubt of its teller since. The base
					# is the belief before that doubt, as for a sighting.
					var kept: float = clampf(float(adapted[id].hearing_weight) / whole, 0.0, 1.0)
					var trusted: float = clampf((whole - rel_base) / rel_slope, 0.0, TOLD_NEVER_CERTAIN)
					adapted[id]["base_hearing_weight"] = trusted
					adapted[id]["hearing_weight"] = trusted * kept
				else:
					adapted[id]["hearing_weight"] = clampf(best_trust, 0.0, TOLD_NEVER_CERTAIN)
			if facts[id].kind == "own_face" and adapted.has(id) and adapted[id].has("face_left"):
				# After the Changeling's death, only as far as that death may be wrong (LiveActivity.mark_unworn_faces).
				# The witness's own is certain but for that.
				var own_seen: bool = "learned" in owners[id] and facts[id].source == input.listener.id
				for hw_key in ["hearing_weight", "base_hearing_weight"]:
					if own_seen or adapted[id].has(hw_key):
						adapted[id][hw_key] = (1.0 if own_seen else float(adapted[id][hw_key])) * float(adapted[id].face_left)
			if facts[id].kind not in ["info", "claim"]:
				continue
			var testimony: bool = adapted.get(id, {}).get("testimony_only", false)
			if testimony:
				var raw_w: float = player_weight
				if owners[id].any(func(owner): return owner == "learned" or owner.begins_with("reading:")):
					raw_w = 1.0
					var hw: float = -1.0
					for owner in owners[id]:
						if owner.begins_with("reading:"):
							hw = maxf(hw, clampf(ledger[owner.trim_prefix("reading:")].weight, 0.0, 1.0))
					if hw >= 0.0:
						raw_w = hw
				if shared:
					raw_w = maxf(raw_w if owners[id].any(func(owner): return owner == "learned" or owner.begins_with("reading:") or owner.begins_with("case:")) else 0.0, hearing)
				prepared.listener.reading_reliability[id] = minf(prepared.listener.reading_reliability[id], clampf(raw_w * (rel_base + rel_slope * best_trust), 0.05, 1.0))
				# A Night Watch account passed on in private is read as a sighting: the movement
				# model reads its hearing weight, not this reliability, so it takes the same
				# private-hearsay weight here (Codex on #602). Told at the meeting, it keeps
				# RELAY_WEIGHT.
				if adapted[id].get("private_relay", false) and str(adapted[id].get("kind", "")) == "sighting":
					adapted[id]["hearing_weight"] = prepared.listener.reading_reliability[id]
				continue
			if facts[id].kind == "claim":
				var claim_w: float = player_weight
				if claim_hearing >= 0.0:
					claim_w = claim_hearing
				if "learned" in owners[id] and facts[id].source == input.listener.id:
					claim_w = 1.0
				prepared.listener.reading_reliability[id] *= claim_w
				continue
			if facts[id].source == input.listener.id and "learned" in owners[id]:
				continue
			if not owners[id].any(func(owner): return owner == "learned" or owner == "public" or owner.begins_with("case:")) and owners[id].any(func(owner): return owner.begins_with("reading:")):
				var max_rw: float = 0.0
				for owner in owners[id]:
					if owner.begins_with("reading:"):
						max_rw = maxf(max_rw, float(ledger.get(owner.trim_prefix("reading:"), {}).get("weight", 0.0)))
					elif owner.begins_with("share:"):
						max_rw = maxf(max_rw, float(ledger.get(owner.trim_prefix("share:"), {}).get("weight", 0.0)))
				if max_rw <= 0.01:
					prepared.listener.reading_reliability[id] = 0.0
					continue
			var rel_scale: float = clampf(rel_base + rel_slope * best_trust, rel_base, 1.0)
			if shared and not owners[id].any(func(owner): return owner == "learned" or owner.begins_with("reading:") or owner.begins_with("case:")):
				rel_scale = clampf(rel_base + rel_slope * (best_trust * maxf(hearing, 0.35)), rel_base, 1.0)
			prepared.listener.reading_reliability[id] *= rel_scale
		# A reading the listener disbelieves outright (reliability 0) moves nothing. One reading
		# counts once however many copies are held: a Medium's relay of it shares its
		# logical_origin (Codex on #459), and the copies' routes combine as a card's own routes
		# do, at the best (_card_route_trust). In a fixed order.
		var by_origin: Dictionary = {}
		for id in rumours:
			if float(prepared.listener.reading_reliability.get(id, 1.0)) <= 0.0:
				continue
			var o: String = rumours[id].origin
			if not by_origin.has(o) or float(rumours[id].trust) > float(by_origin[o].trust):
				by_origin[o] = rumours[id]
		var held_rumours: Array = []
		var origins: Array = by_origin.keys()
		origins.sort()
		for o in origins:
			held_rumours.append(by_origin[o])
		SourceDoubt.apply_sleepwalk_doubt(prepared.view, held_rumours, str(input.listener.id))
		_add_player_words(prepared, presentations, withdrawn, owners, player_weight, input.get("now", {}))
		var lies: Array = lied_about_me(prepared, facts, owners, ledger, str(input.listener.id))
		if not lies.is_empty():
			prepared.listener.knowledge["evil"] = lies
	return {"ready": issues.is_empty(), "empty": facts.is_empty() and circumstantial_hubs.is_empty() and preload("res://workshop/public_evidence.gd").factors(prepared.view).is_empty() and not prepared.view.get("chronology", {}).has("curse"), "issues": issues, "owned": owned if issues.is_empty() else {},
		"prepared": prepared, "facts": facts.keys(), "owners": owners, "quotations": quotations, "input": input,
		"marked_questions": marked_questions, "circumstantial_hubs": circumstantial_hubs}

static func supported(receipt: Dictionary) -> bool:
	if receipt.get("kind") == "info" and receipt.get("content", {}).get("role") == "medium":
		var item: Dictionary = receipt.content.get("data", {}).get("item", {})
		return item.get("type") in ["reading", "sighting", "home", "guard", "gift", "burden"]
	return (receipt.get("kind") == "info" and receipt.get("content", {}).get("role") in Assess.ROLES) or (receipt.get("kind") == "claim" and receipt.content.get("role") in Assess.C.GOOD_ROLES) or (receipt.get("kind") == "sighting" and receipt.observed_at.phase in ["morning", "afternoon", "evening", "night"]) or (receipt.get("kind") in ["alibi", "own_face"] and receipt.observed_at.phase == "night") or receipt.kind in ["conversation", "home", "work", "haunt", "trait", "bond", "totem", "trace", "vigil", "quiet", "death", "execution", "martyr", "knell", "secret", "silenced", "refusal", "hint", "nomination", "ward", "scorched_sigil", "watch_log", "claim_withdrawn"]

static func endorsed_facts(snapshot: Dictionary, number: int, path: Array = []) -> Array:
	if number in path or path.size() >= 64:
		return []
	if snapshot.board_map.has(str(number)):
		return [snapshot.board_map[str(number)]]
	var arguments: Array = snapshot.arguments.filter(func(a): return a.board_number == number)
	if arguments.is_empty():
		return []
	if arguments[0].has("workshop_case"):
		var value: Dictionary = arguments[0].workshop_case
		var assigned: Array = []
		var endorsed: Array = []
		for line in value.get("lines", []):
			assigned.append_array(line.cards)
			if line.get("relation", "supports") == "supports":
				for id in line.cards:
					if id not in endorsed:
						endorsed.append(id)
		for id in value.cards:
			if id not in assigned and id not in endorsed:
				endorsed.append(id)
		return endorsed
	var result: Array = []
	for child in arguments[0].supports:
		for id in endorsed_facts(snapshot, child, path + [number]):
			if id not in result:
				result.append(id)
	return result

## Same original facts and credibility inputs as the applied union. A scoped claim
## is assessed against the other learned reports, without applying a second vector.
## own_only (premises pass, step 0b): judge the case on its own cards plus the listener's own
## readings, leaving out hearsay and other holdings. The trust reward uses this, so the player
## is rewarded for what they argued, and the preview (which can't know hearsay) stays fair.
static func response(plan: Dictionary, snapshot: Dictionary, baseline: Dictionary, own_only: bool = false) -> Dictionary:
	var scoped = Assess.prepare(snapshot)
	if not plan.ready or not scoped.ready:
		return {}
	var view: Dictionary = scoped.view.duplicate(true)
	view.world_options = plan.prepared.view.world_options.duplicate(true)
	if plan.prepared.view.get("live_activity", false):
		view["live_activity"] = true
	var prepared_cards: Dictionary = {}
	for card in plan.prepared.view.cards:
		prepared_cards[card.id] = card
	for i in range(view.cards.size()):
		var cid: String = view.cards[i].id
		if prepared_cards.has(cid):
			for k in ["hearing_weight", "via_player_only"]:
				if prepared_cards[cid].has(k):
					view.cards[i][k] = prepared_cards[cid][k]
	var me: String = str(plan.prepared.listener.get("id", ""))
	var own_reading := func(card: Dictionary) -> bool:
		return str(card.get("kind", "")) == "report" and str(card.get("source", "")) == me
	for card in plan.prepared.view.cards:
		if own_only and not own_reading.call(card):
			continue
		if not view.cards.any(func(c): return c.id == card.id):
			view.cards.append(card.duplicate(true))
	var listener: Dictionary = plan.prepared.listener.duplicate(true)
	listener.suspicion = baseline.duplicate(true)
	# A scoped explanation uses the union's current commitment. It cannot adopt a
	# second, stronger commitment just because a different headline was asked.
	listener["fixed_theory_decisions"] = {}
	for key in listener.theories:
		if listener.theories[key].has("decision"):
			listener.fixed_theory_decisions[key] = listener.theories[key].decision.duplicate(true)
	for card in view.cards:
		if not listener.reading_reliability.has(card.id):
			listener.reading_reliability[card.id] = scoped.listener.reading_reliability.get(card.id, 1.0)
	var endorsed = endorsed_facts(snapshot, snapshot.root)
	listener.knowledge["presented_reports"] = snapshot.selected.duplicate()
	listener.knowledge.presented_reports.sort()
	listener.knowledge.own_reports = plan.facts.filter(func(id): return id not in endorsed)
	if own_only:
		var own_ids: Array = view.cards.filter(func(c): return own_reading.call(c)).map(func(c): return c.id)
		listener.knowledge.own_reports = listener.knowledge.own_reports.filter(func(id): return id in own_ids)
		if listener.knowledge.has("attention_reports"):
			listener.knowledge.attention_reports = listener.knowledge.own_reports.duplicate()
	if listener.get("reasoning_mode", "full") == "bounded":
		for id in listener.knowledge.own_reports:
			if id not in scoped.case.cards:
				scoped.case.cards.append(id)
	# The reply's effects are never applied: the union evaluated in the belief refresh
	# owns them. Reuse its commitments (fixed decisions above) and compute only the
	# headline's own effect, which the reply text reads.
	return Jury.evaluate(view, scoped.case, listener, {"headline_only": true})
