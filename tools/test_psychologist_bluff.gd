## Evil's Psychologist bluff chooses as Michael set out (Dec 30 and 31; docs/roles/psychologist.md, Part 3, rows 3 to 5): it busses a teammate
## already lost, else names its frame beside whoever the town trusts most, else now and then swears nothing was false, else doubts two good people.
##   godot --headless --path . --script res://tools/test_psychologist_bluff.gd
## On a real deal. The statements are given to the bluffer's memory by hand, each a kind the game records (Social, MindMeeting), and the talk
## against someone is the public log's own nominations. The rolls are set through the world's decision draws.
extends SceneTree
const C = preload("res://sim/content.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Evil = preload("res://sim/evil.gd")
const Doubt = preload("res://workshop/own_gift_doubt.gd")
const Check = preload("res://sim/fabrication_check.gd")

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
		var m: Array = g.w.evil_team().filter(func(n): return n.id != g.w.demon_id and n.role != "scion")
		return {"w": g.w, "mates": m} if m.size() >= 2 else {}, 10)
	if f.is_empty():
		check(false, "a deal with two Minions, neither a Scion")
		quit(1)
		return
	var w = f.w
	var n = f.mates[0]
	var mate = f.mates[1]
	var demon = w.demon()
	var PS = C.role_def("psychologist")
	var goods: Array = w.living_good()
	var a = goods[0]
	var b = goods[1]
	var c = goods[2]
	var frame = goods[3]
	w.day = 2
	var roll: Array = [0.0]
	w.decision_draw_override = func(_d, _p, _id, _topic, _t, _e, draw, count): return draw if count > 0 else roll[0]
	var home := func(by) -> Dictionary: return {"kind": "alibi", "subject": [by.id], "block": by.home_block, "home": true, "day": 1, "phase": C.NIGHT, "source": by.id}
	var out := func(by, who) -> Dictionary: return {"kind": "sighting", "subject": [who.id], "block": who.home_block, "day": 1, "phase": C.NIGHT, "source": by.id}
	var seer := func(by, x, y) -> Dictionary: return {"kind": "info", "role": "seer", "day": 1, "phase": C.NIGHT, "source": by.id, "subject": [], "data": {"pair": [x.id, y.id], "yes": true}}
	var hear := func(told: Array) -> void:   # [[speaker, statement, whether it's false]]
		n.heard_statements.clear()
		for x in told:
			PS.record_heard(w, n, x[0].id, x[1], x[2])
	# Every reading it gives over a dozen tries, as "none", "silent" or who was named.
	var given := func(s: String = "") -> Array:
		var seen: Dictionary = {}
		for i in 12:
			var e: Dictionary = PS.generate_bluff_reading(w, n, w.evil_plan, s, mate, []).get("entry", {})
			var ids: Array = e.get("data", {}).get("statements", []).map(func(x): return x.source)
			ids.sort()
			seen["silent" if e.is_empty() else "none" if e.data.mode == "none_false" else ",".join(PackedStringArray(ids))] = true
		return seen.keys()
	var both := func(x, y) -> Array:
		var ids: Array = [x.id, y.id]
		ids.sort()
		return [",".join(PackedStringArray(ids))]
	var think := func(who, chance: float) -> void:   # how sure every good person is that they're evil, as their last look at the evidence left it
		for m in w.living_good():
			var weighed: Dictionary = m.get_meta(Doubt.META, {}).duplicate()
			weighed["posterior"] = weighed.get("posterior", {}).merged({who.id: chance}, true)
			m.set_meta(Doubt.META, weighed)
	for m in [mate, demon]:
		think.call(m, 0.3)
	var nominate := func(who, times: int) -> void:
		for i in times:
			w.public_log.append({"kind": "nomination", "by": c.id, "subjects": [who.id], "day": w.day, "data": {}})

	# 1. Bussing.
	var lie: Array = [mate, out.call(mate, a), true]
	hear.call([lie, [a, home.call(a), false]])
	check(not PS.given_up(w, n, mate) and given.call() == ["silent"], "a teammate nobody suspects isn't given up on; its lie out, and one good person heard, it has nothing to say")
	w.executed_today = mate.id
	check(given.call() == both.call(mate, a), "hanged that day, its lie goes beside a good person's words")
	hear.call([lie, [frame, home.call(frame), false], [a, home.call(a), false]])
	roll[0] = 0.74
	check(given.call(frame.id).all(func(x): return mate.id in x), "that comes before its frame, most of the time")
	roll[0] = 0.76
	check(given.call(frame.id) == both.call(frame, a), "the rest of the time, the frame")
	roll[0] = 0.0
	hear.call([[mate, home.call(mate), false], [a, home.call(a), false], [frame, home.call(frame), false]])
	check(given.call(frame.id) == both.call(frame, a), "nothing false from the teammate, nothing to bus it with")
	w.executed_today = ""
	hear.call([lie, [a, home.call(a), false]])
	nominate.call(mate, 12)
	check(Evil.badly_exposed(w, mate) and not PS.given_up(w, n, mate), "talk against a living Minion isn't enough")
	think.call(mate, 0.74)
	check(not PS.given_up(w, n, mate), "nor is a town not quite sure of it")
	think.call(mate, 0.76)
	check(PS.given_up(w, n, mate) and given.call() == both.call(mate, a), "once the town is nearly sure of it, it's given up on too")
	think.call(demon, 0.95)
	check(not PS.given_up(w, n, demon), "never the Demon")
	var was: String = mate.role
	mate.role = "scion"   # set by hand: the deal was chosen for Minions that are not one
	check(not PS.given_up(w, n, mate), "nor a Scion")
	mate.role = was
	check(not PS.given_up(w, mate, mate), "nor itself")
	var bus: Dictionary = PS.generate_bluff_reading(w, n, w.evil_plan, "", mate, []).entry
	bus["role"] = "psychologist"
	bus["day"] = w.day
	var judged: Dictionary = Check.assess(w, n, bus)
	check(not judged.is_empty() and not judged.before.has(mate.id) and judged.before.has(demon.id), "the check on made-up readings lets it point at the one it gives up, and still minds the rest")
	bus.erase("bused")
	check(Check.assess(w, n, bus).before.has(mate.id), "without that it would count against the lie")
	hear.call([[frame, home.call(frame), false], [mate, home.call(mate), false]])
	var other_pair: Dictionary = PS.generate_bluff_reading(w, n, w.evil_plan, frame.id, mate, []).entry
	check(given.call(frame.id) == both.call(frame, mate) and not other_pair.has("bused"), "a living teammate named for any other reason is still checked")

	# 2. The frame, beside whoever the town talks against least.
	nominate.call(a, 2)
	hear.call([[frame, home.call(frame), false], [a, home.call(a), false], [b, home.call(b), false]])
	check(given.call(frame.id) == both.call(frame, b), "its frame's words go beside those of whoever the town trusts most")

	# 3. "Nothing was false".
	hear.call([[a, home.call(a), false], [b, home.call(b), false]])
	for x in [[1, 0.24, true], [1, 0.26, false], [2, 0.09, true], [2, 0.11, false]]:
		w.day = x[0]
		for h in n.heard_statements:
			h.day_heard = w.day
		roll[0] = x[1]
		check(given.call() == (["none"] if x[2] else both.call(a, b)), "Day %d, at a draw of %.2f: %s" % [x[0], x[1], "nothing was false" if x[2] else "two good people"])
	w.day = 2
	roll[0] = 0.0
	think.call(mate, 0.3)   # so there's no bussing it here
	hear.call([lie, [a, home.call(a), false], [b, home.call(b), false]])
	check(given.call() == both.call(a, b), "never once a teammate's lie is among what it heard")
	roll[0] = 0.99
	hear.call([[a, home.call(a), false], [mate, home.call(mate), false]])
	check(given.call() == ["none"], "with only one good person heard and no lie out, nothing was false")

	# 4. Two good people. Injected, and not a night the game could deal: `a` and `b` both give a Seer's reading, whatever
	# gifts they hold. The ranking looks only at a statement's kind and whom it speaks against, never at its speaker's
	# gift, and the same words from each person leave nothing else to set them apart (Codex on #1747).
	var hurts: Array = [a, seer.call(a, demon, b), false]
	var other: Array = [b, seer.call(b, a, c), false]
	hear.call([[c, home.call(c), false], other, hurts])
	check(given.call() == both.call(a, b), "words that hurt evil, then a reading, before a night at home")
	hear.call([[c, home.call(c), false], [b, out.call(b, demon), false], [a, seer.call(a, b, c), false]])
	check(given.call() == both.call(a, b), "a sighting of someone evil counts as well")
	hear.call([hurts, [a, out.call(a, demon), false], [c, home.call(c), false]])
	check(given.call() == both.call(a, c), "two people, not one twice")
	hear.call([hurts])
	check(given.call() == ["silent"], "one statement heard, no reading")
	print("Psychologist's bluff: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
