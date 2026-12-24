## Live editor reuses canvas interactions and supported reading answer controls.
## No fixture jury, hidden roles, or fixture movement weights enter this screen.
extends "res://ui/case_workshop_canvas.gd"
signal filed
signal cards_dropped(numbers: Array)
signal contents_changed
signal trace_solver_requested(selected_by_night: Dictionary)
signal location_solver_requested(question: Dictionary)
signal circumstantial_requested(person: String, toward: String, card_ids: Array)
signal fullscreen_toggled
const GameSettings = preload("res://ui/game_settings.gd")
const Fields = preload("res://ui/live_workshop_fields.gd")
const UITheme = preload("res://ui/theme.gd")
const TermDefs = preload("res://ui/term_defs.gd")
const Live = preload("res://game/workshop_canvas.gd")
const WorkshopUndo = preload("res://ui/workshop_undo.gd")
const WorkshopSolver = preload("res://workshop/solver.gd")
var g
var case_world
var support_label: Label
var context_label: Label
var result_output: RichTextLabel
var debug_menu: MenuButton
var filed_row: HFlowContainer
var undo_button: Button
var _undo: Dictionary = {}
var fullscreen_btn: Button
var top_row: HFlowContainer      # the title, and what adds things to the case (Michael, Dec 22)
var bottom_row: HFlowContainer   # clear, undo and the view buttons, along the bottom
var solver_menu: MenuButton
var clear_button: Button
var note: PanelContainer         # why something was refused, or what was filed, over the cards
var _note_fade: Tween
var _initial_fit_running := false   # a first-open fit is already waiting (Dec 7)
var _numbers_key = []
var _numbers: Array = []
var field_menu: PopupMenu
var _field_target: Dictionary = {}     # {id, field, values}
var juror_timer: Timer
var bg_menu: PopupMenu
var bg_from: PopupMenu
var bg_about: PopupMenu
var bg_votes: PopupMenu
var _bg_people: Array = []
var _last_juror: Dictionary = {}   # premise id -> {cards, lr}: to say why adding a card weakened it
enum DebugItem { PREVIEW, SUPPORT, WITHDRAW, WHY, WHY_RECORD, WHY_SHOW }
var files: Dictionary = {}

## The answers each filed case was filed with, by case number (as a string), so a new case
## can name the answers it carries over from an earlier one.
var filed_answers: Dictionary = {}

## Each premise has its own File button, drawn on its card (Michael, Dec 22). While this isn't "",
## they're all locked, and it says why (the tutorial).
var file_lock: String = ""
const FILE_NEEDS_CASE = "Choose who and what you're arguing first."   # approved by Michael, Dec 22
enum SolverItem { CIRCUMSTANTIAL, TRACE, WHEREABOUTS }

## The claim menu (premises pass step 2): one entry per question the solver asks. "Is
## Marked" was "holds a secret" with Marked (its own premise again in the burdens prototype); "bluffing" and "told the truth" were "evil" and
## "good"; "lied", "misled" and "unreliable" are explanations on a reading (the reading
## modifiers), not premises. Filed cases with the old types still evaluate.
## "turned" (the Revenant's curse turned this person) is offered in the type menu only once
## a curse has been announced (Michael, Nov 19), or on a premise that already holds it; the
## refusal (LiveAssessment.conclusion_issues) stays for saved cases. This full list stays
## as it is for the older off-screen picker, which selects by index.
## "marked" is appended (burdens prototype): with Marked a known burden, "holds a secret" is
## only for the hidden one, so "is Marked" is its own premise; at the end, so indices hold.
## A premise in OFF_MENU isn't offered (Michael, Dec 23): "is not the Demon" and "has readings that
## don't fit together"; and "carries a hidden burden" and "is Marked", which "holds a Burden" replaces. A premise already holding one keeps it in its menu, and old cases still evaluate.
const LIVE_TYPES = ["evil", "suspicious", "good", "demon", "notdemon", "secret_mod", "inconsistent", "turned", "marked", "holds"]

const OFF_MENU = ["notdemon", "inconsistent", "secret_mod", "marked"]

## Premises whose truth can change with the Revenant's curse, so only these get a "When" field
## (playtest triage 1.6). The Demon can't change hands through the curse.
const EPOCH_TYPES = ["evil", "suspicious", "good"]
const LIVE_TYPE_NAMES = ["is evil", "is suspicious", "is good", "is the Demon", "is not the Demon", "carries a hidden burden", "has readings that don't fit together", "was turned by the Revenant's curse", "is Marked", "holds a Burden"]

## Why their readings don't fit together (premises step 3), and what each blames.
## What a claim asks of the town, beside each in the premise picker (triage 5.6, Michael
## Nov 13: "suspicious" is a pressure tool; there's no "one of these two").
const PREMISE_TYPE_HINTS = {
	"turned": "Argue the curse turned them: good before it, evil while it held, good again once it lifted.",
	"evil": "Argue they're on the Demon's side. A firm claim: it counts in full if the town buys it, and can carry a vote.",
	"suspicious": "Put pressure on someone without necessarily getting them hanged. It counts for half, but leans on them to explain themselves. You pick the direction and drive it: the town won't sort out \"one of these two\" for you.",
	"good": "Argue they're on the town's side: clear them.",
	"demon": "Argue they're the Demon itself.",
	"holds": "Argue they hold one of this town's burdens. Your evidence carries it, and it tells against anyone else who claims one.",
	"marked": "Argue they carry the mark: good, but read as evil by gifts. Cite their claim and the reading it explains.",
}
const INCONSISTENT_CAUSES = ["any", "lying", "impaired", "delusional"]
const INCONSISTENT_CAUSE_NAMES = {"any": "Any cause", "lying": "They lied (evil)", "impaired": preload("res://workshop/reading_challenges.gd").HONEST_LABEL, "delusional": "They're Delusional"}

func premise_types() -> Array:
	return LIVE_TYPES

func premise_names() -> Array:
	return LIVE_TYPE_NAMES

func _marked_answers() -> bool:
	return false

func _auto_claims() -> bool:
	return true

