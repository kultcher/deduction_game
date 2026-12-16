## One listener's vote on a nominee right now, as a dry run, with every part (narrowing and
## agency plan, step 1 · I3; Michael, Dec 14). For probes and the forked-meeting comparison: what
## would this voter do, and which term decides it, before and after a case or a night.
##
## A thin wrapper over MindVote.dry_vote, which skips the belief refresh a real vote runs first,
## so the voter, the world's random stream, the log and the meeting are left as they were and a
## probe can call it mid-game without drift. An evil voter's `yes` is its evil strategy's choice
## without the shadow override (margin null).
extends RefCounted

const MindVote = preload("res://sim/mind_vote.gd")

## By id, for callers that hold ids (Herald's I4 probe).
static func evaluate_id(w, voter_id: String, nominee: String, nominator: String = "", player_yes = null) -> Dictionary:
	return evaluate(w, w.by_id.get(voter_id), nominee, nominator, player_yes)

## {yes, margin, parts, evil[, early]}; see MindVote.dry_vote. {} for a dead voter or the nominee.
static func evaluate(w, v, nominee: String, nominator: String = "", player_yes = null) -> Dictionary:
	return MindVote.dry_vote(w, v, nominee, nominator, player_yes)
