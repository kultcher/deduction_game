## The main screen's layout (ui/main.gd): the title bar, the map and its views, the townsfolk,
## the profile, the action pane and log, the card sidebar, and the notes and script windows.
## Built once by main's _ready; `m` is the main control, which keeps every widget and the state.
extends RefCounted

const Sfx = preload("res://ui/sfx.gd")
const CaseView = preload("res://ui/case_view.gd")
const CardList = preload("res://ui/card_list.gd")
const MapView = preload("res://ui/map_view.gd")
const MeetingView = preload("res://ui/meeting_view.gd")
const UITheme = preload("res://ui/theme.gd")
const TermDefs = preload("res://ui/term_defs.gd")
const ScrollCue = preload("res://ui/scroll_cue.gd")
const NewCaseScreen = preload("res://ui/new_case_screen.gd")
const ProfilePanel = preload("res://ui/profile_panel.gd")
const CastList = preload("res://ui/cast_list.gd")
## The town profile column's floor once it scrolls: about a third of the full panel (BACKLOG
## "Larger UI scales", Michael, Dec 11).
const PROFILE_MIN_HEIGHT := 300
## What the log keeps above its own floor before the profile gives way to it: it leaves the
## profile whole at 100% on 1920x1080 (profile 721). 40 until Pirata One (Michael, Dec 19): its
## header title stands 2 px taller than Elementary Gothic Bookhand's, so 38 keeps the profile from
## scrolling, at a log of 199 (was 201).
const LOG_SPARE := 38
const FormattedTextLabel = preload("res://ui/formatted_text_label.gd")
const Toolkit = preload("res://ui/main_toolkit.gd")
const Roles = preload("res://ui/main_roles.gd")
const GameSettings = preload("res://ui/game_settings.gd")

