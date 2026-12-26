## Render the live log, speech, profiles and cards, and exercise their click routes.
## godot --headless --path . --script res://tools/test_text_ui.gd
extends SceneTree

const GameBoard = preload("res://game/game_board.gd")
const C = preload("res://sim/content.gd")
const UITheme = preload("res://ui/theme.gd")
const LogText = preload("res://ui/log_text.gd")
var fails = 0

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	# Headless windows start at 64x64; use the real UI's layout before hit testing.
	root.size = Vector2i(1920, 1080)
	root.content_scale_size = root.size
	await _log()
	var scene = load("res://ui/main.tscn").instantiate()
	root.add_child(scene)
	scene.show_script_at_start = false
	scene.seed_box.value = 4242
	scene._new_case()
	scene.roles_win.hide()
	await _settle()
	var g = scene.g
	var person = g.w.npcs[0]
	var other = g.w.npcs[1]
	var card_text = "%s says %s could be the Seer, not the Poisoner. [b]literal[/b]" % [person.name, other.name]
	var number = GameBoard.add_card(g, {"kind": "opinion", "source": person.id, "subject": [other.id], "text": card_text})
	var original = JSON.stringify(g.board)
	var rng_state = g.w.rng.state
	person.claim_public = false
	person.max_tier = 0
	person.claimed_role = "seer"
	scene._select_person(person.id)
	var profile = scene.profile
	_check(profile.claim_label.get_parsed_text() == "No claim yet." and profile.claim_icon.texture == null, "formatting does not expose an undisclosed role claim")
	person.max_tier = 3
	profile.refresh()
	await _settle()
	_check(profile.claim_label.get_parsed_text() == "Claims: Seer (told you privately)", "a disclosed claim keeps its private provenance and readable role name")
	_check(_hint_point(profile.claim_label, C.ROLES["seer"]["desc"]).x >= 0, "the disclosed claim's role name has the public role tooltip")
	profile.tab = 1
	profile.refresh()
	await _settle()
	var shown = profile.body.get_parsed_text()
	_check("#%d" % number in shown and "[b]literal[/b]" in shown, "Their claims shows the card while treating bracketed content literally")
	_check("private" in shown and "D1M" in shown, "card entries retain original time and disclosure information")
	var seer_at = _hint_point(profile.body, C.ROLES["seer"]["desc"])
	var evil_at = _hint_point(profile.body, C.ROLES["poisoner"]["desc"])
	_check(seer_at.x >= 0 and evil_at.x >= 0, "good and evil role words inside a card link both expose their own tooltips")
	if seer_at.x >= 0:
		_check(Rect2(Vector2.ZERO, Vector2(root.size)).has_point(profile.body.global_position + seer_at), "the role interaction point lies inside the actual viewport")
		await _move(profile.body.global_position + seer_at)
		_check(profile.body.get_local_mouse_position().distance_to(seer_at) < 1.0, "synthetic motion updates the pointer used by rich-text hover")
		_check(profile._hovered_card == number, "hovering a role hint retains the enclosing card target")
		await _click(profile.body.global_position + seer_at, MOUSE_BUTTON_RIGHT)
		# Menus open as a panel of buttons (#589): ask ColumnMenus whether it's up, and close both.
		_check(preload("res://ui/column_menus.gd").is_open(scene.case_view.card_menu) and scene.case_view._context_card == number, "right-clicking the role text opens the enclosing card's actions")
		preload("res://ui/column_menus.gd").close(scene.case_view.card_menu)
		await _click(profile.body.global_position + seer_at, MOUSE_BUTTON_LEFT)
		_check(scene.case_view.visible and scene.case_state.selected_card == number
			and scene.get_node_or_null("FieldManual") == null, "a plain term click opens and selects the profile card")
		scene.case_view.hide()
		var ctrl := InputEventKey.new()
		ctrl.keycode = KEY_CTRL
		ctrl.pressed = true
		Input.parse_input_event(ctrl)
		await process_frame
		await _click(profile.body.global_position + seer_at, MOUSE_BUTTON_LEFT)
		ctrl.pressed = false
		Input.parse_input_event(ctrl)
		await _expect_page(scene, "role:seer", "Ctrl-click on a profile card term opens its manual page")
	var cv = scene.case_view
	cv.visible = true
	cv.set_panel_open("profile", true)
	cv.profile.show_person(person.id)
	cv.profile.tab = 1
	cv.profile.refresh()
	await _settle()
	_check("[b]literal[/b]" in cv.profile.body.get_parsed_text() and _hint_point(cv.profile.body, C.ROLES["seer"]["desc"]).x >= 0, "the case-board profile uses the same formatted card content and role hints")
	cv.profile.show_person(other.id)
	cv.profile.tab = 2
	cv.profile.refresh()
	await _settle()
	_check("#%d" % number in cv.profile.body.get_parsed_text() and _hint_point(cv.profile.body, C.ROLES["poisoner"]["desc"]).x >= 0, "About them also formats names and roles in relevant card entries")
	cv.set_panel_open("profile", false)
	cv.reveal(number)
	cv.state.select_card(number)
	cv.board.fit_selection()
	await _settle()
	var board_at := Vector2(-1, -1)
	for item in cv.board._items:
		if item.n == number and cv.board._hit(item.rect.get_center()).get("n") == number:
			board_at = item.rect.get_center()
			break
	_check(board_at.x >= 0, "the board card has a click target")
	if board_at.x >= 0:
		var activated: Array = []
		cv.board.card_activated.connect(func(n): activated.append(n))
		var board_position: Vector2 = cv.board.global_position + board_at
		await _click(board_position, MOUSE_BUTTON_LEFT)
		_check(cv.state.selected_card == number and scene.get_node_or_null("FieldManual") == null,
			"single click selects the board card")
		await _click(board_position, MOUSE_BUTTON_LEFT, true)
		_check(activated == [number] and scene.get_node_or_null("FieldManual") == null,
			"double-click activates the board card for the Workshop")
	cv.show_card_menu(number, Vector2i(300, 300))
	var card_action := -1
	for i in cv.card_menu.item_count:
		if cv.card_menu.get_item_text(i) == "Diabologue: Poisoner":
			card_action = cv.card_menu.get_item_id(i)
			break
	_check(card_action >= 0, "the shared card menu offers manual links for card lists")
	if card_action >= 0:
		cv.card_menu.id_pressed.emit(card_action)
		await _expect_page(scene, "role:poisoner", "the card menu opens the selected term")

	cv.visible = false
	scene.out.clear()
	const LINE = "The Seer spoke of a Trace."
	scene.log_text.append_to(scene.out, LINE)
	await _settle()
	await _click_text(scene, scene.out, C.ROLES.seer.desc, "role:seer", "the game log")
	_check(scene.out.get_parsed_text().contains("Seer spoke of a") and "manual_id" not in scene.out.get_parsed_text(),
		"rendering leaves plain log wording intact")

	var conversation = scene.conversation_view
	conversation.show()
	conversation.begin(person.id, person.name)
	conversation.consume([{"k": "speech", "speaker": person.id, "name": person.name, "text": LINE}])
	conversation.reveal_all()
	await _settle()
	await _click_text(scene, conversation.speech, C.ROLES.seer.desc, "role:seer", "daytime dialogue")
	conversation.hide()

	var meeting = scene.meeting_view
	var stage = meeting.stage
	meeting.show()
	stage.push([{"k": "speech", "speaker": person.id, "name": person.name, "text": LINE}])
	stage.advance()
	await _settle()
	await _click_text(scene, stage.speech, C.ROLES.seer.desc, "role:seer", "meeting dialogue")
	_check(stage.current.get("text") == LINE, "following a meeting link keeps the current speech")
	# Steward A16: replacing/hiding speech clears manual_under_pointer even without meta_hover_ended.
	stage.speech.manual_under_pointer = true
	stage.push([{"k": "speech", "speaker": person.id, "name": person.name, "text": "Another line."}])
	stage.advance()
	_check(not stage.speech.manual_under_pointer, "advancing courtroom speech clears stuck manual_under_pointer hover")
	conversation.show()
	conversation.speech.manual_under_pointer = true
	conversation.hide()
	_check(not conversation.speech.manual_under_pointer, "hiding a FormattedTextLabel clears stuck manual_under_pointer hover")
	meeting.hide()

	scene.more_popup.id_pressed.emit(scene.MoreItem.MANUAL)
	await _expect_page(scene, "", "More opens the Diabologue landing page")
	_check(JSON.stringify(g.board) == original and g.w.rng.state == rng_state, "rendering and navigation do not modify evidence or simulation randomness")
	scene.free()
	print("TEXT UI FAILURES: %d" % fails)
	quit(1 if fails else 0)

