## Evil looks at what it has already said at a meeting before it speaks up, answers a case, votes or
## nominates (Michael, Dec 22; playtest 32927: Isolde defended Merrin, rejected the case, then voted to
## hang her; Evil.said_side), and it names a reading it has already told the town when it nominates
## (Evil.told_town_against; Isolde nominated Hollis with no reason after two public sightings).
##   godot --headless --path . --script res://tools/test_evil_keeps_word.gd
## The deal is a 7-NPC game at its day-2 meeting with a living Minion and Demon (setup only). Beliefs of
## the Minion's good self, and the side it has taken, are placed directly: the point is the rule, not how
## it came to say so. Draws are steered through w.decision_draw_override (#1016).
extends SceneTree

const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
const MindSupport = preload("res://sim/mind_support.gd")
const MindVote = preload("res://sim/mind_vote.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const Reply = preload("res://sim/presentation_reply.gd")
const GameBoard = preload("res://game/game_board.gd")
const GamePresentation = preload("res://game/game_presentation.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var fails = 0
var checks = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _minion(w):
	for m in w.living():
		if m.is_evil() and not C.is_demon(m.role) and m.shadow != null:
			return m
	return null

## The good self always speaks when it can speak against, never for; the careless slip always comes.
func _steer(_day, _phase, _id, topic, _target, event, draw, _count):
	if topic in ["support_reveal", "support_alibi", "support_vouch"] or (topic == "support_vibes" and event == "for"):
		return 1.0
	if topic.begins_with("support") or topic == "careless_bluff_reason":
		return 0.0
	return draw

func _logged(w, n_id: String, use: String) -> int:
	return w.dlog.entries.filter(func(e): return str(e.get("actor", "")) == n_id and str(e.get("data", {}).get("use", "")) == use).size()

func _init() -> void:
	var found: Dictionary = FixtureSeeds.search(2, func(g):
		var d = g.w.demon()
		return {"ok": true} if d != null and d.alive and _minion(g.w) != null and g.w.living_good().size() >= 3 else {})
	_check(not found.is_empty(), "a 7-NPC deal reaches its day-2 meeting with a living Minion and Demon")
	if not found.is_empty():
		_run(found["g"])
	print("Evil keeps its word: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _run(g) -> void:
	var w = g.w
	var m = _minion(w)
	var t = w.living_good()[0]
	w.decision_draw_override = Callable(self, "_steer")
	w.meeting["evil_side"] = {}
	w.meeting["accusations"] = []
	w.meeting["block"] = ""
	w.meeting["block_count"] = 0
	for x in w.living():
		m.shadow.suspicion[x.id] = 0.1
	m.shadow.suspicion[t.id] = 0.95
	m.shadow.npc_trust[t.id] = 0.05

	# Speaking up.
	var ctx: Dictionary = {"for_ids": [], "accused": 0, "spoken": [], "nominator": "", "case_facts": []}
	_check(str(MindSupport.choose(w, m, t, ctx).get("side", "")) == "against", "with nothing said yet, it speaks against %s" % t.id)
	Evil.note_said(w, m, t.id, "for")
	_check(MindSupport.choose(w, m, t, ctx).is_empty(), "having spoken up for them, it keeps quiet instead")

	# Voting.
	_check(not MindVote.vote(w, m, t.id, "player", true, "", 1) and _logged(w, m.id, "said_for") > 0, "it votes no, as it spoke")

	# Nominating.
	w.meeting["nominated"] = []
	var pick = MindMeeting._evil_nomination(w, m, w.meeting, "")
	_check(pick == null or str(pick["nominee"]) != t.id, "it doesn't nominate them")

	# Nominating someone is speaking against them. Its own nomination gets its vote, unless it has since been
	# talked round aloud (Codex and Bailiff on #1268).
	w.meeting["evil_side"] = {}
	w.open_nomination(m.id, t.id)
	_check(Evil.said_side(w, m, t.id) == "against", "nominating someone takes the side against them")
	_check(MindVote.vote(w, m, t.id, m.id, false, "", 0), "it votes for its own nomination")
	Evil.note_said(w, m, t.id, "for")
	_check(not MindVote.vote(w, m, t.id, m.id, false, "", 0), "talked round aloud since, it votes no on its own nomination")

	# A good soul's word isn't tracked: this is evil's own care for its cover.
	var good = w.living_good()[1]
	Evil.note_said(w, good, t.id, "for")
	_check(Evil.said_side(w, good, t.id) == "" and not w.meeting["evil_side"].has(good.id), "a good soul isn't bound by it")

	# Answering a case.
	var evil_case: Dictionary = {"type": "evil", "a": t.id}
	var good_case: Dictionary = {"type": "good", "a": t.id}
	_check(Reply._side_of(evil_case, "reject") == "for" and Reply._side_of(evil_case, "accept") == "against"
		and Reply._side_of(good_case, "accept") == "for" and Reply._side_of(evil_case, "partial") == "", "an answer takes the side it should")
	var yes := {"stance": "accept"}
	var no := {"stance": "reject"}
	_check(Reply._answer_that_fits(evil_case, "for", [yes, no]) == no, "of two answers, the one that fits its word")
	_check(Reply._answer_that_fits(evil_case, "for", [yes, yes]).is_empty(), "neither fits: the case has changed its mind")
	# The vote it announces is what counts, both ways round (playtest 70821, case #91).
	var anyway := {"stance": "reject", "voiced_text": "Not convinced. Voting to hang anyway.", "voiced_vote": "would_hang"}
	var but_no := {"stance": "accept", "voiced_text": "Convinced, but I won't vote to hang.", "voiced_vote": "no_hang"}
	_check(Reply._spoken_side(evil_case, anyway) == "against" and Reply._spoken_side(evil_case, but_no) == "for" and Reply._spoken_side(evil_case, no) == "for", "\"voting to hang anyway\" is against them, and \"but I won't vote to hang\" for them")
	_check(Reply._answer_that_fits(evil_case, "against", [anyway]) == anyway, "so it fits having spoken against them")
	w.meeting["block"] = ""
	w.meeting["evil_side"] = {}
	Evil.note_said(w, m, t.id, "against", "yes")
	m.shadow.suspicion[t.id] = 0.02   # its good self would vote no
	_check(MindVote.vote(w, m, t.id, "player", true, "", 1) and _logged(w, m.id, "said_yes") == 1, "having said it would vote to hang them, it does, though its good self wouldn't")
	Evil.note_said(w, m, t.id, "for")
	_check(not MindVote.vote(w, m, t.id, "player", true, "", 1), "until it says otherwise")
	Evil.note_said(w, m, w.demon_id, "against", "yes")
	_check(not MindVote.vote(w, m, w.demon_id, "player", true, "", 1), "never the Demon, with no Scion to take its place")
	# A real case before the town, on a card for the test. Whatever it answers is what it now stands by.
	var card: int = GameBoard.add_card(g, {"kind": "sighting", "source": good.id, "subject": [t.id], "block": t.home_block, "day": 1, "phase": C.NIGHT, "text": "Seen out."})
	var ded: int = GameBoard.file_deduction(g, {"type": "suspicious", "a": t.id}, [card])
	w.meeting["evil_side"] = {}
	var r: Dictionary = GamePresentation._evaluate_deduction(g, m, g.board[ded - 1], 0.6, true, "meeting")
	var stance: String = str(r.get("dialogue", {}).get("stance", ""))
	_check(stance != "" and Evil.said_side(w, m, t.id) == Reply._side_of({"type": "suspicious"}, stance), "its answer to a case is remembered (%s)" % stance)

	# Heard again at the meeting, after it has taken the other side: it doesn't fall back on the earlier
	# answer (Bailiff on #1268). The earlier answer is placed directly, as "accept".
	var again: Dictionary = {"stance": "accept"}
	for k in m.dialogue_memory.get("decisions", {}):
		if m.dialogue_memory["decisions"][k] is Dictionary:
			m.dialogue_memory["decisions"][k].merge(again, true)
	w.meeting["evil_side"] = {m.id: {t.id: "for"}}
	GamePresentation._evaluate_deduction(g, m, g.board[ded - 1], 0.6, true, "meeting")
	_check(Evil.said_side(w, m, t.id) == "for", "the case heard again: it answers by its latest word (%s)" % Evil.said_side(w, m, t.id))

	# A new meeting starts afresh.
	Evil.note_said(w, m, t.id, "for")
	w.open_meeting()
	_check(Evil.said_side(w, m, t.id) == "", "the next meeting starts afresh")

	# Nominating with a reading the town has heard. The careless slip (steered to come) no longer leaves
	# "I can't say better than that". Injected: a Night Watch bluff's made-up report, told the town.
	m.claim_public = true
	m.claimed_role = "nightwatch"
	var e: Dictionary = {"role": "nightwatch", "day": 1, "fake": true, "shared": true, "data": {"block": t.home_block, "seen": [t.id]}, "text": "I watched and saw %s out" % t.name}
	m.info_log.append(e)
	_check(not Evil.told_town_against(w, m, t.id), "not told the town: nothing to name")
	Evil.note_told_town(w, m.id, e)
	_check(Evil.told_town_against(w, m, t.id), "told the town: it has a reason to name")
	_check(Evil.cite(w, m, Evil.OWN_READING_REASON) == "", "the careless slip still comes (steered)")
