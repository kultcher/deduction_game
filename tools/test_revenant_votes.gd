## Revenant votes (Michael, Dec 6; Dec 15): a townsperson who would hang someone but takes them for
## the Revenant (a reading naming the Revenant among a group with them) weighs the curse against its
## case while the totem may stand. Only moderately sure, it holds back and says why; very sure, it
## still votes to hang. The fear gives way at four or fewer alive, and once the Demonologist has
## burned a totem today. A nominator weighs the same fear: it says so and names its next suspect.
##   godot --headless --path . --script res://tools/test_revenant_votes.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const MindVote = preload("res://sim/mind_vote.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const GameBoard = preload("res://game/game_board.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		return {"ok": true} if g.w.case_script != null and "revenant" in g.w.case_script.minions and g.w.living_good().size() >= 4 else {}, 10)
	if found.is_empty():
		check(false, "a deal with the Revenant on the script")
		_done()
		return
	var w = found["g"].w
	w.day = 2
	var goods: Array = w.living_good()
	var v = goods[0]
	var t = goods[1]
	var x = goods[2]
	for m in w.living():
		v.suspicion[m.id] = 0.1
	w.meeting = {"block": "", "block_count": 0, "nominated": [t.id], "nominators": ["player"], "results": [], "pending": {}, "vote_parts": {}}
	# Only moderately sure: the lowest suspicion at which it would hang t a little past its line.
	var plain: bool = false
	var sure_margin: float = 0.0
	for k in range(30, 100):
		v.suspicion[t.id] = float(k) / 100.0
		w.meeting["vote_parts"] = {}
		plain = MindVote.vote(w, v, t.id, "player", true, "", 0)
		sure_margin = float(w.meeting["vote_parts"][v.id]["margin"])
		# A little past the line, so a refreshed belief's small drift keeps it there.
		if plain and sure_margin >= 0.1:
			break
	check(plain and sure_margin < Tuning.Meeting.REVENANT_CURSE_FEAR, "without a Revenant reading, it votes to hang %s (margin %.2f)" % [t.name, sure_margin])
	# An Archivist's reading: one of t and x is the Revenant.
	v.info_log.append({"day": 0, "phase": 3, "role": "archivist", "data": {"pair": [t.id, x.id], "role": "revenant"}, "text": "test", "shared": false})
	check(MindVote.takes_for_revenant(v, t.id) and not MindVote.takes_for_revenant(v, goods[3].id), "a reading naming the Revenant among them makes it take them for it; not someone else")
	w.meeting["vote_parts"] = {}
	var held: bool = MindVote.vote(w, v, t.id, "player", true, "", 0)
	check(not held and w.meeting["vote_parts"].get(v.id, {}).get("parts", {}).has("revenant_curse"), "it holds back, for the Revenant's curse")
	var res: Dictionary = {"nominee": t.id, "no": [v.id], "yes": [], "voter_parts": w.meeting["vote_parts"], "by": "player", "threshold": 4, "count": 2, "outcome": "failed"}
	var lines: Array = MindVote.vote_resistance_lines(w, res)
	check(lines.any(func(l): return "Revenant" in str(l.get("statement", "")) and t.name in str(l.get("statement", ""))), "and says why (%s)" % str(lines.map(func(l): return l.get("statement", ""))))
	# Short of its line even without the curse: the curse isn't its reason, so it doesn't say so
	# (Codex on #1052).
	var moderate_s: float = float(v.suspicion[t.id])
	v.suspicion[t.id] = 0.1
	w.meeting["vote_parts"] = {}
	var cold: bool = MindVote.vote(w, v, t.id, "player", true, "", 0)
	var cold_res: Dictionary = {"nominee": t.id, "no": [v.id], "yes": [], "voter_parts": w.meeting["vote_parts"], "by": "player", "threshold": 4, "count": 2, "outcome": "failed"}
	var cold_lines: Array = MindVote.vote_resistance_lines(w, cold_res)
	check(not cold and not cold_lines.any(func(l): return "Revenant" in str(l.get("statement", ""))), "short of its line anyway, it doesn't blame the curse (%s)" % str(cold_lines.map(func(l): return l.get("statement", ""))))
	v.suspicion[t.id] = moderate_s
	# Very sure, it braves the curse (Michael, Dec 15: the fear is a cost, not a veto).
	var moderate: float = float(v.suspicion[t.id])
	v.suspicion[t.id] = 1.0
	w.meeting["vote_parts"] = {}
	var brave: bool = MindVote.vote(w, v, t.id, "player", true, "", 0)
	var brave_margin: float = float(w.meeting["vote_parts"][v.id]["margin"])
	check(brave and w.meeting["vote_parts"][v.id]["parts"].has("revenant_curse"), "very sure, it votes to hang them despite the curse (margin %.2f after the fear)" % brave_margin)
	v.suspicion[t.id] = moderate
	# A good nominator weighs the same fear: it says so and names its next suspect (B1).
	var y = goods[3]
	v.suspicion[y.id] = moderate + 0.1
	v.suspicion[t.id] = moderate + 0.15
	var m2: Dictionary = {"block": "", "block_count": 0, "nominated": [], "nominators": [], "results": [], "pending": {}, "vote_parts": {}}
	w.meeting = m2
	var pick = MindMeeting._good_nomination(w, v, m2, "")
	var wished: bool = m2.get("curse_wishes", []).any(func(e): return e["by"] == v.id and e["want"] == t.id)
	check(wished and (pick == null or pick["nominee"] != t.id), "a nominator who fears %s is the Revenant passes them over (%s)" % [t.name, str(pick)])
	var remark: Dictionary = MindMeeting.curse_remark(w, v.id)
	check(t.name in str(remark.get("statement", remark.get("text", ""))) and "Revenant" in str(remark.get("statement", remark.get("text", ""))), "and says so (%s)" % str(remark.get("statement", "")))
	check(MindMeeting.curse_remark(w, v.id).is_empty(), "once a meeting")
	# Once someone else has named them, the wish is stale: nothing to say (Codex on #1052).
	for e in m2["curse_wishes"]:
		e["said"] = false
	m2["nominated"].append(t.id)
	check(MindMeeting.curse_remark(w).is_empty(), "not once another has nominated them")
	m2["nominated"].erase(t.id)
	m2["block"] = goods[3].id
	check(MindMeeting.curse_remark(w).is_empty(), "nor once the block has changed since it weighed them")
	m2["block"] = ""
	# Content with whoever is on the block, it wouldn't have named them anyway: no wish to voice.
	var m3: Dictionary = {"block": x.id, "block_count": 1, "nominated": [x.id], "nominators": ["player"], "results": [], "pending": {}, "vote_parts": {}}
	v.suspicion[x.id] = 1.0
	w.meeting = m3
	var pick3 = MindMeeting._good_nomination(w, v, m3, x.id)
	check(pick3 == null and m3.get("curse_wishes", []).is_empty(), "preferring the one on the block, it records no curse wish (Codex on #1052)")
	v.suspicion[x.id] = 0.1
	w.meeting = {"block": "", "block_count": 0, "nominated": [t.id], "nominators": ["player"], "results": [], "pending": {}, "vote_parts": {}}
	v.suspicion[t.id] = moderate
	v.suspicion[y.id] = 0.1
	# The rope would win: at four or fewer alive the fear gives way.
	var alive_before: Array = w.living()
	var spare: Array = alive_before.filter(func(m): return m != v and m != t and m != x)
	var killed: Array = []
	while w.living().size() > 4 and not spare.is_empty():
		var d = spare.pop_back()
		d.alive = false
		killed.append(d)
	check(MindVote.revenant_fear_cost(w, v, t.id) == 0.0 and MindVote.vote(w, v, t.id, "player", true, "", 0), "at four alive the fear gives way, and it votes to hang them")
	for d in killed:
		d.alive = true
	# The Demonologist burned a totem today: the town hears of it, and it votes as it would.
	w.totem_burned_day = w.day
	w.meeting["vote_parts"] = {}
	var burned_yes: bool = MindVote.vote(w, v, t.id, "player", true, "", 0)
	check(burned_yes, "with a totem burned today, it votes to hang them (%s)" % str(w.meeting["vote_parts"].get(v.id, {})))
	# A heard reading counts as its own does.
	var v2 = goods[3]
	for m in w.living():
		v2.suspicion[m.id] = 0.1
	v2.ledger["test:reading"] = {"weight": 1.0, "meta": {"kind": "reading", "workshop_receipts": {"r1": {"content": {"role": "archivist", "data": {"pair": [x.id, t.id], "role": "revenant"}}}}}}
	check(MindVote.takes_for_revenant(v2, t.id), "a heard reading naming the Revenant counts too")
	# Held however it came (Codex on #855): inside a case another NPC relayed in full...
	var g = found["g"]
	var v3 = w.living_good().filter(func(m): return m != v and m != v2 and m != t and m != x)[0]
	var rec: Dictionary = {"kind": "info", "role": "archivist", "source": v2.id, "day": 1, "data": {"pair": [t.id, x.id], "role": "revenant"}}
	v3.ledger["test:share"] = {"weight": 1.0, "meta": {"kind": "shared_case", "workshop_complete": false, "workshop_receipts": {"r1": rec}}}
	check(not MindVote.takes_for_revenant(v3, t.id, w), "a relayed case that arrived incomplete doesn't count")
	v3.ledger["test:share"]["meta"]["workshop_complete"] = true
	check(MindVote.takes_for_revenant(v3, t.id, w), "one that arrived whole does")
	v3.ledger.erase("test:share")
	# ...or passed on by a Medium from a dead soul, wrapped in the Medium's own reading.
	var v4 = w.living_good().filter(func(m): return m != v and m != v2 and m != v3 and m != t and m != x)[0]
	v4.info_log.append({"day": 2, "phase": 3, "role": "medium", "text": "test", "shared": false,
		"data": {"item": {"type": "reading", "entry": {"day": 1, "phase": 3, "role": "archivist", "data": {"pair": [t.id, x.id], "role": "revenant"}}, "lie": false}}})
	check(MindVote.takes_for_revenant(v4, t.id, w) and not MindVote.takes_for_revenant(v4, goods[3].id, w), "a dead Archivist's reading, passed on by a Medium, counts too")
	# ...or in a case the Demonologist presented to them, through the game's own presentation
	# (its snapshot keeps normalized fact ids, not board numbers: Codex on #855), until withdrawn.
	var num: int = GameBoard.add_card(g, rec)
	w.workshop_present.call(v3, GameBoard.receipt_by_number(g, num), [t.id], "accuse", "private", false)
	var keys: Array = v3.workshop_state.get("presentations", {}).keys()
	check(not keys.is_empty() and MindVote.takes_for_revenant(v3, t.id, w), "a reading the Demonologist presented counts (%s)" % str(keys))
	if not v3.workshop_state.has("withdrawn"):
		v3.workshop_state["withdrawn"] = {}
	for k in keys:
		v3.workshop_state["withdrawn"][k] = true
	check(not MindVote.takes_for_revenant(v3, t.id, w), "but not once the case is withdrawn")
	_done()


func _done() -> void:
	print("Revenant votes: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
