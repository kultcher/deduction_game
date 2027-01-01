## "Why you lost" on the score sheet (Michael, Dec 26; docs/design/scoring.md, section 6): the reveal works it out on its
## own thread, shows it when it's ready, and it's kept with the finished case. What it says is test_why_lost's.
## On playtest 84166's Day 3 town, ended by hand.
##   godot --headless --path . --script res://tools/test_why_lost_box.gd
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const RevealOverlay = preload("res://ui/reveal/reveal_overlay.gd")
const ScoreView = preload("res://ui/reveal/score_view.gd")
const Snapshot = preload("res://ui/archive/case_snapshot.gd")
const DailyGuess = preload("res://ui/daily_guess.gd")

var checks := 0
var fails := 0
var host: Control

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _town(winner: String):
	# This town's board points to the Demon only with one report set by hand, which the game wouldn't give (FrozenTown says why; Michael, Dec 28).
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day3.town", Frozen.JORY_84166_BY_HAND)).g
	g.w._finish(winner, "injected")
	g.state = "over"
	g.influence.pending.clear()   # the votes' own comparisons are test_reveal_solver_hold's
	return g

func _words(v) -> Array:
	var box: Node = v.find_child("WhyLost", true, false)
	return box.find_children("*", "Label", true, false).map(func(l): return l.text) if box != null and box.visible else []

func _run() -> void:
	host = Control.new()
	host.size = Vector2(1920, 1080)
	root.add_child(host)
	await _lost()
	await _closed_early()
	await _taken_away()
	_won()
	_each()
	print("Why you lost, on screen: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _wait(v) -> void:
	while is_instance_valid(v) and v.scoring():
		await process_frame

func _lost() -> void:
	var g = _town("evil")
	check(Snapshot.build(g, DailyGuess.verdict(g), "default").reveal.why.is_empty(), "saved the moment it ends, a case has no reason yet")
	var v = RevealOverlay.open(host, g, DailyGuess.verdict(g), Callable(), true)
	var told: Array = []
	v.weighed.connect(func(): told.append(true))
	v.show_score()
	check(_words(v).is_empty() and v.scoring(), "the score doesn't wait for it, and the solver is held while it's worked out")
	await _wait(v)
	var why: Dictionary = g.why_lost
	var words: Array = _words(v)
	check(why.reason == "missed" and why.cards.size() >= 1, "this loss has a reason with cards (%s)" % why.line)
	check(words == ["Why you lost", why.line] + why.cards.map(func(c): return c.text) + [why.caveat], "it comes up on the score already showing: the reason, its cards, and that it's an estimate (%s)" % [words])
	check(told.size() == 1, "and the case is saved again")
	v.show_final()
	v.show_score()
	check(_words(v) == words, "it's there on coming back")
	v._close()
	await process_frame
	await process_frame
	v = RevealOverlay.open(host, g, DailyGuess.verdict(g), Callable(), true)
	check(not v.scoring(), "opened again, there's nothing left to work out")
	v._close()
	await process_frame
	var saved: Dictionary = Snapshot.build(g, DailyGuess.verdict(g), "default").reveal
	v = RevealOverlay.open_saved(host, JSON.parse_string(JSON.stringify(saved)), Callable(), true)
	v.show_score()
	check(_words(v) == words, "Past Cases shows the same")
	v._close()
	await process_frame
	saved.erase("why")
	v = RevealOverlay.open_saved(host, saved, Callable(), true)
	v.show_score()
	check(_words(v).is_empty(), "a case saved before this shows none")
	v._close()
	await process_frame

func _closed_early() -> void:
	var g = _town("evil")
	var v = RevealOverlay.open(host, g, DailyGuess.verdict(g), Callable(), true)
	await process_frame
	await process_frame
	v._close()
	for i in 3000:
		if not is_instance_valid(v):
			break
		await process_frame
	check(not is_instance_valid(v) and g.why_lost == null, "closed before it's done, it's dropped, to start again next time")

## Taken off the screen with its last step still running and the score up, as when the game is quit.
func _taken_away() -> void:
	var g = _town("evil")
	var v = RevealOverlay.open(host, g, DailyGuess.verdict(g), Callable(), false)
	v.show_score()
	while not v._why_job.is_empty() and not (v._why_job.has("moved") and v._why_job.todo.is_empty()):
		await process_frame
	host.remove_child(v)
	check(v._comparison == null, "taken away mid-step, it stops cleanly (%s)" % ("kept" if g.why_lost != null else "dropped"))
	v.free()

func _won() -> void:
	var g = _town("good")
	var v = RevealOverlay.open(host, g, DailyGuess.verdict(g), Callable(), true)
	v.show_score()
	check(_words(v).is_empty() and not v.scoring(), "a win has none, and nothing to work out")
	v._close()

## The other shapes it can take.
func _each() -> void:
	var sheet = ScoreView.new()
	sheet.build({"total": 0, "groups": []}, true)
	host.add_child(sheet)
	var why := {"reason": "unclear", "who": "", "line": "Nothing on your board singled anyone out.", "cards": [], "missing": ["the unsearched trace at Lian's cottage"], "caveat": "An estimate."}
	sheet.show_why(why)
	check(_words(sheet).slice(2, 4) == [ScoreView.WHY_MISSING, "The unsearched trace at Lian's cottage"], "with nobody singled out, it says what the board never had")
	why.missing = []
	sheet.show_why(why)
	check(_words(sheet) == ["Why you lost", why.line, why.caveat], "or nothing more, when there's none; and it's drawn afresh")
	# The others ruled out (Michael, Dec 30): each person's line, then their cards. The case above, like any saved before then, has no "away" and shows as it did.
	why = {"reason": "missed", "who": "bart", "line": "The line.", "cards": [], "missing": [], "caveat": "An estimate.",
		"away": [{"who": "merrin", "line": "Away from one:", "cards": [{"id": "a", "text": "A"}]}, {"who": "fenwick", "line": "Away from another:", "cards": [{"id": "b", "text": "B", "why": "Because."}, {"id": "c", "text": "C", "why": ""}]}]}
	sheet.show_why(why)
	check(_words(sheet) == ["Why you lost", "The line.", "Away from one:", "A", "Away from another:", "B", "Because.", "C", "An estimate."], "whom the board ruled out, one at a time, each with their cards, and why where there's a reason to give")
