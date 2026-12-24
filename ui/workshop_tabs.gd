## The Workshop's tabs (Michael, Dec 23): one case to a tab, with exactly one premise in each. The editor
## (ui/live_case_workshop.gd) holds the open tab's canvas; this keeps the others, draws the row of tabs over the
## canvas, and lists the filed cases. An old canvas with several premises is split into a tab each
## (workshop/canvas_tabs.gd).
extends HFlowContainer
const C = preload("res://sim/content.gd")
const UITheme = preload("res://ui/theme.gd")
const TermDefs = preload("res://ui/term_defs.gd")
const ColumnMenus = preload("res://ui/column_menus.gd")
const CanvasTabs = preload("res://workshop/canvas_tabs.gd")
const CanvasView = preload("res://ui/workshop_canvas_view.gd")
const Solver = preload("res://workshop/solver.gd")

const NEW_CASE = "New case"   # approved by Michael, Dec 23: a tab with nobody chosen yet
const CLOSE_UNFILED = "Close this case? It hasn't been filed, so it will be lost."   # approved by Michael, Dec 23
const CLOSE_CHANGED = "Close this case? What you've changed since filing it will be lost."   # approved by Michael, Dec 23
const CARDS_GONE = "Some of this case's cards are no longer on your board, so they've been left out."   # approved by Michael, Dec 23
enum { DUPLICATE, CLOSE }

var m                          # the editor
## Each tab: {"root": premise id, "canvas": CanvasModel.export_data (empty for a fresh one), "files": {premise id:
## case number}, "put_away", "undo", "view": [zoom, pan] once it's been seen, "badges" and "graded" (_graded_on)}.
## The open tab's own entry is only brought up to date when it's left or saved.
var tabs: Array = [{}]
var open: int = 0
var filed_canvases: Dictionary = {}   # case number (as a string) -> {"root", "canvas", "put_away"} as it was filed
var plus: Button
var filed_button: Button
var filed_menu: PopupMenu
var tab_menu: PopupMenu
var ask: ConfirmationDialog
var _menu_tab: int = -1
var _closing: int = -1
var _shown: Array = []                # what the row was last built from

func setup(editor) -> void:
	m = editor
	name = "WorkshopTabs"
	add_theme_constant_override("h_separation", 4)
	add_theme_constant_override("v_separation", 4)
	filed_menu = PopupMenu.new()
	m._add_subwindow(filed_menu)
	filed_menu.id_pressed.connect(open_filed)
	tab_menu = PopupMenu.new()
	m._add_subwindow(tab_menu)
	tab_menu.id_pressed.connect(func(id): duplicate_tab(_menu_tab) if id == DUPLICATE else close_tab(_menu_tab))
	ask = ConfirmationDialog.new()
	ask.title = "Case Workshop"
	ask.ok_button_text = "Close it"      # approved by Michael, Dec 23
	ask.cancel_button_text = "Keep it"   # approved by Michael, Dec 23
	m._add_subwindow(ask)
	ask.confirmed.connect(func(): _close(_closing))

# ------------------------------------------------------------ what's kept

## Read back from the draft, or from a canvas saved before tabs.
func load_draft(draft: Dictionary, view: Dictionary) -> void:
	filed_canvases = draft.get("filed_canvases", {}).duplicate()
	open = 0
	if draft.has("tabs"):
		tabs = draft.tabs.map(func(t): return t.duplicate())
		open = clampi(int(draft.get("open", 0)), 0, tabs.size() - 1)
	elif draft.has("canvas"):
		var files: Dictionary = draft.get("files", {})
		tabs = CanvasTabs.split(view, draft.canvas).map(func(t):
			return {"root": t.root, "canvas": t.canvas, "put_away": draft.get("put_away", {}).duplicate(),
				"files": {t.root: files[t.root]} if files.has(t.root) else {}})
		for i in tabs.size():
			if tabs[i].root == draft.get("root", ""):
				open = i
	else:
		tabs = [{}]
	_shown = []

