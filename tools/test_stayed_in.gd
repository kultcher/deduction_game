## "You never left your house" (Michael, Dec 24; sim/stayed_in.gd): a neighbour who noticed someone go in for the night and
## not come out says so when that person claims to have been out.
##   - before the town, to their face, at a meeting or the podium; heard as any "they stayed in" is;
##   - to the player in private, asked about them;
##   - for any claim of having been out, once a night; never on a made-up glimpse, against evil's own side, or against the
##     witness's own account.
## Deals are found by setup alone; the glimpse is one the night itself gave (or noted as placed).
##   godot --headless --path . --script res://tools/test_stayed_in.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
const Mind = preload("res://sim/mind.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const StayedIn = preload("res://sim/stayed_in.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run()
	print("Stayed in: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _glimpse(who, nd: int) -> Dictionary:
	return {"kind": "stayed_in", "who": who.id, "loc": "", "block": who.home_block, "day": nd, "phase": C.NIGHT, "how": "window"}

func _out(who, nd: int) -> Dictionary:
	return {"kind": "sighting", "subject": [who.id], "block": "docks", "day": nd, "phase": C.NIGHT, "source": who.id, "watch_claim": true, "text": "watch"}

func _run() -> void:
	# Day 2: evil and a good soul share a block, both home last night, and the good one noticed the evil one stay in.
	var f: Dictionary = FixtureSeeds.search(2, func(g):
		var w = g.w
		for e in w.evil_team():
			if not e.alive:
				continue
			for l in w.living_good():
				if l.beliefs.any(func(b): return b.kind == "stayed_in" and b.who == e.id and int(b.day) == w.day - 1) and l.secret_mod != "unrequited":
					return {"e": e, "l": l}
		return {}, 10, FixtureSeeds.SEEDS_FROM, 60)
	check(not f.is_empty(), "a town where someone noticed an evil neighbour stay in last night (setup only)")
	if f.is_empty():
		return
	var w = f.g.w
	var e = f.e
	var l = f.l
	var nd: int = w.day - 1
	# Only this witness, for the checks. Injected: the glimpses others may have had are dropped.
	for m in w.npcs:
		if m != l:
			m.beliefs = m.beliefs.filter(func(b): return not (b.kind == "stayed_in" and b.who == e.id))
	l.dialogue_memory.erase("night_accounts")
	e.dialogue_memory.erase("said_out")
	check(str(e.history.get(w.time_key(nd, C.NIGHT), "home")).begins_with("home"), "who really was home")

	# Which claims count.
	var me := func(kind: String, more: Dictionary) -> int:
		return StayedIn.night_claimed(e, {"kind": kind, "subject": [e.id], "source": e.id, "day": nd, "phase": C.NIGHT, "block": "docks"}.merged(more, true))
	check(me.call("sighting", {}) == nd and me.call("alibi", {"home": false}) == nd and me.call("secret", {}) == nd, "a watch, a bare account and an errand owned up to all say they were out")
	check(me.call("alibi", {"home": true}) == -1 and me.call("refusal", {}) == -1 and me.call("sighting", {"subject": [l.id]}) == -1, "a home alibi, a refusal and a sighting of someone else don't")
	var was_role: String = e.claimed_role
	e.claimed_role = "nightwatch"
	var reading: Dictionary = {"kind": "info", "role": "nightwatch", "source": e.id, "subject": [], "day": nd, "data": {"block": "docks", "seen": []}}
	check(StayedIn.night_claimed(e, reading) == nd, "nor does a Night Watch have a list without being out")
	e.claimed_role = "seer"
	check(StayedIn.night_claimed(e, reading.merged({"role": "seer"}, true)) == -1, "but a Seer needn't be")
	e.claimed_role = was_role

	# At a meeting: the witness moves up and answers.
	var st: Dictionary = {"speakers": [l], "i": 0, "reactive": {}, "interjected": {}, "spoke_ids": {}}
	MindMeeting._queue_reactions(w, st, e, [_out(e, nd)])
	check(st.get("rebut", {}).get(l.id, []).any(func(r): return r.has("stayed_in")), "claimed before the town: the neighbour has an answer to give")
	var lines: Array = []
	var facts: Array = []
	MindMeeting._rebut_lies(w, st, l, lines, facts)
	check(lines.size() == 1 and e.name in str(lines[0].text) and C.ordinal_night(nd) in str(lines[0].text) and str(lines[0].speaker) == l.id, "and gives it to their face: %s" % ("" if lines.is_empty() else str(lines[0].text)))
	check(facts.size() == 1 and facts[0].kind == "alibi" and bool(facts[0].home) and facts[0].subject == [e.id] and facts[0].source == l.id, "heard as any neighbour's \"they stayed in\"")
	var again: Array = []
	StayedIn.answer_now(w, e, again, [_out(e, nd)])
	check(again.is_empty(), "once for that night")

	# In private, about someone who has said it to the town.
	var asked: Dictionary = {"lines": [], "facts": []}
	StayedIn.tell_player(w, l, e, asked.lines, asked.facts)
	check(asked.lines.size() == 1 and e.name in str(asked.lines[0].text) and asked.facts.size() == 1, "asked about them in private: %s" % ("" if asked.lines.is_empty() else str(asked.lines[0].text)))
	StayedIn.tell_player(w, l, e, asked.lines, asked.facts)
	check(asked.lines.size() == 1, "once")
	l.told_to.clear()
	check(Mind.answer_opinion(w, l, e).lines.any(func(x): return str(x.text) == str(asked.lines[0].text)), "it comes with their opinion")

	# At the podium, on the spot.
	e.dialogue_memory.erase("said_out")
	StayedIn.answer_now(w, e, again, [_out(e, nd)])
	check(again.size() == 1 and str(again[0].speaker) == l.id, "at the podium it's answered at once")

	# Who doesn't say it.
	var could := func(who, about) -> bool: return not StayedIn.noticed(w, who, about, nd).is_empty()
	check(could.call(l, e), "the witness can")
	l.dialogue_memory["night_accounts"] = {str(nd): {"kind": "alibi", "home": false, "block": "docks"}}
	check(not could.call(l, e), "not one who has said they were out themselves")
	l.dialogue_memory.erase("night_accounts")
	var mate = w.evil_team().filter(func(m): return m != e and m.alive)
	if not mate.is_empty():
		mate[0].beliefs.append(_glimpse(e, nd))   # placed: a real glimpse of its teammate
		check(not could.call(mate[0], e), "never evil about its own side")
	for b in l.beliefs:
		if b.kind == "stayed_in" and b.who == e.id:
			b["fake"] = true
	check(not could.call(l, e), "nor on a made-up glimpse")