static func build(m) -> void:
	preload("res://ui/column_menus.gd").watch(m)
	preload("res://ui/tooltip_wrap.gd").watch(m)
	var bg = ColorRect.new()
	bg.color = UITheme.color("bg")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_child(bg)

	m.mono = SystemFont.new()
	m.mono.font_names = PackedStringArray(["DejaVu Sans Mono", "Consolas", "Menlo", "monospace"])
	m.theme = UITheme.make(m.mono)

	var root = VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
	m.add_child(root)

	# Title bar: the title, the screens, and case controls.
	var top = HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	root.add_child(top)
	var title = Label.new()
	title.text = "No Saints at Sundown"   # mixed case suits the headline face (Michael, Nov 29)
	UITheme.set_headline(title, 26)   # Michael, Nov 29
	title.add_theme_color_override("font_color", UITheme.color("accent"))
	top.add_child(title)
	var left_spacer = Control.new()
	left_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(left_spacer)
	var town_tab = m._button(top, "Town", func(): pass)
	town_tab.name = "TownTab"
	town_tab.tooltip_text = TermDefs.TIPS.town_tab
	town_tab.toggle_mode = true
	town_tab.button_pressed = true
	# It marks where you are and stays pressed: the case board covers this bar, so the tab is only
	# ever clicked from the town, where a click used to unpress it and do nothing (Michael, Dec 20).
	town_tab.toggled.connect(func(_on: bool): town_tab.set_pressed_no_signal(true))
	m.case_board_button = m._button(top, "Case board", m._open_case_view)
	m.case_board_button.tooltip_text = TermDefs.TIPS.case_board
	m._button(top, Toolkit.TITLE, func(): Toolkit.toggle(m)).tooltip_text = TermDefs.TIPS.apparatus   # the player's own abilities (Michael, Dec 6)
	m._button(top, "Notes", m._toggle_notes)
	m._button(top, "Roles", func(): Roles.toggle(m)).tooltip_text = TermDefs.TIPS.roles
	m._button(top, "Help", m._show_help).tooltip_text = TermDefs.TIPS.help
	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	var lbl = Label.new()
	lbl.text = "Case"
	lbl.add_theme_color_override("font_color", UITheme.color("muted"))
	top.add_child(lbl)
	m.seed_box = SpinBox.new()
	m.seed_box.min_value = 1
	m.seed_box.max_value = 999999
	m.seed_box.value = NewCaseScreen.fresh_seed()
	top.add_child(m.seed_box)
	m.size_opt = OptionButton.new()
	m.size_opt.add_item("7 townsfolk")
	m.size_opt.set_item_metadata(0, 7)
	m.size_opt.add_item("10 townsfolk")
	m.size_opt.set_item_metadata(1, 10)
	m.size_opt.tooltip_text = "Town size for the next case: 7 (one minion) or 10 (two minions)."
	m.size_opt.visible = false
	top.add_child(m.size_opt)
	var more = MenuButton.new()
	more.text = "More ▾"
	more.flat = false
	var mp: PopupMenu = more.get_popup()
	# Ids are fixed per entry so reordering the menu never changes what an id does.
	# Reworked (Michael, Dec 20): the Case Workshop lives on the case board, reduced motion
	# in Settings, the tutorial on the Diabologue's contents page; the dev log was the same
	# files as "Save my case log"; the build is a footnote, not an entry.
	for it in [["New case…", m.MoreItem.NEW_CASE], ["Card list sidebar", m.MoreItem.SIDEBAR],
			[m.DailyGuess.MENU_ENTRY, m.MoreItem.SUSPICIONS], ["Diabologue", m.MoreItem.MANUAL],
			["Settings…", m.MoreItem.SETTINGS], ["Credits", m.MoreItem.CREDITS]]:   # Credits: release readiness (Dec 19)
		mp.add_item(it[0], it[1])
	# Saving the log and leaving sit apart from the everyday entries (Limner, Nov 28).
	mp.add_separator()
	mp.add_item("Save my case log", m.MoreItem.SAVE_LOG)
	mp.add_separator()
	mp.add_item(m.MAIN_MENU, m.MoreItem.MAIN_MENU)   # Michael, Dec 6
	mp.add_item(m.EXIT_GAME, m.MoreItem.EXIT)   # the last entry (Michael, Nov 22)
	# Settings, Credits and Exit Game stay bare (Michael, Dec 22).
	for tip in [[m.MoreItem.NEW_CASE, "more_new_case"], [m.MoreItem.SIDEBAR, "more_sidebar"],
			[m.MoreItem.SUSPICIONS, "more_suspicions"], [m.MoreItem.MANUAL, "more_manual"],
			[m.MoreItem.SAVE_LOG, "more_save_log"], [m.MoreItem.MAIN_MENU, "more_main_menu"]]:
		mp.set_item_tooltip(mp.get_item_index(tip[0]), TermDefs.TIPS[tip[1]])
	mp.set_meta("column_footnote", GameSettings.version_label())
	m.more_popup = mp
	mp.id_pressed.connect(func(i):
		m._on_more(i))
	m.tutorial_skip_button = Button.new()
	m.tutorial_skip_button.name = "TutorialSkip"
	m.tutorial_skip_button.text = preload("res://ui/tutorial_text.gd").SKIP_LABEL
	m.tutorial_skip_button.visible = false
	top.add_child(m.tutorial_skip_button)
	top.add_child(more)
	m.debug_check = CheckBox.new()
	m.debug_check.text = "Debug"
	m.debug_check.tooltip_text = "Show what NPCs privately make of each card and person (influence, credibility, suspicion). Turning it on mid-case leaves your identification unscored."
	m.debug_check.toggled.connect(func(on):
		m.g.set_debug_overlay(on)
		m.roll_button.visible = on
		if not on: m.roll_window.hide()
		m._refresh_all())
	top.add_child(m.debug_check)
	# Spoiler tools stay out of a release build (playtest release, Nov 29).
	m.debug_check.visible = not GameSettings.release_ui()
	m.roll_window = preload("res://ui/decision_window.gd").new()
	m.roll_window.theme = m.theme
	m.add_child(m.roll_window)
	m.roll_button = Button.new()
	m.roll_button.text = "Rolls"
	m.roll_button.tooltip_text = "Live NPC decisions: stats, sampled draws, thresholds and chance estimates"
	m.roll_button.visible = false
	m.roll_button.pressed.connect(func():
		if m.roll_window.visible:
			m.roll_window.hide()
		elif m.g.debug_overlay:
			m.roll_window._refresh()
			m.roll_window.popup_centered())
	top.add_child(m.roll_button)
	# No "Your private theory" line above the map (Michael, Dec 19): the profile and the
	# case board carry the guesses.

	# Top: the map, the townsfolk, the profile. Bottom: what you can do, beside the log.
	var body = VSplitContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(body)
	var upper = HBoxContainer.new()
	upper.size_flags_vertical = Control.SIZE_EXPAND_FILL
	upper.size_flags_stretch_ratio = 1.25
	upper.add_theme_constant_override("separation", 10)
	body.add_child(upper)
	m.map_stage = Control.new()
	m.map_stage.custom_minimum_size = Vector2(500, 300)
	m.map_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.map_stage.clip_contents = true
	upper.add_child(m.map_stage)
	m.map = MapView.new()
	m.map.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.map.clicked.connect(m._on_map_clicked)
	m.map_stage.add_child(m.map)
	m.conversation_view = preload("res://ui/day_conversation_view.gd").new()
	m.conversation_view.visible = false
	m.map_stage.add_child(m.conversation_view)
	m.conversation_view.speech.manual_requested.connect(m.open_field_manual)
	m.conversation_view.card_info = m.card_by_number   # for the card a line files (Michael, Dec 20)
	m.conversation_view.case_script = func(): return m.g.w.case_script if m.g != null and m.g.w != null else null
	m.log_text.card_info = m.card_by_number   # the role hint's caption in the log (U3)
	m.log_text.case_script = m.conversation_view.case_script
	m.conversation_view.file_target = func(): return m.case_board_button   # where a filed card flies (Michael, Dec 20)
	m.travel_button = Button.new()
	m.travel_button.name = "TravelButton"
	m.travel_button.tooltip_text = TermDefs.TIPS.travel
	m.travel_button.visible = false
	m.travel_button.add_theme_font_size_override("font_size", 19)
	m.travel_button.pressed.connect(m._on_travel_pressed)
	# [Travel to the block] › [what you'd do at the building picked on it], at the map's foot
	# (playtest 35941, U4; Michael, Dec 22: on the map, not in the actions column). The second
	# step wraps above the map's edge when the map is narrow.
	m.travel_row = HFlowContainer.new()
	m.travel_row.name = "TravelRow"
	m.travel_row.alignment = FlowContainer.ALIGNMENT_CENTER
	m.travel_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.travel_row.add_theme_constant_override("h_separation", 8)
	m.travel_row.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	m.travel_row.grow_vertical = Control.GROW_DIRECTION_BEGIN
	m.travel_row.offset_left = 8
	m.travel_row.offset_right = -8
	m.travel_row.offset_top = -14
	m.travel_row.offset_bottom = -14
	m.travel_row.add_child(m.travel_button)
	m.shortcut_step = HBoxContainer.new()
	m.shortcut_step.name = "ShortcutStep"
	m.shortcut_step.visible = false
	m.shortcut_step.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.shortcut_step.add_theme_constant_override("separation", 8)
	m.travel_row.add_child(m.shortcut_step)
	var step_mark := Label.new()
	step_mark.text = "›"
	step_mark.add_theme_font_size_override("font_size", 26)
	step_mark.add_theme_color_override("font_color", UITheme.color("accent"))
	step_mark.add_theme_color_override("font_outline_color", UITheme.color("bg"))
	step_mark.add_theme_constant_override("outline_size", 8)
	m.shortcut_step.add_child(step_mark)
	m.shortcut_button = Button.new()
	m.shortcut_button.name = "ShortcutButton"
	m.shortcut_button.add_theme_font_size_override("font_size", 19)
	m.shortcut_button.pressed.connect(m._on_shortcut_pressed)
	m.shortcut_step.add_child(m.shortcut_button)
	# Once committed to the Square in the evening: straight to the tavern's gossip, in
	# the Travel button's place (Michael, Nov 29; Square-committed, Dec 1).
	m.gossip_button = Button.new()
	m.gossip_button.name = "GossipButton"
	m.gossip_button.text = "Listen to the gossip"
	m.gossip_button.tooltip_text = TermDefs.control_tip(m.gossip_button.text)
	m.gossip_button.visible = false
	m.gossip_button.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	m.gossip_button.grow_horizontal = Control.GROW_DIRECTION_BOTH
	m.gossip_button.grow_vertical = Control.GROW_DIRECTION_BEGIN
	m.gossip_button.offset_top = -14
	m.gossip_button.offset_bottom = -14
	m.gossip_button.add_theme_font_size_override("font_size", 19)
	m.gossip_button.pressed.connect(func(): m.go_then("tavern", "gossip"))
	# The same slot, morning/afternoon: the Town Hall records (Michael, Dec 1). The two
	# never show in the same phase, so they share the Travel button's place.
	m.town_hall_button = Button.new()
	m.town_hall_button.name = "TownHallButton"
	m.town_hall_button.text = "Check the Town Hall Records"   # with the uses left once it shows (main.gd)
	m.town_hall_button.visible = false
	m.town_hall_button.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	m.town_hall_button.grow_horizontal = Control.GROW_DIRECTION_BOTH
	m.town_hall_button.grow_vertical = Control.GROW_DIRECTION_BEGIN
	m.town_hall_button.offset_top = -14
	m.town_hall_button.offset_bottom = -14
	m.town_hall_button.add_theme_font_size_override("font_size", 19)
	m.town_hall_button.pressed.connect(func(): m.go_then("town_hall", "records"))
	m.map_stage.add_child(m.travel_row)
	m.map_stage.add_child(m.gossip_button)
	m.map_stage.add_child(m.town_hall_button)
	# While the town meets, the meeting circle takes the map's place.
	m.meeting_view = MeetingView.new()
	m.meeting_view.custom_minimum_size = Vector2(500, 300)
	m.meeting_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.meeting_view.visible = false
	m.meeting_view.person_clicked.connect(func(id): m._select_person(id))
	# The log follows the stage, speaker by speaker; once nothing is left to show (last words
	# included), the actions come back.
	m.meeting_view.stage.logged.connect(m._log_events)
	m.meeting_view.settled.connect(func(): if m.g != null: m._refresh_all())
	upper.add_child(m.meeting_view)
	m.meeting_view.stage.speech.manual_requested.connect(m.open_field_manual)
	m.meeting_view.stage.card_info = m.card_by_number   # for the caption under a reading
	m.meeting_view.stage.case_script = func(): return m.g.w.case_script
	var castbox = VBoxContainer.new()
	castbox.custom_minimum_size = Vector2(330, 0)
	upper.add_child(castbox)
	var ch = Label.new()
	m.cast_header = ch
	ch.text = "Townsfolk"
	ch.add_theme_font_size_override("font_size", 18)
	ch.add_theme_color_override("font_color", UITheme.color("accent"))
	castbox.add_child(ch)
	var csc = ScrollContainer.new()
	csc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	csc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	castbox.add_child(csc)
	m.cast_list = CastList.new()
	m.cast_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.cast_list.person_clicked.connect(m._on_town_person_clicked)
	csc.add_child(m.cast_list)
	m.profile = ProfilePanel.new(true)
	m.profile.build()
	m.profile.manual_requested.connect(m.open_field_manual)
	# Full-size from the first paint: the filled panel measures 580x721 (guesses grid
	# wide, header + tabs + 140px page tall — same for every NPC, measured headless),
	# so the empty "Choose someone" state reserves that footprint instead of one
	# dropdown row, and clicking a person doesn't shove the map over (Michael, Dec 1).
	# _hold_panel_size() in profile_panel.gd keeps it held (and grows it) from there.
	# With Pirata One's name two steps smaller (Michael, Dec 19) it measures 720; 721 is kept.
	m.profile.custom_minimum_size = Vector2(580, 721)
	m.profile.person_changed.connect(func(id):
		m.case_view.show_profile(id)
		# Choosing from the name list counts as a pick, so the person action (Find, then
		# Talk; Michael, Dec 20) follows the profile at once (Codex on #1137).
		m._day_pick = id
		if m.g != null and m.g.state == "day":
			m.Actions.refresh(m))
	m.profile.changed.connect(func(): m.cast_list.refresh())
	m.profile.card_clicked.connect(func(n):
		m._open_case_view()
		m.case_view.reveal(n)
		m.case_state.select_card(n)
		m.case_view.board.fit_selection())
	m.profile.card_context_requested.connect(func(n, at): m.case_view.show_card_menu(n, at))
	m.profile.profile_workshop_requested.connect(func(pid: String, facet: String):
		m._open_case_view()
		m.case_view.open_workshop_profile(pid, facet))
	# The profile scrolls rather than holding the screen's height, so larger UI scales fit
	# a shorter logical screen (Michael, Dec 11; BACKLOG "Larger UI scales"). The panel
	# keeps its held 580x721 footprint inside; only the column can be shorter than it.
	var pscroll = ScrollContainer.new()
	pscroll.name = "ProfileScroll"
	pscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pscroll.custom_minimum_size = Vector2(0, PROFILE_MIN_HEIGHT)
	m.profile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.profile.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pscroll.add_child(m.profile)
	upper.add_child(pscroll)
	var fit := func(): _fit_profile(root, upper, pscroll, m.profile)
	root.resized.connect(fit)
	# A pinned script panel that no longer fits (the UI scale went up) moves to its window.
	root.resized.connect(func():
		if m.roles_showing and m.roles_dock.visible and not Roles.dock_fits(m):
			Roles.open(m))
	m.profile.minimum_size_changed.connect(fit)
	m.roles_dock = PanelContainer.new()
	m.roles_dock.custom_minimum_size.x = 360
	m.roles_dock.add_theme_stylebox_override("panel", UITheme.panel("paper"))
	m.roles_dock.hide()
	upper.add_child(m.roles_dock)

	var lower = HBoxContainer.new()
	lower.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lower.add_theme_constant_override("separation", 10)
	body.add_child(lower)
	var right = VBoxContainer.new()
	right.custom_minimum_size = Vector2(380, 0)
	right.add_theme_constant_override("separation", 6)
	lower.add_child(right)
	m.action_title = Label.new()
	m.action_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	m.action_title.add_theme_font_size_override("font_size", 19)
	m.action_title.add_theme_color_override("font_color", UITheme.color("accent"))
	right.add_child(m.action_title)
	var asc = ScrollContainer.new()
	asc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	asc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(asc)
	m.actions = VBoxContainer.new()
	m.actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	asc.add_child(m.actions)
	var logbox = VBoxContainer.new()
	logbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lower.add_child(logbox)
	var logpanel = PanelContainer.new()
	logpanel.add_theme_stylebox_override("panel", UITheme.panel("inset"))
	logpanel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	logbox.add_child(logpanel)
	m.log_panel = logpanel
	m.out = FormattedTextLabel.new()
	m.out.card_link_tip = TermDefs.TIPS.log_card_link
	m.out.manual_requested.connect(m.open_field_manual)
	m.out.size_flags_vertical = Control.SIZE_EXPAND_FILL
	m.out.custom_minimum_size = Vector2(0, 160)
	m.out.scroll_following = true
	m.out.selection_enabled = true
	m.out.bbcode_enabled = true
	UITheme.rich_text_fonts(m.out, m.mono)
	m.out.hint_underlined = false
	m.out.add_theme_font_size_override("normal_font_size", 16)
	m.out.meta_clicked.connect(func(meta):
		var link = str(meta)
		if link.begins_with("card:"):
			m._open_case_view()
			m.case_view.reveal(int(link.substr(5)))
			m.case_state.select_card(int(link.substr(5)))
			m.case_view.board.fit_selection())
	logpanel.add_child(m.out)
	# "Scroll to bottom", once scrolled back about two pages (playtest 35941, U6).
	m.log_jump = preload("res://ui/log_jump.gd").attach(m.out)
	var bottom = HBoxContainer.new()
	logbox.add_child(bottom)
	m.input = LineEdit.new()
	m.input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.input.placeholder_text = "Or type a command (help lists them) and press Enter"
	m.input.add_theme_font_override("font", m.mono)
	m.input.text_submitted.connect(m._on_submit)
	m.input.gui_input.connect(m._on_input_key)
	bottom.add_child(m.input)
	m._button(bottom, "Send", func(): m._on_submit(m.input.text))
	# The raw command line is a dev tool: a release build plays from the buttons (Nov 29).
	if GameSettings.release_ui():
		bottom.visible = false

	# Optional card-list sidebar (More ▾).
	m.side = VBoxContainer.new()
	m.side.custom_minimum_size = Vector2(320, 0)
	m.side.visible = true
	lower.add_child(m.side)
	var st = Label.new()
	st.text = "Case board (newest first)"
	m.side.add_child(st)
	m.side_filter = LineEdit.new()
	m.side_filter.placeholder_text = "Search by keyword..."   # Michael, Dec 20
	m.side_filter.text_changed.connect(func(_t): m._refresh_side())
	m.side.add_child(m.side_filter)
	m.side_sightings_check = m._day_sightings_check(func(): m._refresh_side())
	m.side.add_child(m.side_sightings_check)
	m.side_list = CardList.new()
	m.side_list.select_mode = Tree.SELECT_ROW
	m.side_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	m.side_list.readable(15)
	m.side_list.card_activated.connect(m._on_side_activated)
	m.side_list.card_context_requested.connect(func(n, at): m.case_view.show_card_menu(n, at))
	m.side.add_child(m.side_list)
	var hint = Label.new()
	hint.text = "Double-click a card to add its number to your command."
	hint.add_theme_font_size_override("font_size", 14)
	m.side.add_child(hint)
	m._button(m.side, "Open case board", m._open_case_view)

	# Case notes and the roles list: movable windows, reachable from both screens.
	var nwin = make_window(m, "Case notes", Vector2i(560, 480))
	m.notes_win = nwin[0]
	var nv: VBoxContainer = nwin[1]
	var nh = Label.new()
	nh.text = "Your notes on the case (saved as you type)"
	nh.add_theme_color_override("font_color", UITheme.color("ink"))
	nv.add_child(nh)
	m.notes_edit = TextEdit.new()
	m.notes_edit.size_flags_vertical = Control.SIZE_EXPAND_FILL
	m.notes_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	m.notes_edit.text_changed.connect(m._on_notes_changed)
	nv.add_child(m.notes_edit)
	var rwin = make_window(m, "The script: what may be in play", Vector2i(1160, 960), [22, 4, 18, 12])
	m.roles_win = rwin[0]
	m.roles_window_box = rwin[1]
	m.roles_content = VBoxContainer.new()
	m.roles_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	m.roles_window_box.add_child(m.roles_content)
	var role_controls = HBoxContainer.new()
	m.roles_content.add_child(role_controls)
	m.roles_pin = CheckBox.new()
	m.roles_pin.text = "Pin as side panel"
	for colour in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		m.roles_pin.add_theme_color_override(colour, UITheme.color("ink"))
	m.roles_pin.tooltip_text = "Keep Roles beside the town profile for this session. From the case board, Roles still opens as a window."
	m.roles_pin.toggled.connect(func(on): Roles.set_pinned(m, on))
	role_controls.add_child(m.roles_pin)
	m._button(role_controls, "Hide", func(): Roles.hide(m))
	m.roles_win.close_requested.connect(func(): Roles.hide(m))
	var rsc = ScrollContainer.new()
	rsc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	m.roles_content.add_child(rsc)
	m.roles_box = VBoxContainer.new()
	m.roles_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.roles_box.add_theme_constant_override("separation", 8)
	rsc.add_child(m.roles_box)
	m.roles_scroll_cue = ScrollCue.wrap(rsc)   # more above or below (Michael, Nov 29)

	m.popup = PopupPanel.new()
	Sfx.mark_children(m.popup, "choose")   # picking from a menu (sfx catalog §2; Michael, Dec 19)
	m.popup.add_theme_stylebox_override("panel", UITheme.panel("popup"))
	m.add_child(m.popup)

	m.case_view = CaseView.new()
	m.case_view.state = m.case_state
	m.case_state.selection_changed.connect(func():
		if m.case_state.selected_person != "" and m._side_person_id() != m.case_state.selected_person:
			m._select_person(m.case_state.selected_person))
	m.case_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.case_view.visible = false
	m.add_child(m.case_view)
	m.case_view.workshop_execute = m._run_workshop
	m.case_view.solver_busy = m.solver_busy
	m.case_view.manual_requested.connect(m.open_field_manual)
	m.case_view.build(m.mono)
	m.case_view.changed.connect(m._refresh_side)

	m.day_panel = PanelContainer.new()
	m.day_panel.name = "DayPhasePanel"
	m.day_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.day_panel.custom_minimum_size = Vector2(124, 0)
	m.day_panel.add_theme_stylebox_override("panel", UITheme.flat(UITheme.color("paper"), UITheme.color("border"), 2, 10, 6))
	m.day_label = Label.new()
	m.day_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.day_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	m.day_label.add_theme_font_size_override("font_size", 16)
	m.day_label.add_theme_constant_override("line_spacing", 1)
	m.day_label.add_theme_color_override("font_color", UITheme.color("ink"))
	m.day_panel.add_child(m.day_label)
	# On every screen (Michael, Nov 27): above the map, the meeting, a conversation and the
	# Case board, placed each frame at the top centre of whichever is showing (main.gd).
	m.add_child(m.day_panel)
	# Where you are and where you can step back to (Michael, Nov 28): placed each frame in the
	# stage's top corner opposite the day plaque (main.gd).
	m.nav_crumbs = preload("res://ui/nav_crumbs.gd").new()
	m.add_child(m.nav_crumbs)
	m.cmd_blocker = Control.new()
	m.cmd_blocker.name = "CommandInputBlocker"
	m.cmd_blocker.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.cmd_blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	m.cmd_blocker.visible = false
	m.cmd_blocker.gui_input.connect(m._on_blocked_click)
	m.add_child(m.cmd_blocker)
	m.deliberating = preload("res://ui/deliberating_overlay.gd").new()
	m.add_child(m.deliberating)
	m.map.show_back_sign = false   # the Town crumb takes its place
	m.case_view.notes_requested.connect(m._toggle_notes)
	m.case_view.roles_requested.connect(func(): Roles.toggle(m))
	m.case_view.visibility_changed.connect(func():
		if not m.case_view.visible and m.roles_pinned and m.roles_showing:
			Roles.open(m))
	m.case_view.workshop_requested.connect(m._open_live_workshop)

	var headline_layer = CanvasLayer.new()
	headline_layer.layer = 30
	m.add_child(headline_layer)
	m.headlines = preload("res://ui/headline_overlay.gd").new()
	# Headlines centre on the main view: the map, or the meeting circle when it holds the stage
	# (playtest 35941, U9: the meeting's announcements were centred on the whole screen).
	m.headlines.center_rect_provider = func():
		if m.case_view.visible:
			return Rect2()
		if m.map_stage.visible and m.map_stage.is_visible_in_tree():
			return m.map_stage.get_global_rect()
		if m.meeting_view.visible and m.meeting_view.is_visible_in_tree():
			return m.meeting_view.get_global_rect()
		return Rect2()
	# The clouds only over an uncovered map (Michael, Dec 20, from his playtest): never over an NPC
	# approaching, a conversation, the case board, a cutscene or the suspicions window.
	m.headlines.clouds_allowed = func():
		return m.map_stage.visible and m.map_stage.is_visible_in_tree() and not m.case_view.visible \
			and not m.conversation_view.visible and not m.pacing_open and not m.daily_guess_open \
			and (m.g == null or m.g.state != "approach") \
			and (m.new_case_screen == null or not m.new_case_screen.visible)
	headline_layer.add_child(m.headlines)
	m.headlines.reduced_motion = m.reduced_motion
	m.new_case_screen = NewCaseScreen.new()
	m.new_case_screen.hide()
	m.first_case = preload("res://ui/first_case.gd").new(m)
	m.add_child(m.first_case)
	m.new_case_screen.before_start = m.first_case.offer_tutorial
	m.new_case_screen.start_requested.connect(m._on_new_case_start)
	m.new_case_screen.manual_requested.connect(m.open_field_manual)
	m.add_child(m.new_case_screen)
	m.new_case_screen.cancelled.connect(func():
		if m.g == null or m.new_case_screen.opened_from_title:
			m.title_screen.open())
	m.title_screen = preload("res://ui/title_screen.gd").new()
	m.title_screen.hide()
	m.title_screen.new_case_requested.connect(func():
		m.title_screen.hide()
		# A fresh seed after a case, as New case in play gives, so the title doesn't deal the
		# same case again (Codex on #809).
		m.new_case_screen.case_seed = m._next_case_seed()
		m.new_case_screen.open(false, m.debug_check.button_pressed, true))
	m.title_screen.settings_requested.connect(m._open_settings)
	m.title_screen.credits_requested.connect(m.open_credits)
	m.title_screen.archive_requested.connect(m.open_archive)
	m.title_screen.how_to_play_requested.connect(func(): m.open_field_manual())
	m.title_screen.tutorial_requested.connect(func():
		m.title_screen.hide()
		m.start_tutorial())
	m.title_screen.quit_requested.connect(m._request_quit)
	m.add_child(m.title_screen)
	# Headless runs (tests, tools) and --quick-start skip the title and deal a Default case.
	if DisplayServer.get_name() == "headless" or "--quick-start" in OS.get_cmdline_user_args():
		m._new_case()
	else:
		m.title_screen.open()

