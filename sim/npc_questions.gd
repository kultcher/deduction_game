## The town asks back, stage 1 (docs/design/npc_questions.md; Michael, Dec 11 and 16): in about
## 70% of conversations from day 2, the NPC asks the player one question, at the start or after one
## of the player's questions. Answering is free and the player can always decline.
##
## The five stage-1 questions:
## - **suspect:** "Who do you suspect most?" (a person)
## - **sure_good:** "Is there anyone you're sure is good?" (a person)
## - **claim:** "Do you believe X is the Seer?" (yes, no, unsure), or with a counter-claim, "X and Y
##   both say so: which do you believe?" (one of them, or neither)
## - **vote:** "If X is nominated, would you vote to hang them?" (yes, no, unsure), about the asker's
##   own top suspect. A yes is a promise, settled at the vote (game/game_questions.gd).
## - **seen:** "Did you see anyone out last night?", only when the player kept a Lookout last night;
##   the answer is that Lookout card, shown as a free presentation.
##
## Taking stock (stage 2a, Michael, Dec 17; sim/taking_stock.gd) adds two:
## - **stock:** "Do you think we got that right?" of the latest hanging, or "Was X one of them?" of an
##   earlier one (yes, no, unsure). The answer is a soft view of the dead, like a claim answer.
## - **count:** "How many of the evil do you think we've hanged?", from the second hanging (a number).
##   It moves rapport only: a count names nobody.
##
## Every alignment asks every question at the same rate (Michael, Dec 16), so asking is never a tell;
## only what an evil asker does with the answer differs, and that is logged with its reason.
##
## An answer that names someone leaves a push on the asker's acting suspicion of them
## (`player_words`, read by Connections.words_push), at the asker's credibility in the player and
## fading as a stored case does. It warms the asker when it agrees with what they think, cools them
## a little when it contradicts it, and is recorded (`player_answers`) for gossip and citation later.
##
## Draws are fixed samples keyed by the case's seed, NPC, day and phase (no game RNG), so a question
## never moves the dice, and the same NPC on the same day differs from case to case. `w.decision_draw_override` can steer them, for tests (Michael, Dec 13).

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Q = Tuning.Questions
const Burdens = preload("res://sim/burdens.gd")
const PlayerWords = preload("res://sim/player_words.gd")
const AnswerDisclosure = preload("res://sim/answer_disclosure.gd")

const KINDS = ["suspect", "sure_good", "claim", "vote", "seen", "stock", "count"]

# Loaded lazily: mind.gd reaches the game through modules that would make a preload a cycle.
static func _mind():
	return load("res://sim/mind.gd")

static func _evil():
	return load("res://sim/evil.gd")

static func _stock():
	return load("res://sim/taking_stock.gd")


# ------------------------------------------------------------------ draws

## A fixed sample in [0, 1) for this case, NPC, day, phase and topic; the test hook may replace it.
## The seed is in the key, so Agnes on the third day doesn't always ask (Codex on #1068).
static func _draw(w, n, topic: String, salt: int) -> float:
	var d: float = load("res://sim/mind_dialogue.gd")._day_roll("%d:%s" % [int(w.seed_value), n.id], w.day, salt ^ (int(w.phase) * 0x1F1F))
	if w.decision_draw_override.is_valid():
		d = float(w.decision_draw_override.call(w.day, w.phase, n.id, topic, "", "", d, 0))
	return d

## A fixed choice of one of `count` options; the test hook may replace it.
static func _pick(w, n, topic: String, salt: int, count: int) -> int:
	var index: int = clampi(int(_draw(w, n, topic + ":raw", salt) * count), 0, count - 1)
	if w.decision_draw_override.is_valid():
		index = clampi(int(w.decision_draw_override.call(w.day, w.phase, n.id, topic, "", "", index, count)), 0, count - 1)
	return index

