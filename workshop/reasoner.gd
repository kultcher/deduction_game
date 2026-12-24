## Deterministic, bounded hypothesis testing. Never consumes the referee's worlds.
##
## Split across a chain (`reasoner_search` <- this file): this file keeps the attention side
## (profile, prepare and what a listener attends to) and direct_checks; every Reasoner.<fn> and
## static var still resolves here.
extends "res://workshop/reasoner_search.gd"

static var preparations: Dictionary = {}
static var reuse_preparations = true

## Test and measurement hook: every listener reads every card it holds (the connections
## suites' held cards, and the attended-against-held measurement). Off in play.
static var unlimited_cards = false

static func profile(insight: float) -> Dictionary:
	var result: Dictionary
	if insight < Tuning.Workshop.INSIGHT_LOW_CUTOFF:
		result = Tuning.Workshop.PROFILE_LOW.duplicate()
	elif insight < Tuning.Workshop.INSIGHT_MEDIUM_CUTOFF:
		result = Tuning.Workshop.PROFILE_MEDIUM.duplicate()
	else:
		result = Tuning.Workshop.PROFILE_HIGH.duplicate()
	if unlimited_cards:
		result.cards = 1000 # links, support and rival budgets are unchanged
	return result

## Developer inspection only (tools): when set, every prepare appends {listener, target,
## focused, pool, presented, considered} to captured. Off in play; it changes no result.
static var capture_attention: bool = false
static var captured: Array = []

static func prepare(view: Dictionary, value: Dictionary, listener: Dictionary) -> Dictionary:
	value = Solver.with_hanged_refuters(view, value)  # "was the Demon when hanged" refuted alike (Lantern)
	var inputs = [view, value, listener.get("reasoning_mode", "full"), listener.get("insight", 0.5),
		listener.get("npc_trust", {}), listener.get("suspicion", {}), listener.get("knowledge", {})]
	var key = hash(inputs)
	if reuse_preparations and preparations.has(key) and preparations[key].inputs == inputs:
		return preparations[key].result.duplicate(true)
	var result = _prepare(view, value, listener)
	if capture_attention:
		captured.append({"listener": str(listener.get("id", "")), "target": str(value.get("conclusion", {}).get("target", "")),
			"focused": listener.get("knowledge", {}).has("presented_reports"), "presented": listener.get("knowledge", {}).get("presented_reports", []).duplicate(),
			"pool": result.considered.size() + result.ignored.size(), "considered": result.considered.duplicate(), "profile": result.get("profile", "")})
	if reuse_preparations:
		if preparations.size() >= 256:
			preparations.erase(preparations.keys()[0])
		preparations[key] = {"inputs": inputs.duplicate(true), "result": result.duplicate(true)}
	return result

## A town home or work card (WorkshopBridge._town_profile): common knowledge, not evidence that
## competes for attention.
static func common_knowledge(card: Dictionary) -> bool:
	return str(card.get("kind", "")) == "context" and str(card.get("source", "")) == "town" and str(card.get("context_kind", "")) in ["home", "work"]

