## Michael's Dec 6 systems batch, evil and nominations:
##   1. Better hanged than killed: someone who has claimed a burden before the town, or whom a
##      shared Rumormonger reading names, is worth less to the Demon's kill the more the town
##      suspects them (Evil._hangable_lead, KILL_BETTER_HANGED).
##   2. A near-unanimous vote settles the block: a rival nomination needs much more conviction,
##      and one who wanted someone else hanged says the town is set (MindMeeting._settled_block,
##      settled_remark).
##   godot --headless --path . --script res://tools/test_better_hanged_settled.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const Evil = preload("res://sim/evil.gd")
const Mind = preload("res://sim/mind.gd")
const EvilFrames = preload("res://sim/evil_frames.gd")
const MindVote = preload("res://sim/mind_vote.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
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
	_better_hanged()
	_settled_block()
	_hopeless_rescue()
	print("Better hanged and settled block: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## A deal with a living Demon and at least four living good souls.
func _deal():
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		return {"ok": true} if g.w.demon() != null and g.w.living_good().size() >= 4 and g.w.living().any(func(x): return x.is_evil() and x != g.w.demon()) else {}, 10)
	return found.get("g", null)


func _kill_parts(w, id: String) -> Dictionary:
	Evil.choose_kill_target(w)
	for i in range(w.dlog.entries.size() - 1, -1, -1):
		var e: Dictionary = w.dlog.entries[i]
		if e.get("type", "") == "think" and e.get("data", {}).get("topic", "") == "kill_choice" or (e.get("type", "") == "think" and e.get("data", {}).has("scores")):
			return e["data"]["scores"].get(id, {}).get("parts", {})
	return {}


func _heat(w, id: String, nominations: int) -> void:
	for i in range(nominations):
		w.public_log.append({"day": w.day, "kind": "nomination", "subjects": [id], "by": "player"})


func _better_hanged() -> void:
	var g = _deal()
	if g == null:
		check(false, "a deal with a living Demon and four good souls")
		return
	var w = g.w
	w.day = 2
	var goods: Array = w.living_good()
	var claimer = goods[0]
	var quiet = goods[1]
	var named = goods[2]
	# A public Marked claim, and the town warm on them (two nominations today).
	w.burden_claims["marked"] = [claimer.id]
	w.burden_claims["marked:public"] = [claimer.id]
	_heat(w, claimer.id, 2)
	var heat: float = Evil.room_heat(w, claimer)
	check(Evil._hangable_lead(w, claimer) and not Evil._hangable_lead(w, quiet), "a public burden claim is a lead to the noose; a quiet soul has none")
	var parts: Dictionary = _kill_parts(w, claimer.id)
	check(parts.has("better_hanged") and is_equal_approx(float(parts["better_hanged"]), snappedf(Tuning.Evil.KILL_BETTER_HANGED * heat, 0.01)),
		"the Demon marks a suspected burden claimant down by KILL_BETTER_HANGED x heat (%.2f at heat %.2f; parts %s)" % [float(parts.get("better_hanged", 0.0)), heat, str(parts.keys())])
	# Cold: below the heat bar, no change (a trusted soul stays a target).
	var w2 = _deal().w
	w2.day = 2
	var c2 = w2.living_good()[0]
	w2.burden_claims["delusional"] = [c2.id]
	w2.burden_claims["delusional:public"] = [c2.id]
	check(Evil.room_heat(w2, c2) < Tuning.Evil.KILL_BETTER_HANGED_MIN_HEAT and not _kill_parts(w2, c2.id).has("better_hanged"),
		"below the heat bar, a burden claim changes nothing")
	# A shared Rumormonger reading names someone: a lead too.
	var rm = goods[3]
	rm.claim_public = true
	rm.claimed_role = "rumormonger"
	rm.info_log.append({"day": 0, "phase": 3, "role": "rumormonger", "shared": true, "data": {"pair": [named.id, quiet.id], "secret": "marked"}, "text": "test"})
	check(Evil._hangable_lead(w, named), "a shared Rumormonger reading that names them is a lead to the noose")


func _settled_block() -> void:
	var g = _deal()
	if g == null:
		check(false, "a deal for the settled block")
		return
	var w = g.w
	w.day = 2
	var goods: Array = w.living_good()
	var n = goods[0]
	var block_t = goods[1]
	var want = goods[2]
	var voters: int = w.living().size() + 1
	# n suspects `want` a little over its usual bar, but not by the settled margin.
	for x in w.living():
		n.suspicion[x.id] = 0.1
	n.suspicion[want.id] = 0.85
	n.traits["confidence"] = 0.5
	var m: Dictionary = {"block": block_t.id, "block_count": voters, "nominated": [block_t.id], "nominators": ["player"], "results": [], "pending": {}}
	w.meeting = m
	check(MindMeeting._settled_block(w, m, block_t.id), "a unanimous vote settles the block")
	var low: Dictionary = m.duplicate(true)
	low["block_count"] = int(voters / 2.0) + 1
	check(not MindMeeting._settled_block(w, low, block_t.id), "a bare majority doesn't")
	# The usual bar, as the code computes it, so the setup stays between the two bars.
	var thr: float = maxf(Tuning.Meeting.NOMINATION_FLOOR, Tuning.Meeting.NOMINATION_BASE - Tuning.Meeting.NOMINATION_DAY_SLOPE * w.day) \
		- Tuning.Meeting.NOMINATION_PARANOIA_SCALE * MindMeeting.paranoia(w, n)
	var s: float = MindMeeting._nomination_action_score(w, n, want.id)
	if not (s >= thr and s < thr + Tuning.Meeting.NOMINATION_SETTLED_DAMP):
		n.suspicion[want.id] = clampf(n.suspicion[want.id] + (thr + Tuning.Meeting.NOMINATION_SETTLED_DAMP * 0.5 - s), 0.0, 1.0)
		s = MindMeeting._nomination_action_score(w, n, want.id)
	var settled_pick = MindMeeting._good_nomination(w, n, m, block_t.id)
	w.meeting = low
	var open_pick = MindMeeting._good_nomination(w, n, low, block_t.id)
	check(open_pick != null and open_pick["nominee"] == want.id, "with a bare majority on the block, it nominates %s (%s)" % [want.name, str(open_pick)])
	check(settled_pick == null or settled_pick["nominee"] != want.id, "with a unanimous block, it holds back (%s)" % str(settled_pick))
	w.meeting = m
	var line: Dictionary = Mind.settled_remark(w)
	check(not line.is_empty() and want.name in str(line.get("statement", "")) and block_t.name in str(line.get("statement", "")),
		"it says the town is set: %s" % str(line.get("statement", "")))
	check(Mind.settled_remark(w).is_empty(), "once a meeting")
	# The one on the block doesn't name themself as the town's choice (Michael, Dec 21; playtest
	# 73956): the same wish, recorded the same way, said as "an innocent soul".
	n.suspicion[block_t.id] = 0.1
	var m_self: Dictionary = {"block": n.id, "block_count": voters, "nominated": [n.id], "nominators": ["player"], "results": [], "pending": {}}
	w.meeting = m_self
	MindMeeting._good_nomination(w, n, m_self, n.id)
	var self_line: String = str(Mind.settled_remark(w).get("statement", ""))
	check(want.name in self_line and "innocent soul" in self_line and not (n.name + ".") in self_line,
		"on the block itself, it names %s and calls itself innocent (%s)" % [want.name, self_line])
	# From an evil soul that's a lie, and logged as one (Steward A2, Dec 21). Injected: its good self's
	# wish is written in, as the shadow nomination would record it.
	var ev = w.living().filter(func(x): return x.is_evil())[0]
	w.meeting = {"block": ev.id, "block_count": voters, "nominated": [ev.id], "settled_wishes": [{"by": ev.id, "want": want.id, "block": ev.id, "score": 1.0}], "results": [], "pending": {}}
	check("innocent soul" in str(Mind.settled_remark(w).get("statement", "")) and w.dlog.entries.any(func(e): return str(e.get("actor", "")) == ev.id and str(e.get("data", {}).get("why", "")) == "claiming innocence while on the block"),
		"an evil soul on the block says it too, and it's logged as a lie")
	# A dry run never swallows a switch of evil's Revenant frame (Steward A3, Dec 21). Injected: the plan
	# still names a Revenant frame that no longer holds, so the next look at it is a switch.
	var was_frame = w.evil_plan.get("revenant_frame", "")
	w.evil_plan["revenant_frame"] = want.id
	w.meeting = {"block": "", "block_count": 0, "nominated": [], "results": [], "pending": {}}
	var plain: Array = w.living_good().filter(func(x): return not x.id in [EvilFrames.frame(w, "demon"), EvilFrames.frame(w, "minion")])
	MindVote.dry_margin(w, ev, plain[0].id)
	check(str(w.evil_plan["revenant_frame"]) == want.id, "a dry vote leaves the switch to be noted, and logged, for real")
	w.evil_plan["revenant_frame"] = was_frame
	w.meeting = m
	# One who'd rather hang whoever is on the block records no wish, so it can't claim to want
	# someone else hanged (Codex on #854).
	var m2: Dictionary = {"block": block_t.id, "block_count": voters, "nominated": [block_t.id], "nominators": ["player"], "results": [], "pending": {}}
	n.suspicion[block_t.id] = 0.99
	w.meeting = m2
	var pick2 = MindMeeting._good_nomination(w, n, m2, block_t.id)
	check(pick2 == null and m2.get("settled_wishes", []).is_empty() and Mind.settled_remark(w).is_empty(),
		"one who prefers whoever is on the block records no wish and says nothing (%s)" % str(m2.get("settled_wishes", [])))
	# An evil member's good self (the shadow nomination) can want its own Demon hanged; it never
	# says so (Codex on #854). The wish is what _good_nomination records for the shadow.
	var d = w.demon()
	var minion = null
	for x in w.living():
		if x.is_evil() and x != d:
			minion = x
	if minion != null:
		var m3: Dictionary = {"block": block_t.id, "block_count": voters, "nominated": [block_t.id], "nominators": ["player"], "results": [], "pending": {},
			"settled_wishes": [{"by": minion.id, "want": d.id, "block": block_t.id, "score": 0.9}]}
		w.meeting = m3
		check(Mind.settled_remark(w).is_empty(), "an evil member never says it wants its Demon hanged")
		m3["settled_wishes"].append({"by": minion.id, "want": want.id, "block": block_t.id, "score": 0.8})
		var l3: Dictionary = Mind.settled_remark(w)
		check(want.name in str(l3.get("statement", "")), "but may want a good soul hanged, as cover (%s)" % str(l3.get("statement", "")))
	else:
		check(false, "a deal with a living Minion beside the Demon")


## Evil doesn't name someone else to save a Minion the town is set on; it still tries for its Demon. And whoever has nominated
## somebody doesn't then say they'd rather hang another (Michael, Dec 29; playtest 90566). Set: the meeting, whom the room is warm on,
## and the draws, so only the block's vote differs.
func _hopeless_rescue() -> void:
	var f: Dictionary = FixtureSeeds.search_deal(func(g):
		var mates: Array = g.w.living().filter(func(x): return x.is_evil() and x != g.w.demon() and x.role != "scion")
		return {"mates": mates} if g.w.demon() != null and mates.size() >= 2 and not g.w.living().any(func(x): return x.role == "scion") else {}, 10, FixtureSeeds.SEEDS_FROM, 200)
	check(not f.is_empty(), "a deal with two Minions, no Scion and a Demon (setup only)")
	if f.is_empty():
		return
	var w = f.g.w
	w.day = 2
	var saver = f.mates[0]
	var doomed = f.mates[1]
	var sg = w.by_id[w.evil_plan["scapegoat"]] if w.by_id.has(str(w.evil_plan.get("scapegoat", ""))) else w.living_good()[0]
	w.evil_plan["scapegoat"] = sg.id
	_heat(w, sg.id, 4)
	saver.shadow = null
	var voters: int = w.living().size() + 1
	var picks := func(block: String, votes: int):
		w.meeting = {"block": block, "block_count": votes, "nominated": [block], "nominators": ["player"], "results": [], "pending": {}}
		return MindMeeting._hopeless_rescue(w, saver, w.meeting)
	check(picks.call(doomed.id, voters), "a Minion everybody voted for: hopeless")
	check(not picks.call(doomed.id, int(voters / 2.0) + 1), "with a bare majority, worth trying")
	check(not picks.call(w.demon().id, voters), "the Demon is always worth trying (Michael, Dec 7)")
	check(not picks.call(saver.id, voters), "and so is saving itself")
	check(not picks.call(sg.id, voters), "nor is a good soul on the block a rescue at all")
	var ev: Dictionary = {"nominee": sg.id, "by": saver.id, "score": 1.0, "reason": "test"}
	saver.traits["confidence"] = 1.0
	picks.call(doomed.id, voters)
	check(MindMeeting._evil_counter_or_pass(w, saver, w.meeting, ev) == null, "so nobody else is named to save them")
	w.dlog.entries.clear()
	picks.call(w.demon().id, voters)
	MindMeeting._evil_counter_or_pass(w, saver, w.meeting, ev)
	check(w.dlog.entries.any(func(e): return str(e.get("data", {}).get("act", "")) == "nomination"), "while for the Demon it still weighs naming the scapegoat")
	# The remark. Injected: both wishes, as the shadow nomination records them.
	var other = w.living_good().filter(func(x): return x != sg)[0]
	var wish: Dictionary = {"by": saver.id, "want": other.id, "block": doomed.id, "score": 0.9}
	w.meeting = {"block": doomed.id, "block_count": voters, "nominated": [doomed.id, sg.id], "nominators": ["player", saver.id], "settled_wishes": [wish], "results": [], "pending": {}}
	check(Mind.settled_remark(w).is_empty(), "one who has nominated somebody doesn't say they'd rather hang another")
	w.meeting.nominators = ["player"]
	check(other.name in str(Mind.settled_remark(w).get("statement", "")), "one who hasn't still may")