## A fixed choice of one of `weights.size()` options, each as likely as its weight; the test hook may
## replace it, as for `_pick`. With equal weights it picks exactly as `_pick` does.
static func _pick_weighted(w, n, topic: String, salt: int, weights: Array) -> int:
	var total: float = 0.0
	for x in weights:
		total += float(x)
	var d: float = _draw(w, n, topic + ":raw", salt) * total
	var index: int = weights.size() - 1
	for i in weights.size():
		d -= float(weights[i])
		if d < 0.0:
			index = i
			break
	if w.decision_draw_override.is_valid():
		index = clampi(int(w.decision_draw_override.call(w.day, w.phase, n.id, topic, "", "", index, weights.size())), 0, weights.size() - 1)
	return index


# ------------------------------------------------------------------ who asks, and when

## Will n ask the player something in this conversation, and after how many of the player's own
## questions (0: as it opens, 1 or 2: after the first or second)? -1: no question this time.
## `asked_today`: the kinds the town has already asked the player today, from the game.
static func plan(w, n, asked_today: Array = []) -> int:
	if n == null or not n.alive or n.silenced or w.day < Q.FIRST_DAY or not w.scripted.is_empty():
		return -1  # nor in a scripted case: the tutorial asks its own questions
	if asked_today.size() >= Q.MAX_PER_DAY:
		return -1  # the town has asked its share today (Michael, Dec 17)
	var draw: float = _draw(w, n, "npc_question", 0x5A11)
	var asks: bool = draw < Q.ASK_CHANCE
	w.observe_decision(n, "npc_question", asks, {"mechanism": "fixed sample per conversation (not a fresh RNG draw)",
		"inputs": {"day": w.day, "phase": w.phase}, "probability": Q.ASK_CHANCE, "draw": draw, "threshold": Q.ASK_CHANCE, "comparison": "<"})
	if not asks:
		return -1
	return _pick(w, n, "npc_question_when", 0x5A12, 3)


## How much n suspects t: its cover mind's acting suspicion, for evil (as a Lookout ask reads it).
static func level(w, n, t_id: String) -> float:
	if n.is_evil():
		if n.shadow != null:
			return _mind().susp(n.shadow, t_id)
		return _evil().town_view(w, w.by_id[t_id])
	return _mind().susp(n, t_id)


## The people n could ask about or be told about: the living, but not n.
static func _others(w, n) -> Array:
	return w.living().filter(func(t): return t != n)


## The public claims n could ask about: {who, role, rival} for each living claimant but n, where
## rival is someone else living who claims the same gift ("" if none). Latest claim per person.
static func claims(w, n) -> Array:
	var latest: Dictionary = {}
	for pc in w.standing_claims():
		var who: String = str(pc.get("who", ""))
		if who == n.id or not w.by_id.has(who) or not w.by_id[who].alive:
			continue
		latest[who] = str(pc.get("role", ""))
	var out: Array = []
	var ids: Array = latest.keys()
	ids.sort()
	for who in ids:
		var role: String = latest[who]
		if not C.ROLES.has(role):
			continue
		var rival: String = ""
		for other in ids:
			if other != who and latest[other] == role:
				rival = other
				break
		out.append({"who": who, "role": role, "rival": rival})
	return out


## The one "Would you vote for X?" asks about: n's top acting suspect, at VOTE_MIN_SUSP or more.
## Evil asks about whom its good self suspects, but never a teammate; nor does anyone ask about a
## beloved it shields or someone it would die for.
static func vote_target(w, n):
	var best = null
	var best_s: float = Q.VOTE_MIN_SUSP
	for t in _others(w, n):
		if n.is_evil() and _evil().is_teammate(w, n, t.id):
			continue
		if Burdens.shields_beloved(n, t.id) or load("res://sim/martyr_declare.gd").spares(w, n, t.id):
			continue
		var s: float = level(w, n, t.id)
		if s >= best_s:
			best = t
			best_s = s
	return best