func save_draft() -> Dictionary:
	keep()
	return {"tabs": tabs.map(func(t):
			var kept: Dictionary = t.duplicate()
			for field in ["undo", "badges", "graded"]:
				kept.erase(field)
			return kept),
		"open": open, "filed_canvases": filed_canvases.duplicate(), "filed_answers": m.filed_answers.duplicate(true)}

## The open tab's entry, brought up to date.
func keep() -> void:
	tabs[open] = {"root": m.case_root, "canvas": m.board.export_data(), "files": m.files.duplicate(), "put_away": m.canvas.put_away.duplicate(),
		"undo": m._undo, "view": tabs[open].get("view", []), "badges": m.canvas.badges, "graded": tabs[open].get("graded", [])}

## What the badges were worked out on: they hold until the case changes or anything happens in the town.
func graded_on() -> Array:
	return [m.board.version, m.board.nodes.size(), m.board.links.size(), m.g.board.size(), m.g.w.dlog.entries.size()]

# ------------------------------------------------------------ opening and closing

func show_tab(i: int) -> void:
	if i == open or i < 0 or i >= tabs.size():
		return
	leave()
	open = i
	_load()

## Before another tab opens.
func leave() -> void:
	keep()
	tabs[open]["view"] = [m.canvas.zoom, m.canvas.pan]

func _load() -> void:
	var tab: Dictionary = tabs[open]
	m.load_canvas(tab)
	m.say("")
	m.refresh()
	if not tab.get("graded", []).is_empty() and tab.graded == graded_on():
		m.show_badges(tab.badges)   # nothing's changed since: grading takes a second or more
		m.juror_timer.stop()
	refresh()
	var seen: Array = tab.get("view", [])
	if seen.size() == 2:
		m.canvas.zoom = seen[0]
		m.canvas.pan = seen[1]
	else:
		m._fit_initial_view()
	m.canvas.queue_redraw()

## A tab after the open one (or at the end), and open it.
func add_tab(tab: Dictionary = {}, beside: bool = false) -> void:
	leave()
	open = open + 1 if beside else tabs.size()
	tabs.insert(open, tab)
	_load()

## "+": another case, blank.
func new_tab() -> void:
	if not _locked():
		add_tab()

func duplicate_tab(i: int) -> void:
	if i < 0 or i >= tabs.size() or _locked():
		return
	show_tab(i)
	keep()
	add_tab({"root": tabs[i].root, "canvas": tabs[i].canvas.duplicate(true), "put_away": tabs[i].put_away.duplicate()}, true)   # not filed

## Close a tab, asking first if anything in it would be lost (Michael, Dec 23).
func close_tab(i: int) -> void:
	if i < 0 or i >= tabs.size() or _locked():
		return
	var why: String = _would_lose(i)
	if why == "":
		_close(i)
		return
	_closing = i
	ask.dialog_text = why
	ask.popup_centered()

func _close(i: int) -> void:
	if i < 0 or i >= tabs.size():
		return
	if i != open:
		tabs.remove_at(i)
		open -= 1 if i < open else 0
		m._session_changed()
		return
	tabs.remove_at(i)
	if tabs.is_empty():
		tabs = [{}]
	open = mini(i, tabs.size() - 1)
	_load()

func _would_lose(i: int) -> String:
	if i == open:
		keep()
	var tab: Dictionary = tabs[i]
	if tab.get("canvas", {}).is_empty():
		return ""
	var model = CanvasTabs._model(m.board.view, tab.canvas)
	var number: int = number_of(i)
	if number <= 0:
		var root: String = tab.root
		return "" if model.nodes.size() == 1 and preload("res://ui/workshop_undo.gd")._blank(model, root) else CLOSE_UNFILED
	return "" if same_case(model.compile(tab.root), m.g.board[number - 1].get("workshop_case", {})) else CLOSE_CHANGED

