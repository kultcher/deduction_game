## Portable shared ownership plan. No NPC/World references and no additive case awards.
extends RefCounted
const Tuning = preload("res://sim/tuning.gd")
const Evidence = preload("res://workshop/live_evidence.gd")
const Assess = preload("res://workshop/live_assessment.gd")
const Jury = preload("res://workshop/jury.gd")
const Support = preload("res://workshop/support_model.gd")
const Theory = preload("res://workshop/theory.gd")
const ReasonAttribution = preload("res://workshop/reason_attribution.gd")
const Reasoner = preload("res://workshop/reasoner.gd")
const TimeModel = preload("res://workshop/chronology.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")
const Gifts = preload("res://sim/gifts.gd")

## `hearing` "private": an anonymous account passed on in private, not told at the meeting
## (live_assessment counts it in full; the ledger's trust in the teller is its discount).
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
		if entry.get("meta", {}).get("kind") in ["role_claim", "role_counter"] and entry.meta.get("how") != "own" and entry.meta.has("workshop_card") and supported(entry.meta.workshop_card):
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
				"suspicious": _root_type(presented) == "suspicious" and not str(key).begins_with("direct:"), "challenges": own_challenges})
	if with_cases:
		input.listener.connections["cases"] = input.listener.connections.get("nominations", []).duplicate(true) + stored_cases
		input.listener.connections["brought"] = brought_by_premise(owners, stored_cases)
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
		if preload("res://workshop/live_protection.gd").owns(entry, prepared.view.get("cards", [])):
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
		prepared.listener["per_card_source_trust"] = true
		var adapted = {}
		for card in prepared.view.cards:
			adapted[card.id] = card
		var seed_doubt: Dictionary = input.listener.get("source_doubt", input.listener.get("discounted", {}))
		var prep_doubt: Dictionary = SourceDoubt.derive({"ready": true, "prepared": prepared, "input": input, "owned": owned, "owners": owners}, ledger, seed_doubt).full
		var rumours: Dictionary = {}
		for id in facts:
			var card_ref: Dictionary = adapted.get(id, {})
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
			if shared and (facts[id].kind == "sighting" or anon_meeting or card_ref.get("admitted", false)):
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
			elif not shared and (facts[id].kind in ["sighting", "alibi"] or anon_meeting) and adapted.has(id):
				if not ("learned" in owners[id] and facts[id].source == input.listener.id):
					adapted[id]["hearing_weight"] = clampf(float(adapted[id].get("hearing_weight", 1.0)) * (Tuning.Workshop.SIGHTING_TRUST_BASE + Tuning.Workshop.SIGHTING_TRUST_SLOPE * best_trust), Tuning.Workshop.SIGHTING_HEARING_FLOOR, 1.0)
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
		mark_readings_about_me(prepared, facts, owners, ledger, str(input.listener.id))
	return {"ready": issues.is_empty(), "empty": facts.is_empty() and circumstantial_hubs.is_empty() and preload("res://workshop/public_evidence.gd").factors(prepared.view).is_empty() and not prepared.view.get("chronology", {}).has("curse"), "issues": issues, "owned": owned if issues.is_empty() else {},
		"prepared": prepared, "facts": facts.keys(), "owners": owners, "quotations": quotations, "input": input,
		"marked_questions": marked_questions, "circumstantial_hubs": circumstantial_hubs}

## A lie about me that I know is false (docs/design/lied_about_me.md, part 1): every claim the
## listener heard firsthand from its teller that its own knowledge proves false
## (SourceDoubt.innocent_share_of_claim >= 0), as knowledge.evil:
## [{person, innocent_share, night, card}], the smallest share kept per teller and night so a
## claim heard twice counts once. The judge counts the lie once, through the movement model's
## sighting contest (Michael, Dec 5); the jury reads knowledge.evil only for hard proof.
## Every sighting of such a lie is marked "known_lie" and heard at full weight (a Night Watch
## list keeps its reading reliability for now): it was certainly said, and whether its teller
## is honest is the question the contest weighs, so neither the trust it was taken in with nor
## a later doubt about its teller fades it (Michael, Dec 6; before, a lie from a half-trusted
## teller was half read as saying nothing, in every world). Firsthand: told at the meeting, or
## by the teller itself in private, or a reading or claim of its own, or the teller's card the player shows (it fires on the
## card's witness at full strength, Michael, Nov 30); never hearsay through someone else. Only a
## good listener's own nights count (an evil mind passes no own_burden, and its home is its
## cover's). A lie told while the Revenant's curse held is left out: the teller may have been
## the converted one, evil only then.
static func lied_about_me(prepared: Dictionary, facts: Dictionary, owners: Dictionary, ledger: Dictionary, listener_id: String) -> Array:
	var view: Dictionary = prepared.view
	if listener_id == "" or not view.get("own_burden", {}).has("self") or view.get("own_home", {}).get("nights", {}).is_empty():
		return []
	var curse: Dictionary = view.get("chronology", {}).get("curse", {})
	var best: Dictionary = {}
	for card in view.get("cards", []):
		var id: String = str(card.get("id", ""))
		if not facts.has(id) or not _firsthand(facts[id], card, owners.get(id, []), ledger, listener_id):
			continue
		var share: float = SourceDoubt.innocent_share_of_claim(view, card, listener_id, prepared.listener)
		if share < 0.0:
			continue
		if not curse.is_empty():
			# When it was told: the original receipt keeps reported_at, which the adapted
			# sighting may not (Codex on #758).
			var told: Dictionary = facts[id] if facts[id].get("reported_at") is Dictionary else card
			var t: int = TimeModel.tick(TimeModel.statement_time(told))
			if t >= int(curse.get("from", 0)) and t < int(curse.get("until", 0)):
				continue
		var who: String = str(card.get("source", ""))
		var night: int = int(card.get("night", card.get("observed_at", {}).get("day", -1)))
		var k: String = "%s:%d" % [who, night]
		if str(card.get("kind", "")) == "sighting":
			card["known_lie"] = true
			card["hearing_weight"] = 1.0
			card["base_hearing_weight"] = 1.0
		if not best.has(k) or share < float(best[k].innocent_share) or (is_equal_approx(share, float(best[k].innocent_share)) and id < str(best[k].card)):
			best[k] = {"person": who, "innocent_share": share, "night": night, "card": id}
	var keys: Array = best.keys()
	keys.sort()
	return keys.map(func(k): return best[k])

