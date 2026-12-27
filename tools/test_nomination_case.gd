## Present a case about the nominee (option (b), Michael, Nov 19): on a nomination the player's
## one word is a filed case about the nominee, judged as at the podium. There's no bare
## "accuse" or "defend", no free nudge to the vote, no trust change for speaking, and it
## doesn't spend the meeting's Present. The town answers it aloud, summarised as at the
## meeting's floor (game/response_bundles.gd).
##   godot --headless --path . --script res://tools/test_nomination_case.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Game = preload("res://game/game.gd")
const GameMeeting = preload("res://game/game_meeting.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const MainActions = preload("res://ui/main_actions.gd")
const WorkshopCanvas = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var g = _meeting_game(8105)
	var t = g.w.living_good()[0]
	var other = g.w.living_good()[1]
	var against: int = _file_case(g, t.id, "evil", _evidence_cards(g, 2))
	var elsewhere: int = _file_case(g, other.id, "evil", _evidence_cards(g, 2))
	var plain: int = _evidence_cards(g, 1)[0]
	_check(GameMeeting.nomination_cases(g, t.id).map(func(c): return int(c.n)) == [against], "only the live case about the nominee can be put")
	g.command("nominate %s raw" % t.name.to_lower())
	_check(g.state == "nomination", "the nomination opens")
	var nominee_trust: float = t.trust

	# The old bare statements are gone.
	var old: String = g.command("accuse")
	_check(not g.statement_used and "case <case#>" in old, "'accuse' is no longer a command; the error offers 'case' (%s)" % old)
	_check(not g.statement_used and not ("Cannot" in g.command("defend %d" % against)) and not g.statement_used, "'defend' isn't either")

	# Only a filed case about the nominee.
	var r1: String = g.command("case %d" % plain)
	_check(not g.statement_used and "Only a filed case" in r1, "a plain card is refused (%s)" % r1)
	var r2: String = g.command("case %d" % elsewhere)
	_check(not g.statement_used and "isn't about %s" % t.name in r2, "a case about someone else is refused (%s)" % r2)

	# The case is put and judged.
	g.workshop_deliveries.clear()
	g.command("case %d" % against)
	_check(g.statement_used, "putting the case uses the player's one word on the nomination")
	# The town answers aloud, summarised as at the meeting's floor (Michael, Nov 19): every
	# listener but the nominee is heard once, as a representative, a bundled log line or alone.
	var said: Array = g.last_events.filter(func(e): return e.get("k", "") == "speech")
	var ids: Array = said.map(func(e): return str(e.speaker))
	var hearers: Array = g.w.living().filter(func(v): return v != t and not v.silenced).map(func(v): return v.id)
	_check(not hearers.is_empty() and hearers.all(func(id): return ids.has(id)), "every listener's answer to the case is said (%d answers for %d listeners)" % [said.size(), hearers.size()])
	var reps: Array = said.filter(func(e): return e.has("room"))
	var agreed: Array = []
	for rp in reps:
		agreed.append_array(rp.room.people.map(func(a): return a.speaker))
	var bundled: Array = said.filter(func(e): return e.get("bundled", false)).map(func(e): return e.speaker)
	_check(reps.size() <= 1 and agreed.all(func(id): return bundled.has(id)) and agreed.size() == bundled.size(), "the room strip shows exactly the bundled lines (%s)" % str(agreed))
	_check(not reps.is_empty() and not bundled.is_empty(), "(fixture) some answered alike, so the answers were summarised (%d rows)" % (said.size() - bundled.size()))
	_check(not g.presented_today, "it doesn't spend the meeting's Present")
	_check(g.public_presentations.has(against), "the case is now public")
	_check(g.w.meeting.pending.get("statement", "") == "", "no stance reaches the vote as a free nudge")
	_check(is_equal_approx(t.trust, nominee_trust), "speaking costs no trust with the nominee")
	var logged: Array = g.w.dlog.entries.filter(func(e): return e.get("type", "") == "player_statement")
	_check(logged.size() == 1 and logged[0].data.statement == "accuse" and logged[0].data.case, "the log records a case against them")
	var heard = g.w.living().filter(func(v): return v != t)[0]
	_check(heard.claim_record.has(t.id) and str(heard.claim_record[t.id].type) == "evil", "the town records the player's stance from the case")
	var again: String = g.command("case %d" % against)
	_check("already put a case" in again, "only once per nomination (%s)" % again)
	g.command("vote no")
	_check(g.state == "meeting", "the vote follows as before")

	# A case that clears the nominee speaks for them.
	var g2 = _meeting_game(8106)
	var t2 = g2.w.living_good()[0]
	var clears: int = _file_case(g2, t2.id, "good", _evidence_cards(g2, 2))
	_check(GameMeeting.case_direction(g2.board[clears - 1], t2.id) == "defend", "a case that says they're good speaks for them")
	g2.command("nominate %s raw" % t2.name.to_lower())
	g2.command("case %d" % clears)
	var logged2: Array = g2.w.dlog.entries.filter(func(e): return e.get("type", "") == "player_statement")
	_check(g2.statement_used and logged2.size() == 1 and logged2[0].data.statement == "defend", "and is logged as a defence")
	_test_vote_waits_for_proceed()
	await _test_case_after_proceed()
	print("Nomination case: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## A nominee the player can press: living, not silenced, nominable.
func _pressable(g) -> Array:
	return g.w.living().filter(func(n): return not n.silenced and g.w.can_nominate("player", n.id) == "")


func _test_vote_waits_for_proceed() -> void:
	# The vote waits for Proceed (Dec 1): 'hear', a case, or auto-Proceed.
	var g3 = _meeting_game(8107)
	var t3 = g3.w.living_good()[0]
	g3.command("nominate %s raw" % t3.name.to_lower())
	var early: String = g3.command("vote no")
	_check("isn't open yet" in early and g3.state == "nomination", "voting before Proceed is refused (%s)" % early)
	g3.command("hear")
	_check(g3.w.meeting.pending.get("proceeded", false), "Proceed opens the vote")
	g3.command("vote no")
	_check(g3.state == "meeting", "and the vote follows")
	var g4 = _meeting_game(8108)
	var t4 = _pressable(g4)[0]
	g4.command("nominate %s raw" % t4.name.to_lower())
	g4.command("press skip")
	_check(not g4.w.meeting.pending.get("proceeded", false), "a skipped press with no case on the nomination does not proceed")
	_check("isn't open yet" in g4.command("vote no"), "so the vote still waits")
	g4.command("hear")
	g4.command("vote no")
	_check(g4.state == "meeting", "until Proceed")
	var g5 = _meeting_game(8109)
	var t5 = _pressable(g5)[0]
	_file_case(g5, t5.id, "evil", _evidence_cards(g5, 2))
	g5.command("nominate %s" % t5.name.to_lower())
	_check(g5.statement_used, "nominating on a case spends the statement")
	g5.command("press skip")
	_check(g5.w.meeting.pending.get("proceeded", false), "pressing with a case already on the nomination auto-Proceeds")
	g5.command("vote no")
	_check(g5.state == "meeting", "straight to the vote")

func _meeting_game(sd: int):
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(sd, 7)
	if g.state == "approach":
		g.command("decline")
	g.w.day = 2
	g.w.phase = C.EVENING
	g.stream_meeting = false
	GameMeeting._start_meeting(g)
	return g

func _file_case(g, target_id: String, type: String, board_numbers: Array) -> int:
	var view: Dictionary = WorkshopCanvas.view(g)
	var model = CanvasModel.new(view)
	var root: String = model.selected
	model.nodes[root].conclusion = {"type": type, "target": target_id, "at": view.alignment_epoch}
	for num in board_numbers:
		var node: String = "e:" + WorkshopCanvas.Evidence.normalize_card(g.board[int(num) - 1]).id
		if model.nodes.has(node):
			model.connect_cards(node, root)
	return WorkshopCanvas.file(g, model.compile(root), 0)

func _evidence_cards(g, n: int) -> Array:
	var out: Array = []
	for c in g.board:
		if c.get("kind", "") in ["sighting", "info", "claim", "alibi", "location", "evening"] and not c.get("deleted", false):
			out.append(int(c.n))
		if out.size() >= n:
			break
	return out


## Playtest 70821 (Michael, Dec 26): press, Proceed, file a case, and it can still be put before the vote.
func _test_case_after_proceed() -> void:
	await process_frame   # the tree has to be running before the screen is built
	var scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	root.add_child(scene)
	scene._new_case()
	scene.roles_win.hide()
	await process_frame
	# Setup only: a day 2 meeting with someone who can be pressed, and two cards for a case.
	var found: Dictionary = FixtureSeeds.search_deal(func(d):
		if d.state == "approach":
			d.command("decline")
		d.w.day = 2
		d.w.phase = C.EVENING
		d.stream_meeting = false
		GameMeeting._start_meeting(d)
		return {"on": _pressable(d)[0]} if d.state == "meeting" and not _pressable(d).is_empty() and _evidence_cards(d, 2).size() == 2 else {}, 7, 1, 40)
	_check(not found.is_empty(), "(fixture) a meeting with someone to press and cards for a case")
	if found.is_empty():
		scene.queue_free()
		return
	var g = found.g
	var t = found.on
	scene.g = g
	scene.meeting_view.set_game(g)
	g.command("nominate %s raw" % t.name.to_lower())
	g.command("press night 0")
	_check(g.state == "nomination" and not g.w.meeting.pending.get("proceeded", false), "a press doesn't proceed by itself")
	MainActions.refresh(scene)
	# A click queued from the press menu lands on the new row: Proceed ignores it.
	_button(scene, "Proceed").pressed.emit()
	_check(not g.w.meeting.pending.get("proceeded", false), "a second click right after the press doesn't Proceed")
	scene._vote_row_built_ms = Time.get_ticks_msec() - MainActions.VOTE_SETTLE_MS - 1
	_button(scene, "Proceed").pressed.emit()
	_check(g.w.meeting.pending.get("proceeded", false), "a deliberate one does")
	var spoke: Array = g.w.meeting.pending.get("supporters", []).duplicate()
	MainActions.refresh(scene)
	var put = _button(scene, "Present a case about them…")
	_check(put != null and not put.disabled and _button(scene, "Vote to spare") != null, "Present stays beside the votes after Proceed")
	var n: int = _file_case(g, t.id, "evil", _evidence_cards(g, 2))
	_check("case <case#>" in g.command("look"), "with a case filed since, the prompt offers it")
	g.command("case %d" % n)
	_check(g.statement_used and g.public_presentations.has(n), "the case filed after Proceed is put to the town")
	var said: Array = g.last_events.filter(func(e): return e.get("k", "") == "speech").map(func(e): return str(e.speaker))
	var hearers: Array = g.w.living().filter(func(v): return v != t and not v.silenced).map(func(v): return v.id)
	_check(hearers.all(func(id): return said.count(id) == 1), "each listener answers it once, and the supporters don't speak again")
	_check(g.w.meeting.pending.get("supporters", []) == spoke, "the town's speeches for and against aren't run twice")
	MainActions.refresh(scene)
	_check(_button(scene, "Present a case about them…") == null and _button(scene, "Vote to execute") != null, "with a case on the nomination, only the vote is left")
	_check("already put a case" in g.command("case %d" % n), "and no second case")
	g.command("vote yes")
	_check(g.state == "meeting", "then the vote")
	scene.queue_free()
	await process_frame

func _button(scene, label: String):
	for b in scene.actions.get_children():
		if b is Button and b.text == label and not b.is_queued_for_deletion():
			return b
	return null
