## The player's picks on a case's cards, scored against the truth (Michael, Dec 23 to 25; docs/design/card_choices.md).
## A case whose picks are right, and weren't obvious, is heard a little more strongly.
##
## - A pick is what the player says a card means: who a reading is about, who holds the gift or burden it names, which Town
##   Hall role is in play, or a Lying, Mistaken or Delusional call.
## - It counts only if its card is in the case and the answer makes the case's claim at least RELEVANT_ODDS times as likely.
## - A right one earns 1 - p and a wrong one loses p, where p is its chance from everything on the player's own board. So
##   an obvious pick earns next to nothing, and a blank costs nothing.
## - What a pick was worth when its card was first heard is what it stays worth, for as long as it's in the case.
## - The score pushes each listener's acting suspicion of the case's subject, toward evil or good as the case argues, by at most
##   PUSH in all, and costs come off after that. Below zero it pushes the other way, but no further than the case itself moved them. With nothing picked, nothing happens.
## - A pick counts once, however many cases tell it. A new case adds its own picks to an earlier one's, and a revision replaces its old
##   version (Michael, Dec 26).
##
## It's the truth, so the player must not learn it in play: the push lands after the town has answered, and no badge, preview or
## reply mentions it. Only the dev log does.
extends RefCounted

const C = preload("res://sim/content.gd")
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
## A push past the most picks can do, tried and taken back to see how far one moves a listener.
const FAR: float = 0.53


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
	var result: Dictionary = _standing(g, ded, toward) if toward != 0.0 and g.w.by_id.has(subject) else _sum([])
	var older: Array = _case_versions(g, number).slice(1)
	var answered: bool = result.get("answered", false) or older.any(func(v): return g.pick_scores.get(v, {}).get("answered", false))
	# The same answer in a case that argues the other way is another pick.
	var picks: Dictionary = {}
	for pick in result.picks:
		picks["%+d %s" % [int(toward), pick.key]] = pick.worth
	g.case_moved_at += 1
	for n in listeners:
		_drop(n, older, number, subject, picks)
		var was: Array = moved.get(n.id, [0.5, 0.5])
		_moved_by(g, number, n.id, _log_odds(was[1]) - _log_odds(was[0]))
		# With an answer on it, or on a version before it, every case takes the same work here, whether or not it could be judged and
		# whatever it earned, so the wait gives nothing away.
		if not answered:
			continue
		# An evil listener's goes to its good self, which answers and votes for it as usual.
		var mind = n.shadow if n.is_evil() else n
		if n.id == subject:
			_settle(g, n, mind, subject)
			continue
		if not n.case_merit.has(subject):
			n.case_merit[subject] = {"told": {}, "cases": {}}
		var merit: Dictionary = n.case_merit[subject]
		# How pushes away from the claim move them, tried on what they'd think without this case's own picks: [push, suspicion, chance
		# of evil] each time, the third near the limit itself. Every settling has news, whatever the picks were worth, since one with none
		# is quicker and would show in the wait (stand-in review of #1496).
		merit["without"] = number
		var won: float = maxf(0.0, toward * moved_so_far(g, number, n.id))
		var far: Array = _try(g, n, mind, subject, toward, FAR)
		var stood: Array = _try(g, n, mind, subject, toward, 0.0)
		var tries: Array = [stood, _try(g, n, mind, subject, toward, clampf(1.1 * _undoing(n, toward, [stood, far], won), 0.1, 0.47)), far]
		merit.erase("trial")
		merit.erase("without")
		for key in picks:
			var tellers: Dictionary = merit.told.get(key, {})
			tellers[number] = picks[key]
			merit.told[key] = tellers
		merit.cases[number] = {"toward": toward, "day": int(g.w.day), "at": g.case_moved_at, "tries": tries, "most": _undoing(n, toward, tries, won)}
		_tidy(n, subject)
		_settle(g, n, mind, subject)


## `n`'s suspicion and chance of `subject` being evil with a push of `push` away from the claim.
static func _try(g, n, mind, subject: String, toward: float, push: float) -> Array:
	n.case_merit[subject]["trial"] = -toward * push
	return [push, _settle(g, n, mind, subject), _chance(g, mind, subject)]


