## Spared suspicion, evil's half (docs/design/spared_suspicion.md; Michael, Dec 13):
##   - Evil.spared_frame_nights counts the kill nights (a Demon victim) a living claimant has
##     survived since publicly claiming a gift worth killing, at most 2; none for a spent
##     first-night gift, and none before the claim;
##   - each morning the Demon-frame score leans SPARED_FRAME_LEAN x worth / 3.0 x those nights
##     toward them, never toward one whose reading evil knows named the Demon;
##   - the night spare on the Demon frame grows by SPARED_FRAME_NIGHT_GROWTH per such night,
##     never for a known accuser.
##   godot --headless --path . --script res://tools/test_spared_frame.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Evil = preload("res://sim/evil.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

## Two frames in play, and at least four good souls besides the claimant and two victims.
func _deal(g) -> Dictionary:
	var w = g.w
	if w.demon() == null or bool(w.evil_plan.get("one_frame", false)) or w.living_good().size() < 7:
		return {}
	return {"ok": true}

func _set_claim(w, s, role: String, day: int) -> void:
	s.claimed_role = role
	s.claim_public = true
	w.public_claims = w.public_claims.filter(func(pc): return str(pc.get("who", "")) != s.id)
	w.public_claims.append({"day": day, "who": s.id, "role": role})

func _kill(v, night: int, cause: String = "demon") -> void:
	v.alive = false
	v.death_day = night
	v.death_cause = cause
	v.loc = "dead"

func _kill_parts(w, id: String) -> Dictionary:
	Evil.choose_kill_target(w)
	for i in range(w.dlog.entries.size() - 1, -1, -1):
		var e: Dictionary = w.dlog.entries[i]
		if str(e.get("type", "")) == "think" and str(e.get("data", {}).get("topic", "")) == "kill_choice":
			return e["data"]["scores"].get(id, {}).get("parts", {})
	return {}

func _init() -> void:
	var found: Dictionary = Seeds.search(1, _deal, 10)
	check(not found.is_empty(), "a deal with two frames and enough good souls")
	if found.is_empty():
		print("Spared frame: %d checks, %d failures" % [checks, fails])
		quit(1)
		return
	var w = found.g.w
	var d = w.demon()
	var goods: Array = w.living_good()
	var s = goods[0]
	var v1 = goods[1]
	var v2 = goods[2]
	print("seed %d: claimant %s, victims %s and %s, Demon %s" % [found.seed, s.id, v1.id, v2.id, d.id])
	d.intel = {}
	_set_claim(w, s, "seer", 1)
	w.day = 3
	check(Evil.spared_frame_nights(w, s) == 0, "no kill nights yet: nothing")
	_kill(v1, 1)
	check(Evil.spared_frame_nights(w, s) == 1, "one Demon victim since the claim: one night")
	_kill(v2, 2)
	check(Evil.spared_frame_nights(w, s) == 2, "two Demon victims since the claim: two nights")
	var worth: float = Evil.kill_claim_value(w, s)
	check(worth > 0.0, "a Seer claim is worth killing (%.2f)" % worth)
	var want: float = Tuning.Evil.SPARED_FRAME_LEAN * worth / 3.0 * 2
	check(absf(Evil.spared_frame_lean(w, s) - want) < 0.001, "the morning lean is LEAN x worth / 3 x nights (%.3f)" % Evil.spared_frame_lean(w, s))
	# The frame's morning score carries it: the same table with the victims executed instead.
	var with_sp: float = float(Evil._frame_scores(w, "demon", "")["raw"].get(s.id, 0.0))
	v1.death_cause = "executed"
	v2.death_cause = "executed"
	var without: float = float(Evil._frame_scores(w, "demon", "")["raw"].get(s.id, 0.0))
	check(absf((with_sp - without) - want) < 0.001, "the Demon-frame score rises by the lean (%.3f vs %.3f)" % [with_sp, without])
	check(Evil.spared_frame_nights(w, s) == 0, "hangings aren't kill nights")
	v1.death_cause = "demon"
	v2.death_cause = "demon"
	# A claim made later counts only the kill nights after it.
	_set_claim(w, s, "seer", 2)
	check(Evil.spared_frame_nights(w, s) == 1, "a claim on day 2 counts only the second night")
	# A spent first-night gift is worth nothing to kill: no nights, no lean.
	_set_claim(w, s, "archivist", 1)
	check(Evil.spared_frame_nights(w, s) == 0 and Evil.spared_frame_lean(w, s) == 0.0, "a spent first-night gift: nothing")
	_set_claim(w, s, "seer", 1)
	# The night spare grows on the Demon frame.
	w.evil_plan["demon_frame"] = s.id
	if str(w.evil_plan.get("scapegoat", "")) == s.id:
		w.evil_plan["scapegoat"] = goods[3].id
	var parts: Dictionary = _kill_parts(w, s.id)
	var keep_want: float = Tuning.Evil.KILL_KEEP_SCAPEGOAT * (1.0 + Tuning.Evil.SPARED_FRAME_NIGHT_GROWTH * 2)
	check(absf(float(parts.get("keep_demon_frame", 0.0)) - keep_want) < 0.001, "the Demon frame is spared harder after two kill nights (%s)" % str(parts.get("keep_demon_frame", "none")))
	# A known accuser: no lean and no extra spare.
	d.intel["threat_test"] = {"kind": "threat", "about": s.id, "score": 1.0}
	check(Evil.spared_frame_lean(w, s) == 0.0, "never a lean toward one whose reading named the Demon")
	parts = _kill_parts(w, s.id)
	check(absf(float(parts.get("keep_demon_frame", 0.0)) - Tuning.Evil.KILL_KEEP_SCAPEGOAT) < 0.001, "a known accuser kept as the frame gets only the plain spare (%s)" % str(parts.get("keep_demon_frame", "none")))
	print("Spared frame: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