## The question n asks now, as a pending request, or {} when it has none to ask.
## `seen_cards`: the player's Lookout cards from last night, [{n, text}], from the game.
## `asked_today`: the kinds already asked of the player today; each is less likely to come again.
static func choose(w, n, seen_cards: Array = [], asked_today: Array = []) -> Dictionary:
	var options: Array = ["suspect", "sure_good"]
	var cl: Array = claims(w, n)
	if not cl.is_empty():
		options.append("claim")
	var vt = vote_target(w, n)
	if vt != null:
		options.append("vote")
	if not seen_cards.is_empty():
		options.append("seen")
	var hanged: Array = _stock().executed(w)
	# Not a revealed Revenant either: known evil, nothing to ask (Michael, Dec 21; playtest 73956).
	var stock_pool: Array = hanged.filter(func(d): return not w.proven_good(d.id) and not _stock().revealed_evil(w, d.id))
	if not stock_pool.is_empty():
		options.append("stock")
	if hanged.size() >= 2:
		options.append("count")
	# A kind the player has already been asked today is less likely to come again, so the day's
	# questions vary (Michael, Dec 17).
	var weights: Array = options.map(func(k): return Q.REPEAT_WEIGHT if asked_today.has(k) else 1.0)
	var kind: String = options[_pick_weighted(w, n, "npc_question_kind", 0x5A13, weights)]
	var rq: Dictionary = {"kind": "question", "q": kind, "npc": n.id, "target": "", "other": "", "role": "", "cards": []}
	match kind:
		"suspect":
			rq["answers"] = "person"
			rq["line"] = _mind().say_voiced(n, "question_suspect", "You've been watching the folk of this town. Who do you suspect most, if I may ask?")
		"sure_good":
			rq["answers"] = "person"
			rq["line"] = _mind().say_voiced(n, "question_sure_good", "Is there anyone here you're sure is good? I'd like to know whom I can lean on.")
		"claim":
			# A contested claim first, when there is one: the player's word weighs most there.
			var contested: Array = cl.filter(func(c): return c.rival != "")
			var pool: Array = contested if not contested.is_empty() else cl
			var c: Dictionary = pool[_pick(w, n, "npc_question_claim", 0x5A14, pool.size())]
			rq["target"] = c.who
			rq["role"] = c.role
			var t = w.by_id[c.who]
			if c.rival != "":
				rq["other"] = c.rival
				rq["answers"] = "pair"
				rq["line"] = _mind().say_voiced(n, "question_claim_pair", "%s and %s both say they're the %s. Which of them do you believe?" % [t.name, w.by_id[c.rival].name, C.role_name(c.role)],
					{"target": t.name, "other": w.by_id[c.rival].name, "role": C.role_name(c.role)})
			else:
				rq["answers"] = "yesno"
				rq["line"] = _mind().say_voiced(n, "question_claim", "%s says they're the %s. Do you believe it?" % [t.name, C.role_name(c.role)],
					{"target": t.name, "role": C.role_name(c.role)})
		"vote":
			rq["target"] = vt.id
			rq["answers"] = "yesno"
			rq["line"] = _mind().say_voiced(n, "question_vote", "If %s is nominated tonight, would you vote to hang them?" % vt.name, {"target": vt.name})
		"seen":
			rq["answers"] = "card"
			rq["cards"] = seen_cards.duplicate(true)
			rq["line"] = _mind().say_voiced(n, "question_seen", "You kept watch last night, didn't you? Did you see anyone out?")
		"stock":
			# The latest hanging, if it was yesterday's or today's; otherwise any unproved hanging.
			var latest = stock_pool[stock_pool.size() - 1]
			var t = latest
			if int(latest.death_day) < int(w.day) - 1:
				t = stock_pool[_pick(w, n, "npc_question_stock", 0x5A15, stock_pool.size())]
			rq["target"] = t.id
			rq["answers"] = "yesno"
			if t == latest and int(latest.death_day) >= int(w.day) - 1:
				rq["line"] = _mind().say_voiced(n, "question_stock_latest", "Do you think we got that right, hanging %s?" % t.name, {"target": t.name})
			else:
				rq["line"] = _mind().say_voiced(n, "question_stock", "%s, whom we hanged: were they one of them, do you think?" % t.name, {"target": t.name})
		"count":
			rq["answers"] = "number"
			rq["most"] = mini(hanged.size(), maxi(0, _stock().evil_total(w) - 1))
			rq["line"] = _mind().say_voiced(n, "question_count", "How many of the evil do you think we've hanged so far?")
	rq["decline"] = {"lines": [_mind().say_voiced(n, "question_declined", "Fair enough. Keep it to yourself, then.")], "facts": []}
	w.dlog.think(n.id, "npc_question", "Asks the Demonologist: %s" % rq["line"]["statement"],
		{"q": kind, "target": rq["target"], "other": rq["other"], "role": rq["role"]})
	return rq


