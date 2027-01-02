## In-engine UI. The town map (click places and people), a coloured log, a context-sensitive
## action panel (every command as buttons and menus), a profile panel, an optional case-board
## sidebar and the full-screen case view. Every click becomes the same text command the CLI
## uses, so the typed prompt still works as a fallback.
extends Control

## The Town Hall refusal (Michael, Dec 6; approved Dec 7), reused on the greyed button and marker.
const TOWN_HALL_READ_TODAY = "You have already been through the Town Hall's records today. Come back tomorrow."
const Sfx = preload("res://ui/sfx.gd")
const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const TermDefs = preload("res://ui/term_defs.gd")
const TextTerms = preload("res://ui/text_terms.gd")
const FieldManual = preload("res://ui/wiki/field_manual.gd")
const Tuning = preload("res://sim/tuning.gd")
const CardList = preload("res://ui/card_list.gd")
const EvidenceContext = preload("res://ui/evidence_context.gd")
const MapView = preload("res://ui/map_view.gd")
const CaseState = preload("res://ui/case_state.gd")
const UITheme = preload("res://ui/theme.gd")
const TraceArt = preload("res://ui/trace_art.gd")
const NewCaseScreen = preload("res://ui/new_case_screen.gd")
const LogText = preload("res://ui/log_text.gd")
const Layout = preload("res://ui/main_layout.gd")
const CaseNotesStore = preload("res://ui/case_notes_store.gd")
const GameSettings = preload("res://ui/game_settings.gd")
const SettingsPanel = preload("res://ui/settings_panel.gd")
const QuitConfirm = preload("res://ui/quit_confirm.gd")
const Roles = preload("res://ui/main_roles.gd")
const Actions = preload("res://ui/main_actions.gd")
const DailyGuess = preload("res://ui/daily_guess.gd")
const RevealOverlay = preload("res://ui/reveal/reveal_overlay.gd")
const CaseArchive = preload("res://ui/archive/case_archive.gd")
const CaseSnapshot = preload("res://ui/archive/case_snapshot.gd")
const PacingOverlay = preload("res://ui/pacing/pacing_overlay.gd")
const PacingPlans = preload("res://ui/pacing/pacing_plans.gd")
const DeliberatingOverlay = preload("res://ui/deliberating_overlay.gd")

var g
## The tutorial controller (ui/tutorial.gd), while one runs; null in every other case.
var tutorial = null
var _case_override: Dictionary = {}   # the tutorial's fixed case, while one runs
var out: RichTextLabel
var log_panel: PanelContainer
var log_jump: Button   # the log's "Scroll to bottom" (ui/log_jump.gd)
var cmd_blocker: Control
var deliberating
var defer_deliberating: bool = true
var use_worker_thread: bool = true
var _worker_thread: Thread = null
var _cmd_busy: bool = false
var _est_deliberation_sec: Dictionary = {}
var input: LineEdit
var seed_box: SpinBox
var tutorial_skip_button: Button
var size_opt: OptionButton       # hidden: the New Case screen sets it (tests still drive it)
var new_case_screen
var first_case               # what a new player is told once (ui/first_case.gd)
## The script for the next case (sim/script_def.gd); null deals the Default script.
var current_script = null
var side: VBoxContainer
var side_filter: LineEdit
var side_list
## Daytime sightings ("X saw Y at Z") crowd the card lists, so they're hidden unless asked
## for (Michael, Nov 19): one setting for the side list and the "Present a card" picker,
## kept for the case.
var show_day_sightings: bool = false
var side_sightings_check: CheckBox
var profile                  # ui/profile_panel.gd: the same profile as on the case board
var side_profile: RichTextLabel:
	get: return profile.body
var case_view
var case_state = CaseState.new()   # view, filters and selection shared by every panel
var map
var map_stage: Control
var travel_button: Button   # "Travel to <block>" at the foot of a block's close-up (Michael, Nov 28)
var travel_row: HFlowContainer   # that button, then the shortcut for a building picked on the block (Michael, Dec 22)
var shortcut_step: HBoxContainer
var shortcut_button: Button
var gossip_button: Button   # "Listen to the gossip" once committed to the Square, evenings (Dec 1)
var town_hall_button: Button   # "Check the Town Hall Records (n/3)" once committed to the Square, morning/afternoon (Dec 1)
var conversation_view
var conversation_show_map = false
var _deferred_log_events: Array = []  # the phase change after a conversation that ran out of questions (see _run)
## A reading (Town Hall records, tavern gossip, a crime scene's traces) that ended the phase:
## the screen holds the old phase until the last page is done (Michael, Nov 19).
var _phase_held: bool = false
var reveal_seen_for = null      # the game whose grim reveal has opened (it opens once, by itself)
var reduced_motion: bool = false  # the reveal without its deal and slides (More menu)
var daily_guess_open: bool = false   # the guess window is up: no commands until it closes (Codex on #496)
var daily_guess_off_for = null   # the game whose daily guess the player turned off ("Don't ask again this case")
const READING_VERBS = ["gossip", "records", "register", "town_hall", "inspect", "search", "s"]
var _deferred_meeting_events: Array = []  # the same, when it opened the meeting: the stage takes them up on leaving
var conversation_finished = false
## An NPC approach in the VN (triage 2.8/8.3, Nov 16): "intro" shows the interstitial with
## no portrait over the phase change, "speaking" the approacher and your choices. The key
## tells a new approach from the one already on screen.
var approach_stage = ""
var case_board_button: Button   # the top bar's Case board: a filed card flies to it (ui/fx/card_filing.gd)
var _approach_key = ""
## Crime-scene traces from the last search, shown one at a time in the conversation view.
var inspect_pages: Array = []
var inspect_index = 0
var meeting_view
var actions: Container
var action_title: Label
var popup: PopupPanel
var mono: SystemFont
var history: Array = []
var hist_i = 0
var roll_window
var roll_button: Button
var debug_check: CheckBox
var more_popup: PopupMenu
var title_screen
var day_panel: PanelContainer
var nav_crumbs   # ui/nav_crumbs.gd: Town ▸ block ▸ person, or Town ▸ Meeting ▸ speaker
var day_label: Label
var cast_list                # ui/cast_list.gd
var cast_header: Label
var meeting_show_map = false # during a meeting, peek at the map instead of the circle
var _popup_anchor = null
var _case_seed = -1
var show_script_at_start = true   # the script opens when a case begins
var _last_state = ""
var _side_after_count: bool = false   # the sidebar's refresh waits for the vote count (after_count)
var _vote_row_built_ms: int = -100000   # when the nomination's vote row was last built (main_actions.settled)
var _ward_target = ""       # choosing a night action does not own map highlighting
var notes_win: Window
var notes_edit: TextEdit
var notes_dir: String = CaseNotesStore.NOTES_DIR
## The running case's notes key, fixed when it starts; "" for the tutorial's case, whose notes
## are never kept (not even after the tutorial ends mid-case).
var _notes_key: String = ""
var archive_dir: String = CaseArchive.default_dir()
var old_logs_dir: String = "user://logs"   # where cases from before the archive are read from
var script_is_dynamic: bool = false   # the script came from the New Case screen's Dynamic pick
var _archived: Dictionary = {}        # {"g", "id", "when", "case"}: the finished case in the archive, as last saved
var roles_win: Window
var toolkit_win: Window   # ui/main_toolkit.gd
var toolkit_box: VBoxContainer
var roles_box: VBoxContainer
var roles_scroll_cue: Control   # the script window's more-above/below cues
var roles_pinned = false # Session preference; never saved with game/settings.
var roles_showing = false
var _roles_signature = ""
var roles_dock: PanelContainer
var roles_content: VBoxContainer
var roles_window_box: VBoxContainer
var roles_pin: CheckBox
var log_text = LogText.new()

var headlines

## The screen is built in ui/main_layout.gd; this script keeps the state and the command flow.
func _ready() -> void:
	preload("res://ui/worker_guard.gd").watch(self)
	defer_deliberating = DisplayServer.get_name() != "headless"
	use_worker_thread = DisplayServer.get_name() != "headless"
	reduced_motion = GameSettings.reduced_motion()
	if DisplayServer.get_name() != "headless":
		get_tree().auto_accept_quit = false   # the window's close button asks first (Nov 29)
		GameSettings.apply_window_mode(true)
		GameSettings.apply_ui_scale(get_window())
	Layout.build(self)

func _consume_headlines() -> void:
	# The execution and the night's reveal play as a sequence (Michael, Nov 22); the headlines
	# they replace aren't shown, and the rest wait until the sequence ends.
	var plan: Array = _pacing_plan(g.last_events) if pacing_enabled else []
	var rest: Array = []
	for event in g.last_events:
		if event.k != "headline":
			continue
		if not plan.is_empty() and str(event.get("kind", "")) in PACED_HEADLINES:
			continue
		rest.append(event)
	if plan.is_empty():
		for event in rest:
			if str(event.get("kind", "")) in AFTER_COUNT_HEADLINES:
				after_count(func(): headlines.enqueue(event))
			else:
				headlines.enqueue(event)
		return
	pacing_open = true
	if tutorial != null:
		tutorial.sync_visibility()
	# The courtroom may still be showing the condemned's last words: the sequence waits for
	# them (Codex on #537). Deferred, so the meeting view has the events first.
	call_deferred("_open_pacing_when_settled", plan, rest)

func _open_pacing_when_settled(plan: Array, rest: Array) -> void:
	if meeting_view != null and meeting_view.presenting():
		meeting_view.settled.connect(func(): _open_pacing_when_settled(plan, rest), CONNECT_ONE_SHOT)
		return
	# A headline already showing sits on a higher canvas layer: hide the headlines while the
	# sequence plays (Codex on #537); they come back with it.
	if headlines != null:
		headlines.modulate.a = 0.0
	PacingOverlay.open(self, g.w, plan, reduced_motion, func():
		pacing_open = false
		if tutorial != null:
			tutorial.sync_visibility()
		if headlines != null:
			headlines.modulate.a = 1.0
		for event in rest:
			headlines.enqueue(event)
		_refresh_all()
		if _reveal_after_pacing:
			_reveal_after_pacing = false
			open_reveal())

const PACED_HEADLINES = ["execution", "martyr", "death", "quiet"]
## Headlines that give away a vote's result: they wait for the count (playtest 58715).
const AFTER_COUNT_HEADLINES = ["block"]


