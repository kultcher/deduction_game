## The case board: one view (Places & sightings, Statements or Process) laid out as rows
## (people or places) against time, drawn with _draw(). Pan by dragging the background,
## zoom with the wheel; three levels of detail (dots and chips, one-line cards, full text).
## Hover or click a card to see its strings: who said it, whom it's about, what a
## deduction rests on. Cards can be dragged out (to the working set); deductions dragged in
## from the tray are pinned where they're dropped.
##
## Reads the layout from BoardModel and the filters from the shared CaseState, so the board
## always shows what the card list shows.
extends Control

signal card_activated(num)          # double-click: add to the working set
signal row_clicked(kind, id)        # a row label: person | place
signal laid_out                   # the cards were laid out again
signal view_changed                # pan/zoom or the initial fit changed
signal person_context_requested(id) # right-click a person's row label
signal card_context_requested(num, at)

const StandIn = preload("res://ui/stand_in.gd")
const WorkerGuard = preload("res://ui/worker_guard.gd")
const GameBoard = preload("res://game/game_board.gd")
const C = preload("res://sim/content.gd")
const CardModel = preload("res://game/card_model.gd")
const BoardModel = preload("res://game/board_model.gd")
const UITheme = preload("res://ui/theme.gd")
const BoardMarks = preload("res://ui/board_marks.gd")
const Icons = preload("res://ui/board_icons.gd")
const PortraitBadge = preload("res://ui/portrait_badge.gd")
const EvidenceContext = preload("res://ui/evidence_context.gd")
const TraceArt = preload("res://ui/trace_art.gd")
const TraceTooltip = preload("res://ui/trace_tooltip.gd")
const MurderTag = preload("res://ui/murder_tag.gd")
const TakenBack = preload("res://ui/taken_back.gd")

const HEAD_W = 132.0     # row labels (screen pixels, not zoomed)
const HEAD_H = 34.0      # time labels
const COL_W = 176.0      # world units
const CARD_W = 158.0
const CARD_H = 78.0      # option B (Michael, Nov 18): room for three lines and the "heard" line
const GAP = 7.0
const DOT = 30.0
const ROW_PAD = 10.0
const MIN_ROW = 46.0
const MIN_ROW_SCREEN = 30.0  # rows never get thinner than this on screen, so labels stay readable
const ZOOM_MIN = 0.25
const ZOOM_MAX = 2.6

var g
var state
var lay: Dictionary = {}
var zoom = 1.0
var pan = Vector2.ZERO           # world point shown at the content area's top-left
var row_y = {}                   # row id -> world y
var row_h = {}                   # row id -> world height
var col_x = {}                   # col key -> world x
var world_size = Vector2.ZERO
var _items: Array = []           # drawn items: {rect (screen), n, item index, pinned}
var _row_hits: Array = []        # {rect, row}
var _fold_hits: Array = []       # {rect, n}: the strips that open and close a nomination
var _slip_hits: Array = []       # {rect, it}: where a folded card is also about someone else
var _extra_hits: Array = []      # {rect, count}: the "+n" unknowns badges (Places by place)
var context_numbers: Dictionary = {}
var _hover = 0                   # card number under the mouse
var _panning = false
var _moving_pin = 0
var _press_pos = Vector2.ZERO
var _font: Font
var _plaque_font: Font
var _card_font: Font   # the cards' own face (Michael, Nov 29); _font stays for the board's chrome
var _ink: Color
var _cards_tex: Array = []
var _role_tex = {}
var _fitted = false
var _fit_pending = false
var right_cover: float = 0.0     # screen px of the board's right side under the Workshop sheet

func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_CLICK
	tooltip_text = " "   # non-empty so _get_tooltip is asked
	_font = UITheme.serif()
	_card_font = UITheme.card_font()
	_plaque_font = UITheme.plaque_font()
	_ink = UITheme.color("ink")
	for i in range(1, 17):
		var t = UITheme.tex("ui/cards/card_%02d" % i, 0.5)
		if t != null:
			_cards_tex.append(t)

func setup(game, st) -> void:
	g = game
	state = st
	_fitted = false
	rebuild()

func board_view() -> String:
	return state.view if state.view in CardModel.VIEWS else "places"

## Recompute the layout from the current filters (call when cards, view or filters change).
func rebuild() -> void:
	if g == null:
		return
	context_numbers = EvidenceContext.numbers(g)
	var cards: Array = state.apply(g)
	cards += g.board.filter(func(c): return c.get("kind", "") == "deduction" and not c.get("deleted", false) and (g.show_hidden or not c.get("hidden", false)) and c.get("pins", {}).has(board_view()))
	var ctx = {"day": g.w.day, "phase": GameBoard._phase_now(g), "rows_by": state.rows_by,
		"people": g.w.npcs.map(func(n): return {"id": n.id, "name": n.name, "alive": n.alive}),
		"blocks": C.BLOCKS.keys(), "hide_unselected": state.hide_unselected, "selected_people": state.people.keys(),
		"selected_blocks": state.places.keys().map(func(key): return key if C.BLOCKS.has(key) else g.w.loc_block(key)),
		"presence": presence(g), "nominations": g.nomination_cards, "nomination_open": state.nomination_open}
	lay = BoardModel.layout(cards, board_view(), ctx)
	_measure()
	_schedule_initial_fit()
	queue_redraw()
	laid_out.emit()

## Shows today, as the board does when it first opens: once it's laid out, since just before that it has no size to fit to and shows the
## whole case, tiny.
func fit_as_opened() -> void:
	_fitted = false
	_schedule_initial_fit()

func _schedule_initial_fit() -> void:
	if g == null or _fitted or _fit_pending or not is_visible_in_tree():
		return
	_fit_pending = true
	_fit_after_layout.call_deferred()

func _fit_after_layout() -> void:
	await get_tree().process_frame
	_fit_pending = false
	if g != null and not _fitted and is_visible_in_tree() and size.x > HEAD_W:
		fit_day(g.w.day)

## Row heights grow with the busiest cell; places rows hold dots, others hold cards.
## After "Fit day", rows are only as tall as the days in view need, and follow the view as it moves (Michael, Dec 26).
var _to_view: bool = false
var _measured_for: Array = []    # the columns they were last sized to

func _cols_in_view() -> Array:
	var left: float = pan.x
	var right: float = pan.x + _visible_rect().size.x / zoom
	return lay["cols"].filter(func(c): return col_x[c["key"]] + COL_W > left + 24.0 and col_x[c["key"]] < right - 24.0).map(func(c): return c["key"])

## Size the rows again if other columns have come into view, keeping the row at the top where it is.
func _follow_view() -> void:
	if not _to_view or lay.get("view", "") == "places" or _cols_in_view() == _measured_for:
		return
	var top_row: String = ""
	for r in lay["rows"]:
		if row_y[r["id"]] <= pan.y + 1.0:
			top_row = r["id"]
	var into: float = pan.y - row_y.get(top_row, 0.0)
	_measure()
	if top_row != "":
		pan.y = row_y[top_row] + minf(into, maxf(0.0, row_h[top_row] - 1.0))
	_clamp_pan()

func _measure() -> void:
	row_y.clear()
	row_h.clear()
	col_x.clear()
	var x = 0.0
	for c in lay["cols"]:
		col_x[c["key"]] = x
		x += COL_W
	var sizing: Array = lay["cols"].map(func(c): return c["key"])
	if _to_view and lay["view"] != "places":
		sizing = _cols_in_view()
	_measured_for = sizing
	var per_line = maxi(1, int((COL_W - 8.0) / (DOT + 6.0)))
	var y = 0.0
	for r in lay["rows"]:
		var most = 0
		var tall: float = 0.0
		for c in lay["cols"]:
			var ck: String = "%s|%s" % [r["id"], c["key"]]
			if c["key"] in sizing:
				tall = maxf(tall, _stack_h(ck, lay["cells"].get(ck, []).size()))
			most = maxi(most, lay["cells"].get(ck, []).size() + (1 if lay.get("extras", {}).has(ck) else 0))
		var h = maxf(MIN_ROW, MIN_ROW_SCREEN / zoom)
		if lay["view"] == "places":
			h = maxf(h, ceil(float(most) / per_line) * (DOT + 18.0) + ROW_PAD)
		else:
			h = maxf(h, tall + ROW_PAD)
		row_y[r["id"]] = y
		row_h[r["id"]] = h
		y += h
	world_size = Vector2(x, y)

# ---------------------------------------------------------------- navigation

func _content_rect() -> Rect2:
	return Rect2(Vector2(HEAD_W, HEAD_H), size - Vector2(HEAD_W, HEAD_H))

## The part of the content area the player can see: the Workshop sheet covers the right of it
## (Michael, Nov 28: with the sheet out, the latest columns couldn't be panned into view).
func _visible_rect() -> Rect2:
	var cr: Rect2 = _content_rect()
	cr.size.x = maxf(cr.size.x - right_cover, minf(cr.size.x, 160.0))
	return cr

## How much of the board's right side the Workshop sheet covers; the pan clamp, the fits and
## the day in view all go by what's left.
func set_right_cover(px: float) -> void:
	px = maxf(px, 0.0)
	if is_equal_approx(px, right_cover):
		return
	right_cover = px
	_clamp_pan()
	queue_redraw()
	view_changed.emit()

func to_screen(p: Vector2) -> Vector2:
	return Vector2(HEAD_W, HEAD_H) + (p - pan) * zoom

