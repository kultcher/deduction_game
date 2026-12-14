## One listener's vote on a nominee right now, as a dry run, with every part (narrowing and
## agency plan, step 1 · I3; Michael, Dec 14). For probes and the forked-meeting comparison: what
## would this voter do, and which term decides it, before and after a case or a night.
##
## The same evaluation as a real vote (MindVote._vote_impl). For an evil voter, `yes` is its real
## (evil) choice and `margin` / `parts` are its good self's, from the shadow evaluation the vote
## runs (null when it ran none, e.g. a vote on the Demon). The world's random stream, the meeting
## and the log are restored, as MindVote.dry_margin does.
##
## NOT drift-free in a game that goes on: as in dry_margin and would_vote, the vote first runs
## `reconsider`, which may re-weigh the voter's ledger entries, set `trust_at_reconsider` and
## refresh its beliefs. Safe at the end of a game, on a run that stops after the call, or where
## the real vote follows at once; anything else needs a copy of the world or a no-refresh path.
extends RefCounted

const MindVote = preload("res://sim/mind_vote.gd")

## By id, for callers that hold ids (Herald's I4 probe).
static func evaluate_id(w, voter_id: String, nominee: String, nominator: String = "", player_yes = null) -> Dictionary:
	return evaluate(w, w.by_id.get(voter_id), nominee, nominator, player_yes)

## {yes, margin, parts, evil[, early]} for living voter `v` on `nominee` (`early`: decided before
## any scoring, margin null); `player_yes` declares the player's
## vote (null: undeclared, as in dry_margin). {} for a dead voter or the nominee.
static func evaluate(w, v, nominee: String, nominator: String = "", player_yes = null) -> Dictionary:
	if v == null or not v.alive or v.id == nominee:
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
	# No stale entry from an earlier vote: a decision made before the scoring (a Martyr holding
	# its declaration, a vote on oneself) writes no parts (Codex on #1031).
	w.meeting["vote_parts"].erase(v.id)
	var cast: bool = MindVote._vote_impl(w, v, nominee, nominator, player_yes == true, "", 0, 0)
	var vp: Dictionary = w.meeting.get("vote_parts", {}).get(v.id, {}).duplicate(true)
	var evil: bool = v.is_evil()
	w.rng.state = rng_state
	w.meeting = meeting_was
	w.dlog.entries.resize(log_size)
	w.dlog._seq = log_seq
	w.dlog.detailed = was_detailed
	w.dlog.live_feed = was_feed
	w.dlog.echo = was_echo
	if evil:
		return {"yes": cast, "margin": float(vp["margin"]) if vp.has("margin") else null, "parts": vp.get("parts", {}), "evil": true}
	if vp.is_empty():
		# Decided before any scoring (a Martyr keeping its declaration open): a real ballot, no margin.
		return {"yes": cast, "margin": null, "parts": {}, "evil": false, "early": true}
	return {"yes": bool(vp.get("yes", false)), "margin": float(vp.get("margin", 0.0)), "parts": vp.get("parts", {}), "evil": false}
