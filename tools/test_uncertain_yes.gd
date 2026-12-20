## Uncertain yes votes (Michael, Dec 18). After a tally, a yes only just over the line (within
## Tuning.Meeting.VOTE_RESISTANCE_CLOSE_MARGIN, the closeness the reluctant friend's yes uses) is
## voiced, once a ballot at most:
##   - the swing voter's "I voted to hang X: reason." becomes "…, though only just: reason."
##     (vote_yes_swing_close) when they were that close;
##   - otherwise, with no yes explained, the closest such yes says "Aye, though it was a close
##     thing for me." (vote_yes_close).
## A friend's reluctant yes counts as the one hedge. An evil voter hedges as its good self would:
## its parts are its good self's.
extends SceneTree
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const MindVote = preload("res://sim/mind_vote.gd")
const Dialogue = preload("res://sim/dialogue.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var close: float = Tuning.Meeting.VOTE_RESISTANCE_CLOSE_MARGIN * 0.5
	var far: float = Tuning.Meeting.VOTE_RESISTANCE_CLOSE_MARGIN * 3.0
	check(MindVote._close_yes({"margin": close}), "a yes inside the closeness margin is close")
	check(not MindVote._close_yes({"margin": far}), "a comfortable yes is not")
	check(not MindVote._close_yes({"margin": -close}), "a no is not a close yes")
	check(not MindVote._close_yes({}), "nor a vote with no record of how it was weighed")

	# A deal with a nominee, two good voters who aren't the nominee's friends, and an evil voter
	# (setup-only search). The ballot below is built by hand: the closeness rule is under test,
	# not how a real vote reaches these margins.
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		for t in g.w.living():
			if t.is_evil():
				continue
			var goods: Array = g.w.living_good().filter(func(v): return v != t and not (t.id in v.friends))
			var evils: Array = g.w.living().filter(func(v): return v.is_evil() and not (t.id in v.friends))
			if goods.size() >= 2 and not evils.is_empty():
				return {"t": t, "a": goods[0], "b": goods[1], "e": evils[0]}
		return {}, 10)
	check(not found.is_empty(), "found a deal")
	if found.is_empty():
		_finish()
		return
	var w = found.g.w
	var t = found.t
	var a = found.a
	var b = found.b
	var e = found.e
	# A count far from what was needed, so no swing voter is picked.
	var res := {"nominee": t.id, "by": "player", "yes": [a.id, b.id], "no": [], "count": 9, "threshold": 4,
		"prev_block": "", "prev_block_count": 0, "outcome": "on_block",
		"voter_parts": {a.id: {"margin": far, "yes": true, "parts": {}}, b.id: {"margin": close, "yes": true, "parts": {}}}}
	var lines: Array = _fresh_lines(w, res)
	var want: String = Dialogue.voice_line(b.id, "vote_yes_close", "Aye, though it was a close thing for me.", {"nominee": t.name})
	check(lines.size() == 1 and lines[0].speaker == b.id and want.substr(0, 10) in str(lines[0].text), "the yes only just over the line says it was close (%s)" % str(lines))

	# Michael, Dec 20 evening: a second close yes at the same meeting says it in the second wording,
	# and a third keeps quiet (the record carries over from the call above: the same meeting).
	var second: Array = MindVote.vote_resistance_lines(w, res)
	check(second.size() == 1 and str(second[0].get("statement", "")) == "Aye, though I wavered.", "a second close yes at the meeting: \"Aye, though I wavered.\" (%s)" % str(second))
	check(MindVote.vote_resistance_lines(w, res).is_empty(), "a third keeps quiet")
	# Playtest 58715 (Michael, Dec 20): no "Aye! Just about." after a vote that failed.
	res.outcome = "fails"
	check(_fresh_lines(w, res).is_empty(), "a close yes isn't voiced when the vote failed")
	res.outcome = "on_block"

	# Nobody close: nothing is said.
	res.voter_parts[b.id].margin = far
	check(_fresh_lines(w, res).is_empty(), "with every yes comfortable, no yes speaks")

	# The closest of two close voters speaks, and only one.
	res.voter_parts[a.id].margin = close
	res.voter_parts[b.id].margin = close * 0.5
	lines = _fresh_lines(w, res)
	check(lines.size() == 1 and lines[0].speaker == b.id, "of two close yeses, only the closest speaks")

	# An evil voter only just over the line, by its good self's weighing, hedges like anyone.
	res.yes = [e.id]
	res.voter_parts = {e.id: {"margin": close, "yes": true, "parts": {}}}
	lines = _fresh_lines(w, res)
	check(lines.size() == 1 and lines[0].speaker == e.id, "an evil voter close by its good self's weighing hedges as its cover would")

	# The nominator and the nominee never hedge.
	res.yes = [a.id]
	res.by = a.id
	res.voter_parts = {a.id: {"margin": close, "yes": true, "parts": {}}}
	check(_fresh_lines(w, res).is_empty(), "the nominator doesn't hedge their own nomination")

	# A friend's reluctant yes is the ballot's one hedge.
	res.by = "player"
	var friend_ids: Array = t.friends.filter(func(fid): return w.by_id.has(fid) and w.by_id[fid].alive and not w.by_id[fid].is_evil() and fid != t.id)
	if not friend_ids.is_empty():
		var f = w.by_id[friend_ids[0]]
		res.yes = [f.id, b.id]
		res.voter_parts = {f.id: {"margin": close, "yes": true, "parts": {}}, b.id: {"margin": close * 0.5, "yes": true, "parts": {}}}
		lines = _fresh_lines(w, res)
		check(lines.size() == 1 and lines[0].speaker == f.id, "a friend's reluctant yes is the one hedge; no second close yes speaks")
	else:
		print("SKIP the friend case: this deal's nominee has no living good friend")
	_finish()

func _finish() -> void:
	print("\n%d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## Each case here is its own meeting: the town's once-a-meeting record of vote explanations
## (MindVote.VOTE_LINES_ONCE; Michael, Dec 20) starts empty for it.
func _fresh_lines(w, res: Dictionary) -> Array:
	w.meeting.erase("said")
	return MindVote.vote_resistance_lines(w, res)
