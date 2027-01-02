## Meeting plan M3a (docs/meeting_flow_plan.md section 5.2): the courtroom stage.
##   - Townsfolk speech comes forward one speaker at a time; the player's own lines don't.
##   - A line reveals and waits for Continue (Nov 7); a click finishes it, a second brings
##     the next. The Auto-advance toggle moves on by itself after a hold. One speaker's
##     consecutive lines share a window; the log follows the stage, entry by entry.
##   - A vote waits for the speakers before it, and what's said after the tally waits for
##     the count; finishing the count skips the wait.
##   - Last words keep the circle up after the meeting closes; the map returns after.
##   godot --headless --path . --script res://tools/test_meeting_stage.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const PuppetPortrait = preload("res://ui/puppet_portrait.gd")
const VNPortraits = preload("res://ui/vn_portraits.gd")
const CourtroomStage = preload("res://ui/courtroom_stage.gd")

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


func _speech(id: String, name: String, text: String, expression: String = "neutral") -> Dictionary:
	return {"k": "speech", "speaker": id, "name": name, "text": text, "statement": text, "expression": expression, "expression_strength": 1}


func _run() -> void:
	var scene = load("res://ui/main.tscn").instantiate()
	root.add_child(scene)
	scene.show_script_at_start = false
	scene.seed_box.value = 25923
	scene._new_case()
	scene.roles_win.hide()
	await process_frame
	_test_portraits(scene)
	await _test_stage()
	await _test_like_daytime()
	await _test_silence()
	await _test_puppets()
	await _test_block_panel()
	await _test_meeting(scene)
	print("Meeting stage: %d checks, %d failures" % [_checks, _fails])
	scene.queue_free()
	await process_frame
	quit(1 if _fails > 0 else 0)


func _test_portraits(scene) -> void:
	var same: bool = true
	for cast_member in C.CAST:
		for expr in VNPortraits.EXPRESSIONS:
			same = same and VNPortraits.texture(cast_member.id, expr) == scene.conversation_view._expression_texture(cast_member.id, expr)
	_check(same, "the stage and the day conversation share one set of portraits")
	_check(VNPortraits.texture("isolde", "nonsense") == VNPortraits.texture("isolde", "neutral"), "an unknown expression falls back to neutral")


## Who's on the block, set before the section joins the tree (a new meeting): the portrait still shows.
func _test_block_panel() -> void:
	var panel = preload("res://ui/block_panel.gd").new()
	panel.show_block("isolde", "Isobel", 3)
	root.add_child(panel)
	await process_frame
	_check(panel.face.photo.size.x > 30.0 and panel.face.photo.texture != null, "the portrait is laid out at once (%s)" % panel.face.photo.size)
	panel.queue_free()

## The meeting's window is the daytime one (Michael, Dec 31): the name centred in the header face over the gold rule,
## and a gap between the lines someone says in a row, which still fit.
func _test_like_daytime() -> void:
	var day = preload("res://ui/day_conversation_view.gd").new()
	root.add_child(day)
	for wide in [974.0, 486.0]:
		var holder = Control.new()
		holder.size = Vector2(wide, 720.0 if wide > 900.0 else 520.0)
		root.add_child(holder)
		var stage = CourtroomStage.new()
		holder.add_child(stage)
		await process_frame
		var said: Array = ["I watched the mill on the second night, from the lane, until the bell went.", "Howell went out. I didn't see Constance leave.",
			"I don't know what to make of it yet, but it's not nothing.", "You asked me about Greta before. I've not changed my mind: I trust her.", "Ask Howell where that walk went."]
		stage.push(said.map(func(t): return _speech("isolde", "Isobel", t)))
		await process_frame
		var a: Label = stage.speaker_label
		var b: Label = day.speaker
		_check(a.get_theme_font("font") == b.get_theme_font("font") and a.get_theme_font_size("font_size") == b.get_theme_font_size("font_size")
			and a.horizontal_alignment == b.horizontal_alignment, "at %d wide the name is set as the daytime window sets it" % int(wide))
		_check(stage.name_rule.visible == a.visible and stage.name_rule.color == day.name_rule.color and stage.name_rule.custom_minimum_size == day.name_rule.custom_minimum_size, "over the same gold rule")
		if wide > 900.0:   # the narrow window holds one line of this length at a time
			_check(said[0] + "\n\n" + said[1] in stage.current.text, "an empty line parts two lines said in a row")
		var heard: Array = []
		var over: Array = []
		for i in said.size():
			if stage.current.is_empty():
				break
			await process_frame
			if stage.speech.get_content_height() > stage.speech.size.y:
				over.append([stage.current.text, stage.speech.get_content_height(), stage.speech.size.y])
			heard.append_array(Array(stage.current.text.split("\n\n")))
			stage.advance()
			stage.advance()
		_check(heard == said, "a long run is all said, in order (%d of %d)" % [heard.size(), said.size()])
		var one: Dictionary = _speech("isolde", "Isobel", " ".join(PackedStringArray(said)))
		one["parts"] = said
		var logged: Array = []
		stage.logged.connect(func(evs): logged.append_array(evs))
		stage.push([one])
		var together: Array = []
		for i in said.size():
			if stage.current.is_empty():
				break
			together.append_array(Array(stage.current.text.split("\n\n")))
			stage.advance()
			stage.advance()
		_check(together == said and logged == [one], "several reports in one line are set apart the same way, and the log has the line once")
		_check(over.is_empty(), "and each window of it fits without scrolling (%s)" % [over])
		holder.queue_free()
	day.queue_free()

