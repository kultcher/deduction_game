## Smarter evil 3.2, Poison rather than kill a strong ongoing gift (Michael, Dec 20;
## docs/design/smarter_evil.md; Evil.update_poison_keep). Checks:
##   - the "clears" case (enough true clears shared) and the "wrong" case (a false reading from a
##     night its own Poisoner poisoned them); neither before;
##   - one commit draw per claimant, remembered: a "no" is never drawn again;
##   - committed: the Poisoner leans to them, the Demon spares them; with the Poisoner dead, neither;
##   - broken off when a reading from a poisoned night still came out true against evil;
##   - a soul evil takes for Delusional is left alone.
##   godot --headless --path . --script res://tools/test_poison_keep.gd
extends SceneTree

const Evil = preload("res://sim/evil.gd")
const Tuning = preload("res://sim/tuning.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0
var draw_yes := true


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_run()
	print("Poison rather than kill: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## A 10-soul deal (setup only) with a living Poisoner and Demon, the Delusional on the script, a good
## Seer who isn't Delusional, and at least three other living good souls.
func _deal() -> Dictionary:
	return FixtureSeeds.search_deal(func(g):
		var w = g.w
		if w.demon() == null or w.living_with_role("poisoner") == null or not ("delusional" in w.case_script.secrets):
			return {}
		for n in w.living_good():
			if n.role == "seer" and n.secret_mod != "delusional" and w.living_good().size() >= 4:
				return {"ok": true, "holder": n.id}
		return {}, 10, FixtureSeeds.SEEDS_FROM, 400)


## A Seer reading the holder's gift could give, shared: on a pair of good souls ("no" is true, a
## "yes" false, as a poisoned gift could give), or on the Demon and a good soul ("yes" true).
## Injected into its log so the check doesn't wait on the night's draws.
func _reading(w, n, night: int, yes: bool, with_demon: bool = false) -> Dictionary:
	var others: Array = w.living_good().filter(func(x): return x != n).map(func(x): return x.id)
	var pair: Array = [w.demon_id, others[0]] if with_demon else [others[0], others[1]]
	var e := {"role": "seer", "day": night, "data": {"pair": pair, "yes": yes}, "text": "", "shared": true}
	n.info_log.append(e)
	return e


func _parts(w, topic: String, id: String) -> Dictionary:
	if topic == "kill_choice":
		Evil.choose_kill_target(w)
	else:
		Evil.choose_poison_target(w)
	for i in range(w.dlog.entries.size() - 1, -1, -1):
		var e: Dictionary = w.dlog.entries[i]
		if e.get("type", "") == "think" and e.get("data", {}).get("topic", "") == topic:
			return e["data"]["scores"].get(id, {}).get("parts", {})
	return {}


## The next night: the once-a-night update runs again.
func _next(w) -> void:
	w.day += 1
	w.dlog.day = w.day


func _run() -> void:
	var found: Dictionary = _deal()
	if found.is_empty():
		check(false, "a deal with a living Poisoner and Demon and a good Seer")
		return
	var w = found["g"].w
	var n = w.by_id[found["holder"]]
	# The commit draw comes out as each check needs (the scoped decision draws, #1016).
	w.decision_draw_override = func(_day, _phase, _who, topic, _target, _event, draw, _size):
		return (0.0 if draw_yes else 0.99) if topic == "poison_keep" else draw
	FixtureSeeds.inject_claim(n, "seer")
	_next(w)
	Evil.update_poison_keep(w)
	check(not w.evil_plan["poison_keep"].has(n.id), "a Seer with no readings shared: no case yet")

	# The clears case: two true "no"s.
	_reading(w, n, 1, false)
	_next(w)
	Evil.update_poison_keep(w)
	check(not w.evil_plan["poison_keep"].has(n.id), "one true clear: not yet (%d needed)" % Tuning.Evil.POISON_KEEP_MIN_CLEARS)
	_reading(w, n, 2, false)
	_next(w)
	draw_yes = false
	Evil.update_poison_keep(w)
	var rec: Dictionary = w.evil_plan["poison_keep"].get(n.id, {})
	check(rec.get("why", "") == "clears" and not bool(rec.get("on", true)), "two true clears: the case holds; the draw says no: %s" % str(rec))
	draw_yes = true
	_next(w)
	Evil.update_poison_keep(w)
	check(not bool(w.evil_plan["poison_keep"][n.id].get("on", false)), "a 'no' is remembered: never drawn again")

	# Fresh plan entry: the draw says yes.
	w.evil_plan["poison_keep"].erase(n.id)
	_next(w)
	Evil.update_poison_keep(w)
	check(Evil.kept_poisoned(w, n.id), "drawn yes: committed")
	var kp: Dictionary = _parts(w, "kill_choice", n.id)
	check(is_equal_approx(float(kp.get("kept_poisoned", 0.0)), Tuning.Evil.KILL_KEEP_POISONED), "the Demon spares them: %s" % str(kp))
	var pp: Dictionary = _parts(w, "poison_choice", n.id)
	check(is_equal_approx(float(pp.get("keep_poisoned", 0.0)), Tuning.Evil.POISON_KEEP_BONUS), "the Poisoner leans to them: %s" % str(pp))
	check(Tuning.Evil.POISON_KEEP_BONUS > Tuning.Evil.POISON_WARDEN_INFO, "the lean outweighs breaking a Warden's guard on an info claimant")

	# Broken off: poisoned tonight, and the reading still named the Demon truly.
	Evil.note_poisoned(w, n.id)
	_reading(w, n, w.day, true, true)
	_next(w)
	Evil.update_poison_keep(w)
	rec = w.evil_plan["poison_keep"][n.id]
	check(not bool(rec.get("on", true)) and rec.has("broken"), "a poisoned night's reading still named the Demon: broken off (%s)" % str(rec.get("broken", "")))
	kp = _parts(w, "kill_choice", n.id)
	check(not kp.has("kept_poisoned"), "and the Demon no longer spares them")

	# The wrong case: a fresh claimant record, a false reading from a poisoned night.
	n.info_log.clear()
	w.evil_plan["poison_keep"].erase(n.id)
	Evil.note_poisoned(w, n.id)
	_reading(w, n, w.day, true)
	_next(w)
	Evil.update_poison_keep(w)
	rec = w.evil_plan["poison_keep"].get(n.id, {})
	check(rec.get("why", "") == "wrong" and bool(rec.get("on", false)), "a false reading from a poisoned night: the wrong case, committed: %s" % str(rec))

	# Committed, then a false reading from an unpoisoned night is shared: evil takes them for
	# Delusional (3.1) and breaks off, since poison would change nothing (Codex on #1187).
	var unp: Dictionary = _reading(w, n, w.day, false, true)  # a 'no' on the Demon: false
	_next(w)
	Evil.update_poison_keep(w)
	rec = w.evil_plan["poison_keep"].get(n.id, {})
	check(not bool(rec.get("on", true)) and str(rec.get("broken", "")).contains("Delusional"), "taken for Delusional since committing: broken off (%s)" % str(rec.get("broken", "")))
	n.info_log.erase(unp)
	rec["on"] = true
	rec.erase("broken")
	rec.erase("broken_day")

	# A wrong poisoned reading alongside a poisoned one that still named the Demon truly: the evidence
	# that poison fails is already in, so no commitment (Codex on #1187).
	var keep_was: Dictionary = w.evil_plan["poison_keep"].get(n.id, {}).duplicate()
	w.evil_plan["poison_keep"].erase(n.id)
	Evil.note_poisoned(w, n.id)
	var hurt: Dictionary = _reading(w, n, w.day, true, true)
	_next(w)
	Evil.update_poison_keep(w)
	check(not w.evil_plan["poison_keep"].has(n.id), "a poisoned reading already named the Demon truly: no commitment drawn")
	n.info_log.erase(hurt)
	w.evil_plan["poison_keep"][n.id] = keep_was

	# The Poisoner dead: no one to keep them poisoned, so the Demon's spare lifts too.
	var p = w.living_with_role("poisoner")
	p.alive = false
	check(not Evil.kept_poisoned(w, n.id), "the Poisoner dead: not kept poisoned")
	p.alive = true

	# A false reading from an unpoisoned night: evil takes them for Delusional (3.1) and leaves them be.
	n.info_log.clear()
	w.evil_plan["poison_keep"].erase(n.id)
	_reading(w, n, w.day, false, true)  # a 'no' on the Demon: false
	_next(w)
	Evil.update_poison_keep(w)
	check(Evil.inferred_delusional(w, n) and not w.evil_plan["poison_keep"].has(n.id), "taken for Delusional: no case, poison would change nothing")
