## How much of a case the town already knows and still has in mind: "82% old news" beside its grade in the Workshop (Michael, Dec 28;
## docs/playtests/case_freshness.md, whose freshness this is 100 less). The grade says how good the argument is; this says how much of it the
## town has already weighed. It's shown, never used: nothing in play reads it.
##
## Read as somebody who has heard everything said before the town, and nothing else, would read the cards together:
## - new: how much the whole case changes what its public cards already said about its subject, either way;
## - old: what those public cards said;
## - come back: the part of the old that has slipped from mind since it was last said or last put to the town, which the case reminds them of.
## Old news is what's left of old, out of new and old.
extends RefCounted
const Canvas = preload("res://game/workshop_canvas.gd")
const GameBoard = preload("res://game/game_board.gd")
const Meeting = preload("res://game/game_meeting.gd")
const ProfileJudge = preload("res://game/profile_judge.gd")
const Connections = preload("res://workshop/connections.gd")
const Evidence = preload("res://workshop/live_evidence.gd")
const Tuning = preload("res://sim/tuning.gd")

## The badge's words (Michael, Dec 28), all in one place.
const SHOWN := "%d%% old news"
const TIP := "How much of this case the town already knows and still has in mind. The more there is, the less it's likely to change what they think."
const TIP_AGAINST := "The town may well be moved by this, but not always in the direction you want."   # for a case that argues against its premise

## Under this much in all (log-odds), the case says nothing about its subject, and there's nothing to take a share of.
const SAYS_NOTHING := 0.05


## The percentage, 0 to 100; -1 when there's none to give.
static func percent(g, value: Dictionary) -> int:
	return shown(weigh(g, value))


static func shown(r: Dictionary) -> int:
	return roundi(100.0 * (float(r.old) - float(r.back)) / (float(r.new) + float(r.old))) if not r.is_empty() else -1


## {"whole", "heard": what all the case's cards, and those the town has heard, say about its subject (log-odds); "new", "old", "back"}, or {}.
static func weigh(g, value: Dictionary) -> Dictionary:
	var job: Dictionary = start(g, value)
	while not job.done:
		step(job)
	return job.result


## The same in steps, for the Workshop to run a frame at a time once the grade shows, as the cards that pull hardest are (case_pulls.gd):
##   var job = CaseNews.start(g, value); while not job.done: CaseNews.step(job); then job.result
## Drop it, and start again, when the case, the board, the day or what's been put to the town changes.
static func start(g, value: Dictionary) -> Dictionary:
	return {"g": g, "value": value, "target": str(value.get("conclusion", {}).get("target", "")), "done": value.get("cards", []).is_empty(), "result": {}}


static func step(job: Dictionary) -> void:
	if job.done:
		return
	if not job.has("run"):
		job.done = not _hear(job)
	elif not job.has("whole"):
		job["whole"] = _says(job, job.cards, job.calls)
		job.done = job.whole == null
	elif not job.has("heard"):
		job["heard"] = _says(job, job.old.keys(), job.old_calls) if not job.old.is_empty() else 0.0
		if job.heard == null or absf(job.whole - job.heard) + absf(job.heard) <= SAYS_NOTHING:
			job.done = true
			return
		job["todo"] = job.old.keys().filter(func(id): return _slipped(job, id) > 0.0) if job.heard != 0.0 else []
		if not job.todo.is_empty():
			job.todo = job.old.keys()   # each one's part counts, faded or not
	elif not job.todo.is_empty():
		# Each old card's part in it: midway between what it says alone and what the case loses without it.
		var id: String = job.todo.pop_front()
		var alone = _says(job, [id], job.calls)
		var without = _says(job, job.cards.filter(func(x): return x != id), job.calls)
		var part: float = ((absf(alone) if alone != null else 0.0) + (absf(job.whole - without) if without != null else 0.0)) / 2.0
		job.parts += part
		job.faded += part * _slipped(job, id)
	else:
		var old: float = absf(job.heard)
		job.result = {"whole": job.whole, "heard": job.heard, "new": absf(job.whole - job.heard), "old": old, "back": old * job.faded / job.parts if job.parts > 0.02 else 0.0}
		job.done = true