## A quiet meeting: the silence has a window of its own, with nobody in it (Michael, Jan 1; playtest 79944).
func _test_silence() -> void:
	var holder = Control.new()
	holder.size = Vector2(1200, 700)
	root.add_child(holder)
	var stage = CourtroomStage.new()
	holder.add_child(stage)
	await process_frame
	var hush: Dictionary = {"k": "narration", "text": "There's a moment of uneasy silence…", "aside": true}
	stage.push([_speech("isolde", "Isobel", "Nothing from me."), hush, _speech("isolde", "Isobel", "Well, someone ought to say something.")])
	stage.advance()
	stage.advance()
	_check(hush.text in stage.speech.get_parsed_text() and not stage.speaker_label.visible and not stage.name_rule.visible and stage.portrait.texture == null and stage.puppet_host == null, "the silence is shown with no name or portrait")
	stage.advance()
	stage.advance()
	_check(stage.speaker_label.visible and stage.speaker_label.text == "Isobel" and stage.portrait.texture != null and not hush.text in stage.speech.get_parsed_text(), "and the next speaker comes forward as usual")
	holder.queue_free()
	# In play: once, and only where the speaking order runs again. What each speaker finds to say is left to the game.
	var told: int = 0
	var found: Dictionary = preload("res://tools/fixture_seeds.gd").search(1, func(quiet): return {"at": quiet})
	var g = found.g
	g.events.clear()
	g._testimony = preload("res://sim/mind.gd").testimony_start(g.w)
	g._testimony["spoken"] = 0
	g._testimony["i"] = g._testimony["speakers"].size()   # everyone has had their turn, and said nothing
	while not g._testimony.is_empty():
		preload("res://game/game_meeting.gd")._testimony_turn(g)
	for e in g.events:
		told += int(e.get("aside", false))
	_check("uneasy silence" in preload("res://game/game.gd").render(g.events, true) and not "uneasy silence" in preload("res://game/game.gd").render(g.events), "the log has it")
	_check(told == 1, "the town's silence is told once (%d)" % told)

