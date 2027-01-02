## Vouching that somebody "told me before today" says something only if they told it in private, themselves, and the town didn't know before today
## (playtest 54238: Lian vouched for a claim the whole town had heard the day before; sim/mind_support.gd, confided_early).
## A real day-2 deal, found by set-up alone. The private telling goes through the game's own delivery; the trust between the two is placed, and the
## decision draws are steered (#1016) so that the supporter vouches if it can.
##   godot --headless --path . --script res://tools/test_vouch_confided.gd
extends SceneTree

const MindSupport = preload("res://sim/mind_support.gd")
const Social = preload("res://sim/social.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var fails = 0
var checks = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _steer(_day, _phase, _id, topic, _target, _event, _draw, _count):
	return 0.0 if topic == "support_vouch" else 1.0

func _pair(w) -> Array:
	var free: Array = w.living_good().filter(func(m): return not m.claim_public and not m.confided)
	return free.slice(0, 3)

func _init() -> void:
	var found: Dictionary = FixtureSeeds.search(2, func(g): return {"ok": true} if _pair(g.w).size() == 3 else {}, 10)
	_check(not found.is_empty(), "a ten-person town on day 2 with three good people yet to claim")
	if found.is_empty():
		_done()
		return
	var w = found.g.w
	var d = _pair(w)[0]
	var s = _pair(w)[1]
	var third = _pair(w)[2]
	s.known_claims.erase(d.id)
	_check(not _vouches(w, s, d), "told nothing, there's nothing to vouch for")
	# A day earlier, in private. Injected: the day is set back for the telling.
	w.day = 1
	Social._deliver(w, d, s, {"kind": "role_claim", "about": d.id, "from": d.id, "role": d.role, "key": "role_claim:" + d.id, "lie": false, "confide": true})
	w.day = 2
	_check(_vouches(w, s, d), "told in private the day before, it vouches")
	w.public_claims.append({"day": 2, "who": d.id, "role": d.role})   # as MindMeeting records a claim
	_check(_vouches(w, s, d), "and when the town has only heard today")
	w.public_claims[-1]["day"] = 1
	_check(not _vouches(w, s, d), "not when the town heard the day before too")
	w.public_claims.pop_back()
	s.known_claims[d.id]["via"] = third.id   # as a reading somebody else passed on leaves it
	_check(not _vouches(w, s, d), "nor when it came from somebody else")
	w.decision_draw_override = Callable()
	_done()

func _vouches(w, s, d) -> bool:
	w.decision_draw_override = Callable(self, "_steer")
	s.npc_trust[d.id] = 0.95
	s.suspicion[d.id] = 0.05
	var ctx: Dictionary = {"for_ids": [], "accused": 0, "spoken": [], "nominator": "", "case_facts": []}
	return str(MindSupport._choose_good(w, s, d, ctx).get("move", "")) == "vouch"

func _done() -> void:
	print("Vouch confided: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
