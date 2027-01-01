## "You never left your house" (Michael, Dec 24). Someone at home may have noticed a neighbour go in for the night and not
## come out again (World's NIGHT_NEIGHBOUR_ALIBI_CHANCE). When that neighbour later says they were out that night, for any
## reason, they can say so: to the claimant's face before the town, or to the player in private when asked about them.
## The glimpse is only ever had of someone who really stayed in, so an honest neighbour never says it falsely. Evil never says it
## of its own side: a Minion's made-up alibi for its Demon (Evil.alibi_lies) isn't used here. An evil witness can say it, truly, of
## someone good; and now and then it makes it up, to frame them (framer, below). What they say is heard as any neighbour's "they stayed in" is.
extends RefCounted

const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
const Tuning = preload("res://sim/tuning.gd")

static func _mind():
	return load("res://sim/mind.gd")

static func _meeting():
	return load("res://sim/mind_meeting.gd")

## Whether staying in on night `nd` is no answer to "are they the Demon?", because no Demon this could be walks that night: the night before the Demonologist came,
## which only one that silences uses, or any night of a Hexer's, which works by day. Seen going in then, someone is still a person who went in, and can be told of
## when asked what was seen; it just isn't a reason to trust them (Lantern, Jan 1; playtest 79944: Odette's "for once I've a reason" for Greta, the Demon).
static func clears_nobody(w, nd: int) -> bool:
	var left: Array = C.demons_left({"script_demons": w.case_script.demons,
		"timeline": {"events": w.public_log.filter(func(e): return str(e.get("kind", "")) == "silenced")}})
	if nd <= 0:
		return not left.any(func(d): return C.is_delayed_demon(str(d)))
	return not left.is_empty() and left.all(func(d): return C.is_day_demon(str(d)))

## The night `who` says it was out, in this fact of its own, or -1: a watch, a guard, a duty, an errand owned up to or a
## bare "I was out", or a reading that a walking gift only has from being out there.
static func night_claimed(who, f: Dictionary) -> int:
	var nd: int = int(f.get("day", -1))
	if nd < 0 or str(f.get("source", "")) != who.id:
		return -1
	match str(f.get("kind", "")):
		"sighting", "secret":
			return nd if int(f.get("phase", -1)) == C.NIGHT and who.id in f.get("subject", []) and str(f.get("block", "")) != "" else -1
		"alibi":
			return nd if int(f.get("phase", -1)) == C.NIGHT and who.id in f.get("subject", []) and not bool(f.get("home", true)) else -1
		"info":
			var walks: bool = bool(C.ROLES.get(str(f.get("role", "")), {}).get("night_walk", false))
			return nd if walks and not f.has("phase") and str(who.claimed_role) == str(f.role) else -1
	return -1

## What `l` noticed of `who` going in on night `nd`, if it may speak of it, else {}. Not against its own account of that
## night, which may have it out itself, nor of an Unrequited's beloved (MindMeeting._public_sighting_allowed).
static func noticed(w, l, who, nd: int) -> Dictionary:
	if l == who or not l.alive or (l.is_evil() and Evil.is_teammate(w, l, who.id)):
		return {}
	if l.is_evil() and (Evil.bluff_forbids_window(str(l.claimed_role), nd) or Evil.bluff_forbids_window(str(w.evil_plan.get("bluffs", {}).get(l.id, "")), nd)):
		return {}  # its own story has it out that night, or blind at its window (Bailiff's review of #1437)
	for b in l.beliefs:
		if str(b.get("kind", "")) == "stayed_in" and str(b.get("who", "")) == who.id and int(b.get("day", -1)) == nd and int(b.get("phase", -1)) == C.NIGHT and not b.get("fake", false):
			return b if _meeting()._public_sighting_allowed(w, l, b) else {}
	return {}

