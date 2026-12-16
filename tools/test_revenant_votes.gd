## Revenant votes (Michael, Dec 6): a townsperson who would hang someone but takes them for the
## Revenant (a reading naming the Revenant among a group with them) holds back while its totem may
## stand, and says why; once the Demonologist has burned a totem today, it votes as it would.
##   godot --headless --path . --script res://tools/test_revenant_votes.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const MindVote = preload("res://sim/mind_vote.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const GameBoard = preload("res://game/game_board.gd")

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
	v.suspicion[t.id] = 0.97
	w.meeting = {"block": "", "block_count": 0, "nominated": [t.id], "nominators": ["player"], "results": [], "pending": {}, "vote_parts": {}}
	var plain: bool = MindVote.vote(w, v, t.id, "player", true, "", 0)
	check(plain, "without a Revenant reading, it votes to hang %s" % t.name)
	# An Archivist's reading: one of t and x is the Revenant.
	v.info_log.append({"day": 0, "phase": 3, "role": "archivist", "data": {"pair": [t.id, x.id], "role": "revenant"}, "text": "test", "shared": false})
	check(MindVote.takes_for_revenant(v, t.id) and not MindVote.takes_for_revenant(v, goods[3].id), "a reading naming the Revenant among them makes it take them for it; not someone else")
	w.meeting["vote_parts"] = {}
	var held: bool = MindVote.vote(w, v, t.id, "player", true, "", 0)
	check(not held and w.meeting["vote_parts"].get(v.id, {}).get("parts", {}).has("revenant_curse"), "it holds back, for the Revenant's curse")
	var res: Dictionary = {"nominee": t.id, "no": [v.id], "yes": [], "voter_parts": w.meeting["vote_parts"], "by": "player", "threshold": 4, "count": 2, "outcome": "failed"}
	var lines: Array = MindVote.vote_resistance_lines(w, res)
	check(lines.any(func(l): return "Revenant" in str(l.get("statement", "")) and t.name in str(l.get("statement", ""))), "and says why (%s)" % str(lines.map(func(l): return l.get("statement", ""))))
	# The Demonologist burned a totem today: the town hears of it, and it votes as it would.
	w.totem_burned_day = w.day
	w.meeting["vote_parts"] = {}
	check(MindVote.vote(w, v, t.id, "player", true, "", 0), "with a totem burned today, it votes to hang them")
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
