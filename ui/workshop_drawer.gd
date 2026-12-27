## The Case Workshop as a pull-out sheet over the case board. The sheet slides in from
## the right edge; the uncovered part of the board stays live (pan, zoom, drag cards
## onto the sheet). Free drag with gentle snaps at collapsed, half and full width.
extends Control

signal filed
signal changed
signal trace_solver_requested(selected_by_night: Dictionary)
signal circumstantial_requested(person: String, toward: String, card_ids: Array)
signal location_solver_requested(question: Dictionary)

const Sfx = preload("res://ui/sfx.gd")
const UITheme = preload("res://ui/theme.gd")
const Editor = preload("res://ui/live_case_workshop.gd")

const COLLAPSED = 0.05
const SNAPS = [COLLAPSED, 0.5, 1.0]
const SNAP_RANGE = 0.04
const HANDLE_W = 30.0
const MIN_COLLAPSED_PX = 56.0

var g
var execute: Callable
var busy: Callable      # whether a command or a testimony may be running the solver (ui/main.gd solver_busy)
var editor          # ui/live_case_workshop.gd
var sheet: Control
var handle: Control
var collapsed_label: Label
var fraction: float = COLLAPSED
var _collapsed = true   # collapsed stays collapsed (a handle) whatever the board's width
var _dragging = false
var _drag_moved = false
var _restore_fraction: float = 0.5
var _flash = 0.0
## Fullscreen (Nov 10): the sheet takes the whole window, above the board's menus and filters.
var fullscreen: bool = false
var _fs_restore: float = 0.5

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet = PanelContainer.new()
	sheet.add_theme_stylebox_override("panel", UITheme.flat(UITheme.color("bg"), UITheme.color("border"), 2, 0, 0))
	sheet.mouse_filter = Control.MOUSE_FILTER_STOP
	sheet.clip_contents = true
	sheet.set_drag_forwarding(Callable(), _can_drop, _drop)
	add_child(sheet)
	collapsed_label = Label.new()
	collapsed_label.text = "C\na\ns\ne\n\nW\no\nr\nk\ns\nh\no\np"
	collapsed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	collapsed_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	collapsed_label.add_theme_color_override("font_color", UITheme.color("accent"))
	collapsed_label.add_theme_font_size_override("font_size", 15)
	collapsed_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet.add_child(collapsed_label)
	handle = Control.new()
	handle.mouse_filter = Control.MOUSE_FILTER_STOP
	handle.mouse_default_cursor_shape = Control.CURSOR_HSIZE
	handle.tooltip_text = "Case Workshop: drag to open or resize; click to open or collapse. Drop cards here to add them."
	handle.gui_input.connect(_handle_input)
	handle.draw.connect(_draw_handle)
	handle.set_drag_forwarding(Callable(), _can_drop, _drop)
	add_child(handle)
	resized.connect(_layout)
	_layout()

func set_game(game) -> void:
	g = game
	if editor == null:
		# The editor reads the live case as it starts, so it waits for a game.
		editor = Editor.new()
		editor.g = g
		editor.busy = busy
		editor.filed.connect(func(): filed.emit())
		editor.cards_dropped.connect(_drop_cards)
		editor.contents_changed.connect(func(): changed.emit())
		editor.trace_solver_requested.connect(func(sel): trace_solver_requested.emit(sel))
		editor.circumstantial_requested.connect(func(who, toward, ids): circumstantial_requested.emit(who, toward, ids))
		editor.location_solver_requested.connect(func(q): location_solver_requested.emit(q))
		editor.fullscreen_toggled.connect(func(): set_fullscreen(not fullscreen))
		sheet.add_child(editor)
		sheet.move_child(editor, 0)
	else:
		editor.g = g
		editor.refresh()
	_layout()

## Re-read the live case (new cards, state changes) while the sheet is open.
func refresh() -> void:
	if editor != null and not is_collapsed():
		editor.refresh()

