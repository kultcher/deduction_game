## A case the town has heard is graded the same while it's being edited, once the edit is filed, and in a town that never heard it.
##   godot --headless --path . --script res://tools/test_grade_revising.gd
## On two cases Michael put to the town in playtest 84166, from its Day 3 board, each with one card taken out.
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Live = preload("res://game/workshop_canvas.gd")
const CasePulls = preload("res://game/case_pulls.gd")
const Evidence = preload("res://workshop/live_evidence.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _town():
	return Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day3.town")).g

func _run() -> void:
	for t in [[76, 22], [118, 67]]:
		var n: int = t[0]
		var g = _town()
		var edited: Dictionary = CasePulls._without(g.board[n - 1].workshop_case, [str(Evidence.normalize_card(g.board[t[1] - 1]).id)])
		var unsaid: Dictionary = Live.test_juror(g, edited)
		var editing: Dictionary = Live.test_juror(g, Live.revising(g, edited, n))
		check(editing.get("ready", false), "#%d without #%d can be graded as an edit (%s)" % [n, t[1], str(editing.get("issues", []))])
		var fresh = _town()
		fresh.public_presentations.erase(n)   # injected: a town that never heard it
		var never: Dictionary = Live.test_juror(fresh, edited)
		check(absf(editing.lr - never.lr) < 0.001 and editing.category == never.category, "it's graded as in a town that never heard #%d (x%.2f, %s)" % [n, editing.lr, editing.category])
		check(absf(unsaid.lr - never.lr) > 0.2, "which it isn't with the heard version left standing (x%.2f)" % unsaid.lr)
		var filed: int = Live.file(g, edited, n)
		check(absf(Live.test_juror(g, g.board[filed - 1].workshop_case).lr - never.lr) < 0.001, "and the grade doesn't change when it's filed")
	var g = _town()
	var same: Dictionary = g.board[75].workshop_case
	check(Live.revising(g, same, 76) == same and Live.revising(g, same, 0) == same, "a case not edited, or not filed, is left as it is")
	check(not Live.revising(g, CasePulls._without(same, [same.cards[0]]), 76) == same and not same.has("revises"), "and marking an edit leaves the filed case alone")
	var fewer: Dictionary = CasePulls._without(same, [same.cards[0]])
	var later: int = Live.file(g, fewer, 76)
	check(Live.revising(g, CasePulls._without(same, [same.cards[1]]), 76).get("revises", 0) == later, "an edit of an old version replaces the latest one, as filing it does")
	g.board[later - 1]["deleted"] = true
	check(Live.revising(g, same, later) == same, "and an edit of a deleted case is a new case, as filing it makes it (Codex on #1560)")
	print("%d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)