func _test_stage() -> void:
	var holder = Control.new()
	holder.size = Vector2(1200, 700)
	root.add_child(holder)
	var stage = CourtroomStage.new()
	holder.add_child(stage)
	await process_frame
	var done: Array = [0]
	stage.finished.connect(func(): done[0] += 1)
	var n: int = stage.push([{"k": "narration", "text": "The town gathers."}, _speech("player", "You", "I have a case."),
		_speech("isolde", "Isobel", "I was at the chapel all night.", "concerned"), _speech("bart", "Bart", "Hm.")])
	_check(n == 2 and stage.busy() and stage.visible, "townsfolk speech comes forward; narration and your own lines stay in the log")
	_check(stage.speaker_label.text == "Isobel" and stage.portrait.texture == VNPortraits.texture("isolde", "neutral"), "the speaker comes forward neutral while expression switching is disconnected")
	_check(stage.speech.visible_characters == 0, "the line starts unrevealed")
	stage.advance()
	_check(stage.speech.visible_characters == -1 and stage.speaker_label.text == "Isobel", "a click finishes the line")
	stage.advance()
	_check(stage.speaker_label.text == "Bart" and stage.continue_button.text == "Done", "a second click brings on the next speaker")
	# Left alone, the line reveals and waits for Continue (Nov 7).
	stage._process(10.0)
	stage._process(10.0)
	_check(stage.busy() and stage.visible and stage.speaker_label.text == "Bart" and done[0] == 0, "left alone, the line reveals and waits for Continue")
	_check(stage.auto_toggle != null and stage.auto_toggle.text == "Auto-advance" and not stage.auto_toggle.button_pressed, "an Auto-advance toggle sits under the controls, off by default (%s)" % [[stage.auto_toggle, stage.auto_toggle.text if stage.auto_toggle else "", stage.auto_toggle.button_pressed if stage.auto_toggle else ""]])
	stage.auto_advance = true
	stage._process(10.0)
	stage._process(10.0)
	_check(not stage.busy() and not stage.visible and done[0] == 1, "with Auto-advance on, the last line holds and clears the stage")
	stage.auto_advance = false
	stage.push([_speech("agnes", "Agnes", "...")])
	_check(stage.muted_banner.visible, "a silenced speaker shows the stolen-voice banner")
	stage.clear()
	_check(not stage.busy() and done[0] == 2, "'Back to the circle' clears the stage")
	stage.hold_for(1.2)
	stage.push([_speech("agnes", "Agnes", "Good evening.")])
	_check(stage.busy() and not stage.visible, "during the dusk arrival the ring shows first")
	stage._process(1.3)
	_check(stage.visible and stage.speaker_label.text == "Agnes", "then the first speaker comes forward")
	stage.clear()
	# One speaker's consecutive lines share a window; the log follows the stage.
	var logged: Array = []
	stage.logged.connect(func(evs): logged.append(evs.map(func(e): return str(e.get("text", "")))))
	stage.push([{"k": "narration", "text": "The town gathers."}, _speech("isolde", "Isobel", "I was at the chapel."),
		_speech("isolde", "Isobel", "All night."), {"k": "card", "n": 3}, {"k": "narration", "text": "Bart stands."}, _speech("bart", "Bart", "Hm.")])
	_check(stage.speaker_label.text == "Isobel" and "I was at the chapel." in stage.current.text and "All night." in stage.current.text and stage.waiting() == 1,
		"one speaker's consecutive lines share a window (%d waiting)" % stage.waiting())
	_check(logged.size() == 1 and logged[0] == ["The town gathers.", "I was at the chapel.", "All night.", ""],
		"the log gets what's on stage, and what led up to it, as it comes forward (%s)" % str(logged))
	stage.advance()
	stage.advance()
	_check(logged.size() == 2 and logged[1] == ["Bart stands.", "Hm."], "the next speaker's part of the log comes with them")
	stage.push([_speech("agnes", "Agnes", "One."), _speech("bart", "Bart", "Two."), {"k": "narration", "text": "The end."}])
	stage.clear()
	_check(logged.size() == 5 and logged[3] == ["Two."] and logged[4] == ["The end."], "skipping to the circle logs the rest at once, in order (%s)" % str(logged))
	var long_a: String = "x".repeat(300)
	stage.push([_speech("isolde", "Isobel", long_a), _speech("isolde", "Isobel", long_a)])
	_check(stage.waiting() == 1, "lines too long to share a window get their own")
	stage.clear()
	holder.queue_free()
	await process_frame