func set_fraction(value: float, snap: bool = false) -> void:
	var minimum: float = _min_fraction()
	fraction = clampf(value, minimum, 1.0)
	if snap:
		for point in SNAPS:
			var p: float = maxf(point, minimum)
			if absf(fraction - p) <= SNAP_RANGE:
				fraction = p
	_collapsed = fraction <= minimum + 0.001
	_layout()
	changed.emit()

func set_fullscreen(on: bool) -> void:
	if on == fullscreen:
		return
	fullscreen = on
	if on:
		_fs_restore = fraction if not _collapsed else 0.5
		top_level = true
		z_index = 50
		_fit_window()
		if not get_viewport().size_changed.is_connected(_fit_window):
			get_viewport().size_changed.connect(_fit_window)
		_collapsed = false
		fraction = 1.0
	else:
		if get_viewport().size_changed.is_connected(_fit_window):
			get_viewport().size_changed.disconnect(_fit_window)
		top_level = false
		z_index = 0
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		fraction = _fs_restore
	if editor != null:
		editor.set_fullscreen_label(on)
	_layout()
	changed.emit()

func _fit_window() -> void:
	if fullscreen:
		global_position = Vector2.ZERO
		size = get_viewport_rect().size

func is_collapsed() -> bool:
	return _collapsed

func open(value: float = 0.5) -> void:
	if fraction < value:
		set_fraction(value)

func collapse() -> void:
	set_fullscreen(false)
	set_fraction(COLLAPSED)

## Screen-space width the sheet covers (the board stays usable to its left).
func covered_width() -> float:
	return size.x * fraction

## Add a board card to the Workshop. The sheet stays as it is; a collapsed handle
## flashes so the player sees the card arrived.
func add_card(number: int) -> void:
	if g == null or number < 1 or number > g.board.size():
		return
	var c: Dictionary = g.board[number - 1]
	if c.kind == "deduction" or c.get("tavern_gossip", false) or not c.get("workshop_usable", true) or editor == null:
		return
	editor.add_evidence(number)
	Sfx.cue(self, "workshop")   # a card slid into the Workshop (sfx catalog §3; Michael, Dec 19)
	_flash = 1.0
	handle.queue_redraw()
	if is_collapsed():
		_pulse()

func add_profile_info(person_id: String, facet: String = "home_work") -> void:
	if g == null or editor == null:
		return
	editor.add_profile_info(person_id, facet)
	_flash = 1.0
	handle.queue_redraw()
	if is_collapsed():
		_pulse()

func add_circumstantial_hub() -> void:
	if g == null or editor == null:
		return
	editor.add_circumstantial_hub()
	_flash = 1.0
	handle.queue_redraw()
	if is_collapsed():
		_pulse()

func add_circumstantial_set(person: String, toward: String, card_ids: Array) -> String:
	if g == null or editor == null:
		return ""
	var id: String = editor.add_circumstantial_set(person, toward, card_ids)
	if id != "":
		_flash = 1.0
		handle.queue_redraw()
		if is_collapsed():
			_pulse()
	return id

func add_whereabouts(question: Dictionary) -> String:
	if g == null or editor == null:
		return ""
	var id: String = editor.add_whereabouts(question)
	if id != "":
		_flash = 1.0
		handle.queue_redraw()
		if is_collapsed():
			_pulse()
	return id

func add_trace_chain(selected_by_night: Dictionary) -> String:
	if g == null or editor == null:
		return ""
	var id: String = editor.add_trace_chain(selected_by_night)
	if id != "":
		_flash = 1.0
		handle.queue_redraw()
		if is_collapsed():
			_pulse()
	return id

func _pulse() -> void:
	var tween = create_tween()
	tween.tween_method(func(v): _flash = v; handle.queue_redraw(), 1.0, 0.0, 0.9)

func _min_fraction() -> float:
	if size.x <= 0.0:
		return COLLAPSED
	return maxf(COLLAPSED, MIN_COLLAPSED_PX / size.x)

