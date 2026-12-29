## Nobody takes a Veteran's word of the attack it lived through for a poisoned reading, though they can still think the Veteran is lying: a poisoned
## Veteran dies of its first attack (Michael, Dec 29; playtest 90566, note 7: "Surprised that Finnegan's Vet info didn't tip the case over to Strong").
##   godot --headless --path . --script res://tools/test_veteran_not_poisoned.gd
## On playtest 90566's fifth evening (its log at seq 1381, frozen on its own build, 8ccf2c7e4), just before Michael put case #181 to the town: "Howell is the Demon", with Finnegan's report (#176) in it.
extends SceneTree

const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Conn = preload("res://workshop/connections.gd")
const CasePulls = preload("res://game/case_pulls.gd")
const Evidence = preload("res://workshop/live_evidence.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")
const CASE := 181
const REPORT := 176

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	_run()
	print("The Veteran's word: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _run() -> void:
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_90566_day5.town")).g
	var told: Dictionary = Evidence.normalize_card(g.board[REPORT - 1])
	check(str(g.board[REPORT - 1].role) == "veteran" and str(told.source) == "fenwick", "#%d is Finnegan's word of the attack" % REPORT)
	check("poisoner" in g.w.case_script.minions, "with a Poisoner on the script")
	var value: Dictionary = g.board[CASE - 1].workshop_case
	var judged: Dictionary = Conn.judge_for_profile(g, value, {"baseline": "without_cards"})
	var honest: Dictionary = judged.doubt_after.get("honest", {})
	print("  honest doubts: ", honest)
	var night: int = int(told.observed_at.day)
	check(float(honest.get("fenwick:%d" % night, 0.0)) == 0.0, "nobody thinks his gift was poisoned")
	check(honest.values().any(func(p): return float(p) > 0.0), "though others' readings still may have been")
	var sus: float = float(judged.posterior_after.get("fenwick", 0.0))
	print("  chance Finnegan is evil: %.3f" % sus)
	check(sus > 0.0, "and Finnegan may still be evil, and lying about it")
	var full: Dictionary = Live.test_juror(g, value)
	var without: Dictionary = Live.test_juror(g, CasePulls._without(value, [str(told.id)]))
	print("  with his word %s %.2f, without it %s %.2f" % [full.category, full.lr, without.category, without.lr])
	# What his word adds, not the grade: the Vindictus rule (#1660) weakens the rest of this case, and Michael accepted Moderate for it (Dec 29). It added a
	# third with that rule and without it (2.56 to 3.40, 2.88 to 3.89), and next to nothing while the town thought it poisoned (2.88 to 2.91).
	check(float(full.lr) >= 1.25 * float(without.lr), "his word makes the case at least a quarter stronger")
	# The player's own choices on it, in the Workshop.
	var RC = preload("res://workshop/reading_challenges.gd")
	var view: Dictionary = Live.view(g)
	var on_board: Dictionary = view.cards.filter(func(c): return str(c.get("kind", "")) == "report" and str(c.get("role", "")) == "veteran")[0]
	check(RC.poisoner_possible(view) and not RC.valid(view, on_board.id, {"mode": RC.HONEST, "supports": []}) and not RC.valid(view, on_board.id, {"mode": "delusional", "supports": []}), "it can't be called Mistaken, nor Delusional all along")
	check(RC.valid(view, on_board.id, {"mode": "lying", "supports": []}), "but it can still be called a lie")
	# Injected: a card as the judge holds one, since this town has no Medium.
	var card: Dictionary = {"kind": "report", "role": "veteran", "source": "fenwick"}
	check(SourceDoubt.survived_by_gift(card) and not SourceDoubt.survived_by_gift(card.merged({"relay_source": "agnes"})), "a Medium passing one on may still have been poisoned")
