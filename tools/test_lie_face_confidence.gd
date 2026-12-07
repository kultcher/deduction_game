## Lied about to its face, a stolen face scaled by Confidence (Michael, Dec 6): with a Changeling
## on the script, a listener told it was out on a night it spent at home lets the stolen face
## excuse the teller unless a roll on its Confidence and its trust in the teller sets the face
## aside (LieGuilt.sets_face_aside, Michael, Dec 7): set aside, "I was home, you're lying"; kept,
## the judge's doubt stands.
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
	me.npc_trust[t2.id] = 0.0 if conf >= 1.0 else 0.6  # a confident listener and a teller it doesn't trust: set aside
	Social._deliver(w, t1, me, {"kind": "sighting", "about": me.id, "block": "market", "day": 1, "from": t1.id, "key": "sighting:%s:1:a" % me.id})
	var rf: Dictionary = LieGuilt.reading_false(w, me, t2.id, {"kind": "sighting", "day": 1, "block": "market"})
	Social._deliver(w, t2, me, {"kind": "sighting", "about": me.id, "block": "market", "day": 1, "from": t2.id, "key": "sighting:%s:1:b" % me.id})
	var e: Array = w.dlog.entries.filter(func(x): return x.get("type", "") == "npc_trust" and x.get("actor", "") == me.id and x.get("target", "") == t2.id and x.get("data", {}).get("why", "") == "caught_lying")
	return {"rf": rf, "guilt": float(e[-1].data.get("guilt", -1.0)) if not e.is_empty() else -1.0}


func _main() -> void:
	# The roll: chance = Confidence x 2 x (1 - trust in the teller), decided once per lie.
	var w0 = Game.new()
	w0.detailed_logging = false
	w0.new_case(Seeds.SEEDS_FROM, 7)
	var lis = w0.w.living_good()[0]
	var ids: Array = w0.w.npcs.filter(func(m): return m != lis).map(func(m): return m.id)
	var rate := func(conf: float, trust: float) -> float:
		lis.traits["confidence"] = conf
		lis.dialogue_memory.clear()
		var hits: int = 0
		var trials: int = 0
		for t in ids:
			lis.npc_trust[t] = trust
			for night in range(40):
				trials += 1
				if LieGuilt.sets_face_aside(w0.w, lis, t, night):
					hits += 1
		return float(hits) / float(trials)
	check(is_zero_approx(rate.call(0.0, 0.5)), "Confidence 0: the face is never set aside")
	check(is_zero_approx(rate.call(1.0, 1.0)), "a fully trusted teller: never set aside")
	check(is_equal_approx(rate.call(0.6, 0.0), 1.0), "a confident listener and a distrusted teller: always")
	var neutral: float = rate.call(0.6, 0.5)
	var trusted: float = rate.call(0.6, 0.8)
	check(absf(neutral - 0.6) < 0.06 and absf(trusted - 0.24) < 0.06, "Confidence 0.6: about 60%% of lies from a neutral teller (%.2f), 24%% from a trusted one (%.2f)" % [neutral, trusted])
	lis.dialogue_memory.clear()
	lis.traits["confidence"] = 0.6
	lis.npc_trust[ids[1]] = 0.5
	var first: bool = LieGuilt.sets_face_aside(w0.w, lis, ids[1], 3)
	lis.npc_trust[ids[1]] = 0.0
	check(LieGuilt.sets_face_aside(w0.w, lis, ids[1], 3) == first, "decided once: the same lie keeps its answer after trust moves")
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