## Whether two compiled cases argue the same thing. Left out: the version, which goes up with any edit, taken back
## or not, and how the cards were nested, which differs once an old case is split or rebuilt (Quill, Dec 24).
static func same_case(a: Dictionary, b: Dictionary) -> bool:
	for field in ["conclusion", "cards", "answers", "reasons", "citations", "reading_challenges", "disputes", "faults", "trace_assessments"]:
		if a.get(field) != b.get(field):
			return false
	var sets: Array = [a, b].map(func(c):   # by what they say: their ids change on a rebuild
		var out: Array = c.get("circumstantial", []).map(func(e): return JSON.stringify([e.get("target", ""), e.get("type", ""), e.get("cards", [])]))
		out.sort()
		return out)
	return sets[0] == sets[1]

## The case tab `i` was filed as, or 0.
func number_of(i: int) -> int:
	var files: Dictionary = m.files if i == open else tabs[i].get("files", {})
	return int(files.get(m.case_root if i == open else tabs[i].get("root", ""), 0))

## During a guided step, only the case being taught is open.
func _locked() -> bool:
	var tut = m.g.get_meta("tutorial") if m.g != null and m.g.has_meta("tutorial") else null
	if tut == null or not is_instance_valid(tut) or not tut.board_gate().begins_with("workshop_"):
		return false
	m.say(tut.reason(tut.current()))
	return true

## The tab whose premise is `type`, as the menu names it (CanvasModel.menu_type), about `target`, or -1. `at` is the side they're on ("" for a type that has none).
func find_claim(target: String, type: String, at: String) -> int:
	for i in tabs.size():
		var c: Dictionary = _premise(i).get("conclusion", {})
		if m.board.menu_type(c) == type and str(c.get("target", "")) == target and (at == "" or str(c.get("at", at)) == at):
			return i
	return -1

func _premise(i: int) -> Dictionary:
	if i == open:
		return m.board.nodes.get(m.case_root, {})
	return tabs[i].get("canvas", {}).get("nodes", {}).get(tabs[i].get("root", ""), {})

# ------------------------------------------------------------ filed cases

## Case `number` was just filed from the open tab: its canvas is kept, so it can be opened again as it was.
func filed(number: int, previous: int) -> void:
	if previous != number:
		filed_canvases.erase(str(previous))   # a later filing took its place
	filed_canvases[str(number)] = {"root": m.case_root, "canvas": m.board.export_data(), "put_away": m.canvas.put_away.duplicate()}

## The numbers of the filed cases that stand, newest first.
func filed_numbers() -> Array:
	var out: Array = []
	for c in m.g.board:
		if c.get("kind", "") == "deduction" and c.has("workshop_case") and not c.get("deleted", false) and int(c.get("superseded_by", 0)) == 0:
			out.push_front(int(c.n))
	return out

func tab_with(number: int) -> int:
	for i in tabs.size():
		if number_of(i) == number:
			return i
	return -1

## Open filed case `number`: its tab if it's in one, or a new tab with it as it was filed.
func open_filed(number: int) -> void:
	var at: int = tab_with(number)
	if at >= 0:
		show_tab(at)
		return
	if number not in filed_numbers() or _locked():
		return
	var kept: Dictionary = filed_canvases.get(str(number), {})
	var missing: Array = []
	if kept.is_empty():
		kept = CanvasTabs.rebuild(m.board.view, m.g.board[number - 1].workshop_case)
		missing = kept.missing
	var tab: Dictionary = {"root": kept.root, "canvas": kept.canvas.duplicate(true), "put_away": kept.get("put_away", {}).duplicate(), "files": {kept.root: number}}
	# A blank tab in front gives way to it.
	if _would_lose(open) == "" and number_of(open) <= 0:
		tabs[open] = tab
		_load()
	else:
		add_tab(tab)
	if not missing.is_empty():
		m.say(CARDS_GONE)