static func _prepare(view: Dictionary, value: Dictionary, listener: Dictionary) -> Dictionary:
	var full = Graph.compile_case(view, value)
	var limits = profile(listener.get("insight", 0.5))
	var bounded: bool = listener.get("reasoning_mode", "full") == "bounded"
	if bounded and listener.knowledge.has("attention_reports"):
		for id in listener.knowledge.get("own_reports", []):
			if id not in full.cards:
				full.cards.append(id)
	var cards = Solver.selected(view, full)
	var all_card_ids: Array = cards.map(func(c): return c.id)
	var personal: Array = listener.knowledge.get("attention_reports", listener.knowledge.get("own_reports", []))
	# The submission is in front of the listener. Insight limits connections and
	# rival search, not whether these observations are read. Everything else,
	# including private reports, competes for the remaining card budget.
	var focused: bool = listener.knowledge.has("presented_reports")
	var presented: Array = cards.filter(func(c): return c.id in listener.knowledge.get("presented_reports", [])).map(func(c): return c.id)
	var focus: Dictionary = _focus(view, full, listener, presented)
	var groups: Array = []
	var assigned: Array = []
	for line in value.get("lines", []):
		if line.relation == "supports":
			var roots = Graph.roots(value, line.cards).filter(func(id): return id in full.cards)
			if roots.is_empty():
				continue
			for r_id in roots.duplicate():
				for partner_id in _linked_counterparts(view, full, r_id, all_card_ids):
					if partner_id not in roots:
						roots.append(partner_id)
			assigned.append_array(roots)
			_add_group(view, groups, line.id, roots, focus, listener)
	var bg_ids: Array = listener.knowledge.get("own_reports", []) if focused and not value.get("lines", []).is_empty() else []
	var unassigned: Array = cards.filter(func(c): return c.id not in assigned and c.id not in bg_ids).map(func(c): return c.id)
	if not unassigned.is_empty():
		_add_group(view, groups, "", unassigned, focus, listener)
	groups.sort_custom(func(a, b): return a.score > b.score if not is_equal_approx(a.score, b.score) else a.key < b.key)
	var keep: Array = []
	var kept_lines: Array = []
	var connections: Array = []
	for i in range(groups.size()):
		if bounded and i >= limits.lines:
			continue
		keep.append_array(groups[i].cards)
		kept_lines.append_array(groups[i].ids)
		connections.append(groups[i].key)
	# Step 0b: in a focused pass (a presentation, and the belief update after one) the
	# listener's own gift readings are pinned outside the budget, like outside presentations.
	var pinned: Array = _own_readings(view, personal, presented, listener).filter(func(id): return id in all_card_ids) if focused and bounded else []
	var ranked: Array = cards.filter(func(c): return (c.id in keep or c.id in bg_ids) and c.id not in presented and c.id not in pinned and (focused or c.id not in personal) and not common_knowledge(c))
	ranked.sort_custom(func(a, b):
		var x = _salience(a, focus, listener, Domain.live(view))
		var y = _salience(b, focus, listener, Domain.live(view))
		return x > y if not is_equal_approx(x, y) else Solver.semantic_key(a) < Solver.semantic_key(b))
	var remaining: int = maxi(0, limits.cards - presented.size()) if focused else limits.cards
	keep = presented + pinned + ranked.slice(0, remaining if bounded else ranked.size()).map(func(c): return c.id)
	if not focused:
		for id in personal:
			if cards.any(func(c): return c.id == id) and id not in keep:
				keep.append(id)
	# The player's word on a secret (premises step 2) is a claim they made to this listener,
	# like a presented card: always in view, outside the budget.
	for c in cards:
		if c.get("player_word", false) and c.id not in keep:
			keep.append(c.id)
	# Common knowledge (Michael, Dec 15: NPCs know common knowledge from the start): the town's
	# home and work cards are background every mind holds, always in view and outside the card
	# budget, so they never push a reading or sighting out of attention.
	for c in cards:
		if common_knowledge(c) and c.id not in keep:
			keep.append(c.id)
	# Never attend to a challenged report, disputed alibi, or explained outing while
	# dropping the linked card that disproves or explains it.
	var idx_k: int = 0
	while idx_k < keep.size():
		var c_id: String = keep[idx_k]
		for partner_id in _linked_counterparts(view, full, c_id, all_card_ids):
			if partner_id not in keep:
				keep.append(partner_id)
		idx_k += 1
	var raw = value.duplicate(true)
	raw.cards = keep
	raw.derived = []
	raw.lines = raw.get("lines", []).filter(func(line): return line.relation == "supports" and line.id in kept_lines)
	for line in raw.lines:
		line.cards = Graph.roots(value, line.cards).filter(func(id): return id in keep)
	var attended = Graph.compile_case(view, raw)
	# Graph expansion must not reintroduce an unattended source or fault premise.
	attended.cards = keep
	# The refuters of "was the Demon when hanged" from the readings this listener attends to
	# (Codex on #356): a dropped Gravedigger reading refutes nothing.
	attended = Solver.with_hanged_refuters(view, attended, Solver.selected(view, attended), true)
	attended.lines = []
	return {"case": attended, "profile": limits.name if bounded else "Full",
		"limits": limits, "considered": keep, "ignored": cards.filter(func(c): return c.id not in keep).map(func(c): return c.id),
		"lines": kept_lines, "connections": connections,
		"ignored_lines": value.get("lines", []).filter(func(line): return line.relation == "supports" and line.id not in kept_lines).map(func(line): return line.id),
		"private_reports": personal.duplicate(),
		"private_checks": direct_checks(view, full, listener.knowledge)}

