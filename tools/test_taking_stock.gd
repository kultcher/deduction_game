## Taking stock, stages 2a and 2b (docs/design/npc_questions.md section 1; sim/taking_stock.gd; Michael,
## Dec 11 and 17): what an NPC makes of the hanged, in private. A good soul's reading follows its own
## belief; evil blends with the town or disrupts (the lull, doubt), keeps to what it said aloud and logs
## each lie; asking about a hanged person and "This case" agree; the two new questions ("Did we get
## that right?", "How many have we hanged?") and their answers. Stage 2b: the meeting beat over
## yesterday's hanging (speakers, the room strip, the player agreeing or keeping quiet), at most once a
## game with a chance on each eligible day (Michael, Dec 18).
##   godot --headless --path . --script res://tools/test_taking_stock.gd
## Deals are passive 10-NPC games found with FixtureSeeds (setup only: a hanging of the needed kind
## has happened). Which way evil leans, and which question is asked, is steered through
## w.decision_draw_override (#1016).
extends SceneTree

const Mind = preload("res://sim/mind.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Stock = preload("res://sim/taking_stock.gd")
const Evil = preload("res://sim/evil.gd")
const NpcQuestions = preload("res://sim/npc_questions.gd")
const GameQuestions = preload("res://game/game_questions.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Credibility = preload("res://game/credibility.gd")
const GameMeeting = preload("res://game/game_meeting.gd")

var fails = 0
var checks = 0
var blend_draw: float = -1.0   # < 0: leave the blend draw alone
var want_kind: String = ""     # "": leave the question kind alone
var beat_draw: float = -1.0    # < 0: leave the meeting beat's draw alone

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _hang(p, day: int) -> void:
	p.alive = false
	p.death_cause = "executed"
	p.death_day = day
	p.loc = "dead"


func _init() -> void:
	_bands_unit()
	# One Day-2 deal serves every check (each uses its own NPCs): find a living Demon, a living
	# Minion, and four living good souls, then record one Minion hanging (day 1) and one innocent
	# hanging (day 2) as test_this_case does (#1072 review).
	var found: Dictionary = FixtureSeeds.search(2, func(g):
		var d = g.w.demon()
		var minions: Array = g.w.living().filter(func(x): return x.is_evil() and not C.is_demon(x.role))
		var ok: bool = Stock.executed(g.w).is_empty() and d != null and d.alive and not minions.is_empty() and g.w.living_good().size() >= 4
		return {"minion": minions[0].id, "good": g.w.living_good().back().id} if ok else {}, 10)
	_check(not found.is_empty(), "a passive 10-NPC deal reaches day-2 meeting with living Demon, Minion, and 4 good")
	if not found.is_empty():
		var g = _steer_on(found["g"])
		var m_id: String = str(found["minion"])
		var g_id: String = str(found["good"])
		_hang(g.w.by_id[m_id], 1)
		_hang(g.w.by_id[g_id], int(g.w.day))
		_good_reads(g, g_id)
		_evil_lull(g, g_id)
		_stock_question(g, g_id)
		_count_question(g)
		_evil_doubt(g, m_id)
		_beat(g)   # last: it moves the clock to the next meeting, and the player's answer moves trust
	_done()

func _done() -> void:
	print("Taking stock: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## The test hook: pin evil's blend draw and the question kind when asked to; leave every other draw.
func _steer(day, phase, id, topic, target, event, draw, count, g):
	if blend_draw >= 0.0 and topic.begins_with("stock_blend:"):
		return blend_draw
	if beat_draw >= 0.0 and topic == "stock_beat":
		return beat_draw
	if want_kind != "":
		match topic:
			"npc_question":
				return 0.0
			"npc_question_when":
				return 0
			"npc_question_kind":
				return maxi(0, _options(g, g.w.by_id[id]).find(want_kind))
	return draw

func _options(g, n) -> Array:
	var o: Array = ["suspect", "sure_good"]
	if not NpcQuestions.claims(g.w, n).is_empty():
		o.append("claim")
	if NpcQuestions.vote_target(g.w, n) != null:
		o.append("vote")
	if not GameQuestions.seen_cards(g).is_empty():
		o.append("seen")
	var hanged: Array = Stock.executed(g.w)
	if not hanged.filter(func(d): return not g.w.proven_good(d.id)).is_empty():
		o.append("stock")
	if hanged.size() >= 2:
		o.append("count")
	return o

func _steer_on(g):
	g.w.decision_draw_override = Callable(self, "_steer").bind(g)
	blend_draw = -1.0
	want_kind = ""
	beat_draw = -1.0
	return g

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

func _texts(r: Dictionary) -> String:
	return " | ".join(PackedStringArray(r.get("lines", []).map(func(l): return str(l.get("statement", l.get("text", "")) if l is Dictionary else l))))

func _lies(g, n_id: String, t_id: String) -> int:
	var k: int = 0
	for e in g.w.dlog.entries:
		var d: Dictionary = e.get("data", {})
		if str(e.get("type", "")) == "think" and str(e.get("actor", "")) == n_id and str(d.get("topic", "")) == "lie" and str(d.get("target", "")) == t_id:
			k += 1
	return k

## The meeting's beat (2b) may already have fixed what this evil soul says of the hanged today; forget
## it, so the check sees the draw it pins.
func _fresh_day(g, ev) -> void:
	if g.w.evil_plan.has("stock_said"):
		g.w.evil_plan["stock_said"].erase(ev.id)

func _logged(g, type: String, target: String) -> int:
	return g.w.dlog.entries.filter(func(e): return str(e.get("type", "")) == type and str(e.get("target", "")) == target).size()


# ------------------------------------------------------------------ checks

func _bands_unit() -> void:
	var T = Tuning.TakingStock
	_check(Stock.band(T.SURE_EVIL) == "evil_sure" and Stock.band(T.EVIL) == "evil" and Stock.band(T.GOOD) == "unsure"
		and Stock.band(T.SURE_GOOD) == "good" and Stock.band(0.0) == "good_sure", "the five readings split at the TakingStock cut-offs")
	_check(Stock.number_word(2) == "two" and Stock.number_word(0) == "none", "counts are said in words")
	_check(Stock.range_words(0, 0) == "none" and Stock.range_words(1, 2) == "one or two" and Stock.range_words(0, 2) == "none to two",
		"count ranges format consecutive bounds as 'or' and wider gaps as 'to'")


## A good soul reads the hanged by its own belief, and "Ask about" and "This case" agree.
func _good_reads(g, hanged: String) -> void:
	var t = g.w.by_id[hanged]
	var n = g.w.living_good()[0]
	var st: Dictionary = Stock.stated(g.w, n, t)
	_check(str(st.band) == Stock.band(NpcQuestions.level(g.w, n, t.id)) and not st.lie, "a good soul says what it believes of the hanged %s (%s)" % [t.name, st.band])
	var r: Dictionary = Mind.MindDialogue.answer_about_dead(g.w, n, t)
	_check(r.lines.size() >= 3, "asked about the hanged %s, %s takes stock: who they were and the count (%s)" % [t.name, n.name, _texts(r)])
	var count_stmt: String = Stock.count_lines(g.w, n)[0].statement
	var killed: Array = g.w.npcs.filter(func(d): return not d.alive and str(d.death_cause) == "demon")
	if not killed.is_empty():
		var rk: Dictionary = Mind.MindDialogue.answer_about_dead(g.w, n, killed[0])
		_check(not _texts(rk).contains(count_stmt), "someone the Demon killed still gets no opinion (Nov 10)")
	var case_r: Dictionary = Mind.answer_case(g.w, n)
	_check(_texts(case_r).contains(count_stmt), "\"This case\" now gives the count after the hangings (%s)" % _texts(case_r))
	var c: Dictionary = Stock.count(g.w, n)
	_check(int(c.total) == 1 + int(C.SETUPS[10].minions), "the count is against the deal's public evil total (%d)" % int(c.total))


## Evil disrupting over a hanged innocent: the lull, logged; held for the day.
func _evil_lull(g, hanged: String) -> void:
	var t = g.w.by_id[hanged]
	var ev = g.w.living().filter(func(x): return x.is_evil())[0]
	_fresh_day(g, ev)
	blend_draw = 0.999
	var lies_before: int = _lies(g, ev.id, t.id)
	Stock.stated(g.w, ev, t)
	_check(_lies(g, ev.id, t.id) == lies_before, "only asked where it stands, it logs no lie (Steward A7)")
	var st: Dictionary = Stock.stated(g.w, ev, t, true)
	_check(Stock.is_evil_band(str(st.band)) and st.lie, "disrupting, %s calls the hanged innocent %s one of them (%s)" % [ev.name, t.name, st.band])
	_check(_lies(g, ev.id, t.id) == lies_before + 1, "the lie is logged once, with its reason")
	_check(g.w.evil_plan.get("stock_said", {}).get(ev.id, {}).has(t.id), "and what it said is kept")
	blend_draw = 0.0
	_check(str(Stock.stated(g.w, ev, t).band) == str(st.band), "the same day, it holds to it whatever the draw")
	_keeps_word(g, ev, t, st)
	_reply_heard(g, ev, t)
	blend_draw = 0.0
	g.w.evil_plan["stock_said"].erase(ev.id)   # a fresh day for it: what it said is forgotten
	blend_draw = 0.0
	var st2: Dictionary = Stock.stated(g.w, ev, t)
	_check(str(st2.band) == Stock.town_band(g.w, t.id), "blending, it follows the town's public view (%s)" % st2.band)
	var good0 = g.w.living_good()[0]
	var saved_words: Dictionary = good0.player_words.duplicate(true)
	var band_before_private: String = Stock.town_band(g.w, t.id)
	good0.player_words[t.id] = {"push": 4.0, "day": int(g.w.day)}
	Mind.refresh_beliefs(g.w, good0, "")
	_check(Stock.town_band(g.w, t.id) == band_before_private, "private player_words on a good NPC don't change evil's town_band blend")
	good0.player_words = saved_words
	Mind.refresh_beliefs(g.w, good0, "")
	g.w.evil_plan["stock_said"].erase(ev.id)
	blend_draw = -1.0


## Evil keeps to a verdict it gave aloud on later days, unless the town's view crosses to the other side
## (Michael, Dec 21; Steward A6). Injected: the day and the town's view when it spoke are set by hand on
## its record, to stand for the days between.
func _keeps_word(g, ev, t, st: Dictionary) -> void:
	var rec: Dictionary = g.w.evil_plan["stock_said"][ev.id][t.id]
	var now: String = Stock.town_band(g.w, t.id)
	rec["day"] = int(g.w.day) - 1
	rec["town"] = now
	blend_draw = 0.0
	_check(str(Stock.stated(g.w, ev, t).band) == str(st.band), "a day later it says the same, whatever the draw")
	_check(Stock._holds(g.w, t, rec.merged({"day": -1, "said_day": -1, "town": "unsure"}, true)), "and still does when the town had no view before")
	_check(not Stock._holds(g.w, t, rec.merged({"day": -1, "said_day": -1, "aloud": false}, true)), "an answer never given aloud isn't kept")
	# The town's talk of them fading over the days isn't a crossing; something new said of them is.
	var log_was: Array = g.w.public_log.duplicate()
	var day_was: int = g.w.day
	for i in range(4):
		g.w.public_event("accusation", [t.id], g.w.living_good()[i].id)
	# A record as `stated` keeps it.
	var rec_of := func() -> Dictionary: return {"day": day_was, "aloud": true, "town": Stock.town_band(g.w, t.id), "heat": Evil.heat_since(g.w, t, 0), "heard": g.w.public_log.size()}
	var said: Dictionary = rec_of.call()
	g.w.day = day_was + 12
	_check(Stock.is_evil_band(said.town) and not Stock.is_evil_band(Stock.town_band(g.w, t.id)) and Stock._holds(g.w, t, said), "the town's heat fading (%s to %s) doesn't free it to change" % [said.town, Stock.town_band(g.w, t.id)])
	# Nor does one of its accusers turning evil since, whose talk then drops out of the town's mood.
	# Injected: the turn is set on the soul for the check alone.
	var turned = g.w.living_good()[0]
	turned.alignment = "evil"
	_check(Stock._holds(g.w, t, said), "an accuser turning evil since doesn't free it either")
	turned.alignment = "good"
	for i in range(8):
		g.w.public_event("clear", [t.id], g.w.living_good()[i % 4].id)
	_check(not Stock._holds(g.w, t, said), "the town newly clearing them does")
	said["said_day"] = g.w.day
	_check(Stock._holds(g.w, t, said), "but not on a day it has already said it")
	g.w.day = day_was
	g.w.public_log = log_was
	if now != "unsure":
		var other: String = "good" if Stock.is_evil_band(now) else "evil"
		_check(not Stock._holds(g.w, t, rec.merged({"day": -1, "said_day": -1, "town": other}, true)), "once the town has crossed to the other side, it thinks again")
	rec["day"] = int(g.w.day)
	# Its count, given aloud, keeps it to what it makes of each, and logs the lies in it once.
	_fresh_day(g, ev)
	blend_draw = 0.999
	var counted := func() -> int: return g.w.dlog.entries.filter(func(e): return str(e.get("actor", "")) == ev.id and str(e.get("data", {}).get("use", "")) == "stock_count").size()
	var was: int = counted.call()
	Stock.count(g.w, ev)
	_check(counted.call() == was, "a count worked out and not spoken logs nothing")
	Stock.count_lines(g.w, ev)
	Stock.count_lines(g.w, ev)
	_check(counted.call() == was + 1 and bool(g.w.evil_plan["stock_said"][ev.id][t.id].aloud), "a false count spoken is logged once, and binds it")
	g.w.evil_plan["stock_said"][ev.id][t.id] = rec


## Asked "Did we get that right?", evil's reply says where it stands, and is logged; but when the player
## has gone back on their word it says only that, and nothing it didn't say is logged (review of #1248).
func _reply_heard(g, ev, t) -> void:
	var words_was: Dictionary = ev.player_words.duplicate(true)
	var record_was: Dictionary = ev.claim_record.duplicate(true)
	_fresh_day(g, ev)
	blend_draw = 0.999
	var lies: int = _lies(g, ev.id, t.id)
	var first: Dictionary = NpcQuestions.answer(g.w, ev, {"q": "stock", "target": t.id}, {"yes": 1})
	_check(not first.lines.is_empty() and _lies(g, ev.id, t.id) == lies + 1, "evil's reply on %s is logged as the lie it is (%s)" % [t.name, _texts(first)])
	_fresh_day(g, ev)
	var second: Dictionary = NpcQuestions.answer(g.w, ev, {"q": "stock", "target": t.id}, {"yes": -1})
	_check(ev.player_answers.back().has("went_back_on") and _lies(g, ev.id, t.id) == lies + 1 and not bool(g.w.evil_plan["stock_said"][ev.id][t.id].aloud),
		"told the opposite, it only holds the player to their word (%s): no verdict given, none logged" % _texts(second))
	ev.player_words = words_was
	ev.claim_record = record_was


## Evil disrupting over a hanged teammate: doubt.
func _evil_doubt(g, hanged: String) -> void:
	var t = g.w.by_id[hanged]
	var ev = g.w.living().filter(func(x): return x.is_evil())[0]
	_fresh_day(g, ev)
	blend_draw = 0.999
	var st: Dictionary = Stock.stated(g.w, ev, t)
	_check(str(st.band) == "good" and st.lie, "disrupting, %s calls its hanged teammate %s innocent" % [ev.name, t.name])


## "Did we get that right?" about the hanged, answered yes: a soft push, rapport by the asker's own
## reading, and a statement on the player's record.
func _stock_question(g, hanged: String) -> void:
	var t = g.w.by_id[hanged]
	var n = g.w.living_good()[1]
	want_kind = "stock"
	_talk(g, n)
	var rq: Dictionary = g.pending_request
	_check(str(rq.get("q", "")) == "stock" and str(rq.get("target", "")) == t.id, "%s asks about the hanged %s (%s)" % [n.name, t.name, rq.get("line", {}).get("statement", "")])
	if str(rq.get("q", "")) != "stock":
		return
	g.pending_request = {}
	var before: float = Mind.susp(n, t.id)
	var ok: bool = GameQuestions.answer(g, n, rq, "yes", "")
	_check(ok and g.talk_answered, "'yes' answers it")
	_check(n.player_words.has(t.id) and float(n.player_words[t.id].push) > 0.0, "the answer leaves a push toward evil on the hanged")
	_check(Mind.susp(n, t.id) >= before, "and their view of %s moves that way, or stays (%.2f -> %.2f)" % [t.name, before, Mind.susp(n, t.id)])
	_check(n.claim_record.has(t.id), "the answer goes on the player's record, checked against later proof")
	_check(n.player_answers.back().get("kind", "") == "stock", "and on what %s remembers the player told them" % n.name)


## "How many of the evil have we hanged?" from the second hanging: a number, rapport only.
func _count_question(g) -> void:
	var n = g.w.living_good()[2]
	want_kind = "count"
	_talk(g, n)
	var rq: Dictionary = g.pending_request
	_check(str(rq.get("q", "")) == "count" and int(rq.get("most", 0)) >= 2, "%s asks how many of the evil are hanged, up to %d" % [n.name, int(rq.get("most", 0))])
	if str(rq.get("q", "")) != "count":
		return
	g.pending_request = {}
	var bad: bool = GameQuestions.answer(g, n, rq, "answer", "%d" % (int(rq.most) + 1))
	_check(bad and not g.pending_request.is_empty() and not g.talk_answered, "a number past the hangings puts the question back")
	var rq2: Dictionary = g.pending_request
	g.pending_request = {}
	var c: Dictionary = Stock.count(g.w, n)
	_check(int(rq.get("most", 0)) <= Stock.evil_total(g.w) - 1 and int(c.high) <= int(c.total) - 1,
		"evil hanged count caps below total evil (%d <= %d)" % [int(c.high), int(c.total) - 1])
	var trust_before: float = n.trust
	var words_before: Dictionary = n.player_words.duplicate(true)
	var ok: bool = GameQuestions.answer(g, n, rq2, "answer", Stock.number_word(int(c.low)))
	_check(ok and g.talk_answered and int(n.player_answers.back().get("answer", -1)) == int(c.low), "answering their own count in words is taken (%s)" % Stock.number_word(int(c.low)))
	_check(n.trust > trust_before, "and agreeing with their count warms them")
	_check(n.player_words == words_before, "a count names nobody: no push")
	# When low == 0 and high > 0 ("none, maybe ..."), meaning must stay tentative (not unconditional full strength).
	var u = g.w.living_good()[3]
	var saved_stock: Dictionary = g.w.evil_plan.get("stock_said", {}).duplicate(true)
	var ev0 = g.w.living().filter(func(x): return x.is_evil())[0]
	g.w.evil_plan["stock_said"] = {ev0.id: {}}
	for d in Stock.executed(g.w):
		g.w.evil_plan["stock_said"][ev0.id][d.id] = {"band": "unsure", "lie": false, "why": "test", "day": int(g.w.day)}
	var uc: Dictionary = Stock.count(g.w, ev0)
	var ulines: Array = Stock.count_lines(g.w, ev0)
	_check(int(uc.low) == 0 and int(uc.high) > 0 and str(ulines[1].get("statement", "")).contains("may still"),
		"zero low with nonzero high qualifies full-strength phrasing (%s)" % str(ulines[1].get("statement", "")))
	g.w.evil_plan["stock_said"] = saved_stock


## Stage 2b: the meeting took stock of yesterday's hanging after the testimony. Speakers say what they
## make of it and the count; the room strip shows where everyone else stands; the player may agree
## before the town (a statement on every record, rapport by each listener's own reading) or keep quiet.
func _beat(g) -> void:
	# The deal's hangings were recorded after its meeting opened, the latest today: take the clock to
	# the next meeting, where that hanging is yesterday's, and open the beat as the meeting does.
	g.w.day += 1
	g.state = "meeting"
	# Today's draw falls under the chance (Michael, Dec 18), so the beat happens; _beat_gate checks the rest.
	beat_draw = 0.0
	GameMeeting._stock_beat(g)
	var t = Stock.beat_target(g.w)
	_check(t != null, "two hangings, the latest yesterday: the meeting takes stock of it")
	if t == null:
		return
	_check(str(g.stock_beat.get("target", "")) == t.id and int(g.stock_beat.get("day", -1)) == g.w.day, "the meeting took stock of yesterday's hanging of %s" % t.name)
	_check(_logged(g, "stock_beat", t.id) == 1, "once, and logged")
	var speakers: Array = Stock.beat_speakers(g.w, t)
	_check(speakers.size() >= 1 and speakers.size() <= 3 and speakers.all(func(e): return e.n.alive and Stock.clarity(str(e.band)) >= 1),
		"one to three living souls with a view speak to it (%d)" % speakers.size())
	var r: Dictionary = Stock.beat(g.w, "On %s:" % t.name)
	var first: Dictionary = r.lines[0]
	var room: Dictionary = first.get("room", {})
	var ids: Array = room.get("people", []).map(func(p): return str(p.speaker))
	_check(not room.is_empty() and r.lines.slice(1).all(func(l): return l.get("room_hold", false)), "the room strip rides on the first line and holds for the rest")
	_check(not ids.any(func(id): return id in r.speakers) and ids.size() + r.speakers.size() == g.w.living().size(), "it shows every living listener but the speakers")
	var listener_npc = g.w.by_id[str(ids[0])] if not ids.is_empty() else null
	if listener_npc != null:
		listener_npc.silenced = true
		var rs: Dictionary = Stock.beat(g.w, "On %s:" % t.name)
		var sil_ids: Array = rs.lines[0].get("room", {}).get("people", []).map(func(p): return str(p.speaker))
		_check(not sil_ids.has(listener_npc.id) and not rs.speakers.has(listener_npc.id),
			"silenced %s stays out of both speakers and the room strip" % listener_npc.name)
		listener_npc.silenced = false
	_check(room.get("people", []).all(func(p): return str(p.kind) == Stock.room_kind(str(Stock.stated(g.w, g.w.by_id[str(p.speaker)], t).band))),
		"each stands where their own reading puts them")
	# The player agrees before the town.
	g.state = "meeting"
	g.talk_with = null
	var bands: Dictionary = {}
	var trust: Dictionary = {}
	for l in g.w.living():
		bands[l.id] = str(Stock.stated(g.w, l, t).band)
		trust[l.id] = float(l.trust)
	g.command("agree")
	_check(g.stock_beat.is_empty() and _logged(g, "player_stock", t.id) == 1, "'agree' answers it once")
	var warmed: bool = true
	var cooled: bool = true
	var recorded: bool = true
	for l in g.w.living():
		if Stock.is_evil_band(bands[l.id]) and l.trust < trust[l.id]:
			warmed = false
		if Stock.is_good_band(bands[l.id]) and l.trust > trust[l.id]:
			cooled = false
		if not l.claim_record.has(t.id):
			recorded = false
	_check(warmed, "listeners who think %s was one of them don't think less of the player" % t.name)
	_check(cooled, "listeners who think %s innocent don't think more of the player" % t.name)
	_check(recorded, "and it's a statement on every listener's record of the player")
	# Any other command keeps quiet.
	g.stock_beat = {"target": t.id, "day": g.w.day}
	g.command("wait")
	_check(g.stock_beat.is_empty() and _logged(g, "player_stock", t.id) == 1, "carrying on keeps quiet on it")
	_beat_gate(g, t)


## Michael, Dec 18: the beat happens with a chance on each day it could, and at most once a game. The
## draw is pinned through the override (#1016); the third hanging is recorded as _init records the
## first two, since the test needs a later eligible day without playing one out.
func _beat_gate(g, t) -> void:
	_check(g.w.stock_beat_day == g.w.day, "the day the beat happened is kept on the world")
	_check(Stock.beat_target(g.w) == t, "the rest of that meeting still reads the same hanging")
	g.w.stock_beat_day = -1
	beat_draw = Tuning.TakingStock.BEAT_CHANCE
	var before: int = _logged(g, "stock_beat", t.id)
	GameMeeting._stock_beat(g)
	_check(Stock.beat_target(g.w) == null and g.stock_beat.is_empty() and _logged(g, "stock_beat", t.id) == before,
		"a draw at or over the chance: no beat that day, and no prompt for the player")
	beat_draw = Tuning.TakingStock.BEAT_CHANCE - 0.01
	_check(Stock.beat_target(g.w) == t, "a draw under the chance: the beat happens")
	# Once a game: it happened today; hang another tomorrow and take the clock to the meeting after.
	g.w.stock_beat_day = g.w.day
	var u = g.w.living_good().back()
	_hang(u, int(g.w.day))
	g.w.day += 1
	beat_draw = 0.0
	GameMeeting._stock_beat(g)
	_check(Stock.beat_target(g.w) == null and g.stock_beat.is_empty() and _logged(g, "stock_beat", u.id) == 0,
		"once it has happened, a later hanging isn't taken stock of, whatever the draw")
	g.w.stock_beat_day = -1
	_check(Stock.beat_target(g.w) == u, "and that day was eligible: without the earlier beat it would have happened")
	# A Revenant whose curse fell at its hanging is named before everyone: known evil, so neither
	# the beat nor an NPC's question asks whether we hanged the right one (Michael, Dec 21; playtest
	# 73956). Injected: the public curse event the Revenant's hanging leaves, on this hanged soul.
	var curse_e := {"day": int(u.death_day), "kind": "curse", "subjects": [u.id], "by": u.id}
	g.w.public_log.append(curse_e)
	_check(Stock.revealed_evil(g.w, u.id) and Stock.beat_target(g.w) == null, "a revealed Revenant: no beat on its hanging")
	# And nobody argues with it, evil included, whatever it settled on before (playtest 38229, finding 2).
	for m in g.w.living():
		var said_rv: Dictionary = Stock.stated(g.w, m, u, true)
		_check(str(said_rv["band"]) == "evil_sure" and not bool(said_rv["lie"]), "%s (%s) counts the revealed Revenant among the evil hanged" % [m.id, m.alignment])
	g.w.public_log.erase(curse_e)
	beat_draw = -1.0