## The push that would undo `won` with `n`, going by `tries`, smallest push first. A push moves the chance's log-odds evenly, and between
## two tries suspicion follows the chance evenly. Someone settled doesn't move at all, and goes by their trust in the player instead.
static func _undoing(n, toward: float, tries: Array, won: float) -> float:
	var first: Array = tries[0]
	var last: Array = tries[-1]
	var rate: float = absf(_log_odds(first[2]) - _log_odds(last[2])) / last[0]
	if rate < 0.02 or absf(first[1] - last[1]) < 0.0001:
		return won / maxf(0.1, n.credibility)
	var back: float = 1.0 / (1.0 + exp(toward * won - _log_odds(first[1])))
	for i in range(1, tries.size()):
		var a: Array = tries[i - 1]
		var b: Array = tries[i]
		if toward * (b[1] - back) > 0.0:
			continue  # not far enough yet
		var chance: float = lerpf(a[2], b[2], inverse_lerp(a[1], b[1], back)) if absf(a[1] - b[1]) > 0.0001 else a[2]
		return absf(_log_odds(first[2]) - _log_odds(chance)) / rate
	return 1.0  # more than any picks can undo


## `mind`'s chance that `subject` is evil, as its last refresh had it.
static func _chance(g, mind, subject: String) -> float:
	if mind == null:
		return 0.5
	var last: Dictionary = g._workshop_evaluations.get(mind.id + (":cover" if mind.is_shadow else ":good"), {}).get("proposal", {})
	return float(last.get("connections", {}).get("posterior", {}).get(subject, 0.5))


static func _case_versions(g, number: int) -> Array:
	return preload("res://game/game_presentation.gd")._case_versions(g, number)


## Whom case `v` is about and which way it argues.
static func _claims_of(g, v: int) -> Array:
	var c: Dictionary = g.board[v - 1].get("conclusion", {})
	return [str(c.get("a", "")), float(TOWARD.get(str(c.get("type", "")), 0.0))]


## How far case `number` has moved `id`, toward evil or, below zero, good: where they stood when they were last told it or an earlier
## version, in public or in private. A version that argued the other way counts, since that's ground lost. None of it does once a
## version has been about someone else, which took back all it had said of this one's subject (stand-in reviews of #1489 and #1493).
static func moved_so_far(g, number: int, id: String) -> float:
	var at: int = -1
	var total: float = 0.0
	for v in _case_versions(g, number):
		var told: Array = g.case_moved.get(v, {}).get(id, [])
		if not told.is_empty() and int(told[1]) > at:
			at = int(told[1])
			total = float(told[0]) if _claims_of(g, v)[0] == _claims_of(g, number)[0] else 0.0
	return total


## Adds a hearing's `change` to that. One who already holds the case isn't moved by hearing it again, or only by what had faded.
static func _moved_by(g, number: int, id: String, change: float) -> void:
	var before: float = moved_so_far(g, number, id)
	var total: float = before + change if before * change <= 0.0 else (before if absf(before) > absf(change) else change)
	if not g.case_moved.has(number):
		g.case_moved[number] = {}
	g.case_moved[number][id] = [total, g.case_moved_at]


## Takes `cases` out of what `n` holds. Case `by`, when it replaces them, takes their place among the tellers of any of its `picks`.
## True if there was any.
static func _drop(n, cases: Array, by: int = 0, about: String = "", picks: Dictionary = {}) -> bool:
	var any: bool = false
	for subject in n.case_merit.keys():
		var told: Dictionary = n.case_merit[subject].told
		for key in told.keys():
			var tellers: Dictionary = {}
			for v in told[key]:
				if not v in cases:
					tellers[v] = told[key][v]
					continue
				any = true
				if by > 0 and subject == about and picks.has(key):
					tellers[by] = told[key][v]
					n.case_merit[subject].cases[by] = n.case_merit[subject].cases[v]  # until `heard` puts its own there
			told[key] = tellers
		_tidy(n, subject)
	return any


static func _tidy(n, subject: String) -> void:
	var merit: Dictionary = n.case_merit[subject]
	for key in merit.told.keys():
		if merit.told[key].is_empty():
			merit.told.erase(key)
	for v in merit.cases.keys():
		if not merit.told.values().any(func(tellers): return tellers.has(v)):
			merit.cases.erase(v)
	if merit.told.is_empty():
		n.case_merit.erase(subject)