## A movable window on framed paper. Returns [window, content vbox].
## `inset` pads the content further in from the frame's corner leaves (left, top, right,
## bottom), for content that runs to the edges (the script's icons; Michael, Nov 19).
static func make_window(m, title: String, sz: Vector2i, inset: Array = []) -> Array:
	var win = Window.new()
	win.title = title
	win.size = sz
	win.set_meta("design_size", sz)   # popup_fitted() shrinks from this, and grows back to it
	win.visible = false
	win.close_requested.connect(func(): win.hide())
	var panel = PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.add_theme_stylebox_override("panel", UITheme.panel("paper"))
	win.add_child(panel)
	var v = VBoxContainer.new()
	if inset.size() == 4:
		var pad = MarginContainer.new()
		for i in 4:
			pad.add_theme_constant_override(["margin_left", "margin_top", "margin_right", "margin_bottom"][i], int(inset[i]))
		panel.add_child(pad)
		pad.add_child(v)
	else:
		panel.add_child(v)
	m.add_child(win)
	return [win, v]

## The profile column is as tall as the full panel when the screen has room, so the default
## layout doesn't scroll; on a shorter logical screen (a larger UI scale) it gives way down to
## PROFILE_MIN_HEIGHT and scrolls, leaving the log LOG_SPARE above its floor (Michael, Dec 11).
static func _fit_profile(root: Control, upper: Control, pscroll: ScrollContainer, profile: Control) -> void:
	var others: float = root.get_combined_minimum_size().y - upper.get_combined_minimum_size().y
	var room: float = root.size.y - others - LOG_SPARE
	var want: float = clampf(room, PROFILE_MIN_HEIGHT, maxf(PROFILE_MIN_HEIGHT, profile.get_combined_minimum_size().y))
	if not is_equal_approx(pscroll.custom_minimum_size.y, want):
		pscroll.custom_minimum_size.y = want

## Shows a make_window() window centred, shrunk to fit the logical screen when a larger UI
## scale leaves less room than its designed size (the script window is 1160x960; Michael, Dec 11).
static func popup_fitted(win: Window) -> void:
	var sz: Vector2i = win.get_meta("design_size", win.size)
	var room: Vector2 = win.get_parent().get_viewport().get_visible_rect().size
	var title_h: int = win.get_theme_constant("title_height")
	win.size = Vector2i(mini(sz.x, int(room.x) - 32), mini(sz.y, int(room.y) - 32 - title_h))
	win.popup_centered()