func _ready() -> void:
	_configure_subwindows()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = WorkshopSkin.make()
	theme.default_font_size = 17
	var background = ColorRect.new()
	background.color = WorkshopSkin.color("bg")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	var margin = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	add_child(margin)
	var page = VBoxContainer.new()
	margin.add_child(page)
	var title_row = HFlowContainer.new()
	title_row.add_theme_constant_override("h_separation", 10)
	page.add_child(title_row)
	top_row = title_row
	var title = _label(title_row, "Case Workshop", 28, "accent")
	UITheme.set_headline(title, 28)   # Michael, Nov 29
	_one_line(title)
	title.tooltip_text = "Build a case: add a premise, bring in cards from the board (double-click or drag them here), link them, answer their questions, then file and present it.\nDrag a card back out to the left, or right-click it, to remove it. Drafts are kept for this case only."
	title.mouse_filter = Control.MOUSE_FILTER_PASS
	# What adds things to the case shares the title's row, the rest runs along the bottom, and the
	# canvas has the whole width between (Michael, Dec 22). Both rows wrap when the drawer is narrow.
	var add_button = _button(title_row, "Add Premise", func(): Fields.add_premise(self))
	add_button.tooltip_text = "Adds a blank premise. Click its fields to choose who and what you're arguing."
	var add_profile_btn = _button(title_row, "Add Profile Info", _open_add_profile_menu)
	add_profile_btn.name = "AddProfileInfo"
	add_profile_btn.tooltip_text = "Adds a townsfolk profile card with selectable Home & Work, Haunts, Personality, and Bonds facets."
	solver_menu = MenuButton.new()
	solver_menu.name = "SolverTools"
	solver_menu.text = "Solver Tools ▾"
	solver_menu.flat = false
	solver_menu.tooltip_text = TermDefs.TIPS.solver_tools
	var sp: PopupMenu = solver_menu.get_popup()
	for item in [["Circumstantial Evidence", SolverItem.CIRCUMSTANTIAL, TermDefs.TIPS.add_circumstantial],
			["Trace Solver", SolverItem.TRACE, TermDefs.TIPS.open_trace_solver],
			["Whereabouts Solver", SolverItem.WHEREABOUTS, "Opens the Whereabouts panel to cross-reference who was where on a day and commit one Whereabouts card citing your record of that day."]]:
		sp.add_item(item[0], item[1])
		sp.set_item_tooltip(sp.get_item_index(item[1]), item[2])
	sp.id_pressed.connect(_solver_action)
	title_row.add_child(solver_menu)
	debug_menu = MenuButton.new()
	debug_menu.text = "Debug ▾"
	debug_menu.flat = false
	debug_menu.tooltip_text = "Developer tools (shown while Debug is on)."
	var dp: PopupMenu = debug_menu.get_popup()
	dp.add_item("Preview effectiveness (test juror)", DebugItem.PREVIEW)
	dp.add_item("Review evaluator support", DebugItem.SUPPORT)
	dp.add_item("Withdraw endorsement…", DebugItem.WITHDRAW)
	dp.add_separator()
	dp.add_item("Why this strength? (test juror, per card)", DebugItem.WHY)
	dp.add_check_item("Record why each listener moved, when I present (adds a pause)", DebugItem.WHY_RECORD)
	dp.add_item("Show recorded listener breakdowns", DebugItem.WHY_SHOW)
	dp.id_pressed.connect(_debug_action)
	title_row.add_child(debug_menu)
	for b in title_row.get_children():
		if b is Button:
			b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	# Kept off-screen for callers that still set a person/type before _add_premise.
	premise_person = OptionButton.new()
	premise_type = OptionButton.new()
	for name_value in premise_names():
		premise_type.add_item(name_value)
	premise_type.select(-1)
	# Hidden children, so they're freed with the page (orphans leaked their popups' viewports at exit).
	for hidden in [premise_person, premise_type]:
		hidden.visible = false
		add_child(hidden)
	var right = VBoxContainer.new()
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(right)
	var info = HFlowContainer.new()
	info.add_theme_constant_override("h_separation", 22)
	right.add_child(info)
	context_label = _one_line(_label(info, "", 16))
	selection_label = _one_line(_label(info, "", 16))
	support_label = _one_line(_label(info, "", 15, "accent"))
	support_label.name = "EvaluatorSupport"
	filed_row = HFlowContainer.new()
	right.add_child(filed_row)
	canvas = CanvasView.new()
	canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(canvas)
	canvas.selected.connect(_select_card)
	canvas.answer_requested.connect(_open_answer)
	canvas.link_requested.connect(_begin_link)
	canvas.context_requested.connect(_context)
	canvas.layout_changed.connect(_store)
	canvas.cards_dropped.connect(func(numbers): cards_dropped.emit(numbers))
	canvas.removal_requested.connect(remove_node)
	canvas.group_removal_requested.connect(remove_nodes)
	canvas.file_requested.connect(file_premise)
	canvas.link_cancelled.connect(func(): say(""))
	canvas.file_state = file_state
	canvas.gather_set = _gather_set
	canvas.field_requested.connect(func(id, field): Fields.field_popup(self, id, field))
	canvas.detail_label = func(node): return Fields.detail_label(self, node)
	canvas.tooltip_text = "Case Workshop"
	canvas.resized.connect(_place_note)
	field_menu = PopupMenu.new()
	_add_subwindow(field_menu)
	field_menu.id_pressed.connect(func(index): Fields.field_chosen(self, index))
	bg_menu = PopupMenu.new()
	_add_subwindow(bg_menu)
	# The name lists open as their own popups in the workshop's viewport: as submenus they were
	# embedded in this small menu and clipped to it (Michael's playtest, Nov 22).
	bg_from = PopupMenu.new()
	bg_about = PopupMenu.new()
	_add_subwindow(bg_from)
	_add_subwindow(bg_about)
	bg_votes = PopupMenu.new()
	_add_subwindow(bg_votes)
	bg_menu.id_pressed.connect(func(i): _open_bg_list(bg_from if i == BG_FROM else (bg_about if i == BG_ABOUT else bg_votes)))
	bg_votes.id_pressed.connect(func(i): _bg_add_votes(i))
	bg_from.id_pressed.connect(func(i): _bg_add(i, true))
	bg_about.id_pressed.connect(func(i): _bg_add(i, false))
	canvas.background_context_requested.connect(_background_menu)
	juror_timer = Timer.new()
	juror_timer.one_shot = true
	juror_timer.wait_time = 0.45
	juror_timer.timeout.connect(_run_test_juror)
	add_child(juror_timer)
	bottom_row = HFlowContainer.new()
	bottom_row.add_theme_constant_override("h_separation", 10)
	right.add_child(bottom_row)
	clear_button = _button(bottom_row, "Clear Workshop", clear_workshop)
	clear_button.tooltip_text = TermDefs.TIPS.clear_workshop
	undo_button = _button(bottom_row, "Undo", _undo_remove)
	undo_button.disabled = true
	undo_button.tooltip_text = TermDefs.TIPS.undo_remove
	_button(bottom_row, "All cards", func(): canvas.fit_case(true)).tooltip_text = TermDefs.TIPS.all_cards
	_button(bottom_row, "Fit case", func(): canvas.fit_case()).tooltip_text = TermDefs.TIPS.fit_case
	fullscreen_btn = _button(bottom_row, "Fullscreen", func(): fullscreen_toggled.emit())
	fullscreen_btn.name = "WorkshopFullscreen"
	fullscreen_btn.tooltip_text = "Give the Workshop the whole window (and back). Shift+drag on empty canvas to box-select cards (drag one to move them all, Delete to remove them); drag without Shift to pan."
	note = PanelContainer.new()
	note.name = "WorkshopNote"
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status = Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_font_size_override("font_size", 16)
	status.add_theme_color_override("font_color", Color("2c2720"))
	note.add_child(status)
	note.hide()
	add_child(note)
	note.resized.connect(_seat_note)
	context_menu = PopupMenu.new()
	_add_subwindow(context_menu)
	context_menu.id_pressed.connect(_context_action)
	answer_window = Window.new()
	answer_window.title = "Answer this live card"
	answer_window.size = Vector2i(650, 700)
	answer_window.visible = false
	answer_window.close_requested.connect(func():
		answer_window.hide()
		answer_id = ""
		_session_changed())
	_add_subwindow(answer_window)
	case_box = _window_body(answer_window)
	preview_window = Window.new()
	preview_window.title = "Live case · preview"
	preview_window.size = Vector2i(760, 720)
	preview_window.visible = false
	preview_window.close_requested.connect(func(): preview_window.hide())
	_add_subwindow(preview_window)
	result_output = RichTextLabel.new()
	result_output.custom_minimum_size = Vector2(660, 610)
	result_output.selection_enabled = true
	_window_body(preview_window).add_child(result_output)
	refresh()

## A label on one line, as wide as its text, for the rows that wrap.
func _one_line(label: Label) -> Label:
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.size_flags_horizontal = Control.SIZE_FILL
	return label

## A person's circumstantial record, kept until the board changes: the canvas asks as it draws.
var _gathered: Dictionary = {}
func _gather_set(person: String) -> Array:
	if g == null or board == null:
		return []
	if not is_same(_gathered.get("view"), board.view):
		_gathered = {"view": board.view}
	if not _gathered.has(person):
		_gathered[person] = preload("res://game/circumstantial_set.gd").gather(g, board.view, person)
	return _gathered[person]

func _solver_action(item: int) -> void:
	match item:
		SolverItem.CIRCUMSTANTIAL:
			# On whoever the selected premise accuses.
			circumstantial_requested.emit(str(board.nodes.get(board.selected, {}).get("conclusion", {}).get("target", "")) if board != null else "", "", [])
		SolverItem.TRACE:
			trace_solver_requested.emit({})
		SolverItem.WHEREABOUTS:
			location_solver_requested.emit({})

const NOTE_EDGES = {"refuse": Color("b55a4c"), "done": Color("5f9a55"), "guide": Color("c9a24a")}
const NOTE_WIDTH = 620.0

## A short note over the bottom of the cards: red-edged for a refusal, green for something done.
## They fade; "guide" (what to click next) stays until it's done or cancelled. "" clears it. What the
## canvas already shows, a card added or a link tied, isn't said (Michael, Dec 22).
func say(text_value: String, kind: String = "refuse") -> void:
	status.text = text_value
	if _note_fade != null:
		_note_fade.kill()
	note.visible = text_value != ""
	if text_value == "":
		return
	note.modulate.a = 1.0
	note.add_theme_stylebox_override("panel", UITheme.flat(Color("f3e9d2"), NOTE_EDGES.get(kind, NOTE_EDGES.refuse), 2, 6, 10))
	_place_note()
	if kind == "guide" or not is_inside_tree():
		return
	_note_fade = create_tween()
	_note_fade.tween_interval(3.0 + text_value.length() * 0.05)   # time to read it
	if not GameSettings.reduced_motion():
		_note_fade.tween_property(note, "modulate:a", 0.0, 0.6)
	_note_fade.tween_callback(note.hide)

