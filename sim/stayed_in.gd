## "You never left your house" (Michael, Dec 24). Someone at home may have noticed a neighbour go in for the night and not
## come out again (World's NIGHT_NEIGHBOUR_ALIBI_CHANCE). When that neighbour later says they were out that night, for any
## reason, they can say so: to the claimant's face before the town, or to the player in private when asked about them.
## The glimpse is only ever had of someone who really stayed in, so it's never said falsely. The one made-up version, a
## Minion's alibi for its Demon (Evil.alibi_lies), isn't used: evil never says it of its own side. An evil witness can still
## say it, truly, of someone good. What they say is heard as any neighbour's "they stayed in" is.
extends RefCounted

const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")

static func _mind():
	return load("res://sim/mind.gd")

static func _meeting():
	return load("res://sim/mind_meeting.gd")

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
	for b in l.beliefs:
		if str(b.get("kind", "")) == "stayed_in" and str(b.get("who", "")) == who.id and int(b.get("day", -1)) == nd and int(b.get("phase", -1)) == C.NIGHT and not b.get("fake", false):
			return b if _meeting()._public_sighting_allowed(w, l, b) else {}
	return {}

## `who` has told the town this: the nights it said it was out are kept, and the first neighbour to have noticed otherwise,
## the most sure of themselves, is returned with the night, once for each night. {} if there's none.
static func answerer(w, who, facts: Array) -> Dictionary:
	for f in facts:
		var nd: int = night_claimed(who, f)
		if nd < 0:
			continue
		var said: Dictionary = who.dialogue_memory.get("said_out", {})   # {night: answered}
		if not said.has(str(nd)):
			said[str(nd)] = false
			who.dialogue_memory["said_out"] = said
		if bool(said[str(nd)]):
			continue
		var able: Array = w.living().filter(func(l): return not l.silenced and not noticed(w, l, who, nd).is_empty())
		if able.is_empty():
			continue
		able.sort_custom(func(a, b):
			var ca: float = _mind().trait_of(a, "confidence")
			var cb: float = _mind().trait_of(b, "confidence")
			return ca > cb if ca != cb else a.id < b.id)
		said[str(nd)] = true
		return {"by": able[0], "night": nd}
	return {}

## `l` says it to `who`'s face, and the town hears it.
static func say_to_town(w, l, who, nd: int, lines: Array, facts: Array) -> void:
	var b: Dictionary = noticed(w, l, who, nd)
	if b.is_empty():
		return
	lines.append(_mind().say_voiced(l, "rebut_stayed_in", "%s, I saw you go in on %s. I never saw you come out." % [who.name, C.ordinal_night(nd)],
		{"claimant": who.name, "night": C.ordinal_night(nd)}))
	var f: Dictionary = _mind().sighting_report(w, l, b, nd)["fact"]
	f["public"] = true
	facts.append(f)
	load("res://sim/mind_podium.gd")._town_hears(w, l, [f])
	w.dlog.add("said_stayed_in", l.id, who.id, {"night": nd, "public": true}, "%s tells %s before the town: saw them go in on night %d, and never come out." % [l.name, who.name, nd])

## At the podium or in a defence: answered on the spot.
static func answer_now(w, who, lines: Array, facts: Array) -> void:
	var a: Dictionary = answerer(w, who, facts.duplicate())
	if not a.is_empty():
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
