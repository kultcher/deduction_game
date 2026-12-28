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
const ScriptDef = preload("res://sim/script_def.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run()
	_through_the_game()
	print("Stayed in: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _glimpse(who, nd: int) -> Dictionary:
	return {"kind": "stayed_in", "who": who.id, "loc": "", "block": who.home_block, "day": nd, "phase": C.NIGHT, "how": "window"}

## The card a Night Watch's own word of its watch makes (NightWatch's duty, `watch_claim`). Hand-made, as whether this evil soul
## bluffs a gift that walks is up to its deal: _through_the_game has one tell its own.
func _out(who, nd: int) -> Dictionary:
	return {"kind": "sighting", "subject": [who.id], "block": "docks", "day": nd, "phase": C.NIGHT, "source": who.id, "watch_claim": true, "text": "watch"}

func _run() -> void:
	# Evil that stays in at night: the Hexer, a Scion and a Revenant.
	var all_home := func():
		var x = ScriptDef.default_script()
		x.demons = ["daykiller"]
		x.forced = ["scion", "revenant"]
		return x
	# Day 2: evil and a good soul share a block, both home last night, and the good one noticed the evil one stay in.
	var f: Dictionary = FixtureSeeds.search(2, func(g):
		var w = g.w
		for e in w.evil_team():
			if not e.alive:
				continue
			for l in w.living_good():
				if l.beliefs.any(func(b): return b.kind == "stayed_in" and b.who == e.id and int(b.day) == w.day - 1) and l.secret_mod != "unrequited":
					return {"e": e, "l": l}
		return {}, 10, FixtureSeeds.SEEDS_FROM, 60, all_home, func(g):
			# As dealt: someone evil and a good soul who stays in share a block.
			return g.w.evil_team().any(func(e): return g.w.living_good().any(func(l): return l.home_block == e.home_block and l.secret_mod != "unrequited" and not l.role in ["monitor", "medium"] and not bool(C.ROLES[l.role].get("night_walk", false)))))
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
	var reading: Dictionary = {"kind": "info", "role": "nightwatch", "source": e.id, "subject": [], "day": nd, "data": {"block": "docks", "who": l.id, "out": false}}
	check(StayedIn.night_claimed(e, reading) == nd, "nor does a Night Watch have a report without being out")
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

	check(l.told_to.has("town|alibi:%s:%d" % [e.id, nd]) and load("res://sim/mind_support.gd").window_alibis(w, l, e, {"case_facts": [_out(e, nd).merged({"home": false}, true)]}).is_empty(), "and can't stand up for them with the same glimpse afterwards")
	e.dialogue_memory.erase("said_out")
	StayedIn.answer_now(w, e, again, [_out(e, nd)])
	check(again.is_empty(), "nor say it to the town again")
	l.told_to.erase("town|alibi:%s:%d" % [e.id, nd])

	# Two nights at once: each is answered.
	l.beliefs.append(_glimpse(e, nd - 1))   # placed: as if it had noticed the night before too
	e.dialogue_memory.erase("said_out")
	var two: Array = []
	StayedIn.answer_now(w, e, two, [_out(e, nd - 1), _out(e, nd)])
	check(two.size() == 2 and e.dialogue_memory.said_out == {str(nd - 1): true, str(nd): true}, "two nights claimed in one breath: both answered")
	e.dialogue_memory.erase("said_out")
	l.told_to.erase("town|alibi:%s:%d" % [e.id, nd])
	l.beliefs = l.beliefs.filter(func(b): return not (b.kind == "stayed_in" and b.who == e.id and int(b.day) == nd - 1))
	StayedIn.answer_now(w, e, [], [_out(e, nd - 1)])
	check(e.dialogue_memory.said_out == {str(nd - 1): false}, "a night nobody can answer yet is still kept, for the player to ask about")
	e.dialogue_memory["said_out"] = {str(nd): true}
	l.told_to.erase("town|alibi:%s:%d" % [e.id, nd])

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
	l.told_to.erase("town|alibi:%s:%d" % [e.id, nd])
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
	# An evil neighbour of someone good, whose own story would have it out that night. The evil one here, who was home.
	e.beliefs.append(_glimpse(l, nd))   # placed: it noticed the good one stay in
	e.dialogue_memory.erase("night_accounts")
	var had: String = str(w.evil_plan.bluffs.get(e.id, ""))
	var had_claim: String = e.claimed_role
	w.evil_plan.bluffs[e.id] = "seer"
	e.claimed_role = "seer"
	check(could.call(e, l), "an evil neighbour bluffing a gift that stays home can say it of someone good")
	e.claimed_role = "warden"
	check(not could.call(e, l), "but not one claiming the Warden, who'd have been at a door")
	e.claimed_role = ""
	w.evil_plan.bluffs[e.id] = "lamplighter"
	check(not could.call(e, l), "nor one that means to claim the Lamplighter")
	w.evil_plan.bluffs[e.id] = had
	e.claimed_role = had_claim
	for b in l.beliefs:
		if b.kind == "stayed_in" and b.who == e.id:
			b["fake"] = true
	check(not could.call(l, e), "nor on a made-up glimpse")

## The three places the game itself asks: calling on someone, pressing them at the podium, and their defence. A Scion bluffing the
## Night Watch, home both nights, tells a watch of its own making.
func _through_the_game() -> void:
	var sc := func():
		var x = ScriptDef.default_script()
		x.forced = ["scion"]
		x.forced_bluffs = ["seer", "nightwatch"]
		return x
	var f: Dictionary = FixtureSeeds.search(2, func(g):
		var w = g.w
		var e = w.living_with_role("scion")
		if e == null or str(w.evil_plan.bluffs.get(e.id, "")) != "nightwatch" or g.state != "meeting" or not e.info_log.any(func(x): return x.get("fake", false) and str(x.role) == "nightwatch" and int(x.day) == w.day - 1):
			return {}
		var homes: Array = w.living_good().filter(func(l): return l.home_block == e.home_block and l.secret_mod != "unrequited" and not bool(C.ROLES[l.role].get("night_walk", false)))
		return {} if homes.is_empty() else {"e": e, "l": homes[0]}, 7, FixtureSeeds.SEEDS_FROM, 60, sc)
	check(not f.is_empty(), "a Scion bluffing the Night Watch, with a good neighbour at home (setup only)")
	if f.is_empty():
		return
	var g = f.g
	var w = g.w
	var e = f.e
	var l = f.l
	var nd: int = w.day - 1
	var said := func() -> int: return w.dlog.entries.filter(func(x): return x.type == "said_stayed_in" and x.target == e.id and bool(x.data.public)).size()
	# Placed: this neighbour noticed it go in, and nobody else did; and it hasn't told its watch yet, which it may have at this meeting.
	for m in w.npcs:
		m.beliefs = m.beliefs.filter(func(b): return not (b.kind == "stayed_in" and b.who == e.id))
	l.beliefs.append(_glimpse(e, nd))
	var reset := func() -> void:
		e.dialogue_memory.erase("said_out")
		l.told_to.erase("town|alibi:%s:%d" % [e.id, nd])
		for x in e.info_log:
			if x.get("fake", false) and int(x.day) == nd:
				x["shared"] = false
	reset.call()
	# Out with the gift already, so being called on is enough to have it share (MindCallOn.respond).
	FixtureSeeds.inject_claim(e, "nightwatch")
	var n0: int = said.call()
	g.command("call " + e.name)
	check(said.call() == n0 + 1, "called on, it tells its watch, and the neighbour answers")
	reset.call()
	n0 = said.call()
	g.command("nominate %s raw" % e.name)
	if g.state == "nomination" and said.call() == n0:
		g.command("press night %d" % (nd + 1))
		if said.call() == n0:
			g.command("press night")
	check(said.call() == n0 + 1, "at the podium, telling where it was, it's answered again")
