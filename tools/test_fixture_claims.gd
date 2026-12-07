## The fixture helpers' light check on injected claims (tools/fixture_seeds.gd; Michael, Dec 7):
## a good soul handed another gift's claim is flagged unless the test gives a reason; its own
## gift, "none" and an evil soul's bluff are not.
extends SceneTree

const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks: int = 0
var fails: int = 0


func _check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + msg)


func _init() -> void:
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		return {"ok": true} if g.w.npcs.filter(func(m): return not m.is_evil()).size() >= 3 and not g.w.npcs.filter(func(m): return m.is_evil()).is_empty() else {}, 7)
	_check(not found.is_empty(), "found a 7-NPC deal")
	if found.is_empty():
		quit(1)
		return
	var w = found.g.w
	var goods: Array = w.npcs.filter(func(m): return not m.is_evil())
	var evil = w.npcs.filter(func(m): return m.is_evil())[0]
	var g0 = goods[0]
	var g1 = goods[1]
	var other_role: String = str(goods[2].role) if str(goods[2].role) != str(g0.role) else "seer"
	FixtureSeeds.claim_flags.clear()
	_check(FixtureSeeds.inject_claim(g0, str(g0.role)) == "" and FixtureSeeds.inject_claim(g1, "none") == "", "a good soul's own gift, or none, isn't flagged")
	_check(FixtureSeeds.inject_claim(evil, other_role) == "", "an evil soul's bluff isn't flagged")
	var flag: String = FixtureSeeds.inject_claim(g0, other_role)
	_check(flag != "" and FixtureSeeds.claim_flags.size() == 1 and g0.claimed_role == other_role and g0.claim_public, "a good soul claiming another gift is flagged, and the claim is still set (%s)" % flag)
	_check(FixtureSeeds.inject_claim(g1, other_role, true, "testing a confused claim") == "" and FixtureSeeds.claim_flags.size() == 1, "a deliberate one with a reason isn't")
	var issues: Array = FixtureSeeds.claim_issues(w)
	_check(issues.size() == 2, "claim_issues finds both good souls claiming another gift (%s)" % str(issues))
	_check(FixtureSeeds.claim_issues(w, {g0.id: "testing", g1.id: "testing"}).is_empty(), "and none it's told are deliberate")
	FixtureSeeds.claim_flags.clear()
	if fails == 0:
		print("test_fixture_claims: ALL %d CHECKS PASSED" % checks)
		quit(0)
	else:
		printerr("test_fixture_claims: %d/%d FAILED" % [fails, checks])
		quit(1)