## Readings about me that I may know are false (docs/design/lied_about_me.md, part 2b; Michael,
## Dec 6): every role reading the listener heard firsthand from its teller that points toward
## evil at it (Gifts.implicated: a pair, a group, a ping, a Martyr's target; a
## Night Watch list stays with lied_about_me, as a sighting), marked "reading_about_me" for
## _doubt_adjusted, which judges them with the refresh's own view (reading_lies). A good
## listener's only; a reading told while the Revenant's curse held is left out, as above.
static func mark_readings_about_me(prepared: Dictionary, facts: Dictionary, owners: Dictionary, ledger: Dictionary, listener_id: String) -> void:
	var view: Dictionary = prepared.view
	if listener_id == "" or not view.get("own_burden", {}).has("self"):
		return
	var curse: Dictionary = view.get("chronology", {}).get("curse", {})
	for card in view.get("cards", []):
		var id: String = str(card.get("id", ""))
		if str(card.get("kind", "")) != "report" or str(card.get("role", "")) in ["", "nightwatch"] or bool(card.get("quoted", false)) \
				or card.has("relay_source") or not listener_id in Gifts.implicated(card):
			continue
		if not facts.has(id) or not _firsthand(facts[id], card, owners.get(id, []), ledger, listener_id):
			continue
		if not curse.is_empty():
			var told: Dictionary = facts[id] if facts[id].get("reported_at") is Dictionary else card
			var t: int = TimeModel.tick(TimeModel.statement_time(told))
			if t >= int(curse.get("from", 0)) and t < int(curse.get("until", 0)):
				continue
		card["reading_about_me"] = true

## The readings about me (mark_readings_about_me) the listener's own judge proves false
## (SourceDoubt.reading_false_share, p_false at least LIE_PROVEN_MIN), added to knowledge.evil
## with kind "reading" and the judge's honest share as their innocent share. Judged on the
## refresh's adjusted view and listener, so its source doubt and baseline suspicion are the
## ones the refresh weighs. Knowledge only: the posterior is unchanged, and the Jury reads it
## for hard proof (one count, Michael, Dec 6).
static func reading_lies(prepared: Dictionary) -> void:
	var listener: Dictionary = prepared.listener
	var lies: Array = listener.get("knowledge", {}).get("evil", []).duplicate()
	var added: bool = false
	for card in prepared.view.get("cards", []):
		if not bool(card.get("reading_about_me", false)):
			continue
		var res: Dictionary = SourceDoubt.reading_false_share(prepared.view, card, listener)
		if res.is_empty() or float(res.p_false) < Tuning.Social.LIE_PROVEN_MIN:
			continue
		lies.append({"person": str(card.get("source", "")), "innocent_share": float(res.honest_share), "p_false": float(res.p_false),
			"night": int(card.get("night", card.get("observed_at", {}).get("day", -1))), "card": str(card.get("id", "")), "kind": "reading"})
		added = true
	if added:
		listener.knowledge = listener.get("knowledge", {}).duplicate()
		listener.knowledge["evil"] = lies

