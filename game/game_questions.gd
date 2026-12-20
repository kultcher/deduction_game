## The town asks back, in conversation (docs/design/npc_questions.md; sim/npc_questions.gd decides
## who asks what and what an answer does). This module puts the question to the player as a pending
## request, reads the answer, records it on the player's track record, and keeps or breaks the
## promise a "yes, I'd vote to hang them" makes.
##
## Commands while a question is pending: 'answer <name>' (who), 'answer yes|no|unsure' (yes or no),
## 'answer <name>|neither' (which of two), 'answer #<card>' (a Lookout card), and 'decline'. For a yes
## or no question a bare 'yes', 'no' or 'unsure' answers too. Anything else declines and goes ahead,
## as with every request.
extends RefCounted

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Mind = preload("res://sim/mind.gd")
const NpcQuestions = preload("res://sim/npc_questions.gd")
const Credibility = preload("res://game/credibility.gd")

const DECLINE = ["decline", "pass", "skip"]
const YES = ["yes", "y"]
const NO = ["no", "n"]
const UNSURE = ["unsure", "neither", "dunno", "maybe"]


## A conversation opens: whether this NPC will ask, and when (sim/npc_questions.gd `plan`).
static func begin(g, n) -> void:
	g.talk_npc_asked = false
	g.talk_answered = false
	g.talk_player_asks = 0
	g.talk_ask_slot = NpcQuestions.plan(g.w, n, asked_today(g))


## The player has asked one more question (or the conversation just opened): the NPC asks its own
## now if this is its moment. One NPC-initiated ask a conversation, the existing requests first
## (Michael, Dec 16). True when it asked.
static func maybe_ask(g, n) -> bool:
	if g.talk_with != n or g.talk_npc_asked or g.talk_ask_slot < 0 or g.talk_player_asks != g.talk_ask_slot:
		return false
	if not g.pending_request.is_empty() or n.silenced:
		return false
	var today: Array = asked_today(g)
	if today.size() >= Tuning.Questions.MAX_PER_DAY:
		g.talk_ask_slot = -1
		return false  # two a day at most (Michael, Dec 17)
	var rq: Dictionary = NpcQuestions.choose(g.w, n, seen_cards(g), today)
	g.talk_ask_slot = -1
	if rq.is_empty():
		return false
	g.talk_npc_asked = true
	g.questions_put.append({"day": int(g.w.day), "q": str(rq["q"])})
	g._line(rq["line"])
	g.pending_request = rq
	g.w.dlog.add("npc_request", n.id, "player", {"kind": "question", "q": rq["q"], "target": rq.get("target", "")})
	g._prompt("(%s asks you a question. %s Answering is free; you can decline.)" % [n.name, answer_hint(g, rq)])
	return true


## The kinds of question the town has asked the player today, in order.
static func asked_today(g) -> Array:
	var out: Array = []
	for e in g.questions_put:
		if int(e.get("day", -1)) == int(g.w.day):
			out.append(str(e.get("q", "")))
	return out


## The player's Lookout cards from last night, [{n, text}]: what "Did you see anyone?" can be
## answered with. A Lookout that saw nobody counts too: that's worth telling.
static func seen_cards(g) -> Array:
	var out: Array = []
	for c in g.board:
		if c.get("deleted", false) or str(c.get("source", "")) != "player" or int(c.get("phase", -1)) != C.NIGHT:
			continue
		if int(c.get("day", -1)) != int(g.w.day) - 1:
			continue
		# Not one they've already been shown, nor one put to the whole town (Codex on #1068).
		if g.talk_with != null and g.cards_shown.get(g.talk_with.id, {}).has(int(c.get("n", 0))):
			continue
		if g.public_presentations.has(int(c.get("n", 0))):
			continue
		if str(c.get("kind", "")) == "vigil" or (str(c.get("kind", "")) == "sighting" and c.get("vigil", false)):
			out.append({"n": int(c.get("n", 0)), "text": str(c.get("text", ""))})
	return out


## The typed-command hint for a pending question.
static func answer_hint(g, rq: Dictionary) -> String:
	match str(rq.get("answers", "")):
		"person":
			return "'answer <name>' or 'decline'."
		"yesno":
			return "'yes', 'no', 'unsure' or 'decline'."
		"pair":
			return "'answer %s', 'answer %s', 'answer neither' or 'decline'." % [g.w.by_id[rq["target"]].name.to_lower(), g.w.by_id[rq["other"]].name.to_lower()]
		"card":
			return "'answer #<card>' (%s) or 'decline'." % ", ".join(PackedStringArray(rq.get("cards", []).map(func(c): return "#%d" % int(c.n))))
		"number":
			return "'answer <0 to %d>', 'answer unsure' or 'decline'." % int(rq.get("most", 0))
	return "'decline'."


