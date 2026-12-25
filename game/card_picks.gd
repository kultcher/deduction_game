## The player's picks on a case's cards, scored against the truth (Michael, Dec 23 to 25; docs/design/card_choices.md).
## A case whose picks are right, and weren't obvious, is heard a little more strongly.
##
## - A pick is what the player says a card means: who a reading is about, who holds the gift or burden it names, which Town
##   Hall role is in play, or a Lying, Mistaken or Delusional call.
## - It counts only if its card is in the case and the answer makes the case's claim at least RELEVANT_ODDS times as likely.
## - A right one earns 1 - p and a wrong one loses p, where p is its chance from everything on the player's own board. So
##   an obvious pick earns next to nothing, and guessing doesn't pay.
## - The score pushes each listener's acting suspicion of the case's subject, toward evil or good as the case argues, by at most
##   PUSH. Below zero it pushes the other way, but no further than the case itself moved them. With nothing picked, nothing happens.
##
## It's the truth, so the player must not learn it in play: the push lands after the town has answered, and no badge, preview or
## reply mentions it. Only the dev log does.
extends RefCounted

const Solver = preload("res://workshop/solver.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Shared = preload("res://workshop/shared_ledger.gd")
const Canvas = preload("res://workshop/canvas_model.gd")
const Challenges = preload("res://workshop/reading_challenges.gd")
const TimeModel = preload("res://workshop/chronology.gd")
const Evidence = preload("res://workshop/live_evidence.gd")
const Assess = preload("res://workshop/live_assessment.gd")
const Tuning = preload("res://sim/tuning.gd")
const Mind = preload("res://sim/mind.gd")

## The claims a score can push, and which way. Any other says nothing about whether its subject is good or evil.
const TOWARD: Dictionary = {"evil": 1.0, "suspicious": 1.0, "demon": 1.0, "good": -1.0}
## A push too small to matter, tried and taken back so that every score takes as long to settle.
const TRIAL: float = 0.01


## Case `ded` has just been put to `listeners`, and they've answered. Anything an earlier version earned went on counting until
## now, so that its going, like this version's coming, shows in no reply (stand-in review of #1477). `moved` is each listener's
## suspicion of the subject before and after the case, {id: [before, after]}: a poor score can undo what the case did to them, and
## no more, so a wrong pick never leaves them further from the claim than silence would have (Michael, Dec 25).
static func heard(g, listeners: Array, ded: Dictionary, moved: Dictionary = {}) -> void:
	if not ded.has("workshop_case"):
		return
	var number: int = int(ded.get("n", 0))
	var subject: String = str(ded.get("conclusion", {}).get("a", ""))
	var toward: float = float(TOWARD.get(str(ded.get("conclusion", {}).get("type", "")), 0.0))
	var result: Dictionary = _standing(g, ded, toward) if toward != 0.0 and g.w.by_id.has(subject) else {"score": 0.0, "picks": []}
	var push: float = push_for(float(result.score))
	var versions: Array = preload("res://game/game_presentation.gd")._case_versions(g, number)
	# What the case first did to each listener, kept with its score: one who already holds the case isn't moved by hearing it again.
	if not result.has("gained"):
		result["gained"] = {}
	# One score is felt once, whichever case it's told by: the same cards filed anew take the first case's push with its score.
	if not result.has("told_by"):
		result["told_by"] = []
	result.told_by.append(number)
	versions = versions + result.told_by
	for n in listeners:
		var dropped: bool = _drop(n, func(m): return int(m.case) in versions)
		# With picks on it, every case takes the same work here, whatever they earned, so the wait gives nothing away.
		if not dropped and result.picks.is_empty() and push == 0.0:
			continue
		# An evil listener's goes to its good self, which answers and votes for it as usual.
		var mind = n.shadow if n.is_evil() else n
		if n.id == subject:
			_settle(g, n, mind, subject)
			continue
		var was: Array = moved.get(n.id, [0.5, 0.5])
		var gained: float = maxf(float(result.gained.get(n.id, 0.0)), toward * (_log_odds(was[1]) - _log_odds(was[0])))
		result.gained[n.id] = gained
		var stood: float = _settle(g, n, mind, subject)
		var mine: Dictionary = {"push": toward * push, "day": int(g.w.day), "case": number, "cost": push < 0.0}
		if push > 0.0:
			# The latest good case about someone stands in for an earlier one. A cost is its own case's, and is only added.
			_drop(n, func(m): return not m.cost, subject)
		# Tried first a touch off for a good score or none, since bringing a mind up to date with no news is quicker.
		if push >= 0.0:
			mine.push += toward * TRIAL
		n.case_merit[subject] = n.case_merit.get(subject, []) + [mine]
		var now: float = _settle(g, n, mind, subject)
		var lost: float = toward * (_log_odds(stood) - _log_odds(now))
		if push >= 0.0:
			mine.push = toward * push
		elif lost > gained:
			mine.push *= gained / lost
		if push == 0.0:
			_drop(n, func(m): return int(m.case) == number, subject)
		_settle(g, n, mind, subject)


## Takes out what `n` holds that `which` picks, about `subject` or anyone. True if there was any.
static func _drop(n, which: Callable, subject: String = "") -> bool:
	var any: bool = false
	for id in n.case_merit.keys():
		if subject != "" and id != subject:
			continue
		var kept: Array = n.case_merit[id].filter(func(m): return not which.call(m))
		any = any or kept.size() < n.case_merit[id].size()
		if kept.is_empty():
			n.case_merit.erase(id)
		else:
			n.case_merit[id] = kept
	return any


## `mind`'s suspicion of `subject`, brought up to date with what `n` holds from case scores.
static func _settle(g, n, mind, subject: String) -> float:
	if mind == null:
		return 0.5
	mind.case_merit = n.case_merit
	Mind.refresh_beliefs(g.w, mind, " (how well the Demonologist read the cards)")
	return Mind.susp(mind, subject) if n.id != subject else 0.5


static func _log_odds(chance: float) -> float:
	var p: float = clampf(chance, 0.001, 0.999)
	return log(p / (1.0 - p))


## `n` was shown a revision in private: what the old version earned goes, once they've answered.
static func revised_in_private(g, n, ded: Dictionary) -> void:
	var older: Array = preload("res://game/game_presentation.gd")._case_versions(g, int(ded.get("n", 0))).slice(1)
	var mind = n.shadow if n.is_evil() else n
	if _drop(n, func(m): return int(m.case) in older) and mind != null:
		Mind.refresh_beliefs(g.w, mind, " (a case revised)")


## `real` no longer holds case `number`: it was taken back. (A revision's old version goes in `heard`, after the replies.)
static func retract(real, number: int) -> void:
	_drop(real, func(m): return int(m.case) == number)


## How far a score pushes, toward the case's claim or, below zero, away from it (Michael, Dec 25: a blank answer is free, a pick is a risk).
static func push_for(score: float) -> float:
	var share: float = clampf(score / Tuning.CardPicks.FULL_SCORE, -1.0, 1.0)
	return Tuning.CardPicks.PUSH * (share if share >= 0.0 else share * Tuning.CardPicks.MISS_SHARE)


## `words` (Connections.words_push) with what `n` holds from case scores added, each faded to `day`. The two stay apart on the
## NPC: an answer the player gave is cited and held to, and a score never is.
static func with_words(n, words: Dictionary, day: int) -> Dictionary:
	if n.case_merit.is_empty():
		return words
	var fade: float = Tuning.Workshop.CONNECTIONS_CASE_FADE
	var out: Dictionary = words.duplicate(true)
	for id in n.case_merit:
		var push: float = 0.0
		for m in n.case_merit[id]:
			push += float(m.push) * pow(fade, maxi(0, day - int(m.day)))
		if out.has(id):
			push += float(out[id].get("push", 0.0)) * pow(fade, maxi(0, day - int(out[id].get("day", day))))
		out[id] = {"push": push, "day": day}
	return out


## The case's score. New evidence is scored afresh (Michael, Dec 24). With none, a case for the same claim about the same person
## earns no more than those cards already have, revised or filed anew, so trying other picks on them gains nothing.
static func _standing(g, ded: Dictionary, toward: float) -> Dictionary:
	var number: int = int(ded.get("n", 0))
	if g.pick_scores.has(number):
		return g.pick_scores[number]
	var subject: String = str(ded.conclusion.a)
	var best: Dictionary = {}
	var seen: Dictionary = {}
	for v in g.pick_scores:
		var earlier: Dictionary = g.board[v - 1]
		if str(earlier.conclusion.get("a", "")) != subject or float(TOWARD.get(str(earlier.conclusion.get("type", "")), 0.0)) != toward:
			continue
		for x in earlier.get("supports", []):
			seen[int(x)] = true
		if not earlier.get("supports", []).any(func(x): return x in ded.get("supports", [])):
			continue  # it shares no card with this one, so its score isn't these cards'
		if best.is_empty() or float(g.pick_scores[v].score) > float(best.score):
			best = g.pick_scores[v]
	var fresh: bool = best.is_empty() or preload("res://game/game_presentation.gd").new_evidence({"supports": seen.keys()}, ded)
	var result: Dictionary = score(g, ded.workshop_case) if fresh else best
	# A case with no picks is remembered too, or its picks could be added once the town had answered it.
	g.pick_scores[number] = result
	if fresh and not result.picks.is_empty():
		g.w.dlog.add("card_picks", "player", subject, {"card": number, "score": result.score, "picks": result.picks},
			"Case #%d's picks score %.2f." % [number, result.score])
	return result


## {"score", "picks": [{"card", "pick", "right", "p", "odds", "counts"}]} for a compiled Workshop case. `board`: the worlds, when the
## caller has them already (board_odds, the slow part: 2 to 3 seconds late in a case).
static func score(g, value: Dictionary, board: Dictionary = {}) -> Dictionary:
	var out: Dictionary = {"score": 0.0, "picks": []}
	var view: Dictionary = preload("res://game/workshop_canvas.gd").view(g)
	var picks: Array = picks_of(g, view, value)
	if picks.is_empty():
		return out
	if board.is_empty():
		board = board_odds(g, view, str(value.conclusion.target))
	if board.is_empty():
		return out
	var claim: Callable = _claim(board.view, value.conclusion)
	for pick in _joined(picks):
		var odds: Dictionary = weigh(board, pick, claim)
		var counts: bool = float(odds.odds) >= Tuning.CardPicks.RELEVANT_ODDS
		out.picks.append({"card": pick.card, "pick": pick.says, "right": pick.right, "p": odds.p, "odds": odds.odds, "counts": counts})
		if counts:
			out.score += (1.0 - odds.p) if pick.right else -odds.p
	return out


## The same thing said on several cards is one judgement: one gift Delusional, one Burden's holder, one person's lies (Michael, Dec 25).
## It's right only if every one of them is, and as likely as all of them together.
static func _joined(picks: Array) -> Array:
	var out: Array = []
	var by_fact: Dictionary = {}
	for pick in picks:
		var fact: String = str(pick.get("fact", ""))
		if fact == "" or not by_fact.has(fact):
			var one: Dictionary = pick.duplicate()
			one["all"] = [pick.share]
			one["share"] = func(view, world, i): return one.all.map(func(share): return float(share.call(view, world, i))).min()
			out.append(one)
			if fact != "":
				by_fact[fact] = one
			continue
		by_fact[fact].all.append(pick.share)
		by_fact[fact].right = by_fact[fact].right and pick.right
	return out


## Every possible world and its weight, from everything on the player's own board, heard by the average listener: {"view", "worlds",
## "weights"}, or {} when nothing fits.
static func board_odds(g, view: Dictionary, target: String) -> Dictionary:
	var PJ = preload("res://game/profile_judge.gd")
	var usable: Array = view.cards.filter(func(c): return not c.get("unweighable", false) and not c.get("kind", "") in ["opinion", "accusation"]).map(func(c): return c.id)
	var judged: Dictionary = PJ.judge(g, _whole_board(view, target, usable), {"hearing_only": true})
	if not judged.get("ready", false):
		# One card nobody can weigh refuses the lot: leave out each that is refused alone.
		usable = usable.filter(func(id): return Assess.prepare(preload("res://game/workshop_canvas.gd").snapshot(g, _whole_board(view, target, [id]), "", "meeting")).ready)
		judged = PJ.judge(g, _whole_board(view, target, usable), {"hearing_only": true}) if not usable.is_empty() else {}
		if not judged.get("ready", false):
			return {}
	var plan: Dictionary = judged.plan_after
	var doubt: Dictionary = judged.doubt_after
	var adj: Dictionary = Shared._doubt_adjusted(plan, {}, doubt.get("pre_eval", {}), doubt.get("full", {}), doubt.get("honest", {}), doubt.get("dishonest", null))
	var q: Dictionary = Solver.empty_case()
	q.cards = plan.prepared.case.cards.duplicate()
	q.conclusion = {"type": "evil", "target": target, "at": adj.view.alignment_epoch}
	var was: Array = [CaseEval.capture_worlds, CaseEval.captured]
	CaseEval.capture_worlds = true
	CaseEval.captured = []
	var ev: Dictionary = CaseEval.evaluate(adj.view, q, adj.listener)
	var got: Array = CaseEval.captured
	CaseEval.capture_worlds = was[0]
	CaseEval.captured = was[1]
	if ev.get("impossible", false) or got.is_empty():
		return {}
	return {"view": adj.view, "worlds": Solver.universe(adj.view), "weights": got[-1].worlds}


## A case against `target` citing `cards`.
static func _whole_board(view: Dictionary, target: String, cards: Array) -> Dictionary:
	var m = Canvas.new(view)
	m.contradiction_links = true  # cards that clash both stay
	var premise: String = m.add_premise(target, "evil", Vector2.ZERO)
	for id in m.nodes.keys():
		if m.nodes[id].kind == "evidence" and m.nodes[id].card in cards:
			m.connect_cards(id, premise)
	return m.compile(premise)


## A pick's chance, and how many times likelier it makes the claim (its odds with the pick over its odds without knowing).
static func weigh(board: Dictionary, pick: Dictionary, claim: Callable) -> Dictionary:
	var total: float = 0.0
	var claimed: float = 0.0
	var picked: float = 0.0
	var both: float = 0.0
	for i in range(mini(board.weights.size(), board.worlds.size())):
		var weight: float = board.weights[i]
		if weight <= 0.0:
			continue
		var world: Dictionary = board.worlds[i]
		var share: float = weight * float(pick.share.call(board.view, world, i))
		var holds: bool = claim.call(world)
		total += weight
		picked += share
		if holds:
			claimed += weight
			both += share
	if picked <= 0.0 or claimed <= 0.0 or claimed >= total:
		return {"p": picked / total if total > 0.0 else 0.0, "odds": 0.0}  # it can't move the claim, or be judged
	var before: float = claimed / (total - claimed)
	var against: float = picked - both
	return {"p": picked / total, "odds": 1000.0 if against <= both * 0.001 / before else minf(1000.0, both / against / before)}


static func _claim(view: Dictionary, conclusion: Dictionary) -> Callable:
	var at = conclusion.get("at", view.get("alignment_epoch", ""))
	var target: String = str(conclusion.target)
	var position: String = {"good": "good", "demon": "demon"}.get(str(conclusion.type), "evil")
	return func(world): return Solver.position_holds(view, world, target, position, at)


## The case's picks this can judge: [{"card", "says", "right", "share": Callable(view, world, index) -> 0..1}]. `share` is how much of
## a world agrees with the pick: 1, 0, or a part where several people could equally be the one the reading means.
## Not judged: why someone was out, whom a Lamplighter counted, which of a Psychologist's statements was false, and a call on a
## Medium's honest mistake in passing a reading on. The worlds hold none of those.
static func picks_of(g, view: Dictionary, value: Dictionary) -> Array:
	var out: Array = []
	for id in value.get("cards", []):
		var card: Dictionary = Solver.card_by_id(view, id)
		if card.is_empty():
			continue
		var call: Dictionary = value.get("reading_challenges", {}).get(id, {})
		var pick: Dictionary = _call(g.w, card, call) if not call.is_empty() else _answer(g.w, card, value.get("answers", {}).get(id, {}))
		if not pick.is_empty():
			pick["card"] = id
			out.append(pick)
	return out


static func _answer(w, card: Dictionary, answer: Dictionary) -> Dictionary:
	var data: Dictionary = card.get("data", {}) if card.get("data", {}) is Dictionary else {}
	if card.get("kind", "") == "town_hall":
		return _town_hall(w, data.get("roles", []), str(answer.get("in_play_role", "")))
	var named: Array = answer.get("positive", []).filter(func(p): return w.by_id.has(str(p)))
	if card.get("kind", "") == "event" and card.get("event", "") == "curse":
		return {} if named.is_empty() else {"says": "%s turned" % named[0], "right": int(w.by_id[named[0]].turned_day) >= 0,
			"share": func(view, world, _i): return 1.0 if world.get("converted", -1) == Solver.person_index(view, named[0]) else 0.0}
	if card.get("kind", "") != "report" or (named.is_empty() and answer.get("blocks", []).is_empty()):
		return {}
	var when: Dictionary = card.get("observed_at", {})
	match str(card.get("role", "")):
		"seer":
			return _seer(w, card, named[0], str(answer.get("registration", "")))
		"augur":
			return _each(w, named, "demon", when)
		"archivist":
			return _one_of(data.get("pair", []), named[0], func(view, world, p): return Solver.position_holds(view, world, p, "minion"),
				_dealt_role(w, w.by_id[named[0]]) == str(data.get("role", "")))
		"chronicler":
			return _each(w, named, "minion", when)
		"clerk":
			var role: String = str(data.get("role", ""))
			return _one_of(data.get("pair", []), named[0], func(view, world, p):
				return not TimeModel.evil_at(view, world, p, when) and _claims(w, p) in ["", role], _dealt_role(w, w.by_id[named[0]]) == role)
		"rumormonger":
			var burden: String = str(data.get("secret", ""))
			return {"says": "%s: %s" % [named[0], burden], "fact": "%s %s" % [named[0], burden], "right": w.by_id[named[0]].secret_mod == burden,
				"share": func(view, world, _i): return 1.0 if _holds(view, world, named[0], burden) else 0.0}
		"dowser", "magistrate", "surveyor":
			return _registers(w, view_people(w), named, answer.get("marked", []), answer.get("blocks", []), when)
		"diviner":
			return _each(w, named, "minion", when)
	return {}


static func view_people(w) -> Dictionary:
	var homes: Dictionary = {}
	for n in w.npcs:
		homes[n.home_block] = homes.get(n.home_block, []) + [n.id]
	return homes


## Everyone named is a Minion, or the Demon.
static func _each(w, named: Array, what: String, when: Dictionary) -> Dictionary:
	if what == "demon" and _scion_risen(w, when):
		return {}
	var said: String = "%s: %s" % [", ".join(PackedStringArray(named)), what]
	return {"says": said, "fact": said,
		"right": named.all(func(p): return p in w.initial_minion_ids if what == "minion" else p == _first_demon(w)),
		"share": func(view, world, _i): return 1.0 if named.all(func(p): return Solver.position_holds(view, world, p, what)) else 0.0}


## Exactly one of `pair` is who the reading means: `who`. `could` says whether someone could be.
static func _one_of(pair: Array, who: String, could: Callable, right: bool) -> Dictionary:
	return {"says": who, "right": right, "share": func(view, world, _i):
		var able: Array = pair.filter(func(p): return could.call(view, world, p))
		return 1.0 / able.size() if who in able else 0.0}


## Whom a count found evil: each named, and someone on each block named. One marked as "registered because Marked" was Marked instead.
static func _registers(w, homes: Dictionary, named: Array, marked: Array, blocks: Array, when: Dictionary) -> Dictionary:
	var evil: Array = named.filter(func(p): return not p in marked)
	return {"says": ", ".join(PackedStringArray(named + blocks)),
		"right": evil.all(func(p): return _evil_then(w, p, when)) and marked.all(func(p): return w.by_id[p].secret_mod == "marked")
			and blocks.all(func(b): return homes.get(b, []).any(func(p): return _evil_then(w, p, when))),
		"share": func(view, world, _i):
			var was_evil := func(p) -> bool: return TimeModel.evil_at(view, world, p, when)
			var agrees: bool = evil.all(was_evil) and marked.all(func(p): return _holds(view, world, p, "marked")) \
				and blocks.all(func(b): return homes.get(b, []).any(was_evil))
			return 1.0 if agrees else 0.0}


## Why a Seer's "yes" named `who`. Said without a reason it's taken as the Demon, which is what the reading says.
static func _seer(w, card: Dictionary, who: String, why: String) -> Dictionary:
	if _scion_risen(w, card.get("observed_at", {})):
		return {}
	var source = w.by_id.get(str(card.get("source", "")))
	match why:
		"marked":
			return {"says": "%s: Marked" % who, "right": w.by_id[who].secret_mod == "marked" and not _first_demon(w) in card.data.pair,
				"share": func(view, world, _i): return 1.0 if _holds(view, world, who, "marked") else 0.0}
		"red_herring":
			# The worlds hold no Red Herring: it's one of the good in the pair, where a good Seer's yes found no Demon.
			var honest: bool = source != null and not _evil_then(w, source.id, card.observed_at) and source.role == "seer"
			return _one_of(card.data.pair, who, func(view, world, p): return not TimeModel.evil_at(view, world, p, card.observed_at) \
				and not TimeModel.evil_at(view, world, str(card.source), card.observed_at) and not card.data.pair.any(func(x): return Solver.position_holds(view, world, x, "demon")),
				honest and str(source.red_herring) == who and not _first_demon(w) in card.data.pair).merged({"says": "%s: Red Herring" % who}, true)
	return _each(w, [who], "demon", card.get("observed_at", {}))


## Which of two gifts is in play: the one a good soul claims, in worlds where one does, and either in the rest.
static func _town_hall(w, roles: Array, role: String) -> Dictionary:
	if role == "" or roles.size() != 2:
		return {}
	var other: String = str(roles[0] if str(roles[1]) == role else roles[1])
	var claimants := func(r: String) -> Array: return w.npcs.filter(func(n): return _claims(w, n.id) == r).map(func(n): return n.id)
	var mine: Array = claimants.call(role)
	var theirs: Array = claimants.call(other)
	var good := func(view, world, ids: Array) -> bool: return ids.any(func(p): return not (world.evil & (1 << Solver.person_index(view, p))))
	return {"says": "%s in play" % role, "fact": "%s in play" % role, "right": w.npcs.any(func(n): return _dealt_role(w, n) == role),
		"share": func(view, world, _i):
			var a: bool = good.call(view, world, mine)
			return 0.5 if a == good.call(view, world, theirs) else (1.0 if a else 0.0)}


## A Lying, Mistaken or Delusional call on a reading.
static func _call(w, card: Dictionary, call: Dictionary) -> Dictionary:
	var mode: String = Challenges.canonical(call.get("mode", ""))
	if card.has("relay_source") and str(call.get("attribution", "")) == "transmission":
		# A Medium lies about what it was told only if it's evil.
		var medium: String = str(card.relay_source)
		var at: Dictionary = card.get("relay_observed_at", card.get("observed_at", {}))
		if mode != "lying" or not w.by_id.has(medium):
			return {}
		return {"says": "%s lied" % medium, "fact": "%s lied" % medium, "right": _evil_then(w, medium, at),
			"share": func(view, world, _i): return 1.0 if TimeModel.evil_at(view, world, medium, at) else 0.0}
	var teller: String = str(card.get("source", ""))
	if not w.by_id.has(teller):
		return {}
	var when: Dictionary = card.get("observed_at", {})
	if mode == "delusional":
		return {"says": "%s is Delusional" % teller, "fact": "%s delusional" % teller, "right": w.by_id[teller].secret_mod == "delusional",
			"share": func(view, world, _i): return 1.0 if _holds(view, world, teller, "delusional") else 0.0}
	var told: Dictionary = _told(w.by_id[teller], card)
	if told.is_empty() or not mode in ["lying", Challenges.HONEST]:
		return {}
	var lying: bool = mode == "lying"
	var wrong: bool = not bool(told.get("true", true))
	if card.role == "seer" and bool(card.data.get("yes", false)) and not _scion_risen(w, when):
		wrong = not _first_demon(w) in card.data.pair  # a Red Herring or a Marked soul makes it wrong too
	var memo: Dictionary = {}  # what the reading says, world by world: asked once a judgement
	return {"says": "%s %s" % [teller, "lied" if lying else "was mistaken"], "fact": "%s lied" % teller if lying else "",
		"right": bool(told.get("fake", false)) if lying else (wrong and not told.get("fake", false)),
		"share": func(view, world, i):
			if not memo.has("holds"):
				memo["holds"] = Solver.reading_holds_table(view, card)
				memo["checked"] = memo.holds.has(0)
			if TimeModel.evil_at(view, world, teller, when) != lying:
				return 0.0
			# The worlds can't check a reading of who walked where: there a lie is as likely as its teller being evil, and an
			# honest mistake can't be judged.
			if not memo.checked:
				return 1.0 if lying else 0.0
			return 1.0 if i < memo.holds.size() and memo.holds[i] == 0 else 0.0}


## The teller's own record of the reading on this card.
static func _told(n, card: Dictionary) -> Dictionary:
	var Bridge = preload("res://game/workshop_bridge.gd")
	for e in n.info_log:
		if str(e.get("role", "")) == str(card.get("role", "")) and Evidence.normalize_card(Bridge._reading(n.id, e)).id == card.id:
			return e
	return {}


static func _holds(view: Dictionary, world: Dictionary, id: String, burden: String) -> bool:
	return str(world.get("modifier", "")) == burden and (int(world.get("holders", 0)) & (1 << Solver.person_index(view, id))) != 0


static func _claims(w, id: String) -> String:
	for i in range(w.public_claims.size() - 1, -1, -1):
		if str(w.public_claims[i].who) == id:
			return str(w.public_claims[i].role)
	return ""


static func _dealt_role(w, n) -> String:
	return "scion" if n.id == w.scion_rose else str(n.role)


static func _first_demon(w) -> String:
	return str(w.scion_rose_from) if w.scion_rose != "" else str(w.demon_id)


## Whether a Scion had taken over when the reading was made: the worlds don't follow who the Demon is after that.
static func _scion_risen(w, when: Dictionary) -> bool:
	return w.scion_rose != "" and int(when.get("day", 0)) >= int(w.scion_rose_day)


## Evil when a reading was made. Whoever the curse turned (at a hanging, so from that night) was until the totem burned (by day).
static func _evil_then(w, id: String, when: Dictionary) -> bool:
	var n = w.by_id[id]
	if id in w.initial_evil_ids:
		return true
	var day: int = int(when.get("day", 0))
	var from: int = int(n.turned_day) if str(when.get("phase", "")) == "night" else int(n.turned_day) + 1
	return int(n.turned_day) >= 0 and day >= from and (int(n.freed_day) < 0 or day < int(n.freed_day))
