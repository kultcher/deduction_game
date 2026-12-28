## Asking for a Lookout on a suspect (BACKLOG "Vigil redesign: requests to watch a suspect";
## Michael, Nov 29). The Vigil sees only people leaving their homes, so "watch my block" no
## longer protects anyone. An NPC now asks the player to watch someone it suspects, to see if
## they go out. The player-facing name is "Lookout"; the code keeps "vigil".
##
## - **Who it names** (`suspect_for`): its strongest suspicion, at VIGIL_SUSPECT_MIN_SUSP or
##   more. Its suspicion is often wrong, so good NPCs point at good people as often as their
##   beliefs do. An Unrequited under the spell never names its beloved.
## - **Evil** asks at the same rate as good, but only with a safe target: never a block where
##   a teammate who walks at night lives (so never the Demon's block if the Demon walks), and
##   never a teammate (but the Demon may give up a walking one later in the game:
##   `may_give_up`). It asks only when its good self suspects a safe someone enough, as a
##   good NPC would; then the scapegoat first, else that suspect. No safe target, no ask.
## - **Three ways it comes up:** a free ask as a conversation opens (`ask`, a daily chance);
##   the fear trade ("watch {block} tonight and I'll tell you what I am"), which now names a
##   suspect's block; and the player's offer, where the NPC names a suspect or declines
##   (`offer_suspect`: a less confident NPC needs a stronger suspicion).
## - **Scripted asks** (the scripted case's `lookouts`, sim/scripted_case.gd, for the tutorial): {day, asker, suspect} makes
##   that ask come up for certain when the player talks to the asker that day.

const C = preload("res://sim/content.gd")
const Burdens = preload("res://sim/burdens.gd")
const Tuning = preload("res://sim/tuning.gd")
const EvilFrames = preload("res://sim/evil_frames.gd")

# Loaded lazily: mind.gd and evil.gd reach this module, so a preload would be a cycle.
static func _mind():
	return load("res://sim/mind.gd")

static func _evil():
	return load("res://sim/evil.gd")


## Does m go out at night (so a Lookout on their block would see them)?
static func walks(m) -> bool:
	return (C.is_demon(m.role) and not C.is_day_demon(m.role)) or C.ROLES[m.role].get("night_walk", false)


## Is a Lookout on this block safe for evil? No living evil who walks lives there (but
## `except`, a teammate the Demon means to give up).
static func block_safe_for_evil(w, block: String, except = null) -> bool:
	for m in w.evil_team():
		if m != except and m.alive and m.home_block == block and walks(m):
			return false
	return true


## The Demon may throw a walking teammate under the bus with a Lookout ask, later in the game
## (Michael, Nov 29): from VIGIL_SUSPECT_BUS_DAY (VIGIL_SUSPECT_BUS_DAY_SMALL in a town of
## seven or fewer), when its good self suspects them most, and only where no other walking
## evil lives on their block.
static func may_give_up(w, n, t) -> bool:
	if not C.is_demon(n.role) or t == n or not t.is_evil() or not walks(t):
		return false
	var bus_day: int = Tuning.Dialogue.VIGIL_SUSPECT_BUS_DAY_SMALL if w.npcs.size() <= 7 else Tuning.Dialogue.VIGIL_SUSPECT_BUS_DAY
	return int(w.day) >= bus_day and block_safe_for_evil(w, t.home_block, t)


## How suspicious n must be to name someone when the player offers (Michael, Nov 29): a less
## confident NPC needs more. Confidence at or above the middle uses VIGIL_SUSPECT_MIN_SUSP;
## below it, the threshold rises toward certainty in proportion.
static func offer_threshold(n) -> float:
	var conf: float = float(n.traits.get("confidence", 0.5))
	var base: float = Tuning.Dialogue.VIGIL_SUSPECT_MIN_SUSP
	return base + (1.0 - base) * maxf(0.0, 0.5 - conf)


## The suspicion n would act on for t: evil reads its good self's (the shadow), else the town's.
static func _level(w, n, t) -> float:
	if n.is_evil():
		var mind = n.shadow if n.shadow != null else null
		if mind != null:
			return _mind().susp(mind, t.id)
		return _evil().town_view(w, t)
	return _mind().susp(n, t.id)