## Whoever speaks at the meeting is their paper puppet (Michael, Dec 29).
func _test_puppets() -> void:
	var holder = Control.new()
	holder.size = Vector2(1200, 700)
	root.add_child(holder)
	var stage = CourtroomStage.new()
	holder.add_child(stage)
	await process_frame
	stage.push([_speech("isolde", "Isobel", "I was at the chapel all night, and I saw nobody at all. ".repeat(20), "concerned"),
		_speech("bart", "Bart", "Hm. ".repeat(60), "harsh"), _speech("bart", "Bart", "Enough. ".repeat(50), "sorrowful"), _speech("agnes", "Agnes", "...")])
	_check(stage.puppet_host == null and stage.portrait.texture == VNPortraits.texture("isolde"), "the flat portrait stands in while the rig loads")
	var waited: int = 0
	while (stage._rigs.size() < 3 or stage._puppet_frames > 0) and waited < 3000:
		waited += 1
		await process_frame
	_check(stage._rigs.size() == 3 and stage._rigs_coming.is_empty(), "everyone queued has their rig loaded ahead (%s)" % str(stage._rigs.keys()))
	_check(stage.puppet_host != null and stage.puppet_host.id == "isolde" and stage.portrait.texture == stage.puppet_host.texture(), "then the puppet takes the portrait's place")
	stage.speech.visible_characters = 0
	stage._reveal_position = 0.0
	stage._tend_puppet()
	_check(stage.puppet_host.puppet.talking and stage.puppet_host.puppet.mood == "concerned", "it talks while the line is revealed, in the line's mood")
	stage.advance()
	stage._tend_puppet()
	_check(not stage.puppet_host.puppet.talking, "and stops when the line is all there")
	stage.advance()
	_check(stage.puppet_host.id == "bart" and stage.puppet_host.puppet.mood == "harsh", "the next speaker's puppet comes with them")
	_check(stage.portrait.texture == VNPortraits.texture("bart"), "their flat portrait shows until it has drawn itself")
	stage._tend_puppet()
	stage._tend_puppet()
	_check(stage.portrait.texture == stage.puppet_host.texture(), "a couple of frames")
	await process_frame
	_check(stage.get_children().filter(func(c): return c.get_script() == PuppetPortrait).size() == 1, "one puppet at a time")
	var bart = stage.puppet_host
	stage.advance()
	stage.advance()
	_check(stage.puppet_host == bart and bart.puppet.mood == "sorrowful", "someone with more to say keeps their puppet, which changes mood")
	stage.set_reduced_motion(true)
	_check(bart.puppet.reduced, "reduced motion reaches the puppet showing now")
	holder.hide()
	stage._tend_puppet()
	_check(bart.viewport.render_target_update_mode == SubViewport.UPDATE_DISABLED and not bart.puppet.talking, "hidden, it rests")
	stage.rest_puppets()
	_check(stage.puppet_host == null and stage._rigs.is_empty() and stage.portrait.texture == VNPortraits.texture("bart"), "out of sight, the rigs are let go")
	holder.show()
	waited = 0
	while stage.puppet_host == null and waited < 3000:
		waited += 1
		await process_frame
	_check(stage.puppet_host != null and stage.puppet_host.id == "bart" and stage.puppet_host.puppet.reduced, "and it comes back with the speaker, still with reduced motion")
	stage.advance()
	stage.advance()
	waited = 0
	while stage.puppet_host == null and waited < 3000:
		waited += 1
		await process_frame
	stage.speech.visible_characters = 0
	stage._reveal_position = 0.0
	stage._tend_puppet()
	_check(stage.muted_banner.visible and stage.puppet_host != null and not stage.puppet_host.puppet.talking, "a silenced speaker's mouth stays shut")
	stage.clear()
	_check(stage.puppet_host == null and stage.portrait.texture == VNPortraits.texture("agnes"), "clearing the stage takes the puppet with it")
	stage.push([_speech("greta", "Greta", "Goodbye.")])
	stage.clear()
	holder.hide()
	stage.rest_puppets()
	_check(stage._rigs_coming.has("greta"), "the meeting closes while a rig is still loading")
	waited = 0
	while not stage._rigs_coming.is_empty() and waited < 3000:
		waited += 1
		await process_frame
	_check(stage._rigs_coming.is_empty() and stage._rigs.is_empty(), "and it isn't kept when it arrives")
	holder.queue_free()
	await process_frame


## Nothing about the block or the votes while the town gives its opening testimony (Michael, Dec 26; playtest 70821).
func _test_opening(scene) -> void:
	var mv = scene.meeting_view
	_check(scene.g.meeting_streaming(), "the meeting opens on the town's testimony")
	mv.stage._process(10.0)   # past the dusk arrival, if it's still held
	mv.refresh()
	_check(mv.opening_testimony() and not mv.block_panel.visible, "who's on the block stays away during it")