## What each case `n` holds about `subject` pushes, toward evil or, below zero, good, faded to `day` (-1: not faded): [{"case", "push",
## "cost"}]. The same thing said by several cases counts once. It's right only if none of them is wrong about it, and worth what it was
## when last told so, fading from then. It belongs to the first case still standing that told it so, whose ground a wrong one undoes, so
## no ground is undone twice.
static func by_case(n, subject: String, day: int = -1) -> Array:
	var merit: Dictionary = n.case_merit.get(subject, {})
	var sums: Dictionary = {}
	for all in merit.get("told", {}).values():
		var tellers: Array = all.keys().filter(func(v): return v != merit.get("without", 0) and merit.cases.has(v))
		for which in [func(v): return float(all[v]) < 0.0, func(v): return float(all[v]) > 0.0]:
			var agree: Array = tellers.filter(which)
			if agree.is_empty():
				continue
			var last: int = agree.reduce(func(a, b): return b if int(merit.cases[b].at) > int(merit.cases[a].at) else a)
			var sum: Array = sums.get(agree[0], [0.0, 0.0])
			sum[0] += float(all[last])
			sum[1] += float(all[last]) * _fade(merit.cases[last], day)
			sums[agree[0]] = sum
			break
	var out: Array = []
	for v in sums:
		var held: Dictionary = merit.cases[v]
		var full: float = Tuning.CardPicks.FULL_SCORE
		var push: float = push_for(sums[v][1] * minf(1.0, full / maxf(full, absf(sums[v][0]))))
		if push < 0.0:
			push = maxf(push, -float(held.most) * _fade(held, day))
		out.append({"case": v, "push": float(held.toward) * push, "cost": push < 0.0})
	return out


static func _fade(held: Dictionary, day: int) -> float:
	return 1.0 if day < 0 else pow(Tuning.Workshop.CONNECTIONS_CASE_FADE, maxi(0, day - int(held.day)))


## All of it together: the bonuses, at most one full push, and then the costs off them, at most another. So a wrong pick always costs
## something, however much other cases have earned (Michael, Dec 26).
static func held_push(n, subject: String, day: int) -> float:
	var top: float = Tuning.CardPicks.PUSH
	var total: float = float(n.case_merit.get(subject, {}).get("trial", 0.0))
	for cost in [false, true]:
		var sum := func(at: int) -> float: return by_case(n, subject, at).reduce(func(t, c): return t + (c.push if c.cost == cost else 0.0), 0.0)
		total += clampf(sum.call(day) * minf(1.0, top / maxf(top, absf(sum.call(-1)))), -top, top)
	return total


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


## `n` was shown a case in private: what an older version earned goes, once they've answered. `before`: their suspicion of its
## subject before that. A private case isn't scored, but what it did to them counts when it's put to the town, or showing it in
## private first would take away a wrong pick's risk and leave the reward (stand-in review of #1493).
static func told_in_private(g, n, ded: Dictionary, before: float) -> void:
	var number: int = int(ded.get("n", 0))
	var subject: String = str(ded.get("conclusion", {}).get("a", ""))
	var mind = n.shadow if n.is_evil() else n
	if mind == null:
		return
	if ded.has("workshop_case") and g.w.by_id.has(subject) and subject != n.id:
		g.case_moved_at += 1
		_moved_by(g, number, n.id, _log_odds(Mind.susp(mind, subject)) - _log_odds(before))
	var older: Array = _case_versions(g, number).slice(1)
	if _drop(n, older):
		Mind.refresh_beliefs(g.w, mind, " (a case revised)")


## `real` hears that `cases`, versions of one, are taken back: `take` does it. Their picks go. Whatever ground is left goes to the cases
## that still tell their wrong ones, by how wrong each is, or a wrong pick told twice would be free once the first was taken back
## (stand-in review of #1496, and Codex on it).
static func taken_back(g, real, cases: Array, take: Callable) -> void:
	var mind = real.shadow if real.is_evil() else real
	var claim: Array = _claims_of(g, cases[0])
	var subject: String = claim[0]
	var heirs: Dictionary = {}  # case -> how wrong it is on the picks it shares with them
	for tellers in _tellers(real, subject):
		if tellers.keys().any(func(v): return v in cases):
			var wrong: Array = tellers.keys().filter(func(v): return not v in cases and float(tellers[v]) < 0.0 and _claims_of(g, v) == claim)
			if not wrong.is_empty():
				heirs[wrong[0]] = heirs.get(wrong[0], 0.0) - float(tellers[wrong[0]])
	var ground: float = moved_so_far(g, cases[0], real.id)
	if _drop(real, cases) and mind != null:
		Mind.refresh_beliefs(g.w, mind, " (a case taken back)")
	var before: float = Mind.susp(mind, subject) if mind != null else 0.5
	take.call()
	for v in cases:
		g.case_moved.get(v, {}).erase(real.id)
	if heirs.is_empty() or mind == null:
		return
	var change: float = _log_odds(Mind.susp(mind, subject)) - _log_odds(before)
	var left: float = maxf(0.0, claim[1] * (ground + (change if ground * change < 0.0 else 0.0)))
	var all: float = heirs.values().reduce(func(t, x): return t + x, 0.0)
	for v in heirs:
		if g.case_moved.get(v, {}).has(real.id):
			g.case_moved[v][real.id][0] += claim[1] * left * heirs[v] / all
			var held: Dictionary = real.case_merit[subject].cases[v]
			held["most"] = _undoing(real, claim[1], held.tries, maxf(0.0, claim[1] * float(g.case_moved[v][real.id][0])))
	Mind.refresh_beliefs(g.w, mind, " (a case taken back)")


