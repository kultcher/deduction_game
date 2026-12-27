## The tutorial controller (ui/tutorial.gd, tutorial_beats.md §4), on a fixture step list over
## an ordinary case: a narrator step waits for Continue; a forced step greys out every other
## button with its reason, refuses other commands, and ends when the game reaches its state;
## a failure after a checkpoint deals the case again and replays the commands up to it, and the
## town comes back as it was; skipping lifts it all.
##   godot --headless --path . --script res://tools/test_tutorial_controller.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Tutorial = preload("res://ui/tutorial.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	call_deferred("_run")

func _buttons(scene) -> Array:
	var out: Array = []
	for parent in [scene.actions, scene.conversation_view.controls]:
		for b in parent.get_children():
			if b is Button and not b.is_queued_for_deletion():
				out.append(b)
	return out

## What the town looks like: where everyone is, the clock, the cards and the log's length.
func _fingerprint(g) -> String:
	var where: Array = g.w.npcs.map(func(n): return "%s@%s:%s" % [n.id, str(n.loc), str(n.alive)])
	var hidden: int = g.board.filter(func(c): return c.get("hidden", false)).size()
	return "%d/%d/%s/%d/%d/%d/%s" % [g.w.day, g.w.phase, g.state, g.board.size(), hidden, g.w.dlog.entries.size(), ",".join(where)]

func add_child_to_root(n: Node) -> void:
	root.add_child(n)

