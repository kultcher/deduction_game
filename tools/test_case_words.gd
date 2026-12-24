## Why a case can't be judged, in the player's words (game/case_words.gd; Michael, Dec 23): each of the
## judge's reasons has its line, lines already written for the player stay, and an unexpected reason is
## shown plainly and logged as it was.
##   godot --headless --path . --script res://tools/test_case_words.gd
extends SceneTree
const Words = preload("res://game/case_words.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Assess = preload("res://workshop/live_assessment.gd")
const Game = preload("res://game/game.gd")
var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	# Each reason is still one the game gives, by its text: a reworded one would fall to the general line.
	var source: String = ""
	for path in ["workshop/live_assessment.gd", "workshop/shared_ledger.gd", "game/workshop_canvas.gd", "game/profile_judge.gd"]:
		source += FileAccess.get_file_as_string("res://" + path)
	for start in Words.STARTS:
		check(start in source and Words.plain(null, [start + " and more."]) == [Words.STARTS[start]], "\"%s\" has its line" % start)
	for mine in [Live.UNCHOSEN_CHALLENGE, Live.SIGNPOST_PRESENTED, Live.SIGNPOST_UNPRESENTED, Assess.HANGED_NOT_DEMON_ISSUE, Assess.HANGED_NO_SCION_ISSUE]:
		check(Words.plain(null, [mine]) == [mine], "already plain, and kept: " + mine.left(50))
	for start in Words.PLAIN.slice(4, 10):
		check(start in source, "still given: " + start)
	check(Words.plain(null, ["An accusation is not evidence. Cite the supporting observations or readings.", "A relayed opinion is not evidence. Cite the deceased person's supporting observations or readings."]) == [Words.OPINION], "two reasons with one line show it once")
	check(Words.plain(null, ["The trace card isn't supported yet (fact:1).", "Incomplete or invalid sighting card (fact:2)."]) == [Words.CARD], "a card that can't be judged says what to do")
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(3, 7)
	var logged: Array = []
	var before: int = _logged(g).size()
	for i in 2:
		check(Words.plain(g, ["Canvas roots differ from the original evidence receipts."]) == [Words.UNKNOWN], "an unexpected reason shows the general line")
	logged = _logged(g)
	check(logged.size() == before + 1 and str(logged[-1].data.issue).begins_with("Canvas roots differ"), "and is logged once, as it was (%d)" % (logged.size() - before))
	print("Case words: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _logged(g) -> Array:
	return g.w.dlog.entries.filter(func(e): return e.type == "workshop_issue_unworded")
