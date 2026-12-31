## Building the plan's facts: adding and matching receipts, route trust, who lied about the
## listener, the player's own words and premise targets, plus the chain's preloads (split
## from `workshop/shared_ledger.gd`; part of SharedLedger's inheritance chain).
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
const BurdenCase = preload("res://workshop/burden_case.gd")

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

## Who passed a reading on to this listener, if they never heard it from its reader: {passer: when they
## said it, and "last" when they last did if they said it again}. Empty when they heard it from the reader too, or can't be sure who said it. Any of these
## people may have made it up, whoever it's about, so where all of them are evil it says nothing of its
## reader (Michael, Dec 23; seed 3003: the Demon gave the late Nisha a reading they never had, and the
## real Augur took Nisha for the liar). What the player presents counts as the player heard it.
static func passers(fact: Dictionary, fact_owners: Array, ledger: Dictionary, presentations: Dictionary, listener_id: String) -> Dictionary:
	var source: String = str(fact.get("source", ""))
	if str(fact.get("kind", "")) != "info" or source in ["", "player", "town", "evidence", listener_id]:
		return {}
	var out: Dictionary = {}
	var heard_reading: bool = fact_owners.any(func(o): return str(o).begins_with("reading:"))
	for owner in fact_owners:
		var key: String = owner.substr(owner.find(":") + 1)
		var told: Dictionary = {}
		if owner.begins_with("reading:"):
			var receipt: Dictionary = ledger.get(key, {}).get("meta", {}).get("workshop_receipts", {}).get(fact.id, {})
			told = receipt.get("passed_on", {})   # none: heard from its reader
		elif owner.begins_with("share:") or owner.begins_with("testimony:"):
			var teller: String = str(ledger.get(key, {}).get("meta", {}).get("workshop_teller", ""))
			told = {teller: {"day": int(ledger.get(key, {}).get("day", fact.observed_at.day)), "phase": "evening"}}
		elif owner.begins_with("claim:"):
			# Gossip about a named reader tells their gift with the reading, as one receipt (Social._deliver):
			# the reading's own entry says who it came from (Codex on #1376).
			if heard_reading:
				continue
			var card: Dictionary = ledger.get(key, {}).get("meta", {}).get("workshop_card", {})
			told = {str(card.get("provenance", {}).get("via", "")): {"day": int(ledger.get(key, {}).get("day", fact.observed_at.day)), "phase": "evening"}}
		elif owner.begins_with("case:"):
			var presented: Dictionary = presentations.get(key, presentations.get(int(key) if key.is_valid_int() else key, {}))
			for receipt in presented.get("evidence", []):
				if str(receipt.get("id", "")) == str(fact.id):
					for heard in receipt.get("disclosures", []):
						_also_told(told, str(heard.get("via", "")), heard.get("at", {}))
		for via in told:
			if str(via) in ["", source, "player", "town"]:
				return {}
			_also_told(out, via, told[via])
			_also_told(out, via, told[via].get("last", told[via]))
		if told.is_empty():
			return {}
	return out

## Adds a telling by `via` to `tellings`, {who: when they first said it, and "last" when they last did}.
static func _also_told(tellings: Dictionary, via: String, at: Dictionary) -> void:
	var said: Dictionary = Assess.Evidence.stamp(at)
	var when := func(d: Dictionary) -> int: return Assess.Chronology.tick(d)
	if not tellings.has(via):
		tellings[via] = said
		return
	var had: Dictionary = tellings[via]
	var had_last: Dictionary = had.get("last", had)
	var first: Dictionary = said if when.call(said) < when.call(had) else {"day": had.day, "phase": had.phase}
	var last: Dictionary = said if when.call(said) > when.call(had_last) else {"day": had_last.day, "phase": had_last.phase}
	tellings[via] = first.duplicate()
	if when.call(last) > when.call(first):
		tellings[via]["last"] = last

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
		if BurdenCase.is_holds(conclusion):
			entry["holds"] = true   # weighed by its evidence (_add_holder_word), not the player's word alone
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
		if lie_words:
			var accused: Array = accused_by(presentations[key])
			for claim in lie_claims(view, presentations[key]):
				if claim.liar in accused:
					continue
				_add_lie_word(prepared, claim, str(key), owners, added, now)
		for claim in secret_claims(presentations[key]):
			if claim.target not in people or claim.mod not in allowed:
				continue  # a secret this case can't have says nothing about its worlds
			if claim.get("holds", false):
				_add_holder_word(prepared, claim, str(key), presentations[key], owners, added, now)
				continue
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