## A number typed as digits or a word ("two", "none"); -1 when it isn't one.
static func _number(word: String) -> int:
	if word.is_valid_int():
		return word.to_int()
	var i: int = ["none", "one", "two", "three", "four", "five", "six"].find(word)
	if i >= 0:
		return i
	return 0 if word in ["zero", "nobody", "no one"] else -1


## The answer to a pending question (rq, already taken off g.pending_request). True when the command
## was the answer (or a malformed one, which puts the question back); false when it was something
## else, which declines and goes ahead.
static func answer(g, n, rq: Dictionary, verb: String, rest: String) -> bool:
	var kind: String = str(rq.get("answers", ""))
	var word: String = rest.strip_edges().to_lower()
	if verb == "answer" and word in YES + NO + UNSURE and kind in ["yesno"]:
		verb = word
		word = ""
	if verb in DECLINE or (verb in NO and kind != "yesno"):
		_decline(g, n, rq, false)
		return true
	var ans: Dictionary = {}
	if kind == "yesno" and verb in YES + NO + UNSURE:
		ans = {"yes": 1 if verb in YES else (-1 if verb in NO else 0)}
	elif verb == "answer":
		match kind:
			"person":
				var t = g.find_npc(word)
				if t == null or not t.alive:
					return _again(g, rq, "Name whom, among the living? ('answer <name>' or 'decline')")
				ans = {"id": t.id}
			"pair":
				if word in UNSURE:
					ans = {"id": ""}
				else:
					var t = g.find_npc(word)
					if t == null or not (t.id in [str(rq.get("target", "")), str(rq.get("other", ""))]):
						return _again(g, rq, "Which of them? (%s)" % answer_hint(g, rq))
					ans = {"id": t.id}
			"number":
				if word in UNSURE:
					ans = {"count": -1}
				else:
					var k: int = _number(word)
					if k < 0 or k > int(rq.get("most", 0)):
						return _again(g, rq, "How many? (%s)" % answer_hint(g, rq))
					ans = {"count": k}
			"card":
				var num: int = word.trim_prefix("#").to_int()
				if not rq.get("cards", []).any(func(c): return int(c.n) == num):
					return _again(g, rq, "Answer with one of last night's Lookout cards: %s" % answer_hint(g, rq))
				ans = {"card": num}
			_:
				return _again(g, rq, answer_hint(g, rq))
	else:
		_decline(g, n, rq, true)
		return false
	var then_beliefs: Dictionary = Credibility.beliefs_now(n)  # pre-push snapshot so being persuaded doesn't count as agreeing (Codex on #1068)
	# A pair can affect both names. Keep this separate from credibility's raw posterior.
	var before: Dictionary = Mind.suspicion_view(n) if not n.is_evil() else {}
	var rapport: float = n.trust
	var r: Dictionary = NpcQuestions.answer(g.w, n, rq, ans)
	if r.has("error"):
		return _again(g, rq, "Name someone living. ('answer <name>' or 'decline')")
	g.talk_answered = true
	var moves := []
	if not n.is_evil():
		for claim in r.claims:
			var subject: String = claim[1]
			if subject != "" and subject != n.id:
				moves.append({"subject": subject, "claim": claim[0], "evil": g.w.by_id[subject].is_evil(), "before": before.get(subject, 0.0),
					"after": Mind.susp(n, subject)})
	g.influence.add(g.w, "answer", {"listener": n.id, "question": rq.get("q", ""),
		"answer": ans, "target": rq.get("target", ""), "moves": moves,
		"disclosed": not r.get("facts", []).is_empty(),
		"rapport_before": rapport, "rapport_after": n.trust})
	_narrate(g, n, rq, ans)
	# On the player's track record, as a statement, checked against later proof (game/credibility.gd).
	for cl in r["claims"]:
		if str(cl[1]) != "" and str(cl[1]) != n.id:
			Credibility.record(n, str(cl[0]), str(cl[1]), g.w.day, Tuning.Trust.CRED_WEIGHT_STATEMENT, 0, true, then_beliefs, "answered a question")
	var prom_target: String = str(r.get("promise", ""))
	if prom_target != "":
		# Key per (asker, target) so a second promise the same day doesn't overwrite the first (Codex on #1068).
		g.vote_promises[n.id + ":" + prom_target] = {"asker": n.id, "target": prom_target, "day": int(g.w.day)}
	g._lines(r["lines"])
	if not r.get("facts", []).is_empty():
		load("res://game/game_board.gd")._facts(g, r["facts"])  # what the answer drew out (sim/answer_disclosure.gd)
	if ans.has("card"):
		# The card is shown as any presentation is, but as the answer to their question: it uses no
		# question, and the conversation's count is left exactly as it was (Codex on #1068).
		load("res://game/game_conversation.gd")._talk_command(g, "present", "#%d" % int(ans.card), true)
		return true
	_prompt_left(g)
	return true


