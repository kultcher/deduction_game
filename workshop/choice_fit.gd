## PROTOTYPE, mock/card-choices: never to be merged (Michael, Dec 23: on hold while Argon looks at the speed).
## How well each option of a card's choice explains what one listener holds: its share of the possible worlds after
## the evidence over its share before any (docs/design/card_choices.md).
extends RefCounted
const CaseEval = preload("res://workshop/case_eval.gd")
const Solver = preload("res://workshop/solver.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")
const Shared = preload("res://workshop/shared_ledger.gd")


## The listener's plan as a belief refresh weighs it.
static func weighed(plan: Dictionary, ledger: Dictionary) -> Dictionary:
	var doubt: Dictionary = SourceDoubt.derive(plan, ledger)
	return Shared._doubt_adjusted(plan, plan.input.listener.get("suspicion", {}), doubt.get("pre_eval", {}), doubt.get("full", {}),
		doubt.get("honest", {}), doubt.get("dishonest", null))


## Every world's weight for this listener given `held`, in the universe's order, or empty when nothing fits. This is
## the expensive step: the full joint judgement, over every card at once.
static func worlds(view: Dictionary, listener: Dictionary, held: Array) -> PackedFloat64Array:
	var others: Array = Solver.person_ids(view).filter(func(p): return p != str(listener.id))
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
	return PackedFloat64Array() if ev.get("impossible", false) or cap.is_empty() else cap[-1].worlds


## The choices this prototype can judge from the worlds alone: {"test", "options": [person ids]}, or {}. Gifts and
## Minion roles aren't in the worlds, so a pick about those needs one judgement per option instead (not built).
static func choice(card: Dictionary) -> Dictionary:
	var data: Dictionary = card.get("data", {}) if card.get("data", {}) is Dictionary else {}
	if card.get("kind", "") != "report":
		return {}
	match str(card.get("role", "")):
		"seer":
			return {"test": "demon", "options": data.pair} if data.get("yes", false) else {}
		"archivist":
			return {"test": "minion", "options": data.get("pair", [])}
		"rumormonger":
			return {"test": "secret", "options": data.get("pair", []), "secret": str(data.get("secret", ""))}
		"dowser":
			return {"test": "evil", "options": data.get("group", [])} if int(data.get("count", 0)) == 1 else {}
	return {}


## {option: share after / share before} among worlds where exactly one option is the answer.
static func fit(view: Dictionary, before: PackedFloat64Array, after: PackedFloat64Array, ask: Dictionary) -> Dictionary:
	var ids: Array = Solver.person_ids(view)
	var universe: Array = Solver.universe(view)
	var at: Array = ask.options.map(func(p): return ids.find(p))
	var sums: Array = at.map(func(_j): return [0.0, 0.0])
	var total: Array = [0.0, 0.0]
	for i in range(mini(after.size(), universe.size())):
		if before[i] <= 0.0 and after[i] <= 0.0:
			continue
		total[0] += before[i]
		total[1] += after[i]
		var w: Dictionary = universe[i]
		var hit: int = -1
		for k in range(at.size()):
			var evil: bool = (int(w.evil) & (1 << at[k])) != 0
			var yes: bool = false
			match ask.test:
				"demon": yes = int(w.get("demon", -1)) == at[k]
				"minion": yes = evil and int(w.get("demon", -1)) != at[k]
				"evil": yes = evil
				"secret": yes = str(w.get("modifier", "")) == ask.secret and (int(w.get("holders", 0)) & (1 << at[k])) != 0
			if yes:
				hit = k if hit == -1 else -2
		if hit >= 0:
			sums[hit][0] += before[i]
			sums[hit][1] += after[i]
	var out: Dictionary = {}
	for k in range(at.size()):
		out[ask.options[k]] = (sums[k][1] / total[1]) / (sums[k][0] / total[0]) if sums[k][0] > 0.0 and total[1] > 0.0 else 0.0
	return out