# ------------------------------------------------------------------ answers

## How the asker takes the player naming t as `direction` ("evil" or "good"): "agree", "neutral" or
## "contradict", from what it already thinks of t.
static func reception(w, n, t_id: String, direction: String) -> String:
	if t_id == n.id:
		return "contradict" if direction == "evil" else "agree"  # named as the suspect, or as someone sure
	var s: float = level(w, n, t_id)
	var ranked: Array = _others(w, n).map(func(t): return t.id)
	ranked.sort_custom(func(a, b): return level(w, n, a) > level(w, n, b))
	var top_two: bool = ranked.slice(0, 2).has(t_id)
	var suspected: bool = s >= Q.AGREE_MIN_SUSP and top_two
	var cleared: bool = s < Q.CONTRADICT_BELOW or float(n.npc_trust.get(t_id, 0.5)) >= Q.CONTRADICT_FRIEND
	var how: String
	if direction == "evil":
		how = "agree" if suspected else ("contradict" if cleared else "neutral")
	else:
		how = "agree" if cleared and not suspected else ("contradict" if suspected else "neutral")
	# An evil asker reads its cover mind, which doesn't know its teammates: unchecked, a Minion would
	# answer "I thought the same of" its own Demon, or doubt the player calling its Demon good. It never
	# agrees with or doubts the player about its own Demon (Michael, Dec 15; #1045; Beadle on #1068).
	# A Demon talking of its Minion is left as it is: bussing a Minion is fine (Michael, Dec 15).
	if n.is_evil() and _evil().is_teammate(w, n, t_id) and w.by_id.has(t_id) and C.is_demon(w.by_id[t_id].role):
		if (direction == "evil" and how == "agree") or (direction == "good" and how == "contradict"):
			how = "neutral"
	return how


## The push an answer leaves on n's acting suspicion of t (signed log-odds at full credibility).
## The latest word about a person replaces an earlier one. None on the asker itself. True when it
## changed what n holds, so the caller refreshes only on news (Codex on #1068).
static func _word(w, n, t_id: String, push: float) -> bool:
	if t_id == "" or t_id == n.id or push == 0.0:
		return false
	var entry: Dictionary = {"push": push, "day": int(w.day)}
	if n.player_words.get(t_id, {}) == entry:
		return false
	n.player_words[t_id] = entry
	return true


## Rapport from an answer comes once per asker per day, whichever question (Codex on #1068): a question
## asked again in a later phase can't be answered the same way for more.
## True when it moved rapport; the caller marks that answer's record ("rapport": true).
static func _rapport(w, n, how: String, why: String) -> bool:
	if how == "neutral":
		return false
	if n.player_answers.any(func(a): return int(a.get("day", -1)) == int(w.day) and a.get("rapport", false)):
		return false
	if how == "agree":
		_mind().set_trust(w, n, n.trust + Q.AGREE_BONUS, "the Demonologist agreed with me (%s)" % why)
	elif how == "contradict":
		_mind().set_trust(w, n, n.trust - Q.CONTRADICT_DROP, "the Demonologist disagreed with me (%s)" % why)
	return true