## Runs `cb` once the meeting's vote count has finished and the stage has emptied, or now if no
## count is running. A ballot's result (the "on the block" headline, its tally card in the
## sidebar and the pin) showed while the hands were still going round (playtest 58715).
func after_count(cb: Callable) -> void:
	if meeting_view != null and meeting_view.counting():
		var game = g
		meeting_view.settled.connect(func():
			if g == game:   # not into the next case, if one starts before the count ends
				cb.call(), CONNECT_ONE_SHOT)
	else:
		cb.call()
## Off for suites that drive the town with real mouse input and don't test the sequence.
var pacing_enabled: bool = true
var pacing_open: bool = false
var _reveal_after_pacing: bool = false

## True the first time `key` is asked about in this case; the case's game remembers it.
func _first_time(key: String) -> bool:
	var played: Dictionary = g.get_meta("paced", {})
	if played.has(key):
		return false
	played[key] = true
	g.set_meta("paced", played)
	return true

## The beats for what just happened: a hanging at the meeting's close, or the night's reveal
## at dawn. [] for anything else.
func _pacing_plan(events: Array) -> Array:
	var kinds: Array = events.filter(func(e): return e.k == "headline").map(func(e): return str(e.get("kind", "")))
	if "execution" in kinds or "martyr" in kinds:
		var card: Dictionary = {}
		for c in g.board:
			if c.get("kind", "") in ["execution", "martyr"] and int(c.get("day", -1)) == g.w.day:
				card = c
		if card.is_empty():
			return []
		if not _first_time("hanging:%d" % g.w.day):
			return []
		if card.kind == "martyr":
			return PacingPlans.execution(g.w, str(card.get("saved", "")), {"martyr": card.get("martyr", ""), "saved": card.get("saved", "")})
		return PacingPlans.execution(g.w, str(card.subject[0]), {}, str(card.get("martyr_failed", "")))
	# A night: the next dawn, or a night whose kill ended the game (no dawn comes then: the
	# night returns before the morning report; Codex on #537).
	var dawned: bool = "dawn" in kinds and g.w.day >= 2
	var night_ended: bool = g.w.game_over and "ending" in kinds and g.w.deaths_last_night.any(func(id): return g.w.by_id.has(id) and str(g.w.by_id[id].death_cause) == "demon")
	if dawned or night_ended:
		var result: Array = []
		for e in events:
			if e.k == "header" or (e.k == "headline" and str(e.get("kind", "")) == "ending"):
				break
			if e.k == "narration":
				result.append(str(e.text))
		var night_no: int = g.w.day - 1 if dawned else g.w.day
		# Once per night: "look" repeats the morning's header, and its dawn headline with it (Codex on #537).
		if not _first_time("night:%d" % night_no):
			return []
		var before: Array = g.w.npcs.filter(func(n): return n.alive or n.id in g.w.deaths_last_night).map(func(n): return n.id)
		# The fakeout lands on the warded door only when the ward actually held that night: a
		# spent ward isn't a save (w.ward_saves records those; Codex on #537).
		var held: String = ""
		for save in g.w.ward_saves:
			if int(save.get("night", -1)) == night_no:
				held = str(save.get("target", ""))
		return PacingPlans.night(g.w, "\n".join(PackedStringArray(result)), before, held)
	return []
func _button(parent: Node, text: String, cb: Callable, color = null) -> Button:
	var b = Button.new()
	b.text = text
	b.pressed.connect(cb)
	b.tooltip_text = TermDefs.control_tip(text)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	if color != null:
		# Character colours are tuned for the dark board; on a paper button, use their ink.
		b.add_theme_color_override("font_color", UITheme.ink_of(color))
		b.add_theme_color_override("font_hover_color", UITheme.ink_of(color).darkened(0.2))
	parent.add_child(b)
	return b
func _on_side_activated(num) -> void:
	input.text += " " + str(num)
	input.grab_focus()
	input.caret_column = input.text.length()
## New case from the button: a fresh seed, unless you've typed one in since this case began.
func _open_new_case_screen() -> void:
	if _cmd_busy or (g != null and (g.workshop_presenting or g.meeting_streaming())):
		return
	if current_script == null or current_script.town_sizes.is_empty():   # a script with one town size leaves the player's own choice alone
		new_case_screen.count = int(size_opt.get_item_metadata(size_opt.selected))
	new_case_screen.case_seed = _next_case_seed()
	new_case_screen.open(g != null and not g.w.game_over, debug_check.button_pressed)
## The seed the next case starts with: the one typed in, or a fresh one if the box still
## holds this case's. The New Case screen builds a dynamic script from it.
func _next_case_seed() -> int:
	return int(seed_box.value) if int(seed_box.value) != _case_seed else NewCaseScreen.fresh_seed()
func _on_new_case_start(count: int, script_def, case_seed: int) -> void:
	for i in range(size_opt.item_count):
		if int(size_opt.get_item_metadata(i)) == count:
			size_opt.select(i)
	current_script = script_def
	script_is_dynamic = new_case_screen.dynamic_mode
	seed_box.value = case_seed
	_end_tutorial()
	_new_case()
func _new_case_button() -> void:
	seed_box.value = _next_case_seed()
	_end_tutorial()
	_new_case()
## A new case the player asks for ends any tutorial and its fixed case (Codex on #693).
func _end_tutorial() -> void:
	_case_override = {}
	_drop_tutorial()

## Puts the tutorial away because the player has left it: that's neither finishing nor skipping it, so it's still recommended and still offered
## before the first case (Michael, Dec 28).
func _drop_tutorial() -> void:
	if tutorial == null:
		return
	for pair in [[tutorial.finished, _on_tutorial_finished], [tutorial.skipped, _on_tutorial_skipped]]:
		if pair[0].is_connected(pair[1]):
			pair[0].disconnect(pair[1])
	tutorial.skip()
	tutorial.queue_free()
	tutorial = null

func _new_case() -> void:
	if _cmd_busy or (g != null and (g.workshop_presenting or g.meeting_streaming())):
		return
	_stop_stream()
	conversation_finished = false
	_phase_held = false
	pacing_open = false
	if tutorial != null:
		tutorial.sync_visibility()
	# Nothing from the last case carries over: its overlays, the meeting's held events, the
	# approach, the reveal and the guess window (release audit, Nov 27).
	for overlay in ["Pacing", "GrimReveal", "DailyGuess"]:
		var node = get_node_or_null(overlay)
		if node != null:
			remove_child(node)
			node.queue_free()
	_reveal_after_pacing = false
	if meeting_view != null:
		meeting_view.cancel_arrival()
	_side_after_count = false   # a sidebar refresh waiting on the last case's count doesn't carry over
	daily_guess_open = false
	daily_guess_off_for = null
	if first_case != null:
		first_case.clear()
	reveal_seen_for = null
	_est_deliberation_sec = {}
	_deferred_meeting_events = []
	meeting_show_map = false
	approach_stage = ""
	_approach_key = ""
	_deferred_log_events = []
	_day_pick = ""
	_loc_pick = ""
	# No one carries over from the last case as chosen (Nov 29).
	case_state.selected_person = ""
	conversation_show_map = false
	inspect_pages.clear()
	_case_seed = int(seed_box.value)
	case_state.select_card(0)
	show_day_sightings = false
	if side_sightings_check != null:
		side_sightings_check.set_pressed_no_signal(false)
	g = Game.new()
	g.debug_overlay = debug_check.button_pressed
	g.decision_feed.console = roll_window.mirror.button_pressed
	headlines.clear()
	g.stream_meeting = true
	out.clear()
	if not _case_override.is_empty():
		# The tutorial's fixed case (sim/tutorial_case.gd): its seed, town, script and beats.
		_print(g.new_case(int(_case_override["seed"]), int(_case_override["size"]), _case_override["script"], _case_override["scripted"]))
	else:
		# The player's Storyteller setting from the New Case screen (Michael, Dec 7). The
		# tutorial's fixed case keeps the game's own.
		if new_case_screen != null:
			g.storyteller_setting = new_case_screen.storyteller
			g.good_lies = new_case_screen.chosen_good_lies()
		_print(g.new_case(int(seed_box.value), int(size_opt.get_item_metadata(size_opt.selected)),
			current_script.duplicate_script() if current_script != null else null))
	g.influence.defer_votes = true
	_consume_headlines()
	# The Mistaken term's tooltip names only the causes this case's script allows.
	TextTerms.set_honest_causes(preload("res://workshop/reading_challenges.gd").game_honest_causes(g.w.case_script))
	case_view.set_game(g)
	profile.setup(g, case_state)
	cast_list.setup(g)
	_notes_key = CaseNotesStore.case_key(g.w) if _case_override.is_empty() else ""
	if _notes_key != "":
		g.case_notes = CaseNotesStore.load_notes(_notes_key, notes_dir, g.w.seed_value, CaseNotesStore.diviner_key(g.w))
	notes_edit.text = g.case_notes
	map.set_game(g)
	_ward_target = ""
	meeting_view.set_game(g)
	if debug_check.button_pressed:
		g.set_debug_overlay(true)
	roll_window.set_feed(g.decision_feed)
	roll_button.visible = debug_check.button_pressed
	_refresh_all()
	if is_inside_tree() and show_script_at_start:
		Roles.open(self)
func _input(ev: InputEvent) -> void:
	if _cmd_busy:
		get_viewport().set_input_as_handled()
		return
	# Esc focuses the command line, but not under an overlay that owns the screen (the pacing
	# sequence, the New Case screen, the grim reveal, the guess window) (release audit, Nov 27).
	if ev is InputEventKey and ev.pressed and ev.keycode == KEY_ESCAPE and not case_view.visible and not daily_guess_open \
			and not pacing_open and not (new_case_screen != null and new_case_screen.visible) and get_node_or_null("GrimReveal") == null \
			and input.is_visible_in_tree() and not (title_screen != null and title_screen.visible):
		input.grab_focus()
func _open_case_view() -> void:
	if _held_for_reveal():
		return   # the board uses the solver, as the reveal does while it compares votes
	case_view.refresh()
	case_view.visible = true

enum MoreItem { SIDEBAR, NEW_CASE, SUSPICIONS, EXIT, SETTINGS, SAVE_LOG, MANUAL, MAIN_MENU, CREDITS }
## The More menu's last entry (Michael, Nov 22).
const EXIT_GAME = "Exit Game"
const MAIN_MENU = "Main Menu"   # approved by Michael, Dec 28

