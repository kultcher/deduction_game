## UI control flow (Nov 7, with Michael): nothing moves on while something is being shown.
##   - An approach waits for an answer: a wait (or anything else) doesn't get past it.
##   - While the stage speaks or the vote is counted, the action pane offers only Continue
##     (or finishing the count), the command box is off, and map clicks don't act.
##   - The log follows the stage: a speaker's lines reach it when they come forward.
##   - Traces from a search that ends the evening are read before the meeting starts.
##   - Before you move, the pane examines blocks, then visits the one you're looking at;
##     nobody's offered for a talk until you've clicked them.
##   - "Ask seen" never covers this phase; someone who sought you out to tell you their
##     gift shares every sighting they remember.
##   godot --headless --path . --script res://tools/test_control_flow.gd
extends SceneTree
const MainActions = preload("res://ui/main_actions.gd")

const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const Tuning = preload("res://sim/tuning.gd")

var _checks: int = 0
var _fails: int = 0


func _check(ok: bool, label: String) -> void:
	_checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		_fails += 1
		push_error("FAIL: " + label)


func _initialize() -> void:
	call_deferred("_run")


func _labels(scene) -> Array:
	return scene.actions.get_children().filter(func(b): return b is Button and not b.is_queued_for_deletion()).map(func(b): return b.text)


func _press(scene, label: String) -> bool:
	for b in scene.actions.get_children():
		if b is Button and not b.is_queued_for_deletion() and b.text == label:
			b.pressed.emit()
			return true
	return false


func _speech(id: String, name: String, text: String) -> Dictionary:
	return {"k": "speech", "speaker": id, "name": name, "text": text, "statement": text, "expression": "neutral", "expression_strength": 1}


func _log(scene) -> String:
	return scene.out.get_parsed_text()


func _run() -> void:
	var scene = load("res://ui/main.tscn").instantiate()
	scene.pacing_enabled = false   # drives commands synchronously across nights (test_pacing covers the overlay)
	root.add_child(scene)
	scene.show_script_at_start = false
	scene.seed_box.value = 25923
	scene._new_case()
	scene.roles_win.hide()
	await process_frame
	await _test_approach(scene)
	await _test_day_pane(scene)
	await _test_lock(scene)
	await _test_meeting_log(scene)
	_test_review_fixes(scene)
	await _test_traces_before_meeting(scene)
	await _test_talk_holds_phase(scene)
	await _test_reading_holds_phase(scene)
	_test_sightings()
	print("Control flow: %d checks, %d failures" % [_checks, _fails])
	scene.queue_free()
	await process_frame
	quit(1 if _fails > 0 else 0)


func _fresh(scene, seed_v: int) -> void:
	scene.seed_box.value = seed_v
	scene._new_case()
	scene.roles_win.hide()
	await process_frame


func _test_approach(scene) -> void:
	await _fresh(scene, 25923)
	var g = scene.g
	if g.state == "approach":
		g.command("decline")
	var n = g.w.living_good()[0]
	for agenda in ["gossip", "protect"]:
		g.state = "approach"
		g.moved = false
		g.approach = {"npc": n, "agenda": agenda, "what": "vigil"}
		var ph: int = g.w.phase
		scene._run("wait")
		_check(g.state == "approach" and g.w.phase == ph, "a %s approach waits for an answer: 'wait' doesn't get past it" % agenda)
		scene._run("go tavern")
		_check(g.state == "approach" and not g.moved, "nor does walking off (%s)" % agenda)
		MainActions.refresh(scene)
		_check(not _labels(scene).any(func(t): return t.begins_with("Wait")), "the pane offers only the answers (%s)" % str(_labels(scene)))
	g.command("no")
	_check(g.state == "day", "an answer moves on")


