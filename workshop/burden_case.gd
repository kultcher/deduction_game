## "X holds a Burden" (Michael, Dec 23): how far a case's own evidence says X is the holder, for one listener.
## The premise puts the player's word before them ("the Demonologist says X holds it"). Its strength comes from
## the evidence, with a small push from the player's credibility; it used to be the player's credibility alone,
## however weak the case.
##
## The word is two cards (Lantern's review, Dec 24):
## - the PUSH card counts by itself, as the player's word always has, and carries only the push;
## - the FULL card carries the evidence too, and is only ever context for reading other cards (Connections.items).
## The case's cards count for themselves where they're weighed, so a full card counting there as well would count
## them twice. For the same reason a group holding any of the case's new cards reads the push card.
##
## The strength is worked out when the case is heard and kept with the presentation, then again only when the
## listener comes to weigh the case's own cards differently (`stale`). It costs two joint judgements.
extends RefCounted
const Solver = preload("res://workshop/solver.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Content = preload("res://workshop/case_eval_content.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")
const Tuning = preload("res://sim/tuning.gd")

## A burden case's conclusion: "secret_mod" with "holds" set, so everything that knows the older "carries a hidden
## burden" premise knows this one, for any burden on the script.
static func is_holds(conclusion: Dictionary) -> bool:
	return str(conclusion.get("type", "")) == "secret_mod" and bool(conclusion.get("holds", false))


static func full_id(word_id: String) -> String:
	return word_id + ":full"


## The odds the player's word alone is worth to a listener at `credibility` (0 to 1): 1 at none.
static func push_odds(credibility: float) -> float:
	return 1.0 + Tuning.Workshop.BURDEN_WORD_PUSH * push_scale * clampf(credibility, 0.0, 1.0)

## Tools only: scales the push, to measure it (tools/case_slate.gd).
static var push_scale: float = 1.0


## The reliability that makes the word worth `odds`. A word names X whether or not it's true (chance_content is
## 1), so it's worth 1 / its error. Never certain: the odds stop where a reading's own error does.
static func reliability_for(odds: float) -> float:
	var error: float = clampf(1.0 / maxf(odds, 1.0), Content.DEFAULT_ERR, 1.0)
	return clampf((1.0 - error) / (1.0 - Content.DEFAULT_ERR), 0.0, 1.0)


## Everyone's chance of holding each burden, from one joint judgement over `held`: {burden: {person: chance}}, or
## {} when nothing fits. As DemonCandidates sums the same worlds by their Demon: ordinary beliefs are assembled
## from separate groups, which have no "who holds it" to assemble.
static func holder_chances(view: Dictionary, listener: Dictionary, held: Array) -> Dictionary:
	var ids: Array = Solver.person_ids(view)
	var self_id: String = str(listener.get("id", ""))
	var others: Array = ids.filter(func(p): return p != self_id)
	if others.is_empty():
		return {}
	var q: Dictionary = Solver.empty_case()
	q.cards = held.duplicate()
	q.conclusion = {"type": "evil", "target": str(others[0]), "at": view.get("alignment_epoch", "")}
	var was: bool = CaseEval.capture_worlds
	var was_cap: Array = CaseEval.captured
	CaseEval.capture_worlds = true
	CaseEval.captured = []
	var ev: Dictionary = CaseEval.evaluate(view, q, listener)
	var cap: Array = CaseEval.captured
	CaseEval.capture_worlds = was
	CaseEval.captured = was_cap
	if ev.get("impossible", false) or cap.is_empty():
		return {}
	var post: PackedFloat64Array = cap[-1].worlds
	var universe: Array = Solver.universe(view)
	var sums: Dictionary = {}
	var total: float = 0.0
	for i in range(mini(post.size(), universe.size())):
		if post[i] <= 0.0:
			continue
		total += post[i]
		var w: Dictionary = universe[i]
		var kind: String = str(w.get("modifier", ""))
		var holders: int = int(w.get("holders", 0))
		if kind == "" or holders == 0:
			continue
		if not sums.has(kind):
			sums[kind] = {}
		for j in range(ids.size()):
			if holders & (1 << j):
				sums[kind][ids[j]] = float(sums[kind].get(ids[j], 0.0)) + post[i]
	if total <= 0.0:
		return {}
	for kind in sums:
		for p in sums[kind]:
			sums[kind][p] = sums[kind][p] / total
	return sums


## How far the case under `key` moves each burden it argues, by what it brings that the listener didn't hold:
## {word id: {"ratio": odds after over odds before, "new": the cards it brings, "print": what `stale` compares}}.
## `plan`: the listener's plan with the case in it. {} when the case argues no burden. `earlier`: the strength kept
## before, if any; `manual`: the listener's doubts set by hand, as a refresh reads them. What a case brought stays its own when another case, or someone else, brings the same cards
## later (Lantern's review, Dec 24): without that, a second case on the same cards wiped the first one's strength.
static func strength(plan: Dictionary, key: String, claims: Array, ledger: Dictionary, word_id: Callable, earlier: Dictionary = {}, manual: Dictionary = {}) -> Dictionary:
	var out: Dictionary = {}
	if claims.is_empty() or not plan.get("ready", false):
		return out
	var brought: Array = new_cards(plan, key)
	for id in earlier:
		for card in earlier[id].get("new", []):
			if card not in brought:
				brought.append(card)
	brought.sort()
	var fresh: Array = brought.filter(func(id): return id in plan.prepared.case.cards)   # still held
	var adjusted: Dictionary = _weighed(plan, ledger, manual)
	var before: Dictionary = {}
	var after: Dictionary = {}
	for claim in claims:
		var ratio: float = 1.0
		if not fresh.is_empty():
			if after.is_empty():
				# The word itself isn't evidence, nor any other case's: only what they rest on.
				var held: Array = plan.prepared.case.cards.filter(func(id): return not str(id).begins_with("word:"))
				after = holder_chances(adjusted.view, adjusted.listener, held)
				before = holder_chances(adjusted.view, adjusted.listener, held.filter(func(id): return id not in fresh))
			var b: float = float(before.get(claim.mod, {}).get(claim.target, 0.0))
			var a: float = float(after.get(claim.mod, {}).get(claim.target, 0.0))
			if b > 0.0 and b < 1.0:
				ratio = 1e6 if a >= 1.0 else (a / (1.0 - a)) / (b / (1.0 - b))
			elif not before.is_empty():
				ratio = 1.0   # settled already, one way or the other: nothing to add
		out[word_id.call(claim.target, claim.mod)] = {"ratio": ratio, "new": brought, "print": _print(adjusted, brought)}
	return out


## The cards the listener holds only because of the case under `key`.
static func new_cards(plan: Dictionary, key: String) -> Array:
	var mine: String = "case:" + key
	var out: Array = plan.get("owners", {}).keys().filter(func(id):
		return not str(id).begins_with("word:") and not plan.owners[id].is_empty() and plan.owners[id].all(func(o): return o == mine))
	out.sort()
	return out


## Whether a kept strength should be worked out again: the listener now weighs the case's own cards differently
## (a teller caught lying, a card taken back). What it learns elsewhere counts by itself, so that doesn't.
static func stale(plan: Dictionary, ledger: Dictionary, kept: Dictionary, manual: Dictionary = {}) -> bool:
	if not plan.get("ready", false):
		return false
	var adjusted: Dictionary = _weighed(plan, ledger, manual)
	for id in kept:
		if kept[id].get("print", 0) != _print(adjusted, kept[id].get("new", [])):
			return true
	return false


## The case's cards, whether each is still held, and how far it's trusted, to a tenth: small daily drifts don't
## rework the strength. A reading's trust is its reliability, and a passed-on reading's also its first reader's
## (`accuracy_origin`; Codex on #1382); a sighting's or a claim's is its hearing weight.
static func _print(adjusted: Dictionary, brought: Array) -> int:
	var rel: Dictionary = adjusted.listener.get("reading_reliability", {})
	var heard: Dictionary = {}
	var origin: Dictionary = {}
	for c in adjusted.view.cards:
		if c.id in brought:
			heard[c.id] = float(c.get("hearing_weight", 1.0))
			origin[c.id] = float(rel.get(str(c.get("accuracy_origin", "")), 1.0))
	return hash(brought.map(func(id): return [id, id in adjusted.case.cards, roundi(10.0 * float(rel.get(id, 1.0))), roundi(10.0 * float(heard.get(id, 0.0))), roundi(10.0 * float(origin.get(id, 1.0)))]))


## The plan's view and listener as a belief refresh weighs them (SharedLedger._doubt_adjusted).
static func _weighed(plan: Dictionary, ledger: Dictionary, manual: Dictionary = {}) -> Dictionary:
	var doubt: Dictionary = SourceDoubt.derive(plan, ledger, manual)
	return load("res://workshop/shared_ledger.gd")._doubt_adjusted(plan, plan.input.listener.get("suspicion", {}), doubt.get("pre_eval", {}), doubt.get("full", {}),
		doubt.get("honest", {}), doubt.get("dishonest", null))