## The player's answer to rq. `answer`: {"id": person} (person and pair; "" for neither), {"yes": 1,
## 0 or -1} (yes, no, unsure), or {"card": n} (seen, handled by the game as a presentation).
## Returns {"lines", "facts", "claims": [[direction, person]] for the player's track record,
## "promise": person or ""}.
static func answer(w, n, rq: Dictionary, ans: Dictionary) -> Dictionary:
	var q: String = str(rq.get("q", ""))
	var lines: Array = []
	var claims_made: Array = []
	var promise: String = ""
	var target: String = str(ans.get("id", rq.get("target", "")))
	# Only the living can be named: the dead are for taking stock, not these questions.
	if q != "stock" and target != "" and (not w.by_id.has(target) or not w.by_id[target].alive):
		return {"lines": [], "facts": [], "claims": [], "promise": "", "error": "dead"}
	var record: Dictionary = {"day": int(w.day), "kind": q, "target": target}
	var changed: bool = false
	var reply_how: String = ""
	var reply_why: String = ""
	var reply_line: Dictionary = {}
	match q:
		"suspect", "sure_good":
			var direction: String = "evil" if q == "suspect" else "good"
			reply_how = reception(w, n, target, direction)
			reply_why = "%s %s" % [q, target]
			changed = _word(w, n, target, Q.WORD_SUSPECT if q == "suspect" else -Q.WORD_SURE_GOOD)
			claims_made.append([direction, target])
			reply_line = _reply(w, n, q, reply_how, target)
			if q == "sure_good" and n.is_evil() and C.is_demon(n.role) and target != n.id:
				# The Demon already knows who's good; killing the one the player just named would tell
				# the player who asked (Michael, Dec 16). It spares them tonight.
				w.evil_plan["player_named_good"] = {"id": target, "night": int(w.day)}
				w.dlog.think(n.id, "evil_use", "The Demonologist named %s as sure to be good. Killing them tonight would point back at me, so I'll leave them be." % w.by_id[target].name,
					{"use": "spare_named_good", "target": target})
			elif q == "suspect" and n.is_evil() and target != n.id and _evil().is_teammate(w, n, target):
				w.dlog.think(n.id, "evil_use", "The Demonologist suspects my teammate %s most. Worth knowing." % w.by_id[target].name,
					{"use": "player_suspects_teammate", "target": target})
		"claim":
			if rq.get("answers", "") == "pair":
				var other: String = str(rq.get("other", ""))
				record["other"] = other
				if target == "":
					lines.append(_mind().say_voiced(n, "question_reply_unsure", "No, nor can I. Not yet."))
				else:
					var doubted: String = other if target == str(rq.get("target", "")) else str(rq.get("target", ""))
					record["doubted"] = doubted
					changed = _word(w, n, target, -Q.WORD_CLAIM)
					changed = _word(w, n, doubted, Q.WORD_CLAIM) or changed
					reply_how = reception(w, n, target, "good")
					reply_why = "claim %s over %s" % [target, doubted]
					claims_made.append(["good", target])
					claims_made.append(["evil", doubted])
					reply_line = _reply(w, n, "claim", reply_how, target)
			else:
				var yes: int = int(ans.get("yes", 0))
				record["answer"] = yes
				if yes == 0:
					lines.append(_mind().say_voiced(n, "question_reply_unsure", "No, nor can I. Not yet."))
				else:
					var direction: String = "good" if yes > 0 else "evil"
					changed = _word(w, n, target, -Q.WORD_CLAIM if yes > 0 else Q.WORD_CLAIM)
					reply_how = reception(w, n, target, direction)
					reply_why = "claim %s" % target
					claims_made.append([direction, target])
					reply_line = _reply(w, n, "claim", reply_how, target)
		"vote":
			var yes: int = int(ans.get("yes", 0))
			record["answer"] = yes
			if yes > 0:
				changed = _word(w, n, target, Q.WORD_VOTE)
				reply_how = "agree"
				reply_why = "vote %s" % target
				claims_made.append(["evil", target])
				promise = target
				reply_line = _mind().say_voiced(n, "question_reply_vote_yes", "Good. I'll hold you to that.", {"target": w.by_id[target].name})
			elif yes < 0:
				if _rapport(w, n, "contradict", "vote %s" % target):
					record["rapport"] = true
				lines.append(_mind().say_voiced(n, "question_reply_vote_no", "I see. You'd want more than I have, then.", {"target": w.by_id[target].name}))
			else:
				lines.append(_mind().say_voiced(n, "question_reply_unsure", "No, nor can I. Not yet."))
			if n.is_evil() and yes != 0:
				w.dlog.think(n.id, "evil_use", "The Demonologist %s vote to hang %s." % ["would" if yes > 0 else "wouldn't", w.by_id[target].name],
					{"use": "vote_intent", "target": target, "yes": yes})
		"seen":
			record["card"] = int(ans.get("card", 0))
			if _rapport(w, n, "agree", "shared a sighting"):
				record["rapport"] = true
		"stock":
			# Yes: they were one of the evil, we got it right. No: they were innocent.
			var yes: int = int(ans.get("yes", 0))
			record["answer"] = yes
			if yes == 0:
				lines.append(_mind().say_voiced(n, "question_reply_unsure", "No, nor can I. Not yet."))
			else:
				var direction: String = "evil" if yes > 0 else "good"
				changed = _word(w, n, target, Tuning.TakingStock.WORD_STOCK if yes > 0 else -Tuning.TakingStock.WORD_STOCK)
				reply_how = stock_reception(w, n, w.by_id[target], direction)
				reply_why = "stock %s" % target
				claims_made.append([direction, target])
				reply_line = _reply(w, n, "stock", reply_how, target)
				if n.is_evil():
					w.dlog.think(n.id, "evil_use", "The Demonologist thinks %s was %s. %s" % [w.by_id[target].name, "one of us" if yes > 0 else "innocent",
						"They're wrong, and I'll let them be." if (yes > 0) != w.by_id[target].is_evil() else "They have it right."],
						{"use": "stock_gauge", "target": target, "yes": yes})
		"count":
			var k: int = int(ans.get("count", -1))
			record["answer"] = k
			if k < 0:
				lines.append(_mind().say_voiced(n, "question_reply_unsure", "No, nor can I. Not yet."))
			else:
				var c: Dictionary = _stock().count(w, n)
				var off: int = 0 if (k >= int(c.low) and k <= int(c.high)) else mini(absi(k - int(c.low)), absi(k - int(c.high)))
				var how: String = "agree" if off == 0 else ("neutral" if off == 1 else "contradict")
				if _rapport(w, n, how, "count %d" % k):
					record["rapport"] = true
				var theirs: String = _stock().range_words(int(c.low), int(c.high))
				if how != "neutral":
					_stock().say_count(w, n)
				if how == "agree":
					lines.append(_mind().say_voiced(n, "question_reply_count_agree", "That's about my count too."))
				elif how == "contradict":
					lines.append(_mind().say_voiced(n, "question_reply_count_contradict", "Is it? I make it %s myself." % theirs, {"count": theirs}))
				else:
					lines.append(_mind().say_voiced(n, "question_reply_neutral", "Hm. I'll bear that in mind."))
				if n.is_evil():
					var truly: int = _stock().executed(w).filter(func(d): return d.is_evil()).size()
					w.dlog.think(n.id, "evil_use", "The Demonologist counts %d of us hanged; it's %d." % [k, truly],
						{"use": "count_gauge", "count": k, "true": truly})
	# Telling them the opposite of what you told them before is going back on your word (stage 3;
	# Michael, Dec 17): the cost and grievance of a broken promise, and they say so.
	var broken: Array = PlayerWords.contradicted(n, claims_made, int(w.day))
	if not broken.is_empty():
		var broken_names: PackedStringArray = PackedStringArray(broken.map(func(id): return w.by_id[id].name if w.by_id.has(id) else id))
		PlayerWords.break_word(w, n, "told me otherwise of %s before" % ", ".join(broken_names))
		lines.append(_mind().say_voiced(n, "question_held_to_word", "That's not what you told me before."))
		record["went_back_on"] = broken
	else:
		if reply_how != "" and _rapport(w, n, reply_how, reply_why):
			record["rapport"] = true
		if not reply_line.is_empty():
			lines.append(reply_line)
			if q == "stock" and reply_how != "neutral":
				_stock().stated(w, n, w.by_id[target], true)  # the reply says where it stands (review of #1248)
	n.player_answers.append(record)
	w.dlog.add("npc_question_answer", "player", n.id, record.duplicate(true))
	# Naming someone the asker holds something about may draw it out (Michael, Dec 17).
	var facts: Array = []
	var disc: Dictionary = AnswerDisclosure.find(w, n, claims_made, q) if broken.is_empty() else {}
	if not disc.is_empty():
		var told: Dictionary = AnswerDisclosure.tell(w, n, disc)
		lines.append_array(told.lines)
		facts = told.facts
	if changed:
		_mind().refresh_beliefs(w, n, " (the Demonologist's answer)")
	return {"lines": lines, "facts": facts, "claims": claims_made, "promise": promise}