func _test_meeting(scene) -> void:
	var g = scene.g
	var mv = scene.meeting_view
	# Into the meeting: play the day out.
	for i in range(40):
		if g.state == "meeting":
			break
		match g.state:
			"approach":
				scene._run("decline")
			"talk":
				scene._run("bye")
			_:
				scene._run("wait")
		if g.state == "meeting":
			_test_opening(scene)
		scene.finish_streaming()
		if scene.conversation_finished:
			scene._leave_finished_conversation()
			scene.finish_streaming()
	_check(g.state == "meeting", "the day ends in a meeting")
	if g.state != "meeting":
		return
	mv.stage.clear()
	mv.refresh()
	_check(not mv.opening_testimony() and mv.block_panel.visible, "and it's there once the testimony is over")
	# The command that opens the meeting can carry the day's last conversation line (the
	# evening's last question): that stays in the conversation view, not on the stage.
	var other = g.w.living()[0]
	mv.consume([_speech(other.id, other.name, "That's all I know."), {"k": "header", "text": "Day %d: the town meeting" % g.w.day}, _speech(other.id, other.name, "Good evening, all.")])
	_check(mv.stage.busy() and mv.stage.queue.size() + (0 if mv.stage.current.is_empty() else 1) == 1 and (str(mv.stage.current.get("text", "")) == "Good evening, all." or (mv.stage.queue.size() == 1 and mv.stage.queue[0].text == "Good evening, all.")),
		"a conversation line from before the meeting opened doesn't replay on the stage")
	mv.stage.clear()
	var t = g.w.living().filter(func(n): return not n.silenced and g.w.can_nominate("player", n.id) == "")[0]
	scene._run("nominate %s raw" % t.name.to_lower())
	_check(mv.visible and mv.stage_busy() and mv.stage.queue.size() + 1 >= 1, "a nomination's defence comes forward on the stage")
	_check(mv.stage.status_pill.text.begins_with("Nominee's Defence") or mv.stage.status_pill.text.begins_with("Accuser's Case"), "the status pill names the trial step (%s)" % mv.stage.status_pill.text)
	scene._run("hear")
	scene._run("vote no")
	var res: Dictionary = g.w.meeting["results"].back()
	_check(mv.stage_busy() == (not mv._deferred.is_empty()) and mv.animating(), "the vote waits for the speakers before it, and counts as animating")
	# Playtest 58715 (Codex on #1167): through the ordinary command, the ballot's result waits for
	# the count: the sidebar's new tally card (and its pin) is held while the hands go round.
	_check(mv.counting() and scene._side_after_count, "the sidebar holds the tally card while the count runs")
	mv.finish()
	_check(not mv.animating() and mv._target.size() == res["order"].size(), "finishing skips to the full count")
	_check(mv._after_count.is_empty(), "what was said after the tally comes forward once the count is done")
	mv.stage.clear()
	if mv.stage.busy() or scene._side_after_count:
		mv.settled.emit()   # what follows the count, heard out
	_check(not scene._side_after_count, "once the count and what follows it are done, the sidebar catches up")
	# Synthetic: a vote waiting on the stage starts the moment the stage clears.
	# Who's on the block (Michael, Dec 22) changes only once the count that put them there is done.
	var panel = mv.block_panel
	var was_block: String = g.w.meeting["block"]
	var was_count: int = g.w.meeting["block_count"]
	g.w.meeting["block"] = ""
	g.w.meeting["block_count"] = 0
	mv.refresh()
	_check(panel.person_name == "Nobody" and panel.note == "" and not panel.face.visible, "nobody's on the block: an empty ring")
	await process_frame
	await process_frame
	_check(panel.is_visible_in_tree() and mv._tally_rect(mv._tally_height()).encloses(Rect2(panel.position, panel.size)), "in the circle it's in the bar underneath")
	_check(not "On the block" in mv._tally_text(), "whose text no longer says it")
	g.w.meeting["block"] = t.id
	g.w.meeting["block_count"] = 6
	mv._seen_results = 0
	mv.stage.push([_speech(t.id, t.name, "Spare me.")])
	mv.refresh()
	_check(panel.person_name == "Nobody", "a vote still to be counted doesn't show in the section")
	_check(mv.stage.status_pill.get_global_rect().grow(2.0).encloses(Rect2(panel.global_position, panel.size)), "while someone speaks it's in the bar above (%s in %s)" % [Rect2(panel.global_position, panel.size), mv.stage.status_pill.get_global_rect()])
	_check(not mv._deferred.is_empty() and mv._t < 0.0, "a vote doesn't count over a speaker")
	mv.stage.clear()
	_check(mv._deferred.is_empty() and mv._t >= 0.0, "the hand starts once the stage clears")
	_check(panel.person_name == "Nobody", "nor while the hands go round")
	mv.finish()
	_check(panel.person_id == t.id and panel.person_name == t.name and panel.note == "6 votes" and panel.face.visible and panel.face.photo.size.x > 20.0, "then it does, with their portrait and votes (%s, %s)" % [panel.person_name, panel.note])
	g.w.meeting["block"] = ""
	mv.refresh()
	_check(panel.person_name == "Nobody" and panel.note == "tied at 6", "a tie clears it, and says so")
	# What the vote needs has its own line, and the speech starts under it.
	g.w.meeting["block"] = t.id
	g.w.meeting["pending"] = {"by": other.id, "nominee": g.w.living()[1].id}
	mv.stage.push([_speech(t.id, t.name, "Spare me.")])
	await process_frame
	await process_frame
	var bar: Rect2 = mv.stage.status_pill.get_global_rect()
	_check(mv.stage.votes_line.visible and bar.grow(2.0).encloses(mv.stage.votes_line.get_global_rect()) and mv.stage.bubble.get_global_rect().position.y >= bar.end.y, "the votes needed fit in the bar, over the speech (%s, %s, %s, %s)" % [mv.stage.votes_line.visible, mv.stage.votes_line.get_global_rect(), bar, mv.stage.bubble.get_global_rect()])
	# A narrow view (a larger UI scale): one line across the bar, whoever it is, clear of the rest.
	var usual: float = mv.stage.size.x
	for wide in [780.0, 620.0, 520.0]:
		mv.stage.set_anchors_preset(Control.PRESET_TOP_LEFT)
		mv.stage.size = Vector2(wide, 420.0)
		panel.show_block(t.id, "Bartholomew", 10)
		mv._place_block()
		var shown: float = panel.face.position.x + (panel._row_width()) * panel._fit()
		_check(mv.stage.narrow() and panel.one_line and shown <= panel.size.x and panel._row_left() > 0.0, "at %d wide it's one line that fits (%.0f of %.0f)" % [int(wide), shown, panel.size.x])
		_check(mv.stage.bubble.size.y > 100.0 and mv.stage.status_pill.get_rect().end.y <= mv.stage.bubble.position.y, "with room left for the speech (%.0f)" % mv.stage.bubble.size.y)
	mv.stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mv._place_block()
	_check(is_equal_approx(mv.stage.size.x, usual) and panel.one_line == mv.stage.narrow(), "and it goes back")
	await process_frame
	_check(mv.stage.votes_line.get_visible_line_count() == mv.stage.votes_line.get_line_count(), "and every line of them shows (%d of %d)" % [mv.stage.votes_line.get_visible_line_count(), mv.stage.votes_line.get_line_count()])
	_check(not mv.stage.votes_line.get_global_rect().intersects(Rect2(panel.global_position, panel.size).grow(-2.0)), "clear of who's on the block")
	g.w.meeting["pending"] = {}
	mv.stage.clear()
	g.w.meeting["block"] = was_block
	g.w.meeting["block_count"] = was_count
	mv.refresh()
	# Close the meeting: whatever the gallows says keeps the circle up until it's heard.
	for i in range(60):
		if g.state not in ["meeting", "nomination"]:
			break
		if g.state == "nomination":
			scene._run("vote no" if g.w.meeting.pending.get("proceeded", false) else "hear")
		else:
			scene._run("done" if g.town_quiet else "wait")
		scene.finish_streaming()
		mv.finish()
	_check(g.state not in ["meeting", "nomination"], "the meeting closes")
	# Let anything the vote left on the stage (a friend's reluctant yes, say) be heard first,
	# so the last words below are what's on stage.
	mv.stage.clear()
	mv.stage.push([_speech(t.id, t.name, "You'll regret this.")])
	scene._refresh_all()
	_check(mv.visible and not scene.map_stage.visible, "last words keep the circle up after the meeting closes")
	_check(mv.stage.status_pill.text == "Last Words", "the status pill reads Last Words")
	mv.stage.clear()
	await process_frame
	_check(not mv.visible and scene.map_stage.visible, "once they're heard, the map comes back")