## The listener's own gift readings among `personal` (reports they received themselves).
static func _own_readings(view: Dictionary, personal: Array, presented: Array, listener: Dictionary) -> Array:
	var me: String = str(listener.get("id", ""))
	var out: Array = []
	for id in personal:
		if id in presented:
			continue
		var c: Dictionary = Solver.card_by_id(view, id)
		if not c.is_empty() and str(c.get("kind", "")) == "report" and str(c.get("source", "")) == me:
			out.append(id)
	return out

## People a card speaks about (the same keys as Jury._mentions, which this can't preload).
static func _mentions(card: Dictionary) -> Array:
	var out: Array = []
	for key in ["subject", "subjects", "target", "who"]:
		var v = card.get(key)
		if v is Array:
			out.append_array(v)
		elif v is String and v != "":
			out.append(v)
	var data = card.get("data", {})
	if data is Dictionary:
		for key in ["pair", "group", "seen", "nbrs", "trio", "target", "executed", "guarded", "nominator", "nominee"]:
			var v = data.get(key)
			if v is Array:
				out.append_array(v)
			elif v is String and v != "":
				out.append(v)
	return out

## Cards explicitly linked to disprove, challenge, or explain `card_id` stay bound to it
## so bounded attention cannot read a challenged claim while dropping its counter-evidence.
static func _linked_counterparts(view: Dictionary, full: Dictionary, card_id: String, available_ids: Array) -> Array:
	var result: Array = []
	var challenges: Dictionary = full.get("reading_challenges", {})
	if challenges.has(card_id):
		for sup_id in challenges[card_id].get("supports", []):
			if sup_id in available_ids and sup_id not in result:
				result.append(sup_id)
	for challenged_id in challenges:
		if card_id in challenges[challenged_id].get("supports", []) and challenged_id in available_ids and challenged_id not in result:
			result.append(challenged_id)
	for dispute in full.get("disputes", []):
		var reports: Array = dispute.get("reports", [])
		if card_id in reports:
			for other_id in reports:
				if other_id != card_id and other_id in available_ids and other_id not in result:
					result.append(other_id)
	var citations: Dictionary = full.get("citations", {})
	if not citations.is_empty():
		var card: Dictionary = Solver.card_by_id(view, card_id)
		var night: int = int(card.get("night", -1))
		if night >= 0:
			var subjects: Array = []
			if card.get("kind", "") == "sighting":
				subjects = card.get("subjects", [card.get("subject", "")])
			elif card.get("kind", "") == "report" and card.get("role", "") == "nightwatch":
				subjects = card.get("data", {}).get("seen", [])
			for subj in subjects:
				var key = "%s:%d" % [subj, night]
				var claim_id: String = citations.get(key, "")
				if claim_id != "" and claim_id in available_ids and claim_id not in result:
					result.append(claim_id)
	return result

static func _add_group(view: Dictionary, groups: Array, id: String, roots: Array, focus: Dictionary, listener: Dictionary) -> void:
	var facts: Array = roots.map(func(root): return Solver.semantic_key(Solver.card_by_id(view, root)))
	facts.sort()
	var key = JSON.stringify(facts)
	for group in groups:
		if group.key == key:
			group.ids.append(id)
			return
	groups.append({"ids": [id], "key": key, "cards": roots, "score": _group_score(view, roots, focus, listener)})