func _test_day_pane(scene) -> void:
	await _fresh(scene, 25923)
	var g = scene.g
	if g.state == "approach":
		scene._run("decline")
	scene._refresh_all()
	var labels: Array = _labels(scene)
	_check(not labels.any(func(t): return t.begins_with("Talk to ")), "before you've clicked anyone, nobody's offered for a talk (%s)" % str(labels))
	var blocks: Array = C.BLOCKS.keys()
	_check(blocks.all(func(b): return ("Examine " + C.block_name(b)) in labels), "the pane examines each block")
	var b0: String = blocks[0]
	_press(scene, "Examine " + C.block_name(b0))
	labels = _labels(scene)
	_check(scene.map.zoom_block == b0 and ("Visit " + C.block_name(b0)) in labels and "Back to town view" in labels and not labels.any(func(t): return t.begins_with("Examine ")),
		"examining a block zooms in and offers Visit and Back (%s)" % str(labels))
	_press(scene, "Back to town view")
	_check(scene.map.zoom_block == "" and _labels(scene).any(func(t): return t.begins_with("Examine ")), "Back returns to the town view")
	var someone = g.w.living().filter(func(n): return g.can_see_ui(n) and n.busy_with == "")
	if not someone.is_empty():
		# Item 1 (Dec 1): clicking a person on a zoomed-in block selects their
		# profile and offers "Talk to <name>" — the same walk-to-talk the Townsfolk
		# list offers (it asks first, then walks you over and talks). The click
		# itself moves nobody, starts no conversation, and doesn't zoom: the block
		# is already the one you're looking at.
		var their_block: String = g.w.loc_block(someone[0].loc)
		_press(scene, "Examine " + C.block_name(their_block))
		_check(scene.map.zoom_block == their_block, "examining their block zooms in (%s)" % their_block)
		scene._on_map_clicked("npc", someone[0].id)
		labels = _labels(scene)
		_check(scene.profile.current() == someone[0].id and scene._day_pick == someone[0].id,
			"clicking a person selects their profile (%s)" % someone[0].name)
		_check(not g.moved and scene.map.zoom_block == their_block and labels.any(func(t): return t == "Talk to " + someone[0].name),
			"and offers Talk to %s without moving or zooming (%s)" % [someone[0].name, str(labels)])
		_press(scene, "Back to town view")
	_press(scene, "Examine " + C.block_name(b0))
	_press(scene, "Visit " + C.block_name(b0))
	# Visit asks first, like "Travel to <block>" (Michael, Nov 28); confirm it.
	var ask = scene.get_node_or_null("TravelConfirm")
	_check(not g.moved and (ask != null or preload("res://ui/travel_confirm.gd").skip_confirm()), "Visit asks before going")
	if ask != null:
		ask.find_children("*", "Button", true, false).filter(func(b): return b.text == "Travel")[0].pressed.emit()
	_check(g.moved and g.w.loc_block(g.loc) == b0, "Visit goes to the block (%s)" % g.loc)


func _test_lock(scene) -> void:
	await _fresh(scene, 25923)
	var g = scene.g
	if g.state == "approach":
		scene._run("decline")
	scene._refresh_all()
	var n = g.w.living()[0]
	var stage = scene.meeting_view.stage
	stage.push([_speech(n.id, n.name, "Hear me out."), _speech(g.w.living()[1].id, g.w.living()[1].name, "And me.")])
	scene._refresh_all()
	_check(_labels(scene) == ["Continue"], "while someone speaks, the pane offers only Continue (%s)" % str(_labels(scene)))
	_check(not scene.input.editable, "and the command box is off")
	var ph: int = g.w.phase
	scene._on_submit("wait")
	scene._on_map_clicked("location", "tavern")
	_check(g.w.phase == ph and not g.moved, "typed commands and map clicks don't act meanwhile")
	_press(scene, "Continue")
	_press(scene, "Continue")
	_check(stage.speaker_label.text == g.w.living()[1].name, "Continue brings the next speaker on")
	_press(scene, "Continue")
	_press(scene, "Continue")
	await process_frame
	_check(not stage.busy() and not _labels(scene).any(func(t): return t.begins_with("Talk to ")) and _labels(scene).any(func(t): return t.begins_with("Examine ")) and scene.input.editable,
		"once it's all said, the actions come back (%s)" % str(_labels(scene)))
	# A count going round holds things too.
	var mv = scene.meeting_view
	mv._res = {"order": []}
	mv._t = 0.0
	MainActions.refresh(scene)
	_check(_labels(scene) == ["Finish the count"], "while the hand goes round, the pane offers only finishing the count")
	mv.finish()
	scene._refresh_all()
	_check(not _labels(scene).has("Finish the count"), "then the actions come back")