## Whether the listener heard `fact` from its own teller: an owner that isn't hearsay through
## someone else (_card_route_trust's routes).
static func _firsthand(fact: Dictionary, card: Dictionary, fact_owners: Array, ledger: Dictionary, listener_id: String) -> bool:
	var source: String = str(fact.get("source", ""))
	if source == "" or source == listener_id:
		return false
	var prov = fact.get("provenance", {})
	var relay_src: String = str(card.get("relay_source", prov.get("via", "") if prov is Dictionary else ""))
	if relay_src != "" and relay_src != source:
		return false
	for owner in fact_owners:
		if owner in ["learned", "public"] or owner.begins_with("reading:") or owner.begins_with("claim:") or owner.begins_with("defence:") or owner.begins_with("case:"):
			return true
		if owner.begins_with("share:") or owner.begins_with("testimony:"):
			var eid: String = owner.substr(owner.find(":") + 1)
			var teller: String = str(ledger.get(eid, {}).get("meta", {}).get("workshop_teller", ""))
			if teller == "" or teller == source:
				return true
	return false

static func supported(receipt: Dictionary) -> bool:
	if receipt.get("kind") == "info" and receipt.get("content", {}).get("role") == "medium":
		var item: Dictionary = receipt.content.get("data", {}).get("item", {})
		return item.get("type") in ["reading", "sighting", "home", "guard"]
	return (receipt.get("kind") == "info" and receipt.get("content", {}).get("role") in Assess.ROLES) or (receipt.get("kind") == "claim" and receipt.content.get("role") in Assess.C.GOOD_ROLES) or (receipt.get("kind") == "sighting" and receipt.observed_at.phase in ["morning", "afternoon", "evening", "night"]) or (receipt.get("kind") == "alibi" and receipt.observed_at.phase == "night") or receipt.kind in ["conversation", "home", "work", "haunt", "trait", "bond", "totem", "trace", "vigil", "quiet", "death", "execution", "martyr", "knell", "secret", "silenced", "refusal", "hint", "vote", "ward", "scorched_sigil", "watch_log"]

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

## Inputs for deferred reason attribution from the most recent evaluate() call.
static var last_reason_ctx: Dictionary = {}
## The doubt-adjusted view and listener the last belief refresh started weighing with
## (_doubt_adjusted), kept only while `keep_adjusted` is set: for WorkshopOwnership's
## self-doubt to weigh a good NPC's own readings the same way without copying the whole plan
## again. {} when the last evaluate returned early.
static var last_adjusted: Dictionary = {}
static var keep_adjusted: bool = false

## Premises pass step 2: a presented "X holds secret S" premise (the root, or a premise
## inside the case) is the player's word: one card per (X, S), a secret reading of X alone
## told by the player, so it counts like any card heard only from them (their credibility
## sets its reliability) and an evil, impaired or Delusional reader can't explain it away.
## The secret claims a presentation makes, as [{target, mod}].
static func secret_claims(presented: Dictionary) -> Array:
	var out: Array = []
	var add := func(conclusion: Dictionary) -> void:
		# "is Marked" is its own premise in the burdens prototype, and the same word.
		var ctype: String = str(conclusion.get("type", ""))
		if ctype != "secret_mod" and ctype != "marked":
			return
		var target: String = Assess._target(conclusion)
		var mod: String = "marked" if ctype == "marked" else str(conclusion.get("mod", ""))
		if target == "" or mod == "":
			return
		var entry = {"target": target, "mod": mod}
		if entry not in out:
			out.append(entry)
	for argument in presented.get("arguments", []):
		if int(argument.get("board_number", -998)) == int(presented.get("root", -999)):
			add.call(argument.get("conclusion", {}))
		for claim in argument.get("workshop_case", {}).get("arguments", []):
			add.call(claim.get("case", {}).get("conclusion", {}))
	return out

static func _name(view: Dictionary, id: String) -> String:
	for p in view.get("people", []):
		if p.id == id:
			return str(p.get("name", id))
	return id

static func player_word_id(target: String, mod: String) -> String:
	return "word:secret:%s:%s" % [target, mod]

## Tests compare a case with and without the player's word on the same cards.
static var player_words: bool = true

static func _add_player_words(prepared: Dictionary, presentations: Dictionary, withdrawn: Dictionary, owners: Dictionary, player_weight: float, now: Dictionary) -> void:
	if not player_words:
		return
	var view: Dictionary = prepared.view
	var people: Array = view.get("people", []).map(func(p): return p.id)
	var allowed: Array = view.get("world_options", {}).get("modifiers", [])
	var added: Array = []
	for key in presentations:
		if withdrawn.has(key) or withdrawn.has(str(key)):
			continue
		for claim in secret_claims(presentations[key]):
			if claim.target not in people or claim.mod not in allowed:
				continue  # a secret this case can't have says nothing about its worlds
			var id: String = player_word_id(claim.target, claim.mod)
			if not owners.has(id):
				owners[id] = []
			if ("case:" + str(key)) not in owners[id]:
				owners[id].append("case:" + str(key))
			if id in added:
				continue
			added.append(id)
			var at: Dictionary = now if not now.is_empty() else {"day": int(view.get("day", 0)), "phase": "morning"}
			var card = {"id": id, "fact_id": id, "kind": "report", "role": "rumormonger", "source": "player",
				"testimony_only": true, "player_word": true, "night": -1, "observed_at": at.duplicate(true), "reported_at": at.duplicate(true),
				"data": {"pair": [claim.target], "secret": claim.mod},
				"text": "The Demonologist says %s carries a hidden burden: %s." % [_name(view, claim.target), Assess.C.secret_name(claim.mod)]}
			var word_rel: float = player_weight
			for vc in view.cards:
				if vc.get("kind", "") == "secret_claim" and not vc.get("quoted", false) and str(vc.get("subject", "")) == claim.target and str(vc.get("data", {}).get("secret_kind", "")) == claim.mod:
					word_rel = player_weight * Tuning.Workshop.PLAYER_WORD_CLAIMED_SCALE
					break
			prepared.listener.reading_reliability[id] = word_rel
			# A new array, so Solver.card_by_id's index sees the card.
			view.cards = view.cards + [card]
			if id not in prepared.case.cards:
				prepared.case.cards = prepared.case.cards + [id]

