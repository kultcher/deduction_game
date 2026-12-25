## Michael's Nov 30 UI fixes (his wife's playtest): Clemency from the start of a nomination;
## A premise's File button greyed out until it argues something; a block reading names who lives
## there; the board outlines where the player was each phase and kept each lookout.
##   godot --headless --path . --script res://tools/test_ui_nov30.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const BoardModel = preload("res://game/board_model.gd")
const BoardView = preload("res://ui/board_view.gd")
const MainActions = preload("res://ui/main_actions.gd")
const GameMeeting = preload("res://game/game_meeting.gd")
const GameBoard = preload("res://game/game_board.gd")
const TermDefs = preload("res://ui/term_defs.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	call_deferred("_run")

func _labels(scene) -> Array:
	return scene.actions.get_children().filter(func(b): return b is Button and not b.is_queued_for_deletion()).map(func(b): return b.text)


func _button(scene, text: String) -> Button:
	for b in scene.actions.get_children():
		if b is Button and not b.is_queued_for_deletion() and b.text == text:
			return b
	return null

func _run() -> void:
	var scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	root.add_child(scene)
	scene.seed_box.value = 692
	scene._new_case()
	scene.roles_win.hide()
	await process_frame
	var g = scene.g

	# Nomination flow (Dec 1): Present, Press and Proceed from the start; the vote
	# waits until Proceed; Clemency is offered from the start.
	var a = g.w.living()[0]
	var b = g.w.living()[1]
	g.state = "nomination"
	g.w.meeting["pending"] = {"by": a.id, "nominee": b.id, "press": "open"}
	MainActions.refresh(scene)
	await process_frame
	var labels: Array = _labels(scene)
	check(labels.has("Present a case about them…") and labels.has("Press them before the town…") and labels.has("Proceed") and labels.has("Invoke Clemency (once per case)"), "the nomination opens with Present, Press, Proceed and Clemency (%s)" % str(labels))
	check(not labels.has("Vote to execute") and not labels.has("Vote to spare"), "and the vote buttons wait until Proceed")
	# Present is disabled once a case is on this nomination — but not by a case
	# presented from the floor today (two separate budgets).
	var put: Button = _button(scene, "Present a case about them…")
	check(put != null and not put.disabled, "Present starts live on a fresh nomination")
	# Tooltip lookup is by prefix match on the label (Dec 7 rename): the floor
	# key "Present a case…" must not steal the nomination button's tooltip, and
	# vice versa. (The live nomination button's tooltip is overridden in
	# main_actions.gd — "You have no cases naming this person…" when no case is
	# filed — so the prefix table itself is pinned here, not the button.)
	check(TermDefs.control_tip("Present a case…") == "Put a filed case to the whole town. Once per meeting.", "control_tip gives the floor button its tooltip")
	check(TermDefs.control_tip("Present a case about them…") == "Put one filed case about the nominee to the town before the vote. It doesn't use your Present.", "control_tip still gives the nomination button its own tooltip")
	g.statement_used = true
	MainActions.refresh(scene)
	await process_frame
	put = _button(scene, "Present a case about them…")
	check(put != null and put.disabled and "already put a case" in put.tooltip_text, "Present is greyed out with a reason once a case is on the nomination")
	g.statement_used = false
	g.presented_today = true
	MainActions.refresh(scene)
	await process_frame
	put = _button(scene, "Present a case about them…")
	check(put != null and not put.disabled, "a floor case today does not grey it out")
	g.presented_today = false
	g.state = "day"
	g.w.meeting.erase("pending")

	# Nominating on a case starts with Present greyed out, and Press auto-flows to
	# Proceed (the case is already on the nomination).
	g.w.day = 2
	g.w.phase = C.EVENING
	g.stream_meeting = false
	GameMeeting._start_meeting(g)
	var t = g.w.living().filter(func(n): return not n.silenced and g.w.can_nominate("player", n.id) == "")[0]
	var filed: int = GameBoard.file_deduction(g, {"type": "evil", "a": t.id}, [g.board.filter(func(c): return c.get("kind", "") in ["sighting", "info", "claim"])[0].n])
	check(filed > 0, "setup: a case against the nominee is filed")
	g.command("nominate " + t.name.to_lower())
	check(g.state == "nomination" and g.statement_used, "nominating on the case spends the statement")
	MainActions.refresh(scene)
	await process_frame
	put = _button(scene, "Present a case about them…")
	labels = _labels(scene)
	check(put != null and put.disabled, "Present starts greyed out on a nomination made on a case")
	check(labels.has("Press them before the town…") and labels.has("Proceed") and not labels.has("Vote to execute"), "Press and Proceed are offered, the vote still waits")
	g.command("press skip")
	MainActions.refresh(scene)
	await process_frame
	labels = _labels(scene)
	check(labels.has("Vote to execute") and labels.has("Vote to spare") and not labels.has("Present a case about them…") and not labels.has("Proceed"), "pressing with a case on the nomination auto-Proceeds to the vote-only step")
	# Playtest 58715: a click that arrives just as the vote row is rebuilt is swallowed, so a
	# second click meant for Proceed can't cast a vote or spend Clemency.
	var spare: Button = _button(scene, "Vote to spare")
	spare.pressed.emit()
	check(g.state == "nomination", "a click on the rebuilt vote row at once is ignored")
	scene._vote_row_built_ms = Time.get_ticks_msec() - MainActions.VOTE_SETTLE_MS - 1
	var hit := [false]
	MainActions.settled(scene, func(): hit[0] = true).call()
	check(hit[0], "a deliberate click, once the row has settled, goes through")
	g.command("vote no")
	check(g.state == "meeting", "and the vote resolves the nomination")

	# Open-floor button (Dec 7): renamed "Present a case…" and its tooltip must
	# survive the rename — the tooltip is looked up by prefix match on the label,
	# so a missing key would silently empty it.
	MainActions.refresh(scene)
	await process_frame
	var floor: Button = _button(scene, "Present a case…")
	check(floor != null and floor.tooltip_text == "Put a filed case to the whole town. Once per meeting.", "the floor button is 'Present a case…' with its tooltip (%s)" % (floor.tooltip_text if floor != null else "<missing>"))
	check(not _labels(scene).has("Present a deduction to everyone…"), "the old 'Present a deduction' label is gone")

	# A premise's File button: greyed out, with a reason, until it argues something.
	scene._open_live_workshop()
	await process_frame
	var ws = scene.case_view.workshop.editor
	ws._sync()
	var filing: Dictionary = ws.file_state(ws.board.selected)
	check(filing.disabled and filing.tip == ws.FILE_NEEDS_CASE, "File is greyed out with a reason on a blank premise")

	# A block reading names its residents, the dead marked.
	var blk: String = g.w.npcs[0].home_block
	var card: Dictionary = {"kind": "info", "role": "surveyor", "data": {"block": blk, "same": true}}
	var line: String = BoardView.residents_line(card, g.w)
	var expect: Array = g.w.npcs.filter(func(m): return m.home_block == blk).map(func(m): return m.name)
	check(line.begins_with(BoardView.RESIDENTS_PREFIX) and expect.all(func(nm): return nm in line), "a Surveyor reading names who lives on its block (%s)" % line)
	check(BoardView.residents_line({"kind": "info", "role": "seer", "data": {"pair": ["a", "b"]}}, g.w) == "", "other readings don't")

	# The board outlines where the player was: by place only.
	var ctx: Dictionary = {"day": 2, "phase": C.MORNING, "rows_by": "place", "people": [], "blocks": C.BLOCKS.keys(),
		"presence": [{"block": "market", "time": {"day": 1, "phase": C.MORNING}, "kind": "visit"},
			{"block": "docks", "time": {"day": 1, "phase": C.NIGHT}, "kind": "lookout"}]}
	var lay: Dictionary = BoardModel.layout([], "places", ctx)
	check(lay["presence"].size() == 2 and lay["presence"].values().has("visit") and lay["presence"].values().has("lookout"), "a visited phase and a lookout are marked (%s)" % str(lay["presence"]))
	# The game stores a watched phase by name: it lands in its own column (Codex P2 on #667).
	g.watched = [{"day": 1, "phase": "evening", "block": "market"}]
	var pres: Array = BoardView.presence(g)
	check(pres.size() >= 1 and int(pres[0]["time"]["phase"]) == C.EVENING, "an evening visit is outlined in the evening column (%s)" % str(pres))
	ctx["rows_by"] = "person"
	check(BoardModel.layout([], "places", ctx)["presence"].is_empty(), "rows by person: no block outlines")

	print("UI Nov 30: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
