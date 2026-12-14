## One listener's vote on a nominee right now, as a dry run, with every part (narrowing and
## agency plan, step 1 · I3; Michael, Dec 14). For probes and the forked-meeting comparison: what
## would this voter do, and which term decides it, before and after a case or a night.
##
## The same evaluation as a real vote (MindVote._vote_impl), for good voters only (an evil
## voter's good self runs in its shadow and isn't covered). The world's random stream, the
## meeting and the log are restored, as MindVote.dry_margin does. One side effect is kept, as in dry_margin and
## would_vote: the voter's beliefs refresh first (`reconsider`), as they would at a real meeting.
extends RefCounted

const MindVote = preload("res://sim/mind_vote.gd")

## {yes, margin, parts} for good voter `v` on `nominee`; `player_yes` declares the player's vote
## (null: undeclared, as in dry_margin). {} for an evil or dead voter, or the nominee.
static func evaluate(w, v, nominee: String, nominator: String = "", player_yes = null) -> Dictionary:
	if v == null or not v.alive or v.is_evil() or v.id == nominee:
		return {}
	var rng_state = w.rng.state
	var meeting_was: Dictionary = w.meeting.duplicate(true)
	var log_size: int = w.dlog.entries.size()
	var log_seq = w.dlog._seq
	var was_detailed: bool = w.dlog.detailed
	var was_feed = w.dlog.live_feed
	var was_echo: bool = w.dlog.echo
	w.dlog.detailed = false
	w.dlog.live_feed = null
	w.dlog.echo = false
	for k in ["block", "block_count", "vote_parts"]:
		if not w.meeting.has(k):
			w.meeting[k] = "" if k == "block" else (0 if k == "block_count" else {})
	if player_yes == false:
		w.meeting["player_votes_no"] = true
	MindVote._vote_impl(w, v, nominee, nominator, player_yes == true, "", 0, 0)
	var vp: Dictionary = w.meeting.get("vote_parts", {}).get(v.id, {}).duplicate(true)
	w.rng.state = rng_state
	w.meeting = meeting_was
	w.dlog.entries.resize(log_size)
	w.dlog._seq = log_seq
	w.dlog.detailed = was_detailed
	w.dlog.live_feed = was_feed
	w.dlog.echo = was_echo
	if vp.is_empty():
		return {}
	return {"yes": bool(vp.get("yes", false)), "margin": float(vp.get("margin", 0.0)), "parts": vp.get("parts", {})}