## The one n suspects most (its cover mind's suspicion, for evil) among those it could name,
## at least min_susp, or null: suspect_for's pick before evil swaps in the scapegoat.
static func top_suspect(w, n, min_susp: float):
	var best = null
	var best_s: float = min_susp
	for t in w.living():
		if t == n:
			continue
		if n.is_evil() and not may_give_up(w, n, t) and (t.is_evil() or not block_safe_for_evil(w, t.home_block)):
			continue
		if Burdens.shields_beloved(n, t.id):
			continue
		# Nor someone a Martyr would die for: it doesn't ask the player to watch them (Argon on #913).
		if load("res://sim/martyr_declare.gd").spares(w, n, t.id):
			continue
		var s: float = _level(w, n, t)
		if s >= best_s and (best == null or s > _level(w, n, best)):
			best = t
			best_s = s
	return best


## Whom n would ask the player to watch, or null. min_susp: the threshold to use.
## Evil asks only when its good self would (its shadow suspects a safe someone this much), so
## asking isn't a tell; it then names the scapegoat if that's safe, else that suspect. (Five bot
## games before this: 6 of 8 askers were evil, since the scapegoat was always to hand.)
static func suspect_for(w, n, min_susp: float):
	var best = top_suspect(w, n, min_susp)
	# A teammate its good self suspects most is given up as it stands, not swapped for the scapegoat.
	if best != null and n.is_evil() and not best.is_evil():
		var sg_id: String = EvilFrames.push_target(w, false, n.id, true)  # never a teammate here, the Revenant frame included (Michael, Dec 18)
		if sg_id != "" and w.by_id.has(sg_id):
			var sg = w.by_id[sg_id]
			if sg.alive and sg != n and not sg.is_evil() and block_safe_for_evil(w, sg.home_block):
				return sg
	return best


## The reason it gives, when it has one it can cite to the player ("" otherwise). Evil gives one its
## bluff grounds, else its good self's (a blank would point at evil; Beadle's review, Dec 28).
static func why_for(w, n, t) -> String:
	if n.is_evil():
		var lie: String = _evil().bluff_reason_deterministic(w, n, t)
		return load("res://sim/mind_meeting.gd")._spoken(w, n, t, lie, "player", lie, false)   # nobody good carelessly leaves one out here (Beadle's review, Dec 28)
	var why: String = _mind().citable_reason(w, n, t.id, "player")
	if why.begins_with("my own") and load("res://sim/safety_lie.gd").hidden(n):
		return ""  # citing it would give away a gift they haven't claimed
	return load("res://sim/mind_meeting.gd")._spoken(w, n, t, why, "player")


## The ask line: "I don't trust {name}. Would you keep watch on {block} tonight?" Answering
## the player's offer (offered), its own line: "Since you ask: {name}. Watch {block} tonight."
static func ask_line(w, n, t, why: String, offered: bool = false) -> Dictionary:
	var blk: String = C.block_name(t.home_block)
	var reason: String = ("; %s" % why.trim_suffix(".")) if why != "" else ""
	if offered:
		var ofb: String = "Since you ask: %s%s. Keep watch on %s tonight, and see if they go out." % [t.name, reason, blk]
		return _mind().say_voiced(n, "lookout_offer_suspect", ofb, {"name": t.name, "block": blk, "why": why})
	var fb: String = "I don't trust %s%s. Would you keep watch on %s tonight, and see if they go out?" % [t.name, reason, blk]
	return _mind().say_voiced(n, "request_vigil_suspect", fb, {"name": t.name, "block": blk, "why": why})


## A scripted ask for n today at `timing` ("start" or "end"), or "" (the scripted case's
## "lookouts": [{day, asker, suspect, when?}]).
static func scripted_suspect(w, n, timing: String = "") -> String:
	for s in w.scripted.get("lookouts", []):
		if int(s.get("day", -1)) == int(w.day) and str(s.get("asker", "")) == n.id:
			if timing != "" and str(s.get("when", "start")) != timing:
				continue
			var sid: String = str(s.get("suspect", ""))
			if w.by_id.has(sid) and w.by_id[sid].alive:
				return sid
	return ""


