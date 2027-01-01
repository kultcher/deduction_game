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

	# One evil takes to be Delusional: a shared answer that is false, which nothing else explains.
	# (Day 2, since the deal already recorded its real day-1 reading.)
	FixtureSeeds.inject_claim(dowser, "dowser")
	var goods: Array = w.living_good().filter(func(x): return x != dowser and x.secret_mod != "marked")
	dowser.info_log.append({"role": "dowser", "day": 2, "phase": 0, "data": {"group": [goods[0].id, goods[1].id], "yes": true, "block": "market"}, "text": "", "shared": true})
	Evil.add_intel(w, p, "threat", dowser.id, 9.0, "told it of a reading against evil")
	check(Evil.poison_wasted_on(w, dowser) == "seems_delusional", "evil takes the Dowser to be Delusional")
	pick = Evil.choose_poison_target(w)
	check(pick != "" and pick != dowser.id and pick != clerk.id, "and the Poisoner goes elsewhere (%s)" % pick)

	# What it doesn't weigh, and the Demon does. A true count that points at evil, shared; and a public
	# accusation of the Demon. (Injected: a Delusional Dowser's count is never the true one. What's checked is
	# only which reasons each scoring counts, not how the reading came about.)
	dowser.info_log.clear()
	dowser.info_log.append({"role": "dowser", "day": 2, "phase": 0, "data": {"group": [w.demon_id, p.id], "yes": true, "block": "market"}, "text": "", "shared": true})
	w.public_event("accusation", [w.demon_id], dowser.id)
	Evil.choose_poison_target(w)
	var pp: Dictionary = _scores(w, "poison_choice")[dowser.id]["parts"]
	check(not pp.has("implicates_us") and not pp.has("publicly_against_us"), "neither counts for the Poisoner: %s" % str(pp))
	check(pp.has("info_claim"), "the gift they claim does")
	Evil.choose_kill_target(w)
	var kp: Dictionary = _scores(w, "kill_choice")[dowser.id]["parts"]
	check(kp.has("publicly_against_us") and not kp.has("implicates_us"), "for the Demon the accusation counts, and the shared reading doesn't (Michael, Dec 22): %s" % str(kp))
	check(not kp.has("gift_spent"), "nothing off for a gift that still works")
	# The same count told to the Demon itself gives nothing, claimed before the town or not (Michael, Dec 23: this
	# ends #1300's exception). The gift it names is weighed as if claimed.
	var demon = w.demon()
	for k in demon.intel.keys():
		if str(demon.intel[k].get("about", "")) == dowser.id:
			demon.intel.erase(k)
	Evil.intel_from_share(w, demon, dowser, {"kind": "reading", "entry": dowser.info_log[-1], "about": "", "from": dowser.id, "key": "reading:test"})
	Evil.choose_kill_target(w)
	check(not _scores(w, "kill_choice")[dowser.id]["parts"].has("known_threat"), "told to the Demon in private too, the reading still doesn't count for a public claimant")
	dowser.claim_public = false
	Evil.choose_kill_target(w)
	var told: Dictionary = _scores(w, "kill_choice")[dowser.id]["parts"]
	check(not told.has("known_threat") and is_equal_approx(float(told.get("info_claim", 0.0)), float(kp["info_claim"])), "nor for someone who hasn't claimed: the gift it names counts as a public claim of it does (%s)" % str(told))
	dowser.claim_public = true
	check(is_equal_approx(float(_scores(w, "kill_choice")[clerk.id]["parts"].get("gift_spent", 0.0)), Tuning.Evil.KILL_GIFT_SPENT), "the Clerk's used-up gift takes some off")
	clerk.claimed_role = "veteran"
	check(not Evil.gift_used_up(w, clerk), "a claimed Veteran is weighed by its own rules")
	clerk.claimed_role = "clerk"

	_in_private(w, p, clerk, dowser)

	# Nobody useful left: it still walks. Every other good soul is dead.
	for n in w.living_good():
		if n != clerk:
			w._kill(n)
	check(Evil.choose_poison_target(w) == clerk.id, "with only a spent gift left, it goes there")

func _forget(w, id: String) -> void:
	for m in w.evil_team():
		for k in m.intel.keys():
			if str(m.intel[k].get("about", "")) == id:
				m.intel.erase(k)