func _on_more(i: int) -> void:
	match i:
		MoreItem.SIDEBAR:
			side.visible = not side.visible
		MoreItem.NEW_CASE:
			_open_new_case_screen()
		MoreItem.SUSPICIONS:
			open_daily_guess(Callable())
		MoreItem.MANUAL:
			open_field_manual()
		MoreItem.SETTINGS:
			_open_settings()
		MoreItem.CREDITS:
			open_credits()
		MoreItem.SAVE_LOG:
			_save_tester_log()
		MoreItem.EXIT:
			_request_quit()
		MoreItem.MAIN_MENU:
			_request_main_menu()

## Reduced motion, from More or Settings: the map follows at once, the overlays when they open.
func _set_reduced_motion(on: bool) -> void:
	reduced_motion = on
	if map != null:
		map.reduced_motion = on
	if conversation_view != null:
		conversation_view.set_reduced_motion(on)   # a paper puppet showing now (Codex on #784)
	if meeting_view != null:
		meeting_view.stage.set_reduced_motion(on)
	if headlines != null:
		headlines.reduced_motion = on   # the headline clouds fade in place

## Past Cases, over the title screen (Michael, Dec 23).
func open_archive() -> void:
	if has_node("PastCases"):
		return
	var screen = preload("res://ui/archive/archive_screen.gd").open(self, archive_dir, reduced_motion, old_logs_dir)
	screen.closed.connect(func(): title_screen.open())
	screen.play_requested.connect(func(facts: Dictionary):
		screen.queue_free()
		title_screen.hide()
		_replay_case(facts))

## Deals an archived case again: its seed, town size, script and Storyteller. The New Case screen keeps
## its own Storyteller and script choice; its town size follows the case being played, as after any case.
func _replay_case(facts: Dictionary) -> void:
	var usual: Array = [new_case_screen.storyteller, new_case_screen.dynamic_mode, new_case_screen.good_lies]
	new_case_screen.storyteller = facts.storyteller
	new_case_screen.good_lies = facts.get("good_lies", false)
	new_case_screen.dynamic_mode = facts.script_kind == "dynamic"
	_on_new_case_start(facts.people.size(), preload("res://sim/script_def.gd").from_dict(facts.script), facts.seed)
	new_case_screen.storyteller = usual[0]
	new_case_screen.dynamic_mode = usual[1]
	new_case_screen.good_lies = usual[2]

## The credits and licences (release readiness, Dec 19), from the title screen or More.
func open_credits() -> void:
	preload("res://ui/credits_panel.gd").open(self)

func _open_settings() -> void:
	SettingsPanel.open(self, _set_reduced_motion)

func _show_help() -> void:
	open_field_manual()

## Public tutorial hook, using a permanent TextTerms ID.
func open_field_manual(page_id: String = "") -> bool:
	var script_roles: Array = []
	if g != null and g.w.case_script != null:
		var sheet = g.w.case_script
		script_roles = sheet.town + sheet.minions + sheet.demons
	# Its contents page offers the tutorial again (Michael, Dec 20; it was in More).
	return FieldManual.open(self, script_roles, page_id, not GameSettings.release_ui(), _replay_tutorial)

## "Replay tutorial" in the Diabologue. From the title it closes the title first, and its music
## with it, as the title's own Tutorial does. Mid-case it asks before the case is lost, as Main
## Menu does (Michael, Dec 21; maintenance report A-H1).
func _replay_tutorial() -> void:
	if _cmd_busy or (g != null and (g.workshop_presenting or g.meeting_streaming())):
		return
	if title_screen != null and title_screen.visible:
		title_screen.hide()
		start_tutorial()
	elif g != null and not g.w.game_over:
		QuitConfirm.request(self, true, "tutorial", start_tutorial)
	else:
		start_tutorial()

## Back to the title screen (Michael, Dec 6). Mid-case it asks first, as leaving does; the case
## stays behind the title until a new one is dealt, and any tutorial ends.
func _request_main_menu() -> void:
	# Not while testimony streams or a case is being put: the title's own actions couldn't
	# replace the case then (Codex on #809), as with New case.
	if title_screen == null or _cmd_busy or (g != null and (g.workshop_presenting or g.meeting_streaming())):
		return
	if g != null and not g.w.game_over:
		QuitConfirm.request(self, true, "main_menu", show_main_menu)
	else:
		show_main_menu()

func show_main_menu() -> void:
	_end_tutorial()
	Sfx.set_loop(self, "crowd", false)
	meeting_view.cancel_arrival()
	# The case's own windows (the script, Case notes, any picker or popup) close, so none sits
	# over the title or its New Case screen (Codex on #809).
	for win in find_children("*", "Window", true, false):
		if win.visible:
			win.hide()
	title_screen.open()

## Asks first (playtest release, Nov 29); mid-case it says the case isn't saved.
func _request_quit() -> void:
	QuitConfirm.request(self, g != null and not g.w.game_over)

func _exit_tree() -> void:
	_join_worker()

## Waits here for the worker, if one is running.
func _join_worker() -> void:
	if _worker_thread != null and _worker_thread.is_started():
		_worker_thread.wait_to_finish()
	_worker_thread = null
	preload("res://ui/worker_guard.gd").done()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and DisplayServer.get_name() != "headless":
		_request_quit()

## The tester's log (playtest release, Nov 29): the case so far, written and its folder opened.
func _save_tester_log() -> void:
	if g == null:
		return
	g.log_paths = g.w.dlog.write_files(g.log_dir, "case_%d" % g.w.seed_value)
	var folder: String = ProjectSettings.globalize_path(g.log_dir)
	_print(tester_log_message(folder, g.w.seed_value))
	if DisplayServer.get_name() != "headless":
		OS.shell_open(folder)

static func tester_log_message(folder: String, seed_value: int) -> String:
	return "Your case log is saved in %s. Send both files (case_%d.txt and case_%d.jsonl) with your feedback." % [folder, seed_value, seed_value]

## The daily evil-team guess (ui/daily_guess.gd). `then(confirmed)` runs once it closes.
func open_daily_guess(then: Callable) -> void:
	if g == null or g.w.game_over or daily_guess_open:
		return
	daily_guess_open = true
	input.release_focus()
	DailyGuess.open(self, func(confirmed):
		daily_guess_open = false
		first_case.guess_closed()
		_refresh_all()
		if then.is_valid():
			then.call(confirmed),
		func(): daily_guess_off_for = g)
	first_case.guess_opened()

## The grim reveal, once the case is over. Its verdict is the last guesses the player locked in
## a daily window (Michael, Nov 21): there's no end-of-game seal, which would give away the
## outcome, and after an overnight ending the last locked guesses stand.
func open_reveal() -> void:
	if g == null or not g.w.game_over or has_node("GrimReveal"):
		return
	if pacing_open:
		_reveal_after_pacing = true   # the hanging or the night plays out first
		return
	_archive_case()
	reveal_seen_for = g
	var reveal := RevealOverlay.open(self, g, DailyGuess.verdict(g), Callable(), reduced_motion)
	reveal.weighed.connect(_archive_case.bind(true))
	if tutorial != null:
		tutorial.sync_visibility()   # its last note waits until the reveal is closed
	# The reveal compares votes on another thread, with the solver the case board uses too. Behind
	# it, the board's timers pause (the Workshop re-judges a case 0.45 s after a refresh) and the
	# screen's refreshes wait (Bailiff on #1240, Dec 22).
	case_view.process_mode = Node.PROCESS_MODE_DISABLED
	reveal.tree_exited.connect(func():
		# Closing while the last vote was being compared, or before they all were: keep what's known now
		# (Codex on #1343).
		if _archived.get("g") == g and (_archived.case.facts.influence.unfinished or _archived.case.reveal.why.is_empty() != CaseSnapshot.why_of(g).is_empty()):
			_archive_case(true)
		case_view.process_mode = Node.PROCESS_MODE_INHERIT
		if tutorial != null:
			tutorial.sync_visibility.call_deferred()
		if _refresh_after_reveal:
			_refresh_after_reveal = false
			_refresh_all.call_deferred(), CONNECT_ONE_SHOT)

## Keeps a finished case in the archive (Michael, Dec 23), as soon as it's over, so quitting before or
## during the reveal still leaves it there. `again` saves the same entry once the reveal has weighed
## every vote. The tutorial's case isn't kept: it has no notes key.
func _archive_case(again: bool = false) -> void:
	if g == null or g.state != "over" or _notes_key == "" or (_archived.get("g") == g and not again):
		return
	if g.w.winner == "good" and new_case_screen != null:
		new_case_screen.note_win()
	if archive_dir == CaseArchive.default_dir() and DisplayServer.get_name() == "headless":
		return
	if _archived.get("g") != g:
		var when: int = int(Time.get_unix_time_from_system())
		_archived = {"g": g, "when": when, "id": CaseArchive.new_id(_notes_key, when)}
	var kind: String = "dynamic" if script_is_dynamic else "custom"
	if g.w.case_script == null or g.w.case_script.is_default():
		kind = "default"
	elif g.w.case_script.is_starter():
		kind = "starter"
	_archived["case"] = CaseSnapshot.build(g, DailyGuess.verdict(g), kind)
	CaseArchive.save(_archived.id, _archived.when, _archived.case, archive_dir)


var _refresh_after_reveal: bool = false

## True while the grim reveal is comparing votes: a refresh waits until it has gone.
func _held_for_reveal() -> bool:
	var reveal = get_node_or_null("GrimReveal")
	if reveal == null or not reveal.scoring():
		return false
	_refresh_after_reveal = true
	return true

## Closing the meeting: the daily guess comes first, unless it's off for this case.
func close_meeting() -> void:
	# Off for this case, or off in Settings (Michael, Dec 20).
	if daily_guess_off_for == g or not GameSettings.ask_suspicions():
		_run("done")
		return
	open_daily_guess(func(_confirmed): _run("done"))
## The Case Workshop lives on the case board as a pull-out sheet.
func _open_live_workshop(number: int = 0) -> void:
	case_view.refresh()
	case_view.open_workshop(number)
func _run_workshop(cmd: String, progress: Callable) -> void:
	if _cmd_busy or conversation_finished or _phase_held or pacing_open or daily_guess_open:
		return
	if _tutorial_refuses(cmd):
		return
	if not g.meeting_streaming():
		_stop_stream()   # else its last refresh would come in the middle of the case (Argon on #1573)
	var previous_state = g.state
	_print("\n> " + cmd)
	cast_list.prime()
	_print(await g.workshop_command(cmd, progress))
	if tutorial != null and await tutorial.after_command(cmd, true):
		return   # a failure sent the tutorial back to its checkpoint
	_capture_conversation(previous_state, cmd)
	if not conversation_finished:
		_consume_headlines()
		_show_notes()
	if g.state == "talk" and g.talk_with != null:
		_select_person(g.talk_with.id)
	_refresh_all()
