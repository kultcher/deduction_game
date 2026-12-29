## What a broken Gravedigger's reading says of a hanged good person (Michael, Dec 28; docs/roles/gravedigger.md, Part 1):
##   - the Minion it names is the one a reading the town heard has already tied to them, if there is one;
##   - a good role it names makes them look like they lied for good reasons: hiding a valuable gift, or baiting the Demon.
##   godot --headless --path . --script res://tools/test_gravedigger_broken.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Evil = preload("res://sim/evil.gd")
const SafetyLie = preload("res://sim/safety_lie.gd")
const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	_run()
	print("A broken Gravedigger: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## `n` claims its real gift before the town.
func _claims(w, n) -> void:
	Seeds.inject_claim(n, n.role)
	w.public_claims.append({"day": w.day, "who": n.id, "role": str(n.role)})


## Every role a broken gift says the hanged `ex` was. Injected: the hanging and the poison, to look at the reading alone.
func _said(w, digger, ex, lean: String, n: int = 150) -> Array:
	w.storyteller.mode = lean
	w.storyteller.lean = lean
	ex.alive = false
	ex.death_day = w.day
	ex.death_cause = "executed"
	w.executed_today = ex.id
	digger.poisoned = true
	var out: Array = []
	for i in n:
		var r: String = str(C.role_def("gravedigger").generate_reading(w, digger, {}, Mind).data.role)
		if not r in out:
			out.append(r)
	digger.poisoned = false
	ex.alive = true
	ex.death_day = -1
	ex.death_cause = ""
	out.sort()
	return out


## A ten-person deal of a script with a good Gravedigger, an ordinary good person with one of `roles`, and whatever `more` asks for.
func _deal(roles: Callable, veteran_on: bool, more: Callable = Callable()) -> Dictionary:
	var sc := func():
		var s = ScriptDef.default_script()
		s.forced = ["gravedigger"]
		s.town = s.town.filter(func(r): return r != "veteran") + (["veteran"] if veteran_on else [])
		return s
	return Seeds.search_deal(func(g):
		var w = g.w
		var digger = w.living_with_role("gravedigger")
		if digger == null or digger.is_evil():
			return {}
		for m in w.living_good():
			if m != digger and m.secret_mod == "" and roles.call(str(m.role)):
				var extra: Dictionary = more.call(w, m) if more.is_valid() else {"ok": true}
				if not extra.is_empty():
					return {"digger": digger, "ex": m}.merged(extra)
		return {}, 10, Seeds.SEEDS_FROM, 300, sc)


func _run() -> void:
	var low := func(r): return not SafetyLie.worth_hiding(r) and r != "veteran"
	var minions := func(w, said): return said.filter(func(r): return r in w.case_script.minions)
	var gifts := func(w, said): return said.filter(func(r): return r in w.case_script.town)

	# A gift the Demon has little use for, claimed.
	var d: Dictionary = _deal(low, true, func(w, m):
		var o: Array = w.living_good().filter(func(x): return x != m and x.role != "gravedigger" and SafetyLie.worth_hiding(str(x.role)))
		return {"other": o[0]} if not o.is_empty() else {})
	check(not d.is_empty(), "a deal with a low-value gift to hang, and a valuable one beside it (setup only)")
	if not d.is_empty():
		var w = d.g.w
		w.day = 2
		_claims(w, d.ex)
		_claims(w, d.other)
		var said: Array = _said(w, d.digger, d.ex, "neutral")
		var good: Array = gifts.call(w, said)
		print("  the %s claimed: %s" % [d.ex.role, said])
		check(good.size() > 1 and good.all(func(r): return SafetyLie.worth_hiding(r)), "claimed a low-value gift: it names a valuable one, as if they'd hidden it")
		check(not str(d.other.role) in good and not "gravedigger" in good, "never one somebody else claims, nor the reader's own")
		check(not minions.call(w, said).is_empty() and not "revenant" in said, "or a Minion, as before, but not the Revenant")
		check(gifts.call(w, _said(w, d.digger, d.ex, "evil")).is_empty(), "leaning evil, always a Minion")

	# A valuable gift, claimed, with the Veteran on the script and unclaimed.
	var valuable := func(r): return SafetyLie.worth_hiding(r)
	d = _deal(valuable, true, func(w, _m):
		var vet = w.living_with_role("veteran")
		return {"vet": vet} if vet != null and not vet.is_evil() else {})
	check(not d.is_empty(), "a deal with a valuable gift to hang, and a real Veteran (setup only)")
	if not d.is_empty():
		var w = d.g.w
		w.day = 2
		check(gifts.call(w, _said(w, d.digger, d.ex, "neutral")).all(func(r): return SafetyLie.worth_hiding(r) and r != str(d.ex.role)), "claimed nothing: a valuable gift, as if kept back")
		_claims(w, d.ex)
		check(gifts.call(w, _said(w, d.digger, d.ex, "neutral")) == ["veteran"], "claimed a valuable gift: the Veteran, as if baiting the Demon")
		_claims(w, d.vet)
		var said: Array = _said(w, d.digger, d.ex, "neutral")
		check(gifts.call(w, said).is_empty() and not said.is_empty(), "but a Minion if someone living claims the Veteran (%s)" % [said])
	d = _deal(valuable, false)
	check(not d.is_empty(), "a deal with no Veteran on the script (setup only)")
	if not d.is_empty():
		d.g.w.day = 2
		_claims(d.g.w, d.ex)
		check(gifts.call(d.g.w, _said(d.g.w, d.digger, d.ex, "neutral")).is_empty(), "or if it isn't on the script")

	# An honest Archivist's real reading: the good person in its pair is tied to the Minion.
	d = _deal(func(_r): return true, true, func(w, m):
		var a = w.living_with_role("archivist")
		if a == null or a == m or a.is_evil() or a.info_log.is_empty():
			return {}
		var e: Dictionary = a.info_log[0]
		return {"archivist": a, "entry": e} if m.id in e.data.get("pair", []) and str(e.data.role) in w.case_script.minions else {})
	check(not d.is_empty(), "a deal whose Archivist read one of two people as a Minion, a good person among them (setup only)")
	if not d.is_empty():
		var w = d.g.w
		w.day = 2
		var named: String = str(d.entry.data.role)
		check(minions.call(w, _said(w, d.digger, d.ex, "evil")).size() > 1, "before the town hears it, any plausible Minion")
		Evil.note_told_town(w, d.archivist.id, d.entry)
		check(_said(w, d.digger, d.ex, "evil") == [named], "once it has, leaning evil, the one it named (the %s)" % named)
		check(minions.call(w, _said(w, d.digger, d.ex, "neutral")) == [named], "and otherwise no other Minion")