static func lie_word_id(liar: String) -> String:
	return "word:lie:%s" % liar

## The readings a presentation calls lies, as [{liar, card}]. On a Medium's relay the liar is whoever the call names:
## the Medium (the passing-on) or the dead teller. The card carries when they told it, as `lied_at`: a Medium's lie is
## told the night of the relay, not of the reading (Codex on #1551). An NPC's defence isn't here: it's no word of the player's.
static func lie_claims(view: Dictionary, presented: Dictionary) -> Array:
	var out: Array = []
	for argument in presented.get("arguments", []):
		var calls: Dictionary = argument.get("workshop_case", {}).get("reading_challenges", {})
		for id in calls:
			if str(calls[id].get("mode", "")) != "lying" or out.any(func(o): return str(o.card.id) == str(id)):
				continue
			var card: Dictionary = preload("res://workshop/solver.gd").card_by_id(view, str(id))
			if card.get("kind", "") != "report" or card.get("testimony_only", false):
				continue
			var passing: bool = card.has("relay_source") and str(calls[id].get("attribution", "")) == "transmission"
			card = card.duplicate(true)
			card["lied_at"] = card.get("relay_observed_at", {}) if passing else card.get("observed_at", {})
			out.append({"liar": str(card.relay_source if passing else card.get("source", "")), "card": card})
	return out

## Premises that accuse the person they name.
const ACCUSING = ["evil", "demon", "suspicious", "lied", "notrole"]

## Whom a presentation accuses, in any case it holds. A lie call on one of their own readings adds no word: "X is evil, because I say X lied"
## is only the player's opinion of X. It would also make the one accused the likelier liar where a report is doubted against a home alibi
## (Michael, Nov 10 and 30; test_workshop_vote_and_alibi). Left out by his decision (Michael, Dec 27; #1551).
static func accused_by(presented: Dictionary) -> Array:
	var out: Array = []
	for argument in presented.get("arguments", []):
		var said: Dictionary = argument.get("conclusion", {})
		if str(said.get("type", "")) in ACCUSING:
			out.append(str(said.get("target", Assess._target(said))))   # a Workshop case says `target`, a presented one `a`
	return out

## Tests and tools: the lie calls with and without the player's word.
static var lie_words: bool = true

## "X lied" as the player's word: X is evil and what the reading says isn't so (Michael, Dec 27), worth the same small
## push as "X holds burden B" (_add_holder_word). One word per teller, whatever number of their readings are called
## lies: each says again that they're evil, so a word for each would count that over and over.
static func _add_lie_word(prepared: Dictionary, claim: Dictionary, key: String, owners: Dictionary, added: Array, now: Dictionary) -> void:
	var view: Dictionary = prepared.view
	if claim.liar == str(prepared.listener.get("id", "")) or not view.people.any(func(p): return p.id == claim.liar):
		return   # a listener knows whether it lied
	# `believes_lies`: the called readings this listener takes for lies already (WorkshopCanvas.if_believed). Their word is as good as proof
	# and stands apart, so an earlier case's call on another of the teller's readings keeps its usual push (Codex on #1551).
	var believed: bool = str(claim.card.id) in prepared.listener.get("believes_lies", [])
	var id: String = lie_word_id(claim.liar) + (":believed" if believed else "")
	if not owners.has(id):
		owners[id] = []
	if ("case:" + key) not in owners[id]:
		owners[id].append("case:" + key)
	if id in added:
		for c in view.cards:
			if c.id == id and not c.lies.any(func(r): return r.id == claim.card.id):
				c.lies.append(claim.card.duplicate(true))
				c.lies.sort_custom(func(a, b): return str(a.id) < str(b.id))
				c.data.lies = c.lies.map(func(r): return r.id)
		return
	added.append(id)
	var at: Dictionary = now if not now.is_empty() else {"day": int(view.get("day", 0)), "phase": "morning"}
	view.cards = view.cards + [{"id": id, "fact_id": id, "kind": "report", "role": "rumormonger", "source": "player",
		"testimony_only": true, "player_word": true, "night": -1, "observed_at": at.duplicate(true), "reported_at": at.duplicate(true),
		"data": {"pair": [claim.liar], "lies": [claim.card.id]}, "lies": [claim.card.duplicate(true)], "liar": claim.liar,
		"text": "The Demonologist says %s lied." % _name(view, claim.liar)}]
	prepared.listener.reading_reliability[id] = 1.0 if believed else BurdenCase.reliability_for(BurdenCase.push_odds(float(prepared.listener.get("player_credibility", 0.5))))
	if id not in prepared.case.cards:
		prepared.case.cards = prepared.case.cards + [id]