func _open_notes() -> void:
	if g == null:
		return   # no case yet (the title screen)
	notes_edit.text = g.case_notes
	Layout.popup_fitted(notes_win)
func _on_notes_changed() -> void:
	if g == null:
		return
	g.case_notes = notes_edit.text
	if _notes_key != "":
		CaseNotesStore.save_notes(_notes_key, g.case_notes, notes_dir)
	if _archived.get("g") == g:
		_archived.case.facts.notes = g.case_notes   # written after the case ended
		CaseArchive.save(_archived.id, _archived.when, _archived.case, archive_dir)
## The Notes button: a second click while the window is open puts it away again.
func _toggle_notes() -> void:
	if notes_win.visible:
		notes_win.hide()
	else:
		_open_notes()
func _open_theory() -> void:
	_open_case_view()
	case_view.open_theory()
func _on_submit(text: String) -> void:
	var t = text.strip_edges()
	input.clear()
	if t == "" or _presenting():
		return
	history.append(t)
	hist_i = history.size()
	_run(t)
## The tutorial's step may not allow this command: say why and run nothing.
func _tutorial_refuses(cmd: String) -> bool:
	if tutorial == null or not tutorial.active():
		return false
	var why: String = tutorial.refuse(cmd)
	if why == "":
		return false
	_print("\n> " + cmd + "\n" + why)
	return true

## Starts the guided first case (tutorial_beats.md): Beadle's fixed case, run by the step list
## in ui/tutorial_steps.gd. `steps` overrides the list (tests). Replaying starts it afresh.
func start_tutorial(steps: Array = []) -> void:
	if _cmd_busy or (g != null and (g.workshop_presenting or g.meeting_streaming())):
		return   # the case can't be replaced mid-presentation, as for New case (Codex on #693)
	_drop_tutorial()
	var TutorialCase = preload("res://sim/tutorial_case.gd")
	_case_override = {"seed": TutorialCase.SEED, "size": 7, "script": TutorialCase.case_script(), "scripted": TutorialCase.scripted()}
	var deal := func():
		var keep: Dictionary = _case_override
		_new_case()
		_case_override = keep
		daily_guess_off_for = g   # no daily guess in the tutorial (tutorial_beats.md §1)
	deal.call()
	var Steps = preload("res://ui/tutorial_steps.gd")
	tutorial = preload("res://ui/tutorial.gd").new(steps if not steps.is_empty() else Steps.STEPS)
	if steps.is_empty():
		tutorial.off_commands = Steps.OFF_COMMANDS
		tutorial.off_buttons = Steps.OFF_BUTTONS
	tutorial.restart = deal
	tutorial.finished.connect(_on_tutorial_finished)
	tutorial.skipped.connect(_on_tutorial_skipped)
	tutorial.step_started.connect(func(step):
		if str(step.get("id", "")) == "d3":
			first_case.met_poisoner()
		elif str(step.get("id", "")) == "end":
			GameSettings.set_tutorial_seen(true))   # the case is won: played, even if they leave before the last Continue
	add_child(tutorial)
	tutorial.start(self)
	refresh_actions()

## The last note put away, or Skip tutorial chosen: either counts as having played it.
func _on_tutorial_finished() -> void:
	_case_override = {}
	GameSettings.set_tutorial_seen(true)

## Skip tutorial: before the player has done anything, it offers a case of their own (the New
## Case screen); later, the tutorial case carries on without the narrator.
func _on_tutorial_skipped() -> void:
	if tutorial != null and tutorial.history.is_empty() and new_case_screen != null:
		new_case_screen.case_seed = int(seed_box.value)
		new_case_screen.open(false, debug_check.button_pressed, true)

## Rebuilds the action buttons (the tutorial, after its narrator's Continue).
func refresh_actions() -> void:
	Actions.refresh(self)

const DELIBERATION_DAWN_VERBS = ["sleep", "ward", "lookout"]
const DELIBERATION_CASE_VERBS = ["present", "press", "done", "nominate", "call", "accuse"]
const DELIBERATION_LIGHT_VERBS = ["wait", "bye", "leave", "gossip", "vote"]
## The commands that only show something or note it down, so they always run at once. Everything else goes to the worker thread, with the
## popup if it's slow: a command nobody has listed can't freeze the window (Michael's playtest 97629, Days 4 and 5: `hear` took 32 s).
const INSTANT_VERBS = ["help", "?", "h", "fallbacks", "look", "l", "map", "m", "town", "board", "b", "hide", "unhide", "showhidden",
	"link", "conclude", "deduce", "note", "guess", "theory", "profile", "p", "roles", "script", "tools", "log", "grimoire"]

func _deliberation_bucket(cmd: String) -> String:
	var verb0: String = cmd.strip_edges().get_slice(" ", 0).to_lower()
	if verb0 in DELIBERATION_DAWN_VERBS:
		return "dawn"
	if verb0 in DELIBERATION_CASE_VERBS:
		return "case"
	if verb0 in DELIBERATION_LIGHT_VERBS or verb0 in READING_VERBS:
		return "light"
	if g != null and g.state == "talk" and int(g.questions_left) <= 1:
		return "light"
	if verb0 in INSTANT_VERBS or verb0 == "":
		return ""
	return VERB_BUCKET + verb0   # timed on its own, so a slow one doesn't make the popup flash on the others

const VERB_BUCKET = "verb:"

func _is_deliberation_cmd(cmd: String) -> bool:
	return _deliberation_bucket(cmd) != ""

func _should_show_deliberating(cmd: String) -> bool:
	var bucket: String = _deliberation_bucket(cmd)
	if bucket == "" or (bucket.begins_with(VERB_BUCKET) and not use_worker_thread):
		return false
	# Separate timing buckets and always show for Day 2+ dawns so fast daytime commands
	# never hide a long dawn, and a slow dawn never flashes on "bye"/"vote" (Michael, Dec 20).
	if bucket == "dawn" and g != null and g.w != null and g.w.day >= 2:
		return true
	var est: float = float(_est_deliberation_sec.get(bucket, 0.0))
	if est >= DeliberatingOverlay.SHOW_DELAY:
		return true
	return est <= 0.0 and bucket in ["dawn", "case"] and g != null and g.w != null and g.w.day >= 2 and g.w.living().size() >= 8

func _record_deliberation_bucket(bucket: String, sec: float) -> void:
	if bucket == "":
		return
	var prev: float = float(_est_deliberation_sec.get(bucket, 0.0))
	_est_deliberation_sec[bucket] = sec if prev <= 0.0 else (0.6 * sec + 0.4 * prev)

func _record_deliberation_time(cmd: String, sec: float) -> void:
	_record_deliberation_bucket(_deliberation_bucket(cmd), sec)

func _run(cmd: String) -> void:
	# While a finished conversation or a reading holds the old phase, nothing runs until the
	# player leaves or presses Done: a command would clear the page and strand the hold (Codex, #369).
	if _cmd_busy or conversation_finished or _phase_held or pacing_open or daily_guess_open:
		return
	if _tutorial_refuses(cmd):
		return
	var previous_state = g.state
	_print("\n> " + cmd)
	if g.meeting_streaming() or g.workshop_presenting:
		_print(g.command(cmd))   # refused; no new events
		return
	_stop_stream()   # the town has finished speaking, so a stream still winding down is over
	var phase_before: Array = [g.w.day, g.w.phase, g.state in ["meeting", "nomination"]]
	cast_list.prime()
	var show_now: bool = _should_show_deliberating(cmd)
	if defer_deliberating and (show_now or (use_worker_thread and _is_deliberation_cmd(cmd))):
		_run_deferred(cmd, previous_state, phase_before, show_now)
		return
	var t0: int = Time.get_ticks_msec()
	var out: String = g.command(cmd)
	if _is_deliberation_cmd(cmd):
		_record_deliberation_time(cmd, float(Time.get_ticks_msec() - t0) / 1000.0)
	await _after_run(cmd, previous_state, phase_before, out)

func _run_deferred(cmd: String, previous_state: String, phase_before: Array, show_immediately: bool = true) -> void:
	_stop_stream()
	var game = g
	var raw = await _run_with_overlay(func(): return game.command(cmd), show_immediately, -1.0, cmd, false, func(): return game == g)
	if game != g or not is_inside_tree() or raw == null:
		return
	await _after_run(cmd, previous_state, phase_before, str(raw))

## Whether a command may be running the solver on its worker thread: nothing else on screen may use it till then.
func solver_busy() -> bool:
	return _cmd_busy

func _hold_screen() -> void:
	_cmd_busy = true
	if input != null:
		input.editable = false
	if cmd_blocker != null:
		cmd_blocker.visible = true

