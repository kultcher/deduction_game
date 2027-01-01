## Post-case observations (Michael, Dec 17). Per Game, never read by a decision.
## Store plain values only. No log dependency, solver probes or new prediction locks.
extends RefCounted

const Mind = preload("res://sim/mind.gd")

const Attribution = preload("res://game/influence_attribution.gd")
var events: Array = []
# UI games can overlap counterfactuals with the reveal. Headless consumers
# (including the sweep) read complete event rows directly, so stay eager.
var defer_votes := false
var pending: Array = []


func compare(g, voter, nominee: String, by: String, actual: Dictionary) -> Dictionary:
	if defer_votes:
		var job := Attribution.capture(g, voter, nominee, by, actual)
		if job.has("unsupported"):
			return {"known": false}
		if not job.is_empty():
			return {"known": false, "job": job}
	return Attribution.compare(g, voter, nominee, by, actual)


## Called serially, only when no other solver work can run. Write the result
## to the original ballot even when another vote on the same nominee followed.
func next_comparison() -> Callable:
	return Attribution.replay.bind(pending.back().job)


func apply_comparison(row: Dictionary) -> void:
	var entry: Dictionary = pending.pop_back()
	events[entry.index].data.comparisons[entry.job.voter.id] = row


## What's known without finishing the queue, for a reveal that opens while votes are still
## being compared. A pending vote counts as unknown, so nothing here is a guess.
func summary_so_far() -> Dictionary:
	return Attribution.summarize(events)


func summarize() -> Dictionary:
	while not pending.is_empty():
		apply_comparison(next_comparison().call())
	return Attribution.summarize(events)


func presentation(w, listener, claim: Dictionary, direct: Array, before: Dictionary, details: Dictionary) -> void:
	var subjects := direct.duplicate()
	var primary: String = str(claim.get("a", ""))
	if primary.is_empty():
		primary = str(claim.get("target", ""))
	if primary != "":
		subjects.append(primary)
	var seen := {}
	for subject in subjects:
		if seen.has(subject) or not w.by_id.has(subject) or subject == listener.id:
			continue
		seen[subject] = true
		var row := details.duplicate()
		row.merge({"listener": listener.id, "subject": subject, "claim": preload("res://sim/deduction.gd").spoken_type(claim),
			"before": before.get(subject, 0.0), "after": Mind.susp(listener, subject),
			"evil": w.by_id[subject].is_evil()})
		add(w, "presentation", row)


func add(w, kind: String, data: Dictionary) -> void:
	events.append({"id": events.size() + 1, "day": w.day, "kind": kind, "data": data.duplicate(true)})


## Keep individuals so the reveal can distinguish a death from a change of mind.
## Self is missing, never a zero in the average. Empty populations are valid.
func snapshot(w, kind: String, prediction_id: int = 0) -> void:
	var living: Array = w.living()
	var cast := {}
	var listeners := {}
	for n in living:
		cast[n.id] = {"role": n.role, "evil": n.is_evil()}
		if n.is_evil():
			continue
		var beliefs := {}
		for target in living:
			if target != n:
				beliefs[target.id] = Mind.susp(n, target.id)
		listeners[n.id] = {"rapport": n.trust, "credibility": n.credibility, "suspicion": beliefs}
	add(w, kind, {"cast": cast, "listeners": listeners, "prediction_id": prediction_id})


## The nominator's evidence is an observation, not proof of who persuaded them.
func nomination(w, by: String, nominee: String, case_facts: Array = [], spoken_facts: Array = [], card: int = 0) -> void:
	# Recapping public reports creates no new board facts (100119, Fenwick on Dorian).
	# Read the exact cards remember_nomination just distributed. Never regenerate reasons.
	var cited: Array = []
	if by != "player":
		for listener in w.living():
			if listener.id == by:
				continue
			var mind = listener.shadow if listener.is_evil() and listener.shadow != null else listener
			for item in mind.workshop_state.get("connections", {}).get("nominations", []):
				if item.day == w.day and item.presenter == by and item.target == nominee:
					cited = item.cards
					break
			if not cited.is_empty():
				break
	add(w, "nomination", {"by": by, "nominee": nominee, "case_facts": case_facts,
		"spoken_facts": spoken_facts, "cited": cited, "card": card})


## Preserve actual votes separately from the available good-voter scores.
## A missing score (e.g. a scripted vote) must not imply a zero margin.
## `picks`: {voter: "won" or "lost"}, where the player's card picks changed the vote (Attribution.picks_effect).
func ballot(w, result: Dictionary, prediction_id: int, comparisons: Dictionary = {}, picks: Dictionary = {}) -> void:
	# Somebody who took their hand down tactically wasn't swayed either way: no changed vote of theirs, and no pick that won or lost it. They'd have kept it up
	# had the count been short, which the recount needs (Attribution.recount).
	for id in result.get("dropped", {}):
		comparisons.erase(id)
		picks.erase(id)
	for row in comparisons.values():
		if row.has("job"):
			pending.append({"index": events.size(), "job": row.job})
			row.erase("job")
	var data := {"prediction_id": prediction_id, "comparisons": comparisons, "evil": w.by_id[result.nominee].is_evil(), "picks": picks}
	for key in ["by", "nominee", "yes", "no", "player_yes", "count", "threshold", "outcome",
			"prev_block", "prev_block_count", "block", "block_count", "voter_parts"]:
		data[key] = result[key]
	data["dropped"] = result.get("dropped", {}).keys()
	data["eligible"] = (result.yes + result.no).filter(func(id): return id != result.nominee and not w.by_id[id].is_evil() and not result.get("dropped", {}).has(id))
	add(w, "ballot", data)


## end_meeting returns the condemned ID even when another person died.
func resolution(w, condemned: String, substitution: Dictionary) -> void:
	add(w, "resolution", {"condemned": condemned, "executed": substitution.get("martyr", condemned),
		"saved": substitution.get("saved", "")})