## How the asker takes the player calling the hanged t `direction` ("evil": we got it right; "good":
## they were innocent), from what the asker itself says of t.
static func stock_reception(w, n, t, direction: String) -> String:
	var b: String = str(_stock().stated(w, n, t).band)
	var mine: String = "evil" if _stock().is_evil_band(b) else ("good" if _stock().is_good_band(b) else "")
	if mine == "":
		return "neutral"
	return "agree" if mine == direction else "contradict"


## The asker's reply to a named answer.
static func _reply(w, n, q: String, how: String, target: String) -> Dictionary:
	var name: String = w.by_id[target].name if w.by_id.has(target) else ""
	if target == n.id:
		if q == "sure_good":
			return _mind().say_voiced(n, "question_reply_named_me_good", "Me? That's kind of you. I won't forget it.")
		return _mind().say_voiced(n, "question_reply_named_me", "Me? You can't mean that.")
	match how:
		"agree":
			return _mind().say_voiced(n, "question_reply_agree", "I thought the same of %s." % name, {"target": name})
		"contradict":
			return _mind().say_voiced(n, "question_reply_contradict", "%s? I can't see it myself." % name, {"target": name})
	return _mind().say_voiced(n, "question_reply_neutral", "Hm. I'll bear that in mind.", {"target": name})