## A talk's last answer ends the phase in the game, but the screen keeps the old phase (the
## clock above all) until the player leaves the conversation (Michael, Nov 19).
func _test_talk_holds_phase(scene) -> void:
	await _fresh(scene, 25923)
	var g = scene.g
	if g.state == "approach":
		scene._run("decline")
	var n = null
	for x in g.w.living():
		if x.loc != "" and not x.loc.begins_with("home") and g.w.phase < C.EVENING:
			n = x
			break
	_check(n != null, "someone is out to talk to")
	if n == null:
		return
	scene._run("go " + n.loc)
	scene._run("talk " + n.name.to_lower())
	if g.state != "talk":
		_check(false, "the talk starts (state %s)" % g.state)
		return
	var label_before: String = scene.day_label.text
	var phase_before: int = g.w.phase
	var lines_before: Dictionary = {}
	for q in ["ask gift", "ask night", "ask today", "ask seen yesterday", "ask about " + g.w.living()[0].name.to_lower(), "ask about " + g.w.living()[1].name.to_lower()]:
		if scene.conversation_finished or g.state != "talk":
			break
		lines_before = {}
		for who in g.w.npcs:
			lines_before[who.id] = scene.cast_list._sub_line(who)
		scene._run(q)
		if g.state == "talk" and g.pending_request.size() > 0:
			scene._run("no")
	_check(scene.conversation_finished and g.w.phase != phase_before, "the last answer ends the phase in the game (state %s, finished %s)" % [g.state, scene.conversation_finished])
	_check(scene.day_label.text == label_before, "but the clock still shows the old phase (%s)" % scene.day_label.text)
	_check(scene.cast_list._frozen != null and scene.cast_list.mouse_filter == Control.MOUSE_FILTER_IGNORE, "and the townsfolk list holds its lines and ignores the pointer (Codex, #322)")
	_check(scene.cast_list._frozen == lines_before, "and the lines it holds are the old phase's, from before the last answer (playtest 52102)")
	scene._leave_finished_conversation()
	scene.finish_streaming()
	_check(scene.day_label.text != label_before, "leaving the conversation moves the clock on (%s)" % scene.day_label.text)
	_check(scene.cast_list._frozen == null and scene.cast_list.mouse_filter == Control.MOUSE_FILTER_STOP, "and the townsfolk list comes back to life")


## A reading that ends the phase (Town Hall records, tavern gossip) holds the old phase on
## screen until the player is done with the page, like a conversation (Michael, Nov 19).
func _test_reading_holds_phase(scene) -> void:
	await _fresh(scene, 25923)
	var g = scene.g
	if g.state == "approach":
		scene._run("decline")
	g.state = "day"
	g.w.phase = C.MORNING
	scene._refresh_all()
	var label_before: String = scene.day_label.text
	scene._run("go town_hall")
	if g.state == "approach":
		scene._run("decline")
	scene._run("records")
	_check(g.w.phase != C.MORNING, "reading the records ends the morning in the game")
	_check(scene._phase_held and not scene.inspect_pages.is_empty(), "and the records page is up, holding the phase")
	_check(scene.day_label.text == label_before, "the clock still shows the morning (%s)" % scene.day_label.text)
	_check(scene.cast_list._frozen != null, "the townsfolk list holds its lines")
	# A command from the menus (the cast in text, say) waits too: it would clear the page (Codex, #369).
	scene._run("cast")
	_check(scene._phase_held and not scene.inspect_pages.is_empty(), "a menu command doesn't clear the page or strand the hold")
	scene._inspect_next()
	scene.finish_streaming()
	_check(not scene._phase_held and scene.day_label.text != label_before, "Done moves the clock on (%s)" % scene.day_label.text)

	# Gossip ends the evening: the meeting waits, and so does the clock.
	await _fresh(scene, 25923)
	g = scene.g
	if g.state == "approach":
		scene._run("decline")
	g.state = "day"
	g.w.phase = C.EVENING
	scene._refresh_all()
	label_before = scene.day_label.text
	scene._run("go tavern")
	if g.state == "approach":
		scene._run("decline")
	scene._run("gossip")
	if scene.inspect_pages.is_empty():
		_check(false, "the tavern had gossip to read (state %s)" % g.state)
		return
	_check(scene._phase_held and scene.day_label.text == label_before, "after the gossip, the clock still shows the evening (%s)" % scene.day_label.text)
	if g.state in ["meeting", "nomination"]:
		_check(not scene._deferred_meeting_events.is_empty(), "the meeting's opening waits behind the gossip")
	scene._inspect_next()
	_check(scene._deferred_meeting_events.is_empty(), "Done lets the meeting's opening through")
	scene.finish_streaming()
	_check(not scene._phase_held and scene.day_label.text != label_before, "Done moves on to the meeting (%s, state %s)" % [scene.day_label.text, g.state])

	# A search that ends the phase with nothing to read shows the new phase at once, and its
	# headlines are queued once, not twice (Codex, #369).
	await _fresh(scene, 25923)
	g = scene.g
	if g.state == "approach":
		scene._run("decline")
	g.state = "day"
	g.w.phase = C.MORNING
	scene._refresh_all()
	scene.headlines.clear()
	scene._run("go market")
	if g.state == "approach":
		scene._run("decline")
	scene.headlines.clear()
	var before_search: int = g.w.phase
	scene._run("search")
	var shown: Array = scene.headlines.pending.duplicate()
	if not scene.headlines.current.is_empty():
		shown.push_front(scene.headlines.current)
	var made: Array = g.last_events.filter(func(e): return e.get("k", "") == "headline")
	if g.w.phase == before_search or not scene.inspect_pages.is_empty():
		_check(false, "a search that ends the morning with no trace page (phase %d, %d pages)" % [g.w.phase, scene.inspect_pages.size()])
	else:
		_check(not scene._phase_held, "a search with nothing to read doesn't hold the phase")
		_check(not made.is_empty() and shown.size() == made.size(), "its %d headline(s) are queued once each (%d queued)" % [made.size(), shown.size()])


