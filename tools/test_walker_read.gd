## Smarter evil 3.5, Reading an unclaimed walker (Michael, Dec 20; docs/design/smarter_evil.md;
## Evil.walker_gift_value). Checks:
##   - an unclaimed good soul the Demon saw out gets a kill bonus: the average claim worth of the
##     walking gifts it could hold, with the Unrequited weighed in at nothing;
##   - evil's bluffs (not in play) and gifts good souls have claimed drop out of the average;
##   - no bonus for its own Changeling's borrowed face, for hearsay, for a soul that has claimed a
##     gift, or for one that has claimed the Unrequited (its walks are explained).
##   godot --headless --path . --script res://tools/test_walker_read.gd
extends SceneTree

const Evil = preload("res://sim/evil.gd")
const C = preload("res://sim/content.gd")
const Burdens = preload("res://sim/burdens.gd")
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
	print("Reading an unclaimed walker: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _walking_good(sc) -> Array:
	return sc.town.filter(func(r): return C.role_def(r) != null and C.role_def(r).night_walk and str(C.ROLES.get(r, {}).get("align", "")) == "good")


## A 10-soul deal (setup only): a living Demon, the Unrequited on the script and no burden claim the
## Demon has heard of, and at least two walking good gifts on the script that aren't in evil's bluffs.
func _deal() -> Dictionary:
	return FixtureSeeds.search_deal(func(g):
		var w = g.w
		if w.demon() == null or not ("unrequited" in w.case_script.secrets) or w.living_good().size() < 4:
			return {}
		if _walking_good(w.case_script).filter(func(r): return not (r in w.bluffs)).size() < 2:
			return {}
		if Evil._unrequited_chance(w) <= 0.0:
			return {}  # the Demon has already heard a good soul claim a burden
		if w.living_good().any(func(o): return Evil.known_role(w.demon(), o) in _walking_good(w.case_script)):
			return {}  # nor told it of a walking gift, as a friend may before the first day
		return {"ok": true}, 10)


func _part(w, id: String) -> float:
	Evil.choose_kill_target(w)
	for i in range(w.dlog.entries.size() - 1, -1, -1):
		var e: Dictionary = w.dlog.entries[i]
		if e.get("type", "") == "think" and e.get("data", {}).get("topic", "") == "kill_choice":
			return float(e["data"]["scores"].get(id, {}).get("parts", {}).get("unclaimed_walker", 0.0))
	return 0.0


## The Demon's note of a glimpse, as gather_night_intel writes it. Injected: a real glimpse needs the
## Demon and this soul out on the same block the same night, which the check doesn't depend on.
func _glimpse(w, id: String, seen: bool, why: String = "saw them out on a test night") -> void:
	var d = w.demon()
	d.intel["walker:%s:%s" % [id, why]] = {"kind": "walker", "about": id, "score": 0.0, "why": why, "day": w.day, "from": d.id, "seen": seen}


func _run() -> void:
	var found: Dictionary = _deal()
	if found.is_empty():
		check(false, "a deal with the Unrequited on the script and two walking good gifts not bluffed")
		return
	var w = found["g"].w
	var sc = w.case_script
	# A good soul with no claim (and not one of the gifts that would make the walk obvious; any will do).
	var n = w.living_good().filter(func(x): return not x.claim_public)[0]
	check(_part(w, n.id) == 0.0, "never seen out: no bonus")

	_glimpse(w, n.id, false, "saw them out (its Changeling's borrowed face)")
	check(_part(w, n.id) == 0.0, "only its own Changeling's borrowed face: no bonus")
	_glimpse(w, n.id, false, "heard they were out")
	check(_part(w, n.id) == 0.0, "only hearsay: no bonus")
	# A teammate's own glimpse, pooled with the Demon (share_intel copies the note whole, its seen flag
	# included): hearsay to the Demon (Codex on #1206). Injected as share_intel would leave it.
	var d = w.demon()
	var mate_key: String = "walker:%s:a teammate saw them out" % n.id
	d.intel[mate_key] = {"kind": "walker", "about": n.id, "score": 0.0, "why": "a teammate saw them out", "day": w.day, "from": "a_teammate", "seen": true}
	check(_part(w, n.id) == 0.0, "a teammate's glimpse, shared: no bonus")
	d.intel.erase(mate_key)

	_glimpse(w, n.id, true)
	var wv: Dictionary = Evil.walker_gift_value(w, n)
	var expect_gifts: Array = _walking_good(sc).filter(func(r): return not (r in w.bluffs))
	var total: float = 0.0
	for r in expect_gifts:
		total += Evil.public_claim_value(r, w.day)
	var p_u: float = 1.0 / float(sc.secrets.size())
	var expect: float = snappedf(total / (expect_gifts.size() + p_u), 0.01)
	check(wv["gifts"].filter(func(r): return r != "unrequited") == expect_gifts and "unrequited" in wv["gifts"], "the gifts it could hold: the walking ones on the script, less the bluffs, and the Unrequited: %s" % str(wv["gifts"]))
	check(is_equal_approx(float(wv["value"]), expect), "worth their average, the Unrequited at nothing weighed 1 in %d: %.2f (expected %.2f)" % [sc.secrets.size(), float(wv["value"]), expect])
	check(is_equal_approx(_part(w, n.id), expect), "seen out, unclaimed: the kill bonus")
	for r in w.bluffs:
		check(not (r in wv["gifts"]), "a bluff (%s) isn't in play: out of the average" % r)

	# A good soul claims one of the walking gifts it could have been: that gift drops out. In a real
	# deal only its holder claims it; whoever holds it here, the claim is set as its holder's would be.
	var gift: String = expect_gifts[0]
	var holder = w.npcs.filter(func(x): return x.role == gift)
	if not holder.is_empty() and not holder[0].is_evil() and holder[0] != n:
		FixtureSeeds.inject_claim(holder[0], gift)
		w.public_claims.append({"day": w.day, "who": holder[0].id, "role": gift})
		check(not (gift in Evil.walker_gift_value(w, n)["gifts"]), "%s claimed by a good soul: out of the average" % gift)
		w.public_claims.pop_back()
		holder[0].claim_public = false

	# It claims a gift itself: no walker bonus (the claim is scored as a claim).
	var real: String = str(n.role)
	FixtureSeeds.inject_claim(n, real)
	check(_part(w, n.id) == 0.0, "it has claimed its gift: no walker bonus")
	n.claim_public = false

	# It has claimed the Unrequited: its walks are explained. Injected: only the holder claims it in
	# a real game, and this soul needn't be the holder.
	Burdens.claim(w, n, "unrequited", true, "test: claims the Unrequited")
	check(_part(w, n.id) == 0.0, "it has claimed the Unrequited: its walks are explained, no bonus")
