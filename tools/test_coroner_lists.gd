## The Coroner's list when it's wrong, and when it's made up (docs/roles/coroner.md; Michael, Dec 25 and 26):
##   - a broken gift: three times in four the list is wrong, and about half of those times their side as well; otherwise it's all true;
##   - a wrong list is one the town could believe: the killer of someone who died at night stays on it, a list of several keeps something true, an
##     empty one gains a role, and there's never a second killer;
##   - leaning evil, with a lie to tell that helps evil, it's always told: an honest reader evil frames left out, or a teammate's gift added;
##   - never "evil" of someone the Demon killed or the town saw proven good;
##   - an evil bluffer says it chose whoever just died, and does the same and more: the Poisoner added or left out, someone hanged called evil;
##   - it keeps to a name it has given;
##   - the friend it told speaks up when the list is told; an evil one keeps quiet;
##   - it's worth killing until the town has heard its list.
## Deals are found by cast alone. Deaths, claims, readings and the record of who chose whom are set, with the reason beside each.
##   godot --headless --path . --script res://tools/test_coroner_lists.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
const Tuning = preload("res://sim/tuning.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const AbilityLog = preload("res://sim/ability_log.gd")
const Dialogue = preload("res://sim/dialogue.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const DRAWS = 400

var _found: Dictionary = {}   # where each deal was found, so it's searched for once
var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_broken()
	_leaning()
	_bluff()
	_friend()
	_worth()
	print("Coroner's lists: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## A good Coroner and Seer, a Poisoner and another good soul `x`, on day 2, with nothing on the record.
func _deal(coroner_dealt: bool = true) -> Dictionary:
	var script := func():
		var sc = ScriptDef.default_script()
		sc.town.erase("sexton")
		sc.town.append("coroner")
		sc.forced = ["coroner", "seer", "poisoner"] if coroner_dealt else ["seer", "poisoner"]
		return sc
	var f: Dictionary = FixtureSeeds.search_deal(func(g):
		var n = g.w.living_with_role("coroner")
		var s = g.w.living_with_role("seer")
		var p = g.w.living_with_role("poisoner")
		if s == null or p == null or (n != null) != coroner_dealt:
			return {}
		var rest: Array = g.w.living_good().filter(func(m): return not m in [n, s] and m.secret_mod == "" and m.role != "martyr")
		return {} if rest.size() < 3 or s.secret_mod != "" or (n != null and n.secret_mod != "") else {"n": n, "s": s, "p": p, "x": rest[0], "y": rest[1], "z": rest[2]}, 10, int(_found.get(coroner_dealt, FixtureSeeds.SEEDS_FROM)), 200, script)
	if f.is_empty():
		return f
	_found[coroner_dealt] = int(f.seed)
	f["w"] = f.g.w
	f.w.day = 2
	f.w.phase = C.MORNING
	f.w.ability_log = []
	f.w.evil_plan["scapegoat"] = ""   # set below where it matters
	f.w.evil_plan["demon_frame"] = ""
	return f

func _dies(f: Dictionary, m, how: String) -> void:
	m.alive = false
	m.death_cause = how
	m.death_day = f.w.day - 1

## `who` chose `m` on night 0, by a gift that worked.
func _chose(f: Dictionary, who, m) -> void:
	f.w.ability_log.append({"role": str(who.role), "by": who.id, "who": [m.id], "day": 0, "phase": C.NIGHT, "works": true, "why": ""})

## `m` claims the Seer before the town and tells a reading of `x`, true or made up.
func _reads(f: Dictionary, m, x, yes: bool = false) -> void:
	FixtureSeeds.inject_claim(m, "seer", true, "" if m.role == "seer" or m.is_evil() else "a reader")
	m.info_log.append({"role": "seer", "day": 0, "data": {"pair": [x.id, f.y.id], "yes": yes}, "text": "test", "shared": true, "fake": m.is_evil(), "true": not m.is_evil()})

func _lean(w, mode: String) -> void:
	w.storyteller.mode = mode
	var d: int = w.day
	w.day = 1
	w.storyteller.read_town(w)
	w.day = d

## `times` readings of the dead `x`, by a poisoned Coroner.
func _readings(f: Dictionary, x, times: int = DRAWS) -> Array:
	var out: Array = []
	f.n.poisoned = true
	for i in times:
		f.n.coroner_target = x.id
		f.n.coroner_day = 1
		f.n.coroner_resolved = false
		C.role_def("coroner").run_morning_gift(f.w, f.n)
		out.append(f.n.info_log.pop_back())
	return out

func _share(list: Array, of: Callable) -> float:
	return list.filter(of).size() / float(list.size())

func _broken() -> void:
	var f: Dictionary = _deal()
	check(not f.is_empty(), "a sound Coroner, a Seer and a Poisoner (setup only)")
	if f.is_empty():
		return
	var w = f.w
	var killers: Array = w.case_script.demons + ["maniac"]
	var dr: String = str(w.demon().role)
	for mode in ["off", "neutral"]:
		_lean(w, mode)
		# Killed by the Demon, and read by a Seer.
		f = _deal()
		w = f.w
		_lean(w, mode)
		_dies(f, f.x, "demon")
		_chose(f, w.demon(), f.x)
		_chose(f, f.s, f.x)
		var got: Array = _readings(f, f.x)
		var wrong: float = _share(got, func(e): return e.data.roles != [dr, "seer"])
		check(absf(wrong - Tuning.Storyteller.CORONER_BROKEN_WRONG) < 0.07, "%s: wrong three times in four (%.2f)" % [mode, wrong])
		check(got.all(func(e): return e.data.align == "good"), "%s: the Demon's victim never reads evil" % mode)
		check(got.all(func(e): return e.data.roles.filter(func(r): return r in killers) == [dr] and e.data.roles.size() == 2), "%s: the killer stays, and is the only one; one role is swapped" % mode)
		check(got.all(func(e): return e["true"] == (e.data.roles == [dr, "seer"])), "%s: and the record knows which were true" % mode)
	# Only the killer, and nothing at all.
	f = _deal()
	w = f.w
	_lean(w, "neutral")
	_dies(f, f.x, "demon")
	_chose(f, w.demon(), f.x)
	check(_readings(f, f.x).all(func(e): return dr in e.data.roles and e.data.roles.size() <= 2), "with only the killer to show, a wrong list adds one beside them")
	f = _deal()
	w = f.w
	_lean(w, "neutral")
	_dies(f, f.x, "executed")
	var none: Array = _readings(f, f.x)
	check(none.all(func(e): return e.data.roles.size() <= 1 and not e.data.roles.any(func(r): return r in killers or r in ["martyr", "revenant", "coroner"])), "with nothing to show, it adds one the town could believe")
	var side: float = _share(none, func(e): return e.data.align == "evil")
	check(absf(side - Tuning.Storyteller.CORONER_BROKEN_WRONG * Tuning.Storyteller.CORONER_BROKEN_SIDE) < 0.07, "someone good and hanged reads evil about half the times the list is wrong (%.2f)" % side)
	check(none.all(func(e): return e.data.align == "good" or not e.data.roles.is_empty()), "and never when the list is true")
	w.public_event("martyr_declared", [f.y.id, f.x.id], f.y.id, {"saved": true})   # injected: a Martyr's save proves them good
	check(_readings(f, f.x).all(func(e): return e.data.align == "good"), "nor once the town has seen them proven good")

func _leaning() -> void:
	var f: Dictionary = _deal()
	var w = f.w
	_lean(w, "evil")
	_dies(f, f.x, "demon")
	_chose(f, w.demon(), f.x)
	_chose(f, f.s, f.x)
	_reads(f, f.s, f.x)
	w.evil_plan["scapegoat"] = f.s.id
	var dr: String = str(w.demon().role)
	check(_readings(f, f.x, 60).all(func(e): return e.data.roles == [dr]), "leaning evil, it always leaves out an honest reader evil is framing")
	f = _deal()
	w = f.w
	_lean(w, "evil")
	_dies(f, f.x, "demon")
	_chose(f, w.demon(), f.x)
	_reads(f, f.p, f.x)
	check(_readings(f, f.x, 60).all(func(e): return e.data.roles == [dr, "seer"]), "or else adds the gift a teammate says it read them with")
	f = _deal()
	w = f.w
	_lean(w, "evil")
	_dies(f, f.x, "demon")
	_chose(f, w.demon(), f.x)
	var wrong: float = _share(_readings(f, f.x), func(e): return e.data.roles != [dr])
	check(absf(wrong - Tuning.Storyteller.CORONER_BROKEN_WRONG) < 0.07, "with no such lie, it's wrong as often as ever (%.2f)" % wrong)

## `f.p`, the Poisoner, bluffs the Coroner.
## Sets one draw, and any other to `rest` where given.
func _draw(w, topic: String, value: float, rest: float = -1.0) -> void:
	w.decision_draw_override = func(_d, _p, _who, t, _to, _e, draw, _n): return value if t == topic else (rest if rest >= 0.0 else draw)

func _liar(f: Dictionary) -> Dictionary:
	f.w.evil_plan["bluffs"][f.p.id] = "coroner"
	f.w.evil_plan.erase("coroner_bluff_resolved_" + f.p.id)
	f.p.info_log = f.p.info_log.filter(func(e): return e.role != "coroner" or e.data.get("assigned", false))
	C.role_def("coroner").run_morning_bluff(f.w, f.p)
	var got: Array = f.p.info_log.filter(func(e): return e.role == "coroner" and not e.data.get("assigned", false))
	return got[0] if not got.is_empty() else {}

func _bluff() -> void:
	var f: Dictionary = _deal(false)
	check(not f.is_empty(), "a Seer and a Poisoner, with no Coroner dealt (setup only)")
	if f.is_empty():
		return
	var w = f.w
	var dr: String = str(w.demon().role)
	check(_liar(f).is_empty(), "with nobody dead, it has no list")
	_dies(f, f.x, "demon")
	_chose(f, w.demon(), f.x)
	_draw(w, "coroner_bluff_tells", 0.65)
	check(_liar(f).is_empty(), "with nothing to gain, it sometimes says its person hasn't died")
	_draw(w, "coroner_bluff_tells", 0.64)
	var plain: Dictionary = _liar(f)
	check(not plain.is_empty() and plain.data == {"target": f.x.id, "chosen": 1, "align": "good", "roles": [dr]} and plain.fake and not plain["true"], "or tells what an honest Coroner would")
	w.decision_draw_override = Callable()
	# An honest reader evil is framing.
	_reads(f, f.s, f.x)
	w.evil_plan["scapegoat"] = f.s.id
	var e: Dictionary = _liar(f)
	check(not e.is_empty() and e.data.roles == [dr] and "Seer" in str(e.why), "it always has a list that leaves out an honest reader evil is framing: %s" % str(e.get("why", "")))
	w.evil_plan["scapegoat"] = ""
	# A teammate's bluff.
	f = _deal(false)
	w = f.w
	_dies(f, f.x, "demon")
	_chose(f, w.demon(), f.x)
	_reads(f, w.demon(), f.x)
	e = _liar(f)
	check(not e.is_empty() and e.data.roles == [dr, "seer"], "and one that backs a teammate's claimed reading")
	# What the dead person read. Injected: a Seer's "yes" on the Demon, then on someone good.
	f = _deal(false)
	w = f.w
	_dies(f, f.s, "demon")
	_chose(f, w.demon(), f.s)
	_reads(f, f.s, w.demon(), true)
	e = _liar(f)
	check(not e.is_empty() and "poisoner" in e.data.roles, "it puts the Poisoner on the list of someone whose reading hurts evil")
	f = _deal(false)
	w = f.w
	_dies(f, f.s, "demon")
	_chose(f, w.demon(), f.s)
	_chose(f, f.p, f.s)
	_reads(f, f.s, f.x, true)
	e = _liar(f)
	check(not e.is_empty() and not "poisoner" in e.data.roles and "Poisoner" in str(e.why), "and leaves off a real one, to back a reading that serves it: %s" % str(e.get("why", "")))
	# Hanged and good.
	f = _deal(false)
	w = f.w
	_dies(f, f.x, "executed")
	_draw(w, "coroner_bluff_calls_evil", 0.49)
	check(str(_liar(f).get("data", {}).get("align", "")) == "evil", "someone good and hanged it may call evil")
	w.public_event("martyr_declared", [f.y.id, f.x.id], f.y.id, {"saved": true})   # injected: proven good
	_draw(w, "coroner_bluff_calls_evil", 0.0, 0.0)
	check(str(_liar(f).get("data", {}).get("align", "")) == "good", "but not once they're proven good")
	w.decision_draw_override = Callable()
	# A name it has given. Injected: evil gives nobody a name today.
	f = _deal(false)
	w = f.w
	_dies(f, f.x, "demon")
	_chose(f, w.demon(), f.x)
	_reads(f, w.demon(), f.x)
	f.p.info_log.append({"role": "coroner", "day": 1, "data": {"target": f.y.id, "chosen": 1, "assigned": true}, "text": "test", "shared": true, "fake": true, "true": false})
	check(_liar(f).is_empty(), "having said it chose someone else, it can't claim whoever just died")
	_turned()

## A real Coroner turned by the Revenant's curse goes on claiming its own gift (maintenance report, Dec 28, A8). It chooses on day 1, as it can. In
## "list" its person dies that night, it learns the real list from its gift and tells the town, and the curse takes it that evening; otherwise the
## curse takes it on day 1. Either way `x` dies the night after. Set by hand: whom it chooses and tells, the deaths, and the curse falling on it.
func _turned() -> void:
	var def = C.role_def("coroner")
	for told in ["", "list", "x", "y"]:
		var f: Dictionary = _deal()
		var w = f.w
		w.day = 1
		w.phase = C.EVENING
		f.n.coroner_target = {"": f.y, "list": f.z, "x": f.x, "y": f.y}[told].id
		f.n.coroner_day = 1
		if told == "list":
			w.day = 2
			w.phase = C.MORNING
			_night_kill(f, f.z)
			check(def.run_morning_gift(w, f.n) and f.n.coroner_resolved, "(it learns its real list)")
			w.phase = C.EVENING
			w.open_meeting()
			MindMeeting._go_public(w, f.n, [], [], true)
			check(def._list_told(f.n), "(and tells the town)")
		elif told != "":
			def._confide_to(w, f.n, f.z.id)
		w.turn_evil(f.n, "test")
		w.day += 1
		w.phase = C.MORNING
		_night_kill(f, f.x)
		_draw(w, "coroner_bluff_tells", 0.0)
		var before: int = f.n.info_log.size()
		var gave: bool = def.run_morning_bluff(w, f.n)
		var want: bool = told in ["", "x"]
		check(gave == want and f.n.info_log.size() == before + int(want), "turned, %s" % {"": "having told nothing, it may make up a list", "list": "its real list told, it never gives a second",
			"x": "having told a friend it chose the one who died, it may make up theirs", "y": "having told a friend it chose someone else, it can't claim whoever just died"}[told])
		if told == "list":
			check(def.answer_gift_custom(w, f.n, false, 4, [], [], load("res://sim/mind.gd"), Callable(), Callable()).is_empty(), "nor, asked, says it won't tell whom it chose")
		w.decision_draw_override = Callable()

## The Demon came for `m` last night.
func _night_kill(f: Dictionary, m) -> void:
	_dies(f, m, "demon")
	var d = f.w.demon()
	f.w.ability_log.append({"role": str(d.role), "by": d.id, "who": [m.id], "day": f.w.day - 1, "phase": C.NIGHT, "works": true, "why": ""})

func _friend() -> void:
	for side in ["good", "evil"]:
		var f: Dictionary = _deal()
		var w = f.w
		var n = f.n
		var l = f.y if side == "good" else f.p
		n.coroner_target = f.x.id
		n.coroner_day = 1
		w.day = 1
		C.role_def("coroner")._confide_to(w, n, l.id)   # placed: whom it told
		w.day = 2
		_dies(f, f.x, "demon")
		_chose(f, w.demon(), f.x)
		C.role_def("coroner").run_morning_gift(w, n)
		w.open_meeting()
		var lines: Array = []
		var facts: Array = []
		MindMeeting._go_public(w, n, lines, facts, true)
		var card: Array = facts.filter(func(q): return str(q.get("via", "")) == l.id and q.get("data", {}).get("assigned", false))
		var spoke: bool = lines.any(func(q): return str(q.get("speaker", "")) == l.id)
		if side == "good":
			var said: String = Dialogue.voice_line(l.id, "coroner_vouch", "", {"coroner": n.name, "target": f.x.name, "day": "the first day"})
			check(said != "" and lines.any(func(q): return said in str(q.get("text", ""))), "in their own words: \"%s\"" % said)
			check(spoke and card.size() == 1 and card[0].public and f.x.id in card[0].subject, "the friend it told speaks up, with a card of its own")
		else:
			check(not spoke and card.is_empty() and w.dlog.entries.any(func(q): return q.type == "think" and q.actor == l.id and str(q.data.get("topic", "")) == "coroner_friend"), "an evil one keeps quiet, for a logged reason")

func _worth() -> void:
	var f: Dictionary = _deal()
	var w = f.w
	var n = f.n
	FixtureSeeds.inject_claim(n, "coroner")
	n.coroner_target = f.x.id
	n.coroner_day = 1
	check(Evil.claim_threat(w, n) == Tuning.Evil.KILL_INFO_CLAIM, "a claimed Coroner is worth killing")
	_dies(f, f.x, "demon")
	_chose(f, w.demon(), f.x)
	C.role_def("coroner").run_morning_gift(w, n)
	check(Evil.claim_threat(w, n) == Tuning.Evil.KILL_INFO_CLAIM and not Evil.gift_used_up(w, n) and Evil.gift_live_tonight(w, n), "still, with its person dead and its list untold")
	n.info_log[-1]["shared"] = true
	check(Evil.claim_threat(w, n) == 0.0 and Evil.gift_used_up(w, n) and not Evil.gift_live_tonight(w, n), "and not once the town has heard it")