## Which cases have told `n` each thing about `subject`, and what it was worth from each.
static func _tellers(n, subject: String) -> Array:
	return n.case_merit.get(subject, {}).get("told", {}).values()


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
		var push: float = held_push(n, id, day)
		if out.has(id):
			push += float(out[id].get("push", 0.0)) * pow(fade, maxi(0, day - int(out[id].get("day", day))))
		out[id] = {"push": push, "day": day}
	return out


## The case's score. New evidence is scored afresh (Michael, Dec 24). With none, each pick still in the case with the answer it had
## keeps what it was worth when it was first judged, so taking a card or an answer out takes what it earned or cost with it (Michael's
## "Clear it on the card to leave it out", Dec 25; Astra's review of #1477), and an answer added or changed on cards already heard for
## this claim is worth nothing, so nobody can try other picks on them.
static func _standing(g, ded: Dictionary, toward: float) -> Dictionary:
	var number: int = int(ded.get("n", 0))
	if g.pick_scores.has(number):
		return g.pick_scores[number]
	var subject: String = str(ded.conclusion.a)
	var earlier: Array = g.pick_scores.keys().filter(func(v): return _claims_of(g, v) == [subject, toward])  # as they were first heard
	var seen: Dictionary = {}
	for v in earlier:
		for x in g.board[v - 1].get("supports", []):
			seen[int(x)] = true
	var shares: bool = ded.get("supports", []).any(func(x): return seen.has(int(x)))
	var fresh: bool = not shares or preload("res://game/game_presentation.gd").new_evidence({"supports": seen.keys()}, ded)
	var result: Dictionary = score(g, ded.workshop_case) if fresh else _kept(g, ded.workshop_case, earlier)
	# A case with no picks is remembered too, or its picks could be added once the town had answered it.
	g.pick_scores[number] = result
	if not result.picks.is_empty():
		g.w.dlog.add("card_picks", "player", subject, {"card": number, "score": result.score, "picks": result.picks},
			"Case #%d's picks score %.2f%s." % [number, result.score, "" if fresh else ", as first judged"])
	return result


## The picks of `value` that the cases in `earlier` were judged on, as they were judged then, the latest time if there were several.
static func _kept(g, value: Dictionary, earlier: Array) -> Dictionary:
	earlier = earlier.duplicate()
	earlier.reverse()
	var view: Dictionary = preload("res://game/workshop_canvas.gd").view(g)
	var by_fact: Dictionary = {}  # what's said -> [{"judged", "at": which of its cards}]
	for pick in picks_of(g, view, value):
		for v in earlier:
			var hit: Dictionary = {}
			for judged in g.pick_scores[v].get("judged", []):
				for i in range(judged.parts.size()):
					if judged.parts[i].key == pick.key:
						hit = {"judged": judged, "at": [i]}
			if hit.is_empty():
				continue
			var fact: String = _fact(pick)
			var same: Array = by_fact.get(fact, []).filter(func(k): return is_same(k.judged, hit.judged))
			if same.is_empty():
				by_fact[fact] = by_fact.get(fact, []) + [hit]
			else:
				same[0].at.append_array(hit.at)
			break
	var kept: Array = []
	for fact in by_fact:
		# One thing said on cards first judged apart is still one judgement: the one with the most of them, right only if they all are.
		var most: Dictionary = by_fact[fact][0]
		for k in by_fact[fact]:
			if k.at.size() > most.at.size():
				most = k
		most["right"] = by_fact[fact].all(func(k): return k.at.all(func(i): return k.judged.parts[i].right))
		kept.append(most)
	return _sum(kept).merged({"answered": answered(view, value)}, true)


