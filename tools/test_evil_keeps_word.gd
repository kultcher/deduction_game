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
const WorkshopPresentation = preload("res://game/workshop_presentation.gd")
const Reply = preload("res://sim/presentation_reply.gd")
const Presentations = preload("res://sim/dialogue_presentations.gd")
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
	_teammate()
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
	_clashed(w, m, t)
	_intends(g, m, t)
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
	var e: Dictionary = {"role": "nightwatch", "day": 1, "fake": true, "shared": true, "data": {"block": t.home_block, "who": t.id, "out": true}, "text": "I watched and saw %s out" % t.name}
	m.info_log.append(e)
	_check(not Evil.told_town_against(w, m, t.id), "not told the town: nothing to name")
	Evil.note_told_town(w, m.id, e)
	_check(Evil.told_town_against(w, m, t.id), "told the town: it has a reason to name")
	_check(Evil.cite(w, m, Evil.OWN_READING_REASON) == "", "the careless slip still comes (steered)")

## Moved by a case that clashes with what its good self knows, it says it wouldn't hang them, so it's for them from then on: in its next answer, and
## when it votes (playtest 54238: Howell on Jory; Beadle, Jan 1). Its full reply says only that the case clashes.
func _clashed(w, m, t) -> void:
	var case: Dictionary = {"type": "evil", "a": t.id, "at": "Original alignment"}
	for status in ["unresolved", "inconsistent"]:
		var clash: Dictionary = {"agreement": 0.4, "stance": "accept", "path_kind": "reading", "assessment": {"status": "ok"},
			"case_eval": {"consistent": true, "impossible": false, "posterior": 0.5, "movement": [], "rivals": []},
			"reasoning": {"status": status, "support_exhausted": true, "support_tested": 0, "considered": ["c1"], "ignored": [], "ignored_lines": [],
				"private_checks": {"fatal": false, "objections": [], "rejected": []}}}
		for vote in ["no_hang", ""]:
			var said: Dictionary = Presentations.render_workshop_reply(w, m.shadow, case, [t.id], clash, {"people": [], "listener": {}}, {"selected": ["c1"]}, "accept", false, false, "canonical", {}, null, vote)
			var spoke: Dictionary = {"stance": "accept", "voiced_text": said.text, "voiced_vote": str(said.get("vote_reply", ""))}
			var side: String = "for" if vote == "no_hang" else "against"
			w.meeting["evil_side"] = {}
			w.meeting["evil_vote"] = {}
			Evil.note_said(w, m, t.id, Reply._spoken_side(case, spoke))
			_check(Evil.said_side(w, m, t.id) == side, "%s, %s: it's %s them now" % [status, vote if vote != "" else "nothing of its vote", side])
			if side == "for":
				_check(Reply._answer_that_fits(case, side, [{"stance": "accept"}, {"stance": "reject"}]).stance == "reject", "so its next answer doesn't turn on them")
				m.shadow.suspicion[t.id] = 0.95   # its good self would vote yes
				_check(not MindVote.vote(w, m, t.id, "player", true, "", 1), "and it votes no, as it said")
	w.meeting["evil_side"] = {}


## It settles its vote before it speaks, and doesn't announce one it wouldn't cast (Michael, Dec 27; playtest 70821,
## case #91: its good self's "voting to hang anyway", on a teammate it then voted to spare).
func _intends(g, m, t) -> void:
	var w = g.w
	var demon_id: String = w.demon_id
	w.meeting["evil_side"] = {}
	w.meeting["evil_vote"] = {}
	var about := func(id: String) -> Dictionary: return {"type": "evil", "a": id}
	# Nobody suspects it: what the town has said of it is left out, as whether it risks its cover is weighed against that (as in _teammate).
	_unsuspected(w, m)
	# Its good self would hang both the Demon and a good soul, on beliefs placed directly.
	m.shadow.suspicion[demon_id] = 0.95
	m.shadow.npc_trust[demon_id] = 0.05
	m.shadow.suspicion[t.id] = 0.95
	var before: String = JSON.stringify([w.rng.state, w.meeting, w.evil_plan, w.dlog.entries.size()])
	_check(bool(MindVote.dry_vote(w, m.shadow, demon_id).yes) and WorkshopPresentation._vote_beside_answer(g, m.shadow, about.call(demon_id), [], "reject", true) == "", "its good self would hang the Demon and evil wouldn't: it doesn't say it will")
	_check(bool(MindVote.dry_vote(w, m.shadow, t.id).yes) and WorkshopPresentation._vote_beside_answer(g, m.shadow, about.call(t.id), [], "reject", true) == "would_hang", "of a good soul it means to hang too, it says so")
	# The scapegoat, whom its good self would spare: when evil means to hang them, it doesn't say it won't.
	m.shadow.suspicion[t.id] = 0.1
	m.shadow.npc_trust[t.id] = 0.5
	var goat = w.evil_plan["scapegoat"]
	w.evil_plan["scapegoat"] = ""
	var spares: String = WorkshopPresentation._vote_beside_answer(g, m.shadow, about.call(t.id), [], "accept", false)
	_check(spares == "no_hang" and not MindVote.evil_means_to_hang(w, m, t.id, false), "with no wish to hang them, it says it wouldn't")
	_unmoved(g, m, t, spares, "no_hang", "for")
	w.evil_plan["scapegoat"] = t.id
	_check(MindVote.evil_means_to_hang(w, m, t.id, false), "its scapegoat, it means to hang")
	_unmoved(g, m, t, WorkshopPresentation._vote_beside_answer(g, m.shadow, about.call(t.id), [], "accept", false), "", "against")
	w.evil_plan["scapegoat"] = goat
	_check(JSON.stringify([w.rng.state, w.meeting, w.evil_plan, w.dlog.entries.size()]) == before, "working it out leaves no trace")