## Shows the overlay and blocks input while running `work`. When `use_worker_thread` is on
## (windowed play), `work` runs on a background Thread so the UI stays responsive, the
## indeterminate spinner animates, and dawn refreshes update live progress (Michael, Dec 20).
## `wanted`: whether the work still is, after any wait. Asked here, not in `work`, which mustn't read this screen's own state from
## its thread (Argon on #1573). Work no longer wanted gives null: whatever replaced it has let go of the screen.
func _run_with_overlay(work: Callable, show_overlay: bool, ratio: float = -1.0, track_cmd: String = "", keep_open: bool = false, wanted: Callable = Callable()) -> Variant:
	_hold_screen()
	if use_worker_thread:
		# What the click changed is drawn first, so that nothing on screen needs to read the game while it runs (WorkerGuard).
		for _f in range(2):
			await get_tree().process_frame
			if not is_inside_tree():
				return null
	# Never two at once: they'd both change the game and the solver's caches, and Godot crashes (Argon, Dec 27; the CI crash
	# in test_deliberating_overlay).
	while _worker_thread != null:
		await get_tree().process_frame
		if not is_inside_tree():
			return null
	if wanted.is_valid() and not wanted.call():
		return null
	_hold_screen()   # again: the one before let go of it
	if use_worker_thread:
		var t0: int = Time.get_ticks_msec()
		var shown: bool = false
		if show_overlay and deliberating != null:
			if ratio < 0.0:
				deliberating.show_indeterminate()
			else:
				deliberating.show_progress(ratio)
			_place_deliberating()
			shown = true
		var box: Array = [null]
		preload("res://ui/worker_guard.gd").starts(get_viewport())
		var worker := Thread.new()
		_worker_thread = worker
		var err: int = worker.start(func():
			box[0] = work.call()
			return true)
		if err != OK:
			_join_worker()
			box[0] = work.call()
		else:
			var left_tree: bool = false
			while worker.is_alive():
				await get_tree().process_frame
				if not is_inside_tree():
					left_tree = true
					break
				if not worker.is_alive():
					break   # nothing left to show it waiting for
				var cur_elapsed: float = float(Time.get_ticks_msec() - t0) / 1000.0
				if not shown and cur_elapsed >= DeliberatingOverlay.THREAD_SHOW_DELAY and deliberating != null:
					if ratio < 0.0:
						deliberating.show_indeterminate()
					else:
						deliberating.show_progress(ratio)
					_place_deliberating()
					shown = true
				if shown and deliberating != null and ratio < 0.0 and g != null:
					var prog: Vector2i = g.read_progress()
					if prog.y > 0 and prog.x > 0:
						deliberating.show_progress(clampf(float(prog.x) / float(prog.y), 0.02, 0.98))
						_place_deliberating()
			if _worker_thread == worker:   # unless _join_worker has
				_join_worker()
			if left_tree:
				if deliberating != null:
					deliberating.finish()
				if cmd_blocker != null:
					cmd_blocker.visible = false
				_cmd_busy = false
				return null
		var elapsed: float = float(Time.get_ticks_msec() - t0) / 1000.0
		if track_cmd != "":
			_record_deliberation_time(track_cmd, elapsed)
		if not keep_open:
			if deliberating != null:
				deliberating.finish()
			if cmd_blocker != null:
				cmd_blocker.visible = false
			_cmd_busy = false
		return box[0]
	if show_overlay and deliberating != null:
		if ratio < 0.0:
			deliberating.show_indeterminate()
		else:
			deliberating.show_progress(ratio)
		_place_deliberating()
		# Wait two process frames (not frame_post_draw, which hangs in headless) so the newly
		# shown card paints before the synchronous work blocks the main thread (Michael, Dec 20).
		for _f in range(2):
			await get_tree().process_frame
			if not is_inside_tree():
				deliberating.finish()
				if cmd_blocker != null:
					cmd_blocker.visible = false
				_cmd_busy = false
				return null
		if wanted.is_valid() and not wanted.call():
			return null   # whatever replaced it has let go of the screen
	var t0: int = Time.get_ticks_msec()
	var result = work.call()
	var elapsed: float = float(Time.get_ticks_msec() - t0) / 1000.0
	if track_cmd != "":
		_record_deliberation_time(track_cmd, elapsed)
	if not keep_open:
		if deliberating != null:
			deliberating.finish()
		if cmd_blocker != null:
			cmd_blocker.visible = false
		_cmd_busy = false
	return result

func _after_run(cmd: String, previous_state: String, phase_before: Array, out: String) -> void:
	_cue_town(cmd)
	if tutorial != null and await tutorial.after_command(cmd):
		return   # a failure sent the tutorial back to its checkpoint
	# A conversation that ran out of questions ended the phase too: what comes after it (the
	# next phase's header, the meeting's headline, who was silenced) waits in the log until
	# the player leaves the conversation, so the log never runs ahead of the scene.
	var verb0: String = cmd.strip_edges().get_slice(" ", 0).to_lower()
	var talk_ran_out: bool = previous_state == "talk" and g.state != "talk" and not verb0 in ["bye", "leave", "done"]
	var deferred_meeting: bool = false
	if talk_ran_out:
		var evs: Array = g.last_events
		var cut: int = -1
		for i in range(evs.size()):
			if str(evs[i].get("k", "")) in ["header", "headline"]:
				cut = i
				break
		if cut > 0:
			_deferred_log_events = evs.slice(cut)
			if g.state in ["meeting", "nomination"]:
				# The meeting itself waits too: the stage takes it up when they leave.
				deferred_meeting = true
				_deferred_meeting_events = evs.slice(cut)
				_deferred_log_events = []
				_print(Game.render(evs.slice(0, cut)))
			else:
				out = Game.render(evs.slice(0, cut))
	# A reading that ended the phase: what follows the next phase's header waits in the log
	# until the last page is done, like a conversation that ran out of questions.
	var read_ran_out: bool = verb0 in READING_VERBS and previous_state != "talk" and [g.w.day, g.w.phase, g.state in ["meeting", "nomination"]] != phase_before \
		and not g.last_events.any(func(e): return e.get("k", "") == "error")
	# A reading that ran into the meeting (tavern gossip in the evening): the meeting waits too,
	# as after a conversation, so its header and first speaker don't reach the log while the
	# gossip is still on screen (Michael, Nov 29).
	if read_ran_out and g.state in ["meeting", "nomination"]:
		var mevs: Array = g.last_events
		for i in range(mevs.size()):
			if str(mevs[i].get("k", "")) in ["header", "headline"]:
				deferred_meeting = true
				_deferred_meeting_events = mevs.slice(i)
				_print(Game.render(mevs.slice(0, i)))
				break
	if read_ran_out and not g.state in ["meeting", "nomination"]:
		var revs: Array = g.last_events
		for i in range(revs.size()):
			if str(revs[i].get("k", "")) in ["header", "headline"]:
				if i > 0:
					_deferred_log_events = revs.slice(i)
					out = Game.render(revs.slice(0, i))
				break
	# What's said at the meeting reaches the log as the stage shows it (see _log_events).
	if not deferred_meeting and not _meeting_owns_log(previous_state):
		_print(out)
	if not deferred_meeting:
		_capture_meeting(previous_state)
	_capture_conversation(previous_state, cmd)
	_capture_scene_search(cmd)
	var released_now: bool = false
	if read_ran_out:
		if inspect_pages.is_empty():
			_release_deferred_meeting()
			_release_phase()   # nothing to read: the new phase shows at once
			released_now = true   # and its headlines and notes have had their pass (Codex, #369)
		else:
			_phase_held = true
	if not conversation_finished and not _phase_held and not released_now:
		_consume_headlines()
		_show_notes()
	if g.meeting_streaming() and not conversation_finished and inspect_pages.is_empty():
		_stream_meeting()
		return
	if g.state == "talk" and g.talk_with != null:
		_select_person(g.talk_with.id)
	_refresh_all()
	if case_view.visible and case_view.workshop != null:
		case_view.workshop.refresh()
## A command's log goes through the stage when the meeting is (or was) on.
func _meeting_owns_log(previous_state: String) -> bool:
	return previous_state in ["meeting", "nomination"] or g.state in ["meeting", "nomination"]
func _log_events(evs: Array) -> void:
	var text: String = Game.render(evs, true)
	if text != "":
		_print(text)
## Something is still being shown (a speaker, a vote count, a trace, the town still
## speaking): nothing moves on until it's done (Nov 7). The action pane offers Continue.
func _presenting() -> bool:
	if _cmd_busy:
		return true
	if g == null:
		return false
	return meeting_view.presenting() or g.meeting_streaming() or g.workshop_presenting or not inspect_pages.is_empty() or daily_guess_open
## What's said at the meeting comes forward on the courtroom stage (meeting plan M3a).
func _capture_meeting(previous_state: String) -> void:
	var was: bool = previous_state in ["meeting", "nomination"]
	if g.state in ["meeting", "nomination"] and not was:
		meeting_view.arrive()
	elif was and not g.state in ["meeting", "nomination"]:
		Sfx.cue(self, "staff")   # and closes it
	if was or g.state in ["meeting", "nomination"]:
		meeting_view.consume(g.last_events)
func _capture_conversation(previous_state: String, cmd: String) -> void:
	if g.state == "talk" and g.talk_with != null:
		if previous_state != "talk" or conversation_view.person_id != g.talk_with.id:
			conversation_show_map = false
			conversation_view.begin(g.talk_with.id, g.talk_with.name)
			conversation_view.set_location(g.loc)
		conversation_view.consume(g.last_events)
	elif previous_state == "talk":
		# The talk's last answer ends the phase: what follows the next phase's header (an
		# approach, say) belongs to the new phase, not this conversation (playtest triage 1.8).
		var talk_events: Array = []
		for ev in g.last_events:
			if ev.get("k") == "header":
				break
			talk_events.append(ev)
		conversation_view.consume(talk_events)
		var verb = cmd.strip_edges().get_slice(" ", 0).to_lower()
		if not verb in ["bye", "leave", "done"]:
			conversation_finished = true
			conversation_show_map = false
## A search that turns up crime-scene traces shows them in the conversation view, the item
## where the portrait goes; the log keeps the same text. Any other command closes it.
func _capture_scene_search(cmd: String) -> void:
	inspect_pages.clear()
	inspect_index = 0
	var verb: String = cmd.strip_edges().get_slice(" ", 0).to_lower()
	if verb in ["gossip", "records", "register", "town_hall", "inspect"]:
		_capture_place_reading(verb)
		return
	if verb not in ["search", "s"]:
		return
	var prose: Array = []
	var cards: Array = []
	for e in g.last_events:
		if e.get("k", "") == "narration" and cards.is_empty():
			prose.append(str(e.get("text", "")))
		elif e.get("k", "") == "card":
			var c: Dictionary = g.board[int(e["n"]) - 1]
			if c.get("kind", "") == "trace":
				cards.append(c)
	# Each trace's narration comes just before the cards are minted, in the same order.
	prose = prose.slice(maxi(0, prose.size() - cards.size()))
	for i in range(cards.size()):
		var c: Dictionary = cards[i]
		var victim = g.w.by_id.get(str(c.get("victim", "")))
		var place: String = ("%s's cottage" % victim.name) if victim != null else "The crime scene"
		var title: String = place if cards.size() == 1 else "%s · trace %d of %d" % [place, i + 1, cards.size()]
		var text: String = prose[i] if i < prose.size() and prose[i] != "" else str(c.get("text", ""))
		inspect_pages.append({"title": title, "texture": TraceArt.icon(c, "large"), "text": text})
	# A regular's belonging, found at a social spot (Michael, Nov 28): its own page over the
	# place, paced like the other searches. No picture of the thing yet.
	var found: Dictionary = g.last_search_clue
	if inspect_pages.is_empty() and not found.is_empty() and not g.last_events.any(func(e): return e.get("k", "") == "error"):
		var where: String = g.w.loc_name(str(found.get("loc", ""))).trim_prefix("the ")
		inspect_pages.append({"title": "%s · left behind" % (where.substr(0, 1).to_upper() + where.substr(1)), "texture": null,
			"text": str(found.get("text", "")), "loc": str(found.get("loc", "")), "action": "Searching the place"})
	if not inspect_pages.is_empty():
		_show_inspect_page()