## {"score", "picks": [{"card", "pick", "right", "p", "odds", "counts"}], "judged", "answered"} for a compiled Workshop case, judged now.
## `board`: the worlds, when the caller has them already (board_odds, the slow part: 2 to 3 seconds late in a case).
static func score(g, value: Dictionary, board: Dictionary = {}) -> Dictionary:
	var view: Dictionary = preload("res://game/workshop_canvas.gd").view(g)
	if not answered(view, value):
		return _sum([])
	# The slow part comes before asking what can be judged. After a Scion rises some picks can't be, and the player mustn't see that in
	# the wait (stand-in review of #1489, finding 5).
	if board.is_empty():
		board = board_odds(g, view, str(value.conclusion.target))
	var picks: Array = picks_of(g, view, value)
	if board.is_empty() or picks.is_empty():
		return _sum([]).merged({"answered": true}, true)
	var claim: Callable = _claim(board.view, value.conclusion)
	var judged: Array = _joined(picks).map(func(same): return {"table": _tally(board, same, claim),
		"parts": same.map(func(pick): return {"card": pick.card, "key": pick.key, "fact": _fact(pick), "says": pick.says, "right": pick.right})})
	var out: Dictionary = _sum(judged.map(func(j): return {"judged": j, "at": range(j.parts.size()), "right": j.parts.all(func(part): return part.right)}))
	out.judged = judged
	out.answered = true
	return out


## Whether the player has said anything on this case's cards that could be judged, going only by what they can see themselves.
static func answered(view: Dictionary, value: Dictionary) -> bool:
	return value.get("cards", []).any(func(id):
		if not value.get("reading_challenges", {}).get(id, {}).is_empty():
			return true
		var said: Dictionary = value.get("answers", {}).get(id, {})
		return Solver.card_by_id(view, id).get("role", "") != "lamplighter" \
			and (not said.get("positive", []).is_empty() or not said.get("blocks", []).is_empty() or str(said.get("in_play_role", "")) != ""))


## The score of what's `kept`: [{"judged", "at": which of its cards are in the case, "right"}].
static func _sum(kept: Array) -> Dictionary:
	var out: Dictionary = {"score": 0.0, "picks": [], "judged": [], "answered": false}
	for k in kept:
		var odds: Dictionary = weigh(k.judged.table, k.at)
		var counts: bool = float(odds.odds) >= Tuning.CardPicks.RELEVANT_ODDS
		var first: Dictionary = k.judged.parts[k.at[0]]
		out.picks.append({"card": first.card, "pick": first.says, "right": k.right, "p": odds.p, "odds": odds.odds, "counts": counts,
			"key": first.key if first.fact.begins_with("only ") else first.fact, "worth": 0.0 if not counts else ((1.0 - odds.p) if k.right else -odds.p)})
		out.score += out.picks[-1].worth
	return out


## `picks` in lists of those that say the same thing on several cards, each one judgement: one gift Delusional, one Burden's holder,
## one person's lies (Michael, Dec 25). It's right only if every one of them is, and as likely as all of them together.
static func _joined(picks: Array) -> Array:
	var by_fact: Dictionary = {}
	for pick in picks:
		by_fact[_fact(pick)] = by_fact.get(_fact(pick), []) + [pick]
	return by_fact.values()


static func _fact(pick: Dictionary) -> String:
	return str(pick.fact) if str(pick.get("fact", "")) != "" else "only %s" % pick.card


## Every possible world and its weight, from everything on the player's own board, heard by the average listener: {"view", "worlds",
## "weights"}, or {} when nothing fits.
static func board_odds(g, view: Dictionary, target: String) -> Dictionary:
	var heard_board: Dictionary = board_heard(g, view, target)
	return {} if heard_board.is_empty() else board_weighed(heard_board, heard_board.cards)