## `who` has told the town this: every night it said it was out is kept, and for each one not yet answered the neighbour who
## noticed otherwise and is most sure of themselves is returned with the night: [{by, night}]. Not one who has already told the
## town who stayed in that night (MindSupport.window_alibis).
static func answerers(w, who, facts: Array) -> Array:
	var said: Dictionary = who.dialogue_memory.get("said_out", {})   # {night: answered}
	var nights: Array = []
	for f in facts:
		var nd: int = night_claimed(who, f)
		if nd >= 0 and not nd in nights:
			nights.append(nd)
			said[str(nd)] = bool(said.get(str(nd), false))
	if nights.is_empty():
		return []
	who.dialogue_memory["said_out"] = said
	var out: Array = []
	for nd in nights:
		if bool(said[str(nd)]):
			continue
		var able: Array = w.living().filter(func(l): return not l.silenced and not l.told_to.has(_town_key(who, nd)) and not noticed(w, l, who, nd).is_empty())
		if able.is_empty():
			var liar = framer(w, who, nd)
			if liar != null:
				said[str(nd)] = true
				out.append({"by": liar, "night": nd})
			continue
		able.sort_custom(func(a, b):
			var ca: float = _mind().trait_of(a, "confidence")
			var cb: float = _mind().trait_of(b, "confidence")
			return ca > cb if ca != cb else a.id < b.id)
		said[str(nd)] = true
		out.append({"by": able[0], "night": nd})
	return out

## Evil framing someone good who has told the town they were out, "very carefully" (Michael, Dec 24): "Only on Day 3 or later, and
## only if no other sightings of the person are in public testimony." The evil neighbour to say it, or null, once a game. Evil goes by
## what they said, which it can't know to be true, and by what the town has heard; never by sightings nobody has made public.
static func framer(w, who, nd: int):
	if w.day < 3 or who.is_evil() or w.evil_plan.is_empty() or w.evil_plan.has("stayed_in_frame") or publicly_seen_out(w, who.id):
		return null
	var able: Array = w.living().filter(func(l): return _could_frame(w, l, who, nd))
	if able.is_empty():
		return null
	# A Minion before the Demon, then the one more sure of themselves.
	able.sort_custom(func(a, b):
		var da: bool = a.id == w.demon_id
		var db: bool = b.id == w.demon_id
		if da != db:
			return db
		var ca: float = _mind().trait_of(a, "confidence")
		var cb: float = _mind().trait_of(b, "confidence")
		return ca > cb if ca != cb else a.id < b.id)
	var l = able[0]
	var p: float = Tuning.Evil.STAYED_IN_FRAME_CHANCE
	if not w.decision_roll(l, "frame_stayed_in", p, {"night": nd}, who.id):
		return null
	w.evil_plan["stayed_in_frame"] = {"by": l.id, "of": who.id, "night": nd, "day": w.day}
	l.beliefs.append({"kind": "stayed_in", "who": who.id, "loc": "", "block": who.home_block, "day": nd, "phase": C.NIGHT, "how": "window", "fake": true, "frame": true})
	w.dlog.think(l.id, "lie", "Makes up seeing %s go in on night %d and never come out: they've told the town they were out, and nobody else has said they saw them." % [who.name, nd],
		{"lie": true, "why": "frames someone good who says they were out", "subject": who.id, "night": nd, "p": p})
	w.dlog.add("stayed_in_frame", l.id, who.id, {"night": nd, "p": p, "true_walk": str(who.history.get(w.time_key(nd, C.NIGHT), "home")).begins_with("night:")},
		"%s (evil) will say %s stayed in on night %d. [LIE]" % [l.name, who.name, nd])
	return l

## Whether anyone but them has told the town of seeing them out at night, on any night: a sighting, or a watch's list.
static func publicly_seen_out(w, id: String) -> bool:
	for o in w.npcs:
		if o.id != id and o.told_to.keys().any(func(k): return str(k).begins_with("town|sighting:%s:%s:" % [o.id, id])):
			return true
		if o.id != id and o.info_log.any(func(e): return e.get("shared", false) and id in load("res://sim/gifts.gd").seen_out(e)):
			return true
		if o.hearsay.any(func(h): return h.get("public", false) and str(h.get("kind", "")) == "sighting" and str(h.get("about", "")) == id and str(h.get("from", "")) != id):
			return true
	return false

