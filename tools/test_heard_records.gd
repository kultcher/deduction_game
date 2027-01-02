## Evil and the Town Hall's records, and whom it turns on when it eases off (sim/heard_records.gd, EvilFrames.brake; Michael, Jan 1; playtest 79944):
##   - a record on a case put to the town is one everybody there has heard; one the Demonologist keeps to themself is nobody's;
##   - with somebody claiming its other gift, evil that has told nobody takes a spare bluff, by how far the town believes them, weighed once;
##   - having told anyone, it keeps its bluff;
##   - no made-up reading names a gift so ruled out;
##   - evil easing off its main frame turns to the other only if the town could believe it, else to whoever it already talks about, else nobody.
## The deal is found by setup alone: a ten-person game at its day-2 meeting, with somebody evil that has told nobody its gift. Its bluff, the record and the other gift's
## claim are set by hand, and say so below.
##   godot --headless --path . --script res://tools/test_heard_records.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
const EvilFrames = preload("res://sim/evil_frames.gd")
const Records = preload("res://sim/heard_records.gd")
const CaughtOut = preload("res://sim/caught_out.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const GameBoard = preload("res://game/game_board.gd")
const GamePresentation = preload("res://game/game_presentation.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks := 0
var fails := 0
var draw := 0.0
var drawn := 0
var seed_v := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await _heard()
	_bluff()
	_readings()
	_second_target()
	print("heard records: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _liar(w):
	for m in w.evil_team():
		if m.alive and not CaughtOut.committed(w, m) and m.dialogue_memory.get("double_claim", {}).is_empty() and CaughtOut.nights(w, m).is_empty():
			return m
	return null


## A fresh copy of the town, with `who`, good, claiming the Martyr and the liar bluffing the Monitor (by hand: any two gifts nobody has claimed do).
func _town() -> Dictionary:
	var fits := func(g) -> Dictionary:
		var m = _liar(g.w)
		var bluffs: Array = g.w.bluffs.filter(func(r): return not r in g.w.evil_plan.bluffs.values())
		return {} if m == null or EvilFrames.revenant_frame(g.w) != "" or g.w.npcs.any(func(n): return n.claimed_role in ["martyr", "monitor"]) or bluffs.filter(func(r): return not r in ["martyr", "monitor"]).is_empty() else {"m": m}
	var f: Dictionary = Seeds.search(2, fits, 10, seed_v if seed_v > 0 else Seeds.SEEDS_FROM, 1 if seed_v > 0 else Seeds.SEEDS_COUNT)
	if f.is_empty():
		return {}
	seed_v = f.seed
	var w = f.g.w
	f["who"] = w.living_good().filter(func(n): return not n.claim_public)[0]
	w.bluffs = w.bluffs.filter(func(r): return not r in ["martyr", "monitor"])
	w.evil_plan.bluffs[f.m.id] = "monitor"
	f.m.info_log = f.m.info_log.filter(func(e): return not e.get("fake", false))
	draw = 0.0
	drawn = 0
	w.decision_draw_override = func(_d, _p, _id, topic, _t, _e, was, _n):
		if topic == "record_bluff":
			drawn += 1
			return draw
		return was
	return f


func _claims(f: Dictionary) -> void:
	Seeds.inject_claim(f.who, "martyr", true, "only the claim matters here")
	f.g.w.public_claims.append({"who": f.who.id, "role": "martyr", "day": 1})


## As the record's own card, told to it alone.
func _hears(n) -> void:
	n.dialogue_memory["records_heard"] = [["martyr", "monitor"]]


func _heard() -> void:
	var f: Dictionary = _town()
	check(not f.is_empty(), "somebody evil that has told nobody its gift (setup only)")
	if f.is_empty():
		return
	var g = f.g
	_claims(f)
	GameBoard.add_card(g, {"kind": "town_hall", "subject": [], "roles": ["martyr", "monitor"], "source": "player", "day": 1, "phase": C.AFTERNOON, "text": "the Martyr or the Monitor, not both"})
	var record: int = g.board.size()
	check(g.w.living().all(func(n): return Records.pairs(n).is_empty()), "a record the Demonologist keeps to themself is nobody's")
	Records.weigh_bluff(g.w, f.m)
	check(g.w.evil_plan.bluffs[f.m.id] == "monitor" and drawn == 0, "so it weighs nothing")
	await GamePresentation.hear_town(g, g.w.living(), {"n": 0, "kind": "deduction", "text": "Case: they're good", "supports": [record], "conclusion": {"a": f.who.id, "type": "good"}}, 1.0, "meeting")
	check(g.w.living().all(func(n): return Records.pairs(n) == [["martyr", "monitor"]]), "on a case put to the town, everyone there has heard it")
	check(Records.ruled_out(g.w, f.m, "monitor", [f.m.id]) == f.who.id, "and with the Martyr claimed, nobody can be the Monitor")
	# The player speaking up for somebody, at the meeting's floor or on a nomination (Codex on #1816).
	for venue in ["meeting", "nomination"]:
		g.w.spoken_for.clear()
		await GamePresentation.hear_town(g, [], {"n": 0, "kind": "deduction", "text": "Case: they're good", "supports": [], "conclusion": {"a": f.who.id, "type": "good"}}, 1.0, venue)
		check(g.w.spoken_for.has(f.who.id), "%s: a case that they're good speaks up for them" % venue)
	_coroner(f)


## A made-up Coroner's list leaves off a gift ruled out, a teammate's too (Codex on #1816). The dead person, the teammate's claim and its reading are set by hand.
func _coroner(f: Dictionary) -> void:
	var w = f.g.w
	var coroner = C.role_def("coroner")
	var goods: Array = w.living_good().filter(func(n): return n != f.who)
	var ex = goods[0]
	var mate = w.evil_team().filter(func(n): return n != f.m and n.alive)[0]
	Seeds.inject_claim(mate, "seer")
	mate.info_log = [{"role": "seer", "day": 1, "shared": true, "fake": true, "data": {"pair": [ex.id, goods[1].id], "yes": false}}]
	Seeds.inject_claim(f.who, "dowser", true, "only the claim matters here")
	w.public_claims.append({"who": f.who.id, "role": "dowser", "day": 1})
	check("seer" in coroner.made_up_list(w, f.m, ex).data.roles, "a made-up Coroner's list keeps a teammate's Seer on it")
	f.m.dialogue_memory["records_heard"] = [["seer", "dowser"]]
	var l: Dictionary = coroner.made_up_list(w, f.m, ex)
	check(not "seer" in l.data.roles, "but not once a record and somebody's claim rule it out")
	check(Records.contradicts(w, f.m, {"role": "coroner", "data": {"target": ex.id, "align": "good", "roles": ["seer"]}}), "and no such list is told, a dead Coroner's included")


func _bluff() -> void:
	var f: Dictionary = _town()
	var w = f.g.w
	_hears(f.m)
	Records.weigh_bluff(w, f.m)
	check(w.evil_plan.bluffs[f.m.id] == "monitor" and drawn == 0, "nobody claiming the Martyr, the record alone rules out nothing")
	_claims(f)
	Evil.recheck_lies(w, f.m)
	var now: String = str(w.evil_plan.bluffs[f.m.id])
	check(now != "monitor" and now in w.bluffs, "with the Martyr claimed, it takes a spare gift (%s)" % now)
	check(w.dlog.entries.any(func(e): return e.actor == f.m.id and str(e.data.get("topic", "")) == "record_bluff" and e.data.get("switched", false)), "and the log says why")
	# How far the town believes the claimant, by the talk against them (accusations by hand).
	for x in [[0, "trusted", 0.79, 0.81], [1, "middling", 0.49, 0.51], [3, "suspected", 0.19, 0.21]]:
		for i in [2, 3]:
			# The same town, as before it weighed anything.
			w.evil_plan.bluffs[f.m.id] = "monitor"
			f.m.dialogue_memory.erase("record_weighed")
			drawn = 0
			w.public_log = w.public_log.filter(func(ev): return not f.who.id in ev.subjects)
			for by in w.living_good().filter(func(n): return n != f.who).slice(0, x[0]):
				w.public_event("accusation", [f.who.id], by.id)
			draw = x[i]
			check(Records.standing(w, f.who.id) == x[1], "%d accusing them, the claimant is %s" % [x[0], x[1]])
			Records.weigh_bluff(w, f.m)
			check((w.evil_plan.bluffs[f.m.id] != "monitor") == (i == 2), "%s: a draw of %.2f %s" % [x[1], x[i], "changes its bluff" if i == 2 else "keeps it"])
			if i == 3:
				Records.weigh_bluff(w, f.m)
				check(drawn == 1, "and it isn't weighed again while the town thinks the same of them")
	w.evil_plan.bluffs[f.m.id] = "monitor"
	f.m.dialogue_memory.erase("record_weighed")
	drawn = 0
	w.living_good()[1].known_claims[f.m.id] = {"role": "monitor"}   # told one neighbour
	Records.weigh_bluff(w, f.m)
	check(w.evil_plan.bluffs[f.m.id] == "monitor" and drawn == 0, "having told anyone, it keeps its bluff")


func _readings() -> void:
	var f: Dictionary = _town()
	var w = f.g.w
	_claims(f)
	var other = w.living_good().filter(func(n): return n != f.who and not EvilFrames.is_frame(w, n.id))[0]
	var grave := func(id: String, role: String) -> Dictionary: return {"role": "gravedigger", "day": 1, "data": {"executed": id, "role": role}}
	check(not Records.contradicts(w, f.m, grave.call(other.id, "monitor")), "a record it hasn't heard stops no reading")
	_hears(f.m)
	check(Records.contradicts(w, f.m, grave.call(other.id, "monitor")), "calling somebody hanged the Monitor is ruled out")
	check(not Records.contradicts(w, f.m, grave.call(other.id, "seer")), "another gift isn't")
	check(not Records.contradicts(w, f.m, grave.call(f.who.id, "monitor")), "nor is calling the one who claims the Martyr the Monitor: it says they lied")
	check(Records.contradicts(w, f.m, {"role": "clerk", "day": 0, "data": {"pair": [other.id, f.m.id], "role": "monitor"}}), "a Clerk's pair is, the same way")
	check(Records.contradicts(w, f.m, {"role": "medium", "day": 1, "data": {"dead": other.id, "item": {"type": "gift", "role": "monitor"}}}), "and what a Medium says the dead were")
	check(Records.contradicts(w, f.m, {"role": "monitor", "day": 1, "data": {}}, other.id) and not Records.contradicts(w, f.m, {"role": "monitor", "day": 1, "data": {}}), "and a dead person's own Monitor reading, made up")
	# Told or kept: another of the gift's readings, else it keeps quiet.
	var good: Dictionary = grave.call(other.id, "seer")
	check(Evil._spare_demon_frame(w, f.m, grave.call(other.id, "monitor"), Evil._alts_sparing_df(w, f.m, func(): return [{"entry": grave.call(other.id, "monitor")}, {"entry": good}])).get("entry", {}) == good, "it tells another instead")
	check(Evil._spare_demon_frame(w, f.m, grave.call(other.id, "monitor"), Evil._alts_sparing_df(w, f.m, func(): return [])).get("held", false), "and with none, keeps quiet")


func _second_target() -> void:
	var f: Dictionary = _town()
	var w = f.g.w
	var goods: Array = w.living_good().filter(func(n): return not w.proven_good(n.id))
	var main: String = goods[0].id
	var second: String = goods[1].id
	var talked = goods[2]
	w.evil_plan["scapegoat"] = main
	w.evil_plan["demon_frame"] = second
	# By hand: what the town has said of each. Three have accused the main one; the Demon always notices here.
	w.public_log.clear()
	w.spoken_for.clear()
	for n in w.npcs:
		n.info_log = n.info_log.filter(func(e): return not e.get("shared", false))
	for by in w.living_good().filter(func(n): return n.id != main).slice(0, Tuning.Evil.FRAME_ACCUSERS):
		w.public_event("accusation", [main], by.id)
	w.demon().traits["insight"] = 1.0
	for k in range(60):
		if EvilFrames.braked(w, main):
			break
		w.day += 1
		for ev in w.public_log:
			ev.day = w.day
	check(EvilFrames.braked(w, main), "the town suspects its main frame plenty, and it notices (setup)")
	check(EvilFrames.push_target(w) == second, "nobody having spoken up for the other, evil turns to them")
	w.note_spoken_for(second, goods[3].id)
	check(EvilFrames.push_target(w) == "", "once somebody has, and the town has nothing on anybody else, it spares everyone")
	w.public_event("accusation", [talked.id], goods[3].id)
	check(EvilFrames.push_target(w) == talked.id, "and with the town talking about somebody, it goes for them")
	w.spoken_for.clear()
	check(EvilFrames.push_target(w) == second, "(the other believable again)")
	w.public_event("clear", [second], goods[3].id)
	check(EvilFrames.push_target(w) == talked.id, "a reading that clears the other does the same")
	w.public_log = w.public_log.filter(func(ev): return str(ev.kind) != "clear")
	w.public_claims.append({"who": second, "role": "martyr", "day": 1})
	goods[3].info_log.append({"role": "clerk", "day": 0, "shared": true, "data": {"pair": [second, main], "role": "martyr"}})
	check(EvilFrames.push_target(w) == talked.id, "and so does a Clerk's word for the gift they claim")
	goods[3].info_log.pop_back()
	# Passed on by hand for someone dead, as MindMeeting._late_relay records it: the public log has nothing of it.
	w.relayed_readings.append({"by": goods[3].id, "src": "late", "entry": {"role": "clerk", "day": 0, "data": {"pair": [second, main], "role": "martyr"}}})
	check(EvilFrames.push_target(w) == talked.id, "passed on for a dead Clerk, too")
	w.relayed_readings.clear()
	check(EvilFrames.push_target(w) == second, "(the other believable again)")
	w.relayed_readings.append({"by": goods[3].id, "src": "late", "entry": {"role": "seer", "day": 1, "data": {"pair": [second, goods[3].id], "yes": false}}})
	check(EvilFrames.push_target(w) == talked.id, "and a dead Seer's word that they aren't the Demon")
	w.relayed_readings.clear()
	for by in w.living_good().filter(func(n): return n.id != second).slice(0, Tuning.Evil.FRAME_ACCUSERS):
		w.public_event("accusation", [second], by.id)
	check(EvilFrames.push_target(w) == "", "with both suspected plenty, it still spares everyone (Michael, Dec 23)")
