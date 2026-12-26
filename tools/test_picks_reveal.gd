## The end-of-game line for a vote the player's card picks changed (Attribution.picks_effect, influence_report.gd; Michael, Dec 25).
##   godot --headless --path . --script res://tools/test_picks_reveal.gd
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Attr = preload("res://game/influence_attribution.gd")
const Report = preload("res://ui/reveal/influence_report.gd")
const Mind = preload("res://sim/mind.gd")
const Vote = preload("res://sim/mind_vote.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _score(w, v, nominee: String) -> Dictionary:
	var s: Dictionary = Vote.threshold_score(w, v, nominee, "player", false)
	return {"yes": s.total - s.need >= 0.0, "margin": s.total - s.need, "parts": s.parts}

## One case's picks, holding `push` in all: right ones, or wrong ones that `cost`. What's past the most they can do is put on top.
func _held(who: String, push: float, cost: bool, day: int) -> Dictionary:
	var top: float = clampf(push, -0.5, 0.5)
	return {who: {"told": {"x": {1: -1.0 if cost else 1.0}}, "cases": {1: {"toward": signf(push) * (-1.0 if cost else 1.0), "day": day, "at": 1, "most": 9.0}}, "trial": push - top}}

func _run() -> void:
	var names := {"agnes": "Agnes", "lian": "Lian", "edda": "Edda", "odette": "Odette"}
	var line := func(picks: Dictionary, yes: Array) -> Array:
		return Report.picks_lines({"day": 3, "data": {"nominee": "agnes", "yes": yes, "picks": picks}}, names)
	check(line.call({"lian": "won"}, ["lian"]) == ["Day 3   You read the cards right, and it won you Lian's vote to hang Agnes."], "a vote to hang won")
	check(line.call({"lian": "won", "edda": "won"}, ["odette"]) == ["Day 3   You read the cards right, and it won you two votes to spare Agnes."], "two votes to spare won")
	check(line.call({"edda": "lost"}, []) == ["Day 3   You read the cards wrong, and it lost you Edda's vote to hang Agnes."], "a vote to hang lost")
	check(line.call({"edda": "lost"}, ["edda"]) == ["Day 3   You read the cards wrong, and it lost you Edda's vote to spare Agnes."], "a vote to spare lost")
	check(line.call({"lian": "won", "edda": "lost"}, ["lian"]).size() == 2 and line.call({}, ["lian"]).is_empty(), "both on one ballot are two lines, and neither is none")

	check(line.call({"lian": "won", "edda": "won"}, ["lian"]) == ["Day 3   You read the cards right, and it won you Lian's vote to hang Agnes.",
		"Day 3   You read the cards right, and it won you Edda's vote to spare Agnes."], "votes that went opposite ways are never lumped together")

	# On playtest 84166's Day 2 board, what it says against the same vote taken again with the push really gone. The pushes are
	# injected, some larger than play allows, so that enough votes turn.
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day2.town")).g
	var w = g.w
	w.meeting["block"] = ""
	w.meeting["block_count"] = 0
	var wrong: Array = []
	var turned := {"won": 0, "lost": 0}
	var compared: int = 0
	var spent: int = 0
	for v in w.living_good():
		for nominee in w.living().map(func(n): return n.id):
			if nominee == v.id or (v.role == "martyr" and not v.gift_used):
				continue
			v.case_merit = {}
			Mind.refresh_beliefs(w, v, "")
			var without: bool = _score(w, v, nominee).yes
			for push in [0.5, -0.5, 1.5, -1.5]:
				for cost in [false, true]:
					v.case_merit = _held(nominee, push, cost, int(w.day))
					Mind.refresh_beliefs(w, v, "")
					var actual: Dictionary = _score(w, v, nominee)
					var want: String = "" if actual.yes == without else ("lost" if cost else "won")
					var t0: int = Time.get_ticks_usec()
					var said: String = Attr.picks_effect(g, v, nominee, "player", actual)
					spent = maxi(spent, Time.get_ticks_usec() - t0)
					compared += 1
					if said != "":
						turned[said] += 1
					if said != want:
						wrong.append([v.id, nominee, push, cost, said, want])
			v.case_merit = {}
	check(wrong.is_empty(), "it names the votes that turn without the push, and only those (%d compared, wrong: %s)" % [compared, wrong.slice(0, 5)])
	check(turned.won >= 3 and turned.lost >= 3, "with votes of both kinds among them (%s)" % turned)
	print("  slowest of them: %.1f ms" % (spent / 1000.0))
	print("\n%d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)
