## Before it saves a teammate by voting no or turning down a case against them, evil asks how odd that will look and whether it will help (Evil.worth_saving;
## Michael, Jan 1, "Build it as tried"; playtest 79944, where Isobel and Greta each voted to save a Minion the town was hanging anyway):
##   - the town's case, the yes votes so far and a vote already passed each leave less to gain;
##   - the Demon keeps more of its worth than a Minion;
##   - so a Minion the town is sure of is let go, where one it hardly suspects is still saved, by the vote and by what evil says it will do;
##   - with no Scion, evil still always tries to save the Demon.
## The deal is found by setup alone: a ten-person game at its day-2 meeting with the Demon and two Minions alive. What the town has said, and the good self's vote, are set by hand.
##   godot --headless --path . --script res://tools/test_worth_saving.gd
extends SceneTree

const Evil = preload("res://sim/evil.gd")
const MindVote = preload("res://sim/mind_vote.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	var f: Dictionary = Seeds.search(2, func(g):
		var ms: Array = g.w.evil_team().filter(func(m): return m.alive and m.id != g.w.demon_id and not m.role in ["scion", "revenant"])
		return {"voter": ms[0], "mate": ms[1]} if ms.size() == 2 and not Evil.scion_fallback_active(g.w) else {}, 10)
	check(not f.is_empty(), "the Demon and two Minions alive, no Scion (setup only)")
	if not f.is_empty():
		_run(f.g.w, f.voter, f.mate)
	print("worth saving: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## `n` good people have accused `id` today, and nobody has said anything else of anyone.
func _accused(w, id: String, n: int) -> void:
	w.public_log.clear()
	for by in w.living_good().slice(0, n):
		w.public_event("accusation", [id], by.id)


func _run(w, voter, mate) -> void:
	w.meeting = {"nominated": [mate.id], "block": "", "block_count": 0, "accusations": [], "pending": {}}
	voter.pressure = 0.0
	_accused(w, mate.id, 0)
	check(Evil.worth_saving(w, mate.id, 1.0) == 1.0, "nothing said of them: a Minion is worth all it was")
	var all_yes: float = Evil.worth_saving(w, mate.id, 1.0, 4, 4)
	check(all_yes < 1.0 and Evil.worth_saving(w, mate.id, 1.0, 2, 4) == 1.0, "being the only no looks odd, one of several doesn't")
	check(Evil.worth_saving(w, mate.id, 1.0, 4, 4, true) < all_yes, "and once the vote has passed there's less to gain")
	_accused(w, mate.id, 2)
	var two: float = Evil.worth_saving(w, mate.id, 1.0)
	_accused(w, mate.id, 5)
	var five: float = Evil.worth_saving(w, mate.id, 1.0)
	check(five < two and two < 1.0, "the stronger the town's case, the less (%.2f, then %.2f)" % [two, five])
	_accused(w, w.demon_id, 5)
	check(Evil.worth_saving(w, w.demon_id, 1.0) > five, "the Demon keeps more of its worth than a Minion")

	# Through the vote itself, where its good self would vote to hang them: what it says it means to do, which is weighed as if its vote decided it.
	_accused(w, mate.id, 0)
	check(not MindVote._evil_means_to_hang(w, voter, mate.id, true), "a Minion the town hardly suspects: it means to save them")
	_accused(w, mate.id, 5)
	check(MindVote._evil_means_to_hang(w, voter, mate.id, true), "one the town is sure of: it lets them go")
	check(not MindVote._evil_means_to_hang(w, voter, mate.id, false), "and never hangs one its good self wouldn't")
	_accused(w, w.demon_id, 5)
	check(not MindVote._evil_means_to_hang(w, voter, w.demon_id, true), "but with no Scion, always the Demon")

	# What the count says when it comes to them (Codex on #1802).
	var order: Array = w.vote_order(mate.id)
	var seat: int = order.find("player")
	check(seat > 0 and seat < order.size() - 2, "(setup) people vote before the player's seat and after it")
	check(MindVote._cast_before(w, w.by_id[order[0]], mate.id) == 1, "the first asked: only the player's vote is in, declared up front")
	check(MindVote._cast_before(w, w.by_id[order[seat + 1]], mate.id) == seat + 1, "after the player's seat, it's counted once, not twice")
	var need: int = w.vote_threshold()
	check(MindVote._would_block(w, need) and not MindVote._would_block(w, need - 1), "enough votes put a nominee on an empty block")
	w.meeting["block_count"] = need
	check(not MindVote._would_block(w, need) and MindVote._would_block(w, need + 1), "level with whoever is there isn't enough: a tie hangs nobody")