## Tavern gossip and Town Hall records come up in the conversation view over the building's
## interior, like a crime-scene trace: the building where the portrait goes, what you learned
## in the speech bubble. The log keeps the same text. Only the command's own narration, up to
## the next phase's header (gossip ends the evening), goes on the page.
func _capture_place_reading(verb: String) -> void:
	if g.last_events.any(func(e): return e.get("k", "") == "error"):
		return
	var text_parts: Array = []
	for e in g.last_events:
		var k: String = str(e.get("k", ""))
		if k in ["header", "headline"]:
			break
		if k == "narration" and str(e.get("text", "")).strip_edges() != "":
			text_parts.append(str(e.get("text", "")))
	if text_parts.is_empty():
		return
	var gossip: bool = verb == "gossip"
	var loc: String = "tavern" if gossip else "town_hall"
	var title: String = "The Drowned Lamb · evening gossip" if gossip else "The Town Hall · parish records"
	inspect_pages.append({"title": title, "texture": UITheme.tex("art/" + MapView.PAPER_ART.get(loc, ""), 0.5), "text": "\n".join(PackedStringArray(text_parts)),
		"loc": loc, "button": "Done"})
	_show_inspect_page()
func _show_inspect_page() -> void:
	var page: Dictionary = inspect_pages[inspect_index]
	conversation_view.set_location(str(page.get("loc", g.loc)))
	conversation_view.show_item(page.title, page.texture, page.text)
## The meeting a reading ran into, held until the reading's pages were read (Nov 29).
## Its headlines are queued by _release_phase, which follows.
func _release_deferred_meeting() -> void:
	if _deferred_meeting_events.is_empty() or conversation_finished:
		return
	var mevs: Array = _deferred_meeting_events
	_deferred_meeting_events = []
	if g.state in ["meeting", "nomination"]:
		meeting_view.arrive()
		meeting_view.consume(mevs)

## The held phase shows: its log, headlines and notes.
func _release_phase() -> void:
	_phase_held = false
	if not _deferred_log_events.is_empty():
		_log_events(_deferred_log_events)
		_deferred_log_events = []
	_consume_headlines()
	_show_notes()
func _inspect_next() -> void:
	inspect_index += 1
	if inspect_index >= inspect_pages.size():
		inspect_pages.clear()
		inspect_index = 0
		_release_deferred_meeting()
		if _phase_held:
			_release_phase()
		if tutorial != null:
			tutorial.after_reading_closed()
		# A search that ended the evening: the meeting waited for you to finish reading.
		if g.meeting_streaming() and not conversation_finished:
			_stream_meeting()
			return
	else:
		_show_inspect_page()
	_refresh_all()
func _leave_finished_conversation() -> void:
	conversation_finished = false
	if not _deferred_log_events.is_empty():
		_log_events(_deferred_log_events)
		_deferred_log_events = []
	if not _deferred_meeting_events.is_empty():
		var evs: Array = _deferred_meeting_events
		_deferred_meeting_events = []
		if g.state in ["meeting", "nomination"]:
			meeting_view.arrive()
			meeting_view.consume(evs)
	_consume_headlines()
	if g.meeting_streaming():
		_stream_meeting()
	else:
		_refresh_all()
## A shortcut that walks somewhere and acts there: no walk when the player is already there,
## since "go" to where you stand is refused and would stop the action (Codex on #715).
func go_then(loc: String, cmd: String) -> void:
	if g != null and str(g.loc) == loc:
		_run(cmd)
	else:
		_run_seq(["go " + loc, cmd])
## Several commands from one click (e.g. walk to someone, then talk to them).
func _run_seq(cmds: Array) -> void:
	if _cmd_busy:
		return
	if defer_deliberating:
		_run_seq_deferred(cmds)
		return
	for c in cmds:
		var before = g.state
		_run(c)
		if g.meeting_streaming() or g.state == "approach" or _presenting():
			break
		if g.state == "over" or (before == g.state and g.last_events.any(func(e): return e.get("k", "") == "error")):
			break

func _run_seq_deferred(cmds: Array) -> void:
	for c in cmds:
		if _cmd_busy or conversation_finished or _phase_held or pacing_open or daily_guess_open:
			break
		if _tutorial_refuses(c):
			break
		var before = g.state
		_print("\n> " + c)
		if g.meeting_streaming() or g.workshop_presenting:
			_print(g.command(c))
			break
		_stop_stream()
		var phase_before: Array = [g.w.day, g.w.phase, g.state in ["meeting", "nomination"]]
		cast_list.prime()
		var show_now: bool = _should_show_deliberating(c)
		if show_now or (use_worker_thread and _is_deliberation_cmd(c)):
			await _run_deferred(c, before, phase_before, show_now)
		else:
			var t0: int = Time.get_ticks_msec()
			var res: String = g.command(c)
			if _is_deliberation_cmd(c):
				_record_deliberation_time(c, float(Time.get_ticks_msec() - t0) / 1000.0)
			await _after_run(c, before, phase_before, res)
		if g.meeting_streaming() or g.state == "approach" or _presenting():
			break
		if g.state == "over" or (before == g.state and g.last_events.any(func(e): return e.get("k", "") == "error")):
			break
## The meeting's testimony, one speaker at a time: the next speaker is worked out while the
## current one is on the stage, never more than one ahead, so the stage (and the log, which
## follows it) moves at the player's pace. Actions wait until the town has spoken.
const STREAM_GAP = 0.15   # seconds between speakers, at least (the work itself takes longer)

var _stage_clicked: bool = false   # a click on the speaker while the next one was being worked out: it counts once that's done

func _on_blocked_click(event: InputEvent) -> void:
	if _stream != null and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed \
			and meeting_view.stage.is_visible_in_tree() and meeting_view.stage.get_global_rect().has_point(event.global_position):
		_stage_clicked = true

var _stream: RefCounted = null   # the _stream_meeting running now. One that finds another here, or none, leaves everything alone.

func _stream_meeting() -> void:
	_stop_stream()
	var mine := RefCounted.new()
	_stream = mine
	_refresh_all()
	var game = g
	var stream_elapsed: float = 0.0
	var step_i: int = 0
	var total_est: int = maxi(1, g.w.living().size()) if g != null and g.w != null else 1
	while _stream == mine and game == g and g.meeting_streaming():
		await get_tree().process_frame
		if _stream != mine:
			return
		if game != g or not is_inside_tree():
			break
		if meeting_view.stage.waiting() > 0:
			if deliberating != null and deliberating.visible:
				deliberating.finish()
			if cmd_blocker != null:
				cmd_blocker.visible = false
			_cmd_busy = false
			continue
		var show_now: bool = defer_deliberating and (stream_elapsed >= DeliberatingOverlay.SHOW_DELAY or float(_est_deliberation_sec.get("stream", 0.0)) >= DeliberatingOverlay.SHOW_DELAY)
		var started: int = Time.get_ticks_msec()
		if show_now or (defer_deliberating and use_worker_thread):
			# On the worker from the first speaker, not once the town has proved slow: one long step froze the window (playtest 97629,
			# Day 5: 9 s). A quick one lets go of the screen at once.
			var ratio: float = clampf(float(step_i) / float(total_est), 0.0, 0.99)
			_stage_clicked = false
			await _run_with_overlay(func(): game.testimony_step(); return null, show_now, ratio, "", show_now, func(): return _stream == mine and game == g)
			if _stream != mine:
				return
			if game != g or not is_inside_tree():
				break
		else:
			g.testimony_step()
		var step_sec: float = float(Time.get_ticks_msec() - started) / 1000.0
		_record_deliberation_bucket("stream", step_sec)
		stream_elapsed += step_sec
		step_i += 1
		meeting_view.consume(g.last_events)
		_consume_headlines()
		meeting_view.refresh()
		Actions.refresh(self)   # Continue appears as soon as someone's on the stage
		if _stage_clicked:
			_stage_clicked = false
			meeting_view.stage.advance()
		var left: float = STREAM_GAP - step_sec
		if left > 0.0:
			await get_tree().create_timer(left).timeout
	if _stream != mine:
		return   # finished some other way, or replaced, while this slept
	_stop_stream()
	if game == g and is_inside_tree():
		_refresh_all()
		if case_view.visible and case_view.workshop != null:
			case_view.workshop.refresh()
## Lets go of the screen for the meeting being streamed, if there is one: its overlay, the input blocker and the busy flag.
func _stop_stream() -> void:
	if _stream == null:
		return
	_stream = null
	_join_worker()   # the speaker being worked out: a command stops the stream before it starts its own
	if deliberating != null:
		deliberating.finish()
	if cmd_blocker != null:
		cmd_blocker.visible = false
	_cmd_busy = false

## Finish a streamed meeting at once (tests and scripted clicks that can't wait).
func finish_streaming() -> void:
	_stop_stream()
	while g != null and g.meeting_streaming():
		g.testimony_step()
		meeting_view.consume(g.last_events)
		_consume_headlines()
	_refresh_all()
var _last_phase_key = ""
var _day_pick: String = ""   # the person you clicked this phase (the profile panel's default doesn't count)
var _loc_pick: String = ""   # a building picked on the zoomed block before committing to it (U4)

