## Who raises a hand before the count and who wavers at it (Michael, Dec 23; docs/design/voting.md,
## step 1): MindVote.early_hands and MindVote.wafflers, which the meeting screen reads.
##   - an early hand always ends in a yes, whichever way the player votes, evil's too;
##   - the nominator's is first, and nobody is up on their own hanging;
##   - asking leaves no trace on the world or on anyone's mind, and gives the same answer twice;
##   - at most two waver, near their bar, never the nominator;
##   - the tutorial's scripted votes: nobody up who then votes no, and nobody wavers.
## The games are a fixed cohort of real ones (SEEDS), each played twice so that every nomination up
## to the first difference is voted both ways.
##   godot --headless --path . --script res://tools/test_early_hands.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const MindVote = preload("res://sim/mind_vote.gd")
const TutorialCase = preload("res://sim/tutorial_case.gd")
const Tuning = preload("res://sim/tuning.gd")

const SEEDS = [100000, 100001, 100002]
const LAST_DAY = 3

var checks = 0
var fails = 0
var votes = 0
var hands = 0
var evil_hands = 0
var wavered = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _init() -> void:
	for sd in SEEDS:
		for parity in [0, 1]:
			var g = Game.new()
			g.detailed_logging = false
			g.new_case(sd, 7)
			_play(g, "seed %d%s" % [sd, "b" if parity else "a"], parity)
	check(votes >= 6 and hands >= 6, "the games hold enough votes (%d) and early hands (%d, %d of them evil's)" % [votes, hands, evil_hands])
	check(wavered > 0, "and someone who wavers (%d)" % wavered)
	_tutorial()
	print("Early hands: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _play(g, label: String, parity: int, last_day: int = LAST_DAY) -> void:
	var guard := 0
	var n := 0
	while g.state != "over" and g.w.day <= last_day and guard < 400:
		guard += 1
		match g.state:
			"approach": g.command("decline")
			"day": g.command("wait")
			"meeting": g.command("done" if g.town_quiet else "wait")
			"talk": g.command("bye")
			"nomination":
				if not g.w.meeting.pending.get("proceeded", false):
					g.command("hear")
				else:
					n += 1
					_vote(g, "%s, day %d, vote %d" % [label, g.w.day, n], (n + parity) % 2 == 0)
			"night": g.command("sleep")
			_: break

func _vote(g, label: String, player_yes: bool) -> void:
	var w = g.w
	var pending: Dictionary = w.meeting.pending
	var by: String = str(pending.by)
	var nominee: String = str(pending.nominee)
	var before: String = _state(w)
	var early: Array = MindVote.early_hands(w)
	check(_state(w) == before and is_same(w.meeting.pending, pending), "%s: asking leaves no trace" % label)
	check(MindVote.early_hands(w) == early, "%s: and gives the same answer twice" % label)
	var results: Array = w.meeting.results
	g.command("vote yes" if player_yes else "vote no")
	var res: Dictionary = results[-1]
	votes += 1
	hands += early.size()
	evil_hands += early.filter(func(id): return w.by_id[id].is_evil()).size()
	check(early.all(func(id): return id in res.yes), "%s: every early hand votes yes, the player voting %s (%s of %s)" % [label, "yes" if player_yes else "no", early, res.yes])
	check(not (nominee in early) and (not (by in early) or early[0] == by), "%s: the nominator's is first, and the nominee's never up" % label)
	var waver: Dictionary = MindVote.wafflers(w, res)
	wavered += waver.size()
	check(waver.size() <= Tuning.Meeting.WAFFLERS_MAX and not waver.has(by) and not waver.has(nominee) \
		and waver.keys().all(func(id): return absf(float(res.voter_parts[id].margin)) < Tuning.Meeting.WAFFLE_MARGIN and waver[id] >= 0.0 and waver[id] <= 1.0),
		"%s: at most two waver, near their bar, never the nominator (%s)" % [label, waver])

## Everything asking could disturb: the draws, the meeting, evil's plan, the log and each mind.
func _state(w) -> String:
	var out: Array = [w.rng.state, var_to_str(w.meeting), var_to_str(w.evil_plan), w.dlog.entries.size(), w.dlog._seq,
		w.shadow_log.entries.size(), w.pending_beliefs.size(), w.decision_draw_override.is_valid()]
	for n in w.npcs:
		for m in [n, n.shadow]:
			if m != null:
				out.append(var_to_str([m.suspicion, m.ledger, m.npc_trust, m.trust, m.trust_at_reconsider, m.pressure,
					m.dialogue_memory, m.workshop_state, m.believed_roles, m.resentments, m.intel]))
				if m.shadow_rng != null:
					out.append(m.shadow_rng.state)
	return str(out.map(func(x): return hash(x)))

## The tutorial's votes are scripted: the hands follow the script, whichever way the player votes.
func _tutorial() -> void:
	var votes_was: int = votes
	var hands_was: int = hands
	var wavered_was: int = wavered
	for parity in [0, 1]:
		var g = Game.new()
		g.detailed_logging = false
		g.new_case(TutorialCase.SEED, 7, TutorialCase.case_script(), TutorialCase.scripted())
		_play(g, "tutorial%s" % ["b" if parity else "a"], parity, 2)   # the third day's votes are the town's own
	check(votes - votes_was >= 2, "the tutorial holds its scripted votes (%d, %d early hands)" % [votes - votes_was, hands - hands_was])
	check(wavered == wavered_was, "and nobody wavers in one")