## Somebody who has heard everything public, with the case's cards in front of them. False when it can't be read.
static func _hear(job: Dictionary) -> bool:
	var g = job.g
	var heard: Dictionary = ProfileJudge.judge(g, job.value, {"everything": true, "hearing_only": true})
	if job.target == "" or not heard.ready:
		return false
	var prepared: Dictionary = heard.plan_after.prepared
	var run: Dictionary = Connections.begin(prepared.view, prepared.case, prepared.listener)
	if run.impossible or not job.target in run.others:
		return false
	var by_id: Dictionary = {}
	for c in prepared.view.cards:
		by_id[c.id] = c
	run["by_id"] = by_id
	var said: Dictionary = last_said(g)
	var cards: Array = []
	var old: Dictionary = {}   # id -> the day it was last said (-1: a death or a hanging, which nobody forgets)
	for number in Canvas.supports(g, job.value).numbers:
		var id: String = str(Evidence.normalize_card(GameBoard.receipt_by_number(g, int(number))).id)
		if not by_id.has(id) or id in cards:
			continue
		cards.append(id)
		if said.has(id):
			old[id] = said[id]
	# What each of the people it names claims to be goes with the cards, as it does in the town's own reading of them.
	var named: Dictionary = {job.target: true}
	for id in cards:
		_name_people(g, by_id[id], named)
	var calls: Dictionary = job.value.get("reading_challenges", {})
	# What the town has been told of those readings: each call as it was put, the latest if it changed (Codex on #1587), and none from a version
	# the player has since replaced or taken back.
	var old_calls: Dictionary = {}
	var numbers: Array = ProfileJudge._heard_order(g)
	var gone: Dictionary = {}
	for number in numbers:
		ProfileJudge._ancestors(g, int(g.board[number - 1].get("revises", 0)), gone)
	for i in range(g.board.size()):
		if g.board[i].get("withdrawn", false):   # takes back its whole line, whether or not it was ever put to them (as ProfileJudge.judge)
			ProfileJudge._ancestors(g, i + 1, gone)
	for number in numbers:
		if not gone.has(number):
			old_calls.merge(g.board[number - 1].get("workshop_case", {}).get("reading_challenges", {}), true)
	job.merge({"run": run, "cards": cards, "old": old, "calls": calls, "old_calls": old_calls, "parts": 0.0, "faded": 0.0,
		"ctx": prepared.view.cards.filter(func(c): return str(c.kind) in ["claim", "secret_claim"] and not c.id in cards and named.has(str(c.get("source", "")))).map(func(c): return c.id)})
	job["bare"] = Connections.lean(run, job.ctx)
	return not cards.is_empty() and not job.bare.impossible


## How far these cards move its subject (log-odds); null when they can't all be true together.
static func _says(job: Dictionary, ids: Array, calls: Dictionary) -> Variant:
	var x: Dictionary = Connections.lean_challenged(job.run, ids + job.ctx, calls)
	return null if x.impossible else float(x.lean.get(job.target, 0.0)) - float(job.bare.lean.get(job.target, 0.0))


static func _slipped(job: Dictionary, id: String) -> float:
	return _faded(int(job.g.w.day) - int(job.old[id])) if int(job.old[id]) >= 0 else 0.0


## How much of a card has slipped from the mind of somebody of middling Insight after `days`: what CONNECTIONS_ATTENTION_* do for real listeners.
static func _faded(days: int) -> float:
	var W = Tuning.Workshop
	var decay: float = (W.CONNECTIONS_ATTENTION_DECAY_DULL + W.CONNECTIONS_ATTENTION_DECAY_SHARP) / 2.0
	return (1.0 - W.CONNECTIONS_ATTENTION_FLOOR) * (1.0 - exp(-decay * maxi(days, 0)))


## Every card the town has heard -> the day it last did: said before everyone, by anyone, or put to them in a case. -1 for a death or a hanging.
static func last_said(g) -> Dictionary:
	var out: Dictionary = {}
	var note := func(id: String, day: int) -> void: out[id] = maxi(int(out.get(id, day)), day)
	for card in GameBoard.all_receipts(g):
		if str(card.get("kind", "")) == "deduction" or card.get("deleted", false):
			continue
		var id: String = str(Evidence.normalize_card(card).id)
		if str(card.get("kind", "")) in ["death", "execution"]:
			out[id] = -1
		elif Meeting.already_public(g, card):
			var days: Array = card.get("learned", []).filter(func(d): return d.get("public", false)).map(func(d): return int(d.day))
			# Cited by the player, the town heard it that day, however old the card is (Codex on #1587).
			var cited = g.public_citations.get(int(card.get("n", 0)), true)
			if not cited is bool:
				days.append(int(cited))
			note.call(id, days.max() if not days.is_empty() else int(card.get("day", g.w.day)))
	for number in g.public_presentations:
		if int(number) < 1 or int(number) > g.board.size():
			continue
		var day: int = int(g.public_presentations[number]) if g.public_presentations[number] is int else int(g.w.day)
		for id in g.board[int(number) - 1].get("workshop_case", {}).get("cards", []):
			if int(out.get(str(id), 0)) >= 0:
				note.call(str(id), day)
	return out


## Everyone a card is from or about, into `into`.
static func _name_people(g, card: Dictionary, into: Dictionary) -> void:
	for id in [str(card.get("source", "")), str(card.get("subject", ""))] + card.get("subjects", []):
		if g.w.by_id.has(id):
			into[id] = true
	var data: String = JSON.stringify(card.get("data", {}))
	for n in g.w.npcs:
		if "\"%s\"" % n.id in data:
			into[n.id] = true