func _layout() -> void:
	if sheet == null or size.x <= 0.0:
		return
	fraction = _min_fraction() if _collapsed else clampf(fraction, _min_fraction(), 1.0)
	var width: float = size.x * fraction
	var left: float = size.x - width
	handle.position = Vector2(left, 0)
	handle.size = Vector2(HANDLE_W, size.y)
	sheet.position = Vector2(left + HANDLE_W, 0)
	sheet.size = Vector2(maxf(width - HANDLE_W, 0.0), size.y)
	var collapsed: bool = is_collapsed()
	if editor != null:
		var was_hidden: bool = not editor.visible
		editor.visible = not collapsed
		if was_hidden and editor.visible:
			editor.refresh()
	collapsed_label.visible = collapsed
	handle.queue_redraw()

func _tutorial():
	if g != null and g.has_meta("tutorial"):
		var t = g.get_meta("tutorial")
		if t != null and is_instance_valid(t):
			return t
	return null

func _handle_input(ev: InputEvent) -> void:
	var tut = _tutorial()
	var gate: String = tut.board_gate() if tut != null else ""
	if gate in ["read", "add_hollis_n1", "tab_statements"]:
		handle.accept_event()
		return
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed:
			_dragging = true
			_drag_moved = false
		else:
			_dragging = false
			if _drag_moved:
				var f: float = maxf(fraction, 0.5) if gate.begins_with("workshop_") else fraction
				set_fraction(f, true)
			elif is_collapsed():
				set_fraction(_restore_fraction)
			elif gate.begins_with("workshop_"):
				handle.accept_event()
				return
			else:
				_restore_fraction = fraction
				collapse()
		handle.accept_event()
	elif ev is InputEventMouseMotion and _dragging:
		_drag_moved = true
		var x: float = handle.position.x + ev.position.x
		var f2: float = 1.0 - x / size.x
		if gate.begins_with("workshop_"):
			f2 = maxf(f2, 0.5)
		set_fraction(f2)
		handle.accept_event()

func _draw_handle() -> void:
	var r = Rect2(Vector2.ZERO, handle.size)
	var base: Color = UITheme.color("panel").lerp(UITheme.color("accent"), 0.25 + 0.5 * _flash)
	handle.draw_rect(r, base)
	handle.draw_line(Vector2(0, 0), Vector2(0, r.size.y), UITheme.color("accent"), 2.0)
	var mid: float = r.size.y / 2.0
	# Grip: three bars, plus an arrow pointing the way the sheet will go on click.
	for i in range(3):
		var x: float = 10.0 + i * 5.0
		handle.draw_line(Vector2(x, mid - 34), Vector2(x, mid + 34), UITheme.color("muted"), 2.0)
	var arrow = PackedVector2Array()
	var cx: float = r.size.x / 2.0
	if is_collapsed():
		arrow = PackedVector2Array([Vector2(cx + 6, mid - 58), Vector2(cx - 6, mid - 50), Vector2(cx + 6, mid - 42)])
	else:
		arrow = PackedVector2Array([Vector2(cx - 6, mid - 58), Vector2(cx + 6, mid - 50), Vector2(cx - 6, mid - 42)])
	handle.draw_colored_polygon(arrow, UITheme.color("accent"))

func _can_drop(_at: Vector2, data) -> bool:
	return data is Dictionary and data.has("cards") and g != null

func _drop(_at: Vector2, data) -> void:
	_drop_cards(data["cards"])

## Several cards dropped at once go in together, so the view centres on the whole group
## rather than the last card (Codex, #323).
func _drop_cards(numbers: Array) -> void:
	if g == null or editor == null:
		return
	var nums: Array = numbers.filter(func(n): return n is int)
	var tut = _tutorial()
	if tut != null and tut.board_gate() != "":
		nums = nums.filter(func(n): return tut.allow_workshop_card(n) == "")
		if nums.is_empty():
			return
	if nums.size() == 1:
		add_card(nums[0])
		return
	if editor.add_evidence_many(nums).is_empty():
		return
	Sfx.cue(self, "workshop")
	_flash = 1.0
	handle.queue_redraw()
	if is_collapsed():
		_pulse()