## What the town has said against `m` so far, left out.
func _unsuspected(w, m) -> void:
	w.public_log = w.public_log.filter(func(e): return m.id not in e["subjects"])
	for k in m.intel.keys():
		if m.intel[k]["kind"] == "player_suspects":
			m.intel.erase(k)
	m.pressure = 0.0


## Agreeing through its good self with a case that has nothing new for it, evil stands by what it said aloud: having said
## it wouldn't hang them, it's for them (Michael's rule, #1536; Beadle, Dec 27).
func _unmoved(g, m, t, vote: String, want: String, side: String) -> void:
	var case := {"type": "evil", "a": t.id, "at": "Original alignment"}
	var assessment: Dictionary = {"agreement": 0.4, "stance": "accept", "path_kind": "reading", "assessment": {"status": "ok"},
		"case_eval": {"consistent": true, "impossible": false, "posterior": 0.5, "movement": [], "rivals": []},
		"reasoning": {"status": "provisional", "considered": ["c1"], "ignored": [], "ignored_lines": [], "private_checks": {"fatal": false, "objections": [], "rejected": []}}}
	var said: Dictionary = Presentations.render_workshop_reply(g.w, m.shadow, case, [t.id], assessment, {"people": [], "listener": {}}, {"selected": ["c1"]}, "accept", false, true, "canonical", {}, null, vote, {}, true)
	var line: String = str(preload("res://sim/dialogue_voices.gd").VOICES[m.id].present_nothing_new_no_hang).replace("{target}", t.name)
	_check(str(said.get("vote_reply", "")) == want and (line in str(said.text)) == (want != ""), "agreeing, unmoved: %s" % said.text)
	_check(Reply._spoken_side(case, {"stance": "accept", "voiced_text": said.text, "voiced_vote": str(said.get("vote_reply", ""))}) == side, "so its side at this meeting is %s them" % side)

## A fellow Minion: it would vote with its good self to keep cover while its vote doesn't settle anything, but not to
## be the one that hangs them, so it doesn't announce a yes (playtest 70821: Lian on Nisha).
func _teammate() -> void:
	var minions := func(w) -> Array: return w.living().filter(func(m): return m.is_evil() and not C.is_demon(m.role) and m.role not in ["scion", "revenant", "martyr"] and m.shadow != null)
	var found: Dictionary = FixtureSeeds.search(2, func(g): return {"ok": true} if minions.call(g.w).size() >= 2 else {}, 10)
	_check(not found.is_empty(), "a 10-NPC deal reaches its day-2 meeting with two living Minions")
	if found.is_empty():
		return
	var g = found["g"]
	var w = g.w
	var m = minions.call(w)[0]
	var mate = minions.call(w)[1]
	w.meeting["evil_side"] = {}
	w.meeting["evil_vote"] = {}
	w.meeting["block"] = ""
	w.meeting["block_count"] = 0
	m.shadow.suspicion[mate.id] = 0.95
	m.shadow.npc_trust[mate.id] = 0.05
	# Nobody suspects it: what the town has said of it is left out, as whether it risks its cover is weighed against that.
	_unsuspected(w, m)
	w.meeting["nominated"] = []
	var case := {"type": "evil", "a": mate.id}
	_check(bool(MindVote.dry_vote(w, m.shadow, mate.id).yes), "its good self would hang its teammate")
	_check(MindVote.vote(w, m, mate.id, "player", true, "", 0), "with little riding on its vote, it votes yes to keep cover")
	_check(WorkshopPresentation._vote_beside_answer(g, m.shadow, case, [], "reject", true) == "", "but it wouldn't be the one to hang them, so it doesn't say it will")
	for _i in range(3):
		w.public_log.append({"kind": "accusation", "by": "player", "day": w.day, "subjects": [m.id]})
	w.meeting["nominated"] = [m.id]
	_check(WorkshopPresentation._vote_beside_answer(g, m.shadow, case, [], "reject", true) == "would_hang", "badly suspected itself, it would even be the one to hang them, and says so")
	w.meeting["nominated"] = []
	Evil.note_said(w, m, mate.id, Reply._spoken_side(case, {"stance": "reject", "voiced_text": "Doesn't hold.", "voiced_vote": ""}))
	_check(not MindVote.vote(w, m, mate.id, "player", true, "", 0), "having only turned the case down, it votes no")