static func _root_type(presented: Dictionary) -> String:
	for argument in presented.get("arguments", []):
		if int(argument.get("board_number", -998)) == int(presented.get("root", -999)):
			return str(argument.get("conclusion", {}).get("type", ""))
	return ""

## Premise centring, option B: the cards only presented cases brought, and whose premise
## each serves: {card id: [targets]}. A card is brought while every owner of it is a case
## that argues about someone's alignment (premise_targets); held any other way (the
## listener's own reading, hearsay, the public record) it isn't, and it stays brought after
## its case fades until then (the lens stays). A withdrawn case owns nothing. A case with no
## alignment target (Marked, conflict) among its owners leaves the card unshaped.
static func brought_by_premise(owners: Dictionary, stored_cases: Array) -> Dictionary:
	var Cn = load("res://workshop/connections.gd")
	var target_of: Dictionary = {}
	for sc in stored_cases:
		target_of[str(sc.get("key", ""))] = Cn.case_targets(sc)
	var out: Dictionary = {}
	for id in owners:
		var by: Array = owners[id]
		if by.is_empty() or not by.all(func(o): return str(o).begins_with("case:") and not target_of.get(str(o), []).is_empty()):
			continue
		var targets: Array = []
		for o in by:
			for t in target_of[str(o)]:
				if t not in targets:
					targets.append(t)
		out[str(id)] = targets
	return out

## The alignment targets a presentation argued about: its root premise (every argument for
## a direct accuse / defend), when its type asks an alignment question about a person.
static func premise_targets(key: String, presented: Dictionary) -> Array:
	var named: Array = []
	for argument in presented.get("arguments", []):
		var is_root: bool = int(argument.get("board_number", -998)) == int(presented.get("root", -999))
		if not is_root and not key.begins_with("direct:"):
			continue
		if str(argument.get("conclusion", {}).get("type", "")) not in Tuning.Workshop.PREMISE_ALIGNMENT_TYPES:
			continue
		var target: String = Assess._target(argument.conclusion)
		if target != "" and target not in named:
			named.append(target)
	return named

## honest_doubt: SourceDoubt.derive's "honest" map, for the role check (empty: none).
## dishonest_doubt: its "dishonest" map (doubt a teller is dishonest), for unnamed accounts;
## null: inferred from source_doubt less honest_doubt.
static func evaluate(plan: Dictionary, suspicion: Dictionary, source_doubt: Dictionary = {}, sighting_doubt: Dictionary = {}, honest_doubt: Dictionary = {}, dishonest_doubt = null) -> Dictionary:
	if not SolverBackend.profiling_enabled:
		return _evaluate_impl(plan, suspicion, source_doubt, sighting_doubt, honest_doubt, dishonest_doubt)
	var _st: int = SolverBackend.begin_stage("outer_prep")
	var _res: Dictionary = _evaluate_impl(plan, suspicion, source_doubt, sighting_doubt, honest_doubt, dishonest_doubt)
	SolverBackend.end_stage(_st)
	return _res

static func _evaluate_impl(plan: Dictionary, suspicion: Dictionary, source_doubt: Dictionary = {}, sighting_doubt: Dictionary = {}, honest_doubt: Dictionary = {}, dishonest_doubt = null) -> Dictionary:
	if not plan.ready:
		return {}
	if plan.empty:
		return {"effects": {}}
	var prepared: Dictionary = _doubt_adjusted(plan, suspicion, source_doubt, sighting_doubt, honest_doubt, dishonest_doubt)
	# Its listener before the evaluation updates it (the view isn't changed).
	if keep_adjusted:
		last_adjusted = {"view": prepared.view, "listener": prepared.listener.duplicate(true)}
	# No headline: the union only asks how every suspicion moves (Jury.refresh).
	return _evaluate_adjusted(plan, prepared, suspicion)