static func _again(g, rq: Dictionary, msg: String) -> bool:
	g.pending_request = rq
	g._err(msg)
	return true


static func _decline(g, n, rq: Dictionary, implicit: bool) -> void:
	g.influence.add(g.w, "decline", {"listener": n.id, "question": rq.get("q", ""), "implicit": implicit})
	g.w.dlog.add("npc_question_answer", "player", n.id, {"day": int(g.w.day), "kind": rq.get("q", ""), "declined": true, "implicit": implicit})
	n.player_answers.append({"day": int(g.w.day), "kind": str(rq.get("q", "")), "declined": true})
	if not implicit:
		g._narr("You'd rather not say.")
		g._lines(rq.get("decline", {}).get("lines", []))
		_prompt_left(g)


static func _narrate(g, n, rq: Dictionary, ans: Dictionary) -> void:
	var q: String = str(rq.get("q", ""))
	if ans.has("id"):
		var who: String = str(ans.id)
		if who == "":
			g._narr("You tell %s you can't say which." % n.name)
		elif who == n.id:
			# Wording approved (Michael, Dec 17), with Herald's "to their face".
			g._narr("You name %s to their face." % n.name)
		else:
			g._narr("You name %s." % g.w.by_id[who].name)
	elif ans.has("yes"):
		var t: String = str(rq.get("target", ""))
		var tn: String = g.w.by_id[t].name if g.w.by_id.has(t) else ""
		match int(ans.yes):
			1:
				if q == "stock":
					g._narr("You tell %s you think %s was one of them." % [n.name, tn])
				else:
					g._narr("You tell %s you would." % n.name if q == "vote" else "You tell %s you believe %s." % [n.name, tn])
			-1:
				if q == "stock":
					g._narr("You tell %s you think %s was innocent." % [n.name, tn])
				else:
					g._narr("You tell %s you wouldn't." % n.name if q == "vote" else "You tell %s you doubt %s." % [n.name, tn])
			_:
				g._narr("You tell %s you're not sure." % n.name)
	elif ans.has("card"):
		g._narr("You tell %s what your Lookout saw." % n.name)
	elif ans.has("count"):
		var k: int = int(ans.count)
		g._narr("You tell %s you're not sure." % n.name if k < 0 else "You tell %s you think we've hanged %s of them." % [n.name, NpcQuestions._stock().number_word(k)])


static func _prompt_left(g) -> void:
	if g.state == "talk" and g.questions_left > 0:
		g._prompt("(No question used. %d question%s left)" % [g.questions_left, "" if g.questions_left == 1 else "s"])


## The vote on `nominee` is done: keep or break every promise to vote to hang them made today.
## Kept, a little rapport, as a kept Lookout; broken, the drop and the grievance a broken Lookout
## costs, and the "you broke your word" line names it (sim/mind.gd ANGER_PREFIXES).
static func settle_vote(g, nominee: String, player_yes: bool) -> void:
	for key in g.vote_promises.keys():
		var p: Dictionary = g.vote_promises[key]
		if str(p.get("target", "")) != nominee or int(p.get("day", -1)) != int(g.w.day):
			continue
		g.vote_promises.erase(key)
		var asker_id: String = str(p.get("asker", key))
		var n = g.w.by_id.get(asker_id)
		if n == null or not n.alive:
			continue
		var tn: String = g.w.by_id[nominee].name
		if player_yes:
			Mind.set_trust(g.w, n, n.trust + Tuning.Trust.LOOKOUT_KEPT_BONUS, "the Demonologist kept their word (vote against %s)" % tn)
			g._narr("You kept your word to %s." % n.name)
		else:
			Mind.set_trust(g.w, n, n.trust - Tuning.Trust.SUSPECT_VIGIL_BROKEN_DROP, "the Demonologist broke their word (vote against %s)" % tn)
			g._narr("You broke your word to %s. They'll remember it." % n.name)
		g.w.dlog.add("player_offer_settled", "player", asker_id, {"what": "vote", "target": nominee, "kept": player_yes})


## Night falls: today's vote promises lapse, kept or not (nobody nominated them).
static func lapse(g) -> void:
	g.vote_promises = {}