func _test_meeting_log(scene) -> void:
	await _fresh(scene, 25923)
	var g = scene.g
	for i in range(40):
		if g.state == "meeting":
			break
		match g.state:
			"approach": scene._run("decline")
			"talk": scene._run("bye")
			_: scene._run("wait")
		scene.finish_streaming()
		scene.meeting_view.stage.clear()
		if scene.conversation_finished:
			scene._leave_finished_conversation()
			scene.finish_streaming()
			scene.meeting_view.stage.clear()
	_check(g.state == "meeting", "the day ends in a meeting")
	if g.state != "meeting":
		return
	var t = g.w.living().filter(func(n): return not n.silenced and g.w.can_nominate("player", n.id) == "")[0]
	scene._run("nominate %s raw" % t.name.to_lower())
	var stage = scene.meeting_view.stage
	var later: Array = stage.queue.filter(func(q): return q.speaker != "")
	_check(stage.busy(), "a nomination's speakers come forward on the stage")
	if not later.is_empty():
		var last_line: String = str(later.back().text).split("\n")[0]
		_check(not (last_line in _log(scene)), "a speaker still waiting isn't in the log yet")
		stage.clear()
		_check(last_line in _log(scene), "skipping to the circle logs them")
	else:
		var said: String = str(stage.current.get("text", "")).split("\n")[0]
		_check(said in _log(scene), "the speaker on stage is in the log")
		stage.clear()


## Review fixes (Codex, PR #101).
func _test_review_fixes(scene) -> void:
	var g = scene.g
	_check(g.state in ["meeting", "nomination"], "still at the meeting for the review checks (%s)" % g.state)
	if g.state not in ["meeting", "nomination"]:
		return
	var mv = scene.meeting_view
	# A count with nothing said after it still lets the actions back.
	var settled: Array = [0]
	mv.settled.connect(func(): settled[0] += 1)
	mv._after_count = [{"k": "narration", "text": "Votes to execute 2 of 5."}]
	mv._count_done()
	_check(settled[0] == 1 and not mv.presenting() and "Votes to execute 2 of 5." in _log(scene), "a count with nobody speaking after it settles (and logs)")
	# Someone speaking while you look at the map brings the circle back.
	scene.meeting_show_map = true
	scene._refresh_all()
	_check(not mv.visible, "the map can be up during the meeting")
	var n = g.w.living()[0]
	mv.stage.push([_speech(n.id, n.name, "Listen.")])
	scene._refresh_all()
	_check(mv.visible and not scene.meeting_show_map, "anyone speaking brings the circle back from the map")
	mv.stage.clear()


