## The whole tutorial (ui/tutorial_steps.gd over Beadle's case, tutorial_beats.md): played step
## by step through the step list's own gates, as the main scene runs them. Each forced beat
## refuses what it doesn't teach; every step is reached in order; the coach text comes from
## ui/tutorial_text.gd; the ward, Clemency and searching are off throughout; a filed case
## against Hollis ends the case board step; a wrong hanging on day 3 deals the day again; and
## hanging Dorian wins.
##   godot --headless --path . --script res://tools/test_tutorial_walkthrough.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Text = preload("res://ui/tutorial_text.gd")
const Steps = preload("res://ui/tutorial_steps.gd")
const Tutorial = preload("res://ui/tutorial.gd")

var checks = 0
var fails = 0
var scene
var t
var seen: Array = []

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	call_deferred("_run")

## A command as the main scene runs it in the tutorial: refused with the step's reason, or run
## and then handed to the step list. The meeting is played out unstreamed.
## Where a premise's File button is on screen.
func _file_rect(ed, premise: String) -> Rect2:
	var r: Rect2 = ed.canvas.file_rect(ed.canvas._screen(ed.canvas.world_rect(premise)))
	return Rect2(r.position + ed.canvas.get_global_position(), r.size)

func act(cmd: String) -> String:
	var why: String = t.refuse(cmd)
	if why != "":
		return "REFUSED: " + why
	var out: String = str(scene.g.command(cmd))
	while scene.g.meeting_streaming():
		scene.g.testimony_step()
	t.after_command(cmd)
	_note_step()
	return out

func ack() -> void:
	t._acknowledge()
	_note_step()

func id() -> String:
	return str(t.current().get("id", ""))

func _note_step() -> void:
	if t.active() and (seen.is_empty() or seen[-1] != id()):
		seen.append(id())

## A case that `target` is evil from the board cards `pick` accepts, filed as the Workshop files it
## (and noted for the tutorial's replay).
func file_case(target: String, pick: Callable) -> int:
	var g = scene.g
	var WorkshopCanvas = preload("res://game/workshop_canvas.gd")
	var CanvasModel = preload("res://workshop/canvas_model.gd")
	var nums: Array = []
	for i in range(g.board.size()):
		if pick.call(g.board[i]):
			nums.append(i + 1)
	var view: Dictionary = WorkshopCanvas.view(g)
	var model = CanvasModel.new(view)
	var root: String = model.selected
	model.nodes[root].conclusion = {"type": "evil", "target": target, "at": view.alignment_epoch}
	for num in nums:
		var node: String = "e:" + WorkshopCanvas.Evidence.normalize_card(g.board[int(num) - 1]).id
		if model.nodes.has(node):
			model.connect_cards(node, root)
	var value: Dictionary = model.compile(root)
	var n: int = WorkshopCanvas.file(g, value, 0)
	Tutorial.note(g, "file", [value, 0])
	return n

## Hollis is evil: the night 1 lookout saw him go out, and he wouldn't say where he was.
func file_case_on_hollis() -> int:
	return file_case("hollis", func(c): return ("lookout" in str(c.get("text", "")) and "Howell go out" in str(c.get("text", ""))) or (c.get("kind", "") == "alibi" and "hollis" in Array(c.get("subject", []))))

## Dorian is evil: he says he saw Constance out on night 2, and the lookout saw no one leave
## Chapel Hill; Constance's reading names him or Agnes.
func file_case_on_dorian() -> int:
	return file_case("dorian", func(c):
		var txt: String = str(c.get("text", ""))
		return txt.begins_with("Night 2 lookout") or (txt.begins_with("Desmond says they saw Constance")) or (txt.begins_with("Constance (as Seer, night 2)")))