## One question (`conclusion`, e.g. a secret) asked of the listener's own evidence the way
## the belief refresh weighs it: the same doubt-adjusted cards, through the same attention
## and challenge machinery (Jury), not the raw prepared plan. Returns CaseEval's result
## ({prior, posterior, impossible, ...}), or {} when the plan isn't ready.
static func evaluate_question(plan: Dictionary, suspicion: Dictionary, source_doubt: Dictionary, sighting_doubt: Dictionary, conclusion: Dictionary, honest_doubt: Dictionary = {}, dishonest_doubt = null) -> Dictionary:
	if not plan.get("ready", false) or plan.get("empty", false):
		return {}
	var prepared: Dictionary = _doubt_adjusted(plan, suspicion, source_doubt, sighting_doubt, honest_doubt, dishonest_doubt)
	var question: Dictionary = prepared.case.duplicate(true)
	question.conclusion = conclusion.duplicate(true)
	var res: Dictionary = Jury.evaluate(prepared.view, question, prepared.listener, {"headline_only": true})
	return res.get("case_eval", {})

## The plan's prepared view and listener with source and sighting doubt applied.
static func _doubt_adjusted(plan: Dictionary, suspicion: Dictionary, source_doubt: Dictionary, sighting_doubt: Dictionary, honest_doubt: Dictionary = {}, dishonest_doubt = null) -> Dictionary:
	var eff_sighting_doubt: Dictionary = sighting_doubt if not sighting_doubt.is_empty() else source_doubt
	var prev_doubt: Dictionary = plan.input.listener.get("source_doubt", plan.input.listener.get("discounted", {}))
	var prepared: Dictionary = plan.prepared.duplicate(true)
	prepared.listener.suspicion = suspicion.duplicate(true)
	# The listener's honest doubt about each reading itself (honest_doubt: SourceDoubt's
	# "honest" map, by the reading's night or its source in general), which the role check
	# reads (CaseEval._doubted_role_fits). Caught lies, lying arguments and challenges, and
	# trust in the teller aren't in it: the role check already lets an evil teller lie in the
	# worlds where they are evil.
	var honest: Dictionary = {}
	prepared.listener["reading_doubt"] = honest
	var route_of: Dictionary = {}
	var source_of: Dictionary = {}
	prepared.listener["reading_route"] = route_of
	prepared.listener["reading_source_doubt"] = source_of
	for card in prepared.view.cards:
		if card.get("known_lie", false):
			continue # heard at full weight whatever its teller's doubt (lied_about_me)
		if card.get("testimony_only", false):
			# The teller's account is not a gift that poison can break, so a night's gift doubt
			# doesn't touch it (#599). A teller discredited outright (":*": caught lying, proved
			# evil, converted) is: its account counts for nothing it can't stand on (Beadle's
			# hidden sources, Nov 28).
			# Only the doubt that the teller is dishonest: an honest-error doubt on all its nights
			# (its own gift turned, a misled or unreliable argument: the "honest" map) says
			# nothing of someone else's account it passes on (Codex on #607).
			# derive keeps the dishonest share apart (its "dishonest" map: a caught lie stays even
			# under a stronger honest doubt, Codex on #607); without it, the doubt above the honest.
			var t_key: String = str(card.source) + ":*"
			var t_now: float = 0.0
			if dishonest_doubt is Dictionary:
				t_now = clampf(float(dishonest_doubt.get(t_key, 0.0)), 0.0, 1.0)
			else:
				t_now = clampf(float(source_doubt.get(t_key, 0.0)), 0.0, 1.0)
				if card.kind == "sighting":
					t_now = maxf(t_now, clampf(float(eff_sighting_doubt.get(t_key, 0.0)), 0.0, 1.0))
				if float(honest_doubt.get(t_key, 0.0)) >= t_now - 1e-9:
					t_now = 0.0
			if card.kind != "report":
				# A passed-on sighting, meeting or evening account (LiveAssessment.activity_card)
				# is weighed through its hearing weight (DayPresence, the evening model, the
				# night movement model; Codex on #607). A private one has none of its own (1.0);
				# a discredited teller's still falls with it (Beadle's hidden sources).
				card["hearing_weight"] = clampf(float(card.get("hearing_weight", 1.0)) * (1.0 - t_now), 0.0, 1.0)
			if prepared.listener.reading_reliability.has(card.id):
				# The prepared reliability carries no teller doubt (the route cap and the relay
				# weight only, combined by min in prepare), so it's applied here once (Codex, #607).
				prepared.listener.reading_reliability[card.id] = clampf(float(prepared.listener.reading_reliability[card.id]) * (1.0 - t_now), 0.0, 1.0)
			continue
		if card.has("relay_source"):
			prepared.listener.reading_reliability[card.accuracy_origin] = 1.0 - maxf(float(source_doubt.get("%s:%d" % [card.source, card.observed_at.day], 0.0)), float(source_doubt.get(card.source + ":*", 0.0)))
			var night_doubt: float = SourceDoubt.lookup(honest_doubt, str(card.source), int(card.observed_at.day))
			if night_doubt > 0.0:
				honest[card.id] = night_doubt
			var relay_source: String = card.relay_source
			var relay_day: int = card.relay_observed_at.day
			var relay_before: float = maxf(float(prev_doubt.get("%s:%d" % [relay_source, relay_day], 0.0)), float(prev_doubt.get(relay_source + ":*", 0.0)))
			var relay_after: float = maxf(float(source_doubt.get("%s:%d" % [relay_source, relay_day], 0.0)), float(source_doubt.get(relay_source + ":*", 0.0)))
			prepared.listener.reading_reliability[card.id] = prepared.listener.reading_reliability[card.id] * (1.0 - relay_after) / (1.0 - relay_before) if relay_before < 1.0 else 0.0
			continue
		if card.has("route_origin"):
			prepared.listener.reading_reliability[card.accuracy_origin] = 1.0 - maxf(float(source_doubt.get("%s:%d" % [card.source, card.observed_at.day], 0.0)), float(source_doubt.get(card.source + ":*", 0.0)))
			var night_doubt: float = SourceDoubt.lookup(honest_doubt, str(card.source), int(card.observed_at.day))
			if night_doubt > 0.0:
				honest[card.id] = night_doubt
			continue
		if card.kind == "sighting" and card.source not in ["", prepared.listener.id, "player", "evidence", "town"] and card.has("hearing_weight"):
			var s_now: float = maxf(float(eff_sighting_doubt.get("%s:%d" % [card.source, card.observed_at.day], 0.0)), float(eff_sighting_doubt.get(card.source + ":*", 0.0)))
			if card.has("base_hearing_weight"):
				card["hearing_weight"] = clampf(float(card.base_hearing_weight) * (1.0 - s_now), 0.0, 1.0)
			else:
				var s_prev: float = maxf(float(prev_doubt.get("%s:%d" % [card.source, card.observed_at.day], 0.0)), float(prev_doubt.get(card.source + ":*", 0.0)))
				var base_hw: float = float(card.hearing_weight) / (1.0 - s_prev) if s_prev < 1.0 else 0.0
				card["hearing_weight"] = clampf(base_hw * (1.0 - s_now), 0.0, 1.0)
			continue
		if card.kind != "report":
			continue # Impairment does not invalidate ordinary testimony/role claims.
		var doubt = maxf(float(source_doubt.get("%s:%d" % [card.source, card.observed_at.day], 0.0)), float(source_doubt.get(card.source + ":*", 0.0)))
		var honest_night: float = SourceDoubt.lookup(honest_doubt, str(card.source), int(card.observed_at.day))
		if honest_night > 0.0:
			honest[card.id] = honest_night
		# Keep hearing-route discount, replacing only the stale interval reliability.
		var previous = maxf(float(prev_doubt.get("%s:%d" % [card.source, card.observed_at.day], 0.0)), float(prev_doubt.get(card.source + ":*", 0.0)))
		var route_weight = prepared.listener.reading_reliability[card.id] / (1.0 - previous) if previous < 1.0 else 0.0
		prepared.listener.reading_reliability[card.id] = route_weight * (1.0 - doubt)
		# The two kept apart for CaseEval._with_reading_doubt: the route is how the reading was
		# heard, the source doubt what the listener holds against its teller.
		route_of[card.id] = route_weight
		source_of[card.id] = doubt
	reading_lies(prepared)
	return prepared

