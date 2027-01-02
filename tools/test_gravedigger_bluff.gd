## An evil Gravedigger's report on a hanged good person follows what the town believed
## (docs/belief_model.md, Nov 11; playtest 30987: the evil Hollis vouched for
## the hanged Dorian, whom the town thought evil, and was hanged next).
##   - a near-unanimous hanging: usually "they were a Minion" (keeps the frame);
##   - a bare majority: usually confirm their claim, sometimes gamble on a frame;
##   - a bolder (more confident) evil NPC frames more often;
##   - a hanged teammate: covered with their bluff, or named as their true role, which a Demon
##     or Scion does more often on its first reading, a Minion less (Michael, Nov 18).
extends SceneTree

const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const Gravedigger = preload("res://sim/roles/gravedigger.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(5150, 7)
	var w = g.w
	var evil: Array = w.npcs.filter(func(n): return n.is_evil())
	var good: Array = w.npcs.filter(func(n): return not n.is_evil())
	var digger = evil[0]
	var hanged = good[0]
	hanged.claimed_role = "medium"
	hanged.claim_public = true
	w.executed_today = hanged.id
	var voters: Array = good.slice(1).map(func(n): return n.id) + evil.map(func(n): return n.id)
	var role_def = C.role_def("gravedigger")
	var minions: Array = w.case_script.minions

	var run: Callable = func(yes_n: int, no_n: int, conf: float, player_yes: bool = false) -> Dictionary:
		w.executions = [{"day": w.day, "id": hanged.id, "nominator": evil[0].id, "yes": voters.slice(0, yes_n), "no": voters.slice(yes_n, yes_n + no_n), "player_yes": player_yes}]
		digger.traits["confidence"] = conf
		var framed := 0
		var confirmed := 0
		for i in range(400):
			var r: Dictionary = role_def.generate_bluff_reading(w, digger, {"bluffs": {}}, "", null, [])
			var role: String = str(r.entry.data.role)
			if role in minions:
				framed += 1
			elif role == "medium":
				confirmed += 1
		return {"framed": framed / 400.0, "confirmed": confirmed / 400.0}

	var n_votes: int = voters.size()
	var half: int = int(n_votes / 2)
	check(is_equal_approx(Gravedigger.town_certainty(w, "nobody"), 0.5), "no hanging vote on record: certainty 0.5")
	# The player's no counts against the town's certainty (Codex, #136): 3 NPC yes, 1 NPC no and
	# the player's no is 3-2, certainty 0.2, not 3-1.
	w.executions = [{"day": w.day, "id": hanged.id, "yes": voters.slice(0, 3), "no": voters.slice(3, 4) + [hanged.id], "player_yes": false}]
	check(is_equal_approx(Gravedigger.town_certainty(w, hanged.id), 0.2), "the player's no vote counts (%.2f)" % Gravedigger.town_certainty(w, hanged.id))
	w.executions[0]["player_yes"] = true
	check(is_equal_approx(Gravedigger.town_certainty(w, hanged.id), 0.6), "the player's yes vote counts (%.2f)" % Gravedigger.town_certainty(w, hanged.id))
	var sure: Dictionary = run.call(n_votes, 0, 0.5, true)
	# A bare majority: half the NPC voters plus the player yes, the other half no.
	var split: Dictionary = run.call(half, n_votes - half, 0.5, true)
	print("  unanimous: framed %.2f, confirmed %.2f; bare majority (%d-%d): framed %.2f, confirmed %.2f" % [sure.framed, sure.confirmed, half + 1, n_votes - half, split.framed, split.confirmed])
	check(sure.framed > 0.7, "a unanimous hanging: the Gravedigger usually calls them a Minion (%.2f)" % sure.framed)
	check(split.framed < 0.4 and split.confirmed > 0.6, "a bare-majority hanging: usually confirms their claim (%.2f confirmed)" % split.confirmed)
	check(split.framed > 0.05, "a bare-majority hanging: sometimes gambles on a frame (%.2f)" % split.framed)
	var bold: Dictionary = run.call(half, n_votes - half, 1.0, true)
	var timid: Dictionary = run.call(half, n_votes - half, 0.0, true)
	check(bold.framed > timid.framed, "a bolder evil NPC frames more often (%.2f against %.2f)" % [bold.framed, timid.framed])
	check(sure.framed + sure.confirmed > 0.999, "every report is a Minion or their own claim")

	# A gift the hanged named to the player alone: evil never heard it, so it can only guess (Michael, Dec 31: what the player knows never affects what NPCs
	# do among themselves). Once they've told evil itself, in private, it can confirm it.
	hanged.claim_public = false
	hanged.max_tier = 3
	# Its roll to frame them is set to no, so that what it knows decides the rest.
	w.decision_draw_override = func(_d, _p, _who, topic, _target, _event, draw, _n): return 1.0 if topic == "gravedigger_frame" else draw
	var confirms := func() -> bool: return "confirmed" in str(role_def.generate_bluff_reading(w, digger, {"bluffs": {}}, "", null, []).why)
	var entry := {"data": {"executed": hanged.id, "role": "clerk"}}
	check(not confirms.call() and not role_def.bluff_alternatives(w, digger, {"bluffs": {}}, "", null, entry).any(func(x): return "own claim" in str(x.why)), "told only to the Demonologist, their gift isn't evil's to confirm")
	digger.intel["test_claim"] = {"kind": "heard_claim", "about": hanged.id, "teller": hanged.id, "role": "medium", "day": w.day}   # as a private telling leaves it
	check(confirms.call() and role_def.bluff_alternatives(w, digger, {"bluffs": {}}, "", null, entry).any(func(x): return "own claim" in str(x.why)), "told to evil in private, it is")
	digger.intel.erase("test_claim")
	w.decision_draw_override = Callable()

	# A hanged teammate: covered with their bluff, or named as their true role (Michael, Nov 18:
	# a Demon or Scion leans toward blending in on its first reading, a Minion toward covering).
	var mate = evil[1] if evil.size() > 1 else evil[0]
	w.executed_today = mate.id
	var covered: int = 0
	var named_true: int = 0
	for i in range(200):
		var r2: Dictionary = role_def.generate_bluff_reading(w, digger, {"bluffs": {mate.id: "clerk"}}, "", null, [])
		var said: String = str(r2.entry.data.role)
		if said == "clerk":
			covered += 1
		elif said == mate.role:
			named_true += 1
	var Evil = load("res://sim/evil.gd")
	var leans_blend: bool = Evil.blends_in(w, digger) or Evil.badly_exposed(w, digger)
	print("  a hanged teammate (%s): covered %d, true role %d, of 200" % ["leans to blend" if leans_blend else "leans to cover", covered, named_true])
	check(covered + named_true == 200, "a hanged teammate is either covered with their bluff or named as their true role")
	check((named_true > covered) == leans_blend, "the lean follows the liar's kind (covered %d, true role %d)" % [covered, named_true])
	print("Gravedigger bluff: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