## What n says to the player's Lookout `card`, shown to answer "Did you see anyone?": about one person who went out, against what they've told the
## town they are, never as a case against them (Michael, Jan 1; playtest 54238: Greta called one card "your pieces"). Somebody whose gift gives no
## reason to be out comes first, then somebody who hasn't claimed one, then somebody whose gift explains it; of those alike, whoever n suspects most.
## Whoever it didn't see leave is left out, as they could have slipped out unseen. {} when nobody living but n was seen.
static func seen_reply(w, n, card: Dictionary) -> Dictionary:
	if str(card.get("source", "")) == "player" and str(card.get("kind", "")) == "vigil":
		return _none_seen_reply(w, n, card)
	if str(card.get("source", "")) != "player" or str(card.get("kind", "")) != "sighting" or not card.get("vigil", false):
		return {}
	var night: int = int(card.get("day", -1))
	var told: Dictionary = {}
	for pc in w.standing_claims():
		told[str(pc.get("who", ""))] = str(pc.get("role", ""))
	var best: Dictionary = {}
	var claimed_gifts: int = 0   # of those seen, how many claim a gift that would have them out
	for id in card.get("subject", []):
		if str(id) == n.id or not w.by_id.has(str(id)) or not w.by_id[str(id)].alive:
			continue
		var role: String = told.get(str(id), "")
		var kind: String = "unclaimed"
		var called: String = ""
		# Out to their beloved's door whatever their gift, until the spell breaks before the town (Claude-Bailiff on #1778).
		if str(id) in w.burden_claims.get("unrequited:public", []) and not preload("res://sim/borrowed_face.gd")._visits_ended(w.by_id[str(id)], night):
			kind = "fits"
			called = C.secret_name("unrequited")
		elif C.ROLES.has(role):
			kind = "fits" if _takes_out(w, role, night) else "clash"
			called = C.role_name(role)
			claimed_gifts += int(kind == "fits")
		var rank: float = {"clash": 4.0, "unclaimed": 2.0, "fits": 0.0}[kind] + level(w, n, str(id))
		if best.is_empty() or rank > best.rank:
			best = {"id": str(id), "kind": kind, "role": called, "rank": rank}
	if best.is_empty():
		return {}
	# Several seen, and every one of them claims a gift that explains it: one answer for the lot (Michael, Jan 1). Not with a burden's errand
	# among them, which is no gift, nor with somebody left out above (the dead, or themselves).
	if claimed_gifts >= 2 and claimed_gifts == card.get("subject", []).size():
		return _mind().say_voiced(n, "question_seen_fits_all", "They each claim a gift that goes out at night. It seems to fit.", {})
	var name: String = w.by_id[best.id].name
	var plain: String = {"fits": "%s? The %s would be out at night. It seems to fit." % [name, best.role],
		"clash": "%s? They say they're the %s. That doesn't explain being out at night." % [name, best.role],
		"unclaimed": "%s? I'm not sure what to make of that yet." % name}[best.kind]
	return _mind().say_voiced(n, "question_seen_" + best.kind, plain, {"subject": name, "role": best.role})


