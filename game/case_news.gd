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
	var r: Dictionary = weigh(g, value)
	return roundi(100.0 * (float(r.old) - float(r.back)) / (float(r.new) + float(r.old))) if not r.is_empty() else -1


## {"whole", "heard": what all the case's cards, and those the town has heard, say about its subject (log-odds); "new", "old", "back"}, or {}.
static func weigh(g, value: Dictionary) -> Dictionary:
	var target: String = str(value.get("conclusion", {}).get("target", ""))
	if target == "" or value.get("cards", []).is_empty():
		return {}
	var heard: Dictionary = ProfileJudge.judge(g, value, {"everything": true, "hearing_only": true})
	if not heard.ready:
		return {}
	var prepared: Dictionary = heard.plan_after.prepared
	var run: Dictionary = Connections.begin(prepared.view, prepared.case, prepared.listener)
	if run.impossible or not target in run.others:
		return {}
	var by_id: Dictionary = {}
	for c in prepared.view.cards:
		by_id[c.id] = c
	run["by_id"] = by_id
	var said: Dictionary = last_said(g)
	var cards: Array = []
	var old_cards: Dictionary = {}   # id -> the day it was last said (-1: a death or a hanging, which nobody forgets)
	for number in Canvas.supports(g, value).numbers:
		var card: Dictionary = GameBoard.receipt_by_number(g, int(number))
		var id: String = str(Evidence.normalize_card(card).id)
		if not by_id.has(id) or id in cards:
			continue
		cards.append(id)
		if said.has(id):
			old_cards[id] = said[id]
	# What each of the people it names claims to be goes with the cards, as it does in the town's own reading of them.
	var named: Dictionary = {target: true}
	for id in cards:
		_name_people(g, by_id[id], named)
	var ctx: Array = prepared.view.cards.filter(func(c): return str(c.kind) in ["claim", "secret_claim"] and not c.id in cards and named.has(str(c.get("source", "")))).map(func(c): return c.id)
	var calls: Dictionary = value.get("reading_challenges", {})
	var old_calls: Dictionary = {}
	for number in g.public_presentations:
		if int(number) >= 1 and int(number) <= g.board.size():
			var before: Dictionary = g.board[int(number) - 1].get("workshop_case", {}).get("reading_challenges", {})
			for id in before:
				if calls.has(id):
					old_calls[id] = calls[id]
	var bare: Dictionary = Connections.lean(run, ctx)
	if bare.impossible:
		return {}
	# How far these cards move the subject; null when they can't all be true together.
	var says := func(ids: Array, with_calls: Dictionary) -> Variant:
		var x: Dictionary = Connections.lean_challenged(run, ids + ctx, with_calls)
		return null if x.impossible else float(x.lean.get(target, 0.0)) - float(bare.lean.get(target, 0.0))
	var whole = says.call(cards, calls)
	var had = says.call(old_cards.keys(), old_calls) if not old_cards.is_empty() else 0.0
	if whole == null or had == null:
		return {}
	var out := {"whole": whole, "heard": had, "new": absf(whole - had), "old": absf(had), "back": 0.0}
	if out.new + out.old <= SAYS_NOTHING:
		return {}
	if out.old > 0.0:
		# Each old card's part in it: midway between what it says alone and what the case loses without it.
		var sum := 0.0
		var faded := 0.0
		for id in old_cards:
			var f: float = _faded(int(g.w.day) - int(old_cards[id])) if int(old_cards[id]) >= 0 else 0.0
			var alone = says.call([id], calls)
			var without = says.call(cards.filter(func(x): return x != id), calls)
			var part: float = ((absf(alone) if alone != null else 0.0) + (absf(whole - without) if without != null else 0.0)) / 2.0
			sum += part
			faded += part * f
		if sum > 0.02:
			out.back = out.old * faded / sum
	return out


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
