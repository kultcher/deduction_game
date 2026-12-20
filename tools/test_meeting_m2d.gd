## Meeting plan M2d (docs/meeting_flow_plan.md section 3, Steps 5-6): the player's turn
## after the town, and the selective vote resistance lines.
##   - 'hear' lets the bystanders speak, then offers the player's turn; the town only speaks once.
##   - The vote records each voter's parts, and flushes beliefs first.
##   - After the tally, at most two voters say why: someone who accepted the Demonologist's
##     case and still voted no gives the reason their vote actually had; an evil voter
##     never voices its override.
extends SceneTree

const GameMeeting = preload("res://game/game_meeting.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Game = preload("res://game/game.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const MindDefence = preload("res://sim/mind_defence.gd")
const MindVote = preload("res://sim/mind_vote.gd")

var _checks: int = 0
var _fails: int = 0


func _check(ok: bool, label: String) -> void:
	_checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		_fails += 1
		push_error("FAIL: " + label)


func _init() -> void:
	_test_hear()
	_test_voter_parts()
	_test_resistance()
	_test_case_hinge()
	print("Meeting M2d: %d checks, %d failures" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)


func _meeting_game(sd: int, day: int = 2):
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(sd, 7)
	if g.state == "approach":
		g.command("decline")
	g.w.day = day
	g.w.phase = C.EVENING
	g.stream_meeting = false
	GameMeeting._start_meeting(g)
	return g


func _nominee(g):
	return g.w.living().filter(func(n): return not n.silenced and g.w.can_nominate("player", n.id) == "")[0]


func _test_hear() -> void:
	var g = _meeting_game(9501)
	var t = _nominee(g)
	g.command("nominate %s raw" % t.name.to_lower())
	var out: String = g.command("hear")
	_check(g.w.meeting.pending.get("supporters_done", false) and "Your turn" in out, "'hear' lets the town speak, then offers the player's turn")
	var again: String = g.command("hear")
	_check("already proceeded" in again, "Proceed happens once per nomination")
	_check(g.w.meeting.pending.get("press", "") != "open", "once the town has spoken, the press is behind you")


func _test_voter_parts() -> void:
	var g = _meeting_game(9502)
	var t = _nominee(g)
	g.command("nominate %s raw" % t.name.to_lower())
	g.command("hear")
	g.command("vote no")
	var res: Dictionary = g.w.meeting["results"].back()
	var voters: Array = res.get("yes", []) + res.get("no", [])
	var missing: Array = voters.filter(func(id): return id != t.id and not res.get("voter_parts", {}).has(id) and not g.w.by_id[id].is_evil())
	_check(missing.is_empty(), "every good voter's vote parts are recorded (%d voters)" % voters.size())
	_check(res.has("prev_block") and res.has("prev_block_count"), "the result records the block as it stood before the vote")
	_check(not g.w.meeting.has("vote_parts"), "the per-vote scratch record is cleared after the tally")


## A synthetic tally: v voted no on t; v accepted the player's case against t today.
func _res(g, v, t, vp: Dictionary, block: String = "") -> Dictionary:
	v.dialogue_memory["accepted_cases"] = {t.id: {"day": g.w.day, "key": "test"}}
	return {"nominee": t.id, "by": "player", "yes": [], "no": [v.id], "count": 1, "threshold": 4, "outcome": "fails",
		"prev_block": block, "prev_block_count": 4 if block != "" else 0, "voter_parts": {v.id: vp}}


func _test_resistance() -> void:
	var g = _meeting_game(9503)
	var good: Array = g.w.living().filter(func(n): return not n.is_evil())
	var v = good[0]
	var t = good[1]
	var blk = good[2]
	var lines: Array = _fresh_lines(g.w, _res(g, v, t, {"parts": {"prefers_block": -0.4}, "margin": -0.2, "yes": false}, blk.id))
	_check(lines.size() == 1 and blk.name in str(lines[0].get("statement", "")), "a voter who'd sooner hang the one on the block says so")
	# Playtest 58715 (Michael, Dec 20): the same reason isn't given twice at one meeting. A second
	# ballot later in the same meeting, another voter with that same reason, keeps quiet.
	var again: Array = MindVote.vote_resistance_lines(g.w, _res(g, good[3], t, {"parts": {"prefers_block": -0.4}, "margin": -0.2, "yes": false}, blk.id))
	_check(again.is_empty(), "a second voter with the same reason at the same meeting keeps quiet")
	_check(str(g.w.meeting.get("said", {}).get("vote:vote_no_prefers_block", "")) == v.id, "the meeting remembers who gave it first")
	lines = _fresh_lines(g.w, _res(g, v, t, {"parts": {"martyr_reluctance": -0.5}, "margin": -0.6, "yes": false}))
	_check(lines.size() == 1 and "not ready to put a rope" in str(lines[0].get("statement", "")), "a role's own reluctance is voiced as reluctance")
	lines = _fresh_lines(g.w, _res(g, v, t, {"parts": {}, "margin": -0.1, "yes": false}))
	_check(lines.size() == 1 and "just not enough" in str(lines[0].get("statement", "")), "a near miss with no other reason is 'short of rope'")
	lines = _fresh_lines(g.w, _res(g, v, t, {"parts": {}, "margin": -1.5, "yes": false}))
	_check(lines.is_empty(), "a no that wasn't close and had no reason stays unexplained")
	var r: Dictionary = _res(g, v, t, {"parts": {"prefers_block": -0.4}, "margin": -0.2, "yes": false}, blk.id)
	v.dialogue_memory["accepted_cases"][t.id]["day"] = g.w.day - 1
	lines = _fresh_lines(g.w, r)
	_check(lines.is_empty(), "only a case accepted today counts")
	r = _res(g, v, t, {"parts": {"prefers_block": -0.4}, "margin": -0.2, "yes": false}, blk.id)
	v.silenced = true
	_check(_fresh_lines(g.w, r).is_empty(), "the silenced don't explain their vote")
	v.silenced = false
	# Cap: three who accepted and voted no; two speak.
	var many: Dictionary = {"nominee": t.id, "by": "player", "yes": [], "no": [], "count": 1, "threshold": 4, "outcome": "fails",
		"prev_block": "", "prev_block_count": 0, "voter_parts": {}}
	for n in good.slice(2, 5):
		n.dialogue_memory["accepted_cases"] = {t.id: {"day": g.w.day, "key": "test"}}
		many.no.append(n.id)
		many.voter_parts[n.id] = {"parts": {}, "margin": -0.1, "yes": false}
	# All three short of the rope: the first gives it, the second in its other wording, and no one
	# repeats either (playtest 58715; Michael, Dec 20 evening: second wordings approved).
	var alike: Array = _fresh_lines(g.w, many)
	_check(alike.size() == 2 and str(alike[0].get("statement", "")) != str(alike[1].get("statement", "")), "three voters with the same general reason: two give it, in two wordings")
	_check("wondering isn't hanging" in str(alike[1].get("statement", "")), "the second in the approved second wording (%s)" % str(alike[1].get("statement", "")) if alike.size() > 1 else "the second in the approved second wording")
	# Three reasons of their own (two alike): the cap still holds.
	many.voter_parts[good[3].id] = {"parts": {"martyr_reluctance": -0.5}, "margin": -0.6, "yes": false}
	many.voter_parts[good[4].id] = {"parts": {"martyr_reluctance": -0.5}, "margin": -0.6, "yes": false}
	_check(_fresh_lines(g.w, many).size() == Tuning.Meeting.MAX_VOTE_RESISTANCE_SPEAKERS, "at most %d voters explain themselves" % Tuning.Meeting.MAX_VOTE_RESISTANCE_SPEAKERS)
	# Evil: its good self would have voted yes; the no came from the override and is never voiced as such.
	var evil = g.w.living().filter(func(n): return n.is_evil())[0]
	lines = _fresh_lines(g.w, _res(g, evil, t, {"parts": {"suspicion": 0.7}, "margin": 0.3, "yes": true}, blk.id))
	_check(lines.size() == 1 and blk.name in str(lines[0].get("statement", "")), "an evil voter covering a no gives an ordinary townsperson's reason")


## The M2c follow-up: against the player's filed case, the defence goes after the card the
## case rests on. Here that's a night sighting the nominee's gift can't explain, so they
## give their account of that night before the town.
func _test_case_hinge() -> void:
	for case_backed in [true, false]:
		var g = _meeting_game(9601, 3)
		var good: Array = g.w.living().filter(func(n): return not n.is_evil())
		var d = good[0]
		var seer = good[1]
		d.role = "clerk"
		d.secret = {}
		d.secret_mod = ""
		# Really out that night, unexplained (a sighting of a night at home is a frame, which
		# gets the night account on any nomination: tools/test_framed_defence.gd).
		d.history[g.w.time_key(1, C.NIGHT)] = "night:" + d.home_block
		g.w.open_nomination("player", d.id)
		if case_backed:
			g.w.meeting["pending"]["case_card"] = 1
		var sighting: Dictionary = {"kind": "sighting", "subject": [d.id], "source": seer.id, "day": 1, "phase": C.NIGHT, "block": d.home_block,
			"text": "%s says they saw %s out on night 1." % [seer.name, d.name]}
		var df: Dictionary = MindDefence.defend_self(g.w, d, "player", [sighting])
		if case_backed:
			_check("dispute_night" in df.moves and d.dialogue_memory.get("night_accounts", {}).has("1"),
				"against a filed case resting on a night sighting, the nominee gives their account of that night (%s)" % ", ".join(PackedStringArray(df.moves)))
		else:
			_check(not ("dispute_night" in df.moves), "a raw nomination gets the ordinary defence (%s)" % ", ".join(PackedStringArray(df.moves)))


## Each case here is its own meeting: the town's once-a-meeting record of vote explanations
## (MindVote.VOTE_LINES_ONCE; Michael, Dec 20) starts empty for it.
func _fresh_lines(w, res: Dictionary) -> Array:
	w.meeting.erase("said")
	return MindVote.vote_resistance_lines(w, res)
