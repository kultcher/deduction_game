## Purge phase 6b (docs/connections_purge_plan.md): under the connections model an NPC believes
## from every card it holds, so the floor a "lying" challenge made outside any case puts
## under its teller applies even when the challenged reading isn't among the cards the
## listener attends to. Bot games never make such a challenge, so this builds one: a
## defence challenging a held, unattended reading, heard at full weight.
##   godot --headless --path . --script res://tools/test_held_signals.gd
extends SceneTree
const Game = preload("res://game/game.gd")
const Mind = preload("res://sim/mind.gd")
const Jury = preload("res://workshop/jury.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Solver = preload("res://workshop/solver.gd")

const SEEDS_FROM = 100
const SEEDS_COUNT = 40
const WANT = 3
const HELD_FLOOR_SEEN = 0.2
## Above this chance the challenged reading may well be true for the listener (seed 102 on #308:
## 0.71, against about 0.01 on the deals the floor lands on).
const COULD_HOLD = 0.1

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var tested := 0
	for seed_v in range(SEEDS_FROM, SEEDS_FROM + SEEDS_COUNT):
		tested += _seed(seed_v)
		if tested >= WANT:
			break
	_check(tested >= WANT, "found %d listeners holding a reading they don't attend to (wanted %d)" % [tested, WANT])
	print("Held signals: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## Play passively to day 2's afternoon. Give a low-Insight good listener a reading it knows
## is false (a Dowser count naming it as evil), then bury it under plausible readings so its
## attention drops it, challenge it as a lie, and check the teller takes the floor.
func _seed(seed_v: int) -> int:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(seed_v, 10)
	var guard := 0
	while g.state != "over" and (g.w.day < 2 or g.w.phase < 1) and guard < 200:
		guard += 1
		match g.state:
			"approach": g.command("decline")
			"day": g.command("wait")
			"meeting": g.command("done" if g.town_quiet else "wait")
			"talk": g.command("bye")
			"nomination": g.command("vote no" if g.w.meeting.pending.get("proceeded", false) else "hear")
			"night": g.command("sleep")
			_: break
	if g.state == "over":
		return 0
	var goods: Array = g.w.living_good()
	var living: Array = g.w.living()
	if goods.size() < 3 or living.size() < 6:
		return 0
	var n = goods[0]
	n.traits["insight"] = 0.05
	var teller = goods[1]
	# A teller the listener distrusts, so a reading that can't be true reads as a lie rather
	# than an honest mistake (the lying agreement scales with distrust of the teller).
	n.npc_trust[teller.id] = 0.0
	var other = living.filter(func(x): return x.id != n.id and x.id != teller.id)[0]
	# "Both of these read as evil", naming the listener, who knows it is good.
	Mind.apply_info(g.w, n, teller, {"day": 1, "role": "dowser", "data": {"group": [n.id, other.id], "yes": true, "block": "market"}, "text": "held-signal test"}, 1.0)
	var fillers: Array = living.filter(func(x): return x.id != n.id and x.id != teller.id)
	for k in range(12):
		var src = fillers[k % fillers.size()]
		var pair: Array = [fillers[(k + 1) % fillers.size()].id, fillers[(k + 2) % fillers.size()].id]
		Mind.apply_info(g.w, n, src, {"day": 2, "role": "seer", "data": {"pair": pair, "yes": false}, "text": "filler %d" % k}, 1.0)
	Mind.refresh_beliefs(g.w, n, " (before)")
	var plan: Dictionary = g._workshop_plans.get(n.id + ":good", {})
	if plan.is_empty():
		return 0
	var mine: Array = plan.prepared.view.cards.filter(func(c): return c.get("kind", "") == "report" and str(c.get("source", "")) == teller.id and str(c.get("role", "")) == "dowser")
	if mine.is_empty():
		return 0
	var card: Dictionary = mine[0]
	# The test needs a reading the listener knows is false. "Both of these read as evil" can be
	# true of a good listener who is Marked (a Marked soul registers evil), and then the "lying"
	# challenge is rightly unsupported and no floor lands (seed 102 on #308, Nov 19: the reading
	# fit 62% of the listener's worlds). So skip a deal where the reading is a real possibility
	# for it: above COULD_HOLD. (A small chance is always left, about 0.01, the worlds where it is
	# the one Marked soul and the other named is evil; the challenge still lands there.)
	var who: Dictionary = Jury._eval_listener(plan.prepared.listener, plan.prepared.listener.knowledge.get("own_reports", []))
	var q: Dictionary = Solver.empty_case()
	q.conclusion = {"type": "holds", "report": card.id, "target": teller.id, "at": plan.prepared.view.get("alignment_epoch", "")}
	var could: Dictionary = CaseEval.evaluate(plan.prepared.view, q, who)
	if not could.get("impossible", false) and float(could.get("prior", 0.0)) > COULD_HOLD:
		print("  seed %d: %s's reading could hold for %s (a Marked soul, %.2f); skipped" % [seed_v, teller.id, n.id, float(could.prior)])
		return 0
	var considered: Array = n.workshop_state.get("reasoning", {}).get("considered", [])
	var before: float = float(n.suspicion.get(teller.id, 0.1))
	Mind.ledger_hear(g.w, n, "def:test:held:" + card.id, [], 1.0, [teller.id, -1, "report"],
		{"kind": "defence", "move": "lying", "scope": {"type": "challenge", "mode": "lying", "reading": card.id}, "hearing_scale": 1.0})
	Mind.refresh_beliefs(g.w, n, " (after the challenge)")
	var attended: bool = card.id in n.workshop_state.get("reasoning", {}).get("considered", [])
	var after: float = float(n.suspicion.get(teller.id, 0.1))
	print("seed %d: %s on %s, attended before %s / after %s, suspicion %.3f -> %.3f" % [seed_v, n.id, teller.id, card.id in considered, attended, before, after])
	if attended:
		return 0
	# A teller already as suspected as the floor would put them (the floor lands at 0.2 to 0.22 on
	# every seed that lifts) has nothing to lift: not a case for this test (#269: a deal where
	# the teller started at 0.253).
	if absf(after - before) < 0.005 and before >= HELD_FLOOR_SEEN:
		print("  seed %d: %s already above the floor; skipped" % [seed_v, teller.id])
		return 0
	# The floor is a minimum on the evidence against the teller, so it lifts them only as far
	# as they weren't already suspected. Before purge phase 6b it never applied here (the
	# reading wasn't attended), and the teller didn't move at all.
	_check(after > before + 0.005, "seed %d: %s's challenge lifts %s from a reading it doesn't attend to (%.3f -> %.3f)" % [seed_v, n.id, teller.id, before, after])
	return 1
