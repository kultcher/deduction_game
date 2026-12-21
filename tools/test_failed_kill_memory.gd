## A failed kill's memory updates (Michael, Dec 21; playtest 73956: the Demon held its failed-kill
## penalty against Agnes all game, after the claimed Warden died and another soul claimed the
## Veteran; Evil.failed_kill_explained, believed_veteran). Checks:
##   - the penalty stands while a Warden suspect glimpsed at the door lives, or a Warden nobody has
##     claimed could still be in play;
##   - it lifts once the claimed Warden is dead and no other can be;
##   - another soul's Veteran claim rules the target out as the Veteran;
##   - a claimed Veteran whose one escape is spent carries no penalty.
##   godot --headless --path . --script res://tools/test_failed_kill_memory.gd
extends SceneTree

const Evil = preload("res://sim/evil.gd")
const Tuning = preload("res://sim/tuning.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_run()
	print("Failed kill memory: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## A 10-soul deal (setup only): a living Demon, the Warden on the script and not among evil's
## bluffs, and at least four other living good souls.
func _deal() -> Dictionary:
	return FixtureSeeds.search_deal(func(g):
		var w = g.w
		if w.demon() == null or not ("warden" in w.case_script.town) or "warden" in w.bluffs or w.living_good().size() < 4:
			return {}
		return {"ok": true}, 10)


func _parts(w, id: String) -> Dictionary:
	Evil.choose_kill_target(w)
	for i in range(w.dlog.entries.size() - 1, -1, -1):
		var e: Dictionary = w.dlog.entries[i]
		if e.get("type", "") == "think" and e.get("data", {}).get("topic", "") == "kill_choice":
			return e["data"]["scores"].get(id, {}).get("parts", {})
	return {}


func _run() -> void:
	var found: Dictionary = _deal()
	if found.is_empty():
		check(false, "a deal with the Warden on the script, not bluffed")
		return
	var w = found["g"].w
	var goods: Array = w.living_good()
	var target = goods[0]
	var warden = goods[1]
	var vet = goods[2]
	var plan: Dictionary = w.evil_plan
	# A failed attack on the target, a soul glimpsed at the door (as note_kill_result leaves them).
	plan["failed"] = [target.id]
	plan["warden_suspects"] = [warden.id]
	var p: Dictionary = _parts(w, target.id)
	check(is_equal_approx(float(p.get("failed_before", 0.0)), Tuning.Evil.KILL_FAILED_PENALTY), "the soul at the door lives: the penalty stands (%s)" % str(p))
	warden.alive = false
	p = _parts(w, target.id)
	check(p.has("failed_before"), "the one at the door dead, but a Warden nobody has claimed could still be out there: it stands")
	# The dead soul claimed the Warden (injected: its claim as the holder would make it).
	w.public_claims.append({"day": w.day, "who": warden.id, "role": "warden"})
	p = _parts(w, target.id)
	check(not p.has("failed_before") and p.has("failed_explained_away"), "the claimed Warden dead and none left to be: the penalty lifts (%s)" % str(p))
	warden.alive = true
	p = _parts(w, target.id)
	check(p.has("failed_before"), "the claimed Warden alive again: it stands again")
	warden.alive = false

	# Veteran: a failed attack with nobody in sight left the target a suspected Veteran; another
	# soul's Veteran claim rules that out.
	plan["vet_suspects"] = [target.id]
	check(Evil.believed_veteran(w, target), "a failed attack, nobody in sight: suspected the Veteran")
	w.public_claims.append({"day": w.day, "who": vet.id, "role": "veteran"})
	check(not Evil.believed_veteran(w, target), "another soul claims the Veteran: not this one")
	p = _parts(w, target.id)
	check(not p.has("failed_before") and not p.has("veteran_spent"), "and with no Warden left either, nothing holds it off: %s" % str(p))

	# A claimed Veteran whose one escape is spent: no penalty (it may already have worked).
	plan["failed"] = [vet.id]
	p = _parts(w, vet.id)
	check(p.has("veteran_spent") and not p.has("failed_before"), "a claimed Veteran attacked once: its escape is spent, no penalty (%s)" % str(p))