func to_world(s: Vector2) -> Vector2:
	return (s - Vector2(HEAD_W, HEAD_H)) / zoom + pan

func _clamp_pan() -> void:
	var view = _visible_rect().size / zoom
	pan.x = clampf(pan.x, -view.x * 0.5, maxf(0.0, world_size.x - view.x * 0.5))
	pan.y = clampf(pan.y, -view.y * 0.25, maxf(0.0, world_size.y - view.y * 0.5))

func zoom_at(screen: Vector2, factor: float) -> void:
	_fitted = true
	var before = to_world(screen)
	zoom = clampf(zoom * factor, ZOOM_MIN, ZOOM_MAX)
	_measure()
	pan = before - (screen - Vector2(HEAD_W, HEAD_H)) / zoom
	_clamp_pan()
	_follow_view()
	queue_redraw()
	view_changed.emit()

## Show a day's four time slots (morning to night) across the board.
func fit_day(d: int) -> void:
	_fitted = true
	# A day, with the night before it (where last night's readings and sightings sit).
	var keys: Array = lay.get("cols", []).filter(func(c): return c["day"] == d or (c["day"] == d - 1 and c["phase"] == C.NIGHT)).map(func(c): return c["key"])
	if keys.is_empty():
		fit_all()
		return
	var x0: float = col_x[keys[0]]
	var span = COL_W * maxf(5.0, keys.size())
	var cr = _visible_rect()
	zoom = clampf(cr.size.x / (span + 20.0), ZOOM_MIN, ZOOM_MAX)
	_to_view = true
	pan = Vector2(x0 - 10.0, 0)
	_measure()
	_clamp_pan()
	queue_redraw()
	view_changed.emit()

func fit_all() -> void:
	_fitted = true
	_to_view = false
	var cr = _visible_rect()
	if world_size.x <= 0:
		return
	zoom = clampf(minf(cr.size.x / (world_size.x + 20.0), cr.size.y / (world_size.y + 20.0)), ZOOM_MIN, ZOOM_MAX)
	_measure()
	zoom = clampf(minf(cr.size.x / (world_size.x + 20.0), cr.size.y / (world_size.y + 20.0)), ZOOM_MIN, ZOOM_MAX)
	_measure()
	pan = Vector2(-10, -10)
	queue_redraw()
	view_changed.emit()

## Fit the selected card (all its places on the board).
func fit_selection() -> void:
	_fitted = true
	if _to_view:   # its row's place depends on every day until the view is there
		_to_view = false
		_measure()
	var r: Rect2 = _selection_bounds()
	if r.size == Vector2.ZERO:
		return
	var cr = _visible_rect()
	zoom = clampf(minf(cr.size.x / r.size.x, cr.size.y / maxf(r.size.y, 1.0)), ZOOM_MIN, 1.6)
	_measure()   # rows have a least height on screen, so a new zoom can move them
	pan = _selection_bounds().position
	queue_redraw()
	view_changed.emit()

## Where the selected card is on the board, with a margin: each place it's drawn, down its stack, and not the slips that
## only lead to it (Codex on #1530).
func _selection_bounds() -> Rect2:
	var out := Rect2()
	for ck in lay.get("cells", {}):
		var row: String = ck.get_slice("|", 0)
		var col: String = ck.get_slice("|", 1)
		if not row_y.has(row) or not col_x.has(col):
			continue
		var idxs: Array = lay["cells"][ck]
		for k in idxs.size():
			var it: Dictionary = lay["items"][idxs[k]]
			if it["card"] != state.selected_card or it["mark"] == "slip":
				continue
			var at := Rect2(col_x[col], row_y[row], COL_W, MIN_ROW)
			if lay["view"] != "places":
				at = Rect2(col_x[col], row_y[row] + ROW_PAD / 2.0 + _stack_h(ck, k), COL_W, _card_h(it))
			out = at if out.size == Vector2.ZERO else out.merge(at)
	return out.grow(COL_W * 0.3) if out.size != Vector2.ZERO else out

## The day whose columns are mostly in view.
func day_in_view() -> int:
	var mid = to_world(_visible_rect().get_center()).x
	for c in lay.get("cols", []):
		if col_x[c["key"]] <= mid and mid < col_x[c["key"]] + COL_W:
			return c["day"]
	return g.w.day if g != null else 1

# ---------------------------------------------------------------- drawing

func _lod() -> int:
	return 0 if zoom < 0.55 else (1 if zoom < 1.3 else 2)

func _draw() -> void:
	if WorkerGuard.stands_in(self):
		return
	_items = []
	_row_hits = []
	_extra_hits = []
	_fold_hits = []
	_slip_hits = []
	draw_rect(Rect2(Vector2.ZERO, size), UITheme.color("bg"))
	if lay.is_empty():
		return
	var cr = _content_rect()
	# Related day tints, darker nights, and clear boundaries for every timeframe.
	for r in lay["rows"]:
		var y0 = to_screen(Vector2(0, row_y[r["id"]])).y
		var hh = row_h[r["id"]] * zoom
		if y0 + hh < cr.position.y or y0 > size.y:
			continue
		if lay["rows"].find(r) % 2 == 1:
			draw_rect(Rect2(cr.position.x, y0, cr.size.x, hh), UITheme.color("panel_alt"))
		if state.selected_person == r["id"] or (state.people.has(r["id"]) or state.places.has(r["id"])):
			draw_rect(Rect2(cr.position.x, y0, cr.size.x, hh), Color(0.95, 0.83, 0.52, 0.06))
	for c in lay["cols"]:
		var x0 = to_screen(Vector2(col_x[c["key"]], 0)).x
		var w = COL_W * zoom
		if x0 + w < cr.position.x or x0 > size.x:
			continue
		draw_rect(Rect2(x0, cr.position.y, w, cr.size.y), Icons.phase_shade(c["phase"]))
		var day_start = c["phase"] == C.MORNING or c["key"] == lay["cols"][0]["key"]
		draw_line(Vector2(x0, cr.position.y), Vector2(x0, size.y), UITheme.color("border").darkened(0.2) if day_start else Color(0.67, 0.64, 0.56, 0.42), 2.0 if day_start else 1.2)
		if c["key"] == lay["cols"].back()["key"]:
			draw_line(Vector2(x0 + w, cr.position.y), Vector2(x0 + w, size.y), Color(0.67, 0.64, 0.56, 0.42), 1.2)
	# Where the player was each phase, and their lookouts: the phases they saw in full (Nov 30).
	for pkey in lay.get("presence", {}):
		var pparts: PackedStringArray = pkey.split("|")
		if row_y.has(pparts[0]) and col_x.has(pparts[1]):
			var tl: Vector2 = to_screen(Vector2(col_x[pparts[1]], row_y[pparts[0]]))
			# Clipped to the board, and not drawn as a sliver when the cell is nearly scrolled away.
			var pr: Rect2 = Rect2(tl, Vector2(COL_W, row_h[pparts[0]]) * zoom).intersection(cr)
			if pr.size.x > 24.0 and pr.size.y > 12.0:   # no slivers at the board's edge
				_draw_presence(pr, str(lay["presence"][pkey]))
	# Items.
	var by_cell: Dictionary = lay["cells"]
	for key in by_cell:
		var parts = key.split("|")
		var row: String = parts[0]
		var col: String = parts[1]
		if not row_y.has(row) or not col_x.has(col):
			continue
		var idxs: Array = by_cell[key]
		if lay["view"] == "places":
			# Conversations bridge the dots they're about; everything else takes a slot.
			var slot: int = 0
			var drawn: Dictionary = {}   # who -> dot centre (world), first dot per person
			var convos: Array = []
			var dots: Array = []
			for k in range(idxs.size()):
				var it: Dictionary = lay["items"][idxs[k]]
				if it["mark"] == "convo":
					convos.append(it)
				else:
					dots.append(it)
			# Two people seen talking sit side by side on one line, so the conversation's node
			# lands between them rather than between two lines (playtest 73956).
			var pairs: Array = []
			for cv in convos:
				pairs.append(g.board[cv["card"] - 1].get("subject", []))
			for di in dot_order(dots.map(func(d): return d["who"]), pairs, _per_line()):
				var it: Dictionary = dots[di]
				_draw_dot(it, row, col, slot)
				if it["who"] != "" and not drawn.has(it["who"]):
					drawn[it["who"]] = _dot_center(row, col, slot)
				slot += 1
			var done: Dictionary = {}
			var stacked: Dictionary = {}   # anchor -> count: several reports of one talk fan out
			for it2 in convos:
				if done.has(it2["card"]):
					continue
				done[it2["card"]] = true
				var subj: Array = g.board[it2["card"] - 1].get("subject", [])
				var anchors: Array = subj.filter(func(p): return drawn.has(p)).map(func(p): return drawn[p])
				var at: Vector2
				if anchors.size() >= 2 and is_equal_approx(anchors[0].y, anchors[1].y):
					at = (anchors[0] + anchors[1]) / 2.0 - Vector2(0, DOT * 0.5)
				elif anchors.size() >= 2:
					# Still split over two lines (a crowded cell): mark the upper one's shoulder.
					var upper: Vector2 = anchors[0] if anchors[0].y < anchors[1].y else anchors[1]
					at = upper + Vector2(DOT * 0.42, -DOT * 0.42)
				elif anchors.size() == 1:
					at = anchors[0] + Vector2(DOT * 0.42, -DOT * 0.42)
				else:
					at = _dot_center(row, col, slot)
					slot += 1
				var ak: String = "%d,%d" % [int(at.x), int(at.y)]
				var nth: int = int(stacked.get(ak, 0))
				stacked[ak] = nth + 1
				_draw_convo(it2, at + Vector2(DOT * 0.56 * nth, 0))
			var extra: int = int(lay.get("extras", {}).get(key, 0))
			if extra > 0:
				_draw_extras(extra, _dot_center(row, col, slot))
		else:
			for k in range(idxs.size()):
				_draw_card_item(lay["items"][idxs[k]], row, col, k)
	# Deductions pinned to this view.
	for n in lay.get("pinned", []):
		_draw_pinned(n)
	# Headers over the content, then the strings on top (they run to the row labels).
	_draw_headers()
	var focus_n = _hover if _hover > 0 else state.selected_card
	if focus_n > 0:
		_draw_strings(focus_n)
	if lay["items"].is_empty() and lay.get("pinned", []).is_empty():
		var msg = state.status_text(g, 0) if state.is_filtered() else "Nothing on this board yet."
		draw_multiline_string(_font, cr.position + Vector2(20, 40), msg, HORIZONTAL_ALIGNMENT_LEFT, cr.size.x - 40, 15, -1, UITheme.color("accent"))