func _log() -> void:
	var label = RichTextLabel.new()
	label.size = Vector2(1000, 240)
	UITheme.rich_text_fonts(label, UITheme.serif())
	root.add_child(label)
	var log_text = LogText.new()
	log_text.append_to(label, 'Bartholomew: "Finnegan could be the Seer, not the Poisoner."  [case board: #12, #13]')
	await _settle()
	var plain = label.get_parsed_text()
	_check('Bartholomew: "Finnegan could be the ' in plain and "#12, #13" in plain, "the log retains speaker, spoken words and card references")
	_check(_hint_point(label, C.ROLES["seer"]["desc"]).x >= 0 and _hint_point(label, C.ROLES["poisoner"]["desc"]).x >= 0, "speech exposes public tooltips for each mentioned role")
	var count = label.get_total_character_count()
	log_text.append_to(label, "=== Day 2, Morning ===\nDawn breaks. [color=red]literal[/color]")
	_check(label.get_total_character_count() > count and "#12" in label.get_parsed_text() and "[color=red]literal[/color]" in label.get_parsed_text(), "new log entries append without rebuilding old content or parsing source markup")
	label.clear()
	log_text.append_to(label, "> ask about Seer [case board: #999]")
	await _settle()
	_check("> ask about Seer [case board: #999]" in label.get_parsed_text() and _hint_point(label, C.ROLES["seer"]["desc"]).x < 0, "typed commands remain literal and do not acquire role hints or generated card links")
	# The release build has no command line: the log drops what tells the player to type (Steward A14).
	var rel = LogText.new()
	rel.release = true
	_check(rel.for_release("> go market") == null and rel.for_release("(3 questions: ask gift | ask night | bye)") == null, "release log drops echoed commands and the typed-question menu")
	_check(rel.for_release("Arrived. Type 'roles' for the gifts that may be in play, 'help' for commands.") == "Arrived." and rel.for_release("You can't do that now. Type 'help'.") == "You can't do that now.", "release log cuts 'Type ...' sentences")
	_check(rel.for_release("Where will you spend the morning? ('go <place | block | person>', e.g. 'go town hall', or a crime scene by the victim's name)") == "Where will you spend the morning?" and rel.for_release("First choose where to spend this phase ('go <place>').") == "First choose where to spend this phase.", "release log cuts typed-command hints")
	_check(rel.for_release("('apologise <number>': 1: you accused her)") == "(1: you accused her)" and rel.for_release("Type 'grimoire lies' to see every lie.") == null, "release log keeps the apology list and drops hint-only lines")
	# Every typed menu the game prints, as of Dec 7 (Steward A14, #833 A12; Michael Dec 7).
	_check(rel.for_release("Nominations are open (6 votes needed of 11). 'present <deduction#>' to take the floor (once), 'nominate <name>', or 'wait' to let the town speak.") == "Nominations are open (6 votes needed of 11).", "release keeps a prompt's facts and cuts its commands")
	_check(rel.for_release("Vote on Odette. 6 to put Odette on the block instead of Greta; 5 to tie (no one will be executed). Greta is on the block with 5 votes. 'case <case#>' to put a filed case about them to the town, press them before the town ('press role', 'press night [N]' or 'press card <#>', once), 'hear' the town, then vote, or 'clemency' to spare them.") == "Vote on Odette. 6 to put Odette on the block instead of Greta; 5 to tie (no one will be executed). Greta is on the block with 5 votes.", "release keeps the vote's numbers")
	_check(rel.for_release("You draw Nisha aside. (3 questions: ask gift (their readings) | ask night | ask case | bye)") == "You draw Nisha aside.", "release cuts the conversation menu off its line")
	_check(rel.for_release('Nisha: "I\'m not sure what you\'re trying to prove." (You can say \'present 1 for <name>\' or \'against <name>\'.)') == 'Nisha: "I\'m not sure what you\'re trying to prove."', "release cuts a command bracket after speech")
	_check(rel.for_release("(That cost you nothing.) 'accept' to keep talking (uses this phase's action) or 'decline'.") == "(That cost you nothing.)", "release keeps a bracketed fact before a command sentence")
	_check(rel.for_release("Cannot present. Card #12: the town can't weigh a 'secret_mod' conclusion. Present it as a case about who is good or evil instead.") == "Cannot present. Card #12: the town can't weigh a 'secret_mod' conclusion. Present it as a case about who is good or evil instead.", "a quoted word that isn't a command stays (Codex on #847)")
	var menus: Array = ["Actions: talk <name> | search | wait", "Your turn: 'clemency', 'vote yes' or 'vote no'.", "Choose your night work: 'lookout <block>' (watch who goes out from a block at night), or 'sleep'.", "'yes' (promise it; free) or 'no'.", "In conversation: ask gift | ask night | bye"]
	_check(menus.all(func(m): return rel.for_release(m) == null), "release drops menu-only lines")
	_check(rel.for_release("You get the measure of Odette: Odette wants some reason before they're convinced. (Insight: mid)") == "You get the measure of Odette: Odette wants some reason before they're convinced. (Insight: mid)" and rel.for_release("Agnes is at home (on the Market) this evening. 'go agnes' to call on them.") == "Agnes is at home (on the Market) this evening.", "and leaves plain lines and apostrophes alone")
	_check(rel.for_release('Agnes: "I\'d not say \'go\' so lightly."') == 'Agnes: "I\'d not say \'go\' so lightly."' and LogText.new().release == false, "speech is untouched, and debug builds keep the hints")
	var normal = label.get_theme_font("normal_font") as SystemFont
	var bold = label.get_theme_font("bold_font") as SystemFont
	_check(normal != null and bold != null and normal.font_names == bold.font_names and bold.font_weight == 700, "bold rich-text faces keep the normal font family")
	label.free()