func _run() -> void:
	var scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	root.add_child(scene)
	scene.seed_box.value = 692
	scene._new_case()
	scene.roles_win.hide()
	await process_frame
	var g = scene.g
	var day0: int = g.w.day
	var steps: Array = [
		{"id": "intro", "coach": "Fixture: read this first.", "until": {"ack": true}},
		{"id": "wait", "coach": "Fixture: let the morning pass.", "allow": ["wait"], "buttons": ["Wait"],
			"highlight": ["Wait"], "reason": "Fixture: wait for now.", "until": {"phase": C.AFTERNOON}},
		{"id": "free", "coach": "", "until": {"phase": C.EVENING}},
		{"id": "day3", "coach": "Fixture: from here on, it's yours.", "checkpoint": true,
			"reset_when": {"hanged_other_than": ["nobody"]}, "until": {"ack": true}},
	]
	var t = Tutorial.new(steps)
	scene.tutorial = t
	scene.add_child(t)
	t.start(scene)
	scene.refresh_actions()
	await process_frame

	# A narrator step: the panel shows its text and waits for Continue; nothing is greyed.
	check(t.current().get("id", "") == "intro" and t.panel.visible and t.panel_text.text == "Fixture: read this first." and t.panel_button.visible, "the narrator's first step shows and waits")
	check(_buttons(scene).all(func(b): return not b.disabled or b.text.begins_with("Listen")), "a narrator step greys nothing out")
	t._acknowledge()
	await process_frame

	# A forced step: only Wait, the rest greyed out with the reason; Wait is outlined.
	check(t.current().get("id", "") == "wait", "Continue moves to the next step")
	var bs: Array = _buttons(scene)
	var wait_b = bs.filter(func(b): return b.text.begins_with("Wait"))
	var others = bs.filter(func(b): return not b.text.begins_with("Wait"))
	check(wait_b.size() == 1 and not wait_b[0].disabled and wait_b[0].has_meta("tutorial_highlight"), "Wait stays enabled and outlined")
	check(not others.is_empty() and others.all(func(b): return b.disabled and b.tooltip_text == "Fixture: wait for now."), "every other button is greyed out with the step's reason (%d)" % others.size())
	var phase0: int = g.w.phase
	scene._run("go " + C.BLOCKS.keys()[0])
	check(g.w.phase == phase0 and not g.moved and t.current().get("id", "") == "wait", "a command the step doesn't allow is refused")
	check(t.refuse("help") == "" and t.refuse("log") == "", "looking at help or the log is always allowed")

	# The step ends when the game reaches its state.
	scene._run("wait")
	await process_frame
	check(g.w.day == day0 and g.w.phase == C.AFTERNOON, "Wait ran")
	check(t.current().get("id", "") == "free" and t.panel.visible and t.panel_text.text == "Fixture: let the morning pass.", "the step ended in the afternoon; a step with no text keeps the last note up (Michael, Dec 26)")
	check(_buttons(scene).any(func(b): return not b.text.begins_with("Wait") and not b.disabled), "a step with no allow-list greys nothing out")

	# A checkpoint: the step that sets it, then more play, then a reset back to it.
	t.restart = func(): scene._new_case()
	# A change the screens make without a command (here, hiding a card) is replayed too
	# (Codex P1 on #671).
	g.hide_card(1, true)
	Tutorial.note(g, "hide", [1, true])
	# So is what a screen keeps on the game itself, like the daily guess's locked picks.
	g.set_meta("daily_guess_locked", {"picks": [], "demon_changes": 1})
	Tutorial.note(g, "meta", ["daily_guess_locked", {"picks": [], "demon_changes": 1}])
	scene._run("wait")
	await process_frame
	check(t.current().get("id", "") == "day3" and t.checkpoint.get("commands", -1) == 4, "the checkpoint step records where the case stands (%s)" % str(t.checkpoint))
	var at_checkpoint: String = _fingerprint(g)
	scene._run("wait")
	scene._run("wait")
	await process_frame
	check(_fingerprint(scene.g) != at_checkpoint, "the case moved on past the checkpoint")
	var ok = await t.reset_to_checkpoint()
	await process_frame
	check(ok and _fingerprint(scene.g) == at_checkpoint, "the reset brings the town back as it was at the checkpoint")
	check(t.current().get("id", "") == "day3" and t.history.size() == 4 and t.resets == 1 and scene.g.board[0].get("hidden", false) and scene.g.get_meta("daily_guess_locked", {}).get("demon_changes", 0) == 1 and t.panel.visible, "and picks the tutorial up at the checkpoint's step")
	# A failure the step names sends it back by itself.
	scene._run("wait")
	scene.g.w.npcs[0].death_cause = "executed"
	scene.g.w.npcs[0].death_day = scene.g.w.day
	check(t._failed(), "a hanging the step didn't want counts as a failure")
	var reset_before: int = t.resets
	var failed_reset: bool = await t.after_command("wait")
	check(failed_reset and t.resets == reset_before + 1 and _fingerprint(scene.g) == at_checkpoint, "a failed command resets the case")
	g = scene.g

	# A first step that's already done ends as the tutorial starts (Codex P2 on #671).
	var t2 = Tutorial.new([{"id": "nothing"}, {"id": "next", "until": {"ack": true}}])
	add_child_to_root(t2)
	t2.start(scene)
	check(t2.current().get("id", "") == "next", "a first step with no condition ends at once")
	t2.skip()
	t2.queue_free()
	# A checkpoint step that's already done is passed again after a reset (Codex P2 on #671).
	var t3 = Tutorial.new([{"id": "mark", "checkpoint": true}, {"id": "after", "until": {"ack": true}}])
	add_child_to_root(t3)
	t3.restart = func(): scene._new_case()
	t3.start(scene)
	var reset3 = await t3.reset_to_checkpoint()
	check(reset3 and t3.current().get("id", "") == "after", "after a reset, a checkpoint step that's done moves on at once")
	t3.skip()
	t3.queue_free()
	scene.g.set_meta("tutorial", t)

	# A reset while a meeting is still streaming: the case is dealt again all the same, not
	# replayed onto the old one (Quill, Dec 6: the Storyteller deal put the checkpoint there).
	var live = scene.g
	live.stream_meeting = true
	for _i in range(8):
		if live.meeting_streaming():
			break
		live.command("decline" if live.state == "approach" else "wait")
	var mid_stream: bool = live.meeting_streaming()
	var ok_stream = await t.reset_to_checkpoint()
	check(mid_stream and ok_stream and scene.g != live and _fingerprint(scene.g) == at_checkpoint, "a reset mid-meeting deals the case again and comes back to the checkpoint (streaming %s)" % str(mid_stream))

	# Scrollable log keeps prior coach notes and skips blank-coach steps.
	t.nav_prev()
	check(t.view_index == 1 and t.panel_text.text == "Fixture: let the morning pass.", "scrolling back recovers the previous coach note and skips blank steps")
	t.nav_prev()
	check(t.view_index == 0 and t.panel_text.text == "Fixture: read this first.", "scrolling back again reaches the first coach note")
	t.nav_latest()
	check(t.view_index == t.coach_log.size() - 1 and t.panel_text.text == "Fixture: from here on, it's yours.", "fast-forwarding returns to the live note")

	# Programmatic skip() while the Skip confirmation popup is open clears it cleanly
	# without dereferencing skip_confirm after popup_hide nulls it (Codex P2 on #870).
	t._request_skip()
	check(t.skip_confirm != null and t.skip_confirm.visible, "requesting skip opens the confirmation popup")
	t.skip()
	check(not t.active() and t.skip_confirm == null and t.refuse("go market") == "" and not scene.tutorial_skip_button.visible, "skipping with confirmation open ends the tutorial cleanly and hides Skip")

	# Explicit `grey` overrides ALWAYS_BUTTONS; `dismiss` hides panel without ending; `unlock_*`
	# re-enables an off-command/button while keeping others disabled.
	var t4 = Tutorial.new([
		{"id": "grey_always", "grey": ["Done"], "reason": "Blocked.", "until": {"ack": true}},
		{"id": "open_search", "coach": "Free.", "dismiss": true, "unlock_commands": ["search"], "unlock_buttons": ["Search here"], "until": {"state": "over"}},
	])
	t4.off_commands = ["ward", "search"]
	t4.off_buttons = ["Ward ", "Search here"]
	add_child_to_root(t4)
	t4.start(scene)
	var b_done := Button.new()
	b_done.text = "Done"
	scene.actions.add_child(b_done)
	t4.decorate(scene)
	check(b_done.disabled and b_done.tooltip_text == "Blocked.", "explicit grey overrides ALWAYS_BUTTONS")
	t4._acknowledge()
	check(t4.current().get("id", "") == "open_search" and t4.refuse("search") == "" and t4.refuse("ward") == preload("res://ui/tutorial_text.gd").OFF_REASON, "unlock_commands re-enables search while ward remains off")
	var b_search := Button.new()
	b_search.text = "Search here"
	var b_ward := Button.new()
	b_ward.text = "Ward Doris"
	scene.actions.add_child(b_search)
	scene.actions.add_child(b_ward)
	t4.decorate(scene)
	check(not b_search.disabled and b_ward.disabled, "unlock_buttons re-enables matching off_buttons while others stay off")
	check(t4.panel.visible and t4.panel_button.visible and t4.panel_button.text == preload("res://ui/tutorial_text.gd").END_TUTORIAL_LABEL, "dismiss step shows Hide note")
	t4._acknowledge()
	check(t4.panel.visible and not t4.panel_body.visible and t4.active() and t4.current().get("id", "") == "open_search", "Hide note leaves only the title bar, without finishing the tutorial")
	t4.skip()
	t4.queue_free()
	print("Tutorial controller: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