func _item_rect(row: String, col: String, k: int) -> Rect2:
	var ck: String = "%s|%s" % [row, col]
	var p = Vector2(col_x[col] + (COL_W - CARD_W) / 2.0, row_y[row] + ROW_PAD / 2.0 + _stack_h(ck, k))
	var it: Dictionary = lay["items"][lay["cells"][ck][k]]
	var inset: float = INSET if it.has("nomination") and it["mark"] != "slip" else 0.0
	return Rect2(to_screen(p + Vector2(inset, 0)), Vector2(CARD_W - inset, _card_h(it)) * zoom)

## A nomination's card is taller, for the votes for and against.
const NOMINATION_H = 142.0
const FOLD_H = 18.0
const SLIP_H = 22.0
const INSET = 10.0       # a card filed during a nomination sits in from its nomination's edge

func _card_h(it: Dictionary) -> float:
	if it["mark"] == "slip":
		return SLIP_H
	return NOMINATION_H + (FOLD_H if not it.get("inside", []).is_empty() else 0.0) if it["mark"] == "nominated" else CARD_H

## The height of a cell's first `k` cards, with the gaps after them.
func _stack_h(ck: String, k: int) -> float:
	var h: float = 0.0
	var idxs: Array = lay["cells"].get(ck, [])
	for i in mini(k, idxs.size()):
		h += _card_h(lay["items"][idxs[i]]) + GAP
	return h

func _card_tex(n: int):
	return _cards_tex[(n * 7) % _cards_tex.size()] if not _cards_tex.is_empty() else null

func _draw_paper(r: Rect2, n: int, tint: Color = Color.WHITE) -> void:
	var t = _card_tex(n)
	if t != null:
		draw_texture_rect(t, r, false, tint)
	else:
		draw_rect(r, UITheme.color("paper") * tint)

func _draw_card_item(it: Dictionary, row: String, col: String, k: int) -> void:
	var n: int = it["card"]
	var card: Dictionary = g.board[n - 1]
	var r = _item_rect(row, col, k)
	var fade = UITheme.card_color(card)
	if not r.intersects(Rect2(Vector2.ZERO, size)):
		return
	if it["mark"] == "slip":
		_draw_slip(it, r, fade)
		return
	if it.has("nomination"):   # tied to its nomination by a line down the side
		var gx0: float = r.position.x - INSET * 0.6 * zoom
		draw_line(Vector2(gx0, r.position.y - GAP * zoom), Vector2(gx0, r.end.y), UITheme.color("red"), maxf(1.5, 2.5 * zoom))
	_items.append({"rect": r, "n": n})
	var selected = n == state.selected_card
	var hovered = n == _hover
	var lod = _lod()
	var src: String = card.get("source", "")
	var src_col = C.npc_color(src) if g.w.by_id.has(src) else UITheme.color("border")
	if lod == 0:
		# Overview: a chip in the speaker's colour (process: red for a nomination, dark for a death).
		var chip = UITheme.color("paper").darkened(0.05)
		match it["mark"]:
			"nominated":
				chip = UITheme.color("red")
		if card.get("kind", "") in ["death", "execution"]:
			chip = Color(0.25, 0.22, 0.24)
		draw_rect(r, chip * fade)
		draw_rect(Rect2(r.position, Vector2(maxf(3.0, 6.0 * zoom), r.size.y)), src_col * fade)
	else:
		_draw_card_face(it, card, n, r, fade, lod, src_col)
	if selected or hovered:
		draw_rect(r.grow(2), UITheme.color("string") if selected else UITheme.color("accent"), false, 2.0)
	if n in _staged():
		draw_circle(r.position + Vector2(r.size.x - 4, 4), 4, UITheme.color("accent"))
	elif n in _staged("staged_elsewhere"):   # in another Workshop tab (Michael, Dec 23)
		draw_circle(r.position + Vector2(r.size.x - 4, 4), 4.5, Color(0.2, 0.17, 0.12, 0.6))
		draw_arc(r.position + Vector2(r.size.x - 4, 4), 4, 0, TAU, 24, UITheme.color("accent"), 1.5, true)

## On the row of someone a folded card is also about: how many there are, and whose nomination has them. A click goes there.
func _draw_slip(it: Dictionary, r: Rect2, fade: Color) -> void:
	_slip_hits.append({"rect": r, "it": it})
	draw_style_box(UITheme.flat(UITheme.color("paper_dim") * fade, UITheme.color("border"), 1, 3, 0), r)
	if _lod() > 0:
		var nominee: String = str(g.board[it["nomination"] - 1].get("nominee", ""))
		var fs: int = UITheme.card_size(clampf(10.5 * zoom, 8, 21))
		_draw_fitted(slip_label(it["cards"].size(), g.w.by_id[nominee].name if g.w.by_id.has(nominee) else "?"), r.position + Vector2(6, 2) * zoom, r.size.x - 12 * zoom, fs, 1, _ink * fade)

func _open_slip(it: Dictionary) -> void:
	state.open_nominations[it["nomination"]] = true
	rebuild()
	state.select_card(it["cards"][0])
	fit_selection()