func _refresh_all() -> void:
	_archive_case()
	if first_case != null:
		first_case.check.call_deferred()   # once the screen has settled
	if _held_for_reveal():
		return
	if conversation_finished or _phase_held:
		# The talk's last answer (or a reading: the records, gossip, a scene's traces) has
		# already ended the phase in the game, but the screen holds the old one (the clock, the
		# map, the townsfolk and the cards) until the player leaves the conversation or finishes
		# reading (Michael, Nov 19). Nothing the player does can come between, so this changes
		# only when they see it.
		Actions.refresh(self)
		cast_list.freeze()
		map_stage.visible = true
		conversation_view.visible = true
		meeting_view.visible = false
		Sfx.set_loop(self, "crowd", false)
		input.editable = false
		return
	if pacing_open:
		# Hold the old phase's map, clock, actions and approaches while an execution or
		# night-kill cutscene is queued/playing (Michael, Nov 25). If the condemned's
		# last words are still on the courtroom stage, let the stage finish first.
		var last_words_now: bool = meeting_view != null and meeting_view.presenting()
		# The meeting is over by now: its crowd fades as the sequence begins (Codex on #1132).
		Sfx.set_loop(self, "crowd", false)
		if last_words_now:
			Actions.refresh(self)
			map_stage.visible = false
			meeting_view.visible = true
		else:
			for ch in actions.get_children():
				actions.remove_child(ch)
				ch.queue_free()
			cast_list.freeze()
			map_stage.visible = true
			conversation_view.visible = false
			meeting_view.visible = false
		input.editable = false
		_sync_map_lighting_defer()
		return
	cast_list.thaw()
	Actions.sync_approach(self, not inspect_pages.is_empty())
	if roles_pinned and roles_showing and _roles_signature != Roles.state_key(self):
		Roles.build(self, roles_content.get_parent() == roles_dock)
	# The map follows you: zoom to your block once you've moved; back out for a new phase.
	var key = "%d:%d:%s" % [g.w.day, g.w.phase, g.state if g.state in ["night", "meeting", "nomination", "over"] else "day"]
	if key != _last_phase_key:
		_last_phase_key = key
		map.zoom_to("")
		map.selected_block = ""
		_day_pick = ""
		_loc_pick = ""
	if g.state in ["day", "talk", "approach"] and g.moved:
		map.zoom_to(g.w.loc_block(g.loc))
	if meeting_view != null and meeting_view.counting():
		if not _side_after_count:
			_side_after_count = true
			after_count(func():
				_side_after_count = false
				_refresh_side()
				_cue_new_cards())
	else:
		_refresh_side()
	Actions.refresh(self)
	var meeting = g.state in ["meeting", "nomination"]
	if not meeting or (g.state == "nomination" and _last_state != "nomination") or (g.state == "meeting" and _last_state == "nomination") or meeting_view.presenting():
		meeting_show_map = false  # a vote starting (or being counted), or anyone speaking, brings the circle back
	_last_state = g.state
	var last_words: bool = not meeting and meeting_view.stage_busy()   # the gallows, after the meeting closes
	var reading: bool = not inspect_pages.is_empty()   # traces from the evening's search come before the meeting
	map_stage.visible = conversation_finished or reading or (not meeting and not last_words) or meeting_show_map
	conversation_view.visible = conversation_finished or (g.state == "talk" and not conversation_show_map) or reading or (g.state == "approach" and approach_stage != "")
	meeting_view.visible = (meeting or last_words) and not meeting_show_map and not conversation_finished and not reading
	# The gathered town murmurs, very quietly, while the meeting is on screen (Michael, Dec 20).
	Sfx.set_loop(self, "crowd", meeting and meeting_view.visible)
	input.editable = not conversation_finished and not _presenting()
	if meeting:
		meeting_view.refresh()
	else:
		meeting_view.finish()
	map.reduced_motion = reduced_motion
	_sync_map_lighting_defer()
	map.refresh()
	cast_list.refresh()
	cast_header.text = "Townsfolk · %d alive" % g.w.living().size()
	var night = g.state == "night"
	var phase_name: String = "Night" if night else ("Town meeting" if g.state in ["meeting", "nomination"] else C.PHASES[g.w.phase])
	day_label.text = "Day %d\n%s" % [g.w.day, phase_name]
	if case_view.visible:
		case_view.refresh()
	if not _side_after_count:
		_cue_new_cards()   # while a count runs, the pin comes with the sidebar, after it

## The town's sounds after a command (sfx catalog §4; Michael, Dec 20): footsteps on the ground of
## the block a walk arrives in, and rummaging when a search goes ahead. A walk-then-talk sequence
## runs each command through here too, so its walk is heard; a refused command plays nothing.
func _cue_town(cmd: String) -> void:
	if g.last_events.any(func(e): return str(e.get("k", "")) == "error"):
		return
	var verb: String = cmd.strip_edges().get_slice(" ", 0).to_lower()
	if verb == "go":
		Sfx.cue(self, str(Sfx.GROUND.get(g.w.loc_block(str(g.loc)), "walk_dirt")))
	elif verb in ["search", "s"]:
		Sfx.cue(self, "search")
	elif verb == "lookout":
		Sfx.cue(self, "lookout")   # the night's choices, like the ward's chalk (Michael, Dec 20)
	elif verb == "sleep":
		Sfx.cue(self, "sleep")

## A board card by its number, or {} (for the card tag in a conversation).
func card_by_number(n: int) -> Dictionary:
	if g == null:
		return {}
	for c in g.board:
		if int(c.get("n", -1)) == n:
			return c
	return {}
## A card pinned when new evidence lands on the board (sfx catalog §3; Michael, Dec 19): once
## for each refresh that brings new cards, however many, as the screen catches up. A new case
## starts the count afresh, so dealing one is silent.
var _cards_heard := -1
var _cards_game = null
func _cue_new_cards() -> void:
	var n: int = g.board.filter(func(c): return c.get("kind", "") != "deduction").size()
	if _cards_game != g:
		_cards_game = g
	elif n > _cards_heard:
		Sfx.cue(self, "pin")
	_cards_heard = n
## The Day/Phase plaque on every screen (Michael, Nov 27): top centre of the map (and of a
## conversation over it), the meeting circle's top-left corner, or beside the Case board's
## "Back to town".
func _process(_delta: float) -> void:
	if _cmd_busy:
		_place_deliberating()
		return
	_sync_travel_button()
	_place_nav_crumbs()
	_place_day_panel()   # after the breadcrumbs, which it keeps clear of
	_place_deliberating()

func _place_deliberating() -> void:
	if deliberating == null or not deliberating.visible or log_panel == null:
		return
	deliberating.size = deliberating.get_combined_minimum_size()
	var lr: Rect2 = log_panel.get_global_rect()
	deliberating.global_position = Vector2(
		round(lr.position.x + (lr.size.x - deliberating.size.x) * 0.5),
		maxf(8.0, round(lr.position.y - deliberating.size.y - 12.0)))

## Shown on a block's close-up while the player hasn't chosen where to spend the phase.
func _sync_travel_button() -> void:
	if _cmd_busy or travel_button == null:
		return
	var zb: String = map.zoom_block if map != null else ""
	var show: bool = g != null and g.state == "day" and not g.moved and zb != "" and C.BLOCKS.has(zb) \
		and map_stage.visible and not conversation_view.visible and not pacing_open and not conversation_finished \
		and (new_case_screen == null or not new_case_screen.visible) and not daily_guess_open
	travel_button.visible = show
	if gossip_button != null:
		gossip_button.visible = g != null and g.state == "day" and g.moved and g.w.loc_block(g.loc) == "square" and g.w.phase == C.EVENING \
			and map_stage.visible and not conversation_view.visible and not pacing_open and not conversation_finished \
			and (new_case_screen == null or not new_case_screen.visible) and not daily_guess_open
	# Beside the gossip button, in the Travel button's slot: the Town Hall records, once
	# committed to the Square in the morning/afternoon. Greyed out at 0/3, never hidden,
	# so the budget stays visible (Michael, Dec 1).
	if town_hall_button != null:
		var th_show: bool = g != null and g.state == "day" and g.moved and g.w.loc_block(g.loc) == "square" and g.w.phase in [C.MORNING, C.AFTERNOON] \
			and map_stage.visible and not conversation_view.visible and not pacing_open and not conversation_finished \
			and (new_case_screen == null or not new_case_screen.visible) and not daily_guess_open
		town_hall_button.visible = th_show
		if th_show:
			var th_label: String = "Check the Town Hall Records (%d/%d)" % [g.w.town_hall_uses_left, Tuning.Setup.TOWN_HALL_USES_PER_CASE]
			if town_hall_button.text != th_label:
				town_hall_button.text = th_label
		# Greyed out once read today, as well as at 0/3 (Michael, Dec 7): the sim refuses a second
		# read the same day, and the tooltip says so in his approved words.
		town_hall_button.disabled = g == null or not g.w.town_hall_open_today()
		var shut: String = Actions.records_refusal(self) if town_hall_button.disabled and g != null else ""
		town_hall_button.tooltip_text = shut if shut != "" else TermDefs.control_tip("Check the Town Hall records")
	if show:
		var label: String = "Travel to %s" % C.block_name(zb)
		if travel_button.text != label:
			travel_button.text = label
		travel_button.set_meta("block", zb)
	_sync_shortcut(zb if show else "")

## The second step beside "Travel to <block>": what you'd do at the building picked there, or talking to the person picked there. Whichever was
## picked last: picking a person lets go of the building (_pick_person).
func _shortcut(zb: String) -> Dictionary:
	if zb != "" and _loc_pick != "" and g.w.loc_block(_loc_pick) == zb:
		return Actions.place_shortcut(self, _loc_pick)
	return Actions.person_shortcut(self, _day_pick, zb)

func _pick_person(id: String) -> void:
	_day_pick = id
	_loc_pick = ""

func _sync_shortcut(zb: String) -> void:
	var shortcut: Dictionary = _shortcut(zb)
	shortcut_step.visible = not shortcut.is_empty()
	if shortcut.is_empty():
		return
	if shortcut_button.text != shortcut["label"]:
		shortcut_button.text = shortcut["label"]
	# Greyed before its travel can run when the tutorial forbids it (Codex on #1215).
	var held: String = tutorial.button_block(shortcut["label"]) if tutorial != null and tutorial.active() else ""
	shortcut_button.disabled = held != "" or bool(shortcut.get("disabled", false))
	# Why it's greyed, or what it does; "Go to" is a visit to the block at that spot.
	var tip: String = held if held != "" else str(shortcut.get("tip", ""))
	if tip == "":
		tip = TermDefs.control_tip(shortcut["label"])
	shortcut_button.tooltip_text = tip if tip != "" else TermDefs.control_tip("Visit")

func _on_shortcut_pressed() -> void:
	if _cmd_busy or g == null:
		return
	var shortcut: Dictionary = _shortcut(map.zoom_block)
	if shortcut.is_empty() or shortcut.get("disabled", false):
		return
	if shortcut.has("talk"):
		var who: String = shortcut["talk"]
		preload("res://ui/talk_confirm.gd").request(self, g, who, func(): Actions.talk_to_person(self, who))
		return
	var cmds: Array = shortcut["cmds"]
	preload("res://ui/travel_confirm.gd").request(self, g, g.w.loc_block(_loc_pick), func(): _run_seq(cmds))