## How much a card asks to be attended to, against the focus ({target, named}: the premise's
## target and the people the presented cards name). Premises pass, step 0b: naming the
## target outweighs merely being a gift reading; a counted-group reading earns a little even
## when it leaves the target out, since the evil count is fixed (exclusion); trust in the
## source only breaks ties.
static func _salience(card: Dictionary, focus: Dictionary, listener: Dictionary, live: bool = false) -> float:
	var score = Tuning.Workshop.SALIENCE_BASE + listener.npc_trust.get(card.get("source", ""), 0.5) * Tuning.Workshop.SALIENCE_TRUST
	var gift: bool = card.get("kind", "") == "report" and (card.get("role", "") in GIFT_ROLES or (live and card.get("role", "") in LIVE_GIFT_ROLES))
	if gift:
		score += Tuning.Workshop.SALIENCE_GIFT
	var people: Array = _mentions(card)
	var target: String = str(focus.get("target", ""))
	var named: Dictionary = focus.get("named", {})
	if target != "" and target in people:
		score += Tuning.Workshop.SALIENCE_TARGET
	elif people.any(func(p): return named.has(p)):
		score += Tuning.Workshop.SALIENCE_NAMED
	elif gift and target != "" and card.get("role", "") in COUNTED_GROUP_ROLES:
		score += Tuning.Workshop.SALIENCE_EXCLUSION
	# Recency: older cards drift out of a bounded mind's attention; the town's topic of the
	# day draws it (sim/recency.gd).
	score += Recency.salience(card, people, listener.get("recency", {}), float(listener.get("insight", 0.5)))
	return score

## Gift readings (always), and those that count only in a live game.
const GIFT_ROLES = ["surveyor", "rumormonger", "diviner", "dowser", "clerk", "archivist", "seer"]
const LIVE_GIFT_ROLES = ["nightwatch", "gravedigger", "veteran", "lamplighter", "medium", "martyr", "sexton", "chronicler",
	"augur", "magistrate", "executor", "registrar", "warden", "monitor", "confessor", "psychologist"]
## Readings that count evil over a group or pair: they bear on anyone's odds through the
## fixed evil count, even people they don't name.
const COUNTED_GROUP_ROLES = ["diviner", "dowser", "surveyor", "seer", "clerk", "rumormonger", "archivist", "registrar"]

## The focus attention ranks against: the premise's target (the judging pass only) and
## everyone the presented cards name or come from. The belief update has no target: it's
## ranked by what was just shown, never by how an argument was framed, so the same cards
## under any premise move beliefs the same way, and no earlier argument lingers (premises
## pass, step 0b revised). A premise moves beliefs only by conditioning (step 1).
static func _focus(view: Dictionary, full: Dictionary, listener: Dictionary, presented: Array) -> Dictionary:
	var target: String = str(full.get("conclusion", {}).get("target", ""))
	var named := {}
	for id in presented:
		var c: Dictionary = Solver.card_by_id(view, id)
		if c.is_empty():
			continue
		for p in _mentions(c):
			named[p] = true
		if str(c.get("source", "")) not in ["", "player", "evidence", "town"]:
			named[str(c.source)] = true
	named.erase(target)
	named.erase(str(listener.get("id", "")))
	return {"target": target, "named": named}

static func _group_score(view: Dictionary, ids: Array, focus: Dictionary, listener: Dictionary) -> float:
	var score = 0.0
	for id in ids:
		var card = Solver.card_by_id(view, id)
		if not card.is_empty():
			score = maxf(score, _salience(card, focus, listener, Domain.live(view)))
	return score