static func _evaluate_adjusted(plan: Dictionary, prepared: Dictionary, suspicion: Dictionary) -> Dictionary:
	var result = Jury.refresh(prepared.view, prepared.case, prepared.listener)
	var public_good: Array = preload("res://workshop/public_evidence.gd").known_good(plan.input.public_events, plan.input.people.map(func(p): return p.id))
	if prepared.view.get("chronology", {}).has("curse"):
		var curse: Dictionary = prepared.view.chronology.curse
		var active: bool = TimeModel.tick(plan.input.now) < curse.until
		var proofs: Array = preload("res://workshop/public_evidence.gd").martyr_receipts(plan.input.public_events, plan.input.people.map(func(p): return p.id))
		public_good = public_good.filter(func(person): return not active or person not in curse.yes_voters or proofs.any(func(proof): return person in proof.subjects and TimeModel.tick(proof.observed_at) >= curse.from))
	if not public_good.is_empty():
		result["public_good"] = public_good
	# A witnessed proof replaces its old native clear exactly. It is not another
	# capped .45 inference; the complete independent baseline stays retractable.
	for person in public_good:
		if person == prepared.listener.id or not result.effects.has(person):
			continue
		var effect: Dictionary = result.effects[person]
		effect.requested = -float(suspicion.get(person, 0.0))
		effect.after = 0.0
		effect.applied = effect.requested
		effect.delta = -effect.before
		effect.route = "public_fact"
		effect.posterior = 0.0
		effect.evil_agreement = 0.0
		effect.good_agreement = 1.0
	if prepared.listener.get("confidence_mode") == "persistence":
		# Registration is a separate theory, never an asserted identity or another
		# suspicion award. Retain questions already considered as evidence changes.
		prepared.listener.suspicion = suspicion.duplicate(true)
		var attention = Reasoner.prepare(prepared.view, prepared.case, prepared.listener)
		var targets: Array = plan.get("marked_questions", []).duplicate()
		var fact_key: Array = plan.facts.duplicate()
		fact_key.sort()
		for key in prepared.listener.theories:
			if key.ends_with("|marked") and key.get_slice("|", 0) not in targets:
				targets.append(key.get_slice("|", 0))
		for target in targets:
			var question: Dictionary = attention.case.duplicate(true)
			question.conclusion = {"type": "marked", "target": target, "at": prepared.case.conclusion.at}
			var scoped = attention.duplicate(true)
			scoped.case = question
			var reasoning = Support.explain(prepared.view, question, prepared.listener, scoped)
			var key = JSON.stringify(Evidence.canonical([fact_key, suspicion, prepared.listener.npc_trust,
				prepared.listener.reading_reliability, prepared.listener.knowledge, prepared.listener.insight,
				prepared.listener.confidence, target, reasoning.considered]))
			Theory.prepare(prepared.view, question, prepared.listener, reasoning, key)
	# Deferred reason attribution (purge 2a): the inputs go to a side slot, not the result,
	# so results stay comparable values. The caller reads it straight after evaluate().
	result["reasons"] = {}
	last_reason_ctx = {"inputs": result.get("reason_inputs", []), "owners": plan.get("owners", {}), "public_good": public_good}
	result.erase("reason_inputs")
	result["theories"] = prepared.listener.theories.duplicate(true)
	# Listener-mean-centered execution priority: bystanders at or below the listener's
	# live average receive 0.0, while joint-world standouts above listener_mean (plus at
	# most two non-tied top standouts clearing listener_mean + TOP_MARGIN) gain priority.
	var self_id: String = str(prepared.listener.get("id", ""))
	var people_list: Array = plan.get("input", {}).get("people", prepared.view.get("people", []))
	var alive_other_ids: Dictionary = {}
	for p in people_list:
		var pid: String = str(p.get("id", ""))
		if pid != "" and pid != self_id and bool(p.get("alive", true)):
			alive_other_ids[pid] = true
	var raw_posteriors = {}
	var sum_post: float = 0.0
	var count_post: int = 0
	for person in result.effects:
		var effect: Dictionary = result.effects[person]
		if effect.has("posterior"):
			var post_v: float = clampf(float(effect.posterior), 0.0, 1.0)
			raw_posteriors[person] = post_v
			if alive_other_ids.has(person):
				sum_post += post_v
				count_post += 1
	var listener_mean: float = sum_post / float(maxi(1, count_post))
	var top_margin: float = Tuning.Workshop.EXECUTION_PRIORITY_TOP_MARGIN
	var top_bonus: float = Tuning.Workshop.EXECUTION_PRIORITY_TOP_BONUS
	var qualifying_posts: Array = []
	for person in raw_posteriors:
		if alive_other_ids.has(person) and float(raw_posteriors[person]) >= listener_mean + top_margin:
			qualifying_posts.append(float(raw_posteriors[person]))
	qualifying_posts.sort()
	qualifying_posts.reverse()
	var bonus_floor: float = INF
	if not qualifying_posts.is_empty():
		var second_cut: float = float(qualifying_posts[mini(1, qualifying_posts.size() - 1)])
		var at_or_above: int = qualifying_posts.filter(func(v): return float(v) >= second_cut - 1e-6).size()
		bonus_floor = second_cut - 1e-6 if at_or_above <= 2 else second_cut + 1e-6
	var priorities = {}
	for person in raw_posteriors:
		var post_v: float = float(raw_posteriors[person])
		if not alive_other_ids.has(person) or post_v <= listener_mean + 1e-6:
			priorities[person] = 0.0
		else:
			var tb: float = top_bonus if post_v >= bonus_floor else 0.0
			priorities[person] = clampf((post_v - listener_mean) + tb, 0.0, 1.0)
	result["action"] = {
		"execution_priority": priorities,
		"listener_mean": listener_mean,
		"raw_posterior": raw_posteriors,
		"basis": "listener_mean_centered",
		"tuned": true,
	}
	return result