func _on_travel_pressed() -> void:
	if _cmd_busy or g == null or not travel_button.has_meta("block"):
		return
	var zb: String = str(travel_button.get_meta("block"))
	preload("res://ui/travel_confirm.gd").request(self, g, zb, func(): _run("go " + zb))

func _place_nav_crumbs() -> void:
	if _cmd_busy or nav_crumbs == null:
		return
	var blocked: bool = g == null or (new_case_screen != null and new_case_screen.visible) or (case_view != null and case_view.visible) \
		or pacing_open or conversation_finished or daily_guess_open
	if blocked:
		nav_crumbs.visible = false
		return
	nav_crumbs.refresh(self)
	if not nav_crumbs.visible:
		return
	nav_crumbs.size = nav_crumbs.get_combined_minimum_size()
	# Top-right everywhere (Michael, Nov 29: the meeting had them right, the map left). The
	# day plaque holds the meeting circle's top-left and the map's top centre.
	var r: Rect2 = meeting_view.get_global_rect() if meeting_view != null and meeting_view.visible else map_stage.get_global_rect()
	nav_crumbs.global_position = Vector2(r.end.x - nav_crumbs.size.x - 12.0, r.position.y + 8.0)

func _place_day_panel() -> void:
	if day_panel == null:
		return
	day_panel.visible = g != null and (new_case_screen == null or not new_case_screen.visible)
	if not day_panel.visible:
		return
	day_panel.size = day_panel.get_combined_minimum_size()
	if case_view != null and case_view.visible and case_view.back_button != null:
		# The board's title holds the top centre: sit beside "Back to town" instead.
		var b: Rect2 = case_view.back_button.get_global_rect()
		day_panel.global_position = Vector2(b.end.x + 12.0, round(b.get_center().y - day_panel.size.y / 2.0))
	elif meeting_view != null and meeting_view.visible:
		# The top seat of the circle holds the top centre: take the free top-left corner.
		var mr: Rect2 = meeting_view.get_global_rect()
		day_panel.global_position = _clear_of_crumbs(mr.position + Vector2(12.0, 8.0), mr)
	else:
		var r: Rect2 = map_stage.get_global_rect()
		day_panel.global_position = _clear_of_crumbs(Vector2(round(r.position.x + (r.size.x - day_panel.size.x) / 2.0), r.position.y + 8.0), r)

## Where the day plaque goes when its usual place at `pos` in the stage `r` would touch the
## breadcrumbs, as on a Steam Deck at 125% and 150%: further left on the same line, or below them
## when the line has no room for both (Michael, Dec 24: both read in full).
const CRUMBS_GAP = 8.0
func _clear_of_crumbs(pos: Vector2, r: Rect2) -> Vector2:
	if nav_crumbs == null or not nav_crumbs.visible:
		return pos
	var crumbs: Rect2 = nav_crumbs.get_global_rect()
	if pos.x + day_panel.size.x + CRUMBS_GAP <= crumbs.position.x:
		return pos
	var left: float = floorf(crumbs.position.x - CRUMBS_GAP - day_panel.size.x)
	if left >= r.position.x + 4.0:
		return Vector2(left, pos.y)
	return Vector2(pos.x, crumbs.end.y + CRUMBS_GAP)

## Hold the map's sunrise/sunset wave whenever a cutscene, meeting or non-approach
## conversation covers the map so the player sees the sweep when returning to town.
## NPC approaches let the lighting transition finish off-screen.
func _sync_map_lighting_defer() -> void:
	if map == null:
		return
	var in_approach: bool = g != null and g.state == "approach"
	var obscured: bool = pacing_open or not map_stage.visible or (conversation_view.visible and not in_approach)
	map.set_lighting_deferred(obscured)

## Show this person's profile in the sidebar and the case view.
func _side_person_id() -> String:
	return profile.current()
func _select_person(id: String) -> void:
	case_state.select_person(id)
	profile.show_person(id)
	case_view.show_profile(id)
	_refresh_profile()
func _on_town_person_clicked(id: String) -> void:
	if _cmd_busy:
		return
	var selected: String = "" if cast_list.selected == id else id
	_pick_person(id)   # their profile stays up either way
	cast_list.selected = selected
	map.selected_npc = selected
	if selected != "":
		_select_person(selected)
	cast_list.refresh()
	map.reduced_motion = reduced_motion
	_sync_map_lighting_defer()
	map.refresh()
	if g.state == "night":
		_ward_target = selected
	if g.state in ["day", "night"]: Actions.refresh(self)
# ---------------------------------------------------------------- coloured log

func _print(s: String) -> void:
	log_text.append_to(out, s)
func _swatch(c: Color) -> ImageTexture:
	var img = Image.create(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(c)
	return ImageTexture.create_from_image(img)
# ---------------------------------------------------------------- map clicks

func _on_map_clicked(kind: String, id: String) -> void:
	if _cmd_busy or (_presenting() and kind != "npc"):
		return
	# By day, a block's buildings answer only once you've committed to that block;
	# before, a click on them looks closer at the block (Michael, Nov 29). People are
	# exempt: clicking an NPC on a zoomed-in block opens their profile, committed or
	# not (Michael, Dec 1) — profile viewing is free/read-only. Travelling goes
	# through "Travel to <block>" and its question.
	if g != null and g.state == "day" and kind in ["location", "scene", "home"]:
		var target_block: String = _clicked_block(kind, id)
		if target_block != "" and (not g.moved or target_block != g.w.loc_block(g.loc)):
			if not g.moved and C.BLOCKS.has(target_block) and map.zoom_block != target_block:
				map.zoom_to(target_block)
				Actions.refresh(self)
				map.refresh()
			elif not g.moved and map.zoom_block == target_block and kind in ["location", "scene"]:
				# On the block you're looking at, a building is picked before committing to the
				# block: the map's foot offers [Travel to the block] > [what you'd do there], the
				# second a shortcut (playtest 35941, U4).
				_loc_pick = id
				Actions.refresh(self)
			return
	if kind == "npc":
		_pick_person(id)
		_select_person(id)
		if g.state == "day": Actions.refresh(self)
		if g.state == "night":
			_ward_target = id
	match g.state:
		"day":
			var w = g.w
			match kind:
				"block", "back":
					Actions.refresh(self)
				"location", "scene":
					if not g.moved:
						_run("go " + id)
					elif id != g.loc and w.loc_block(id) == w.loc_block(g.loc):
						_run("go " + id)
					elif id != g.loc:
						_print("(You've already chosen where to spend this phase.)")
				"home":
					var hn = w.by_id[id]
					if not (hn.alive and hn.at_home()):
						_print("(Nobody's home at %s's just now. You can only call on someone who's in.)" % hn.name)
					elif not g.moved or w.loc_block("home_" + id) == w.loc_block(g.loc):
						_run("go " + id)
					else:
						_print("(%s is in, but you've already chosen where to spend this phase.)" % hn.name)

		"night":
			Actions.refresh(self)
	map.reduced_motion = reduced_motion
	_sync_map_lighting_defer()
	map.refresh()
## The block a map click on a person, place or house belongs to ("" if unknown).
func _clicked_block(kind: String, id: String) -> String:
	var w = g.w
	match kind:
		"npc":
			var n = w.by_id.get(id)
			return w.loc_block(n.loc) if n != null and str(n.loc) != "" else ""
		"home":
			return w.loc_block("home_" + id)
		_:
			return w.loc_block(id)

## Informational notes (never a confirmation): a short toast that fades on its own.
func _show_notes() -> void:
	for e in g.last_events:
		if e.get("k", "") != "note":
			continue
		var panel = PanelContainer.new()
		var lbl = Label.new()
		lbl.text = e.text
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.custom_minimum_size = Vector2(420, 0)
		panel.add_child(lbl)
		add_child(panel)
		panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
		panel.position.y -= 160
		get_tree().create_timer(6.0).timeout.connect(func():
			if is_instance_valid(panel):
				panel.queue_free())
# ---------------------------------------------------------------- side panels

## A daytime location sighting: anyone seen somewhere by day, people's own "I was at the
## mill" accounts included (Michael, Nov 19). Night sightings stay.
static func is_day_sighting(c: Dictionary) -> bool:
	if c.get("kind", "") != "sighting" or c.get("phase") == null:
		return false
	return int(c["phase"]) != C.NIGHT
## The "Show daytime sightings" box; toggling it updates the shared setting, then `refill`.
func _day_sightings_check(refill: Callable) -> CheckBox:
	var box = CheckBox.new()
	box.text = "Show daytime sightings"
	box.tooltip_text = "Sightings of people about town by day are hidden to keep the list short."
	box.button_pressed = show_day_sightings
	box.toggled.connect(func(on):
		show_day_sightings = on
		if side_sightings_check != null and side_sightings_check != box:
			side_sightings_check.set_pressed_no_signal(on)
		refill.call()
		if box != side_sightings_check:
			_refresh_side())
	return box
func _refresh_side() -> void:
	if _held_for_reveal():
		return
	if g == null or side_list == null:
		return
	side_list.reset()
	side_list.context_numbers = EvidenceContext.numbers(g)
	var cards: Array = g.filter_cards(side_filter.text)
	cards.reverse()
	if not show_day_sightings:
		cards = cards.filter(func(c): return not is_day_sighting(c))
	for c in cards.slice(0, 60):
		var col = null
		if c.get("hidden", false):
			col = Color(0.45, 0.45, 0.5)
		elif c["kind"] == "deduction":
			col = Color(0.95, 0.8, 0.45)
		else:
			col = CardList.tint_for(c)
		var dbg = g.debug_card_text(c) if g.debug_overlay else ""
		side_list.add("%s%s" % [CardList.line_for(c, g.w), ("\n      ⟨" + dbg + "⟩") if dbg != "" else ""], c["n"], c["text"], CardList.color_for(c, col))
	_refresh_profile()
func _refresh_profile() -> void:
	if g != null:
		profile.refresh()
func _on_input_key(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not history.is_empty():
		if ev.keycode == KEY_UP:
			hist_i = max(0, hist_i - 1)
			input.text = history[hist_i]
			input.caret_column = input.text.length()
		elif ev.keycode == KEY_DOWN:
			hist_i = min(history.size(), hist_i + 1)
			input.text = history[hist_i] if hist_i < history.size() else ""
			input.caret_column = input.text.length()