## Lost with nobody hanged: day 3 is waited out, then on day 4 the player goes after Agnes, and votes for Greta once Desmond nominates her, which ties
## with the town's vote on Desmond. (Nominating Agnes was enough until the town knew the Demon must be alive: Michael, Dec 29. Now the town hangs Desmond
## unless the player helps him, the "free win" Michael chose to leave, Dec 28.) Day 3 begins again with its own note, as nobody was the wrong person (Michael, Dec 28).
func _lose_with_nobody_hanged(at_checkpoint: int) -> void:
	act("bye")
	var hanged: bool = false
	for _i in range(60):
		if t.resets > 1 or scene.g.w.game_over:
			break
		var w = scene.g.w
		hanged = hanged or w.npcs.any(func(n): return n.death_cause == "executed" and n.death_day >= 3)
		match str(scene.g.state):
			"approach":
				act("decline")
			"talk":
				act("bye")
			"night":
				act("sleep")
			"nomination":
				var wrong: bool = w.meeting["pending"]["nominee"] != "dorian"
				act("hear")
				act("vote yes" if wrong else "vote no")
			"meeting":
				if w.day == 4 and not ("player" in w.meeting["nominators"]):
					act("nominate agnes raw")
				else:
					act("wait")
					if scene.g.state == "meeting":
						act("done")
			_:
				act("wait")
	await _frames(2)
	check(not hanged and t.resets == 2 and id() == "d3" and scene.g.w.day == 3 and t.history.size() == at_checkpoint, "evil winning with nobody hanged deals day 3 again")
	check(t.panel_text.text == Text.COACH["d3_unhanged_reset"], "and its note doesn't call anyone the wrong person (%s)" % t.panel_text.text)
	ack()


## Day 3's three hints (Michael, Dec 26): offered once the note is read, each opened and closed as often as the player likes. What they lean on has
## to be something the player has seen or been told by then.
func _hints() -> void:
	check(t.panel_text.visible and t.panel_text.text == Text.COACH["d3"] and t.panel_button.text == Text.CONTINUE_LABEL and not t.hint_box.visible, "d3 opens on its note")
	ack()
	check(id() == "d3" and t.hint_box.get_children().map(func(b): return b.text) == Text.HINTS["d3"].map(func(h): return h.ask) and t.panel_button.text == Text.END_TUTORIAL_LABEL, "then offers three hints, and Hide note")
	for i in 3:
		t.hint_box.get_child(i).pressed.emit()
		check(t.panel_text.visible and t.panel_text.text == Text.HINTS["d3"][i].say and not t.hint_box.visible and not t.panel_button.visible, "hint %d opens" % (i + 1))
		t.panel_back.pressed.emit()
		check(t.hint_box.visible and not t.panel_back.visible, "and Back lists them again")
	t.nav_prev()
	check(t.panel_text.visible and t.panel_text.text == Text.COACH["d3"], "◀ goes back to the note")
	ack()
	var said: String = "\n".join(PackedStringArray(scene.g.board.map(func(c): return str(c.get("text", "")))))
	for fact in ["Night 1 lookout on the Market: you saw Howell leave", "Night 2 lookout on Chapel Hill: you saw nobody go out", "Howell publicly claims to be the Clerk",
			"Howell (as Clerk, the night before you arrived): I learned that one of Desmond and Greta is the Magistrate", "Greta (as Gravedigger, night 2)", "Howell was executed on day 2"]:
		check(fact in said, "the hints lean on what the player knows: %s" % fact)
	var w = scene.g.w
	check(w.by_id["bart"].home_block == "docks" and w.by_id["nisha"].home_block == "square" and not w.by_id["nisha"].alive, "Bartholomew died on the Docks and Nisha on the Square")

func _frames(n: int = 4) -> void:
	for i in n:
		await process_frame

## Waits out the day (waving off any approach or leaving a talk) until the meeting opens.
func to_meeting() -> void:
	for _i in range(8):
		if scene.g.state == "meeting":
			return
		act("bye" if scene.g.state == "talk" else ("decline" if scene.g.state == "approach" else "wait"))