static func _add(facts: Dictionary, owners: Dictionary, receipt: Dictionary, owner: String) -> void:
	if not facts.has(receipt.id):
		facts[receipt.id] = receipt.duplicate(true)
	else:
		for path in receipt.get("provenance_paths", [receipt.get("provenance", {})]):
			if path not in facts[receipt.id].get("provenance_paths", []):
				if not facts[receipt.id].has("provenance_paths"):
					facts[receipt.id]["provenance_paths"] = []
				facts[receipt.id].provenance_paths.append(path.duplicate(true))
	if not owners.has(receipt.id):
		owners[receipt.id] = []
	if owner not in owners[receipt.id]:
		owners[receipt.id].append(owner)

static func _overlaps(entry: Dictionary, receipts: Array) -> bool:
	if entry.get("meta", {}).has("workshop_card"):
		return receipts.any(func(e): return e.id == entry.meta.workshop_card.id)
	var supports: Array = [entry.rel] if not entry.get("rel", []).is_empty() else []
	for justification in entry.get("justs", []):
		supports.append_array(justification.get("supports", []))
	for support in supports:
		if support.size() < 2 or (support.size() > 2 and support[2] != "reading"):
			continue
		if receipts.any(func(e): return e.kind == "info" and e.source == support[0] and (support[1] == -1 or e.observed_at.day == support[1])):
			return true
	return false