func _place_note() -> void:
	if note == null or not note.visible or canvas.size.x <= 0.0:
		return
	var font: Font = status.get_theme_font("font")
	var text_w: float = font.get_string_size(status.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 4.0
	var width: float = minf(text_w, minf(NOTE_WIDTH, canvas.size.x - 60.0))
	# A label that wraps measures as a column of single words until it has a width, so a note that
	# fits on one line doesn't wrap, and one that doesn't is given its width before it's measured.
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if text_w > width else TextServer.AUTOWRAP_OFF
	status.custom_minimum_size.x = width
	status.size = Vector2(width, 0.0)
	note.reset_size()
	_seat_note()

## Centred at the foot of the canvas; again when a wrapped note settles at its height.
func _seat_note() -> void:
	var origin: Vector2 = canvas.get_global_position() - get_global_position()
	note.position = origin + Vector2((canvas.size.x - note.size.x) / 2.0, canvas.size.y - note.size.y - 14.0)

func refresh() -> void:
	if canvas == null:
		return
	var next_view = Live.view(g)
	var reset: bool = case_world != g.w
	if reset:
		case_world = g.w
		answer_window.hide()
		preview_window.hide()
		answer_id = ""
		# Nothing from the previous case's board carries over: its undo snapshot and the
		# box selection hold node ids the new board may reuse.
		_undo = {}
		say("")
		if undo_button != null:
			undo_button.disabled = true
		if canvas.get("group") != null:
			canvas.group = []
		# The public library stays current for receipt lookup and answer controls;
		# only explicitly transferred cards get a copy on the live canvas.
		var empty_view = next_view.duplicate()
		empty_view.cards = []
		board = CanvasModel.new(empty_view)
		board.marked_answers = false  # Marked is a secret premise here (premises step 2)
		board.contradiction_links = true  # both cards stay, linked (premises step 2)
		files = g.workshop_draft.get("files", {}).duplicate(true)
		filed_answers = g.workshop_draft.get("filed_answers", {}).duplicate(true)
		if g.workshop_draft.has("canvas"):
			var saved: Dictionary = g.workshop_draft.canvas
			board.nodes = saved.nodes.duplicate(true)
			board.links = saved.links.duplicate(true)
			board.selected = saved.selected
			board.serial = saved.serial
			board.version = saved.version
			board.migrate_retired_premises()
		else:
			# A fresh Workshop starts with one blank premise, not a preset accusation.
			var preset: String = board.selected
			var at: Array = board.nodes[preset].at
			board.nodes.erase(preset)
			board.selected = board.add_blank_premise(Vector2(at[0], at[1]))
		case_root = g.workshop_draft.get("root", board.selected)
	# Retain missing transferred originals; they block filing until unlinked.
	# Refreshing the library must never add new evidence copies to the canvas.
	var referenced_profile_ids = {}
	for node in board.nodes.values():
		if node.get("kind") == "profile_info":
			for rid in node.get("receipt_ids", []):
				referenced_profile_ids[rid] = true
		elif node.get("kind") == "trace_chain":
			for arr_key in ["trace_ids", "sibling_trace_ids", "death_ids", "receipt_ids"]:
				for tid in node.get(arr_key, []):
					referenced_profile_ids[tid] = true
		elif node.get("kind") == "circumstantial":
			for cid in node.get("receipt_ids", []):
				referenced_profile_ids[cid] = true
		elif node.get("kind") == "whereabouts":
			for arr_key in ["log_ids", "report_ids"]:
				for tid in node.get(arr_key, []):
					referenced_profile_ids[tid] = true
	for old in board.view.cards:
		if (board.nodes.has("e:" + old.id) or referenced_profile_ids.has(old.id)) and not next_view.cards.any(func(c): return c.id == old.id):
			var missing: Dictionary = old.duplicate(true)
			missing.support_note = "This card has changed or is no longer on your board."
			missing["off_board"] = true
			next_view.cards.append(missing)
	board.view = next_view
	session.scenario = {"public_view": next_view}
	canvas.model = board
	premise_person.clear()
	for person in next_view.people:
		premise_person.add_item(person.name)
	premise_person.select(-1)
	_session_changed()
	if reset:
		_fit_initial_view()

func _open_add_profile_menu() -> void:
	if board == null or board.view.people.is_empty():
		return
	var opener: Button = top_row.get_node("AddProfileInfo")
	if preload("res://ui/column_menus.gd").reopening(field_menu, opener.get_instance_id()):
		return
	field_menu.clear()
	var values: Array = []
	for person in board.view.people:
		# Uniform portrait box, so every row in the picker is the same height.
		var face = WorkshopSkin.tex("art/portraits/" + person.id, 0.08, WorkshopSkin.PORTRAIT_MENU_BOX)
		var dead: bool = g != null and g.w.by_id.has(person.id) and not g.w.by_id[person.id].alive
		var text: String = person.name + (" (dead)" if dead else "")
		if face != null:
			field_menu.add_icon_item(face, text, values.size())
		else:
			field_menu.add_item(text, values.size())
		values.append(person.id)
	_field_target = {"id": "", "field": "new_profile_person", "values": values}
	field_menu.position = Vector2i(get_viewport().get_mouse_position())
	field_menu.reset_size()
	preload("res://ui/column_menus.gd").opened_by(field_menu, opener)
	field_menu.popup()

func add_profile_info(person_id: String, facet: String = "home_work") -> String:
	if g == null:
		return ""
	refresh()
	var at: Vector2 = (canvas.size / 2.0 - canvas.pan) / maxf(canvas.zoom, 0.1) - Vector2(150, 90)
	if canvas.size.x <= 10.0:
		var idx: int = board.nodes.values().filter(func(n): return n.kind in ["evidence", "profile_info", "circumstantial"]).size()
		at = Vector2(60.0 + (idx % 4) * 320.0, 400.0 + (idx / 4) * 300.0)
	var id: String = board.add_profile_info(person_id, [facet] if facet != "" else ["home_work"], at)
	_session_changed()
	canvas.fit_case(true)
	return id

func add_circumstantial_hub() -> String:
	if g == null:
		return ""
	refresh()
	var at: Vector2 = (canvas.size / 2.0 - canvas.pan) / maxf(canvas.zoom, 0.1) - Vector2(150, 90)
	if canvas.size.x <= 10.0:
		var idx: int = board.nodes.values().filter(func(n): return n.kind in ["evidence", "profile_info", "circumstantial"]).size()
		at = Vector2(60.0 + (idx % 4) * 320.0, 260.0 + (idx / 4) * 260.0)
	var id: String = board.add_circumstantial_hub(at)
	_session_changed()
	canvas.fit_case(true)
	return id

## One card holding a person's circumstantial evidence, linked to the premise that accuses them if there's
## one on the canvas, the selected one first.
func add_circumstantial_set(person: String, toward: String, card_ids: Array) -> String:
	if g == null:
		return ""
	refresh()
	var accuses := func(id: String) -> bool: return board.nodes.has(id) and board.nodes[id].kind == "premise" and board.nodes[id].conclusion.get("target", "") == person and board.nodes[id].conclusion.get("type", "") in ["evil", "demon", "suspicious"]
	var premises: Array = ([board.selected] + board.nodes.keys()).filter(accuses)
	var at: Vector2 = (canvas.size / 2.0 - canvas.pan) / maxf(canvas.zoom, 0.1) - Vector2(150, 90)
	if not premises.is_empty():
		var root: Array = board.nodes[premises[0]].at
		at = Vector2(root[0], root[1] + 320.0)
	var id: String = board.add_circumstantial_set(person, toward, card_ids, at)
	if id == "":
		return ""
	if not premises.is_empty() and board.hub_premise_targets(id).is_empty():
		board.connect_cards(id, premises[0])
	_session_changed()
	canvas.fit_case(true)
	return id

func add_trace_chain(selected_by_night: Dictionary) -> String:
	if g == null:
		return ""
	refresh()
	var at: Vector2 = (canvas.size / 2.0 - canvas.pan) / maxf(canvas.zoom, 0.1) - Vector2(150, 90)
	if canvas.size.x <= 10.0:
		var idx: int = board.nodes.values().filter(func(n): return n.kind in ["evidence", "profile_info", "circumstantial", "trace_chain"]).size()
		at = Vector2(60.0 + (idx % 4) * 320.0, 320.0 + (idx / 4) * 280.0)
	var id: String = board.add_trace_chain(selected_by_night, at)
	if id != "":
		_session_changed()
		canvas.fit_case(true)
	return id

func add_whereabouts(question: Dictionary) -> String:
	if g == null:
		return ""
	refresh()
	var at: Vector2 = (canvas.size / 2.0 - canvas.pan) / maxf(canvas.zoom, 0.1) - Vector2(150, 90)
	if canvas.size.x <= 10.0:
		var idx: int = board.nodes.values().filter(func(n): return n.kind in ["evidence", "profile_info", "circumstantial", "trace_chain", "whereabouts"]).size()
		at = Vector2(60.0 + (idx % 4) * 320.0, 320.0 + (idx / 4) * 280.0)
	var id: String = board.add_whereabouts(question, at)
	if id != "":
		_session_changed()
		canvas.fit_case(true)
	return id

## Add a board card. The view centres on it, and it glows softly until first moved
## (Michael, Nov 19). Returns its node id, or "" if it can't go on the Workshop.
func add_evidence(number: int, centre: bool = true) -> String:
	if not _usable(number):
		return ""
	refresh()
	var receipt: Dictionary = g.board[number - 1]
	var card_id: String = Live.Evidence.normalize_card(receipt).id
	var id: String = "e:" + card_id
	if not board.nodes.has(id):
		var i: int = board.nodes.values().filter(func(n): return n.kind == "evidence").size()
		board.nodes[id] = {"id": id, "kind": "evidence", "card": card_id,
			"at": [60.0 + (i % 4) * 320.0, 400.0 + (i / 4) * 300.0], "answers": {}, "reasons": {}, "citations": {}}
		board.version += 1
	board.selected = id
	_session_changed()
	canvas.fresh[id] = true
	if centre:
		canvas.centre_on([id])
	return id

## Several cards at once: each glows, and the view centres on the group.
func add_evidence_many(numbers: Array) -> Array:
	var ids: Array = []
	for number in numbers:
		var id: String = add_evidence(int(number), false)
		if id != "":
			ids.append(id)
	if not ids.is_empty():
		canvas.centre_on(ids)
	return ids

func _usable(number: int) -> bool:
	if g == null or number < 1 or number > g.board.size():
		return false
	var receipt: Dictionary = g.board[number - 1]
	return not (receipt.kind == "deduction" or receipt.get("deleted", false) or receipt.get("tavern_gossip", false) or not receipt.get("workshop_usable", true))

## The readings on the board (gift results) that a person gave, or that name them, in
## board order (Michael, Nov 19). `from`: the person who read them; otherwise anyone the
## reading names (one of a pair or a group counts).
func readings_for(person: String, from: bool) -> Array:
	var out: Array = []
	if g == null:
		return out
	for c in g.board:
		if c.get("kind", "") != "info" or not _usable(int(c.n)):
			continue
		if from and str(c.get("source", "")) == person:
			out.append(int(c.n))
		elif not from and person in c.get("subject", []):
			out.append(int(c.n))
	return out

## Right-click on empty canvas: add a person's readings, given or about them.
func _background_menu(_at: Vector2) -> void:
	if g == null:
		return
	bg_menu.clear()
	for sub in [bg_from, bg_about, bg_votes]:
		sub.clear()
	var people: Array = g.w.npcs.duplicate()
	people.sort_custom(func(a, b): return a.name < b.name)
	_bg_people = people.map(func(n): return n.id)
	for i in people.size():
		var n = people[i]
		var given: int = readings_for(n.id, true).size()
		var named: int = readings_for(n.id, false).size()
		bg_from.add_item("%s (%d)" % [n.name, given], i)
		bg_from.set_item_disabled(bg_from.get_item_index(i), given == 0)
		bg_about.add_item("%s (%d)" % [n.name, named], i)
		bg_about.set_item_disabled(bg_about.get_item_index(i), named == 0)
		var voted: int = votes_for(n.id).size()
		bg_votes.add_item("%s (%d)" % [n.name, voted], i)
		bg_votes.set_item_disabled(bg_votes.get_item_index(i), voted == 0)
	bg_menu.add_item("Add readings from", BG_FROM)
	bg_menu.add_item("Add all readings about", BG_ABOUT)
	bg_menu.add_item(BG_VOTES_LABEL, BG_VOTES)
	_bg_at = Vector2i(get_viewport().get_mouse_position())
	bg_menu.position = _bg_at
	bg_menu.popup()

const BG_FROM = 0
const BG_ABOUT = 1
const BG_VOTES = 2
## DRAFT (Michael's): the voting-record entry; the names follow it.
const BG_VOTES_LABEL = "Add voting and nomination record of"
var _bg_at := Vector2i.ZERO

## One name list, sized to fit every name, scrolling if taller than the workshop.
func _open_bg_list(list: PopupMenu) -> void:
	var room: Vector2i = Vector2i(get_viewport().get_visible_rect().size)
	list.max_size = Vector2i(room.x, maxi(120, room.y - 16))
	list.reset_size()
	var at: Vector2i = _bg_at
	at.y = clampi(at.y, 0, maxi(0, room.y - list.size.y))
	at.x = clampi(at.x, 0, maxi(0, room.x - list.size.x))
	list.position = at
	list.popup()

func _bg_add(index: int, from: bool) -> void:
	if index < 0 or index >= _bg_people.size():
		return
	var person: String = _bg_people[index]
	add_evidence_many(readings_for(person, from))

## A person's voting and nomination record (Michael, Dec 7): every vote card where they voted
## for or against, or made the nomination, in board order.
func votes_for(person: String) -> Array:
	var out: Array = []
	if g == null:
		return out
	for c in g.board:
		if c.get("kind", "") != "nomination" or not _usable(int(c.n)) or str(c.get("vote_outcome", "")) == "struck":
			continue
		if person in c.get("yes", []) or person in c.get("no", []) or str(c.get("nominator", "")) == person:
			out.append(int(c.n))
	return out

func _bg_add_votes(index: int) -> void:
	if index < 0 or index >= _bg_people.size():
		return
	add_evidence_many(votes_for(_bg_people[index]))

## Fit the fresh case's first view. The fit needs the canvas laid out at its open
## size, so it waits for the sheet to actually open: fitting one frame after refresh
## used to land at the 0.35 minimum zoom, because the sheet was still collapsed and
## the canvas 0x0 — and the fit ran once and never re-ran. The canvas can also pass
## through a transient size while the sheet opens, so the fit happens on a frame
## boundary, after the sheet is open and the canvas visible with a real size.
func _fit_initial_view() -> void:
	if canvas == null or _initial_fit_running:
		return
	_initial_fit_running = true
	_wait_for_open_and_fit()

func _wait_for_open_and_fit() -> void:
	while is_instance_valid(canvas):
		await get_tree().process_frame
		if not is_instance_valid(canvas):
			break
		if canvas.visible and canvas.size.x > 0.0 and canvas.size.y > 0.0:
			canvas.fit_case_initial()
			break
	_initial_fit_running = false

func _store() -> void:
	if board != null and case_world == g.w:
		g.workshop_draft = {"canvas": board.export_data(), "files": files.duplicate(true), "filed_answers": filed_answers.duplicate(true), "root": case_root}

func _support_warning(check: Dictionary) -> String:
	if not check.ready:
		return "Unsupported evidence submissions are blocked in ordinary play; they are not silently judged by existing rules. Remove or replace unsupported links. Bare opinions and mercy/protection preferences remain social speech."
	return "The shared evaluator checks this case. Answers are hypotheses, not extra evidence."

func _sync() -> void:
	if board == null or not board.nodes.has(board.selected):
		return
	session.case_data = board.compile(case_root)
	selection_label.text = "Selected: " + board.title(board.selected)
	var premise_ok: bool = _fileable(board.selected)
	if premise_ok:
		var compiled: Dictionary = board.compile(board.selected)
		var check = Live.status(g, compiled)
		var issues: Array = Live.player_issues(g, compiled, check.issues.duplicate(), files.get(board.selected, 0))
		if check.ready and check.get("audience_ready", false):
			support_label.text = "Ready: everyone present can judge this case."
		elif check.ready:
			support_label.text = "Some listeners can't judge this case yet (hover for why)."
		else:
			support_label.text = "This case can't be judged yet (hover for why)."
		var reasons: String = "\n".join(PackedStringArray(issues.map(func(i): return "• " + i)))
		support_label.tooltip_text = (reasons + "\n\n" if reasons != "" else "") + _support_warning(check)
		support_label.mouse_filter = Control.MOUSE_FILTER_PASS
	else:
		support_label.text = ""
		support_label.tooltip_text = ""
	context_label.text = "Context: " + g.state + (" · speaking with " + g.talk_with.name if g.state == "talk" and g.talk_with != null else "")
	debug_menu.visible = g.debug_overlay
	var why_i: int = debug_menu.get_popup().get_item_index(DebugItem.WHY_RECORD)
	if why_i >= 0:
		debug_menu.get_popup().set_item_checked(why_i, g.workshop_why)
	_refresh_filed()
	_store()
	if g != null and g.has_meta("tutorial"):
		var tut = g.get_meta("tutorial")
		if tut != null and is_instance_valid(tut):
			tut.decorate_case_board()

func _session_changed() -> void:
	_sync()
	canvas.queue_redraw()
	contents_changed.emit()
	if juror_timer != null and is_inside_tree():
		juror_timer.start()

func _support_details() -> void:
	if board.nodes[board.selected].kind != "premise" or board.nodes[board.selected].conclusion.is_empty():
		return
	var check = Live.status(g, board.compile(board.selected))
	result_output.text = "Selected case: " + board.title(board.selected)
	result_output.text += "\nSHARED EVALUATOR: this case is supported." if check.ready else "\nUNSUPPORTED: shared assessment is unavailable for this case."
	for issue in check.issues:
		result_output.text += "\n• " + issue
	result_output.text += "\n\n" + _support_warning(check)
	result_output.text += "\n\nThis review covers the whole connected case and its current audience. Card labels describe individual interpretations; they do not guarantee that every connected case is supported. Review the listed issues before presenting."
	preview_window.popup_centered_clamped()

func _edit() -> void:
	board.version += 1
	_session_changed()
	_refresh_case()

func _refresh_case() -> void:
	if answer_id == "" or not board.nodes.has(answer_id):
		return
	var node: Dictionary = board.nodes[answer_id]
	if node.kind == "evidence":
		_clear(case_box)
		var card: Dictionary = _report(node.card)
		if str(card.get("support_note", "")) != "":
			_label(case_box, card.support_note, 17, "accent")
		var editable: bool = (card.kind == "report" and card.role in Live.Assess.ROLES) or card.kind in ["sighting", "secret_claim"] or card.get("context_kind", "") == "psychologist"
		if editable and not card.get("unweighable", false):
			_question(card)
		elif not card.get("unweighable", false):
			_label(case_box, card.text, 18)
			_label(case_box, "Link this testimony into your argument. Role claims remain conditional on honesty; sightings and alibi discrepancies are circumstantial.", 16)
		else:
			_label(case_box, card.text, 18)
			_label(case_box, "You can inspect this receipt, but it has no supported shared interpretation. Including unsupported evidence blocks an ordinary shared submission; remove it or replace it with supported evidence.", 16)
		if board.contradicted_by(answer_id) != "":
			# Premises step 2: the contradiction is a link between the two cards.
			var other: String = board.contradicted_by(answer_id)
			_label(case_box, "Contradicted by %s: if that card is accurate, this one is false." % board.title(other), 17, "accent")
			var contradicted: String = answer_id
			if board.report_doubtable(contradicted):
				_button(case_box, "Doubt the report instead (suspected lie)", func():
					var why: String = board.doubt_report(contradicted)
					answer_window.hide()
					_session_changed()
					if why != "":
						say(why)).tooltip_text = TermDefs.TIPS.doubt_report
			_button(case_box, "Remove the contradiction", func(): board.remove_contradiction(contradicted); answer_window.hide(); _session_changed())
		_button(case_box, "Done", func(): answer_window.hide(); _session_changed())
	elif node.kind == "profile_info":
		_clear(case_box)
		_label(case_box, board.title(answer_id), 22, "accent")
		_label(case_box, "Select which unlocked profile categories to cite in this case. Newly learned haunts or traits stay out of already-filed cases until you update and re-file.", 16)
		var info: Dictionary = board.view.get("profile_facets", {}).get(node.get("person", ""), {})
		for f in board.PROFILE_FACETS:
			var fdata: Dictionary = info.get(f, {})
			var cb = CheckBox.new()
			cb.text = "%s — %s" % [board.PROFILE_FACET_NAMES[f], fdata.get("summary", "Unknown")]
			cb.button_pressed = f in node.get("facets", [])
			cb.disabled = not fdata.get("unlocked", false)
			cb.tooltip_text = TermDefs.TIPS.facet_locked if cb.disabled else ""
			var facet_key: String = f
			cb.toggled.connect(func(_on):
				board.toggle_profile_facet(answer_id, facet_key)
				_edit())
			case_box.add_child(cb)
		var available_ids: Array = board._resolve_profile_receipts(node.get("person", ""), node.get("facets", []))
		if available_ids != node.get("receipt_ids", []):
			_button(case_box, "Include newly learned profile details", func():
				board.sync_profile_node(answer_id)
				_edit()).tooltip_text = TermDefs.TIPS.facet_sync
		_button(case_box, "Done", func(): answer_window.hide(); _session_changed())
	elif node.kind == "circumstantial" and node.get("person", "") != "":
		_clear(case_box)
		_label(case_box, board.title(answer_id), 22, "accent")
		for line in canvas.CardLayout.circumstantial_lines(canvas, answer_id):
			_label(case_box, "• " + line, 16)
		if board.hub_premise_targets(answer_id).is_empty():
			_label(case_box, "Link it to a premise that accuses them, or it counts for nothing.", 16, "muted")   # approved by Michael, Dec 22
		var set_ids: Array = node.get("receipt_ids", []).duplicate()
		var set_of: Array = [node.person, node.get("toward", "")]
		_button(case_box, "Change what's in it", func():   # approved by Michael, Dec 22
			answer_window.hide()
			circumstantial_requested.emit(set_of[0], set_of[1], set_ids)).tooltip_text = TermDefs.TIPS.circ_change
		_button(case_box, "Done", func(): answer_window.hide(); _session_changed())
	elif node.kind == "circumstantial":
		_clear(case_box)
		_label(case_box, board.title(answer_id), 22, "accent")
		_label(case_box, "Organize supporting impressions (Breathstealer daytime proximity, suspicious associations, votes against trusted townsfolk, victim rivalries, or evasiveness) under an accusatory Premise. Logical cards wired through this hub still receive full Stage 1 evaluation; Stage 2 adds up to +0.015 per incident (+0.045 cap per suspect) when backed by Stage 1 grounds.", 16)
		var targets: Array = board.hub_premise_targets(answer_id)
		if targets.is_empty():
			_label(case_box, "Status: Needs a premise. Click Link on this hub and connect it to an accusatory Premise card.", 16, "muted")
		else:
			for pid in targets:
				_label(case_box, "Connected to: " + board.title(pid), 16, "accent")
				var csum: Dictionary = Live.circumstantial_summary(g, board.compile(pid))
				if csum.get("has_hub", false):
					_label(case_box, csum.text, 15)
		_button(case_box, "Done", func(): answer_window.hide(); _session_changed())
	elif node.kind == "trace_chain":
		_clear(case_box)
		_label(case_box, board.title(answer_id), 22, "accent")
		_label(case_box, "Bundles your selected physical trace chain together with discovered workplaces, haunts, and any sister scene traces (so linking a lookout or Night Watch sighting automatically separates a passing walker on 2-trace nights).", 16)
		var TraceSolver = preload("res://workshop/trace_solver.gd")
		var ev_tc: Dictionary = TraceSolver.evaluate_selection(board.view, node.get("selected_by_night", {}))
		for tr in ev_tc.get("selected_traces", []):
			_label(case_box, "• Night %d: %s (%s)" % [int(tr.night), str(tr.item_label), ", ".join(PackedStringArray(tr.loc_names))], 15)
		var latest_tc: Dictionary = TraceSolver.bundle_for_workshop(board.view, node.get("selected_by_night", {}))
		if latest_tc.receipt_ids != node.get("receipt_ids", []):
			_button(case_box, "Sync newly learned haunts", func():
				board.sync_trace_chain(answer_id)
				_edit()).tooltip_text = TermDefs.TIPS.haunts_sync
		var sel_copy: Dictionary = node.get("selected_by_night", {}).duplicate(true)
		_button(case_box, "Edit selection in Trace Solver", func():
			answer_window.hide()
			trace_solver_requested.emit(sel_copy))
		_button(case_box, "Done", func(): answer_window.hide(); _session_changed())
	elif node.kind == "whereabouts":
		_clear(case_box)
		_label(case_box, board.title(answer_id), 22, "accent")
		_label(case_box, "Your record of who was where that day, handed over as one card: the town hears your watches (and the sightings others told you) through it.", 16)
		var LocationSolver = preload("res://workshop/location_solver.gd")
		var wres: Dictionary = LocationSolver.evaluate(board.view, node.get("question", {}))
		for row in wres.get("rows", []).slice(0, 12):
			var glyph: String = {"fits": "✓", "unknown": "?", "ruled_out": "✕"}.get(str(row.verdict), "")
			_label(case_box, "%s %s: %s" % [glyph, str(row.name), str(row.reason)], 15)
		if wres.log_ids != node.get("log_ids", []) or wres.report_ids != node.get("report_ids", []):
			_button(case_box, "Sync the day's newer record", func():
				board.sync_whereabouts(answer_id)
				_edit()).tooltip_text = TermDefs.TIPS.record_sync
		var q_copy: Dictionary = node.get("question", {}).duplicate(true)
		_button(case_box, "Open in Whereabouts", func():
			answer_window.hide()
			location_solver_requested.emit(q_copy))
		_button(case_box, "Done", func(): answer_window.hide(); _session_changed())
	elif node.kind == "modifier":
		_clear(case_box)
		_label(case_box, board.title(answer_id), 22)
		_label(case_box, "Link grounds to this modifier. It asks the listener to assess your explanation; selecting it does not prove error or deception.", 17)
		var mod_id: String = answer_id
		var relay: bool = _report(node.card).has("relay_source")
		if relay:
			var sides: Array = ["transmission", "original"]
			var side_option = _option(case_box, sides.map(func(s): return board.RELAY_SIDE_TEXT[s]))
			side_option.tooltip_text = TermDefs.TIPS.challenge_side
			side_option.select(maxi(0, sides.find(str(node.get("attribution", "original")))))
			side_option.item_selected.connect(func(i): Fields.set_evidence_field(self, mod_id, "side:" + sides[i]))
		# One honest-mistake label for "misled" and "failed gift" (Nov 18), named in ReadingChallenges.
		var RCh = preload("res://workshop/reading_challenges.gd")
		var option = _option(case_box, [RCh.NIGHT_ONLY_LABEL if RCh.delusion_possible(board.view) else RCh.HONEST_LABEL, "Suspected lie", RCh.HONEST_LABEL + ": " + RCh.DELUSION_ALL_ALONG_LABEL.to_lower()])
		option.tooltip_text = TermDefs.TIPS.challenge_how
		option.select(["impaired", "lying", "delusional"].find(RCh.canonical(node.mode)))
		# "Delusional all along" (Michael, Nov 22) where the script can deal Delusional.
		var why: Array = challenge_refusals(board.view, _report(node.card), str(node.get("attribution", "")))
		for i in range(why.size()):
			option.set_item_disabled(i, why[i] != "")
			option.set_item_tooltip(i, why[i])
		option.item_selected.connect(func(i): Fields.set_evidence_field(self, mod_id, "mode:" + ["impaired", "lying", "delusional"][i]))
	elif node.kind == "contradiction":
		_clear(case_box)
		var doubtable: bool = board.report_doubtable(answer_id)
		_label(case_box, ("The report challenges the home alibi: one of them is false. As linked, the alibi is the false one; a report is someone's word, so you can doubt it instead." if doubtable
			else "The sighting challenges the home alibi. Both originals are retained; this is circumstantial evidence, not proof of evil."), 18, "accent")
		for child in node.children:
			_label(case_box, _report(board.nodes[child].card).text, 17)
		if doubtable:
			_button(case_box, "Doubt the report instead (suspected lie)", func():
				var why: String = board.doubt_report(answer_id)
				answer_window.hide()
				_session_changed()
				if why != "":
					say(why)).tooltip_text = TermDefs.TIPS.doubt_report
		_button(case_box, "Restore separate cards", func(): board.unmerge(answer_id); answer_window.hide(); _session_changed()).tooltip_text = TermDefs.TIPS.unmerge

## Why each way of challenging this reading is greyed, or "" where it's open, in the dropdown's
## order: mistaken, a lie, delusional all along (wording Michael, Dec 22). `side`: which
## part of a Medium's relay is challenged.
static func challenge_refusals(view: Dictionary, card: Dictionary, side: String) -> Array:
	var RCh = preload("res://workshop/reading_challenges.gd")
	var passed_on: bool = card.has("relay_source") and side == "transmission"
	var out: Array = ["", "", ""]
	if not RCh.honest_allowed(view, card, side):
		# On a relay, what can't touch the passing-on may still have fooled the reading itself.
		out[0] = TermDefs.TIPS.why_not_relayed if passed_on and RCh.honest_allowed(view, card, "original") else TermDefs.TIPS.why_not_mistaken
	if not RCh.delusion_possible(view):
		out[2] = TermDefs.TIPS.why_not_delusional
	elif passed_on:
		out[2] = TermDefs.TIPS.why_not_relayed
	return out

## Whether premise `id` argues something yet, so it can be filed.
func _fileable(id: String) -> bool:
	return board.nodes.has(id) and board.nodes[id].kind == "premise" and not board.nodes[id].get("conclusion", {}).is_empty()

## How premise `id`'s card draws its File button: {label, disabled, tip, number}.
func file_state(id: String) -> Dictionary:
	var number: int = int(files.get(id, 0))
	var tip: String = TermDefs.TIPS.file_case
	if file_lock != "":
		tip = file_lock
	elif not _fileable(id):
		tip = FILE_NEEDS_CASE
	return {"label": "Update case" if number > 0 else "File case", "disabled": file_lock != "" or not _fileable(id), "tip": tip, "number": number}

func file_premise(id: String) -> void:
	if file_state(id).disabled:
		return
	board.selected = id
	_file()
	_sync()
	canvas.queue_redraw()

func _file() -> int:
	if g.w != case_world:
		refresh()
		return -1
	if board.nodes[board.selected].kind != "premise" or board.nodes[board.selected].conclusion.is_empty():
		say(FILE_NEEDS_CASE)
		Sfx.cue(self, "refuse")
		return -1
	var value = board.compile(board.selected)
	var previous: int = files.get(board.selected, 0)
	# A revision the Test juror finds weaker than the case it replaces says so; it still files
	# (Michael's wording, Nov 18; Quill's detection, #275).
	var weakens: Dictionary = Live.revision_weakens(g, value, previous) if previous > 0 else {}
	var number = Live.file(g, value, previous)
	if number > 0:
		preload("res://ui/tutorial.gd").note(g, "file", [value, previous])
	if number > 0:
		files[board.selected] = number
		var filed_text: String = ("Updated case #%d." if previous > 0 else "Filed as case #%d.") % number + " No one's beliefs change until you present it."
		var carried: Array = board.carried_answers(value.get("answers", {}), filed_answers, revisions(g, number))
		filed_answers[str(number)] = value.get("answers", {}).duplicate(true)
		var carried_note_text: String = carried_note(carried) if not carried.is_empty() else ""
		if carried_note_text != "":
			filed_text += " " + carried_note_text
		if not weakens.is_empty():
			filed_text = str(weakens.text) + ". " + filed_text
		say(filed_text, "done")
		_store()
		Sfx.cue(self, "file")   # the wax seal pressed (sfx catalog §3; Michael, Dec 19)
		filed.emit()
	else:
		say(g.last_error)
		Sfx.cue(self, "refuse")
	return number

## The filing note for answers a case reuses from an earlier case (Michael's wording, Nov 18).
func carried_note(carried: Array) -> String:
	var parts: Array = carried.map(func(c): return board.carried_answer_text(c))
	return "This case keeps your earlier %s: %s. Clear %s on the card if this case shouldn't use %s." % [
		"answer" if carried.size() == 1 else "answers", "; ".join(PackedStringArray(parts)),
		"it" if carried.size() == 1 else "them", "it" if carried.size() == 1 else "them"]

## A filed case and every earlier revision of it (Live.file links them by "revises"):
## refiling the same case isn't carrying answers from another one.
static func revisions(game, number: int) -> Array:
	var out: Array = []
	var n: int = number
	while n > 0 and n <= game.board.size() and n not in out:
		out.append(n)
		n = int(game.board[n - 1].get("revises", 0))
	return out

func _preview_effectiveness() -> void:
	if board.nodes[board.selected].kind != "premise" or board.nodes[board.selected].conclusion.is_empty():
		return
	var input = Live.snapshot(g, board.compile(board.selected))
	result_output.text = "Calculating neutral reference response…"
	preview_window.popup_centered_clamped()
	await get_tree().process_frame
	var compiled_case: Dictionary = board.compile(board.selected)
	var result = Ghost.live(input)
	result_output.text = ComparisonText.describe(result)
	var tsum: Dictionary = Live.trace_summary(g, compiled_case)
	if tsum.get("has_traces", false):
		result_output.text += "\n\n" + tsum.text
	var csum_prev: Dictionary = Live.circumstantial_summary(g, compiled_case)
	if csum_prev.get("has_hub", false):
		result_output.text += "\n\n" + csum_prev.text
	var readiness = Live.status(g, board.compile(board.selected))
	result_output.text += "\n\nEvery current listener can evaluate this case." if readiness.get("audience_ready", false) else "\n\nSome listeners cannot evaluate this case:\n• " + "\n• ".join(PackedStringArray(readiness.issues))

## Presenting is by typed command now (Dec 1): `present <n>` at the meeting,
## `convince <n>` in conversation, `case <n>` at a nomination. The typed paths already
## carry the old button's disable rules — filed deduction only, the presentation gate
## (blocked/unjudgeable), state-routed commands, game-over rejection in Game.command,
## and the nomination's one-statement check — so no gate was re-implemented here.
## The advance revision warning went with the button; the typed path still narrates a
## revision after presenting (GamePresentation._revision_narration).

func _withdraw_window() -> void:
	var number: int = files.get(board.selected, 0)
	if number <= 0:
		say("Select a filed premise to withdraw its endorsement.")
		return
	var window = Window.new()
	window.title = "Developer withdrawal · case #%d" % number
	window.size = Vector2i(520, 360)
	window.close_requested.connect(window.queue_free)
	_add_subwindow(window)
	var body = _window_body(window)
	_label(body, "Testing tool: removes this case's endorsement. Independently learned reports stay known. This is not an in-character retraction conversation.", 17)
	var person = _option(body, g.w.npcs.map(func(n): return n.name))
	_button(body, "Withdraw for selected listener", func():
		g.workshop_retract(number, g.w.npcs[person.selected].id)
		preload("res://ui/tutorial.gd").note(g, "retract", [number, g.w.npcs[person.selected].id])
		say("Endorsement withdrawn for " + g.w.npcs[person.selected].name, "done")
		window.queue_free())
	window.popup_centered_clamped()

func _debug_action(id: int) -> void:
	match id:
		DebugItem.PREVIEW:
			_preview_effectiveness()
		DebugItem.SUPPORT:
			_support_details()
		DebugItem.WITHDRAW:
			_withdraw_window()
		DebugItem.WHY:
			_why_test_juror()
		DebugItem.WHY_RECORD:
			g.workshop_why = not g.workshop_why
			var dp: PopupMenu = debug_menu.get_popup()
			dp.set_item_checked(dp.get_item_index(DebugItem.WHY_RECORD), g.workshop_why)
		DebugItem.WHY_SHOW:
			_why_recorded()

## Debug readout (game/workshop_why.gd): what the selected premise's cards are worth to
## the test juror, where the probability goes instead, and each card's status and share.
func _why_test_juror() -> void:
	if board.nodes[board.selected].kind != "premise" or board.nodes[board.selected].conclusion.is_empty():
		say("Select a premise to explain.")
		return
	result_output.text = "Working out why…"
	preview_window.popup_centered_clamped()
	await get_tree().process_frame
	var why: Dictionary = preload("res://game/workshop_why.gd").test_juror(g, board.compile(board.selected))
	result_output.text = str(why.get("text", ""))

func _why_recorded() -> void:
	var texts: Array = g.workshop_whys.map(func(b): return str(b.get("text", "")))
	result_output.text = "\n\n————————————————\n\n".join(PackedStringArray(texts)) if not texts.is_empty() \
		else "No listener breakdowns recorded. Tick \"Record why each listener moved\" in this menu, then present a case."
	preview_window.popup_centered_clamped()

## Filed cases, newest last: click one to select its premise on the canvas.
func _refresh_filed() -> void:
	if filed_row == null:
		return
	for child in filed_row.get_children():
		child.queue_free()
	var shown: Array = files.keys().filter(func(id): return board.nodes.has(id) and files[id] > 0)
	if shown.is_empty():
		return
	_one_line(_label(filed_row, "Filed:", 15, "muted"))
	for id in shown:
		var key: String = id
		var b = _button(filed_row, "#%d %s" % [files[id], board.title(id)], func():
			_select_card(key)
			canvas.fit_case())
		# The release build has no command line (Steward #833 A12, Michael Dec 7).
		b.tooltip_text = ("Case #%d." % files[id]) if GameSettings.release_ui() else "Case #%d. Present it with `present %d` at the meeting." % [files[id], files[id]]
		if id == board.selected:
			b.add_theme_color_override("font_color", Color("7a1f1a"))   # gold on the plaque couldn't be read

## Take every card off the Workshop, leaving one blank premise. It doesn't ask: Undo brings everything
## back, and filed cases stay filed (Michael, Dec 22).
func clear_workshop() -> void:
	if board == null:
		return
	if board.nodes.size() == 1 and WorkshopUndo._blank(board, board.nodes.keys()[0]):
		return   # nothing to clear, and the last undo keeps (Michael, Dec 22)
	_undo = {"canvas": board.export_data(), "root": case_root, "files": files.duplicate(true)}
	board.nodes = {}
	board.links = []
	board.selected = board.add_blank_premise(Vector2(40, 40))
	board.version += 1
	case_root = board.selected
	files = {}
	_undo["after"] = board.export_data()
	answer_window.hide()
	answer_id = ""
	canvas.group = []
	canvas.fresh = {}
	canvas.linking = ""
	undo_button.disabled = false
	_session_changed()
	canvas.fit_case_initial()
	say("Workshop cleared. Undo brings it all back.", "done")   # approved by Michael, Dec 22

## Remove a card from the canvas (drag out, or right-click). One step of undo.
func remove_node(id: String) -> void:
	if board == null or not board.nodes.has(id):
		return
	if g != null and g.has_meta("tutorial"):
		var tut = g.get_meta("tutorial")
		if tut != null and is_instance_valid(tut) and tut.board_gate().begins_with("workshop_"):
			say(tut.reason(tut.current()))
			return
	_undo = {"canvas": board.export_data(), "root": case_root, "files": files.duplicate(true)}
	_remove_one(id)
	if not board.nodes.has(case_root):
		case_root = board.selected
	_undo["after"] = board.export_data()
	undo_button.disabled = false
	_session_changed()

## Remove a box selection in one step of undo (Nov 10).
func remove_nodes(ids: Array) -> void:
	if board == null:
		return
	if g != null and g.has_meta("tutorial"):
		var tut = g.get_meta("tutorial")
		if tut != null and is_instance_valid(tut) and tut.board_gate().begins_with("workshop_"):
			say(tut.reason(tut.current()))
			return
	var present: Array = ids.filter(func(i): return board.nodes.has(i))
	if present.is_empty():
		return
	if present.size() == 1:
		remove_node(present[0])
		return
	_undo = {"canvas": board.export_data(), "root": case_root, "files": files.duplicate(true)}
	for i in present:
		if board.nodes.has(i):
			_remove_one(i)
	if not board.nodes.has(case_root):
		case_root = board.selected
	_undo["after"] = board.export_data()
	undo_button.disabled = false
	_session_changed()

func _remove_one(id: String) -> void:
	var node: Dictionary = board.nodes[id]
	match node.kind:
		"evidence":
			board.remove_evidence(id)
		"profile_info":
			board.remove_profile_info(id)
		"circumstantial":
			board.remove_circumstantial(id)
		"trace_chain":
			board.remove_trace_chain(id)
		"whereabouts":
			board.remove_whereabouts(id)
		"modifier":
			board.remove_modifier(id)
		"contradiction":
			board.unmerge(id)
		"premise":
			board.remove_premise(id)
			files.erase(id)

func set_fullscreen_label(on: bool) -> void:
	if fullscreen_btn != null:
		fullscreen_btn.text = "Exit fullscreen" if on else "Fullscreen"

func _undo_remove() -> void:
	if _undo.is_empty():
		return
	# Only what the removal took comes back; what's been done since stays (ui/workshop_undo.gd).
	var held: int = board.nodes.size()
	WorkshopUndo.restore(board, _undo.canvas, _undo.get("after", board.export_data()))
	for id in _undo.files:
		if board.nodes.has(id) and not files.has(id):
			files[id] = _undo.files[id]
	if board.nodes.has(_undo.root):
		case_root = _undo.root
	elif not board.nodes.has(case_root):
		case_root = board.selected
	var many: bool = board.nodes.size() - held > 1
	_undo = {}
	undo_button.disabled = true
	_session_changed()
	if many:
		canvas.fit_case(true)
	say("")

func _extend_context(id: String) -> void:
	if board.nodes.has(id):
		_take_back_lie_item(id)
	if board.nodes.has(id) and board.nodes[id].kind in ["evidence", "profile_info", "trace_chain", "whereabouts", "circumstantial", "modifier"]:
		context_menu.add_separator()
		context_menu.add_item("Remove from Workshop", 204)
	if id in canvas.group and canvas.group.size() > 1:
		context_menu.add_item("Remove selected (%d)" % canvas.group.size(), 205)

## The filed case the selected premise would replace if presented now: one the town has heard
## whose premise has since changed on the canvas, or 0.
func revision_of() -> int:
	var previous: int = files.get(board.selected, 0)
	if previous < 1 or previous > g.board.size() or board.nodes[board.selected].kind != "premise":
		return 0
	while int(g.board[previous - 1].get("superseded_by", 0)) > 0:
		previous = int(g.board[previous - 1].superseded_by)
	if g.board[previous - 1].get("workshop_case", {}) == board.compile(board.selected) or not Live.was_presented(g, previous):
		return 0
	return previous

## "I was wrong: call it a mistake" (Michael, Nov 19): on a lie call, switch it to Mistaken.
## Presenting the case again then replaces the old one; it costs what presenting costs.
const TAKE_BACK_LIE = 206
const TAKE_BACK_LIE_TEXT = "I was wrong: call it a mistake"
const TAKE_BACK_LIE_TIP = "Take back the lie: the reading was wrong, but honestly told."
const TAKE_BACK_LIE_REPLACES = " Presenting the revision replaces case #%d for everyone who hears it."

func _take_back_lie_item(id: String) -> void:
	var node: Dictionary = board.nodes[id]
	var RC = preload("res://workshop/reading_challenges.gd")
	if node.kind != "modifier" or RC.canonical(str(node.get("mode", ""))) != "lying":
		return
	context_menu.add_item(TAKE_BACK_LIE_TEXT, TAKE_BACK_LIE)
	var at: int = context_menu.get_item_index(TAKE_BACK_LIE)
	var card: Dictionary = _report(node.card)
	var allowed: bool = RC.honest_allowed(board.view, card, str(node.get("attribution", "")))
	context_menu.set_item_disabled(at, not allowed)
	var heard: int = _heard_case_with(id)
	context_menu.set_item_tooltip(at, TAKE_BACK_LIE_TIP + (TAKE_BACK_LIE_REPLACES % heard if heard > 0 else ""))

## The case the town has heard that this lie call belongs to (through its premise), or 0.
func _heard_case_with(id: String) -> int:
	for premise in files:
		if board.nodes.has(premise) and board._reaches(id, premise):
			var n: int = int(files[premise])
			while n > 0 and n <= g.board.size() and int(g.board[n - 1].get("superseded_by", 0)) > 0:
				n = int(g.board[n - 1].superseded_by)
			if Live.was_presented(g, n):
				return n
	return 0

func _context_action(action: int) -> void:
	if action == TAKE_BACK_LIE:
		board.nodes[context_id].mode = preload("res://workshop/reading_challenges.gd").HONEST
		board.selected = context_id
		_edit()
		return
	if action == 204:
		remove_node(context_id)
		return
	if action == 205:
		var ids_g: Array = canvas.group.duplicate()
		canvas.group = []
		remove_nodes(ids_g)
		return
	super(action)

## Board card numbers whose evidence is on this canvas (cached per canvas version).
func board_numbers() -> Array:
	if board == null or g == null:
		return []
	var key = [board.version, board.nodes.size(), g.board.size(), case_world == g.w]
	if key == _numbers_key:
		return _numbers
	_numbers_key = key
	_numbers = []
	var bundled_ids: Dictionary = {}
	for nd in board.nodes.values():
		if nd.get("kind") == "trace_chain":
			for tid in nd.get("trace_ids", []) + nd.get("sibling_trace_ids", []):
				bundled_ids[tid] = true
	for receipt in g.board:
		if receipt.kind == "deduction" or receipt.get("deleted", false):
			continue
		var norm_id: String = Live.Evidence.normalize_card(receipt).id
		if board.nodes.has("e:" + norm_id) or bundled_ids.has(norm_id):
			_numbers.append(receipt.n)
	return _numbers

## Run the test juror on every premise with a claim (after a pause in editing).
func _run_test_juror() -> void:
	if board == null or g == null or case_world != g.w:
		return
	var badges: Dictionary = {}
	for id in board.nodes:
		var node: Dictionary = board.nodes[id]
		if node.kind != "premise" or node.get("draft", false) or node.conclusion.is_empty():
			continue
		var value: Dictionary = board.compile(id)
		if value.cards.is_empty():
			badges[id] = {"ready": true, "category": "empty", "text": "No evidence is linked to this premise yet.", "reason": "Link cards to it to build the case."}
			continue
		var badge: Dictionary = Live.test_juror(g, value)
		if badge.get("ready", false):
			var town: Dictionary = Live.town_note(g, value)
			if town.is_empty():
				town = Live.mostly_heard_note(g, value, float(badge.get("lr", -1.0)))
			if not town.is_empty():
				badge["town_note"] = town.text
				badge["town_note_kind"] = town.kind
			_explain_change(id, value, badge)
			badge["guard_lines"] = Live.guard_reason_lines(g, badge, value)
		badges[id] = badge
	canvas.badges = badges
	var clashing: Dictionary = {}
	for id in badges:
		for card in badges[id].get("clashing", []):
			clashing[card] = true
	canvas.clashing = clashing
	canvas.queue_redraw()

## "Connections": up to five board cards that would move this premise most (one click adds
## a card and links it). Runs on demand: one test-juror pass per candidate.
func _show_connections(premise: String, box: VBoxContainer) -> void:
	_clear(box)
	_label(box, "Looking through the board…", 15)
	await get_tree().process_frame
	var found: Array = Live.connections(g, board.compile(premise))
	_clear(box)
	if found.is_empty():
		_label(box, "No other card on the board moves this premise.", 15)
		return
	for c in found:
		var row = HBoxContainer.new()
		box.add_child(row)
		var number: int = c.number
		var card_id: String = c.id
		_button(row, "Add", func():
			add_evidence(number)
			board.connect_cards("e:" + card_id, premise)
			_session_changed()
			_show_connections(premise, box))
		var text: Label = _label(row, "#%d %s (%s)" % [number, c.text, "strengthens it" if c.helps else "argues against it"], 15)
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if not c.helps:
			text.add_theme_color_override("font_color", Color("c0392b"))

## Adding one card made the case weaker: say which card and who else it brings in, and
## what kind of card would explain their part.
func _explain_change(id: String, value: Dictionary, badge: Dictionary) -> void:
	var before: Dictionary = _last_juror.get(id, {})
	_last_juror[id] = {"cards": value.cards.duplicate(), "lr": badge.get("lr", 1.0)}
	if before.is_empty():
		return
	var added: Array = value.cards.filter(func(c): return c not in before.cards)
	if added.size() != 1 or before.cards.any(func(c): return c not in value.cards):
		return
	var lr: float = badge.get("lr", 1.0)
	if lr >= before.lr * 0.8 or before.lr <= 1.0:
		return
	var card: Dictionary = _report(added[0])
	var target: String = value.conclusion.get("target", "")
	var others: Array = []
	for who in card.get("subjects", [card.get("subject", "")]) + card.get("data", {}).get("seen", []) + card.get("data", {}).get("pair", []) + card.get("data", {}).get("trio", []) + [card.get("data", {}).get("nominator", ""), card.get("data", {}).get("nominee", "")]:
		if who is String and who != "" and who != target and who not in others and board.view.people.any(func(p): return p.id == who):
			others.append(who)
	var note: String = "Adding \"%s\" weakened this." % card.get("text", "that card")
	if not others.is_empty():
		var names: Array = others.map(func(who): return WorkshopSolver.person_name(board.view, who))
		note += " It also involves %s, and nothing here explains their part; a gift claim or an alibi of theirs could." % " and ".join(PackedStringArray(names))
	badge["change"] = note
