## The Psychologist's pair and its silence (Michael, Dec 30; docs/roles/psychologist.md, Part 3, rows 1 and 2): beside the false statement goes a
## true one the town can check, or, leaning evil, one nobody can back up; and with one statement heard, nobody claiming the gift has a reading.
##   godot --headless --path . --script res://tools/test_psychologist_picks.gd
## On a real deal. The statements are given to the ledger by hand, each a kind the game records (Social, MindMeeting), and what others saw is
## put in their memories as a window sighting would be.
extends SceneTree
const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var f: Dictionary = Seeds.search_deal(func(g):
		var p: Array = g.w.living_good().filter(func(n): return n.role == "psychologist" and not n.gift_broken())
		return {"g": g, "w": g.w, "p": p[0]} if not p.is_empty() else {}, 10)
	if f.is_empty():
		check(false, "a deal with a working Psychologist")
		quit(1)
		return
	var w = f.w
	var p = f.p
	var PS = C.role_def("psychologist")
	w.day = 2
	var others: Array = w.living_good().filter(func(n): return n != p)
	var a = others[0]
	var b = others[1]
	var c = others[2]
	var d = others[3]
	var ev = w.living().filter(func(n): return n.is_evil())[0]
	for n in w.npcs:
		n.beliefs = n.beliefs.filter(func(x): return int(x.get("day", -1)) != 1)   # nobody saw anything on night 1 but what's put here
	var saw := func(n, who, kind: String = "saw") -> void:
		n.beliefs.append({"kind": kind, "who": who.id, "block": who.home_block, "day": 1, "phase": C.NIGHT, "how": "window"})
	var out := func(by, who) -> Dictionary: return {"kind": "sighting", "subject": [who.id], "block": who.home_block, "day": 1, "phase": C.NIGHT, "source": by.id}
	var home := func(by) -> Dictionary: return {"kind": "alibi", "subject": [by.id], "block": by.home_block, "home": true, "day": 1, "phase": C.NIGHT, "source": by.id}
	var hear := func(told: Array, who = p) -> void:   # [[speaker, statement, whether it's false]]
		who.heard_statements.clear()
		for x in told:
			PS.record_heard(w, who, x[0].id, x[1], x[2])
	var last := func(who = p) -> Dictionary: return who.heard_statements[-1]
	var named := func(r: Dictionary) -> Array:
		var ids: Array = r.get("data", {}).get("statements", []).map(func(s): return s.source)
		ids.sort()
		return ids
	var both := func(x, y) -> Array:
		var ids: Array = [x.id, y.id]
		ids.sort()
		return ids

	# What the town can check.
	hear.call([[a, out.call(a, b), false]])
	check(not PS.can_check(w, last.call()), "one person's sighting, that nobody else had, can't be checked")
	saw.call(b, b)
	check(not PS.can_check(w, last.call()), "nor by the person seen, who hasn't owned up to it")
	saw.call(ev, b)
	check(not PS.can_check(w, last.call()), "nor by someone evil")
	for x in [[{"kind": "alibi", "home": false, "source": b.id}, "plainly"], [{"kind": "secret", "owner": b.id, "source": b.id}, "by confessing the errand (Codex on #1730)"], [{"kind": "sighting", "subject": [b.id], "source": b.id}, "by the duty that took them"]]:
		b.dialogue_memory["night_accounts"] = {"1": x[0]}
		check(PS.can_check(w, last.call()), "it can once they've owned up, " + x[1])
	b.dialogue_memory["night_accounts"] = {"1": {"kind": "alibi", "home": true, "source": b.id}}
	check(not PS.can_check(w, last.call()), "not if they say they were home")
	b.dialogue_memory.erase("night_accounts")
	saw.call(c, b)
	check(PS.can_check(w, last.call()), "or when someone else saw it too")
	hear.call([[d, home.call(d), false]])
	check(not PS.can_check(w, last.call()), "a night at home nobody watched can't be")
	saw.call(c, d, "stayed_in")
	check(PS.can_check(w, last.call()), "one that somebody watched can")
	var seer := {"kind": "info", "role": "seer", "day": 1, "phase": C.NIGHT, "source": a.id, "subject": [], "data": {"pair": [ev.id, c.id], "yes": true}}
	hear.call([[a, seer, false]])
	check(PS.can_check(w, last.call()) == false, "a reading nothing else bears out can't be")
	w.public_log.append({"kind": "demon_death", "subjects": [c.id], "day": 1, "phase": C.MORNING})
	check(PS.can_check(w, last.call()), "one about someone since shown innocent can")
	w.public_log.pop_back()
	var logged: Array = d.info_log.duplicate()
	d.info_log = [{"role": "seer", "day": 1, "data": seer.data.duplicate(true), "shared": false}]
	check(not PS.can_check(w, last.call()), "another reading that says the same doesn't help while it's kept back")
	d.info_log[0].shared = true
	check(PS.can_check(w, last.call()), "and does once it's told")
	d.info_log = logged

	# The pair: a false word from someone evil, a sighting that c had too, and a night at home nobody watched.
	var lie: Array = [ev, out.call(ev, c), true]
	var sure: Array = [a, out.call(a, b), false]
	var lone: Array = [b, home.call(b), false]
	var pairs := func(lean: String) -> Array:
		w.storyteller.mode = "auto"
		w.storyteller.lean = lean
		var seen: Dictionary = {}
		for i in 12:
			seen[named.call(PS.generate_reading(w, p, {}, Mind))] = true
		return seen.keys()
	hear.call([lie, sure, lone])
	for lean in [w.storyteller.GOOD, w.storyteller.NEUTRAL]:
		check(pairs.call(lean) == [both.call(ev, a)], "%s: the lie goes beside the statement the town can check, every time" % lean)
	check(pairs.call(w.storyteller.EVIL) == [both.call(ev, b)], "leaning evil: beside the one nobody can back up")
	hear.call([lie, [ev, home.call(ev), false], lone])
	check(pairs.call(w.storyteller.EVIL) == [both.call(ev, b)], "never both from the one who lied, who'd be caught")
	hear.call([lie, [ev, home.call(ev), false], sure])
	check(pairs.call(w.storyteller.EVIL) == [both.call(ev, a)], "not even when all anyone else said can be checked (Codex on #1730)")
	hear.call([lie, [ev, home.call(ev), false]])
	check(pairs.call(w.storyteller.EVIL) == [[ev.id, ev.id]], "only when nobody else said anything")
	hear.call([lie, lone])
	check(pairs.call(w.storyteller.GOOD) == [both.call(ev, b)], "with nothing the town can check, whatever there is")
	hear.call([lie, sure])
	check(pairs.call(w.storyteller.EVIL) == [both.call(ev, a)], "and the same leaning evil")

	# One statement: silence from everyone, whatever it was.
	var bluffer = ev
	for x in [lie, sure]:
		var one: Array = [x] if x[0] != bluffer else [[c, x[1], x[2]]]
		for who in [p, bluffer]:
			hear.call(one, who)
		p.poisoned = false
		check(PS.generate_reading(w, p, {}, Mind).is_empty(), "one statement heard, %s: a working gift says nothing" % ("false" if x[2] else "true"))
		check(PS.generate_bluff_reading(w, bluffer, {}, d.id, null, []).is_empty(), "nor does a bluffer")
		p.poisoned = true
		check(range(12).all(func(_i): return PS.generate_reading(w, p, {}, Mind).is_empty()), "nor a broken gift")
		p.poisoned = false
	hear.call([sure, lone])
	check(PS.generate_reading(w, p, {}, Mind).data.mode == "none_false", "with two true ones, nothing was false")
	hear.call([sure, lone], bluffer)
	check(not PS.generate_bluff_reading(w, bluffer, {}, d.id, null, []).is_empty(), "and with two, a bluffer has a reading")
	print("Psychologist's picks: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
