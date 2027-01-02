## Voting tactically (docs/design/voting.md, section 6; approved to build by Michael, Jan 1, for how a vote feels): someone who'd vote to hang the nominee, but
## would much rather hang somebody not yet nominated today, takes their hand down once there are votes enough without theirs. Short of enough, they vote yes, to
## put somebody on the block. Insight sets how big a gap makes them do it.
##   - "Enough" puts the nominee on the block, past whoever is there. They count votes already cast and the raised hands still to come. Nobody who might
##     drop out raises a hand early (MindVote.early_hands). Now and then somebody with a hand up thinks again as the count reaches them. If that leaves the
##     nominee short, whoever dropped out puts theirs back up, so dropping out never saves the nominee (put_back; Codex on #1810).
##   - The nominator never drops out, nor anyone once nobody is left who could nominate the one they'd rather hang.
##   - A scripted vote (the tutorial) has none of it.
extends RefCounted

const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
const Tuning = preload("res://sim/tuning.gd")

static func _mind():
	return load("res://sim/mind.gd")

## How far more `v` must suspect the other (Michael, Dec 23: about 5 points for the sharp, 10 for the average, 20 for the dull).
static func gap_needed(v) -> float:
	var i: float = clampf(_mind().trait_of(v, "insight"), 0.0, 1.0)
	var T = Tuning.Meeting
	return lerpf(T.TACTICAL_GAP_DULL, T.TACTICAL_GAP_AVERAGE, i * 2.0) if i < 0.5 else lerpf(T.TACTICAL_GAP_AVERAGE, T.TACTICAL_GAP_SHARP, (i - 0.5) * 2.0)

## Whom `v` would much rather hang and could still see nominated today, or "". Evil goes by its good self's suspicion, as its
## manner should (note, section 9), but not to save a hand for one of its own.
static func rather(w, v, nominee: String, by: String) -> Dictionary:
	if v.id == by or v.id == nominee:
		return {}
	var mind = v.shadow if v.is_evil() else v
	if mind == null:
		return {}
	var top: String = ""
	var top_s: float = -1.0
	for x in w.living():
		if x.id == v.id:
			continue
		var s: float = _mind().susp(mind, x.id)
		if s > top_s or (s == top_s and x.id < top):
			top_s = s
			top = x.id
	if top == "" or top == nominee or top in w.meeting.get("nominated", []):
		return {}
	var gap: float = top_s - _mind().susp(mind, nominee)
	if gap < gap_needed(v) or (v.is_evil() and Evil.is_teammate(w, v, top)):
		return {}
	# Somebody has to be left who could nominate them today.
	var used: Array = w.meeting.get("nominators", [])
	if "player" in used and not w.living().any(func(x): return x.id != top and not x.silenced and not (x.id in used)):
		return {}
	return {"suspect": top, "gap": gap}

## `v` was going to vote yes: {"suspect", "gap", "drops"}, or {} when it isn't voting tactically. `counted`: votes already cast,
## the player's too. `ahead`: the raised hands still to be counted.
static func weigh(w, v, nominee: String, by: String, counted: int, ahead: int) -> Dictionary:
	var r: Dictionary = rather(w, v, nominee, by)
	if r.is_empty():
		return {}
	var enough: int = maxi(w.vote_threshold(), int(w.meeting.get("block_count", 0)) + 1)
	r["drops"] = counted + ahead >= enough
	# Evil keeps its hand up where its plan needs the vote: with one of its own on the block.
	var block: String = str(w.meeting.get("block", ""))
	if v.is_evil() and w.by_id.has(block) and w.by_id[block].is_evil():
		r["drops"] = false
	r["enough"] = enough
	r["counted"] = counted
	r["ahead"] = ahead
	return r

## The count is over. While it's short of what someone who dropped out was sure of, they put their hand back up, the last to drop first. Moves them from `no` to
## `yes` and out of `dropped`, and returns who did. `player`: the player's vote, 1 or 0.
static func put_back(yes: Array, no: Array, dropped: Dictionary, player: int) -> Array:
	var back: Array = []
	var ids: Array = dropped.keys()
	ids.reverse()
	for id in ids:
		if yes.size() + player < int(dropped[id].enough):
			no.erase(id)
			yes.append(id)
			dropped.erase(id)
			back.append(id)
	return back

static func has_accused(w, v, suspect: String) -> bool:
	return w.public_log.any(func(e): return str(e.get("kind", "")) == "accusation" and str(e.get("by", "")) == v.id and suspect in e.get("subjects", []))

## Naming them is an accusation the town hears and weighs like any other (note, section 11; Codex on #1810).
static func _accuses(w, v, suspect: String) -> void:
	w.public_event("accusation", [suspect], v.id)
	w.meeting.get_or_add("accusations", []).append({"by": v.id, "target": suspect})
	load("res://sim/mind_support.gd")._stance_against(w, v, w.by_id[suspect])
	Evil.note_said(w, v, suspect, "against")

## What the tactical voters say, in the lines Michael approved (Dec 23), within the bubbles' limit (`room`): whoever dropped out first, since they may have told the
## Demonologist they'd vote to hang; then one who voted yes only to put somebody on the block. Naming the suspect is an accusation the town hears, so only someone who
## has already accused them in public does.
static func lines(w, res: Dictionary, room: int) -> Array:
	var out: Array = []
	var nominee: String = w.by_id[str(res.nominee)].name
	for id in res.get("dropped", {}):
		if out.size() >= room:
			return out
		var v = w.by_id[id]
		if v.silenced:
			continue
		var suspect: String = str(res.dropped[id].suspect)
		if has_accused(w, v, suspect):
			out.append(_mind().say_voiced(v, "vote_drop_named", "That's enough for %s without me. I'm saving my hand for %s." % [nominee, w.by_id[suspect].name], {"nominee": nominee, "suspect": w.by_id[suspect].name}))
			if not load("res://sim/mind_meeting.gd").already_accused(w, v, suspect):
				_accuses(w, v, suspect)
		else:
			out.append(_mind().say_voiced(v, "vote_drop", "There are votes enough already. There's another I'd sooner see up there.", {}))
	if out.size() < room and str(res.outcome) == "on_block":
		for id in res.get("filled", {}):
			if not w.by_id[id].silenced:
				out.append(_mind().say_voiced(w.by_id[id], "vote_fill", "It's not %s I'd choose, but somebody must answer for this today." % nominee, {"nominee": nominee}))
				break
	return out