func _click_text(scene, label: RichTextLabel, definition: String, id: String, surface: String) -> void:
	var at := _hint_point(label, definition)
	_check(at.x >= 0, surface + " retains the tooltip")
	if at.x >= 0:
		await _click(label.global_position + at, MOUSE_BUTTON_LEFT)
		await _expect_page(scene, id, surface + " opens the manual page")

func _expect_page(scene, id: String, label: String) -> void:
	var manual = scene.get_node_or_null("FieldManual")
	_check(manual != null and manual.visible and manual.current_id == id, label)
	if manual != null:
		manual.queue_free()
		await _settle()

func _hint_point(label: RichTextLabel, description: String) -> Vector2:
	for y in range(4, int(label.size.y), 5):
		for x in range(2, int(label.size.x), 5):
			var at = Vector2(x, y)
			if description in label.get_tooltip(at):
				return at
	return Vector2(-1, -1)

func _settle() -> void:
	for i in range(5):
		await process_frame

func _move(at: Vector2) -> void:
	var motion = InputEventMouseMotion.new()
	motion.position = at
	motion.global_position = at
	Input.parse_input_event(motion)
	await _settle()

func _click(at: Vector2, button: int, double_click: bool = false) -> void:
	await _move(at)
	var event = InputEventMouseButton.new()
	event.position = at
	event.global_position = at
	event.button_index = button
	event.double_click = double_click
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	event.pressed = false
	Input.parse_input_event(event)
	await _settle()

func _check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1