func _open_filed_menu() -> void:
	if ColumnMenus.reopening(filed_menu, filed_button.get_instance_id()):
		return
	filed_menu.clear()
	for number in filed_numbers():
		filed_menu.add_item("#%d  %s%s" % [number, claim(m.g.board[number - 1].workshop_case.get("conclusion", {})), "  ·  open" if tab_with(number) >= 0 else ""], number)
	ColumnMenus.opened_by(filed_menu, filed_button)
	var at: Rect2 = filed_button.get_global_rect()
	filed_menu.position = Vector2i(at.position + Vector2(0, at.size.y))
	filed_menu.popup()

func _open_tab_menu(i: int) -> void:
	_menu_tab = i
	tab_menu.clear()
	tab_menu.add_item("Duplicate", DUPLICATE)
	tab_menu.set_item_tooltip(0, TermDefs.TIPS.tab_duplicate)
	tab_menu.add_item("Close", CLOSE)
	tab_menu.position = Vector2i(get_viewport().get_mouse_position())
	tab_menu.popup()

# ------------------------------------------------------------ the row

func claim(conclusion: Dictionary) -> String:
	if conclusion.is_empty():
		return NEW_CASE
	var target: String = str(conclusion.get("target", ""))
	return "%s %s" % [Solver.person_name(m.board.view, target), m.board.premise_text(m.board.menu_type(conclusion), target)]

## Rebuilt when what it shows changes: a click on a card comes here too.
func refresh() -> void:
	if m == null or m.board == null or m.g == null:
		return
	var numbers: Array = filed_numbers()
	var show: Array = [open, numbers]
	for i in tabs.size():
		var premise: Dictionary = _premise(i)
		var badges: Dictionary = m.canvas.badges if i == open else tabs[i].get("badges", {})
		var root: String = m.case_root if i == open else tabs[i].get("root", "")
		var strength: String = str(badges.get(root, {}).get("category", ""))
		if strength == "empty":
			strength = ""
		show.append({"who": str(premise.get("conclusion", premise.get("pick", {})).get("target", premise.get("pick", {}).get("target", ""))), "text": claim(premise.get("conclusion", {})), "strength": strength, "number": number_of(i)})
	if show == _shown:
		return
	_shown = show
	for child in get_children():
		remove_child(child)
		child.queue_free()
	for i in tabs.size():
		var face := Tab.new()
		face.show_as(show[i + 2], i == open, m.theme.default_font if m.theme != null and m.theme.default_font != null else ThemeDB.fallback_font)
		face.picked.connect(show_tab.bind(i))
		face.closed.connect(close_tab.bind(i))
		face.menu.connect(_open_tab_menu.bind(i))
		add_child(face)
	plus = m._button(self, "+", new_tab)
	plus.name = "NewTab"
	plus.tooltip_text = TermDefs.TIPS.tab_new
	filed_button = m._button(self, "Filed cases ▾", _open_filed_menu)
	filed_button.name = "FiledCases"
	filed_button.disabled = numbers.is_empty()
	filed_button.tooltip_text = TermDefs.TIPS.filed_cases
	for b in [plus, filed_button]:
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER


