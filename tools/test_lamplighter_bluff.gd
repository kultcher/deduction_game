## An evil Lamplighter bluff's count (Michael, Dec 21; playtest 73956: Bartholomew's counts were all
## over the place). Checks:
##   - the baseline is who evil can vouch for: living good souls with a claimed walking gift, the
##     Demon once it walks to kill, teammates whose bluff walks; never the bluffer;
##   - a claimed walker's death lowers it;
##   - the offset's direction is chosen once and kept while its reason holds (-1 to frame a claimed
##     walker), and the count is baseline plus offset;
##   - a planter whose own lamp count was none out plants no sighting of the scapegoat that night.
##   godot --headless --path . --script res://tools/test_lamplighter_bluff.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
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
	print("Lamplighter bluff counts: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## A 10-soul deal (setup only) with a living Minion (the bluffer), a living walking-killer Demon, and
## a good holder of a walking gift (the Night Watch, Confessor, Medium or Warden).
func _deal() -> Dictionary:
	return FixtureSeeds.search_deal(func(g):
		var w = g.w
		var d = w.demon()
		if d == null or C.is_day_demon(str(d.role)):
			return {}
		var minions: Array = w.living().filter(func(x): return x.is_evil() and x != d)
		var walkers: Array = w.living_good().filter(func(x): return str(x.role) in ["nightwatch", "confessor", "medium", "warden"])
		if minions.is_empty() or walkers.is_empty():
			return {}
		return {"ok": true, "bluffer": minions[0].id, "walker": walkers[0].id}, 10)


func _run() -> void:
	var found: Dictionary = _deal()
	if found.is_empty():
		check(false, "a deal with a Minion, a walking Demon and a good walking gift")
		return
	var w = found["g"].w
	var n = w.by_id[found["bluffer"]]
	var walker = w.by_id[found["walker"]]
	var plan: Dictionary = w.evil_plan
	var lamp = C.role_def("lamplighter")
	# Evil's bluffs as dealt, with this Minion bluffing the Lamplighter (set for the test: the deal
	# may have given it another gift to bluff).
	plan["bluffs"][n.id] = "lamplighter"
	for id in plan["bluffs"]:
		if id != n.id and lamp._walks(str(plan["bluffs"][id])):
			plan["bluffs"][id] = "clerk"  # no other walking bluff, so the counts below are exact (set for the test)
	w.day = 0
	check(lamp.claim_baseline(w, n, plan) == 0, "night 0, nothing claimed: no one to vouch for")
	w.day = 2
	check(lamp.claim_baseline(w, n, plan) == 1, "from the first kill night: the Demon walked")
	FixtureSeeds.inject_claim(walker, str(walker.role))
	check(lamp.claim_baseline(w, n, plan) == 2, "and a good soul's claimed walking gift (%s)" % walker.role)
	var off: Dictionary = lamp.bluff_offset(w, n, plan)
	check(int(off["offset"]) == -1 and str(off["reason"]) == "frame", "the offset frames the claimed walker: %s" % str(off))
	var e: Dictionary = lamp.generate_bluff_reading(w, n, plan, "", null, [])["entry"]
	check(int(e["data"]["count"]) == 1, "count: baseline 2, less 1: %s" % str(e.get("text", "")))
	check(lamp.bluff_offset(w, n, plan) == off, "asked again: the same direction")
	walker.alive = false
	check(lamp.claim_baseline(w, n, plan) == 1, "the claimed walker dies: the baseline drops with them")
	var off2: Dictionary = lamp.bluff_offset(w, n, plan)
	check(str(off2["reason"]) != "frame", "no claimed walker left to frame: the direction is chosen again (%s)" % str(off2))
	walker.alive = true

	# The Demon as the bluffer counts the killer an honest one would have met (Michael, Dec 27; playtest 69657), on the nights it
	# would have walked: from the first night, or night 0 for the Breathstealer, and never for the Hexer.
	var dm = w.demon()
	plan["bluffs"][dm.id] = "lamplighter"
	plan["bluffs"][n.id] = "clerk"
	walker.claim_public = false
	var real: String = dm.role
	for kind in [["demon", 0, 1], ["breathstealer", 1, 1], ["daykiller", 0, 0]]:
		dm.role = kind[0]   # injected: the same deal under each kind of Demon
		w.day = 0
		var first: int = lamp.claim_baseline(w, dm, plan)
		w.day = 2
		check(first == kind[1] and lamp.claim_baseline(w, dm, plan) == kind[2], "the %s bluffing it: %d out on night 0, %d on night 2 (%d, %d)" % [kind[0], kind[1], kind[2], first, lamp.claim_baseline(w, dm, plan)])
	dm.role = real
	check("with the killer" in str(lamp.generate_bluff_reading(w, dm, plan, "", null, [])["why"]), "and the log says why")
	plan["bluffs"][dm.id] = "clerk"
	plan["bluffs"][n.id] = "lamplighter"
	walker.claim_public = true

	# The Storyteller's broken Lamplighter reads the same baseline (Quill, Dec 21): never the truth,
	# baseline -1/0/+1 when evil has no count of its own, its offset kept from night to night. A good
	# soul taken as the broken Lamplighter (set for the test; the deal needn't hold one).
	var st = w.storyteller
	if st != null and st.is_active():
		var reader = w.living_good().filter(func(x): return x != walker)[0]
		var base: int = lamp.claim_baseline(w, reader, plan)
		var top: int = maxi(3, w.living().size() - 1)
		var truth: int = base  # a truth the baseline matches, so "never the truth" bites
		st.lamp_offsets.erase(reader.id)
		var c1: int = lamp._broken_count(w, reader, truth, top, st)
		check(c1 != truth, "a broken count is never the truth (%d vs %d)" % [c1, truth])
		if absi(c1 - base) <= 1:
			check(st.lamp_offsets.get(reader.id, 99) == c1 - base, "a plausible pick keeps its offset (%+d)" % (c1 - base))
		st.lamp_offsets[reader.id] = 1
		check(lamp._broken_count(w, reader, truth + 5, top, st) == base + 1, "the next night: the kept offset, baseline +1")
		st.lamp_offsets[reader.id] = 0
		check(lamp._broken_count(w, reader, base, top, st) != base, "a kept offset that would give the truth: chosen afresh, still not the truth")
	else:
		check(false, "the Storyteller is active in this deal")

	# A planter whose own lamp count that night was none out: no sighting of the scapegoat (playtest
	# 73956, seq 1061 and 1072). Its night-1 reading, injected as make_fake_info would leave it.
	n.info_log.append({"role": "lamplighter", "day": 1, "data": {"count": 0}, "text": "walking the lamps, I counted 0 others out", "fake": true, "shared": false})
	w.day = 2
	Evil.plan_daily_frame(w)
	var planted: Dictionary = plan.get("fake_sightings", {}).get("%s:1" % n.id, {})
	check(not (str(plan.get("daily_planter", "")) == n.id and str(planted.get("how", "")) == "street"), "counted none out: it plants no street sighting that night")
