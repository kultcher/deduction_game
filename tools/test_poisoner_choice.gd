## Whom the Poisoner visits (Michael, Dec 22; playtest 32927, where it spent three nights on a spent gift;
## Evil.choose_poison_target, Evil.poison_wasted_on). Checks:
##   - someone the poison would do nothing to (a spent gift, or one evil takes to be Delusional) is chosen
##     only when nobody else is left, whatever they score;
##   - it always walks: with nobody useful left it still picks someone;
##   - accusing evil in public, a sighting of evil told to the town, or having shared a reading that points at
##     evil, counts for nothing here; the first two still count for the Demon's kill;
##   - the Demon takes some off for a gift used up for good, but not a Veteran's or a Sexton's.
##   godot --headless --path . --script res://tools/test_poisoner_choice.gd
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
	print("Whom the Poisoner visits: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## A 10-soul deal (setup only) with a living Poisoner and Demon, the Delusional on the script, and a good
## Clerk, and a good Dowser who really is Delusional, as only a broken gift gives a false count of 0.
func _deal() -> Dictionary:
	return FixtureSeeds.search_deal(func(g):
		var w = g.w
		if w.demon() == null or w.living_with_role("poisoner") == null or not ("delusional" in w.case_script.secrets):
			return {}
		var got := {}
		for n in w.living_good():
			if (n.role == "clerk" and n.secret_mod != "delusional") or (n.role == "dowser" and n.secret_mod == "delusional"):
				got[n.role] = n.id
		return {"ok": true, "clerk": got["clerk"], "dowser": got["dowser"]} if got.size() == 2 else {}, 10, FixtureSeeds.SEEDS_FROM, 300, func():
			var sc = preload("res://sim/script_def.gd").default_script()
			sc.forced = ["poisoner", "clerk", "dowser", "delusional"]
			return sc)


func _scores(w, topic: String) -> Dictionary:
	for i in range(w.dlog.entries.size() - 1, -1, -1):
		var e: Dictionary = w.dlog.entries[i]
		if e.get("type", "") == "think" and e.get("data", {}).get("topic", "") == topic:
			return e["data"]["scores"]
	return {}


func _run() -> void:
	var found: Dictionary = _deal()
	if found.is_empty():
		check(false, "a deal with a Poisoner, a Demon, a good Clerk and a Delusional Dowser")
		return
	var w = found["g"].w
	var p = w.living_with_role("poisoner")
	var clerk = w.by_id[found["clerk"]]
	var dowser = w.by_id[found["dowser"]]
	w.day = 2
	w.dlog.day = 2

	# A spent gift, with everything else against its holder.
	FixtureSeeds.inject_claim(clerk, "clerk")
	Evil.add_intel(w, p, "threat", clerk.id, 9.0, "told it of a reading against evil")
	check(Evil.poison_wasted_on(w, clerk) == "gift_spent", "a first-night gift is spent by night 2")
	var pick: String = Evil.choose_poison_target(w)
	var s: Dictionary = _scores(w, "poison_choice")
	var top: float = -99.0
	for id in s:
		if id != clerk.id:
			top = maxf(top, float(s[id]["total"]))
	check(float(s[clerk.id]["total"]) > top, "the Clerk scores highest (%.2f, next %.2f)" % [float(s[clerk.id]["total"]), top])
	check(pick != "" and pick != clerk.id, "and the Poisoner goes elsewhere (%s)" % pick)

	# One evil takes to be Delusional: a shared count that is false, which nothing else explains.
	# (Day 2, since the deal already recorded its real day-1 count.)
	FixtureSeeds.inject_claim(dowser, "dowser")
	var goods: Array = w.living_good().filter(func(x): return x != dowser and x.secret_mod != "marked")
	dowser.info_log.append({"role": "dowser", "day": 2, "phase": 0, "data": {"group": [goods[0].id, w.demon_id], "count": 0}, "text": "", "shared": true})
	Evil.add_intel(w, p, "threat", dowser.id, 9.0, "told it of a reading against evil")
	check(Evil.poison_wasted_on(w, dowser) == "seems_delusional", "evil takes the Dowser to be Delusional")
	pick = Evil.choose_poison_target(w)
	check(pick != "" and pick != dowser.id and pick != clerk.id, "and the Poisoner goes elsewhere (%s)" % pick)

	# What it doesn't weigh, and the Demon does. A true count that points at evil, shared; and a public
	# accusation of the Demon. (Injected: a Delusional Dowser's count is never the true one. What's checked is
	# only which reasons each scoring counts, not how the reading came about.)
	dowser.info_log.clear()
	dowser.info_log.append({"role": "dowser", "day": 2, "phase": 0, "data": {"group": [w.demon_id, p.id], "count": 2}, "text": "", "shared": true})
	w.public_event("accusation", [w.demon_id], dowser.id)
	Evil.choose_poison_target(w)
	var pp: Dictionary = _scores(w, "poison_choice")[dowser.id]["parts"]
	check(not pp.has("implicates_us") and not pp.has("publicly_against_us"), "neither counts for the Poisoner: %s" % str(pp))
	check(pp.has("info_claim"), "the gift they claim does")
	Evil.choose_kill_target(w)
	var kp: Dictionary = _scores(w, "kill_choice")[dowser.id]["parts"]
	check(kp.has("publicly_against_us") and not kp.has("implicates_us"), "for the Demon the accusation counts, and the shared reading doesn't (Michael, Dec 22): %s" % str(kp))
	check(not kp.has("gift_spent"), "nothing off for a gift that still works")
	# The same count told to the Demon itself: covered by the claim once it's public, not before (Codex on #1300).
	var demon = w.demon()
	for k in demon.intel.keys():
		if str(demon.intel[k].get("about", "")) == dowser.id:
			demon.intel.erase(k)
	Evil.intel_from_share(w, demon, dowser, {"kind": "reading", "entry": dowser.info_log[-1], "about": "", "from": dowser.id, "key": "reading:test"})
	Evil.choose_kill_target(w)
	check(not _scores(w, "kill_choice")[dowser.id]["parts"].has("known_threat"), "told to the Demon in private too, the reading still doesn't count for a public claimant")
	dowser.claim_public = false
	Evil.choose_kill_target(w)
	check(float(_scores(w, "kill_choice")[dowser.id]["parts"].get("known_threat", 0.0)) == 2.0, "for someone who hasn't claimed before the town, it does")
	dowser.claim_public = true
	check(is_equal_approx(float(_scores(w, "kill_choice")[clerk.id]["parts"].get("gift_spent", 0.0)), Tuning.Evil.KILL_GIFT_SPENT), "the Clerk's used-up gift takes some off")
	clerk.claimed_role = "veteran"
	check(not Evil.gift_used_up(w, clerk), "a claimed Veteran is weighed by its own rules")
	clerk.claimed_role = "clerk"

	# A sighting of evil told to the whole town: the Demon counts it, the Poisoner doesn't, until it's told in
	# private too (Michael, Dec 22).
	var teller = w.living_good().filter(func(x): return x != clerk and x != dowser)[0]
	var d = w.demon()
	for m in [d, p]:
		for k in m.intel.keys():
			if str(m.intel[k].get("about", "")) == teller.id:
				m.intel.erase(k)
	var item := {"kind": "sighting", "about": d.id, "block": d.home_block, "day": 1, "from": teller.id, "key": "saw:test"}
	for m in [d, p]:
		Evil.intel_from_share(w, m, teller, item, true)
	check(Evil.intel_threat(d, teller.id) == 2.0 and Evil.private_threat(p, teller.id) == 0.0, "told to the town: it counts for the Demon alone")
	Evil.intel_from_share(w, p, teller, item)
	check(Evil.private_threat(p, teller.id) == 2.0, "told the Poisoner in private as well: it counts")

	# Nobody useful left: it still walks. Every other good soul is dead.
	for n in w.living_good():
		if n != clerk:
			w._kill(n)
	check(Evil.choose_poison_target(w) == clerk.id, "with only a spent gift left, it goes there")