## A card at reading zoom (option B, Michael, Nov 18): the speaker's colour bar on the
## left; a gutter down the right with the kind icon on top and the role or place icon
## below; badges as tabs along the top edge; the text, cut to the lines that fit and ended
## with "…"; and, at the detail zoom only, the "heard" line along the bottom.
func _draw_card_face(it: Dictionary, card: Dictionary, n: int, r: Rect2, fade: Color, lod: int, src_col: Color) -> void:
	draw_rect(Rect2(r.position + Vector2(3, 4) * zoom, r.size), Color(0, 0, 0, 0.35) * fade)  # shadow
	_draw_paper(r, n, fade)
	# The speaker's colour as a bar across the top (Michael, Nov 18).
	var bar_h: float = 6.0 * zoom
	draw_rect(Rect2(r.position + Vector2(6, 5) * zoom, Vector2(r.size.x - 12 * zoom, bar_h)), UITheme.ink_of(src_col) * fade)
	var names = {}
	for m in g.w.npcs:
		names[m.id] = m.name
	# Every zoom shows the fewest words; the full sentence is the hover tooltip (Michael, Nov 18).
	var text = CardModel.short_text(card, names)
	# A reading about a block's residents (the Surveyor's) names who lives there (Nov 30).
	var residents: String = residents_line(card, g.w)
	if residents != "" and not text.contains("\n"):
		text += "\n" + residents
	if it["mark"] == "nominated":   # the votes are listed below, so the count goes
		text = CardModel.nomination_head(card, func(id): return names.get(id, id))
	# The card text, 2px up from 13.5 once the card face was in (Michael, Nov 29).
	# Almendra since Dec 19 (Michael), in place of Dumbledor.
	var fs = UITheme.card_size(clampf(15.5 * zoom, 14, 30))
	var small = UITheme.card_size(clampf(10.0 * zoom, 9, 20))
	var tab_fs = int(clampf(10.0 * zoom, 9, 20))   # the badges stay in the serif
	var pad: float = 6.0 * zoom
	var tx: float = r.position.x + 10 * zoom
	var icon_s: float = 18.0 * zoom
	# The gutter: kind icon on top, role or place icon below.
	var icon = _icon_for(card, it)
	var kind = Icons.kind_for(card)
	var kind_icon = Icons.texture(kind)
	var gx: float = r.end.x - pad - icon_s
	var gy: float = r.position.y + pad + bar_h
	var gutter: float = 0.0
	# A gift reading shows who told it, as a small round portrait above the role icon,
	# in place of the generic reading eye (Michael, Nov 18).
	if kind == "reading" and g.w.by_id.has(src_id(card)):
		if _draw_face(src_id(card), Vector2(gx, gy) + Vector2(icon_s, icon_s) / 2, icon_s * 0.62, fade):
			kind_icon = null
			gy += icon_s * 1.24 + 3 * zoom
			gutter = icon_s + pad
	for tex in [kind_icon, icon]:
		if tex == null:
			continue
		var tint: Color = ((UITheme.color("red").darkened(0.1) if kind == "accusation" else _ink) * fade) if tex == kind_icon else fade
		draw_texture_rect(tex, Rect2(Vector2(gx, gy), Vector2(icon_s, icon_s * tex.get_height() / tex.get_width())), false, tint)
		gy += icon_s + 4 * zoom
		gutter = icon_s + pad
	# Badges as tabs along the top edge.
	var bx: float = tx
	for bdg in _badges(card, n):
		bx += _draw_tab(Vector2(bx, r.position.y + tab_fs * 0.55), bdg[0], bdg[1], tab_fs, fade) + 3 * zoom
	# A case taken back in public is struck through (Michael, Nov 18), and so is what someone told under a gift they've since
	# taken back (Michael, Dec 24).
	if card.get("withdrawn", false) or TakenBack.day_of(g.w, card) > 0:
		draw_line(Vector2(r.position.x + pad, r.get_center().y), Vector2(r.end.x - pad, r.get_center().y), _ink * fade, maxf(1.5, 2.0 * zoom))
	var heard: String = _heard_line(card) if lod == 2 and it["mark"] != "nominated" else ""
	var heard_h: float = small * 1.5 if heard != "" else 0.0
	var width: float = r.size.x - 20 * zoom - gutter
	var top: float = r.position.y + pad + bar_h
	var votes_h: float = _draw_votes(it, card, r, fade) + _draw_fold(it, r, fade) if it["mark"] == "nominated" else 0.0
	var max_lines: int = maxi(1, int(floor((r.end.y - pad - heard_h - votes_h - top) / _card_font.get_height(fs))))
	# A second line after "\n" is a reminder (the Seer's "(Marked or Red Herring?)"), in the
	# small type below the main text, so it fits beside the gutter (Michael, Nov 19).
	var note: String = ""
	if text.contains("\n"):
		note = text.get_slice("\n", 1)
		text = text.get_slice("\n", 0)
	# Reserve room for the reminder: the main text gives up a line if it must, and the reminder
	# is left out when even that doesn't fit, so nothing spills off the card (Codex on #294).
	var main_lines: int = mini(max_lines, 2) if note != "" else max_lines
	# A main text of one line keeps only that one, so a long reminder (a Coroner's list) has the rest.
	if note != "" and _card_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= width * 0.97:
		main_lines = mini(max_lines, 1)
	var note_lines: int = 0
	if note != "":
		var room: float = r.end.y - pad - heard_h - top
		note_lines = int(floor((room - main_lines * _card_font.get_height(fs)) / _card_font.get_height(small)))
		if note_lines < 1 and main_lines > 1:
			main_lines -= 1
			note_lines = int(floor((room - main_lines * _card_font.get_height(fs)) / _card_font.get_height(small)))
	_draw_fitted(text, Vector2(tx, top), width, fs, main_lines, _ink * fade)
	if note != "" and note_lines >= 1:
		var note_top: float = top + main_lines * _card_font.get_height(fs)
		_draw_fitted(note, Vector2(tx, note_top), width, small, note_lines, UITheme.color("ink_soft") * fade)
	if heard != "":
		_draw_fitted(heard, Vector2(tx, r.end.y - pad - _card_font.get_height(small)), width, small, 1, UITheme.color("ink_soft") * fade)

## Badges a card carries (names approved by Michael, Nov 18): "private" (told to you
## privately), "in confidence" (you promised to keep it quiet), "context" (background that
## can't establish guilt alone), and "tavern gossip" (unattributed rumour, which can't go
## in the Case Workshop; Michael, Dec 16). [label, colour].
## Where the player was (Nov 30): each day phase's block ("visit") and each lookout's block
## ("lookout"), as [{block, time: {day, phase}, kind}]. The phases they saw in full.
static func presence(game) -> Array:
	var out: Array = []
	for wt in game.watched:
		# Stored by name ("afternoon"), not index (Codex P2 on #667).
		var ph = wt.get("phase", 0)
		var pi: int = C.PHASES.map(func(x): return x.to_lower()).find(str(ph).to_lower()) if ph is String else int(ph)
		if pi < 0:
			continue
		out.append({"block": str(wt.get("block", "")), "time": {"day": int(wt.get("day", 0)), "phase": pi}, "kind": "visit"})
	for c in game.board:
		if c.get("source", "") == "player" and (str(c.get("kind", "")) == "vigil" or bool(c.get("vigil", false))):
			for m in CardModel.place_markers(c):
				out.append({"block": str(m.get("block", "")), "time": m["time"], "kind": "lookout"})
				break
	return out

## The outline round a cell the player saw in full (ui/board_marks.gd; Limner, Nov 30).
func _draw_presence(r: Rect2, kind: String) -> void:
	BoardMarks.draw_presence_outline(self, r, kind, zoom)

## "Residents: …" for a reading about a block's residents, or "" (the dead marked †).
static func residents_line(card: Dictionary, w) -> String:
	if not (str(card.get("kind", "")) in ["info", "report"]) or not C.has_role_def(str(card.get("role", ""))):
		return ""
	var blk: String = C.role_def(str(card.get("role", ""))).residents_block(card.get("data", {}))
	if blk == "":
		return ""
	var who: Array = w.npcs.filter(func(m): return str(m.home_block) == blk).map(func(m): return m.name + ("" if m.alive else " †"))
	return (RESIDENTS_PREFIX + ", ".join(PackedStringArray(who))) if not who.is_empty() else ""

const RESIDENTS_PREFIX = "Residents: "   # Approved by Michael (Nov 30)

## Who voted for and against, along the bottom of a nomination's card, as the coloured initials Places uses (Michael, Dec 26; the
## tooltip gives the names); returns the height it took.
func _draw_votes(it: Dictionary, card: Dictionary, r: Rect2, fade: Color) -> float:
	if str(card.get("vote_outcome", "")) == "struck":
		return 0.0
	var h: float = 68.0 * zoom
	var y: float = r.end.y - h - (FOLD_H * zoom if not it.get("inside", []).is_empty() else 0.0)
	var x: float = r.position.x + 10 * zoom
	var w: float = r.size.x - 20 * zoom
	var fs: int = UITheme.card_size(clampf(10.5 * zoom, 8, 21))
	var pv: String = str(card.get("player_vote", ""))
	for side in ["yes", "no"]:
		var ids: Array = card.get(side, []) + (["player"] if pv == side else [])
		var head: String = "For" if side == "yes" else "Against"
		draw_line(Vector2(x, y), Vector2(x + w, y), Color(_ink, 0.25) * fade, 1.0)
		var tint: Color = Color(0.2, 0.42, 0.22) if side == "yes" else UITheme.color("red").darkened(0.1)
		_draw_fitted("%s (%d)" % [head, ids.size()], Vector2(x, y + 2 * zoom), w, fs, 1, tint * fade)
		var d: float = minf(15.0, 138.0 / maxf(1.0, ids.size()) - 1.0)
		for i in ids.size():
			var c := Vector2(x + (d * 0.5 + i * (d + 1.0)) * zoom, y + 23.0 * zoom)
			var you: bool = ids[i] == "player"
			draw_circle(c, d * 0.5 * zoom, (UITheme.color("ink") if you else C.npc_color(ids[i])) * fade)
			var ifs: int = int(maxf(6.0, d * 0.62 * zoom))
			draw_string(_font, c + Vector2(-d * zoom, ifs * 0.36), "You" if you else g.w.by_id[ids[i]].name.left(1), HORIZONTAL_ALIGNMENT_CENTER, d * 2.0 * zoom, ifs if not you else int(ifs * 0.7), (UITheme.color("paper") if you else _ink) * fade)
		y += h * 0.5
	return h

## The strip along the bottom of a nomination that opens it to show what was filed during it, or folds that away.
func _draw_fold(it: Dictionary, r: Rect2, fade: Color) -> float:
	var many: int = it.get("inside", []).size()
	if many == 0:
		return 0.0
	var h: float = FOLD_H * zoom
	var strip := Rect2(r.position.x + 5 * zoom, r.end.y - h - 2 * zoom, r.size.x - 10 * zoom, h)
	draw_rect(strip, Color(_ink, 0.1) * fade)
	_fold_hits.append({"rect": strip, "n": it["card"]})
	var fs: int = UITheme.card_size(clampf(11.0 * zoom, 8, 22))
	_draw_fitted(fold_label(many, it.get("open", false)), Vector2(strip.position.x + 6 * zoom, strip.position.y + 1 * zoom), strip.size.x - 12 * zoom, fs, 1, _ink * fade)
	return h

## Wording approved (Michael, Dec 26).
static func fold_label(many: int, opened: bool) -> String:
	return "Close" if opened else "Open: %d card%s" % [many, "" if many == 1 else "s"]
static func slip_label(many: int, nominee: String) -> String:
	return "%d more in %s's nomination" % [many, nominee]

func toggle_nomination(n: int) -> void:
	if state.open_nominations.has(n):
		state.open_nominations.erase(n)
	else:
		state.open_nominations[n] = true
	rebuild()

## Every nomination with cards in it, for the button that opens or closes them all.
func foldable() -> Array:
	return lay.get("items", []).filter(func(it): return not it.get("inside", []).is_empty()).map(func(it): return it["card"])

func open_all_nominations(on: bool) -> void:
	for n in foldable():
		if on:
			state.open_nominations[n] = true
		else:
			state.open_nominations.erase(n)
	rebuild()