## What n says to a Lookout that saw nobody go out (Michael, Jan 1): somebody living there claims a gift that goes out every night, and should have
## been out; else it fits what they've claimed. {} when nobody living there has claimed a gift, or when it's less plain than that: a burden's
## errand should have had somebody out, or a claim that doesn't fit was made by somebody now dead.
static func _none_seen_reply(w, n, card: Dictionary) -> Dictionary:
	var night: int = int(card.get("day", -1))
	var told: Dictionary = {}
	for pc in w.standing_claims():
		told[str(pc.get("who", ""))] = str(pc.get("role", ""))
	var Face = preload("res://sim/borrowed_face.gd")
	var claimed: bool = false
	var unclear: bool = false
	var best = null
	for m in w.npcs:
		if m == n or m.home_block != str(card.get("block", "")) or (not m.alive and int(m.death_day) < night):
			continue
		var role: String = told.get(m.id, "")
		var errand: bool = m.id in w.burden_claims.get("unrequited:public", []) and not Face._visits_ended(m, night)
		var due: bool = C.has_role_def(role) and not C.role_def(role).walks_some_nights and Face.walks_on(w, role, night)
		if due and m.alive:
			if best == null or level(w, n, m.id) > level(w, n, best.id):
				best = m
		elif due or errand:
			unclear = true
		claimed = claimed or (m.alive and C.ROLES.has(role))
	if best != null:
		var called: String = C.role_name(told[best.id])
		return _mind().say_voiced(n, "question_seen_none_clash", "Nobody? %s says they're the %s. They should have been out." % [best.name, called], {"subject": best.name, "role": called})
	if claimed and not unclear:
		return _mind().say_voiced(n, "question_seen_none_fits", "Nobody went out? That fits what they've claimed.", {})
	return {}


## Whether a gift could have taken its holder out on `night`, by the town's rules (BorrowedFace.walks_on: no Confessor on the first night,
## say, nor a Warden before its first guard; Claude-Bailiff on #1778). A gift that walks only some nights could have, any night.
static func _takes_out(w, role: String, night: int) -> bool:
	if bool(C.ROLES.get(role, {}).get("night_walk", false)):
		return preload("res://sim/borrowed_face.gd").walks_on(w, role, night)
	return preload("res://workshop/lamp_answer.gd").walks(role)


## The kill-score part for the Demon tonight: it spares the one the player named as sure to be good
## when the Demon asked, that day (Michael, Dec 16). 0 otherwise.
static func kill_part(w, n) -> float:
	var named: Dictionary = w.evil_plan.get("player_named_good", {})
	if str(named.get("id", "")) == n.id and int(named.get("night", -1)) == int(w.day):
		return Q.KILL_PLAYER_NAMED_GOOD
	return 0.0