static func direct_checks(view: Dictionary, case_data: Dictionary, knowledge: Dictionary) -> Dictionary:
	case_data = Solver.with_hanged_refuters(view, case_data)  # "was the Demon when hanged" refuted alike (Lantern)
	var objections: Array = []
	var rejected: Array = []
	var fatal = false
	# "I'm suspicious" is as false to a good soul as "I'm evil": evil denies all three about itself, so
	# a good soul who weighed this one instead showed what it was (playtest 38229, finding 1).
	var about_self: bool = str(case_data.conclusion.target) != "" and str(case_data.conclusion.target) == str(knowledge.get("self", ""))
	if (case_data.conclusion.type in ["evil", "demon"] or (case_data.conclusion.type == "suspicious" and about_self)) and TimeModel.known_good(view, knowledge, case_data.conclusion.target, case_data.conclusion.at):
		objections.append("I know I was good at that time; this accusation cannot be right about me.")
		fatal = true
	for id in knowledge.get("good", []):
		if case_data.positions.get(id, "") == "evil" and TimeModel.known_good(view, knowledge, id, case_data.conclusion.at):
			objections.append("Your explanation makes someone I know was good evil.")
			fatal = true
	var self_id: String = knowledge.get("self", "")
	for assignment in case_data.get("temporal_positions", []):
		for id in assignment.positions:
			if assignment.positions[id] == "evil" and TimeModel.known_good(view, knowledge, id, assignment.at):
				objections.append("Your dated explanation makes someone evil when I know they were good.")
				fatal = true
	for card in Solver.selected(view, case_data):
		if card.get("quoted", false):
			continue
		if card.kind == "report" and card.source == self_id:
			for id in knowledge.get("attention_reports", knowledge.get("own_reports", [])):
				var received = Solver.card_by_id(view, id)
				if received.get("role") == card.role and received.get("observed_at") == card.observed_at and received.get("data") != card.data:
					objections.append("%s is not the result I received. That does not tell us whether my actual gift result was healthy." % card.id)
					rejected.append(card.id)
		var night: String = str(card.get("night", -1))
		if self_id == "" or not knowledge.get("own_outings", {}).has(night):
			continue
		var was_out: bool = knowledge.own_outings[night]
		if card.kind == "report" and card.role == "lamplighter" and self_id in case_data.answers.get(card.id, {}).get("positive", []) and not was_out:
			objections.append("Your answer to %s says I was out, but I know I was home." % card.id)
			fatal = true
		var says_out: bool = (card.kind == "sighting" and self_id in card.get("subjects", [card.subject])) or (card.kind == "report" and card.role == "nightwatch" and self_id in card.data.seen)
		if says_out and not was_out:
			# Kept in the weighing (not rejected): the listener's own knowledge that they were
			# home makes it evidence about whoever told it, a lie or a failed gift
			# (LiveActivity._sighting_contests). Dropping it threw that evidence away.
			# A Medium's relay is kept too: its relayer may be the liar (RoleConstraints lets an
			# evil relayer's relay be a bluff in play; LiveActivity._sighting_contests weighs
			# them). Still set aside:
			# - a Night Watch list, where it can't be weighed as sound or broken as a whole (a
			#   script with neither Poisoner nor Delusional, SourceDoubt.list_broken_chance):
			#   each name on it would be scored as an independent slip, so a list that wrongly
			#   names me would still read as a credible watch, clearing the watch and casting the
			#   rest of the list as out (test_workshop_consequences). SourceDoubt voids that
			#   night's list and doubts the watch instead. Otherwise it's kept: the movement model
			#   mixes the list as sound or broken (LiveActivity._list_mix), so the false name
			#   counts against the watcher and a broken list clears nobody (Michael, Nov 18).
			objections.append("%s conflicts with my firsthand knowledge that I was home on night %s; the report may be wrong." % [card.id, night])
			if card.kind == "report" and preload("res://workshop/source_doubt.gd").list_broken_chance(view, {"id": self_id, "knowledge": knowledge}, card) <= 0.0:
				rejected.append(card.id)
		if card.kind == "alibi" and card.subject == self_id and was_out:
			objections.append("%s says I was home, but I know I went out on night %s." % [card.id, night])
			rejected.append(card.id)
	return {"fatal": fatal, "objections": objections, "rejected": rejected}