## A card picked somewhere else (the list, a profile, the log) opens the nomination it's folded into, and it stays open.
func show_selected() -> void:
	for it in lay.get("items", []):
		if state.selected_card in it.get("inside", []) and not it.get("open", false):
			state.open_nominations[it["card"]] = true
			rebuild()
			return

## The nights an omen may have fallen: the night after a claimed Ill-Omened was hanged, and the day that follows it.
func _omens() -> Dictionary:
	var out: Dictionary = {}
	for c in g.board:
		if c.get("kind", "") == "omen" and not c.get("deleted", false):
			out[int(c.get("from_night", c.get("day", 0)))] = c
	return out

## A gift's reading from a night (or the day after it) when the omen may have been poisoning gifts.
func _under_omen(card: Dictionary) -> bool:
	if str(card.get("kind", "")) != "info":
		return false
	var t: Dictionary = card.get("when", {})
	var d: int = int(t.get("day", -1))
	return _omens().has(d if int(t.get("phase", -1)) == C.NIGHT else d - 1)

const OMEN_TAB = "may be poisoned"   # approved (Michael, Dec 26)

func _badges(card: Dictionary, n: int) -> Array:
	var out: Array = []
	if _under_omen(card):
		out.append([OMEN_TAB, Color(0.36, 0.2, 0.42)])
	var sel: String = str(state.selected_person)
	if str(card.get("kind", "")) == "nomination" and sel != "":
		if sel in card.get("yes", []):
			out.append(["voted for", Color(0.2, 0.42, 0.22)])
		elif sel in card.get("no", []):
			out.append(["voted against", UITheme.color("red").darkened(0.15)])
	for b in CardModel.badges(card, g.confidences):
		match b:
			"tavern_gossip":
				out.append(["tavern gossip", Color(0.55, 0.38, 0.16)])
			"private":
				out.append(["private", Color(0.25, 0.42, 0.62)])
			_:
				out.append(["in confidence", UITheme.color("red").darkened(0.15)])
	# A night sighting on a murder block that night (Michael, Dec 20; ui/murder_tag.gd).
	if MurderTag.near_murder(g.w, card):
		out.append([MurderTag.LABEL, UITheme.color("red").darkened(0.35)])
	if card.get("late", false):
		out.append([CardModel.LATE_TAB, Color(0.45, 0.36, 0.55)])
	if context_numbers.has(n):
		out.append(["context", Color(0.42, 0.40, 0.36)])
	if card.get("withdrawn", false):
		out.append(["withdrawn", Color(0.38, 0.38, 0.40)])
	elif TakenBack.day_of(g.w, card) > 0:
		out.append([TakenBack.LABEL, Color(0.38, 0.38, 0.40)])
	return out

## A badge tab, its bottom edge at `at`; returns its width.
func _draw_tab(at: Vector2, label: String, col: Color, fs: int, fade: Color) -> float:
	var w: float = _font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + fs * 0.9
	var h: float = fs * 1.35
	var box := StyleBoxFlat.new()
	box.bg_color = col * fade
	box.set_corner_radius_all(maxi(2, int(fs * 0.45)))
	var rr := Rect2(at - Vector2(0, h), Vector2(w, h))
	draw_style_box(box, rr)
	draw_string(_font, Vector2(rr.position.x + fs * 0.45, rr.end.y - fs * 0.35), label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 1, 1, 0.95) * fade)
	return w

## Text wrapped to `width`, cut to `max_lines`, the last line ending in "…" when cut.
## Laid-out paragraphs are cached by text, size and width.
var _para_cache: Dictionary = {}
## The card's face for its words, the serif for its digits: the card face's 1 reads as an I, so
## "D1E" would read "DIE" (Nov 29, Dumbledor; Almendra's old-style 1 does too, so it stays: Dec 19). Digits keep the serif size the card text stands in for.
func _add_card_runs(para: TextParagraph, text: String, fs: int) -> void:
	# A point up, so the serif 1 stands as tall as the card face's D beside it (Limner).
	var digit_fs: int = maxi(1, int(round(fs * 100.0 / UITheme.card_size(100))) + 1)
	var run: String = ""
	var run_digits: bool = false
	for ch in text:
		var is_digit: bool = ch >= "0" and ch <= "9"
		if run != "" and is_digit != run_digits:
			para.add_string(run, _font if run_digits else _card_font, digit_fs if run_digits else fs)
			run = ""
		run += ch
		run_digits = is_digit
	if run != "":
		para.add_string(run, _font if run_digits else _card_font, digit_fs if run_digits else fs)

func _draw_fitted(text: String, at: Vector2, width: float, fs: int, max_lines: int, col: Color) -> void:
	var key: String = "%s|%d|%d|%d" % [text, fs, int(width), max_lines]
	var para: TextParagraph = _para_cache.get(key)
	if para == null:
		if _para_cache.size() > 600:
			_para_cache.clear()
		para = TextParagraph.new()
		_add_card_runs(para, text, fs)
		para.width = width
		para.max_lines_visible = max_lines
		para.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		para.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
		_para_cache[key] = para
	var spans: Array = _name_spans(text)
	if spans.is_empty():
		para.draw(get_canvas_item(), at, col)
		return
	# Names in their person's colour (Michael, Nov 19): draw glyph by glyph, colouring
	# those whose character falls in a name. Ink-darkened, as on the colour bar, so pale
	# roster colours stay readable on parchment.
	var ts := TextServerManager.get_primary_interface()
	var y: float = at.y
	var shown: int = para.get_line_count() if max_lines <= 0 else mini(para.get_line_count(), max_lines)
	for i in shown:
		var rid: RID = para.get_line_rid(i)
		var base := Vector2(at.x, y + para.get_line_ascent(i))
		var trim: int = ts.shaped_text_get_trim_pos(rid)
		var x: float = 0.0
		var glyphs: Array = ts.shaped_text_get_glyphs(rid)
		for gi in glyphs.size():
			if trim >= 0 and gi >= trim:
				break
			var gl: Dictionary = glyphs[gi]
			var gcol: Color = col
			for sp in spans:
				if int(gl.start) >= sp[0] and int(gl.start) < sp[1]:
					gcol = Color(sp[2], col.a)
					break
			for r in int(gl.get("repeat", 1)):
				if gl.font_rid != RID():
					ts.font_draw_glyph(gl.font_rid, get_canvas_item(), gl.font_size, base + Vector2(x, 0) + gl.offset, gl.index, gcol)
				x += gl.advance
		var epos: int = ts.shaped_text_get_ellipsis_pos(rid)
		if epos >= 0:
			var ex: float = x
			for gl in ts.shaped_text_get_ellipsis_glyphs(rid):
				if gl.font_rid != RID():
					ts.font_draw_glyph(gl.font_rid, get_canvas_item(), gl.font_size, base + Vector2(ex, 0) + gl.offset, gl.index, col)
				ex += gl.advance
		y += para.get_line_size(i).y

## [start, end, colour] for each townsperson's name in `text`, whole words only.
func _name_spans(text: String) -> Array:
	var out: Array = []
	if g == null:
		return out
	for m in g.w.npcs:
		var from: int = 0
		while true:
			var at: int = text.find(m.name, from)
			if at < 0:
				break
			var end: int = at + m.name.length()
			var before_ok: bool = at == 0 or not text[at - 1].is_valid_identifier()
			var after_ok: bool = end >= text.length() or not text[end].is_valid_identifier()
			if before_ok and after_ok:
				out.append([at, end, UITheme.ink_of(C.npc_color(m.id))])
			from = end
	return out

func _heard_line(card: Dictionary) -> String:
	var ls: Array = card.get("learned", [])
	if ls.is_empty():
		return ""
	var parts: Array = []
	for d in ls.slice(0, 3):
		var who: String = d.get("via", "")
		var nm: String = g.w.by_id[who].name if g.w.by_id.has(who) else ("you" if who in ["player", "evidence", ""] else who)
		parts.append("%s %s" % ["D%d Meeting" % d["day"] if d.get("public", false) else CardModel.time_label({"day": d["day"], "phase": d["phase"]}), nm])
	return "heard: " + "; ".join(PackedStringArray(parts))

func src_id(card: Dictionary) -> String:
	return str(card.get("source", ""))

## A person's face in a small circle with a gold ring, as in the roster (PortraitBadge's
## framing). Returns false when the person has no portrait.
func _draw_face(id: String, center: Vector2, radius: float, fade: Color) -> bool:
	var tex = UITheme.tex("art/portraits/" + id, 0.25)
	if tex == null:
		return false
	var dims: Vector2 = tex.get_size()
	var frame: Vector3 = PortraitBadge.face_frame(id, dims)
	var span: Vector2 = Vector2(dims.x, dims.x) * frame.z / dims
	var origin: Vector2 = Vector2(frame.x, frame.y) - span / 2
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	for i in 32:
		var a: float = TAU * i / 32.0
		var unit := Vector2(cos(a), sin(a))
		pts.append(center + unit * radius)
		uvs.append(origin + (unit * 0.5 + Vector2(0.5, 0.5)) * span)
	draw_colored_polygon(pts, fade, uvs, tex)
	draw_arc(center, radius, 0, TAU, 32, Color("c9a24a") * fade, maxf(1.5, 1.6 * zoom), true)
	return true