func _test_traces_before_meeting(scene) -> void:
	# Find an evening with a crime scene to search, then search it as the evening's action.
	for seed_v in [25923, 4242, 7101, 9001, 31337]:
		await _fresh(scene, seed_v)
		var g = scene.g
		for i in range(60):
			if g.state == "day" and not g.moved and g.w.phase == C.EVENING and not g.w.scenes.is_empty():
				break
			match g.state:
				"approach": scene._run("decline")
				"talk": scene._run("bye")
				"meeting": scene._run("done" if g.town_quiet else "wait")
				"nomination": scene._run("vote no" if g.w.meeting.pending.get("proceeded", false) else "hear")
				"night": scene._run("sleep")
				"over": break
				_: scene._run("wait")
			scene.finish_streaming()
			scene.meeting_view.finish()
			scene.meeting_view.stage.clear()
			if scene.conversation_finished:
				scene._leave_finished_conversation()
				scene.finish_streaming()
				scene.meeting_view.stage.clear()
		if not (g.state == "day" and g.w.phase == C.EVENING and not g.w.scenes.is_empty()):
			continue
		var sid: String = g.w.scenes.keys()[0]
		scene._run("go " + sid)
		scene._run("search")
		if scene.inspect_pages.is_empty() or g.state != "meeting":
			continue
		await process_frame
		_check(not scene.meeting_view.visible and scene.conversation_view.visible, "the evening's traces show before the meeting")
		_check(not scene.meeting_view.stage.is_visible_in_tree(), "the meeting's stage waits meanwhile")
		_check(not _labels(scene).any(func(t): return t.begins_with("Let the town") or t.begins_with("Nominate")), "no meeting actions while you read")
		while not scene.inspect_pages.is_empty():
			scene._inspect_next()
		for i in range(5):
			await process_frame
		_check(scene.meeting_view.visible, "once you've read them, the meeting comes forward")
		scene.finish_streaming()
		scene.meeting_view.stage.clear()
		return
	_check(false, "found an evening crime-scene search that ends in a meeting")


func _test_sightings() -> void:
	var Game = preload("res://game/game.gd")
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(7300, 7)
	if g.state == "approach":
		g.command("decline")
	var w = g.w
	var n = w.living_good()[0]
	var x = w.living_good()[1]
	var y = w.living_good()[2]
	var z = w.living_good()[3]
	# Day 1 morning: nothing earlier today to ask about.
	g.state = "talk"
	g.talk_with = n
	g.questions_left = 3
	g.events = []
	g.command("ask seen today")
	_check(g.last_events.any(func(e): return e.k == "error") and g.questions_left == 3, "first thing on day 1 there's no 'earlier today' to ask about")
	g.events = []
	g.command("ask seen morning")
	_check(g.last_events.any(func(e): return e.k == "error") and g.questions_left == 3, "nor can you ask about the phase you're in")
	# Openness: someone who sought you out to tell you their gift shares all they remember.
	w.day = 2
	w.phase = 1
	n.traits["gossip"] = 0.0
	n.traits["insight"] = 1.0
	n.pressure = 0.0
	n.beliefs = [
		{"kind": "saw", "who": x.id, "loc": "tavern", "block": "square", "day": 2, "phase": 0, "with": ""},
		{"kind": "saw", "who": y.id, "loc": "smithy", "block": "market", "day": 2, "phase": 0, "with": ""},
		{"kind": "saw", "who": z.id, "loc": "well", "block": "square", "day": 2, "phase": 0, "with": ""}]
	Mind.Dialogue.begin_conversation(n.dialogue_memory)
	var closed: Dictionary = Mind.answer_today(w, n, "", "")
	var named_closed: int = [x, y, z].filter(func(p): return closed.facts.any(func(f): return f.get("subject", []) == [p.id])).size()
	n.dialogue_memory["conversation"]["opened_up"] = true
	var opened: Dictionary = Mind.answer_today(w, n, "", "")
	var named_open: int = [x, y, z].filter(func(p): return opened.facts.any(func(f): return f.get("subject", []) == [p.id])).size()
	_check(named_open == 3 and named_open > named_closed, "someone who approached to tell you their gift shares every sighting they remember (%d vs %d)" % [named_open, named_closed])