## What evil hears in private counts as it would in public, no more and no less (Michael, Dec 23).
func _in_private(w, p, clerk, dowser) -> void:
	var d = w.demon()
	var kill: Callable = func(id): Evil.choose_kill_target(w); return _scores(w, "kill_choice")[id]["parts"]
	var visit: Callable = func(id): Evil.choose_poison_target(w); return _scores(w, "poison_choice")[id]
	# A gift told in private is weighed, and spent, as one claimed.
	var in_public: Dictionary = {"k": kill.call(clerk.id), "p": visit.call(clerk.id)}
	clerk.claim_public = false
	clerk.claimed_role = ""
	w.public_claims = w.public_claims.filter(func(pc): return pc.who != clerk.id)
	_forget(w, clerk.id)
	check(not visit.call(clerk.id).has("wasted"), "the Poisoner that has heard no claim takes the gift for a live one")
	for m in [d, p]:
		Evil.intel_from_share(w, m, clerk, {"kind": "role_claim", "role": "clerk", "from": clerk.id, "about": clerk.id})
	var k: Dictionary = kill.call(clerk.id)
	var v: Dictionary = visit.call(clerk.id)
	for part in ["info_claim", "gift_spent", "known_threat"]:
		check(k.get(part, 0.0) == in_public.k.get(part, 0.0), "the Clerk's gift told in private: the Demon's %s is as if claimed (%s)" % [part, str(k.get(part, 0.0))])
	check(v.get("wasted", "") == "gift_spent" and v.parts.get("info_claim", 0.0) == in_public.p.parts.get("info_claim", 0.0) and not v.parts.has("known_threat"), "and the Poisoner takes it for spent: %s" % str(v))
	# Told a teammate, who passes it on.
	_forget(w, clerk.id)
	Evil.intel_from_share(w, d, clerk, {"kind": "role_claim", "role": "clerk", "from": clerk.id, "about": clerk.id})
	check(Evil.known_role(p, clerk) == "" and Evil.known_role(d, clerk) == "clerk", "told the Demon alone, the Poisoner doesn't know")
	Evil.share_intel(w, d, p, "test")
	check(Evil.known_role(p, clerk) == "clerk", "until they next confer")
	# Someone else's word for it isn't their claim.
	_forget(w, clerk.id)
	Evil.intel_from_share(w, d, dowser, {"kind": "role_claim", "role": "clerk", "from": clerk.id, "about": clerk.id})
	check(Evil.known_role(d, clerk) == "", "a third person naming their gift isn't a claim")

	var teller = w.living_good().filter(func(x): return x != clerk and x != dowser and not x.claim_public and Evil.public_hostility(w, x) == 0.0)[0]
	_forget(w, teller.id)
	# A sighting of evil counts the same for the Demon however it was told, and never for the Poisoner.
	for m in [d, p]:
		Evil.intel_from_share(w, m, teller, {"kind": "sighting", "about": d.id, "block": d.home_block, "day": 1, "from": teller.id})
	check(kill.call(teller.id).get("known_threat", 0.0) == 2.0 and not visit.call(teller.id).parts.has("known_threat"), "having seen the Demon out: for the kill alone")
	_forget(w, teller.id)
	# A hint, and a vague unease, give nothing.
	Evil.intel_from_share(w, d, teller, {"kind": "role_hint", "package": "watchers", "from": teller.id, "about": teller.id})
	Evil.intel_from_share(w, d, teller, {"kind": "unease", "about": d.id, "from": teller.id})
	k = kill.call(teller.id)
	check(not k.has("known_threat") and not k.has("publicly_against_us"), "a hint at a gift and a vague unease give nothing")
	# A firm suspicion of evil is one public accusation, once, and not again once it's made before the town.
	for i in 2:
		Evil.intel_from_share(w, d, teller, {"kind": "opinion", "about": d.id, "from": teller.id})
	var firm: float = float(kill.call(teller.id).get("publicly_against_us", 0.0))
	check(is_equal_approx(firm, Tuning.Evil.KILL_HOSTILITY_SCALE), "\"I suspect\" one of evil, told in private, is one accusation (%.2f)" % firm)
	w.public_event("accusation", [d.id], teller.id)
	check(is_equal_approx(float(kill.call(teller.id).get("publicly_against_us", 0.0)), firm), "and said before the town too, still one")
