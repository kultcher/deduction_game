## Tactical voting, a TEST (docs/design/voting.md, step 2; Michael, Dec 24: "test it", not approved to merge). Someone who would
## vote to hang the nominee, but would much rather hang somebody not yet nominated today, takes their hand down once there are
## votes enough without theirs. Insight sets how big a gap makes them do it.
##   on: TACTICAL_VOTES=1 in the environment, so the same games run with and without it.
extends RefCounted

const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")

## How far more someone must suspect the other, by Insight (Michael, Dec 23: about 5 points for the sharp, 10 for the
## average, 20 or more for the dull).
const GAP_DULL = 0.20
const GAP_AVERAGE = 0.10
const GAP_SHARP = 0.05

static var on: bool = OS.get_environment("TACTICAL_VOTES") == "1"

static func _mind():
	return load("res://sim/mind.gd")

static func gap_needed(v) -> float:
	var i: float = clampf(_mind().trait_of(v, "insight"), 0.0, 1.0)
	return lerpf(GAP_DULL, GAP_AVERAGE, i * 2.0) if i < 0.5 else lerpf(GAP_AVERAGE, GAP_SHARP, (i - 0.5) * 2.0)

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

## The early hands that are safe to count on: a tactical voter never raises one.
static func safe_hands(w, nominee: String, by: String) -> Array:
	return load("res://sim/mind_vote.gd").early_hands(w).filter(func(id): return id == by or rather(w, w.by_id[id], nominee, by).is_empty())

## `v` was going to vote yes: {"suspect", "gap", "drops"}, or {} when it isn't voting tactically. `counted`: votes already cast,
## the player's too. `ahead`: the safe hands still to be counted.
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

static func has_accused(w, v, suspect: String) -> bool:
	return w.public_log.any(func(e): return str(e.get("kind", "")) == "accusation" and str(e.get("by", "")) == v.id and suspect in e.get("subjects", []))

## What the tactical voters say, in the lines Michael approved (Dec 23), within the bubbles' limit: whoever dropped out first, then
## one who voted yes only to put somebody on the block. Naming the suspect is an accusation the town hears.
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
				w.public_event("accusation", [suspect], v.id)
		else:
			out.append(_mind().say_voiced(v, "vote_drop", "There are votes enough already. There's another I'd sooner see up there.", {}))
	if out.size() < room and str(res.outcome) == "on_block":
		for id in res.get("filled", {}):
			if not w.by_id[id].silenced:
				out.append(_mind().say_voiced(w.by_id[id], "vote_fill", "It's not %s I'd choose, but somebody must answer for this today." % nominee, {"nominee": nominee}))
				break
	return out
