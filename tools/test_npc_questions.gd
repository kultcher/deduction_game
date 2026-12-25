## The town asks back, stage 1 (docs/design/npc_questions.md; sim/npc_questions.gd,
## game/game_questions.gd; Michael, Dec 11 and 16): when NPCs ask, the five questions, what an
## answer does to belief, rapport and the track record, declining, the vote promise, the Demon
## sparing the one named good, and the acting-layer push leaving the judge alone.
##   godot --headless --path . --script res://tools/test_npc_questions.gd
## The deal is a passive 10-NPC game at its day-2 meeting, found with FixtureSeeds (setup only).
## Which question is asked and when is steered through w.decision_draw_override (#1016).
extends SceneTree

const Game = preload("res://game/game.gd")
const Mind = preload("res://sim/mind.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Connections = preload("res://workshop/connections.gd")
const NpcQuestions = preload("res://sim/npc_questions.gd")
const GameQuestions = preload("res://game/game_questions.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var fails = 0
var checks = 0
var want_kind = "suspect"

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_words_push_unit()
	_ask_rate()
	var found: Dictionary = FixtureSeeds.search(2, func(g):
		var d = g.w.demon()
		return {"ok": true} if d != null and d.alive and g.w.living_good().size() >= 4 else {}, 10)
	_check(not found.is_empty(), "a passive 10-NPC deal reaches its day-2 meeting with the Demon alive")
	if found.is_empty():
		_done()
		return
	var sd: int = int(found["seed"])
	_suspect_answer(sd)
	_decline(sd)
	_one_ask_per_conversation(sd)
	_vote_promise(sd)
	_demon_spares_named_good(sd)
	_claim_question(sd)
	_seen_question(sd)
	_codex_1068(sd)
	_daily_cap(sd)
	_repeat_nudge(sd)
	_minion_spares_demon(sd)
	_done()

func _done() -> void:
	print("NPC questions: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


# ------------------------------------------------------------------ helpers

## A fresh copy of the deal at its day-2 meeting, set to talk in the afternoon.
func _game(sd: int):
	var g = FixtureSeeds.play_to_meeting(sd, 2, 10)
	g.w.decision_draw_override = Callable(self, "_steer").bind(g)
	return g

## Always ask, as the conversation opens, the question in `want_kind`. Every other draw untouched.
func _steer(day, phase, id, topic, target, event, draw, count, g):
	match topic:
		"npc_question":
			return 0.0
		"npc_question_when":
			return 0
		"npc_question_kind":
			var opts: Array = _options(g, g.w.by_id[id])
			return maxi(0, opts.find(want_kind))
	return draw

## The options NpcQuestions.choose offers n, in its order.
func _options(g, n) -> Array:
	var o: Array = ["suspect", "sure_good"]
	if not NpcQuestions.claims(g.w, n).is_empty():
		o.append("claim")
	if NpcQuestions.vote_target(g.w, n) != null:
		o.append("vote")
	if not GameQuestions.seen_cards(g).is_empty():
		o.append("seen")
	return o

## Open a conversation with n the way the game does after "talk", and let the NPC ask.
func _talk(g, n) -> void:
	g.state = "talk"
	g.talk_with = n
	g.questions_left = 3
	g.free_repeats = 0
	g.talk_offered = false
	g.talk_approached = false
	g.pending_request = {}
	g.loc = n.loc if C.LOCATIONS.has(n.loc) else "tavern"
	GameQuestions.begin(g, n)
	GameQuestions.maybe_ask(g, n)

## A living good soul other than `not_these`, and someone else neither proved nor settled for it.
func _good(g, not_these: Array = []):
	for n in g.w.living_good():
		if not (n.id in not_these):
			return n
	return null

func _open_target(g, n, not_these: Array = []):
	for t in g.w.living():
		if t != n and not (t.id in not_these):
			var s: float = Mind.susp(n, t.id)
			if s > 0.05 and s < 0.9:
				return t
	return null


# ------------------------------------------------------------------ checks

func _words_push_unit() -> void:
	var settled: Dictionary = {"posterior": {"a": 0.3, "b": 0.3, "c": 0.3}, "shift": 0.0, "judge_posterior": {"a": 0.3, "b": 0.3, "c": 0.3}}
	var words: Dictionary = {"a": {"push": 0.5, "day": 3}, "b": {"push": -0.5, "day": 2}, "c": {"push": 0.5, "day": 3}}
	var out: Dictionary = Connections.words_push(["a", "b", "c"], settled, {"c": true}, {"trust": 0.6}, {"day": 3, "words": words})
	var la: float = Connections.logit(out.posterior.a) - Connections.logit(0.3)
	var lb: float = Connections.logit(out.posterior.b) - Connections.logit(0.3)
	_check(absf(la - 0.5 * 0.6) < 0.001, "an answer's push counts at the listener's credibility in the player (%.3f)" % la)
	_check(absf(lb + 0.5 * 0.6 * Tuning.Workshop.CONNECTIONS_CASE_FADE) < 0.001, "and fades a day as a stored case does (%.3f)" % lb)
	_check(is_equal_approx(out.posterior.c, 0.3), "a proved person keeps their value")
	_check(out.judge_posterior == settled.judge_posterior, "the judge's value is untouched: a word is never a witness")
	var none: Dictionary = Connections.words_push(["a"], settled, {}, {"trust": 0.6}, {"day": 3})
	_check(none == settled, "with no words, nothing changes")


func _ask_rate() -> void:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(FixtureSeeds.SEEDS_FROM, 10)
	var asked: Dictionary = {"good": 0, "evil": 0}
	var total: Dictionary = {"good": 0, "evil": 0}
	var day1: int = 0
	for day in range(1, 9):
		g.w.day = day
		for phase in range(3):
			g.w.phase = phase
			for n in g.w.npcs:
				var slot: int = NpcQuestions.plan(g.w, n)
				if day == 1:
					day1 += 1 if slot >= 0 else 0
					continue
				var side: String = "evil" if n.is_evil() else "good"
				total[side] += 1
				asked[side] += 1 if slot >= 0 else 0
	_check(day1 == 0, "nobody asks on day 1 (Michael, Dec 16)")
	var all_rate: float = float(asked.good + asked.evil) / float(total.good + total.evil)
	# Fixed samples, so this cohort (seed 100000, 10 NPCs, days 2-8, three phases: 210 conversations)
	# is the same every run; Tuning.Questions.ASK_CHANCE is 0.70.
	_check(total.good + total.evil == 210, "the cohort is 210 conversations")
	_check(absf(all_rate - Tuning.Questions.ASK_CHANCE) < 0.08, "about 70%% of conversations bring a question (%.2f)" % all_rate)
	var good_rate: float = float(asked.good) / float(total.good)
	var evil_rate: float = float(asked.evil) / float(total.evil)
	_check(absf(good_rate - evil_rate) < 0.2, "good and evil ask at about the same rate (%.2f, %.2f): asking is no tell" % [good_rate, evil_rate])
	g.w.day = 3
	g.w.scripted = {"cast": []}
	_check(NpcQuestions.plan(g.w, g.w.npcs[0]) == -1, "a scripted case (the tutorial) has no questions")


func _suspect_answer(sd: int) -> void:
	var g = _game(sd)
	want_kind = "suspect"
	var n = _good(g)
	var t = _open_target(g, n)
	_talk(g, n)
	_check(g.pending_request.get("q", "") == "suspect", "a good soul asks who the player suspects most")
	var before: float = Mind.susp(n, t.id)
	var trust_before: float = n.trust
	# The reception the game uses is the asker's view before the answer moves it (NpcQuestions.answer
	# takes it first), so it's read here, not after: after, the answer's own push can turn a
	# "contradict" into "neutral" (main red after #1106, Dec 19).
	var how: String = NpcQuestions.reception(g.w, n, t.id, "evil")
	g.command("answer " + t.name.to_lower())
	var receipt: Dictionary = g.influence.events[-1]
	_check(receipt.kind == "answer" and receipt.data.listener == n.id and receipt.data.moves.size() == 1
		and receipt.data.moves[0].before == before and receipt.data.moves[0].after == Mind.susp(n, t.id),
		"answer records actual movement on the named person")
	_check(g.pending_request.is_empty() and g.state == "talk", "the answer is taken, and the conversation goes on")
	_check(float(n.player_words.get(t.id, {}).get("push", 0.0)) > 0.0, "the answer leaves a push toward evil on the one named")
	_check(Mind.susp(n, t.id) > before, "and the asker suspects them more (%.3f -> %.3f)" % [before, Mind.susp(n, t.id)])
	_check(str(n.claim_record.get(t.id, {}).get("type", "")) == "evil", "the answer is on the player's track record with the asker")
	_check(n.player_answers.size() == 1 and n.player_answers[0].kind == "suspect" and n.player_answers[0].target == t.id, "and the asker remembers it")
	_check(g.questions_left == 3, "answering cost no question")
	var moved: float = n.trust - trust_before
	_check((how == "agree" and moved > 0.0) or (how == "contradict" and moved < 0.0) or (how == "neutral" and is_zero_approx(moved)),
		"rapport follows agreement with the asker's own view (%s, %+.3f)" % [how, moved])


func _decline(sd: int) -> void:
	var g = _game(sd)
	want_kind = "sure_good"
	var n = _good(g)
	_talk(g, n)
	g.command("decline")
	_check(g.influence.events[-1].kind == "decline" and not g.influence.events[-1].data.implicit,
		"explicit refusal recorded separately")
	_check(g.pending_request.is_empty() and n.player_words.is_empty(), "declining leaves no word behind")
	_check(n.player_answers.size() == 1 and n.player_answers[0].get("declined", false), "but the asker remembers the player wouldn't say")
	var g2 = _game(sd)
	var n2 = _good(g2)
	_talk(g2, n2)
	g2.command("ask night")
	_check(g2.pending_request.is_empty() and g2.questions_left == 2, "asking something else declines, and the question goes ahead")


func _one_ask_per_conversation(sd: int) -> void:
	var g = _game(sd)
	want_kind = "suspect"
	var n = _good(g)
	_talk(g, n)
	g.command("decline")
	g.talk_ask_slot = 1  # as if a second ask were due after the next question
	g.command("ask night")
	_check(g.pending_request.is_empty(), "one ask a conversation: no second question")
	var g2 = _game(sd)
	var n2 = _good(g2)
	g2.state = "talk"
	g2.talk_with = n2
	g2.questions_left = 3
	g2.pending_request = {}
	GameQuestions.begin(g2, n2)
	g2.talk_npc_asked = true  # a Lookout ask came first (GameConversation._put_request)
	_check(not GameQuestions.maybe_ask(g2, n2), "an existing request uses the conversation's ask up")


func _vote_promise(sd: int) -> void:
	for keep in [true, false]:
		var g = _game(sd)
		want_kind = "vote"
		var n = null
		for m in g.w.living_good():
			if NpcQuestions.vote_target(g.w, m) != null:
				n = m
				break
		_check(n != null, "a good soul suspects someone enough to ask about a vote")
		if n == null:
			return
		_talk(g, n)
		var t: String = str(g.pending_request.get("target", ""))
		_check(g.pending_request.get("q", "") == "vote" and t == NpcQuestions.vote_target(g.w, n).id, "it asks about its own top suspect")
		g.command("yes")
		_check(g.vote_promises.get(n.id + ":" + t, {}).get("target", "") == t, "a yes is a promise")
		var before: float = n.trust
		GameQuestions.settle_vote(g, t, keep)
		_check(not g.vote_promises.has(n.id + ":" + t), "settled at that nominee's vote")
		if keep:
			_check(n.trust > before, "kept: a little rapport")
		else:
			_check(n.trust < before, "broken: rapport drops")
			var gr: Array = Mind.open_grievances(n)
			_check(not gr.is_empty() and Mind.anger_id(str(gr[0].why)) == "broke_your_word", "and they hold it against the player as a broken promise")
	var g2 = _game(sd)
	g2.vote_promises = {"x": {"target": "y", "day": g2.w.day}}
	GameQuestions.lapse(g2)
	_check(g2.vote_promises.is_empty(), "an unused promise lapses at night")


func _demon_spares_named_good(sd: int) -> void:
	var g = _game(sd)
	want_kind = "sure_good"
	var d = g.w.demon()
	var x = _good(g)
	_talk(g, d)
	_check(g.pending_request.get("q", "") == "sure_good", "the Demon asks who the player is sure of, as anyone may")
	g.command("answer " + x.name.to_lower())
	_check(NpcQuestions.kill_part(g.w, x) == Tuning.Questions.KILL_PLAYER_NAMED_GOOD, "it avoids killing the one named tonight")
	var other = _good(g, [x.id])
	_check(NpcQuestions.kill_part(g.w, other) == 0.0, "and nobody else")
	g.w.day += 1
	_check(NpcQuestions.kill_part(g.w, x) == 0.0, "only that night")
	var g2 = _game(sd)
	var minion = null
	for m in g2.w.living():
		if m.is_evil() and not C.is_demon(m.role):
			minion = m
			break
	if minion != null:
		_talk(g2, minion)
		g2.command("answer " + _good(g2).name.to_lower())
		_check(g2.w.evil_plan.get("player_named_good", {}).is_empty(), "a Minion asking spares no one")


func _claim_question(sd: int) -> void:
	var g = _game(sd)
	want_kind = "claim"
	var n = _good(g)
	var holder = null
	for m in g.w.living_good():
		if m != n and m.role != "" and C.ROLES.has(m.role):
			holder = m
			break
	_check(holder != null, "someone good holds a gift to claim")
	if holder == null:
		return
	if not g.w.public_claims.any(func(pc): return pc.who == holder.id):
		# The real holder claiming their own gift: a claim the game makes (FixtureSeeds.inject_claim).
		FixtureSeeds.inject_claim(holder, holder.role)
		g.w.public_claims.append({"day": g.w.day, "who": holder.id, "role": holder.role})
	for pc in g.w.public_claims.duplicate():
		if pc.who != holder.id and str(pc.role) == holder.role:
			g.w.public_claims.erase(pc)  # one claimant: the yes-or-no form
	_talk(g, n)
	var rq: Dictionary = g.pending_request
	_check(rq.get("q", "") == "claim" and rq.get("answers", "") in ["yesno", "pair"], "it asks whether the player believes a claim")
	if rq.get("answers", "") != "yesno":
		return
	var t: String = str(rq.target)
	g.command("yes")
	_check(float(n.player_words.get(t, {}).get("push", 0.0)) < 0.0, "believing the claimant pushes toward good")
	_check(str(n.claim_record.get(t, {}).get("type", "")) == "good", "and goes on the track record as a vouch")


func _seen_question(sd: int) -> void:
	var g = _game(sd)
	# Keep a Lookout tonight, the way the game does, so there's a card from last night.
	var guard: int = 0
	while g.state != "night" and guard < 50:
		guard += 1
		match g.state:
			"meeting": g.command("done" if g.town_quiet else "wait")
			"nomination": g.command("vote no" if g.w.meeting.pending.get("proceeded", false) else "hear")
			_: break
	var n = _good(g)
	if g.state != "night" or n == null:
		_check(false, "the deal reaches the second night")
		return
	g.command("vigil " + n.home_block)
	if g.state == "night":
		g.command("sleep")
	var cards: Array = GameQuestions.seen_cards(g)
	_check(not cards.is_empty(), "last night's Lookout card can answer \"Did you see anyone?\"")
	if cards.is_empty() or not n.alive:
		return
	want_kind = "seen"
	_talk(g, n)
	_check(g.pending_request.get("q", "") == "seen", "with a Lookout card from last night, it can ask what the player saw")
	g.command("answer #%d" % int(cards[0].n))
	_check(n.player_answers.any(func(a): return a.get("kind", "") == "seen"), "showing the card answers it")
	_check(g.state == "talk" and g.questions_left == 3, "and costs no question, exactly (%d left)" % g.questions_left)
	_check(GameQuestions.seen_cards(g).all(func(c): return int(c.n) != int(cards[0].n)), "a card they've been shown isn't asked for again")



## Codex's findings on #1068.
func _codex_1068(sd: int) -> void:
	# Nothing from the questions carries into the next case.
	var g = _game(sd)
	g.vote_promises = {"x": {"target": "y", "day": 2}}
	g.talk_npc_asked = true
	g.talk_player_asks = 2
	g.talk_ask_slot = 1
	g.cards_shown = {"x": {3: true}}
	g.new_case(sd + 1, 10)
	_check(g.vote_promises.is_empty() and not g.talk_npc_asked and g.talk_player_asks == 0 and g.talk_ask_slot == -1 and g.cards_shown.is_empty(),
		"a new case starts with no promises, asks or shown cards from the last")
	# The case seed is in the draws: the same NPC, day and phase differs between cases.
	var a = Game.new()
	a.detailed_logging = false
	a.new_case(FixtureSeeds.SEEDS_FROM, 10)
	var plans: Dictionary = {}
	var differ: bool = false
	for seed_v in [11, 12]:
		a.w.seed_value = seed_v
		var row: Array = []
		for day in range(2, 9):
			a.w.day = day
			for n in a.w.npcs:
				row.append(NpcQuestions.plan(a.w, n))
		plans[seed_v] = row
	differ = plans[11] != plans[12]
	_check(differ, "the case seed changes who asks when")
	# The dead can't be named.
	var g2 = _game(sd)
	want_kind = "suspect"
	var n = _good(g2)
	var dead = _open_target(g2, n)
	dead.alive = false
	_talk(g2, n)
	g2.command("answer " + dead.id)
	_check(g2.pending_request.get("q", "") == "suspect" and not n.player_words.has(dead.id), "naming the dead is refused, and the question stays")
	_check(NpcQuestions.answer(g2.w, n, g2.pending_request, {"id": dead.id}).has("error"), "nor does the sim take a dead name")
	# Beliefs refresh only on news: the same word twice changes nothing.
	var t = _open_target(g2, n, [dead.id])
	_check(NpcQuestions._word(g2.w, n, t.id, 0.5) and not NpcQuestions._word(g2.w, n, t.id, 0.5), "the same answer again isn't news")
	# Answering spends the conversation: 'bye' no longer cancels for free (Codex on #1068).
	var g3 = _game(sd)
	want_kind = "sure_good"
	var n3 = _good(g3)
	_talk(g3, n3)
	g3.command("answer " + n3.id)
	var cancels: int = g3.w.dlog.entries.filter(func(e): return e.type == "player_talk_cancel").size()
	g3.command("bye")
	_check(g3.w.dlog.entries.filter(func(e): return e.type == "player_talk_cancel").size() == cancels and g3.talk_with == null,
		"after an answer, leaving spends the phase")
	# An answer's rapport comes once per asker per day.
	var trust_after_first: float = n3.trust
	_talk(g3, n3)
	g3.command("answer " + n3.id)
	_check(is_equal_approx(n3.trust, trust_after_first), "the same day, a second answer brings no more rapport")
	# Two vote promises to the same asker on different targets the same day don't overwrite each other.
	var g4 = _game(sd)
	var a4 = _good(g4)
	var t1 = _open_target(g4, a4)
	var t2 = _open_target(g4, a4, [t1.id])
	for target_npc in [t1, t2]:
		g4.state = "talk"
		g4.talk_with = a4
		g4.questions_left = 3
		g4.pending_request = {"kind": "question", "q": "vote", "npc": a4.id, "target": target_npc.id, "answers": "yesno"}
		g4.command("yes")
	_check(g4.vote_promises.has(a4.id + ":" + t1.id) and g4.vote_promises.has(a4.id + ":" + t2.id),
		"two vote promises to the same asker on different targets both stay recorded")
	var trust_mid: float = a4.trust
	GameQuestions.settle_vote(g4, t1.id, true)
	_check(a4.trust > trust_mid and g4.vote_promises.has(a4.id + ":" + t2.id),
		"settling the first keeps the second promise intact")
	var trust_after_keep: float = a4.trust
	GameQuestions.settle_vote(g4, t2.id, false)
	_check(a4.trust < trust_after_keep and not g4.vote_promises.has(a4.id + ":" + t2.id),
		"and settling the second still sees the break")
	# Credibility p_then snapshots the asker's belief BEFORE the answer's push updates it.
	var g5 = _game(sd)
	want_kind = "suspect"
	var a5 = _good(g5)
	var t5 = _open_target(g5, a5)
	Mind.refresh_beliefs(g5.w, a5, "")
	var pre_post: Dictionary = load("res://game/credibility.gd").beliefs_now(a5).get("real", {})
	var p_before: float = float(pre_post.get(t5.id, -1.0))
	_talk(g5, a5)
	g5.command("answer " + t5.name.to_lower())
	var post_after: float = float(load("res://game/credibility.gd").beliefs_now(a5).get("real", {}).get(t5.id, -1.0))
	var p_then: float = float(a5.claim_record.get(t5.id, {}).get("p_then", -2.0))
	_check(p_before >= 0.0 and is_equal_approx(p_then, p_before) and post_after > p_before,
		"credibility snapshots the asker's belief before the answer's push moves it (before %.3f, p_then %.3f, after %.3f)" % [p_before, p_then, post_after])


## Two questions a day at most (Michael, Dec 17): with every draw steered to ask, the third
## conversation of a day brings none, and the next day the town asks again.
func _daily_cap(sd: int) -> void:
	var g = _game(sd)
	want_kind = "suspect"
	var people: Array = g.w.living()
	var asked: Array = []
	for i in 3:
		_talk(g, people[i])
		asked.append(not g.pending_request.is_empty())
		g.pending_request = {}
	_check(asked == [true, true, false], "the first two conversations of a day ask, the third doesn't (%s)" % [asked])
	_check(GameQuestions.asked_today(g).size() == Tuning.Questions.MAX_PER_DAY, "the day's questions are counted")
	_check(NpcQuestions.plan(g.w, people[3], GameQuestions.asked_today(g)) == -1, "nor does a conversation plan one once the day's share is asked")
	g.w.day += 1
	_talk(g, people[3])
	_check(not g.pending_request.is_empty(), "the next day, the town asks again")
	g.new_case(sd + 1)
	_check(g.questions_put.is_empty(), "a new case starts with no questions asked")


## A kind already asked today is less likely again (Michael, Dec 17). The raw draw is pinned at 0.21:
## with every option equally likely that picks the first ("Who do you suspect most?"); with that one
## asked already it falls to another.
func _steer_raw(day, phase, id, topic, target, event, draw, count, raw: float):
	if topic == "npc_question_kind:raw":
		return raw
	return draw

func _repeat_nudge(sd: int) -> void:
	var g = _game(sd)
	g.w.decision_draw_override = Callable(self, "_steer_raw").bind(0.21)
	var fresh: int = 0
	var again: int = 0
	var people: Array = g.w.living()
	for n in people:
		fresh += 1 if NpcQuestions.choose(g.w, n, [], [])["q"] == "suspect" else 0
		again += 1 if NpcQuestions.choose(g.w, n, [], ["suspect"])["q"] == "suspect" else 0
	_check(fresh == people.size(), "with nothing asked today, the pinned draw asks who they suspect (%d of %d)" % [fresh, people.size()])
	_check(again == 0, "once that's been asked today, the same draw asks something else (%d of %d repeat)" % [again, people.size()])
	# Unpinned: across the town's real draws over a week, asking who they suspect comes up less often
	# when it's already been asked that day. Fixed samples, so the counts are the same every run.
	g.w.decision_draw_override = Callable()
	var plain: int = 0
	var nudged: int = 0
	for day in range(2, 9):
		g.w.day = day
		for n in people:
			plain += 1 if NpcQuestions.choose(g.w, n, [], [])["q"] == "suspect" else 0
			nudged += 1 if NpcQuestions.choose(g.w, n, [], ["suspect"])["q"] == "suspect" else 0
	_check(plain > 0 and nudged < plain, "over a week of draws, a repeat is rarer (%d of %d plain, %d nudged)" % [plain, 7 * people.size(), nudged])


## A Minion asked about its own Demon never agrees with or doubts the player about them (Michael,
## Dec 15; #1045; Beadle on #1068). The Minion's cover mind is set to suspect its Demon hard, as a
## good self that doesn't know its teammates can come to: the belief is placed directly, since the
## point is the reply rule, not how the cover mind got there. A good asker with the same belief, the
## control, does agree.
func _minion_spares_demon(sd: int) -> void:
	var g = _game(sd)
	var d = g.w.demon()
	var minion = null
	for m in g.w.living():
		if m.is_evil() and not C.is_demon(m.role) and m.shadow != null:
			minion = m
			break
	_check(minion != null, "the deal has a living Minion with a cover mind")
	if minion == null:
		return
	for t in g.w.living():
		minion.shadow.suspicion[t.id] = 0.1
	minion.shadow.suspicion[d.id] = 0.9
	_check(NpcQuestions.reception(g.w, minion, d.id, "evil") == "neutral", "a Minion told its Demon is the top suspect doesn't agree")
	_check(NpcQuestions.reception(g.w, minion, d.id, "good") == "neutral", "nor doubts the player calling its Demon good")
	var good = _good(g)
	for t in g.w.living():
		good.suspicion[t.id] = 0.1
	good.suspicion[d.id] = 0.9
	_check(NpcQuestions.reception(g.w, good, d.id, "evil") == "agree", "a good asker with the same belief agrees (the control)")
	# The reply it speaks, through the answer path the game uses.
	var r: Dictionary = NpcQuestions.answer(g.w, minion, {"q": "suspect", "answers": "person", "target": ""}, {"id": d.id})
	var said: String = " ".join(r.get("lines", []).map(func(l): return str(l.get("statement", ""))))
	_check(said != "" and not ("thought the same of %s" % d.name in said), "and its spoken reply doesn't side with the player against its Demon (%s)" % said)