## One tab: a face, the premise, a dot in the strength badge's colour, a red seal once it's filed, and a cross.
class Tab extends Control:
	signal picked
	signal closed
	signal menu
	const HIGH = 40.0
	const FS = 17
	const WIDEST = 250.0   # the premise's words, cut past this
	var info: Dictionary
	var on: bool
	var font: Font
	var _words: float
	var _seal: float
	var _cross: Rect2

	func show_as(what: Dictionary, is_open: bool, use: Font) -> void:
		info = what
		on = is_open
		font = use
		_words = minf(WIDEST, ceilf(font.get_string_size(info.text, HORIZONTAL_ALIGNMENT_LEFT, -1, FS).x))
		_seal = font.get_string_size("#%d" % info.number, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 14.0 if info.number > 0 else 0.0
		var wide: float = 10.0 + (34.0 if info.who != "" else 0.0) + _words + 8.0
		wide += (20.0 if info.strength != "" else 0.0) + (_seal + 8.0 if _seal > 0.0 else 0.0)
		_cross = Rect2(wide, 8.0, 24.0, 24.0)
		custom_minimum_size = Vector2(wide + 28.0, HIGH)

	func _draw() -> void:
		var box: StyleBoxFlat = UITheme.flat(Color("e4c598") if on else Color("6d5f4a"), Color("f7d988") if on else Color("463c2e"), 2 if on else 1, 8, 0)
		box.corner_radius_bottom_left = 0
		box.corner_radius_bottom_right = 0
		if on:
			box.border_width_bottom = 0
		draw_style_box(box, Rect2(Vector2(0, 0 if on else 3), Vector2(size.x, HIGH - (0 if on else 3))))
		var ink: Color = Color("2c2720") if on else Color("e6dccb")
		var x: float = 10.0
		if info.who != "":
			_face(Vector2(x + 13.0, HIGH / 2.0 + 1.0))
			x += 34.0
		draw_string(font, Vector2(x, HIGH / 2.0 + 7.0), info.text, HORIZONTAL_ALIGNMENT_LEFT, _words + 1.0, FS, ink, TextServer.JUSTIFICATION_NONE)
		x += _words + 8.0
		if info.strength != "":
			draw_circle(Vector2(x + 6.0, HIGH / 2.0 + 1.0), 6.0, CanvasView.STRENGTH_COLORS.get(info.strength, Color("8a8378")), true, -1.0, true)
			x += 20.0
		if _seal > 0.0:
			draw_style_box(UITheme.flat(Color("7a1f1a"), Color("4d120f"), 1, 9, 0), Rect2(x, 11.0, _seal, 20.0))
			draw_string(font, Vector2(x, 26.0), "#%d" % info.number, HORIZONTAL_ALIGNMENT_CENTER, _seal, 13, Color("fbf6ea"))
		var c: Vector2 = _cross.get_center() + Vector2(0, 1)
		var bright: bool = _cross.has_point(get_local_mouse_position()) if is_inside_tree() else false
		for d in [Vector2(4.5, 4.5), Vector2(4.5, -4.5)]:
			draw_line(c - d, c + d, Color(ink, 1.0 if bright else 0.65), 2.0, true)

	func _face(at: Vector2) -> void:
		draw_circle(at, 13.0, C.npc_color(info.who).darkened(0.3), true, -1.0, true)
		var tex = UITheme.tex("art/portraits/" + info.who, 0.25)
		if tex == null:
			return
		var dims: Vector2 = tex.get_size()
		var span: float = 1.08 * dims.x
		var origin: Vector2 = Vector2(0.5 * dims.x, 0.58 * dims.x) - Vector2(span, span) / 2.0
		var points := PackedVector2Array()
		var uvs := PackedVector2Array()
		for i in 32:
			var d: Vector2 = Vector2.from_angle(TAU * i / 32.0)
			points.append(at + d * 11.5)
			uvs.append((origin + (d * 0.5 + Vector2(0.5, 0.5)) * span) / dims)
		draw_polygon(points, PackedColorArray([Color.WHITE]), uvs, tex)

	func _notification(what: int) -> void:
		if what == NOTIFICATION_MOUSE_EXIT:
			queue_redraw()

	func _get_tooltip(at: Vector2) -> String:
		return TermDefs.TIPS.tab_close if _cross.has_point(at) else info.text

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseMotion:
			queue_redraw()
		if not (event is InputEventMouseButton and event.pressed):
			return
		if event.button_index == MOUSE_BUTTON_LEFT:
			(closed if _cross.has_point(event.position) else picked).emit()
		elif event.button_index == MOUSE_BUTTON_MIDDLE:
			closed.emit()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			menu.emit()
		else:
			return
		accept_event()