func _icon_for(card: Dictionary, it: Dictionary):
	var role: String = ""
	match card.get("kind", ""):
		"info", "claim", "claim_withdrawn":
			role = card.get("role", "")
		"hint":
			return UITheme.tex("ui/roles/unknown", 0.12)
		"death":
			return UITheme.tex("ui/raven", 0.15)
		"quiet":
			return UITheme.tex("ui/moon", 0.18)
		"execution":
			return UITheme.tex("ui/wax_seal", 0.2)
	if role != "" and C.ROLES.has(role):
		return UITheme.tex("ui/roles/" + role, 0.1)
	return null

## The people you saw at a block but couldn't make out: a "+n" badge after its dots, as on the
## town view (Michael, Nov 29). Bookkeeping only: it isn't a card and can't be cited.
func _draw_extras(count: int, at: Vector2) -> void:
	var c = to_screen(at)
	var r: float = DOT * 0.36 * zoom
	if r < 3.0:
		return
	draw_circle(c, r, UITheme.color("red"))
	draw_arc(c, r, 0, TAU, 20, UITheme.color("border"), 1.5)
	var fs: int = int(r * 1.0)
	if fs >= 6:
		draw_string(_font, Vector2(c.x - r, c.y + fs * 0.36), "+%d" % count, HORIZONTAL_ALIGNMENT_CENTER, r * 2.0, fs, UITheme.color("paper"))
	_extra_hits.append({"rect": Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0), "count": count})

static func extras_tip(count: int) -> String:
	if count == 1:
		return "1 additional person was there; you don't know who."
	return "%d additional people were there; you don't know who." % count

static func _per_line() -> int:
	return maxi(1, int((COL_W - 8.0) / (DOT + 6.0)))

## The order to draw a cell's dots in, as indices into `whos` (each dot's person, "" for none):
## talking pairs first (the first dots of the two people in one of `pairs`, a conversation's
## subject), each pair side by side, then everyone else in the given order. A pair that would
## straddle a line break waits behind an unpaired dot when there is one (playtest 73956).
static func dot_order(whos: Array, pairs: Array, per_line: int) -> Array:
	var first: Dictionary = {}   # who -> index of their first dot
	for i in range(whos.size()):
		if whos[i] != "" and not first.has(whos[i]):
			first[whos[i]] = i
	var partner: Dictionary = {}   # index -> partner's index
	for p in pairs:
		if p.size() >= 2 and first.has(p[0]) and first.has(p[1]) and p[0] != p[1]:
			var a: int = first[p[0]]
			var b: int = first[p[1]]
			if not partner.has(a) and not partner.has(b):
				partner[a] = b
				partner[b] = a
	var out: Array = []
	var placed: Dictionary = {}
	var singles: Array = range(whos.size()).filter(func(k): return not partner.has(k))
	for i in range(whos.size()):
		if not partner.has(i) or placed.has(i):
			continue
		if per_line > 1 and out.size() % per_line == per_line - 1:
			for k in singles:
				if not placed.has(k):
					out.append(k)
					placed[k] = true
					break
		out.append(i)
		out.append(partner[i])
		placed[i] = true
		placed[partner[i]] = true
	for k in singles:
		if not placed.has(k):
			out.append(k)
	return out

func _dot_center(row: String, col: String, k: int) -> Vector2:
	var per_line = _per_line()
	return Vector2(col_x[col] + 4.0 + (k % per_line) * (DOT + 6.0) + DOT / 2.0 + 2.0, row_y[row] + ROW_PAD / 2.0 + (k / per_line) * (DOT + 18.0) + DOT / 2.0)

## A conversation you saw or were told of: a small node between the two people's dots
## (world position `at`), pointing at the conversation card.
func _draw_convo(it: Dictionary, at: Vector2) -> void:
	var c = to_screen(at)
	var rad = DOT * 0.26 * zoom
	var hit = Rect2(c - Vector2(rad, rad), Vector2(rad, rad) * 2.0)
	if not hit.intersects(Rect2(Vector2.ZERO, size)):
		return
	var n: int = it["card"]
	var fade = UITheme.card_color(g.board[n - 1])
	_items.append({"rect": hit, "n": n})
	var firsthand: bool = g.board[n - 1].get("source", "") in ["player", "evidence", ""]
	draw_circle(c + Vector2(1.0, 1.5) * zoom, rad, Color(0, 0, 0, 0.4) * fade)
	draw_circle(c, rad, (UITheme.color("paper") if firsthand else UITheme.color("bg")) * fade)
	draw_arc(c, rad, 0, TAU, 20, UITheme.color("string") * fade, maxf(1.5, 2.5 * zoom))
	# Two speech dots: people talking.
	var dr: float = maxf(1.2, rad * 0.18)
	draw_circle(c + Vector2(-rad * 0.32, 0), dr, UITheme.color("ink") * fade)
	draw_circle(c + Vector2(rad * 0.32, 0), dr, UITheme.color("ink") * fade)
	if n == state.selected_card or n == _hover:
		draw_arc(c, rad + 3 * zoom, 0, TAU, 20, UITheme.color("string") if n == state.selected_card else UITheme.color("accent"), 2.0)

func _draw_dot(it: Dictionary, row: String, col: String, k: int) -> void:
	var per_line = maxi(1, int((COL_W - 8.0) / (DOT + 6.0)))
	var cx = col_x[col] + 4.0 + (k % per_line) * (DOT + 6.0) + DOT / 2.0 + 2.0
	var cy = row_y[row] + ROW_PAD / 2.0 + (k / per_line) * (DOT + 18.0) + DOT / 2.0
	var c = to_screen(Vector2(cx, cy))
	var rad = DOT / 2.0 * zoom
	var hit = Rect2(c - Vector2(rad, rad), Vector2(rad, rad) * 2.0)
	if not hit.intersects(Rect2(Vector2.ZERO, size)):
		return
	var n: int = it["card"]
	var fade = UITheme.card_color(g.board[n - 1])
	_items.append({"rect": hit, "n": n})
	var who: String = it["who"]
	var mark: String = it["mark"]
	var col_c = (C.npc_color(who) if g.w.by_id.has(who) else UITheme.color("paper_dim")) * fade
	if mark == "home":
		draw_rect(Rect2(c - Vector2(rad, rad) * 0.86 + Vector2(1.5, 2.5) * zoom, Vector2(rad, rad) * 1.72), Color(0, 0, 0, 0.4) * fade)
	else:
		draw_circle(c + Vector2(1.5, 2.5) * zoom, rad, Color(0, 0, 0, 0.4) * fade)
	match mark:
		"solid":
			draw_circle(c, rad, col_c)
		"hollow":
			draw_circle(c, rad, UITheme.color("bg") * fade)
			draw_arc(c, rad - 2 * zoom, 0, TAU, 28, col_c, maxf(2.0, 4.0 * zoom))
		"dotted":
			# Tavern gossip: on the board for reference, never evidence. A faint fill and a
			# dotted white ring set it apart from anything you saw or were told.
			draw_circle(c, rad, Color(col_c, 0.35))
			var segs: int = 10
			var r_arc: float = rad - 1.5 * zoom
			var w_arc: float = maxf(2.0, 3.0 * zoom)
			for s_i in range(segs):
				var a0: float = TAU * float(s_i) / float(segs)
				var a1: float = a0 + (TAU / float(segs)) * 0.5
				draw_arc(c, r_arc, a0, a1, 5, Color(1, 1, 1, 0.95) * fade, w_arc)
		"home":
			# An alibi ("I was home"): a square outline, a claim about a house, not a sighting.
			var sq := Rect2(c - Vector2(rad, rad) * 0.86, Vector2(rad, rad) * 1.72)
			draw_rect(sq, UITheme.color("bg") * fade)
			draw_rect(sq, col_c, false, maxf(2.0, 3.5 * zoom))
		"dowser":
			# A Dowser's or Diviner's reading: its holder's colour ring, their gift's icon, and evil / scanned (or yes / no).
			draw_circle(c, rad, UITheme.color("paper") * fade)
			draw_arc(c, rad - 2 * zoom, 0, TAU, 28, col_c, maxf(2.0, 4.0 * zoom))
			var dt = UITheme.tex("ui/roles/" + str(g.board[n - 1].get("role", "dowser")), 0.12)
			if dt != null:
				var isz: float = rad * 1.35
				draw_texture_rect(dt, Rect2(c - Vector2(isz, isz) / 2.0, Vector2(isz, isz)), false, Color(1, 1, 1, 1) * fade)
			else:   # a build without the art: the gift's name, cut short
				draw_string(_font, c + Vector2(-rad, -rad * 0.05), C.role_name(str(g.board[n - 1].get("role", "dowser"))).left(3), HORIZONTAL_ALIGNMENT_CENTER, rad * 2, int(rad * 0.8), UITheme.color("ink") * fade)
		"ability":
			draw_circle(c, rad, col_c.darkened(0.15))
			draw_arc(c, rad + 2 * zoom, 0, TAU, 28, UITheme.color("border") * fade, maxf(1.5, 2.5 * zoom))
		"trace":
			var t = UITheme.tex("ui/wax_seal", 0.18)
			if t != null:
				draw_texture_rect(t, hit, false, fade)
			else:
				draw_rect(hit, UITheme.color("red") * fade)
	if mark == "dowser":
		var dcard: Dictionary = g.board[n - 1]
		var dd: Dictionary = dcard.get("data", {})
		var frac: String = ("yes" if dd.get("yes", false) else "no") if dd.has("yes") else "%d/%d" % [int(dd.get("count", 0)), dd.get("group", []).size()]
		var ffs = int(clampf(13 * zoom, 8, 26))
		var fw: float = _font.get_string_size(frac, HORIZONTAL_ALIGNMENT_LEFT, -1, ffs).x + 8.0 * zoom
		var pill := Rect2(c + Vector2(rad * 0.25, rad * 0.35), Vector2(fw, ffs + 4.0 * zoom))
		draw_style_box(UITheme.flat(UITheme.color("paper"), col_c, 1, 6, 0), pill)
		draw_string(_font, pill.position + Vector2(4.0 * zoom, ffs), frac, HORIZONTAL_ALIGNMENT_LEFT, -1, ffs, UITheme.color("ink") * fade)
	if who != "" and g.w.by_id.has(who):
		var initial: String = g.w.by_id[who].name.substr(0, 1)
		var fs = int(clampf(15 * zoom, 7, 30))
		if mark != "dowser":
			draw_string(_font, c + Vector2(-rad, fs * 0.35), initial, HORIZONTAL_ALIGNMENT_CENTER, rad * 2, fs,
				UITheme.color("ink") * fade if mark not in ["hollow", "home", "dotted"] else (Color(1, 1, 1, 0.95) * fade if mark == "dotted" else col_c))
		if _lod() >= 2:
			var card: Dictionary = g.board[n - 1]
			var where = C.loc_name(card["loc"]).trim_prefix("the ") if C.LOCATIONS.has(card.get("loc", "")) else ""
			var blk_l: String = str(card.get("block", card.get("data", {}).get("block", "") if card.get("data") is Dictionary else ""))
			var lab = g.w.by_id[who].name if state.rows_by == "place" else (where if where != "" else (C.block_name(blk_l) if blk_l in C.BLOCKS else ""))
			if card.get("kind", "") == "alibi" and state.rows_by != "place":
				lab = "home"
			var lw = (DOT + 6.0) * zoom
			draw_string(_font, c + Vector2(-lw / 2, rad + 11 * zoom), lab, HORIZONTAL_ALIGNMENT_CENTER, lw, int(clampf(8 * zoom, 7, 16)), UITheme.color("text") * fade)
	# Near the murder: a small dark-red pip on the dot's shoulder, as the card face has its
	# tab (Michael, Dec 20; ui/murder_tag.gd).
	if mark in ["solid", "hollow", "ability", "dotted"] and MurderTag.near_murder(g.w, g.board[n - 1]):
		var pc: Vector2 = c + Vector2(rad, -rad) * 0.72
		var pr: float = maxf(3.0, rad * 0.32)
		draw_circle(pc, pr + maxf(1.0, 1.2 * zoom), UITheme.color("paper") * fade)
		draw_circle(pc, pr, UITheme.color("red").darkened(0.35) * fade)
	if n == state.selected_card or n == _hover:
		draw_arc(c, rad + 4 * zoom, 0, TAU, 28, UITheme.color("string") if n == state.selected_card else UITheme.color("accent"), 2.0)

