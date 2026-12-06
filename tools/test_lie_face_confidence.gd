## Lied about to its face, a stolen face scaled by Confidence (Michael, Dec 6): with a Changeling
## on the script, a listener told it was out on a night it spent at home lets the stolen face
## excuse the teller as far as its Confidence allows (LieGuilt.face_disregard). A diffident soul
## allows it in full, as its judge does; a confident one says "I was home, you're lying".
##   godot --headless --path . --script res://tools/test_lie_face_confidence.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const Social = preload("res://sim/social.gd")
const LieGuilt = preload("res://sim/lie_guilt.gd")
const Tuning = preload("res://sim/tuning.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	_main()
	print("Lie face confidence: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## A listener's guilt for a second teller of the same false sighting of it, at `conf`. The
## second glimpse is the one a stolen face explains (the first is told before any is on record).
func _second_guilt(seed_v: int, conf: float) -> Dictionary:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(seed_v, 7)
	var w = g.w
	w.day = 2
	var goods: Array = w.living_good()
	var me = goods[0]
	me.traits["confidence"] = conf
	me.history[w.time_key(1, C.NIGHT)] = "home:" + me.home_block
	var t1 = goods[1]
	var t2 = goods[2]
	me.npc_trust[t1.id] = 0.6
	me.npc_trust[t2.id] = 0.6
	Social._deliver(w, t1, me, {"kind": "sighting", "about": me.id, "block": "market", "day": 1, "from": t1.id, "key": "sighting:%s:1:a" % me.id})
	var rf: Dictionary = LieGuilt.reading_false(w, me, t2.id, {"kind": "sighting", "day": 1, "block": "market"})
	Social._deliver(w, t2, me, {"kind": "sighting", "about": me.id, "block": "market", "day": 1, "from": t2.id, "key": "sighting:%s:1:b" % me.id})
	var e: Array = w.dlog.entries.filter(func(x): return x.get("type", "") == "npc_trust" and x.get("actor", "") == me.id and x.get("target", "") == t2.id and x.get("data", {}).get("why", "") == "caught_lying")
	return {"rf": rf, "guilt": float(e[-1].data.get("guilt", -1.0)) if not e.is_empty() else -1.0}


func _main() -> void:
	var lo: float = Tuning.Social.LIE_FACE_CONFIDENCE_LOW
	var hi: float = Tuning.Social.LIE_FACE_CONFIDENCE_HIGH
	check(is_zero_approx(LieGuilt.face_disregard({"traits": {"confidence": lo}})) and is_equal_approx(LieGuilt.face_disregard({"traits": {"confidence": hi}}), 1.0)
		and is_equal_approx(LieGuilt.face_disregard({"traits": {"confidence": (lo + hi) / 2.0}}), 0.5), "Confidence sets how much of the face is set aside: none at LOW, all at HIGH, half between")
	# A deal whose second teller's glimpse a stolen face largely explains.
	var seed_v: int = -1
	for s in range(Seeds.SEEDS_FROM, Seeds.SEEDS_FROM + Seeds.SEEDS_COUNT):
		var probe: Dictionary = _second_guilt(s, 0.0)
		if float(probe.rf.get("face_share", 0.0)) >= 0.2:
			seed_v = s
			break
	check(seed_v >= 0, "found a deal where a stolen face explains a second glimpse (%d)" % seed_v)
	if seed_v < 0:
		return
	var low: Dictionary = _second_guilt(seed_v, 0.0)
	var high: Dictionary = _second_guilt(seed_v, 1.0)
	var p: float = float(high.rf.p_false)
	check(absf(low.guilt - p * (1.0 - float(low.rf.honest_share))) < 0.011, "a diffident listener allows the face in full, as its judge does (%.2f)" % low.guilt)
	check(absf(high.guilt - p * (1.0 - float(high.rf.honest_share) + float(high.rf.face_share))) < 0.011 and high.guilt > low.guilt + 0.15,
		"a confident one sets it aside: %.2f against %.2f" % [high.guilt, low.guilt])