static func holder_word_id(target: String, mod: String) -> String:
	return "word:holds:%s:%s" % [target, mod]

## "X holds burden B" as a presented case argues it (workshop/burden_case.gd): the push card, held and counted like
## the player's word above, and the full card, in the view only, which Connections.items reads as context.
## Two cases arguing the same holder make one word, at the stronger one's strength.
static func _add_holder_word(prepared: Dictionary, claim: Dictionary, key: String, presented: Dictionary, owners: Dictionary, added: Array, now: Dictionary) -> void:
	var view: Dictionary = prepared.view
	# A listener who'd know its own burden isn't told it: own_burden settles that. One it could carry unawares
	# (the Delusional) it hears about like anyone's.
	if claim.target == str(prepared.listener.get("id", "")) and claim.mod not in Assess.HIDDEN_BURDENS:
		return
	var id: String = holder_word_id(claim.target, claim.mod)
	var kept: Dictionary = presented.get("burden_strength", {}).get(id, {})
	var ratio: float = float(kept.get("ratio", 1.0))
	if ratio < 1.0 - 1e-6:
		return   # its own evidence says otherwise, so the player's word counts for nothing (Michael, Dec 23)
	var push: float = BurdenCase.push_odds(float(prepared.listener.get("player_credibility", 0.5)))
	var full: String = BurdenCase.full_id(id)
	if not owners.has(id):
		owners[id] = []
	if ("case:" + key) not in owners[id]:
		owners[id].append("case:" + key)
	if id in added:
		var worth: float = BurdenCase.reliability_for(ratio * push)
		if worth > float(prepared.listener.reading_reliability.get(full, 0.0)):
			prepared.listener.reading_reliability[full] = worth
			for c in view.cards:
				if c.id == full:
					c["rests_on"] = kept.get("new", []).duplicate()
		return
	added.append(id)
	var at: Dictionary = now if not now.is_empty() else {"day": int(view.get("day", 0)), "phase": "morning"}
	var card = {"id": id, "fact_id": id, "kind": "report", "role": "rumormonger", "source": "player",
		"testimony_only": true, "player_word": true, "night": -1, "observed_at": at.duplicate(true), "reported_at": at.duplicate(true),
		"data": {"pair": [claim.target], "secret": claim.mod}, "holds": claim.target,
		"text": "The Demonologist says %s holds a burden: %s." % [_name(view, claim.target), Assess.C.secret_name(claim.mod)]}
	var context: Dictionary = card.duplicate(true)
	context.merge({"id": full, "fact_id": full, "context_only": true, "push": id, "rests_on": kept.get("new", []).duplicate()}, true)
	prepared.listener.reading_reliability[id] = BurdenCase.reliability_for(push)
	prepared.listener.reading_reliability[full] = BurdenCase.reliability_for(ratio * push)
	view.cards = view.cards + [card, context]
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

## The cards only presented cases brought, as above, and whom any of those cases accuses (Recency.age_for; Michael, Dec 29).
static func brought_against(owners: Dictionary, presentations: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for id in owners:
		if owners[id].is_empty() or not owners[id].all(func(o): return str(o).begins_with("case:")):
			continue
		var whom: Array = []
		for o in owners[id]:
			for p in accused_by(presentations.get(str(o).trim_prefix("case:"), {})):
				if p != "" and not p in whom:
					whom.append(p)
		if not whom.is_empty():
			out[str(id)] = whom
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
