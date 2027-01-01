## Evil and the Dowser (Michael, Dec 24): its made-up answers, the frame they go to, and how evil, which
## knows its own team, judges a real Dowser's readings.
##   godot --headless --path . --script res://tools/test_dowser_bluff.gd
extends SceneTree
const Seeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Evil = preload("res://sim/evil.gd")
const EvilFrames = preload("res://sim/evil_frames.gd")
const FabricationCheck = preload("res://sim/fabrication_check.gd")
const FakeTruth = preload("res://sim/fake_truth.gd")
const Tuning = preload("res://sim/tuning.gd")
const Mind = preload("res://sim/mind.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

static func dealt_from():
	var s = ScriptDef.default_script()
	s.name = "Dowser bluff test"
	s.town = s.town.map(func(r): return "dowser" if r == "dowser" else r)
	return s

## The bluffer in the market with exactly these others, everyone else at home. Placed by hand: which crowd it meets is
## the town's choice, and what's tested is what it says of one.
func _stand(w, who, crowd: Array) -> void:
	for n in w.npcs:
		n.loc = "home"
	for n in [who] + crowd:
		n.loc = "bakery"
	who.dowsed_day = -1

func _bluff(w, who, crowd: Array, s: String) -> Dictionary:
	_stand(w, who, crowd)
	return C.role_def("dowser").generate_bluff_reading(w, who, w.evil_plan, s, null, []).entry

func _run() -> void:
	# Two Minions and an evil bluffer of the Dowser, which isn't in play.
	var found: Dictionary = Seeds.search(1, func(g):
		var frame: String = EvilFrames.frame(g.w, "minion")
		var df: String = EvilFrames.frame(g.w, "demon")
		var mins: Array = g.w.living().filter(func(m): return C.role_def("dowser").is_minion_now(g.w, m))
		if mins.size() != 2 or frame == "" or df == "" or frame == df or not "dowser" in g.w.bluffs:
			return {}
		return {"mins": mins, "frame": g.w.by_id[frame], "df": g.w.by_id[df]}, 10, 1, 120, dealt_from)
	check(not found.is_empty(), "a town with two Minions, two frames, and the Dowser among evil's bluffs")
	if found.is_empty():
		_done()
		return
	var w = found.g.w
	var liar = found.mins[0]
	var ally = found.mins[1]
	var fr = found.frame
	var good: Array = w.living_good().filter(func(n): return n != fr and n != found.df)
	check(EvilFrames.bluff_target(w, "dowser", true) == fr.id, "a made-up Dowser aims at the Minion frame")
	var e: Dictionary = _bluff(w, liar, [good[0], fr], fr.id)
	check(e.data.yes and e.data.group.size() == 2, "the frame in a small crowd: yes (%s)" % e.text)
	# How often it says yes of a crowd its frame isn't in, over 400 rolls.
	var rate := func(crowd: Array) -> float:
		return range(400).filter(func(_i): return _bluff(w, liar, crowd, fr.id).data.yes).size() / 400.0
	var small: float = float(Tuning.Roles.DOWSER.bluff_small_yes)
	for crowd in [good.slice(0, 2), good.slice(0, 3), [ally, good[0]]]:
		var r: float = rate.call(crowd)
		check(absf(r - small) < 0.07, "no frame among %d%s: yes about 1 time in 4 (%.2f)" % [crowd.size(), ", a Minion nobody suspects there" if ally in crowd else "", r])
	check(_bluff(w, liar, [ally, fr], fr.id).data.yes, "a Minion nobody suspects doesn't stop it")
	# Two good people accuse the ally before the town, as the public log records it.
	var before: int = w.public_log.size()
	for g in good.slice(0, 2):
		w.public_event("accusation", [ally.id], g.id)
	check(Evil.public_heat(w, ally) >= float(Tuning.Roles.DOWSER.ally_hot_heat), "(the town suspects the ally)")
	check(not _bluff(w, liar, [ally, fr], fr.id).data.yes, "one the town already suspects does")
	check(rate.call([ally, good[0]]) == 0.0, "nor does it ever say yes of that one and someone it isn't framing")
	check(rate.call([ally, fr, good[0], good[1]]) > 0.0, "but not in a crowd of four")
	w.public_log.resize(before)
	for crowd in [good.slice(0, 4), [ally] + good.slice(0, 3), [fr] + good.slice(0, 3)]:
		var r: float = rate.call(crowd)
		check(absf(r - float(Tuning.Roles.DOWSER.bluff_pad_prob)) < 0.07, "four people%s: no about 1 time in 4 (yes %.2f)" % [", a Minion there" if ally in crowd else ", its frame there" if fr in crowd else "", r])
	_stand(w, liar, [good[0]])
	check(C.role_def("dowser").generate_bluff_reading(w, liar, w.evil_plan, fr.id, null, []).is_empty(), "no crowd, no reading")
	# What it says of the frames.
	var no_df: Dictionary = {"role": "dowser", "day": w.day, "data": {"group": [found.df.id, good[0].id], "block": "market", "yes": false}}
	check(not EvilFrames.clears_demon_frame(w, no_df), "a 'no' about the Demon frame doesn't clear it: the Demon isn't read")
	check(EvilFrames.clears_demon_frame(w, {"role": "confessor", "day": w.day, "data": {"target": found.df.id, "good": true}}), "(a Confessor who found them good does)")
	# The same passed on by a Medium (Codex on #1401).
	var relayed := func(entry: Dictionary) -> Dictionary: return {"role": "medium", "day": w.day, "fake": true, "shared": true, "data": {"dead": good[2].id, "item": {"type": "reading", "entry": entry}}}
	check(not EvilFrames.clears_demon_frame(w, relayed.call(no_df)), "nor when a Medium passes it on")
	check(EvilFrames.clears_demon_frame(w, relayed.call({"role": "confessor", "day": w.day, "data": {"target": found.df.id, "good": true}})), "(a relayed one does)")
	# Injected: a told reading in the liar's log, to read back what evil has called someone.
	liar.info_log.append({"role": "dowser", "day": w.day, "fake": true, "shared": true, "data": {"group": [good[0].id, good[1].id, good[2].id], "block": "market", "yes": true}})
	check(EvilFrames.called_as(w, good[0].id) == "", "a 'yes' over three calls none of them a Minion")
	liar.info_log[-1].data.group = [good[0].id, good[1].id]
	check(EvilFrames.called_as(w, good[0].id) == "minion", "over two, it does")
	liar.info_log.pop_back()
	liar.info_log.append(relayed.call({"role": "dowser", "day": w.day, "data": {"group": [good[0].id, good[1].id, good[2].id], "block": "market", "yes": true}}))
	check(EvilFrames.called_as(w, good[0].id) == "", "nor a relayed one over three")
	liar.info_log.pop_back()
	# Evil judging a real one's reading.
	var judge := func(group: Array, y: bool) -> int: return FabricationCheck.believed_true(w, {"role": "dowser", "day": w.day, "data": {"group": group.map(func(m): return m.id), "yes": y}})
	check(judge.call([ally, good[0]], true) == 1 and judge.call([ally, good[0]], false) == 0, "evil knows a yes about its Minion is true")
	check(judge.call([w.demon(), good[0]], false) == 1 and judge.call([w.demon(), good[0]], true) == 0, "and that the Demon doesn't count")
	# Told before the town, a "no Minion" puts evil off framing them as a Minion, not as the Demon (Michael, Dec 24; maintenance report, Dec 28, A7).
	var Gifts = load("res://sim/gifts.gd")
	var no: Dictionary = {"role": "dowser", "day": w.day, "shared": true, "data": {"group": [good[0].id, good[1].id], "block": "market", "yes": false}}
	var passed: Dictionary = relayed.call(no)
	check(Gifts.clears_only(no) == "minion" and Gifts.clears_only(passed) == "minion", "a Dowser's 'no' clears of being a Minion only, a Medium's word of one too")
	var teller = good[2]
	teller.info_log = []
	var logged: int = w.public_log.size()
	w.open_meeting()
	Seeds.inject_claim(teller, "dowser", true, "stands in for the one real holder this town lacks")
	teller.info_log = [no.merged({"shared": false, "true": true, "text": "test"}, true)]
	load("res://sim/mind_meeting.gd")._go_public(w, teller, [], [], true)
	var ev: Array = w.public_log.slice(logged).filter(func(x): return x.kind == "clear")
	check(ev.size() == 1 and ev[0].get("data", {}).get("minion_only", false), "the town's record says so")
	var score := func(kind: String) -> float: return float(Evil._frame_scores(w, kind, "").raw.get(good[0].id, 0.0))
	var with_it: Array = [score.call("demon"), score.call("minion")]
	w.public_log.erase(ev[0])
	# Either way it cools the town's suspicion a little; what it no longer does is make them a dead end as the Demon.
	var off_demon: float = score.call("demon") - with_it[0]
	var off_minion: float = score.call("minion") - with_it[1]
	check(is_equal_approx(off_minion - off_demon, Tuning.Evil.SCAPEGOAT_CLEAR_PENALTY), "so they're a dead end for evil to frame as a Minion, not as the Demon")
	var by = w.living_good().filter(func(m): return m != teller and m != good[0] and m != good[1])[0]
	for m in w.npcs:
		by.npc_trust[m.id] = 0.9 if m == teller else 0.1   # only the teller's word counts with them
	by.suspicion[teller.id] = 0.05
	check(load("res://sim/mind_support.gd").heard_reason_for(w, by, good[0], {}).get("key", "") != "back_reading_for", "and nobody takes it as speaking for them")
	var t: Dictionary = FakeTruth.judge(w, "dowser", {"group": [ally.id, good[0].id], "yes": true}, liar.id, w.day)
	check(bool(t.get("truth", false)), "the sweep's truth counter agrees")
	_done()

func _done() -> void:
	print("Dowser bluff: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