static func _request(w, n, t, source: String) -> Dictionary:
	var why: String = why_for(w, n, t)
	var is_lie: bool = false
	if n.is_evil() and not t.is_evil():
		var shadow_top = top_suspect(w, n, Tuning.Dialogue.VIGIL_SUSPECT_MIN_SUSP)
		var swapped: bool = shadow_top != null and shadow_top != t
		var made_up: String = _evil().bluff_reason_deterministic(w, n, t)
		is_lie = swapped or made_up != ""
		if is_lie:
			var lie_why: String = "swapped its real suspect (%s) for scapegoat %s%s" % [shadow_top.name, t.name, ("; cited fabricated reason: %s" % made_up) if made_up != "" else ""] if swapped else "cited fabricated reason (%s) to frame %s" % [made_up, t.name]
			w.dlog.think(n.id, "lie", "Lookout ask on %s (%s): %s." % [t.name, source, lie_why],
				{"lie": true, "why": lie_why, "suspect": t.id, "source": source})
	var ask_data: Dictionary = {"suspect": t.id, "block": t.home_block, "source": source, "why": why}
	if is_lie:
		ask_data["lie"] = true
	w.dlog.think(n.id, "lookout_ask", "Asks the Demonologist to keep a Lookout on %s (%s)." % [t.name, source], ask_data)
	return {"kind": "lookout", "npc": n.id, "what": "vigil", "suspect": t.id, "block": t.home_block,
		"line": ask_line(w, n, t, why, source == "offered"),
		"decline": {"lines": [_mind().say_voiced(n, "lookout_declined", "As you like. Keep an eye on them all the same.")], "facts": []}}


## The free ask as a conversation opens (or closes when scripted with `when = "end"`), or {}.
## One request a day per NPC; it needs the same trust as the fear trade. A fixed daily sample
## (no game RNG), so it never moves the dice.
static func ask(w, n, timing: String = "start") -> Dictionary:
	if n.silenced or not n.alive:
		return {}
	var sid: String = scripted_suspect(w, n, timing)
	if sid != "":
		if int(n.dialogue_memory.get("lookout_day", -1)) == int(w.day):
			return {}
		n.dialogue_memory["lookout_day"] = w.day
		return _request(w, n, w.by_id[sid], "scripted")
	if timing != "start":
		return {}
	if w.scripted.has("lookouts"):
		return {}  # a scripted case with lookout asks has only those (the tutorial)
	# One request a day. A Lookout ask has its own record, not request_day: it offers no gift in
	# trade, so it mustn't hold back their public claim as a disclosure deal would (Codex, #662).
	if n.request_day == w.day or int(n.dialogue_memory.get("lookout_day", -1)) == w.day or n.trust < Tuning.Dialogue.PROTECTION_REQ_MIN_TRUST:
		return {}
	var t = suspect_for(w, n, Tuning.Dialogue.VIGIL_SUSPECT_MIN_SUSP)
	if t == null:
		return {}
	var draw: float = load("res://sim/mind_dialogue.gd")._day_roll(n.id, w.day, 0x100C)
	var p: float = Tuning.Dialogue.VIGIL_SUSPECT_ASK_CHANCE
	w.observe_decision(n, "lookout_ask", draw < p, {"mechanism": "fixed daily sample (not a fresh RNG draw)",
		"inputs": {"trust": n.trust, "suspect": t.id}, "probability": p, "draw": draw, "threshold": p, "comparison": "<"}, t.id)
	if draw >= p:
		return {}
	n.dialogue_memory["lookout_day"] = w.day
	return _request(w, n, t, "hunch")


## The player offers a Lookout: whom n names, as a request to agree to, or {} (it declines).
static func offer_suspect(w, n) -> Dictionary:
	var sid: String = scripted_suspect(w, n)
	var t = w.by_id[sid] if sid != "" else suspect_for(w, n, offer_threshold(n))
	w.dlog.decision(n.id, "lookout_offer", "outcome", t != null, {"threshold": snappedf(offer_threshold(n), 0.01),
		"confidence": n.traits.get("confidence", 0.5), "suspect": t.id if t != null else ""})
	if t == null:
		return {}
	return _request(w, n, t, "offered")
