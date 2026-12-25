## Shared by the Jury chain: the preloads, the per-run case-eval memo, the listener and
## case adapters, source and card trust, and the pattern, signature and quality helpers both
## halves use (split from `workshop/jury.gd`; part of Jury's inheritance chain).
extends RefCounted
const WatchReports = preload("res://workshop/watch_reports.gd")

const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const Solver = preload("res://workshop/solver.gd")
const Graph = preload("res://workshop/case_graph.gd")
const Support = preload("res://workshop/support_model.gd")
const Theory = preload("res://workshop/theory.gd")
const Reasoner = preload("res://workshop/reasoner.gd")
const Consequences = preload("res://workshop/consequences.gd")
const Movement = preload("res://workshop/movement_model.gd")
const Profiler = preload("res://workshop/profiler.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Protection = preload("res://workshop/live_protection.gd")
const Circumstantial = preload("res://workshop/circumstantial.gd")
const TimeModel = preload("res://workshop/chronology.gd")
const ReasonAttribution = preload("res://workshop/reason_attribution.gd")
const Connections = preload("res://workshop/connections.gd")

## Within one jury run the view is fixed, so identical (case, listener) evaluations can
## be reused without hashing the view: the reply scores the same attended case for its
## headline, its effect and its root claim. Reset at every public entry point.
static var _eval_memo: Dictionary = {}

static func _case_eval(view: Dictionary, scoped: Dictionary, listener: Dictionary) -> Dictionary:
	var keyed: Dictionary = listener
	if listener.has("theory_bias") and listener.theory_bias.is_empty():
		keyed = listener.duplicate()
		keyed.erase("theory_bias")
	var input = [scoped, keyed]
	var key = hash(input)
	if _eval_memo.has(key) and _eval_memo[key].input == input:
		Profiler.count("jury_eval_reuse")
		return _eval_memo[key].result
	var result: Dictionary = CaseEval.evaluate(view, scoped, listener)
	_eval_memo[key] = {"input": input.duplicate(true), "result": result}
	return result

static func applied_to(entry: Dictionary, person: String) -> float:
	if entry.has("effects"):
		return float(entry.effects.get(person, {}).get("applied", 0.0))
	return float(entry.get("applied", 0.0)) if entry.get("target") == person else 0.0

static func _eval_listener(listener: Dictionary, own: Array, challenges: Dictionary = {}, attention: Dictionary = {}) -> Dictionary:
	var knowledge: Dictionary = listener.get("knowledge", {}).duplicate(true)
	if listener.get("reasoning_mode", "full") == "bounded" and knowledge.has("presented_reports") and not attention.is_empty():
		own = own.filter(func(id): return id in attention.considered)
	knowledge["own_reports"] = own
	return {"id": listener.get("id", "listener"), "suspicion": listener.get("suspicion", {}),
		"npc_trust": listener.get("npc_trust", {}), "knowledge": knowledge,
		"reading_reliability": listener.get("reading_reliability", {}), "reading_doubt": listener.get("reading_doubt", {}),
		# A direct reading's route weight and source doubt, kept apart (SharedLedger._doubt_adjusted)
		# so CaseEval._with_reading_doubt reads only the route as hearing (Codex on #756).
		"reading_route": listener.get("reading_route", {}), "reading_source_doubt": listener.get("reading_source_doubt", {}),
		"challenge_reports": challenges.get("reports", {}), "challenge_sources": challenges.get("sources", {})}

## The cards a listener weighs for this case: their attention set (Insight limits it for
## bounded reasoners), without reports they know are false and without their own private
## readings, which are part of their starting view instead.
static func _eval_case(view: Dictionary, case_data: Dictionary, attention: Dictionary, listener: Dictionary) -> Dictionary:
	var scoped: Dictionary = attention.case.duplicate(true)
	var own: Array = listener.get("knowledge", {}).get("own_reports", [])
	scoped.cards = scoped.cards.filter(func(id): return id not in attention.private_checks.rejected and id not in own)
	scoped.conclusion = case_data.conclusion.duplicate(true)
	if case_data.conclusion.type in ["suspicious"]:
		scoped.conclusion.type = "evil"
	return scoped

## How far the listener trusts the sources behind the evidence about one person (Oct 30,
## user): the belief step scales by (0.5 + this) instead of by trust in the player.
## Per card: the listener's own evidence 1.0; public facts (no personal source) 1.0; the
## player's own reports, trust in the player; an NPC's, the listener's trust in them.
## Second-hand evidence averages the original source and the teller (a Medium's relay, a
## testimony teller, or the player presenting what someone else said). The cards that
## mention the person are averaged; with none, every attended card is.
static func _source_trust(cards: Array, person: String, listener: Dictionary, player_tells: bool) -> float:
	# Only cards that are someone's word (readings, testimony, sightings, claims) carry a
	# source to trust; public records, traces and profile facts don't, and neither do the
	# player's circumstantial observations (so a hub's vibes never change Stage 1).
	var spoken: Array = cards.filter(func(c): return _spoken(c))
	var about: Array = spoken.filter(func(c): return person in _mentions(c))
	var pool: Array = about if not about.is_empty() else spoken
	if pool.is_empty():
		return clampf(float(listener.get("trust", 0.5)), 0.0, 1.0) if player_tells else 1.0
	var total := 0.0
	for card in pool:
		total += _card_trust(card, listener, player_tells)
	return total / pool.size()

const SPOKEN_KINDS = ["report", "sighting", "alibi", "claim", "context", "testimony"]

## Someone's word, as opposed to a record: a "context" card counts only when it carries an
## unattributed account (a teller's testimony), not when it re-cites a public record such
## as a silence (citing what's already public must not change how it weighs).
static func _spoken(card: Dictionary) -> bool:
	var kind: String = card.get("kind", "")
	if kind not in SPOKEN_KINDS:
		return false
	return kind != "context" or card.get("context_kind", "") == "unattributed_report"

static func _card_trust(card: Dictionary, listener: Dictionary, player_tells: bool) -> float:
	var me: String = listener.get("id", "")
	var source: String = str(card.get("source", ""))
	var t: float = _trust_in(source, listener)
	# The hearing route: a Medium's relay, else the normalized provenance (LiveEvidence puts
	# the NPC teller of a relayed reading in provenance.via; it equals the source otherwise).
	var provenance = card.get("provenance", {})
	var via: String = str(provenance.get("via", "")) if provenance is Dictionary else ""
	var teller: String = str(card.get("relay_source", card.get("via", via)))
	if teller != "" and teller != source:
		t = 0.5 * (t + _trust_in(teller, listener))
	elif player_tells and source != me and source != "player" and listener.get("npc_trust", {}).has(source):
		# Presented by the player: heard through them, not from the source directly.
		t = 0.5 * (t + _trust_in("player", listener))
	return t

static func _trust_in(who: String, listener: Dictionary) -> float:
	if who == "" or who == listener.get("id", "") or who == "town" or who == "evidence":
		return 1.0
	if who == "player":
		return clampf(float(listener.get("player_credibility", listener.get("trust", 0.5))), 0.0, 1.0)
	var trusts: Dictionary = listener.get("npc_trust", {})
	return clampf(float(trusts.get(who, 0.5)), 0.0, 1.0) if trusts.has(who) else 1.0

## People a card speaks about (subjects, pairs, groups, people seen).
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
		for key in ["pair", "group", "seen", "nbrs", "trio", "target", "executed", "guarded", "nominator", "nominee", "who", "person"]:
			var v = data.get(key)
			if v is Array:
				out.append_array(v)
			elif v is String and v != "":
				out.append(v)
	return out

## A Poisoner nudge on someone (an accepted Mistaken call's candidates, or a reader's own
## self-doubt's): for anyone not cleared, a floor; for someone cleared, added, never past the
## floor, so a weak "seen near the reader's door" leaves a strong clear a clear (Lantern, Nov
## 20). Continuous at 0, no new number.
static func poisoner_floor(net_weight: float, floor_w: float) -> float:
	return maxf(net_weight, floor_w) if net_weight >= 0.0 else minf(net_weight + floor_w, floor_w)

static func _quality(view: Dictionary, ids: Array, listener: Dictionary) -> float:
	var sources: Array = []
	var quality = 1.0
	for id in ids:
		var card = Solver.card_by_id(view, id)
		if card.is_empty():
			continue
		var source: String = card.source
		if source == listener.id or source in sources:
			continue
		sources.append(source)
		if source == "player":
			quality *= 0.9
		else:
			quality *= clampf(0.2 + 0.65 * listener.npc_trust.get(source, 0.5) - 0.35 * listener.suspicion.get(source, 0.1), 0.05, 0.95)
	return quality

static func _pattern(view: Dictionary, case_data: Dictionary, listener: Dictionary) -> Dictionary:
	if Movement.available(view):
		return {"weight": 0.0, "agreement": 0.0, "quality": 0.0, "cards": [], "kind": "joint_movement", "incidents": 0, "alibi_conflicts": []}
	var target: String = case_data.conclusion.target
	var incidents = {}
	var contradictions: Array = []
	var cards = Solver.selected(view, case_data)
	for card in cards:
		var out: bool = (card.kind == "sighting" and target in card.get("subjects", [card.subject])) or (WatchReports.is_watch(card) and target in WatchReports.seen(card))
		if not out:
			continue
		var key = "%s:%d" % [target, card.night]
		var q = _quality(view, [card.id], listener)
		if not incidents.has(key) or q > incidents[key].quality:
			incidents[key] = {"quality": q, "card": card.id, "night": card.night}
	var weight = 0.0
	var path: Array = []
	for key in incidents:
		var incident: Dictionary = incidents[key]
		var explanation: String = case_data.reasons.get(key, "unexplained")
		var explained = 0.0
		if explanation == "gift":
			var claim = Graph.valid_citation(view, case_data, target, incident.night)
			if not claim.is_empty():
				explained = 0.8 * _quality(view, [claim.id], listener)
				path.append(claim.id)
		# Merely selecting 'gift' without supporting testimony is not an explanation.
		weight += 0.3 * incident.quality * (1.0 - explained)
		path.append(incident.card)
		for card in cards:
			if card.kind == "alibi" and card.subject == target and card.night == incident.night:
				weight += 0.2 * minf(incident.quality, _quality(view, [card.id], listener))
				contradictions.append(card.id)
				path.append(card.id)
	return {"weight": minf(weight, 0.8), "agreement": 0.5 if weight > 0 else 0.0, "quality": minf(weight / 0.5, 1.0),
		"cards": path, "kind": "pattern", "incidents": incidents.size(), "alibi_conflicts": contradictions}

static func _signature(view: Dictionary, case_data: Dictionary) -> String:
	var keys: Array = Solver.selected(view, case_data).map(func(c): return Solver.semantic_key(c))
	for factor in preload("res://workshop/public_evidence.gd").factors(view):
		keys.append("public:" + factor.target + ":" + str(factor.log2_ratio))
	keys.sort()
	var answers = {}
	for card in Solver.selected(view, case_data):
		var positive: Array = case_data.answers.get(card.id, {}).get("positive", []).duplicate()
		if not positive.is_empty():
			positive.sort()
			answers[Solver.semantic_key(card)] = positive
	# Ignore wrapper ids, card/slot order, version and venue.
	var citations = {}
	for key in case_data.get("citations", {}):
		citations[key] = Solver.semantic_key(Solver.card_by_id(view, case_data.citations[key]))
	var scope: Array = Graph.roots(case_data, case_data.get("conflict_scope", [])).map(func(id): return Solver.semantic_key(Solver.card_by_id(view, id)))
	scope.sort()
	var factors: Array = []
	for factor in case_data.get("test_factors", []):
		if not is_zero_approx(float(factor.log2_ratio)):
			var routes: Array = []
			for route in factor.routes:
				var facts: Array = route.map(func(id): return Solver.semantic_key(Solver.card_by_id(view, id)))
				facts.sort()
				routes.append(JSON.stringify(facts))
			routes.sort()
			factors.append(JSON.stringify([factor.target, factor.log2_ratio, factor.events, routes]))
	factors.sort()
	var timed: Array = []
	for assignment in case_data.get("temporal_positions", []):
		for id in assignment.positions:
			var atom = [assignment.at, id, assignment.positions[id]]
			if atom not in timed:
				timed.append(atom)
	timed.sort_custom(func(a, b): return JSON.stringify(a) < JSON.stringify(b))
	var signature = JSON.stringify(_canonical([keys, case_data.positions, answers, case_data.reasons, citations, scope, case_data.get("challenges", {}), factors, case_data.conclusion, case_data.get("graph_errors", []), case_data.get("faults", {}), timed, case_data.get("circumstantial", [])]))
	return signature if case_data.get("reading_challenges", {}).is_empty() else signature + JSON.stringify(_canonical(case_data.reading_challenges))

static func _canonical(value):
	if value is Dictionary:
		var result = {}
		var keys = value.keys()
		keys.sort()
		for key in keys:
			result[key] = _canonical(value[key])
		return result
	if value is Array:
		return value.map(func(item): return _canonical(item))
	return value
