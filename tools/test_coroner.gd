## The Coroner (docs/roles/coroner.md; Michael, Dec 25): it secretly chooses someone before a meeting, and the morning after they die learns their
## side and every role whose working ability chose them.
##   - it waits on the first day unless somebody claims a gift the town can't spare, in public or to it alone, and never a claimant it doubts;
##   - by the second day it chooses someone it trusts who has claimed nothing;
##   - the list is the game's own record, whatever anyone claims; an empty list is an answer;
##   - a hanging at that very meeting counts;
##   - it may tell one friend whom it chose, who keeps it quiet while the person lives.
## Deals are found by cast alone. Claims, trust and deaths are set, with the reason beside each.
##   godot --headless --path . --script res://tools/test_coroner.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const AbilityLog = preload("res://sim/ability_log.gd")
const Social = preload("res://sim/social.gd")
const Gifts = preload("res://sim/gifts.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_choosing()
	_reading()
	_confiding()
	print("Coroner: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## A sound Coroner and a Seer, on a script with both.
func _deal() -> Dictionary:
	var script := func():
		var sc = ScriptDef.default_script()
		sc.town.erase("sexton")
		sc.town.append("coroner")
		sc.forced = ["coroner", "seer"]
		return sc
	var f: Dictionary = FixtureSeeds.search_deal(func(g):
		var n = g.w.living_with_role("coroner")
		var s = g.w.living_with_role("seer")
		return {} if n == null or s == null or n.is_evil() or s.is_evil() or n.secret_mod != "" or s.secret_mod != "" else {"n": n, "s": s}, 10, FixtureSeeds.SEEDS_FROM, 200, script)
	if f.is_empty():
		return f
	f["w"] = f.g.w
	f.w.day = 1
	f.w.phase = C.EVENING
	# Placed: everyone thinks alike of everyone, so what's set below decides it.
	for m in f.w.npcs:
		f.n.npc_trust[m.id] = 0.5
	return f

func _choosing() -> void:
	var f: Dictionary = _deal()
	check(not f.is_empty(), "a sound Coroner and a Seer (setup only)")
	if f.is_empty():
		return
	var w = f.w
	var n = f.n
	var s = f.s
	check(n.info_log.is_empty() and n.coroner_target == "", "it knows nothing on the first night")
	w.open_meeting()
	check(n.coroner_target == "", "with nobody claiming anything on day 1, it waits")
	FixtureSeeds.inject_claim(s, "seer")
	n.suspicion[s.id] = 0.9   # placed: it doubts them
	w.open_meeting()
	check(n.coroner_target == "", "nor does it choose a claimant it doubts")
	n.suspicion[s.id] = 0.0
	w.open_meeting()
	check(n.coroner_target == s.id and n.coroner_day == 1, "a Seer it believes, it chooses")
	check(w.dlog.entries.any(func(e): return e.type == "coroner_choice" and e.actor == n.id and e.target == s.id), "logged, for the reveal")
	check(n.info_log.is_empty() and not w.public_log.any(func(e): return n.id in e.subjects), "and told to nobody")

	f = _deal()
	w = f.w
	n = f.n
	n.known_claims[f.s.id] = {"role": "seer", "readings": []}   # placed: told in private
	w.open_meeting()
	check(n.coroner_target == f.s.id, "one who has told it alone will do")

	f = _deal()
	w = f.w
	n = f.n
	var spent = w.living_good().filter(func(m): return m != n and m != f.s)[0]
	FixtureSeeds.inject_claim(spent, "clerk", true, "a gift that's already spent")
	w.open_meeting()
	check(n.coroner_target == "", "a gift already spent doesn't tempt it")
	w.day = 2
	var friend = w.living_good().filter(func(m): return m != n and m != spent)[0]
	n.npc_trust[friend.id] = 0.95
	n.npc_trust[spent.id] = 1.0
	n.suspicion[friend.id] = 0.0
	w.open_meeting()
	check(n.coroner_target == friend.id, "by day 2 it chooses someone it trusts who has claimed nothing")
	w.day = 3
	FixtureSeeds.inject_claim(f.s, "seer")
	w.open_meeting()
	check(n.coroner_target == friend.id and n.coroner_day == 2, "once a game")

## The morning after `x` dies.
func _morning(f: Dictionary, x) -> Dictionary:
	f.w.start_new_day()
	var got: Array = f.n.info_log.filter(func(e): return e.role == "coroner")
	return got[0] if got.size() == 1 else {}

func _reading() -> void:
	var f: Dictionary = _deal()
	var w = f.w
	var n = f.n
	var x = w.living_good().filter(func(m): return m != n and m != f.s and m.secret_mod == "")[0]
	n.coroner_target = x.id   # placed, with the day
	n.coroner_day = 1
	w.ability_log = []
	w.day = 1
	w.phase = C.NIGHT
	AbilityLog.note(w, f.s, [x.id])
	f.s.poisoned = true
	AbilityLog.note(w, f.s, [n.id])
	f.s.poisoned = false
	AbilityLog.note(w, w.demon(), [x.id])
	w._kill(x)
	check(not n.coroner_resolved, "it learns nothing on the night itself")
	var e: Dictionary = _morning(f, x)
	check(not e.is_empty() and int(e.day) == 2 and int(e.phase) == C.MORNING, "the morning after, one reading")
	if e.is_empty():
		return
	check(e.data == {"target": x.id, "chosen": 1, "align": "good", "roles": [str(w.demon().role), "seer"]}, "their side, and every role that chose them: %s" % str(e.data))
	check(e["true"] and Gifts.clears(e) == [x.id] and Gifts.implicated(e).is_empty(), "it speaks for them")
	print("  \"%s\"" % e.text)
	w.start_new_day()
	check(n.info_log.filter(func(q): return q.role == "coroner").size() == 1, "once")

	# Someone evil, hanged at the meeting straight after the choice, whom nothing ever chose.
	f = _deal()
	w = f.w
	n = f.n
	var m = w.evil_team().filter(func(q): return q.id != w.demon_id)[0]
	n.coroner_target = m.id
	n.coroner_day = 1
	w.ability_log = []
	w.begin_meeting()
	w.execute(m.id, {"by": "player", "yes": [], "player_yes": true})
	e = _morning(f, m)
	check(not e.is_empty() and e.data.align == "evil" and Gifts.implicated(e) == [m.id], "hanged at that very meeting, it reads evil")
	check(not e.is_empty() and e.data.has("roles") and e.data.roles.is_empty(), "with nothing having chosen them, the list is empty, and that's an answer")
	if not e.is_empty():
		print("  \"%s\"" % e.text)

func _confiding() -> void:
	var f: Dictionary = _deal()
	var w = f.w
	var n = f.n
	var def = C.role_def("coroner")
	var others: Array = w.living_good().filter(func(m): return m != n and m != f.s)
	var friend = others[0]
	var third = others[1]
	check(not def.maybe_confide(w, n, friend), "with nobody chosen, there's nothing to confide")
	n.coroner_target = f.s.id
	n.coroner_day = 1
	check(not def.maybe_confide(w, n, friend), "nor to someone it doesn't trust")
	n.npc_trust[friend.id] = 0.95
	n.npc_trust[third.id] = 0.95
	n.npc_trust[f.s.id] = 0.95
	check(not def.maybe_confide(w, n, f.s), "nor to the one it chose")
	var told := false
	for day in range(1, 40):   # its own draw, seeded by the day: found by trying the days
		w.day = day
		n.dialogue_memory.erase("coroner_weighed")
		if def.maybe_confide(w, n, friend):
			told = true
			break
	check(told, "a friend it trusts, sometimes")
	var h: Array = friend.hearsay.filter(func(q): return q.kind == "reading" and q.from == n.id)
	check(h.size() == 1 and h[0].entry.data == {"target": f.s.id, "chosen": 1, "assigned": true} and int(h[0].entry.day) == w.day, "a card of its own, dated when it's told")
	check(n.info_log.is_empty() and not def.maybe_confide(w, n, third), "only one, and nothing it would tell the town")
	check(not _passes(w, friend, third), "the friend keeps it quiet while the person lives")
	f.s.alive = false
	f.s.death_day = w.day
	f.s.death_cause = "demon"
	check(_passes(w, friend, third), "and may speak of it once they're dead")

func _passes(w, s, l) -> bool:
	for i in range(300):
		var it = Social._pick_item(w, s, l)
		if it is Dictionary and str(it.get("kind", "")) == "reading" and str(it.get("entry", {}).get("role", "")) == "coroner":
			return true
	return false