## Whether evil soul `l` has a believable story for it: a neighbour, at home that night as far as anyone has heard, with nothing it
## has said or means to claim against it.
static func _could_frame(w, l, who, nd: int) -> bool:
	if not l.is_evil() or l.turned or l.silenced or l == who or str(l.home_block) != str(who.home_block) or l.told_to.has(_town_key(who, nd)):
		return false
	var bluff: String = str(w.evil_plan.get("bluffs", {}).get(l.id, ""))
	for r in [bluff, str(l.claimed_role)]:
		if Evil.bluff_forbids_window(r, nd):
			return false
	var acct: Dictionary = l.dialogue_memory.get("night_accounts", {}).get(str(nd), {})
	if not acct.is_empty() and not (str(acct.get("kind", "")) == "alibi" and bool(acct.get("home", false))):
		return false
	if publicly_seen_out(w, l.id):
		return false
	# Not when it has told anyone it saw them that night.
	return not l.told_to.keys().any(func(k): return ("saw:%s:%d" % [who.id, nd]) in str(k) or ("sighting:%s:%d" % [who.id, nd]) in str(k) or ("sighting:%s:%s:%d" % [l.id, who.id, nd]) in str(k))

## The mark a supporter's "they never left" leaves too, so nobody tells the town the same glimpse twice.
static func _town_key(who, nd: int) -> String:
	return "town|alibi:%s:%d" % [who.id, nd]

## `l` says it to `who`'s face, and the town hears it.
static func say_to_town(w, l, who, nd: int, lines: Array, facts: Array) -> void:
	var b: Dictionary = noticed(w, l, who, nd)
	var made_up: Array = l.beliefs.filter(func(x): return x.get("frame", false) and str(x.who) == who.id and int(x.day) == nd)
	if b.is_empty() and not made_up.is_empty() and _could_frame(w, l, who, nd):
		b = made_up[0]
	if b.is_empty():
		return
	lines.append(_mind().say_voiced(l, "rebut_stayed_in", "%s, I saw you go in on %s. I never saw you come out." % [who.name, C.ordinal_night(nd)],
		{"claimant": who.name, "night": C.ordinal_night(nd)}))
	var f: Dictionary = _mind().sighting_report(w, l, b, nd)["fact"]
	f["public"] = true
	facts.append(f)
	l.told_to[_town_key(who, nd)] = true
	load("res://sim/mind_podium.gd")._town_hears(w, l, [f])
	# A statement everyone heard, for the Psychologist, as a home alibi told in answer to a lie is (Codex on #762). A lie
	# only when it's made up of someone who was out.
	var lie: bool = b.get("fake", false) and str(who.history.get(w.time_key(nd, C.NIGHT), "home")).begins_with("night:")
	for m in w.living():
		if m != l:
			load("res://sim/roles/psychologist.gd").record_heard(w, m, l.id, f, lie, "lying" if lie else "")
	w.dlog.add("said_stayed_in", l.id, who.id, {"night": nd, "public": true, "fake": b.get("fake", false)}, "%s tells %s before the town: saw them go in on night %d, and never come out." % [l.name, who.name, nd])

## Answered on the spot: at the podium, in a defence, when called on, or when pressed for a reading held back.
static func answer_now(w, who, lines: Array, facts: Array) -> void:
	for a in answerers(w, who, facts.duplicate()):
		say_to_town(w, a.by, who, int(a.night), lines, facts)

## Asked in private about `who`: once for each night it has told the town it was out.
static func tell_player(w, l, who, lines: Array, facts: Array) -> void:
	for k in who.dialogue_memory.get("said_out", {}):
		var nd: int = int(k)
		var key: String = "player|stayed_in_doubt:%s:%d" % [who.id, nd]
		if l.told_to.has(key):
			continue
		var b: Dictionary = noticed(w, l, who, nd)
		if b.is_empty():
			continue
		l.told_to[key] = true
		lines.append(_mind().say_voiced(l, "stayed_in_doubt", "%s says they were out on %s. I saw them go in, and I never saw them come out." % [who.name, C.ordinal_night(nd)],
			{"claimant": who.name, "night": C.ordinal_night(nd)}))
		facts.append(_mind().sighting_report(w, l, b, nd)["fact"])
		w.dlog.add("said_stayed_in", l.id, who.id, {"night": nd, "public": false}, "%s tells the Demonologist: %s went in on night %d, and never came out." % [l.name, who.name, nd])
		return