func _run() -> void:
	scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	root.add_child(scene)
	await process_frame
	scene.start_tutorial()
	await process_frame
	t = scene.tutorial
	_note_step()

	# ---- Before day 1 ----
	check(id() == "welcome" and t.panel_text.text == Text.COACH["welcome"] and t.panel_skip.text == Text.SKIP_LABEL, "the narrator's text and Skip come from tutorial_text.gd")
	check(scene.daily_guess_off_for == scene.g, "the daily guess is off for the tutorial case")
	check(act("go agnes").begins_with("REFUSED"), "nothing runs until the narrator's Continue")
	ack()
	ack()
	check(id() == "script" and t.spotlight_rect().has_area(), "the script step points at the Roles button")
	ack()
	check(id() == "script_2" and t.panel_text.text == Text.COACH["script_2"], "and a second note says not every role is dealt (Michael, Dec 26)")
	ack()

	# ---- Day 1 ----
	check(id() == "d1_morning", "day 1 morning is next")
	check(act("go docks").begins_with("REFUSED") and act("go hollis").begins_with("REFUSED"), "the first morning refuses other trips, Howell's too")
	act("go agnes")
	var agnes_open: String = act("talk agnes")
	check(not agnes_open.contains("watch the Market") and scene.g.pending_request.is_empty(), "Agnes doesn't ask for a lookout as the talk opens")
	check(id() == "d1_talk" and not t.spotlight_rect().has_area(), "talking to Agnes opens d1_talk with no highlight box")
	check(act("bye").begins_with("REFUSED") and act("ask about hollis").begins_with("REFUSED"), "Agnes's talk begins with asking about her gift, and won't let you leave early")
	check(act("offer ward").begins_with("REFUSED: " + Text.OFF_REASON), "offering the ward is off, with its reason")
	var Pickers = preload("res://ui/main_pickers.gd")
	scene.refresh_actions()
	var gift_anchors: Array = scene.conversation_view.controls.get_children().filter(func(c): return c is Button and not c.is_queued_for_deletion() and c.text.begins_with("Ask about "))
	var gift_ok := false
	var guess_off := false
	if not gift_anchors.is_empty():
		Pickers.ask_gift(scene, gift_anchors[0])
		var gift_btns: Array = scene.popup.find_children("*", "Button", true, false).filter(func(b): return b is Button)
		gift_ok = gift_btns.any(func(b): return b.text == "about their gift" and not b.disabled)
		guess_off = gift_btns.any(func(b): return b.text == "Seer" and b.disabled)
		scene.popup.hide()
	check(gift_ok and guess_off, "the gift submenu lets you ask about her gift and greys out role guesses")
	act("ask gift")
	check(id() == "d1_talk_rest", "asking about her gift moves to the rest of the talk")
	check(t.panel.visible and t.panel_text.text == Text.COACH["d1_talk"] and t.at_latest(), "the window stays up with the last note, where it used to vanish (Michael, Dec 26)")
	check(act("bye").begins_with("REFUSED") and act("offer lookout").begins_with("REFUSED"), "cannot leave Agnes or offer a lookout early")
	act("ask about hollis")
	act("ask night")
	check(id() == "d1_promise" and scene.g.state == "talk" and scene.g.pending_request.get("kind", "") == "lookout", "after question 3 Agnes asks to watch Howell and d1_promise takes over")
	scene.refresh_actions()
	var talk_btns: Array = scene.conversation_view.controls.get_children().filter(func(c): return c is Button and not c.is_queued_for_deletion())
	var agree_btn = talk_btns.filter(func(b): return b.text.begins_with("Watch Howell"))
	var decl_btn = talk_btns.filter(func(b): return b.text.begins_with("Not tonight"))
	check(talk_btns.size() == 2 and agree_btn.size() == 1 and not agree_btn[0].disabled and decl_btn.size() == 1 and decl_btn[0].disabled, "only the forced lookout agreement stays enabled at the end of the talk")
	check(act("no").begins_with("REFUSED") and act("bye").begins_with("REFUSED"), "cannot decline Agnes's lookout request or leave without agreeing")
	act("yes")
	check(id() == "d1_traits" and scene.g.w.phase == C.AFTERNOON and scene.g.offer.get("vigil", {}).get("agnes", "") == "market", "agreeing ends the talk and brings the note on traits")
	ack()
	check(id() == "d1_afternoon" and act("records").begins_with("REFUSED"), "the Town Hall waits for day 2")
	check(act("search").begins_with("REFUSED: " + Text.OFF_REASON), "searching is off")
	act("wait")
	check(id() == "d1_evening", "the evening is the tavern's")
	if scene.g.state == "approach":
		check(act("decline") != "" and scene.g.state == "day", "an approach can always be waved off")
	check(act("go market").begins_with("REFUSED"), "the evening refuses other trips")
	# Playtest 58715: every button on the way to the gossip is live, and the way is ringed.
	scene._refresh_all()
	t.sync_visibility()
	await process_frame
	var route: Array = Tutorial.EVENING_ROUTE.map(func(l): return t.target("button:" + l)).filter(func(b): return b != null)
	check(not route.is_empty() and route.all(func(b): return not b.disabled), "the evening's way to the tavern is live (%s)" % str(route.map(func(b): return b.text)))
	check(not t.spotlight_rects().is_empty(), "and ringed")
	act("go tavern")
	act("gossip")
	check("tavern" in scene.g.known_haunts.get("hollis", []), "day 1 evening gossip notes Howell's tavern haunt")
	check(id() == "d1_meeting" and scene.g.state == "meeting", "the gossip leads into the meeting")
	check(not t.spotlight_rect().has_area() and not t.panel_button.visible, "day 1 meeting has no spotlight and no Continue gating")
	check(act("nominate hollis").begins_with("REFUSED"), "the player can't nominate on day 1")
	act("wait")
	check(id() == "d1_nomination" and t.panel_text.text == Text.COACH["d1_nomination"] and not t.spotlight_rect().has_area() and not t.panel_button.visible, "the first nomination opens the nomination note without spotlight or Continue")
	act("hear")
	act("vote no")
	check(id() == "d1_nomination", "the nomination note stays up after the first vote")
	act("wait")
	act("hear")
	check(id() == "d1_nomination", "the nomination note stays up during the second nomination")
	act("vote no")
	check(id() == "d1_meeting_end" and t.panel_text.text == Text.COACH["d1_meeting_end"] and not t.spotlight_rect().has_area() and not t.panel_button.visible, "completing both votes auto-advances to the end-meeting note without Continue")
	act("wait")
	act("done")
	check(id() == "d1_guesses" and scene.g.state == "night", "the meeting closes on the note about guesses")
	check(t.spotlight_rect().has_area() and t.spotlight_rect().encloses(scene.profile.get_global_rect()), "d1_guesses highlights the full profile panel")
	check(not scene.g.w.npcs.any(func(n): return n.death_cause == "executed"), "day 1 hangs nobody")
	ack()
	check(id() == "d1_night" and act("lookout docks").begins_with("REFUSED") and act("sleep").begins_with("REFUSED"), "night 1 allows only the Market's lookout")
	act("lookout market")

	# ---- Day 2 ----
	check(id() == "d2_dawn" and scene.g.w.day == 2 and not scene.g.w.by_id["bart"].alive, "dawn of day 2: Bartholomew is dead")
	scene.pacing_open = true
	t.sync_visibility()
	check(not t.panel.visible and not t.spotlight_rect().has_area(), "tutorial narrator and highlight stay hidden during cutscenes")
	scene.pacing_open = false
	t.sync_visibility()
	check(t.panel.visible, "tutorial narrator returns when the cutscene finishes")
	ack()
	check(id() == "d2_morning" and not t.spotlight_rect().has_area() and act("go hollis").begins_with("REFUSED"), "day 2 morning has no highlight and sends the player to the Town Hall, not Howell")
	act("go town hall")
	var th_out: String = act("records")
	check("Warden" in th_out and "Lamplighter" in th_out, "day 2 Town Hall narrows Warden vs Lamplighter (%s)" % th_out)
	check(id() == "d2_records", "the Town Hall's records")
	scene._inspect_next()
	_note_step()
	check(id() == "d2_afternoon" and act("go market").begins_with("REFUSED"), "closing the Town Hall reading auto-advances to d2_afternoon")
	act("go tavern")
	act("talk hollis")
	check(id() == "d2_talk" and not t.spotlight_rect().has_area() and act("ask gift").begins_with("REFUSED") and act("ask seen today").begins_with("REFUSED") and act("bye").begins_with("REFUSED"), "Howell talk has no highlight and forces asking last night first")
	act("ask night")
	check(id() == "d2_talk_rest" and t.panel.visible and t.panel_text.text == Text.COACH["d2_talk_rest"], "after asking his alibi, the narrator prompts using remaining questions and leaving")
	act("bye")
	var cv = scene.case_view
	var cb_btn = t.target("button:Case board")
	check(id() == "d2_board" and cb_btn != null and t.spotlight_rect().encloses(cb_btn.get_global_rect()) and act("wait").begins_with("REFUSED"), "d2_board highlights the Case board button and refuses day commands")
	scene._open_case_view()
	_note_step()
	check(id() == "d2_board_sections" and cv.visible and t.spotlight_rect().has_area() and cv.back_button.disabled and t.panel.position.y > 200.0, "opening the case board enters d2_board_sections, highlights the 3 section tabs, locks Back, and places narrator at bottom")
	await _frames()
	var two: float = cv.board.zoom
	cv.board.fit_day(2)
	check(is_equal_approx(two, cv.board.zoom), "the board opens on day 2, not on the whole case (%.2f)" % two)
	ack()
	await process_frame
	_note_step()
	check(id() == "d2_board_add" and t.spotlight_rect().has_area(), "d2_board_add highlights Howell's Night 1 area on Places & sightings")
	var hollis_pair: Array[int] = t.hollis_n1_cards(scene.g)
	var other_card: int = 1
	for c in scene.g.board:
		if not (int(c.n) in hollis_pair) and c.kind != "deduction" and not c.get("tavern_gossip", false) and c.get("workshop_usable", true):
			other_card = int(c.n)
			break
	cv.add_to_workshop(other_card)
	check(not (other_card in cv.staged), "d2_board_add refuses adding unrelated cards to the Workshop")
	for hn in hollis_pair:
		cv.add_to_workshop(hn)
	_note_step()
	check(id() == "d2_board_drawer" and t.spotlight_rect().has_area(), "staging both Howell Night 1 cards moves to d2_board_drawer and highlights the Workshop pullout")
	cv.workshop.set_fraction(0.25)
	check(id() == "d2_board_drawer", "dragging drawer less than halfway does not advance")
	cv.workshop.set_fraction(0.5)
	_note_step()
	await process_frame
	await process_frame
	var ed = cv.workshop.editor
	var sel_p: String = t.find_premise_id(ed, "hollis", "evil", true)
	var p_before: Rect2 = t.spotlight_rect()
	ed.board.nodes[sel_p].at = [ed.board.nodes[sel_p].at[0] + 80.0, ed.board.nodes[sel_p].at[1] + 40.0]
	var p_after: Rect2 = t.spotlight_rect()
	check(id() == "d2_workshop_premise" and ed.board.selected == sel_p and p_before.has_area() and p_after.position != p_before.position, "d2_workshop_premise highlights the premise dynamically as the card moves")
	ed.remove_node(sel_p)
	check(ed.board.nodes.has(sel_p) and ed.file_state(sel_p).disabled, "d2_workshop_premise blocks removing cards and filing prematurely")
	var LiveFields = preload("res://ui/live_workshop_fields.gd")
	LiveFields.set_premise_field(ed, sel_p, "person", "hollis")
	LiveFields.set_premise_field(ed, sel_p, "type", "evil")
	_note_step()
	var ev_rects_before: Array[Rect2] = t.spotlight_rects()
	var unlinked: Array[String] = t.unlinked_hollis_n1_nodes(ed)
	if not unlinked.is_empty():
		ed.board.nodes[unlinked[0]].at = [ed.board.nodes[unlinked[0]].at[0] + 60.0, ed.board.nodes[unlinked[0]].at[1] + 30.0]
	var ev_rects_after: Array[Rect2] = t.spotlight_rects()
	check(id() == "d2_workshop_link" and ev_rects_before.size() == 2 and ev_rects_after.size() == 2 and ev_rects_after[0] != ev_rects_before[0], "d2_workshop_link dynamically highlights both unlinked Howell evidence cards")
	ed.board.connect_cards(unlinked[0], sel_p)
	ed._edit()
	_note_step()
	check(id() == "d2_workshop_link" and t.spotlight_rects().size() == 1, "after linking the first card, only the second remains highlighted")
	ed.board.connect_cards(unlinked[1], sel_p)
	ed._edit()
	_note_step()
	check(id() == "d2_workshop_badge" and t.spotlight_rect().has_area() and ed.canvas.badges.has(sel_p) and ed.file_state(sel_p).disabled, "linking both cards opens d2_workshop_badge with the juror badge shown and filing still locked")
	ack()
	_note_step()
	check(id() == "d2_workshop_file" and t.spotlight_rect().encloses(_file_rect(ed, sel_p)) and not ed.file_state(sel_p).disabled, "d2_workshop_file enables and highlights the file case button")
	var filed: int = ed._file()
	await process_frame
	_note_step()
	var st_tab = null
	for b in cv.view_tabs:
		if str(b.get_meta("view", "")) == "statements":
			st_tab = b
	check(filed > 0 and id() == "d2_board_statements" and cv.workshop.is_collapsed() and st_tab != null and t.spotlight_rect().encloses(st_tab.get_global_rect()) and not st_tab.disabled and cv.back_button.disabled, "filing the case collapses the workshop and highlights the Statements tab while keeping Back locked")
	cv.state.set_view("statements")
	_note_step()
	await _frames()
	var seen_of: Rect2 = cv.board._visible_rect()
	check(cv.board._items.size() > 0 and cv.board._items.all(func(it): return seen_of.grow(4.0).encloses(it.rect)), "the Statements board opens with its cards in view (Michael, Dec 26)")
	check(id() == "d2_evening" and not cv.back_button.disabled and t.panel.visible and t.panel_text.text == Text.COACH["d2_evening"], "switching to Statements enters d2_evening and unlocks returning to the town map")
	cv.visible = false
	act("wait")
	check(id() == "d2_meeting" and not t.spotlight_rect().has_area() and act("wait").begins_with("REFUSED"), "the day 2 meeting has no highlight and waits for the player's nomination")
	check(act("nominate hollis raw").begins_with("REFUSED"), "day 2 meeting refuses nominating Howell without a case")
	Pickers.nomination_menu(scene, null, "hollis")
	var nom_btns: Array = scene.popup.find_children("*", "Button", true, false).filter(func(b): return b is Button)
	var nom_case_ok: bool = nom_btns.any(func(b): return b.text.begins_with("Nominate on case") and not b.disabled)
	var nom_raw_off: bool = nom_btns.any(func(b): return b.text == "Nominate without a case" and b.disabled)
	scene.popup.hide()
	check(nom_case_ok and nom_raw_off, "nomination picker allows nominating on case and greys out 'Nominate without a case'")
	act("nominate hollis")
	check(id() == "d2_vote", "nominating Howell moves to the vote")
	act("hear")
	act("vote no")
	act("wait")
	check(id() == "d2_counter_nom" and t.panel.visible and t.panel_text.text == Text.COACH["d2_counter_nom"], "Howell counter-nominating Nisha triggers the explanation beat")
	for c in ["hear", "vote no", "wait", "done"]:
		act(c)
	check(not scene.g.w.by_id["hollis"].alive and scene.g.w.by_id["hollis"].death_cause == "executed", "Howell hangs even though the player voted no")
	check(not scene.g.w.by_id["constance"].claim_public and scene.g.w.by_id["constance"].info_log.all(func(e): return not e.get("shared", false)), "Constance kept her Seer claim and readings private through day 2 meeting")
	check(id() == "d2_hanging" and scene.g.state == "night" and act("lookout hill").begins_with("REFUSED"), "a note on the hanging comes before the night (Michael, Dec 26)")
	ack()
	check(id() == "d2_night" and not t.spotlight_rect().has_area() and act("lookout market").begins_with("REFUSED"), "night 2 has no highlight and allows only Chapel Hill's lookout")
	act("lookout hill")

	# ---- Day 3: Greta's approach first, then open with search unlocked and End tutorial ----
	check(id() == "d3_greta" and scene.g.w.day == 3 and scene.g.state == "approach" and scene.g.approach.get("npc") == scene.g.w.by_id["greta"], "day 3 opens on Greta's approach and holds before d3")
	check(act("decline").begins_with("REFUSED"), "day 3 morning refuses waving Greta off")
	var Actions = preload("res://ui/main_actions.gd")
	scene._refresh_all()
	Actions.approach_continue(scene)
	var wave_btns: Array = scene.conversation_view.controls.get_children().filter(func(b): return b is Button and not b.is_queued_for_deletion() and b.text.begins_with("Wave them off"))
	var hear_btns: Array = scene.conversation_view.controls.get_children().filter(func(b): return b is Button and not b.is_queued_for_deletion() and b.text.begins_with("Hear them out"))
	check(hear_btns.size() == 1 and not hear_btns[0].disabled and wave_btns.size() == 1 and wave_btns[0].disabled, "Greta approach keeps Hear them out enabled and greys out Wave them off")
	# Through the screen's own path, with her greeting already read: her news is on its way to the screen when the step begins (Codex on #1515).
	scene.conversation_view.reveal_all()
	scene._run("accept")
	_note_step()
	check(id() == "d3_greta2" and t.panel_text.text == Text.COACH["d3_greta"] and not t.panel_button.visible, "her news doesn't come with the note on it")
	await _frames(6)
	check(t._speaking(), "(setup) she's mid-sentence")
	check(t.panel_text.text == Text.COACH["d3_greta"] and not t.panel_button.visible, "while she's still speaking, the last note stays up")
	scene.conversation_view.reveal_all()
	await _frames(2)
	check(t.panel_text.text == Text.COACH["d3_greta2"] and t.panel_button.visible, "the note on it comes once she's done")
	check(id() == "d3_greta2" and scene.g.w.by_id["greta"].told_readings > 0 and act("ask gift").begins_with("REFUSED"), "hearing Greta out shares her Gravedigger info, and a note on it comes before the day opens up (Michael, Dec 26)")
	ack()
	check(id() == "d3" and not t.checkpoint.is_empty(), "then d3, which sets the checkpoint")
	_hints()
	ack()
	check(t.panel.visible and not t.panel_body.visible and t.panel_show.visible and t.active() and id() == "d3", "'Hide note' leaves only the title bar, without ending the checkpoint")
	t.panel_show.pressed.emit()
	check(t.panel_body.visible and t.hint_box.visible, "and its button brings the hints back")
	check(t.refuse("search") == "" and t.refuse("ward") == Text.OFF_REASON and t.refuse("clemency") == Text.OFF_REASON, "day 3 unlocks searching while ward and Clemency stay off")
	var at_checkpoint: int = t.history.size()
	to_meeting()
	check(scene.g.state == "meeting", "day 3's meeting (%s)" % scene.g.state)
	# A player who only waits: nobody nominates, the day moves on, and the hints are still there (Michael, Dec 28).
	act("wait")
	check(scene.g.state == "meeting" and scene.g.town_quiet, "the town leaves day 3's first nomination to the player")
	act("done")
	check(scene.g.state == "night" and act("sleep") != "" and scene.g.w.day == 4 and id() == "d3" and t.resets == 0, "closing the meeting without one goes on to day 4, on the same step")
	check(t.panel.visible and t.hint_box.visible and t.hint_box.get_child_count() == 3, "with the three hints still on offer")
	# The town won't hang an innocent on the player's word alone, so the wrong hanging is
	# made directly: the reset is the step list's to handle, whatever brought it about.
	var greta = scene.g.w.by_id["greta"]
	greta.alive = false
	greta.death_cause = "executed"
	greta.death_day = 3
	await t.after_command("done")
	await process_frame
	check(id() == "d3" and scene.g.w.day == 3 and scene.g.w.by_id["greta"].alive and t.resets == 1 and t.history.size() == at_checkpoint, "hanging Greta deals day 3 again")
	check(t.panel.visible and t.panel_text.visible and t.panel_text.text == Text.COACH["d3_reset"], "the reset says why")
	ack()
	check(t.hint_box.visible and t.hint_box.get_child_count() == 3, "and offers the hints again")
	t.show_hint(-1)
	t.nav_prev()
	check(t.panel_text.text == Text.COACH["d3"], "the day 3 note stays in the scrollable history after reset")
	t.nav_latest()
	check(t.panel_text.text == Text.COACH["d3_reset"], "fast-forwarding returns to the reset note")
	await _lose_with_nobody_hanged(at_checkpoint)
	act("bye")
	act("go nisha")
	scene.refresh_actions()
	var search_btns: Array = scene.actions.get_children().filter(func(b): return b is Button and not b.is_queued_for_deletion() and b.text.begins_with("Search "))
	check(search_btns.size() == 1 and not search_btns[0].disabled, "Nisha's crime scene enables Search <place> on day 3")
	check(act("search").contains("Nisha"), "searching Nisha's crime scene runs on day 3")
	to_meeting()
	file_case_on_dorian()
	act("nominate dorian")
	act("hear")
	var dv_out: String = act("vote yes")
	check(dv_out.contains("Constance, Greta, you"), "the town backs the case on Desmond (Lantern's #749, Beadle's #748): %s" % dv_out)
	# Dorian may answer with a nomination of his own; the town lets it fail.
	for _i in range(12):
		if scene.g.state in ["night", "over"] or scene.g.w.game_over:
			break
		if scene.g.state == "nomination":
			act("hear")
			act("vote no")
		elif "No one else rises" in act("wait") or scene.g.state == "meeting":
			act("done")
	check(scene.g.w.game_over and str(scene.g.w.winner) == "good" and id() == "end", "hanging Desmond wins, and the narrator closes the case")
	scene.open_reveal()
	check(scene.has_node("GrimReveal") and not t.panel.visible, "the last note stays off the grim reveal")
	scene.get_node("GrimReveal").queue_free()
	await _frames()
	check(t.panel.visible and t.panel_text.text == Text.COACH["end"], "and shows once the reveal is closed")
	ack()
	check(not t.active(), "Continue ends the tutorial")

	# Every step was reached, in the list's order.
	var order: Array = Steps.STEPS.map(func(s): return str(s["id"]))
	check(seen == order, "every step is reached in order (%s)" % ", ".join(PackedStringArray(seen)))
	# Every step's narrator line exists (or is deliberately empty), and every key is a step.
	var missing: Array = order.filter(func(s): return not Text.COACH.has(s) and s != "d1_talk_rest")
	var stray: Array = Text.COACH.keys().filter(func(k): return not (k in order) and not k.ends_with("_reset"))
	stray.append_array(Text.REASON.keys().filter(func(k): return not (k in order)))
	check(missing.is_empty() and stray.is_empty(), "tutorial_text.gd covers the steps, with no stray keys (missing %s, stray %s)" % [missing, stray])

	print("Tutorial walkthrough: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
