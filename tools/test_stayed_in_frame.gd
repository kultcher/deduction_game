## Evil makes up "You never left your house" (Michael, Dec 24): "Only on Day 3 or later, and only if no other sightings of the
## person are in public testimony", "very carefully".
##   - against someone good who has told the town they were out, by an evil neighbour with a story that holds;
##   - never when an honest neighbour could say it, on a dark night, or a second time in a game;
##   - it goes by what the town has heard, not by a sighting nobody has told;
##   - told as any "they stayed in" is, and logged as a lie with its reason.
## The deal is found by who lives where; claims and glimpses are placed, with the reason beside each.
##   godot --headless --path . --script res://tools/test_stayed_in_frame.gd
extends SceneTree

const C = preload("res://sim/content.gd")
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
	print("Stayed-in frame: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _run() -> void:
	# A good Night Watch, who walks and has a list to tell; a Minion and someone honest who stays home, on the same block.
	var f: Dictionary = FixtureSeeds.search_deal(func(g):
		var t = g.w.living_with_role("nightwatch")
		if t == null or t.is_evil():
			return {}
		var near: Array = g.w.evil_team().filter(func(m): return m.id != g.w.demon_id and m.home_block == t.home_block)
		var honest: Array = g.w.living_good().filter(func(n): return n != t and n.home_block == t.home_block and n.secret_mod != "unrequited" and not bool(C.ROLES[n.role].get("night_walk", false)))
		return {} if near.is_empty() or honest.is_empty() else {"t": t, "m": near[0], "other": honest[0]}, 10, FixtureSeeds.SEEDS_FROM, 200)
	check(not f.is_empty(), "a good Night Watch with a Minion and someone honest next door (setup only)")
	if f.is_empty():
		return
	var w = f.g.w
	var t = f.t
	var m = f.m
	w.day = 3
	w.phase = C.EVENING
	var nd := 2
	t.history[w.time_key(nd, C.NIGHT)] = "night:docks"   # as its watch leaves it
	FixtureSeeds.inject_claim(t, "nightwatch")
	w.evil_plan.bluffs[m.id] = "seer"   # injected: a bluff that stays home, as its deal may give it one that walks
	for n in w.npcs:
		n.beliefs = n.beliefs.filter(func(b): return b.kind != "stayed_in")
	w.decision_draw_override = func(_d, _p, _who, _t, _target, _event, _draw, _n): return 0.0
	var list: Dictionary = {"kind": "info", "role": "nightwatch", "source": t.id, "subject": [], "day": nd, "data": {"block": "docks", "who": m.id, "out": false}}
	var fresh := func() -> void:
		w.evil_plan.erase("stayed_in_frame")
		t.dialogue_memory.erase("said_out")
		m.told_to.clear()
		m.beliefs = m.beliefs.filter(func(b): return not b.get("frame", false))
	var frames := func() -> bool:
		fresh.call()
		return not StayedIn.answerers(w, t, [list]).is_empty()

	check(frames.call(), "it can")
	w.day = 2
	check(not frames.call(), "not on the second day")
	w.day = 3
	m.claimed_role = "warden"
	check(not frames.call(), "not when its own claim has it out that night")
	m.claimed_role = ""
	m.dialogue_memory["night_accounts"] = {str(nd): {"kind": "alibi", "home": false}}
	check(not frames.call(), "nor when it has said it was out")
	m.dialogue_memory.erase("night_accounts")
	w.dark_nights[nd] = {"marked": false, "hanged": m.id}   # placed: a Vindictus's dark night
	check(frames.call(), "a night the Demon was hidden is no bar: people are seen going in as ever (Michael, Dec 29)")
	w.dark_nights.erase(nd)
	var other = f.other
	other.beliefs.append({"kind": "saw", "who": t.id, "block": "docks", "loc": "", "day": 1, "phase": C.NIGHT, "how": "out"})   # placed
	check(frames.call(), "a sighting nobody has told doesn't stop it: evil doesn't know")
	load("res://sim/social.gd").deliver_public_sighting(w, other, {"kind": "sighting", "source": other.id, "subject": [t.id], "block": "docks", "day": 1, "phase": C.NIGHT})
	check(not frames.call(), "one told before the town does, whatever night it was")
	for n in w.npcs:
		n.hearsay = n.hearsay.filter(func(h): return str(h.get("about", "")) != t.id)
	check(frames.call(), "(cleared)")
	# An honest neighbour who noticed comes first. Placed.
	other.beliefs.append({"kind": "stayed_in", "who": t.id, "loc": "", "block": t.home_block, "day": nd, "phase": C.NIGHT, "how": "window"})
	fresh.call()
	check(StayedIn.answerers(w, t, [list]).all(func(a): return a.by == other) and not w.evil_plan.has("stayed_in_frame"), "an honest neighbour's word comes first")
	other.beliefs = other.beliefs.filter(func(b): return b.kind != "stayed_in")

	# Said.
	fresh.call()
	var lines: Array = []
	var facts: Array = [list]
	StayedIn.answer_now(w, t, lines, facts)
	check(lines.size() == 1 and str(lines[0].speaker) == m.id and t.name in str(lines[0].text), "said to their face: %s" % ("" if lines.is_empty() else str(lines[0].text)))
	check(facts.size() == 2 and facts[1].kind == "alibi" and bool(facts[1].home) and facts[1].subject == [t.id] and facts[1].source == m.id, "heard as any \"they stayed in\"")
	check(w.dlog.entries.any(func(e): return e.type == "think" and e.actor == m.id and e.data.get("lie", false) and str(e.data.get("why", "")).begins_with("frames")), "logged as a lie, with its reason")
	# Made up but never said, as when its turn to answer doesn't come: it can't speak up for them with it (Bailiff on #1465).
	m.told_to.clear()
	var glimpse: Dictionary = m.beliefs.filter(func(b): return b.get("frame", false))[0]
	var alibis := func() -> Array: return load("res://sim/mind_support.gd").window_alibis(w, m, t, {"case_facts": [{"kind": "sighting", "subject": [t.id], "day": nd, "phase": C.NIGHT}]})
	check(alibis.call().is_empty(), "never used to defend them")
	# Nor drawn out by the player's answer. Injected: they've gone over to evil since, the one case where evil would clear them.
	var was: Array = [t.alignment, w.evil_plan["stayed_in_frame"]]
	t.alignment = "evil"
	check(load("res://sim/answer_disclosure.gd")._sighting(w, m, t.id).is_empty(), "nor told to the player to clear them")
	t.alignment = was[0]
	t.dialogue_memory.erase("said_out")
	m.told_to.clear()
	check(StayedIn.answerers(w, t, [list]).is_empty(), "once a game")
	fresh.call()
	w.decision_draw_override = func(_d, _p, _who, _t, _target, _event, _draw, _n): return 0.999
	check(StayedIn.answerers(w, t, [list]).is_empty() and not w.evil_plan.has("stayed_in_frame"), "and not every time it could")
	w.decision_draw_override = Callable()
	# Never of its own side. Injected: the teammate's claim.
	w.decision_draw_override = func(_d, _p, _who, _t, _target, _event, _draw, _n): return 0.0
	fresh.call()
	var d = w.demon()
	d.claimed_role = "nightwatch"
	d.claim_public = true
	check(StayedIn.framer(w, d, nd) == null, "never of its own side")
	w.decision_draw_override = Callable()
