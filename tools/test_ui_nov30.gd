## Michael's Nov 30 UI fixes (his wife's playtest): Clemency from the start of a nomination;
## File / update case greyed out until a case is selected; a block reading names who lives
## there; the board outlines where the player was each phase and kept each lookout.
##   godot --headless --path . --script res://tools/test_ui_nov30.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const BoardModel = preload("res://game/board_model.gd")
const BoardView = preload("res://ui/board_view.gd")
const MainActions = preload("res://ui/main_actions.gd")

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

func _run() -> void:
	var scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	root.add_child(scene)
	scene.seed_box.value = 692
	scene._new_case()
	scene.roles_win.hide()
	await process_frame
	var g = scene.g

	# Clemency: offered as soon as a townsperson's nomination opens, before "Hear the town".
	var a = g.w.living()[0]
	var b = g.w.living()[1]
	g.state = "nomination"
	g.w.meeting["pending"] = {"by": a.id, "nominee": b.id, "press": "open"}
	MainActions.refresh(scene)
	await process_frame
	var labels: Array = _labels(scene)
	check(labels.has("Hear the town") and labels.has("Invoke Clemency (once per case)"), "Clemency is offered before the town is heard (%s)" % str(labels))
	g.state = "day"
	g.w.meeting.erase("pending")

	# File / update case: greyed out, with a reason, until a case is selected.
	scene._open_live_workshop()
	await process_frame
	var ws = scene.case_view.workshop.editor
	ws._sync()
	var fb: Button = ws.file_button
	check(fb != null and fb.disabled and fb.tooltip_text == ws.FILE_NEEDS_CASE, "File is greyed out with a reason when no case is selected")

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
