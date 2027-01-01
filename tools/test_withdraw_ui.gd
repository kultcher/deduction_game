## Taking a case back in public, as the player sees it (BACKLOG "Believable public
## revisions"; Michael's wording, Nov 18): the command and its narration, the refusals,
## the card list's mark, and the revision-with-new-evidence narration.
##   godot --headless --path . --script res://tools/test_withdraw_ui.gd
extends SceneTree

const GameBoard = preload("res://game/game_board.gd")
const Game = preload("res://game/game.gd")
const Live = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")
const Solver = preload("res://workshop/solver.gd")
const GamePresentation = preload("res://game/game_presentation.gd")
const CardList = preload("res://ui/card_list.gd")
const Pickers = preload("res://ui/main_pickers.gd")

var checks = 0
var fails = 0
var _texts: Dictionary = {}

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.detailed_logging = false
	g.new_case(692, 7)
	g.w.day = 2
	var goods: Array = g.w.living_good()
	var reader = goods[0]
	var other = goods[2]
	var accused = goods[1]
	var dowse: int = _read(g, reader, "dowser", 1, _crowd(g, reader, accused.id))
	var case_n: int = _file(g, accused.id, [dowse])
	check(case_n > 0, "a case can be filed")
	if case_n <= 0:
		quit(1)
		return
	# Nobody has heard it yet: nothing to take back (Michael, playtest 73881, note 2).
	check(not GamePresentation.case_presented(g, case_n) and not Pickers.can_take_back(g, g.board[case_n - 1]), "a filed case nobody heard can't be taken back")
	check(GamePresentation.workshop_withdraw_public(g, case_n) == "You haven't presented case #%d to anyone." % case_n and not g.board[case_n - 1].get("withdrawn", false),
		"and typing it is refused")
	g.public_presentations[case_n] = 2
	check(GamePresentation.case_presented(g, case_n) and Pickers.can_take_back(g, g.board[case_n - 1]), "once presented, it can")
	g.public_presentations.erase(case_n)
	# A revision that cites a new card, after the town heard the first version.
	var second: int = _read(g, other, "dowser", 1, _crowd(g, other, accused.id))
	var rev_n: int = _file(g, accused.id, [dowse, second], case_n)
	check(rev_n > 0, "a revision can be filed")
	g.public_presentations[case_n] = 2
	var line: String = GamePresentation._revision_narration(g, g.board[rev_n - 1])
	check(line.begins_with("You stand and revise case #%d in light of something new: " % case_n) and line.ends_with("."),
		"a revision with new evidence is narrated, naming the new card (got %s)" % line)
	check(GamePresentation._revision_narration(g, g.board[case_n - 1]) == "", "a first filing isn't narrated as a revision")

	# Only at the meeting: typed anywhere else, it's refused and nothing is taken back (Steward, Nov 19).
	var state_before: String = g.state
	g.state = "day"
	g.command("withdraw %d" % rev_n)
	check(_text(g, "error") == g.WITHDRAW_OUTSIDE_MEETING and not g.board[rev_n - 1].get("withdrawn", false), "away from the meeting, a typed withdraw is refused (got %s)" % _text(g, "error"))
	g.state = "meeting"
	# The command, the narration, and the board's mark.
	g.command("withdraw %d" % case_n)
	var refused: String = _text(g, "error")
	check(refused.contains("replaced by case #%d. Take that one back instead." % rev_n), "a replaced case points to its revision (got %s)" % refused)
	g.command("withdraw %d" % rev_n)
	check(_text(g, "narration") == "You stand and take back case #%d." % rev_n, "taking a case back is narrated, with no claimed cost (got %s)" % _text(g, "narration"))
	check(g.board[rev_n - 1].get("withdrawn", false), "the case is marked withdrawn")
	check(CardList.line_for(g.board[rev_n - 1]).contains("taken back on day 2"), "the card list says when (got %s)" % CardList.line_for(g.board[rev_n - 1]))
	g.command("withdraw %d" % rev_n)
	check(_text(g, "error") == "You've already taken back case #%d." % rev_n, "twice is refused in plain words (got %s)" % _text(g, "error"))
	g.command("withdraw 999")
	check(_text(g, "error") == "There's no case #999.", "a missing case is named (got %s)" % _text(g, "error"))
	g.command("withdraw %d" % dowse)
	check(_text(g, "error") == "Only a case you've filed can be taken back.", "evidence can't be taken back (got %s)" % _text(g, "error"))
	g.state = state_before
	print("Withdraw UI: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _text(g, kind: String) -> String:
	for e in g.last_events:
		if str(e.get("k", "")) == kind:
			return str(e.get("text", ""))
	return ""

## A Dowser's "a Minion among them" about `who` and one other: the last of the town who is neither them nor `reader`.
func _crowd(g, reader, who: String) -> Dictionary:
	return {"group": [who, g.w.npcs.filter(func(p): return p != reader and p.id != who)[-1].id], "yes": true, "block": "market"}

func _read(g, source, role: String, day: int, data: Dictionary) -> int:
	var number: int = GameBoard.add_card(g, {"kind": "info", "source": source.id, "role": role, "day": day,
		"phase": 0, "data": data, "text": "%s %s day %d: %s" % [source.id, role, day, JSON.stringify(data)]})
	_texts[number] = g.board[number - 1].text
	return number

func _file(g, target: String, support: Array, previous: int = 0) -> int:
	var view: Dictionary = Live.view(g)
	var model = CanvasModel.new(view)
	model.contradiction_links = true
	model.marked_answers = false
	var premise: String = model.add_premise(target, "evil", Vector2(400, 40))
	for number in support:
		for id in model.nodes:
			var nd = model.nodes[id]
			if nd.kind == "evidence" and Solver.card_by_id(view, nd.card).get("text", "") == str(_texts.get(number, "")):
				model.connect_cards(id, premise)
	var n: int = Live.file(g, model.compile(premise), previous)
	if n <= 0:
		print("FILE FAILED: %s" % g.last_error)
	return n