static func _withdrawn(entry: Dictionary, withdrawn: Dictionary) -> bool:
	for justification in entry.get("justs", []):
		for number in justification.get("workshop_cases", {}):
			if withdrawn.has(number):
				return true
	return false

static func _presented(entry: Dictionary, presentations: Dictionary) -> bool:
	for justification in entry.get("justs", []):
		for number in justification.get("workshop_cases", {}):
			if presentations.has(number):
				return true
	return false


static func _trust_lookup(who: String, listener_id: String, npc_trust: Dictionary, player_cred: float) -> float:
	if who == "" or who == listener_id or who == "town" or who == "evidence":
		return 1.0
	if who == "player":
		return player_cred
	return clampf(float(npc_trust.get(who, 0.5)), 0.0, 1.0) if npc_trust.has(who) else 1.0


static func _card_route_trust(fact: Dictionary, adapted_card: Dictionary, fact_owners: Array, ledger: Dictionary, listener_id: String, npc_trust: Dictionary, player_cred: float) -> Dictionary:
	var source: String = str(fact.get("source", ""))
	# An unnamed sighting or meeting (its witness hidden) is the teller's account: trusted as
	# far as the teller is (Codex on #602), not as unsourced evidence.
	var fc = fact.get("content", {})
	if source == "" and fc is Dictionary and fc.get("anonymous", false) and str(fact.get("kind", "")) in ["sighting", "conversation"]:
		source = str(fc.get("teller", ""))
	if source == "" or source == "town" or source == "evidence" or (source == listener_id and "learned" in fact_owners):
		return {"trust": 1.0, "via_player_only": false}
	var src_t: float = _trust_lookup(source, listener_id, npc_trust, player_cred)
	var prov = fact.get("provenance", {})
	var prov_via: String = str(prov.get("via", "")) if prov is Dictionary else ""
	var relay_src: String = str(adapted_card.get("relay_source", prov_via))
	var best_non_player: float = -1.0
	var best_player: float = -1.0
	for owner in fact_owners:
		if owner.begins_with("reading:") or owner.begins_with("claim:") or owner.begins_with("defence:") or owner.begins_with("share:") or owner.begins_with("testimony:"):
			var owner_eid: String = owner.substr(owner.find(":") + 1)
			if ledger.has(owner_eid) and float(ledger[owner_eid].get("weight", 1.0)) <= 0.01:
				continue
		if owner == "learned" or owner.begins_with("reading:") or owner.begins_with("claim:") or owner.begins_with("defence:"):
			if source == "player":
				best_player = maxf(best_player, player_cred)
			elif relay_src != "" and relay_src != source and relay_src != listener_id:
				var rt: float = 0.5 * (src_t + _trust_lookup(relay_src, listener_id, npc_trust, player_cred))
				if relay_src == "player":
					best_player = maxf(best_player, rt)
				else:
					best_non_player = maxf(best_non_player, rt)
			else:
				best_non_player = maxf(best_non_player, src_t)
		elif owner.begins_with("share:") or owner.begins_with("testimony:"):
			var eid: String = owner.substr(owner.find(":") + 1)
			var teller: String = str(ledger.get(eid, {}).get("meta", {}).get("workshop_teller", relay_src))
			var st: float = src_t
			if teller != "" and teller != source and teller != listener_id:
				st = minf(src_t, _trust_lookup(teller, listener_id, npc_trust, player_cred))
			if teller == "player" or source == "player":
				best_player = maxf(best_player, st)
			else:
				best_non_player = maxf(best_non_player, st)
		elif owner.begins_with("case:") or owner.begins_with("tell:"):
			var pt: float = player_cred if source == "player" else 0.5 * (src_t + player_cred)
			best_player = maxf(best_player, pt)
	if best_non_player >= 0.0:
		# An independent hearing owns this fact; a player restatement is not corroboration.
		return {"trust": best_non_player, "via_player_only": false}
	if best_player >= 0.0:
		return {"trust": best_player, "via_player_only": true}
	return {"trust": src_t, "via_player_only": source == "player"}