## The player's whole board as the average listener holds it, before it's weighed: {"view", "listener", "target", "cards"}, or {}.
static func board_heard(g, view: Dictionary, target: String) -> Dictionary:
	var PJ = preload("res://game/profile_judge.gd")
	var usable: Array = view.cards.filter(func(c): return not c.get("unweighable", false) and not c.get("kind", "") in ["opinion", "accusation"]).map(func(c): return c.id)
	var judged: Dictionary = PJ.judge(g, _whole_board(view, target, usable), {"hearing_only": true})
	if not judged.get("ready", false):
		# One card nobody can weigh refuses the lot (a rumour that "someone" claims to be the Medium names nobody): leave out each that
		# is refused alone. It has to be heard by the same listener. With none, every card is refused, and nothing would be judged.
		usable = usable.filter(func(id): return PJ.can_hear(g, _whole_board(view, target, [id])))
		judged = PJ.judge(g, _whole_board(view, target, usable), {"hearing_only": true}) if not usable.is_empty() else {}
		if not judged.get("ready", false):
			return {}
	var plan: Dictionary = judged.plan_after
	var doubt: Dictionary = judged.doubt_after
	var adj: Dictionary = Shared._doubt_adjusted(plan, {}, doubt.get("pre_eval", {}), doubt.get("full", {}), doubt.get("honest", {}), doubt.get("dishonest", null))
	return {"view": adj.view, "listener": adj.listener, "target": target, "cards": plan.prepared.case.cards.duplicate()}


## `heard_board` (board_heard) weighed on `cards` of it alone, as board_odds gives it.
static func board_weighed(heard_board: Dictionary, cards: Array) -> Dictionary:
	var q: Dictionary = Solver.empty_case()
	q.cards = cards.duplicate()
	q.conclusion = {"type": "evil", "target": heard_board.target, "at": heard_board.view.alignment_epoch}
	var was: Array = [CaseEval.capture_worlds, CaseEval.captured]
	CaseEval.capture_worlds = true
	CaseEval.captured = []
	var ev: Dictionary = CaseEval.evaluate(heard_board.view, q, heard_board.listener)
	var got: Array = CaseEval.captured
	CaseEval.capture_worlds = was[0]
	CaseEval.captured = was[1]
	if ev.get("impossible", false) or got.is_empty():
		return {}
	return {"view": heard_board.view, "worlds": Solver.universe(heard_board.view), "weights": got[-1].worlds}


## A case against `target` citing `cards`.
static func _whole_board(view: Dictionary, target: String, cards: Array) -> Dictionary:
	var m = Canvas.new(view)
	m.contradiction_links = true  # cards that clash both stay
	var premise: String = m.add_premise(target, "evil", Vector2.ZERO)
	for id in m.nodes.keys():
		if m.nodes[id].kind == "evidence" and m.nodes[id].card in cards:
			m.connect_cards(id, premise)
	return m.compile(premise)


## How much of the worlds' weight goes with each way `picks` could fit a world, [its share for each] -> [all of it, the part where the
## claim holds]. Any of them can be weighed from it later, as they stood when they were first judged.
static func _tally(board: Dictionary, picks: Array, claim: Callable) -> Dictionary:
	var table: Dictionary = {}
	for i in range(mini(board.weights.size(), board.worlds.size())):
		var weight: float = board.weights[i]
		if weight <= 0.0:
			continue
		var world: Dictionary = board.worlds[i]
		var key: Array = picks.map(func(pick): return float(pick.share.call(board.view, world, i)))
		if not table.has(key):
			table[key] = [0.0, 0.0]
		table[key][0] += weight
		if claim.call(world):
			table[key][1] += weight
	return table


## The chance of the picks `at` those places in `table`, taken together, and how many times likelier they make the claim (its odds
## with them over its odds without knowing).
static func weigh(table: Dictionary, at: Array) -> Dictionary:
	var total: float = 0.0
	var claimed: float = 0.0
	var picked: float = 0.0
	var both: float = 0.0
	for key in table:
		var share: float = at.map(func(i): return key[i]).min()
		total += table[key][0]
		claimed += table[key][1]
		picked += share * table[key][0]
		both += share * table[key][1]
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


## The case's picks this can judge: [{"card", "key", "says", "right", "share": Callable(view, world, index) -> 0..1}]. `share` is how much of
## a world agrees with the pick: 1, 0, or a part where several people could equally be the one the reading means. `key`: the
## card's number on the board and what the player chose, to know it again (a card's id can change, as when a reading's source comes out).
## Not judged: why someone was out, whom a Lamplighter counted, which of a Psychologist's statements was false, and a call on a
## Medium's honest mistake in passing a reading on. The worlds hold none of those.
static func picks_of(g, view: Dictionary, value: Dictionary) -> Array:
	var out: Array = []
	for id in value.get("cards", []):
		var numbers: Array = preload("res://game/workshop_canvas.gd").supports(g, {"cards": [id]}).numbers
		var card: Dictionary = Solver.card_by_id(view, id)
		if card.is_empty() and not numbers.is_empty():
			card = Solver.card_by_id(view, str(Evidence.normalize_card(preload("res://game/game_board.gd").receipt_by_number(g, numbers[0])).id))  # known by an older id
		if card.is_empty():
			continue
		var call: Dictionary = value.get("reading_challenges", {}).get(id, {})
		var pick: Dictionary = _call(g.w, card, call) if not call.is_empty() else _answer(g.w, card, value.get("answers", {}).get(id, {}))
		if not pick.is_empty():
			pick["card"] = id
			pick["key"] = "%s %s" % [numbers[0] if not numbers.is_empty() else id, _chosen(call, value.get("answers", {}).get(id, {}))]
			out.append(pick)
	return out


