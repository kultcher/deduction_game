## The cards in a case that pull its grade hardest each way: one for it, one against (Michael, Dec 27; playtest 54667, case #174, where
## Isobel's reading sank a case and nothing said so). Read the way the grade is, by the same average listener: a card's pull is how much
## worse the case would be without it. (Where the cards can't all be true together the grade keeps the judge's own figure, so there the
## two needn't match.)
##
## Two cards that only count together are named together. Either both are needed (a lookout and the Night Watch reading it backs), or
## each covers for the other, so that taking out one alone changes nothing. The second kind is only looked for when no card counts alone.
##
## It judges the case once a card, so it comes in steps, for the Workshop to run a frame at a time after the grade shows:
##   var job = CasePulls.start(g, value); while not job.done: CasePulls.step(job); then job.result
## The job reads the live game: drop it, and start again, when the case, the board, the day or what's been put to the town changes.
extends RefCounted
const Live = preload("res://game/workshop_canvas.gd")
const CaseEval = preload("res://workshop/case_eval.gd")

## Proposed, for Michael to settle: two cards need each other when each pulls about as hard as the other, and taking out both costs no more than taking out one: "about",
## and "no more", to within this many times.
const SHARED := 1.25


## A job to step. Its `result` is {"for": [card ids], "against": [card ids]}: none, one, or two that count together. A pull too small to
## move a grade that says nothing (CaseEval.LR_WEAK) isn't named.
static func start(g, value: Dictionary) -> Dictionary:
	# The filed case this is, if any: with a card out it's still that case, in its place among those the town has heard, not a new one
	# beside it (Bailiff's reviewer on #1547: the case as put was counted as well, with the card still in it).
	var filed: Array = g.board.filter(func(c): return c.get("kind", "") == "deduction" and c.get("workshop_case", {}) == value).map(func(c): return int(c.n))
	var job := {"g": g, "filed": filed, "value": value, "done": false, "result": {"for": [], "against": []}, "todo": value.get("cards", []).duplicate(), "pull": {}, "alone": {}}
	job.done = job.todo.size() < 2   # one card is the whole case: nothing to compare it with
	return job


## The next judgement.
static func step(job: Dictionary) -> void:
	if job.done:
		return
	if not job.has("full"):
		job["full"] = _strength(job, [])
		job.done = job.full == null
	elif not job.todo.is_empty():
		var id: String = job.todo.pop_front()
		var without = _strength(job, [id])
		if without != null:
			job.pull[id] = job.full - without
	elif not job.has("sides"):
		job["sides"] = [1.0, -1.0]
		# A case that says something though no one card does: some must cover for each other. How each does alone shows which.
		if job.pull.values().all(func(x): return absf(x) < _least()) and absf(job.full) >= _least():
			job["cover"] = job.value.cards.duplicate()
	elif not job.get("cover", []).is_empty():
		var id: String = job.cover.pop_front()
		var alone = _strength(job, job.value.cards.filter(func(x): return x != id))
		if alone != null:
			job.alone[id] = alone
	elif not job.sides.is_empty():
		_side(job, job.sides.pop_front())
	else:
		job.done = true


static func _least() -> float:
	return log(CaseEval.LR_WEAK)


## The strongest card or pair on one side (`way`: 1 for the case, -1 against it).
static func _side(job: Dictionary, way: float) -> void:
	var covering: bool = not job.alone.is_empty()
	var by: Dictionary = job.alone if covering else job.pull
	var ids: Array = by.keys().filter(func(id): return by[id] * way > (0.0 if covering else _least()))
	ids.sort_custom(func(a, b): return by[a] * way > by[b] * way if by[a] != by[b] else a < b)
	if ids.is_empty():
		return
	var top: Array = ids.slice(0, 1)
	if ids.size() > 1 and (covering or by[ids[1]] * way * SHARED >= by[ids[0]] * way):
		var without = _strength(job, ids.slice(0, 2))
		var both: float = (job.full - without) * way if without != null else 0.0
		if both >= _least() and (covering or both <= by[ids[0]] * way * SHARED):
			top = ids.slice(0, 2)
	if covering and top.size() < 2:
		return
	job.result["for" if way > 0.0 else "against"] = top


## The grade's own strength, in log-odds, with `drop` taken out: nothing left says nothing. Null when it can't be judged.
static func _strength(job: Dictionary, drop: Array) -> Variant:
	var left: Dictionary = _without(job.value, drop)
	if left.cards.is_empty():
		return 0.0
	var heard: Dictionary = Live.listener_reading(job.g, left, "without_cards", {"stands_for": job.get("filed", []), "without": drop})
	return log(maxf(float(heard.lr), 0.000001)) if heard.get("ready", false) else null


## `value` without these cards, and without what was said of them: their answers, a call on them, and an outing explained by them.
static func _without(value: Dictionary, drop: Array) -> Dictionary:
	var out: Dictionary = value.duplicate(true)
	for c in [out] + out.get("arguments", []).map(func(a): return a.case):
		c.cards = c.cards.filter(func(id): return not id in drop)
		for line in c.get("lines", []):
			line.cards = line.cards.filter(func(id): return not id in drop)
			for id in drop:
				line.get("answers", {}).erase(id)
		for id in drop:
			c.get("answers", {}).erase(id)
			c.get("reading_challenges", {}).erase(id)
		for call in c.get("reading_challenges", {}).values():
			call["supports"] = call.get("supports", []).filter(func(id): return not id in drop)
		for key in c.get("citations", {}).keys():
			if c.citations[key] in drop:
				c.citations.erase(key)
				c.get("reasons", {}).erase(key)
		if c.has("circumstantial"):
			for hub in c.circumstantial:
				hub.cards = hub.cards.filter(func(id): return not id in drop)
			c.circumstantial = c.circumstantial.filter(func(hub): return not hub.cards.is_empty())
			if c.circumstantial.is_empty():
				c.erase("circumstantial")
		if c.has("trace_assessments"):
			# A search worked out with a trace that's gone is left out; the judge reads that scene's other traces for themselves.
			for ta in c.trace_assessments:
				var kept: Array = ta.scenes.filter(func(sc): return not ["selected_trace_id", "sibling_trace_id", "third_trace_id"].any(func(k): return str(sc.get(k, "")) in drop))
				if kept.size() < ta.scenes.size():
					ta.scenes = kept
					ta.digest = "%s without %s" % [ta.digest, ",".join(PackedStringArray(drop))]
			c.trace_assessments = c.trace_assessments.filter(func(ta): return not ta.scenes.is_empty())
			if c.trace_assessments.is_empty():
				c.erase("trace_assessments")
		c["disputes"] = c.get("disputes", []).filter(func(d): return not d.get("reports", []).any(func(id): return id in drop))
	return out