func _pin_rect(n: int) -> Rect2:
	var p: Vector2 = g.board[n - 1].get("pins", {}).get(board_view(), Vector2.ZERO)
	return Rect2(to_screen(p), Vector2(CARD_W * 1.15, CARD_H * 1.3) * zoom)

func _draw_pinned(n: int) -> void:
	var card: Dictionary = g.board[n - 1]
	var fade = UITheme.card_color(card)
	var r = _pin_rect(n)
	_items.append({"rect": r, "n": n, "pinned": true})
	draw_rect(Rect2(r.position + Vector2(4, 5) * zoom, r.size), Color(0, 0, 0, 0.4) * fade)
	_draw_paper(r, n + 3, Color(1.0, 0.95, 0.85) * fade)
	var seal = UITheme.tex("ui/wax_seal", 0.2)
	if seal != null:
		var ss = 22.0 * zoom
		draw_texture_rect(seal, Rect2(r.position + Vector2(r.size.x / 2 - ss / 2, -ss * 0.4), Vector2(ss, ss)), false, fade)
	var fs = int(clampf(12.5 * zoom, 10, 28))
	draw_multiline_string(_font, r.position + Vector2(10 * zoom, fs + 14 * zoom), card.get("text", "").trim_prefix("Deduction: "),
		HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 18 * zoom, fs, 2 if _lod() < 2 else 6, UITheme.color("red").darkened(0.3) * fade)
	if n == state.selected_card or n == _hover:
		draw_rect(r.grow(2), UITheme.color("string"), false, 2.0)
	# A deduction's own strings to its supports are always shown, faintly.
	for s in card.get("supports", []):
		for rr in _rects_of(s):
			_string(r.get_center(), rr.get_center(), Color(UITheme.color("string"), 0.35) * fade, 1.5)

func _rects_of(n: int) -> Array:
	return _items.filter(func(x): return x["n"] == n).map(func(x): return x["rect"])

func _row_anchor(id: String) -> Vector2:
	if not row_y.has(id):
		return Vector2(-1, -1)
	return Vector2(HEAD_W - 4, to_screen(Vector2(0, row_y[id] + row_h[id] / 2.0)).y)

func _draw_strings(n: int) -> void:
	if n < 1 or n > g.board.size():
		return  # (a selection left over from an earlier case)
	var card: Dictionary = g.board[n - 1]
	var mine: Array = _rects_of(n)
	if mine.is_empty():
		return
	var from: Vector2 = mine[0].get_center()
	var lk: Dictionary = BoardModel.links(card)
	var red = UITheme.color("string")
	# Who said it, and whom it's about, as strings to their row labels (when rows are people).
	if lay["rows_by"] == "person":
		if lk["source"] != "":
			var a = _row_anchor(lk["source"])
			if a.y >= 0:
				_string(from, a, red, 2.5)
		for v in lk["via"]:
			var a2 = _row_anchor(v)
			if a2.y >= 0:
				_string(from, a2, Color(red, 0.55), 1.5)
	for s in lk["supports"] + lk["pair"]:
		for rr in _rects_of(s):
			_string(from, rr.get_center(), red, 2.5)
	# Its other appearances on the board (a reading on two people's rows).
	for i in range(1, mine.size()):
		_string(from, mine[i].get_center(), Color(red, 0.6), 1.5)

func _string(a: Vector2, b: Vector2, col: Color, width: float) -> void:
	# A slightly sagging thread between two pins.
	var mid = (a + b) / 2.0 + Vector2(0, minf(40.0, a.distance_to(b) * 0.12))
	var pts = PackedVector2Array()
	for i in range(17):
		var t = i / 16.0
		pts.append(a.lerp(mid, t).lerp(mid.lerp(b, t), t))
	draw_polyline(pts, col, width, true)
	draw_circle(a, width + 1.5, col)
	draw_circle(b, width + 1.5, col)