## The part of a call or an answer that a pick is made of, in one form however it was reached.
static func _chosen(call: Dictionary, answer: Dictionary) -> String:
	if not call.is_empty():
		return "%s %s" % [Challenges.canonical(call.get("mode", "")), "passed on" if str(call.get("attribution", "")) == "transmission" else "told"]
	var said: Array = ["positive", "marked", "blocks"].map(func(k):
		var ids: Array = answer.get(k, []).duplicate()
		ids.sort()
		return ids)
	return JSON.stringify(said + [str(answer.get("registration", "")), str(answer.get("in_play_role", ""))])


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
			return _demon(w, named[0], _asks_from(card))
		"archivist":
			var pair: Array = data.get("pair", [])
			var minion: Callable = _over_demons(_asks_from(card), func(view, world, minions, _then):
				if not _held_minion(view, world, minions, pair):
					return -1.0
				var able: Array = pair.filter(func(p): return _in(view, minions, p))
				return 1.0 / able.size() if named[0] in able else 0.0)
			return {"says": named[0], "right": _dealt_role(w, w.by_id[named[0]]) == str(data.get("role", "")), "share": minion}
		"chronicler":
			return _minions(w, card, named)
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
			return _minions(w, card, named, answer.get("marked", []))
	return {}


static func view_people(w) -> Dictionary:
	var homes: Dictionary = {}
	for n in w.npcs:
		homes[n.home_block] = homes.get(n.home_block, []) + [n.id]
	return homes


## The first day whose hanging came after what a reading tells of: a Scion that rose at that hanging was still a Minion then, and the one
## hanged the Demon. An Archivist's and a Chronicler's tell of the case's start, an Augur's and a Diviner's of a day before its meeting,
## and a Seer's of a night after it.
static func _asks_from(card: Dictionary) -> int:
	if card.role in ["archivist", "chronicler"]:
		return 1
	return maxi(1, int(card.get("observed_at", {}).get("day", 0)) + (0 if card.role in ["augur", "diviner"] else 1))


## A pick's share: `fits` ((view, world, who the Minions were, who the Demon was) -> 0..1, or -1 where the reading itself can't stand)
## averaged over who the Demon may have been then. A world says who it is today, and that may be a Scion which has followed someone evil
## hanged since (as the judge reads the gifts themselves: Solver._crowd_minion_holds).
static func _over_demons(from: int, fits: Callable) -> Callable:
	var memo: Dictionary = {}  # who has been hanged since: asked once a judgement
	return func(view, world, _i):
		if not memo.has("hanged"):
			memo["hanged"] = Solver.augur_later_hanged_mask(view, from)
		var evil: int = int(world.evil)
		var now: int = 1 << int(world.demon) if int(world.get("demon", -1)) >= 0 else 0
		var sum: float = 0.0
		var ways: int = 0
		var left: int = now | (memo.hanged & evil if now != 0 else 0)
		while true:
			var then: int = left & -left
			var fit: float = float(fits.call(view, world, evil & ~then, then))
			if fit >= 0.0:
				sum += fit
				ways += 1
			left &= ~then
			if left == 0:
				break
		return sum / ways if ways > 0 else 0.0


static func _in(view: Dictionary, mask: int, id: String) -> bool:
	var i: int = Solver.person_index(view, id)
	return i >= 0 and (mask & (1 << i)) != 0


## Whether a reading of a Minion among `people` can stand: one of the `minions`, or a Marked soul read as one.
static func _held_minion(view: Dictionary, world: Dictionary, minions: int, people: Array) -> bool:
	return people.any(func(p): return _in(view, minions, p) or _holds(view, world, p, "marked"))