func _draw_headers() -> void:
	var text = UITheme.color("text")
	# Time header.
	draw_rect(Rect2(0, 0, size.x, HEAD_H), UITheme.color("panel"))
	for c in lay["cols"]:
		var x0 = to_screen(Vector2(col_x[c["key"]], 0)).x
		var w = COL_W * zoom
		if x0 + w < HEAD_W or x0 > size.x:
			continue
		var lab: String = c["label"]
		if zoom >= 0.7:
			lab = ("Night %d" % c["day"]) if c["phase"] == C.NIGHT else "Day %d · %s" % [c["day"], "Meeting" if c["phase"] == CardModel.MEETING else C.PHASES[c["phase"]]]
		var night = c["phase"] == C.NIGHT
		draw_rect(Rect2(x0, 0, w, HEAD_H), Icons.phase_shade(c["phase"]))
		var icon = Icons.texture("sunrise" if c["phase"] == C.MORNING else "sunset") if c["phase"] in [C.MORNING, C.EVENING] else UITheme.tex("art/decor/gallows", 0.2) if c["phase"] == CardModel.MEETING else UITheme.tex("ui/moon" if night else "ui/sun", 0.09)
		var tx = x0 + 8
		if icon != null and zoom >= 0.45:
			var tint = Color.WHITE
			if c["phase"] == C.MORNING:
				tint = Color(0.98, 0.76, 0.38)
			elif c["phase"] == C.EVENING:
				tint = Color(0.83, 0.8, 0.75)
			draw_texture_rect(icon, Rect2(x0 + 6, (HEAD_H - 20) / 2, 20, 20), false, tint)
			tx += 24
		var head_fs: int = 13
		if _font.get_string_size(lab, HORIZONTAL_ALIGNMENT_LEFT, -1, head_fs).x > w - (tx - x0) - 4:
			tx = minf(tx, x0 + 3) if icon == null or zoom < 0.45 else tx
			while head_fs > 9 and _font.get_string_size(lab, HORIZONTAL_ALIGNMENT_LEFT, -1, head_fs).x > w - (tx - x0) - 2:
				head_fs -= 1
		draw_string(_font, Vector2(tx, HEAD_H - 11), lab, HORIZONTAL_ALIGNMENT_LEFT, maxf(10.0, w - (tx - x0) - 2), head_fs,
			UITheme.color("accent") if not night else text)
		# The omen may have fallen this night: said at the top too, since the town's row can be off the bottom (playtest 70821).
		if night and _omens().has(c["day"]) and zoom >= 0.45:
			var ow: float = _font.get_string_size("omen?", HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 12.0
			_draw_tab(Vector2(x0 + w - ow - 4.0, HEAD_H - 8.0), "omen?", Color(0.36, 0.2, 0.42), 12, Color.WHITE)
	draw_line(Vector2(0, HEAD_H), Vector2(size.x, HEAD_H), UITheme.color("border"), 1.5)
	# Row labels.
	draw_rect(Rect2(0, HEAD_H, HEAD_W, size.y - HEAD_H), UITheme.color("panel"))
	for r in lay["rows"]:
		var y0 = to_screen(Vector2(0, row_y[r["id"]])).y
		var hh = row_h[r["id"]] * zoom
		if y0 + hh < HEAD_H or y0 > size.y:
			continue
		var top = maxf(y0, HEAD_H)
		var box = Rect2(6, top + 3, HEAD_W - 12, minf(30.0, maxf(8.0, y0 + hh - top - 6)))
		var active = state.people.has(r["id"]) or state.places.has(r["id"])
		var plaque = UITheme.nine("ui/plaque_red" if active else "ui/plaque_cream", 30, [10, 8, 10, 8])
		if plaque != null:
			draw_style_box(plaque, box)
		else:
			draw_rect(box, UITheme.color("paper"))
		var col_c = UITheme.ink_of(C.npc_color(r["id"])) if r["kind"] == "person" else UITheme.color("ink")
		if active:
			col_c = UITheme.color("paper")
		if r["kind"] == "person":
			draw_circle(box.position + Vector2(13, box.size.y / 2.0), 5, C.npc_color(r["id"]))
		# On a plaque, so in the plaques' face, as on the map (Limner, Nov 29).
		# Berenika runs wide: a long name ("Bartholomew") steps down a size or two to fit.
		var lx: float = 22.0 if r["kind"] == "person" else 10.0
		var lfs: int = 15
		while lfs > 11 and _plaque_font.get_string_size(r["label"], HORIZONTAL_ALIGNMENT_LEFT, -1, lfs).x > box.size.x - lx - 4:
			lfs -= 1
		draw_string(_plaque_font, box.position + Vector2(lx, box.size.y / 2.0 + 5), r["label"], HORIZONTAL_ALIGNMENT_LEFT, box.size.x - lx - 4, lfs, col_c)
		_row_hits.append({"rect": box, "row": r})
	draw_line(Vector2(HEAD_W, HEAD_H), Vector2(HEAD_W, size.y), UITheme.color("border"), 1.5)
	draw_rect(Rect2(0, 0, HEAD_W, HEAD_H), UITheme.color("panel"))
	var corner = {"places": "Places" if state.rows_by == "place" else "People", "statements": "About"}
	draw_string(_font, Vector2(10, HEAD_H - 11), corner.get(lay["view"], ""), HORIZONTAL_ALIGNMENT_LEFT, HEAD_W - 14, 14, UITheme.color("muted"))

func _staged(which: String = "staged") -> Array:
	var p = get_parent()
	while p != null and not ("staged" in p):
		p = p.get_parent()
	return p.get(which) if p != null else []

# ---------------------------------------------------------------- input

func _hit(pos: Vector2) -> Dictionary:
	for i in range(_items.size() - 1, -1, -1):
		if _items[i]["rect"].has_point(pos):
			return _items[i]
	return {}

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev
		if mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			if mb.shift_pressed:
				pan.x += (-60.0 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 60.0) / zoom
				_clamp_pan()
				_follow_view()
				queue_redraw()
				view_changed.emit()
			else:
				zoom_at(mb.position, 1.12 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.12)
			accept_event()
			return
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_press_pos = mb.position
				for fh in _fold_hits:
					if fh["rect"].has_point(mb.position) and mb.position.y > HEAD_H and mb.position.x > HEAD_W:
						toggle_nomination(fh["n"])
						accept_event()
						return
				for sh in _slip_hits:
					if sh["rect"].has_point(mb.position) and mb.position.y > HEAD_H and mb.position.x > HEAD_W:
						_open_slip(sh["it"])
						accept_event()
						return
				for rh in _row_hits:
					if rh["rect"].has_point(mb.position):
						row_clicked.emit(rh["row"]["kind"], rh["row"]["id"])
						return
				var h = _hit(mb.position)
				if h.is_empty():
					_panning = true
					if not mb.double_click:
						state.select_card(0)
						queue_redraw()
				elif h.get("pinned", false):
					_moving_pin = h["n"]
					state.select_card(h["n"])
				else:
					state.select_card(h["n"])
					if mb.double_click:
						card_activated.emit(h["n"])
					queue_redraw()
			else:
				_panning = false
				_moving_pin = 0
		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			for rh in _row_hits:
				if rh["row"]["kind"] == "person" and rh["rect"].has_point(mb.position):
					person_context_requested.emit(rh["row"]["id"])
					accept_event()
					return
			var h2 = _hit(mb.position)
			if not h2.is_empty():
				card_context_requested.emit(h2["n"], preload("res://ui/column_menus.gd").popup_point(self, mb.position))
				accept_event()
		elif mb.button_index == MOUSE_BUTTON_MIDDLE:
			_panning = mb.pressed
	elif ev is InputEventMouseMotion:
		var mm: InputEventMouseMotion = ev
		if _moving_pin > 0:
			var pins: Dictionary = g.board[_moving_pin - 1].get("pins", {})
			pins[board_view()] = pins.get(board_view(), Vector2.ZERO) + mm.relative / zoom
			queue_redraw()
			return
		if _panning:
			pan -= mm.relative / zoom
			_clamp_pan()
			_follow_view()
			queue_redraw()
			view_changed.emit()
			return
		var h3 = _hit(mm.position)
		var n: int = h3.get("n", 0)
		if n != _hover:
			_hover = n
			queue_redraw()

## The trace card under the pointer when the tooltip was asked for: it gets its artwork.
var _tip_card: Dictionary = {}

func _make_custom_tooltip(for_text: String) -> Object:
	if _tip_card.is_empty() or TraceArt.icon(_tip_card) == null:
		return null
	var lines: PackedStringArray = for_text.split("\n")
	var rest: String = "\n".join(lines.slice(1)) if lines.size() > 1 else ""
	return TraceTooltip.build([{"trace": _tip_card, "text": lines[0]}], "", rest)

func _get_tooltip(at: Vector2) -> String:
	_tip_card = {}
	var h = _hit(at)
	if h.is_empty():
		for sh in _slip_hits:
			if sh["rect"].has_point(at):
				return "\n".join(PackedStringArray(sh["it"]["cards"].map(func(n): return "#%d  %s" % [n, g.board[n - 1].get("text", "")])))
		for eh in _extra_hits:
			if eh["rect"].has_point(at):
				return extras_tip(int(eh["count"]))
		for rh in _row_hits:
			if rh["rect"].has_point(at):
				var hint = "Click to show only cards %s %s." % ["about" if lay["view"] != "places" else "placing" if rh["row"]["kind"] == "person" else "at", rh["row"]["label"]]
				if rh["row"]["kind"] == "person":
					hint += " Right-click to open or minimize their profile."
				return hint
		return ""
	var card: Dictionary = g.board[h["n"] - 1]
	_tip_card = card if card.get("kind", "") == "trace" else {}
	var t = "#%d  %s" % [card["n"], card.get("text", "")]
	if MurderTag.near_murder(g.w, card):
		t += "\n" + MurderTag.TIP
	var late: String = CardModel.late_note(card)
	if late != "":
		t += "\n" + late + "."
	if card.get("kind", "") == "omen":
		# The marker's tooltip is the burden's rules text (Michael, Nov 21).
		t += "\n%s: %s" % [C.secret_name("ill_omened"), C.SECRET_MODS["ill_omened"]["desc"]]
	if context_numbers.has(card.n):
		t += "\n" + EvidenceContext.EXPLANATION
	var heard = _heard_line(card)
	if heard != "":
		t += "\n" + heard
	t += "\n(double-click or drag to add to your working set; right-click for card actions)"
	return t

## Dragging a card off the board (to the working set). Pinned deductions move instead.
func _get_drag_data(at: Vector2):
	var h = _hit(at)
	if h.is_empty() or h.get("pinned", false):
		return null
	var l = Label.new()
	l.text = "#%d" % h["n"]
	l.add_theme_color_override("font_color", UITheme.color("ink"))
	var pc = PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UITheme.flat(UITheme.color("paper"), UITheme.color("border"), 1, 3, 6))
	pc.add_child(l)
	set_drag_preview(pc)
	_panning = false
	return {"cards": [h["n"]]}

## Deductions dropped from the tray are pinned where they land.
func _can_drop_data(_at: Vector2, data) -> bool:
	return data is Dictionary and data.has("pin")

func _drop_data(at: Vector2, data) -> void:
	var n: int = data["pin"]
	var c: Dictionary = g.board[n - 1]
	var pins: Dictionary = c.get("pins", {})
	pins[board_view()] = to_world(at) - Vector2(CARD_W, CARD_H) * 0.5
	c["pins"] = pins
	state.select_card(n)
	rebuild()

func unpin(n: int) -> void:
	var c: Dictionary = g.board[n - 1]
	c.get("pins", {}).erase(board_view())
	rebuild()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_RESIZED, NOTIFICATION_VISIBILITY_CHANGED]:
		_schedule_initial_fit()