## `who` was the Demon.
static func _demon(w, who: String, from: int) -> Dictionary:
	if _scion_risen(w, from):
		return {}
	var said: String = "%s: demon" % who
	return {"says": said, "fact": said, "right": who == _first_demon(w),
		"share": _over_demons(from, func(view, _world, _minions, then): return 1.0 if _in(view, then, who) else 0.0)}


## Everyone named was a Minion when the reading was made, as the gifts have it: not a Scion that had risen, nor a good soul the curse
## turned (Astra's review of #1477). A Diviner's may be marked as registering because they're Marked instead.
static func _minions(w, card: Dictionary, named: Array, marked: Array = []) -> Dictionary:
	var from: int = _asks_from(card)
	var plain: Array = named.filter(func(p): return not p in marked)
	var crowd: Array = card.data.get("group", card.data.get("trio", []))
	var fits: Callable = _over_demons(from, func(view, world, minions, _then):
		if not _held_minion(view, world, minions, crowd):
			return -1.0
		return 1.0 if plain.all(func(p): return _in(view, minions, p)) else 0.0)
	var said: String = ", ".join(PackedStringArray(named)) + (": minion" if marked.is_empty() else ": minion, %s Marked" % ", ".join(PackedStringArray(marked)))
	return {"says": said, "fact": said,
		"right": plain.all(func(p): return p in w.initial_minion_ids and not (p == w.scion_rose and _scion_risen(w, from)))
			and marked.all(func(p): return w.by_id[p].secret_mod == "marked"),
		"share": func(view, world, i): return float(fits.call(view, world, i)) if marked.all(func(p): return _holds(view, world, p, "marked")) else 0.0}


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
	var from: int = _asks_from(card)
	if _scion_risen(w, from):
		return {}
	var source = w.by_id.get(str(card.get("source", "")))
	match why:
		"marked":
			return {"says": "%s: Marked" % who, "right": w.by_id[who].secret_mod == "marked" and not _first_demon(w) in card.data.pair,
				"share": func(view, world, _i): return 1.0 if _holds(view, world, who, "marked") else 0.0}
		"red_herring":
			# The worlds hold no Red Herring: it's one of the good in the pair, where a good Seer's yes found no Demon.
			var honest: bool = source != null and not _evil_then(w, source.id, card.observed_at) and source.role == "seer"
			var no_demon: Callable = _over_demons(from, func(view, _world, _minions, then): return 0.0 if card.data.pair.any(func(p): return _in(view, then, p)) else 1.0)
			var one: Dictionary = _one_of(card.data.pair, who, func(view, world, p): return not TimeModel.evil_at(view, world, p, card.observed_at) \
				and not TimeModel.evil_at(view, world, str(card.source), card.observed_at), honest and str(source.red_herring) == who and not _first_demon(w) in card.data.pair)
			return {"says": "%s: Red Herring" % who, "right": one.right,
				"share": func(view, world, i): return float(one.share.call(view, world, i)) * float(no_demon.call(view, world, i))}
	return _demon(w, who, from)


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
	if card.role == "seer" and bool(card.data.get("yes", false)) and not _scion_risen(w, _asks_from(card)):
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
	for e in own_readings(n, str(card.get("role", ""))):
		if str(e.get("role", "")) == str(card.get("role", "")) and Evidence.normalize_card(Bridge._reading(n.id, e)).id == card.id:
			return e
	return {}


## What `n` has read, or said it did, by `role`'s gift. A Coroner's early "I chose X" is kept apart from their readings; looked for only among
## those, it passed for a lie (Steward, Dec 28, A9).
static func own_readings(n, role: String) -> Array:
	var gift = C.role_def(role)
	return n.info_log + (gift.told_apart(n) if gift != null else [])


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


## Whether a Scion had taken over at a hanging before day `from`'s (_asks_from): the worlds don't follow who the Demon is after that.
static func _scion_risen(w, from: int) -> bool:
	return w.scion_rose != "" and int(w.scion_rose_day) < from


## Evil when a reading was made. Whoever the curse turned (at a hanging, so from that night) was until the totem burned (by day).
static func _evil_then(w, id: String, when: Dictionary) -> bool:
	var n = w.by_id[id]
	if id in w.initial_evil_ids:
		return true
	var day: int = int(when.get("day", 0))
	var from: int = int(n.turned_day) if str(when.get("phase", "")) == "night" else int(n.turned_day) + 1
	return int(n.turned_day) >= 0 and day >= from and (int(n.freed_day) < 0 or day < int(n.freed_day))
