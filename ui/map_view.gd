## The town map, drawn with _draw() from the art in assets/art: each block is its painted
## base, with building sprites for the places, cottages for homes, sandy roads between
## blocks, trees and lamps for dressing, and townsfolk as paper standees. Overview of the four
## blocks; click a block to zoom in. Emits `clicked(kind, id)` for the main UI to turn into commands:
## kind = "block" | "location" | "home" | "scene" | "npc" | "back".
##
## Visibility follows the game's rules (Game.can_see): people at work or in conversation are
## shown at their exact spot from anywhere; anyone else (out, or at home) only once you're on
## their block this phase. At night everyone is home.
extends Control

signal clicked(kind, id)

## The Town Hall refusal (Michael, Dec 6; approved Dec 7), on the greyed marker.
const TOWN_HALL_READ_TODAY = "You have already been through the Town Hall's records today. Come back tomorrow."
const StandIn = preload("res://ui/stand_in.gd")
const WorkerGuard = preload("res://ui/worker_guard.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const UITheme = preload("res://ui/theme.gd")
const MapLighting = preload("res://ui/map_lighting.gd")
const MapAir = preload("res://ui/map_air.gd")
const MapMourning = preload("res://ui/map_mourning.gd")

# Layout in a virtual 1000 x 700 space. The Square sits in the middle, joined to the
# others; the Market and Chapel Hill are also joined across the top.
const BLOCK_RECTS = {
	"market": Rect2(30, 30, 300, 280),
	"hill": Rect2(670, 30, 300, 280),
	"square": Rect2(350, 200, 300, 260),
	"docks": Rect2(290, 480, 420, 205),
}
# Trees and lamps around the blocks (virtual coordinates; drawn behind the blocks).
const DECOR = [
	["tree_pine", Vector2(18, 335), 70], ["tree_oak", Vector2(80, 360), 80], ["tree_autumn", Vector2(150, 345), 70],
	["tree_pine", Vector2(220, 380), 75], ["bush", Vector2(270, 330), 40], ["tree_oak", Vector2(860, 350), 85],
	["tree_pine", Vector2(930, 330), 80], ["tree_autumn", Vector2(780, 370), 72], ["bush", Vector2(700, 335), 40],
	["tree_pine", Vector2(455, 30), 70], ["tree_oak", Vector2(520, 60), 80], ["tree_pine", Vector2(585, 25), 65],
	["tree_autumn", Vector2(60, 520), 75], ["tree_pine", Vector2(140, 560), 80], ["tree_oak", Vector2(200, 620), 70],
	["tree_pine", Vector2(800, 520), 80], ["tree_oak", Vector2(880, 590), 85], ["tree_autumn", Vector2(950, 520), 70],
	["flowers", Vector2(760, 640), 30], ["flowers", Vector2(230, 470), 26], ["bush", Vector2(940, 660), 40],
]
const BLOCK_TINT = {
	"market": Color(0.20, 0.15, 0.12), "hill": Color(0.17, 0.17, 0.20),
	"square": Color(0.16, 0.18, 0.14), "docks": Color(0.12, 0.15, 0.20),
}
const HOVER_BORDER := Color(0.55, 0.90, 1.0, 0.92)
const HOVER_INNER := Color(0.55, 0.90, 1.0, 0.28)
const HOVER_OUTER_GLOW := Color(0.35, 0.82, 1.0, 0.24)
const ZOOM_DURATION := 0.48
const OVERVIEW = Rect2(0, 0, 1000, 700)

# ---------------------------------------------------------------- bespoke base map (mock, Nov 7)
# One painted map (assets/art/map/town.png, 1536 x 1024) with fixed pads: the large pads take
# the buildings, the small ones the cottages. Coordinates below are image pixels.
const BESPOKE = true
const MAP_PX = Vector2(1536, 1024)
const MAP_TOP = 16.6          # the image spans the full 1000 wide, centred vertically in 700
# The layout (blocks, streets, signs, building lots and cottage spots) lives in the editable
# scene ui/map_layout/map_layout.tscn: open it in the Godot editor and drag things about.
const Layout = preload("res://ui/map_layout/map_layout.gd")
const Geo = preload("res://ui/map_layout/map_geometry.gd")
static var LAYOUT: Dictionary = Layout.load_data()
## The build without the art (Michael, Dec 26) shows this in the painted map's place, drawn to the same 1536 x 1024 layout with its buildings on it.
## Until then, the flat shapes in PLAIN.
const PLAIN := {"ground": Color(0.38, 0.42, 0.33), "block": Color(0.47, 0.50, 0.39), "building": Color(0.60, 0.53, 0.42),
	"cottage": Color(0.68, 0.60, 0.47), "line": Color(0.20, 0.17, 0.12)}
const PLAIN_MAP := "res://assets/plain/town_map.png"
static var MAP_IMAGE: String = LAYOUT.image                 # the lot-less map: lots are drawn from assets/art/terrain
static var MAP_BLOCKS: Dictionary = LAYOUT.blocks           # each block's area on the image (for zoom, hits and highlights)
static var MAP_PADS: Dictionary = LAYOUT.pads               # building lots: centre x, centre y, width, height, lot art ("" = none)
static var MAP_COTTAGES: Dictionary = LAYOUT.cottages       # cottage spots per block (lot centres), filled in order
static var MAP_STREETS: Dictionary = LAYOUT.streets         # a stretch of path on each block, for people out and about
static var MAP_LAMPS: Array = LAYOUT.lamps                 # street lamps, at the foot of each post (Michael, Dec 24)
static var MAP_SIGNS: Dictionary = LAYOUT.signs             # where each block's name sign sits
const PAPER_ART = {
	"bakery": "buildings_paper/bakery", "smithy": "buildings_paper/smithy",
	"tavern": "buildings_paper/tavern", "well": "buildings_paper/well",
	"chapel": "buildings_paper/chapel", "graveyard": "buildings_paper/graveyard",
	"wharf": "buildings_paper/wharf", "mill": "buildings_paper/mill",
	"town_hall": "buildings_paper/town_hall",
}

## The gallows on the green in the middle of town (Michael, Nov 22), in map pixels: its
## bottom centre and width (about a cottage's size). Dressing only: no hit or sign.
const GALLOWS_AT = Vector2(740, 428)
const GALLOWS_W = 110.0

## The graveyard grows (Michael, Nov 22): its gates, one headstone at the start, and one more
## for each death, hanging or murder. Headstones are drawn from the set in a shuffled order
## fixed by the case's seed, with no repeat until the whole set has been used.
const GRAVESTONES = ["stone_cross_wood", "stone_celtic", "stone_cross_peaked", "stone_sprig_scallop",
	"stone_cross_scallop", "stone_sprig_pointed", "stone_cross_round"]
## Headstone places in the graveyard's box, in the order they fill: [dx from the box's centre,
## rise of the stone's foot above the box's bottom, scale]. Two rows behind the gate, then
## one each side of it.
const GRAVE_SLOTS = [[0, 70, 0.85], [-16, 44, 1.0], [16, 44, 1.0], [-32, 70, 0.85], [32, 70, 0.85],
	[-48, 44, 1.0], [48, 44, 1.0], [-64, 70, 0.85], [64, 70, 0.85], [-80, 44, 1.0], [80, 44, 1.0],
	[-96, 70, 0.85], [96, 70, 0.85], [-100, 6, 1.0], [100, 6, 1.0]]
const GRAVE_GATE_W = 150.0
const GRAVE_STONE_H = 42.0

## The headstones for a case with `count` graves: a shuffled run of the set, reshuffled each
## time it's used up (never the same stone twice in a row across a reshuffle).
static func gravestones(case_seed: int, count: int) -> Array:
	var rng = RandomNumberGenerator.new()
	rng.seed = hash([case_seed, "graveyard"])
	var out: Array = []
	while out.size() < count:
		var bag: Array = GRAVESTONES.duplicate()
		for i in range(bag.size() - 1, 0, -1):
			var j: int = rng.randi_range(0, i)
			var tmp = bag[i]
			bag[i] = bag[j]
			bag[j] = tmp
		if not out.is_empty() and bag[0] == out[-1]:
			bag.push_back(bag.pop_front())
		out.append_array(bag)
	return out.slice(0, count)

## Graves so far: the first headstone, and one for each of the dead.
static func grave_count(w) -> int:
	return 1 + w.npcs.filter(func(n): return not n.alive).size()

## A townsperson's own cottage art (named after them in full: Bartholomew, not bart).
static func cottage_art(n) -> String:
	# By id, not the shown name, which can change (Michael, Dec 26). The files say "bartholomew" for "bart".
	return "cottages_poc/%s-cottage-papercraft-v1" % ("bartholomew" if n.id == "bart" else str(n.id))

static func _px(v: Vector2) -> Vector2:
	return Vector2(v.x * 1000.0 / MAP_PX.x, MAP_TOP + v.y * 1000.0 / MAP_PX.x)

static func _px_rect(r: Rect2) -> Rect2:
	return Rect2(_px(r.position), r.size * 1000.0 / MAP_PX.x)

static func _block_rect(b: String) -> Rect2:
	return _px_rect(MAP_BLOCKS[b]) if BESPOKE else BLOCK_RECTS[b]
const BUILDING_ART = {"tavern": "tavern", "well": "well", "smithy": "smithy", "bakery": "bakery",
	"wharf": "wharf", "mill": "mill", "chapel": "chapel", "graveyard": "graveyard", "town_hall": "town_hall"}
## Shorter signs for blocks with three buildings (the Square with the Town Hall), so
## neighbouring signs don't overlap. Hover labels keep the full name.
const SHORT_SIGNS = {"tavern": "Tavern"}

var g
var zoom_block: String = "":
	set(v):
		if zoom_block == v:
			return
		if v != "":
			_last_zoom_block = v
		zoom_block = v
		_snap_zoom()
var _last_zoom_block: String = ""
var show_back_sign: bool = true   # the main screen's Town crumb replaces it (Michael, Nov 28)
var _current_view: Rect2 = OVERVIEW
var _zoom_dim_alpha: float = 0.0
var _zoom_tween: Tween
var selected_npc = ""        # persistent highlight owned by the townsfolk panel
var selected_block = ""
var _hits: Array = []        # [{rect (screen), kind, id, label, hint}]
var _hover: Dictionary = {}
var _label_obstacles: Array = [] # Screen-space signs/accepted names, rebuilt per draw.
var _name_labels: Array = [] # Visible name rectangles, also used by layout checks.
var _speech_icons: Array = [] # Busy/free speech bubbles drawn this frame, with their tooltips.
var _scale = 1.0
var _offset = Vector2.ZERO
var reduced_motion: bool = false:
	set(v):
		reduced_motion = v
		_air.reduced_motion = v
		_mourning.reduced_motion = v
		if reduced_motion:
			_snap_zoom()
			if _lighting.current_phase >= 0 and _lighting.progress < 1.0:
				_lighting.set_phase(_lighting.current_phase, false)
			queue_redraw()
var _lighting: MapLighting = MapLighting.new()
var _plain_map: Texture2D = load(PLAIN_MAP) if ResourceLoader.exists(PLAIN_MAP) else null   # held, or it's freed before the frame shows
var _air: MapAir = MapAir.new()   # smoke, mist, cloud shadows and rain (Michael, Dec 25)
var _mourning: MapMourning = MapMourning.new()   # the map picture, darkening with each death (Michael, Dec 25)
var _smoking: Array = []          # what has smoke this draw: [art, box, seed]
var _ui_overlay: Control
var _ui_commands: Array = []
## Standees, drawn first on the UI overlay: above the grade, under everything else there.
var _ui_standees: Array = []
var _lit_windows: Array = []   # each building's glowing panes, drawn over the night's grade

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	add_child(_mourning.crows)
	add_child(_air)
	_lighting.attach(self)
	if BESPOKE:
		_lighting.set_lights(MAP_PX, MAP_LAMPS)
	_lighting.on_change = func():
		if WorkerGuard.running():
			return   # the refresh after the command draws it
		if _ui_overlay != null:
			_ui_overlay.queue_redraw()
		if _lighting.current_phase != _air.phase:
			_sync_air(_lighting.progress < 1.0)   # the light jumped there, so the weather does
	_ui_overlay = Control.new()
	_ui_overlay.name = "MapUIOverlay"
	_ui_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ui_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_overlay.draw.connect(_draw_ui_overlay)
	add_child(_ui_overlay)
	add_child(_mourning)   # drawn behind all of this, so its place here is only for order

func set_game(game) -> void:
	g = game
	zoom_block = ""
	selected_npc = ""
	selected_block = ""
	_hover = {}
	_lighting.set_hold(false, false)
	_lighting.set_phase(MapLighting.phase_for_game(g), false)
	_sync_air(false)
	queue_redraw()

func refresh() -> void:
	if g != null:
		_lighting.set_phase(MapLighting.phase_for_game(g), not reduced_motion)
	queue_redraw()

## The weather follows the phase the map shows, which can wait behind a headline (set_lighting_deferred).
func _sync_air(animate: bool) -> void:
	if g != null and _lighting.current_phase >= 0:
		_air.set_air(_lighting.current_phase, MapAir.is_wet(int(g.w.seed_value), int(g.w.day)), animate and not reduced_motion)

func set_phase_lighting(phase: int, animate: bool = true) -> void:
	_lighting.set_phase(phase, animate and not reduced_motion)

func set_lighting_deferred(hold: bool) -> void:
	_mourning.held = hold
	_lighting.set_hold(hold, not reduced_motion)

## How a crowd of `count` at a spot `spot_w` map units wide fits at map scale `scale`: how many
## stand in a row, and how far they shrink (1 = full size). A crowd spreads a little wider
## than its building and shrinks to fit one row before it takes a second.
static func crowd_fit(spot_w: float, count: int, scale: float) -> Dictionary:
	var h: float = clampf(62.0 * scale, 25.0, 138.0)
	var hh: float = h
	var avail: float = maxf(spot_w * scale * 1.5, h * 1.8)
	if count * hh * 0.78 > avail:
		hh = maxf(h * 0.55, avail / (count * 0.78))
	return {"per_row": maxi(1, int(avail / (hh * 0.78))), "shrink": hh / h}

## The map's scale for a view rect, as _fit works it out.
func _scale_at(view: Rect2) -> float:
	return minf(size.x / view.size.x, size.y / view.size.y)

## Whether the zoom is animating now.
func _zooming() -> bool:
	return _zoom_tween != null and _zoom_tween.is_valid() and _zoom_tween.is_running()

func zoom_to(block: String, animate: bool = true) -> void:
	if block == "":
		# Back out to the town: the block chosen at night is let go, outline and all
		# (Michael, Dec 20: the orange box stayed after zooming out).
		selected_block = ""
	if zoom_block == block:
		return
	if block != "":
		_last_zoom_block = block
	var from_view: Rect2 = _current_view
	var from_dim: float = _zoom_dim_alpha
	# Update backing value without snapping, then tween smoothly if allowed.
	if _zoom_tween != null and _zoom_tween.is_valid():
		_zoom_tween.kill()
		_zoom_tween = null
	zoom_block = block
	var to_view: Rect2 = _view_rect()
	var to_dim: float = 0.72 if block != "" else 0.0
	_hover = {}
	if not animate or reduced_motion or not is_inside_tree():
		_current_view = to_view
		_zoom_dim_alpha = to_dim
		queue_redraw()
		return
	_current_view = from_view
	_zoom_dim_alpha = from_dim
	_zoom_tween = create_tween()
	_zoom_tween.set_trans(Tween.TRANS_CUBIC)
	_zoom_tween.set_ease(Tween.EASE_OUT)
	_zoom_tween.tween_method(func(t: float):
		_current_view = Rect2(from_view.position.lerp(to_view.position, t), from_view.size.lerp(to_view.size, t))
		_zoom_dim_alpha = lerpf(from_dim, to_dim, t)
		if not WorkerGuard.running():
			queue_redraw(), 0.0, 1.0, ZOOM_DURATION)

func _snap_zoom() -> void:
	if _zoom_tween != null and _zoom_tween.is_valid():
		_zoom_tween.kill()
		_zoom_tween = null
	_current_view = _view_rect()
	_zoom_dim_alpha = 0.72 if zoom_block != "" else 0.0

# ---------------------------------------------------------------- geometry

func _view_rect() -> Rect2:
	if zoom_block != "" and BLOCK_RECTS.has(zoom_block):
		return _block_rect(zoom_block).grow(24)
	return OVERVIEW

func _fit() -> void:
	var vr = _current_view
	_scale = minf(size.x / vr.size.x, size.y / vr.size.y)
	_offset = (size - vr.size * _scale) / 2.0 - vr.position * _scale

func _p(v: Vector2) -> Vector2:
	return v * _scale + _offset

func _r(r: Rect2) -> Rect2:
	return Rect2(_p(r.position), r.size * _scale)

func _fs(base: float) -> int:
	return int(clampf(base * _scale * 1.25, 13.0, 32.0))

func _map_buildings_on(b: String) -> Array:
	var locs: Array = C.LOCATIONS.keys().filter(func(x): return C.LOCATIONS[x]["block"] == b)
	for pb in C.PLAYER_BUILDINGS.keys():
		if C.PLAYER_BUILDINGS[pb]["block"] == b:
			locs.append(pb)
	return locs

func _loc_rect(l: String) -> Rect2:
	if BESPOKE and MAP_PADS.has(l):
		return _px_rect(Geo.building_box(MAP_PADS[l]))
	var b: String = C.loc_block(l)
	var R: Rect2 = BLOCK_RECTS[b]
	var locs: Array = _map_buildings_on(b)
	var i = locs.find(l)
	if locs.size() >= 3:
		return Rect2(R.position.x + R.size.x * (0.04 + 0.31 * i), R.position.y + R.size.y * 0.12, R.size.x * 0.28, R.size.y * 0.46)
	return Rect2(R.position.x + R.size.x * (0.06 + 0.48 * i), R.position.y + R.size.y * 0.12, R.size.x * 0.42, R.size.y * 0.46)

## Which location a layout rect belongs to (if it's a building).
func _loc_of_rect(rect: Rect2) -> String:
	for l in C.LOCATIONS.keys() + C.PLAYER_BUILDINGS.keys():
		if _loc_rect(l) == rect:
			return l
	return ""

func _street_rect(b: String) -> Rect2:
	if BESPOKE:
		return _px_rect(MAP_STREETS[b])
	var R: Rect2 = BLOCK_RECTS[b]
	return Rect2(R.position.x + R.size.x * 0.08, R.position.y + R.size.y * 0.6, R.size.x * 0.84, R.size.y * 0.14)

## The centre of a townsperson's cottage lot, in image pixels.
func _home_slot(n) -> Vector2:
	var slots: Array = MAP_COTTAGES[n.home_block]
	var mine: Array = g.w.npcs.filter(func(x): return x.home_block == n.home_block)
	var k: int = mine.find(n)
	var c: Array = slots[k % slots.size()]
	var over: float = 40.0 * (k / slots.size())   # more residents than pads: nudge the extras
	return Vector2(c[0] + over, c[1] - over * 0.4)

func _home_rect(n) -> Rect2:
	if BESPOKE:
		return _px_rect(Geo.cottage_box(_home_slot(n)))
	var b: String = n.home_block
	var R: Rect2 = BLOCK_RECTS[b]
	var residents: Array = g.w.npcs.filter(func(x): return x.home_block == b)
	var i = residents.find(n)
	var hs = minf(R.size.y * 0.2, 46.0)
	var gap = hs * 0.35
	# One row along the bottom; a crowded block (bigger towns) shrinks the cottages, then
	# starts a second row above.
	var per_row = maxi(1, int((R.size.x * 0.92 + gap) / (hs + gap)))
	if residents.size() > per_row:
		hs = minf(hs, (R.size.x * 0.92) / (residents.size() * 1.35))
		gap = hs * 0.35
		hs = maxf(hs, 30.0)
		gap = hs * 0.35
		per_row = maxi(1, int((R.size.x * 0.92 + gap) / (hs + gap)))
	var row = i / per_row
	var in_row = mini(per_row, residents.size() - row * per_row)
	var total = in_row * hs + (in_row - 1) * gap
	var x0 = R.position.x + (R.size.x - total) / 2.0
	return Rect2(x0 + (i % per_row) * (hs + gap), R.position.y + R.size.y - hs - 8 - row * (hs + 4), hs, hs)

func _block_center(b: String) -> Vector2:
	return _block_rect(b).get_center()

## A road's course in virtual coordinates. The outer roads to the Docks run down the
## sides of the map and in along the bottom, clear of the Square.
func _road_points(a: String, b: String) -> Array:
	var key = [a, b]
	key.sort()
	if key == ["docks", "market"] or key == ["docks", "hill"]:
		var top: String = key[1]
		var tr: Rect2 = BLOCK_RECTS[top]
		var dr: Rect2 = BLOCK_RECTS["docks"]
		var x: float = tr.get_center().x
		var y: float = dr.get_center().y
		var dx: float = dr.position.x if top == "market" else dr.end.x
		return [tr.get_center(), Vector2(x, y), Vector2(dx + (40.0 if top == "market" else -40.0), y)]
	return [_block_center(a), _block_center(b)]

# ---------------------------------------------------------------- drawing

## A building's lit windows (Michael, Dec 24), made from its art by tools/art/window_glow.py.
func _light_windows(rel: String, r: Rect2) -> void:
	if ResourceLoader.exists("res://assets/art/window_glow/%s.png" % rel):
		_lit_windows.append([_art("window_glow/" + rel, 1.0), r])

## Wilting window boxes as the town darkens, and black ribbon on the doors of the dead (Michael, Dec 25).
func _draw_mourning(n, box: Rect2) -> void:
	var flowers := cottage_art(n).replace("cottages_poc/", "mourning/wilted/")
	if _mourning.bleak > 0.0 and ResourceLoader.exists("res://assets/art/%s.png" % flowers):
		draw_texture_rect(_art(flowers, 0.5), box, false, Color(1, 1, 1, _mourning.bleak))
	if not n.alive and MapMourning.DOORS.has(n.id):
		var ribbon = _art("mourning/mourning_ribbon", 0.5)
		draw_texture_rect(ribbon, MapMourning.ribbon_rect(n.id, box, ribbon), false)

func _art(rel: String, scale: float = 0.5):
	return UITheme.tex("art/" + rel, scale)

## The graveyard: headstones behind the gate (one more for each death), the side ones in
## front. Returns the screen rect it covers, for its sign and its hit box.
func _draw_graveyard(w, tint: Color) -> Rect2:
	var box: Rect2 = Geo.building_box(MAP_PADS["graveyard"])
	var foot := Vector2(box.get_center().x, box.end.y)
	var count: int = mini(grave_count(w), GRAVE_SLOTS.size())
	var stones: Array = gravestones(int(w.seed_value), count)
	var order: Array = range(count)
	order.sort_custom(func(a, b): return GRAVE_SLOTS[a][1] > GRAVE_SLOTS[b][1])   # back rows first
	var covered := Rect2()
	var gate = _art("graveyard/gate", 0.5)
	var gate_drawn := false
	for i in order:
		var slot: Array = GRAVE_SLOTS[i]
		if not gate_drawn and slot[1] < 20:
			covered = _draw_grave_gate(gate, foot, tint, covered)
			gate_drawn = true
		var t = _art("graveyard/" + stones[i], 0.5)
		if t == null:
			continue
		var h: float = GRAVE_STONE_H * slot[2]
		var sw: float = h * t.get_width() / t.get_height()
		var r := Rect2(foot.x + slot[0] - sw / 2.0, foot.y - slot[1] - h, sw, h)
		var sr: Rect2 = _r(_px_rect(r))
		draw_texture_rect(t, sr, false, tint)
		covered = sr if covered.size == Vector2.ZERO else covered.merge(sr)
	if not gate_drawn:
		covered = _draw_grave_gate(gate, foot, tint, covered)
	return covered

func _draw_grave_gate(gate, foot: Vector2, tint: Color, covered: Rect2) -> Rect2:
	if gate == null:
		return covered
	var gh: float = GRAVE_GATE_W * gate.get_height() / gate.get_width()
	var gr: Rect2 = _r(_px_rect(Rect2(foot.x - GRAVE_GATE_W / 2.0, foot.y - 2.0 - gh, GRAVE_GATE_W, gh)))
	draw_texture_rect(gate, gr, false, tint)
	return gr if covered.size == Vector2.ZERO else covered.merge(gr)

## Where _draw_art's "contain" puts a texture in a rect (fitted, aligned to the bottom).
static func _contain_rect(tex, rect: Rect2) -> Rect2:
	var ts = Vector2(tex.get_width(), tex.get_height())
	var k2 = minf(rect.size.x / ts.x, rect.size.y / ts.y)
	var sz = ts * k2
	return Rect2(Vector2(rect.get_center().x - sz.x / 2.0, rect.end.y - sz.y), sz)

## Draw a texture inside a rect, keeping its aspect: "contain" (fit, aligned to the bottom)
## or "cover" (fill, cropping the overflow from the centre).
func _draw_art(tex, rect: Rect2, mode: String = "contain", tint: Color = Color.WHITE) -> Rect2:
	if tex == null:
		return rect
	var ts = Vector2(tex.get_width(), tex.get_height())
	if mode == "cover":
		var k = maxf(rect.size.x / ts.x, rect.size.y / ts.y)
		var src = Vector2(rect.size.x / k, rect.size.y / k)
		draw_texture_rect_region(tex, rect, Rect2((ts - src) / 2.0, src), tint)
		return rect
	var k2 = minf(rect.size.x / ts.x, rect.size.y / ts.y)
	var sz = ts * k2
	var r = Rect2(Vector2(rect.get_center().x - sz.x / 2.0, rect.end.y - sz.y), sz)
	draw_texture_rect(tex, r, false, tint)
	return r

## The blocks' own signs are a pale gold, bold and a little larger, so they stand apart from the
## buildings' cream ones (Michael, Dec 23). The cream plaque is tinted, so its frame stays the same.
const BLOCK_SIGN_TINT := Color(1.03, 1.03, 0.82)
const BLOCK_SIGN_FS := 17.0
const BLOCK_SIGN_BOLD := 0.6   # Berenika ships in one weight, so it's thickened here
static var _block_font: FontVariation = null
static var _gold: Dictionary = {}   # the last plaque tinted, so it isn't made again each frame

static func block_sign_font() -> Font:
	if _block_font == null:
		_block_font = FontVariation.new()
		_block_font.base_font = UITheme.plaque_font()
		_block_font.variation_embolden = BLOCK_SIGN_BOLD
	return _block_font

static func _gold_plaque(cream: StyleBoxTexture) -> StyleBoxTexture:
	if _gold.get("of") != cream:
		var tinted: StyleBoxTexture = cream.duplicate()
		tinted.modulate_color = BLOCK_SIGN_TINT
		_gold = {"of": cream, "box": tinted}
	return _gold["box"]

func _sign(font, text: String, center: Vector2, fs: int, active: bool = false, is_obstacle: bool = true, block: bool = false) -> Rect2:
	# Room for the plaque's end caps (about 0.57 fs a side) and a little air: Berenika runs wide (Limner).
	var w = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + fs * 2.1
	var h = fs * 1.9
	var r = Rect2(center - Vector2(w / 2.0, h / 2.0), Vector2(w, h))
	if is_obstacle:
		_label_obstacles.append(r)
	_ui_commands.append({"kind": "sign", "rect": r, "text": text, "fs": fs, "active": active, "block": block})
	return r

func _draw_sign_on(canvas: Control, font, r: Rect2, text: String, fs: int, active: bool, block: bool = false) -> void:
	var h: float = r.size.y
	var plaque = UITheme.nine("ui/plaque_red" if active else "ui/plaque_cream", h, [h * 0.3, h * 0.25, h * 0.3, h * 0.25])
	if plaque != null:
		if block and not active:
			plaque = _gold_plaque(plaque) if plaque is StyleBoxTexture else StandIn.plaque("ui/plaque_gold", [0, 0, 0, 0])
		canvas.draw_style_box(plaque, r)
	else:
		canvas.draw_rect(r, UITheme.color("paper"))
	canvas.draw_string(font, Vector2(r.position.x, r.position.y + h * 0.68), text, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, fs,
		UITheme.color("paper") if active else UITheme.color("ink"))

func _draw() -> void:
	if WorkerGuard.stands_in(self):
		return
	_hits = []
	_label_obstacles.clear()
	_name_labels.clear()
	_speech_icons.clear()
	_ui_commands.clear()
	_ui_standees.clear()
	_lit_windows.clear()
	_smoking.clear()
	if g == null:
		draw_rect(Rect2(Vector2.ZERO, size), UITheme.color("bg"))
		if _ui_overlay != null:
			_ui_overlay.queue_redraw()
		return
	_fit()
	var font = UITheme.plaque_font()   # the map's plaques and signs (Michael, Nov 29)
	var w = g.w
	var night = g.state == "night"
	var tint = Color.WHITE
	if not BESPOKE:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.12, 0.16, 0.18))
	var map_screen_rect: Rect2 = _r(_px_rect(Rect2(Vector2.ZERO, MAP_PX))) if BESPOKE else _r(OVERVIEW)
	_lighting.update_bounds(size, map_screen_rect)
	if BESPOKE:
		var base_map = _art(MAP_IMAGE, 1.0)
		if base_map != null:
			_mourning.set_dead(int(w.seed_value), w.npcs.filter(func(n): return not n.alive).size(), w.npcs.size())
			_mourning.place(base_map, map_screen_rect, _p(_px(GALLOWS_AT)))
		elif _plain_map != null:   # a build without the art: Michael's own drawing, once he's made it
			draw_texture_rect(_plain_map, map_screen_rect, false)
		else:
			draw_rect(map_screen_rect, PLAIN.ground)
			for b in BLOCK_RECTS:
				draw_rect(_r(_block_rect(b)), PLAIN.block)
				draw_rect(_r(_block_rect(b)), PLAIN.line, false, 1.5)
		# Lots: dirt under the buildings and the cottages.
		for l in MAP_PADS:
			var pad: Array = MAP_PADS[l]
			if pad[4] != "":
				var lt = _art(pad[4], 0.5)
				if lt != null:
					draw_texture_rect(lt, _r(_px_rect(Rect2(pad[0] - pad[2] / 2.0, pad[1] - pad[3] / 2.0, pad[2], pad[3]))), false, _mourning.grass_tint() if "grass" in pad[4] else tint)
		# The gallows on the central green.
		var gallows = _art("decor/gallows", 0.5)
		if gallows != null:
			var gh: float = GALLOWS_W * gallows.get_height() / gallows.get_width()
			draw_texture_rect(gallows, _r(_px_rect(Rect2(GALLOWS_AT.x - GALLOWS_W / 2.0, GALLOWS_AT.y - gh, GALLOWS_W, gh))), false, tint)
		# One lot under each cottage that's drawn, so no lot stands empty and no cottage lacks one.
		var cot_lot = _art("terrain/dirt_c", 0.3)
		if cot_lot != null:
			for n in w.npcs:
				var c: Vector2 = _home_slot(n)
				draw_texture_rect(cot_lot, _r(_px_rect(Geo.cottage_lot(c))), false, tint)
	# Dressing behind everything.
	for d in ([] if BESPOKE else DECOR):
		var t = _art("decor/" + d[0], 0.4)
		if t != null:
			var hh: float = d[2]
			var ww = hh * t.get_width() / t.get_height()
			_draw_art(t, _r(Rect2(d[1] - Vector2(ww / 2.0, 0), Vector2(ww, hh))), "contain", tint)
	# Roads: sandy paths with a dark edge, and a lamp halfway along.
	for road in ([] if BESPOKE else C.ROADS):
		var pts: Array = _road_points(road[0], road[1])
		for i in range(pts.size() - 1):
			var a = _p(pts[i])
			var b2 = _p(pts[i + 1])
			draw_line(a, b2, Color(0.2, 0.17, 0.12), 26.0 * _scale)
			draw_line(a, b2, Color(0.78, 0.66, 0.45) * tint, 20.0 * _scale)
		for i in range(1, pts.size() - 1):
			draw_circle(_p(pts[i]), 10.0 * _scale, Color(0.78, 0.66, 0.45) * tint)
		var lamp = _art("decor/lamp", 0.3)
		if lamp != null:
			var mid: Vector2 = pts[1] if pts.size() > 2 else (pts[0] + pts[1]) / 2.0
			mid += Vector2(18, -10)
			_draw_art(lamp, _r(Rect2(mid - Vector2(10, 48), Vector2(20, 48))), "contain", Color(1, 1, 1) if not night else Color(1, 0.95, 0.75))
	var unseen_badges: Array = []
	var action_markers: Array = []
	# Blocks.
	for b in BLOCK_RECTS:
		var R: Rect2 = _r(_block_rect(b))
		var here = not night and g.moved and w.loc_block(g.loc) == b
		if not BESPOKE:
			var base = _art("blocks/" + b, 0.6)
			if base != null:
				_draw_art(base, R, "cover", tint)
			else:
				draw_rect(R, BLOCK_TINT[b])
			var border = UITheme.color("accent") if (b == selected_block or here) else Color(0.12, 0.1, 0.08, 0.8)
			_ui_commands.append({"kind": "rect_outline", "rect": R, "color": border, "width": 3.0 if (b == selected_block or here) else 2.0})
		elif b == selected_block or here:
			_ui_commands.append({"kind": "rect_outline", "rect": R, "color": UITheme.color("accent"), "width": 3.0})
		if zoom_block == "" and _hover.get("kind", "") == "block" and _hover.get("id", "") == b:
			_ui_commands.append({"kind": "hover_box", "rect": R, "radius": 10, "bw": 3})
		if zoom_block == "":
			_hits.append({"rect": R, "kind": "block", "id": b, "label": C.block_name(b), "hint": "Click to look closer" if not night else "Click to choose it for your lookout"})
		# Locations and player-only buildings (the Town Hall): building sprites with a name sign.
		for l in _map_buildings_on(b):
			var LR: Rect2 = _r(_loc_rect(l))
			var art = _art(PAPER_ART[l], 0.5) if BESPOKE and PAPER_ART.has(l) else _art("buildings/" + BUILDING_ART.get(l, "cottage_red"), 0.5)
			var graves: bool = BESPOKE and l == "graveyard"   # the graveyard is drawn from its parts
			var drawn = _draw_graveyard(w, tint) if graves else (_draw_art(art, LR.grow_individual(0, LR.size.y * 0.1, 0, 0), "contain", tint) if art != null else LR)
			if BESPOKE and PAPER_ART.has(l) and not graves and art != null:
				_light_windows(PAPER_ART[l], drawn)
				_smoking.append([PAPER_ART[l], drawn, l])
			if graves and drawn.size == Vector2.ZERO:
				drawn = LR
			if art == null and _plain_map == null:   # his drawing has the buildings on it
				draw_rect(LR, PLAIN.building * tint)
				draw_rect(LR, UITheme.color("border"), false, 1.5)
			var here_l = g.moved and g.loc == l and not night
			var sign_r = drawn
			if zoom_block != "" or _scale > 0.9:
				var sign_txt: String = C.loc_name(l).trim_prefix("the ").capitalize()
				if _map_buildings_on(b).size() >= 3:
					sign_txt = SHORT_SIGNS.get(l, sign_txt)
				sign_r = _sign(font, sign_txt, Vector2(drawn.get_center().x, drawn.end.y - 4), _fs(11), here_l, false)
			elif here_l:
				_ui_commands.append({"kind": "rect_outline", "rect": drawn.grow(2), "color": UITheme.color("accent"), "width": 2.0})
			var marker: String = _action_marker(l)
			if marker != "":
				var drop: float = TOWN_HALL_MARKER_DROP if l == "town_hall" else MARKER_DROP
				action_markers.append({"art": marker, "at": Vector2(drawn.get_center().x, drawn.position.y + drawn.size.y * drop), "loc": l})
			# Someone's there you can't see yet: a count, not a name.
			var unseen = g.unseen_at_ui(l) if g.state in ["day", "talk", "approach"] else 0
			if unseen > 0:
				unseen_badges.append({"center": Vector2(sign_r.end.x + 6, sign_r.position.y - 2), "count": unseen})
			if zoom_block != "":
				if _hover.get("kind", "") == "location" and _hover.get("id", "") == l:
					_ui_commands.append({"kind": "hover_box", "rect": drawn.grow(3), "radius": 7, "bw": 2})
				var hint = "Click to spend the phase here" if not g.moved else ("Click to step over (free move)" if w.loc_block(g.loc) == b and g.loc != l else "")
				if g.state != "day":
					hint = ""
				var un = g.unseen_at_ui(l)
				var lbl = C.loc_name(l) + ((" (%d more there you can't see from here)" % un) if un > 0 else "")
				_hits.append({"rect": LR, "kind": "location", "id": l, "label": lbl, "hint": hint})
		# Homes (and crime scenes): each townsperson's own papercraft cottage in their colours
		# (Nov 8); anyone without one gets a generic cottage with their colour on the door.
		for n in w.npcs:
			if n.home_block != b:
				continue
			var HR: Rect2 = _r(_home_rect(n))
			var own = _art(cottage_art(n), 0.25)
			var cot = own if own != null else _art("buildings/" + ("cottage_red" if n.id.hash() % 2 == 0 else "cottage_blue"), 0.25)
			var hd = _draw_art(cot, HR.grow(HR.size.x * (0.22 if own != null else 0.15)), "contain", tint) if cot != null else HR
			if cot == null:
				draw_rect(HR, PLAIN.cottage)
				draw_rect(HR, PLAIN.line, false, 1.5)
			if own != null:
				_draw_mourning(n, hd)
			if own != null and n.alive:   # a dead person's cottage stays dark, and its chimney cold (Michael, Dec 25)
				_light_windows(cottage_art(n), hd)
				_smoking.append([cottage_art(n), hd, n.id])
			# Who lives here: the case board's coloured initial, small, at the bottom middle of the
			# cottage, on the overlay at every zoom (playtest 73956; Michael, Dec 21). It replaces
			# the generic cottage's coloured door dot.
			_ui_commands.append(resident_marker(n, hd))
			var sid = "scene_" + n.id
			if w.scenes.has(sid):
				draw_line(hd.position, hd.end, Color(0.85, 0.15, 0.15), 3.0)
				draw_line(hd.position + Vector2(hd.size.x, 0), hd.position + Vector2(0, hd.size.y), Color(0.85, 0.15, 0.15), 3.0)
			elif not n.alive:
				draw_line(hd.position, hd.end, Color(0.2, 0.55, 0.95), 3.0)
				draw_line(hd.position + Vector2(hd.size.x, 0), hd.position + Vector2(0, hd.size.y), Color(0.2, 0.55, 0.95), 3.0)
			if w.scenes.has(sid):
				var mark_tex = UITheme.tex(scene_mark(w.scenes[sid]))
				if mark_tex != null:
					_ui_commands.append({"kind": "scene_mark", "tex": mark_tex, "rect": scene_mark_rect(hd)})
			if zoom_block != "":
				if (_hover.get("kind", "") == "home" and _hover.get("id", "") == n.id) or (_hover.get("kind", "") == "scene" and _hover.get("id", "") == sid):
					_ui_commands.append({"kind": "hover_box", "rect": hd.grow(3), "radius": 7, "bw": 2})
				if w.scenes.has(sid):
					_hits.append({"rect": HR, "kind": "scene", "id": sid, "label": w.scenes[sid]["name"] + " (crime scene)", "hint": "Click to go and search it" if g.state == "day" else ""})
				else:
					var home_hint = ""
					if g.state == "day":
						if not (n.alive and n.at_home()):
							home_hint = "nobody's in; you can only call on someone who's home"
						elif g.moved and w.loc_block(g.loc) != b:
							home_hint = "they're in, but you've already chosen where to spend this phase"
						else:
							home_hint = "click to call on them" + (" (free move)" if g.moved else "")
					_hits.append({"rect": HR, "kind": "home", "id": n.id, "label": "%s's home" % n.name, "hint": home_hint})
		# The block's name on a sign.
		var sign_at: Vector2 = _p(_px(MAP_SIGNS[b])) + Vector2(0, _fs(16)) if BESPOKE else Vector2(R.get_center().x, R.position.y + _fs(16))
		_sign(block_sign_font(), C.block_name(b).trim_prefix("the "), sign_at, _fs(BLOCK_SIGN_FS), b == selected_block, true, true)
	# The street lamps, over the cottages behind them.
	var lamp_art = _art(Geo.LAMP_ART, 0.5) if BESPOKE else null
	if lamp_art != null:
		for foot in MAP_LAMPS:
			_draw_art(lamp_art, _r(_px_rect(Geo.lamp_box(foot))), "contain", tint)
	_air.place(map_screen_rect, _smoking)
	_queue_selection_marks()
	# Reserve the back control before placing names (it is painted afterwards).
	if zoom_block != "": _label_obstacles.append(Rect2(0, 0, 150, 46))
	# People (standees drawn in world layer; rings/nameplates queued onto UI overlay).
	_draw_people(font)
	# Building actions open now (tavern gossip, Town Hall records), over the building.
	for mk in action_markers:
		_queue_action_marker(font, mk)
	# Draw unseen (+N) location badges above standees so they are never tucked behind sprites.
	for bdg in unseen_badges:
		_ui_commands.append({"kind": "unseen_badge", "center": bdg["center"], "count": bdg["count"]})
	# Zoomed in (or smoothly zooming out): dim everything outside the block in view.
	var dim_block: String = zoom_block if zoom_block != "" else _last_zoom_block
	if _zoom_dim_alpha > 0.01 and dim_block != "" and BLOCK_RECTS.has(dim_block):
		_ui_commands.append({"kind": "zoom_dim", "rect": _r(_block_rect(dim_block)), "alpha": _zoom_dim_alpha})
	# Back button and status.
	if zoom_block != "" and show_back_sign:
		var br = _sign(font, "◀ Whole town", Vector2(70, 24), 13)
		_hits.push_front({"rect": br, "kind": "back", "id": "", "label": "Back to the whole town", "hint": ""})
	if not _hover.is_empty():
		var t2 = _hover["label"] + ((" — " + _hover["hint"]) if _hover.get("hint", "") != "" else "")
		_ui_commands.append({"kind": "hover_bar", "text": t2})
	if _ui_overlay != null:
		_ui_overlay.queue_redraw()

func _draw_ui_overlay() -> void:
	if _ui_overlay == null:
		return
	if WorkerGuard.stands_in(_ui_overlay):
		return
	var canvas: Control = _ui_overlay
	var font = UITheme.plaque_font()   # the map's plaques and signs (Michael, Nov 29)
	var standee_tint: Color = _lighting.standee_tint()
	var lit: float = _lighting.lamp_level()
	if lit > 0.0:
		for lw in _lit_windows:
			canvas.draw_texture_rect(lw[0], lw[1], false, Color(1, 1, 1, lit))
	for sd in _ui_standees:
		canvas.draw_texture_rect(sd["tex"], sd["rect"], false, standee_tint)
	for cmd in _ui_commands:
		match cmd["kind"]:
			"sign":
				_draw_sign_on(canvas, block_sign_font() if cmd["block"] else font, cmd["rect"], cmd["text"], cmd["fs"], cmd["active"], cmd["block"])
			"rect_outline":
				canvas.draw_rect(cmd["rect"], cmd["color"], false, cmd["width"])
			"hover_box":
				var r_box: Rect2 = cmd["rect"]
				var rad: int = int(cmd.get("radius", 8))
				var bw: int = int(cmd.get("bw", 2))
				var outer := StyleBoxFlat.new()
				outer.bg_color = Color(0, 0, 0, 0)
				outer.border_color = HOVER_BORDER
				outer.set_border_width_all(bw)
				outer.set_corner_radius_all(rad)
				outer.shadow_color = HOVER_OUTER_GLOW
				outer.shadow_size = 4
				canvas.draw_style_box(outer, r_box)
				# Subtle inner rim glow just inside the border for texture (no cloudy fill).
				var inner_r: Rect2 = r_box.grow(-bw)
				if inner_r.size.x > 4.0 and inner_r.size.y > 4.0:
					var inner := StyleBoxFlat.new()
					inner.bg_color = Color(0, 0, 0, 0)
					inner.border_color = HOVER_INNER
					inner.set_border_width_all(2)
					inner.set_corner_radius_all(maxi(2, rad - bw))
					canvas.draw_style_box(inner, inner_r)
			"arc":
				canvas.draw_arc(cmd["center"], cmd["radius"], 0, TAU, cmd["points"], cmd["color"], cmd["width"])
			"name_label":
				var label: Rect2 = cmd["rect"]
				canvas.draw_style_box(UITheme.flat(Color(0.06, 0.07, 0.1, 0.82), Color(0.25, 0.22, 0.18, 0.65), 1, 4, 2), label)
				canvas.draw_string(font, label.position + Vector2(0, cmd["fs"]), cmd["name"], HORIZONTAL_ALIGNMENT_CENTER, label.size.x, cmd["fs"], cmd["color"])
			"action_marker":
				var r: Rect2 = cmd["rect"]
				canvas.draw_circle(Vector2(r.get_center().x, r.end.y - 2), r.size.x * 0.22, Color(0, 0, 0, 0.25))
				canvas.draw_texture_rect(cmd["tex"], r, false, Color(0.55, 0.55, 0.55, 0.6) if cmd.get("grey", false) else Color.WHITE)
				if cmd.has("pill"):
					var pill: Rect2 = cmd["pill"]
					canvas.draw_style_box(UITheme.flat(UITheme.color("paper"), UITheme.color("border"), 1, 8, 0), pill)
					canvas.draw_string(font, pill.position + Vector2(5, cmd["pill_fs"] + 1), cmd["pill_txt"], HORIZONTAL_ALIGNMENT_LEFT, -1, cmd["pill_fs"], UITheme.color("ink"))
			"resident":
				var rc: Vector2 = cmd["center"]
				var rrad: float = cmd["r"]
				canvas.draw_circle(rc + Vector2(1.0, 1.5), rrad, Color(0, 0, 0, 0.4))
				canvas.draw_circle(rc, rrad, cmd["color"])
				canvas.draw_arc(rc, rrad, 0, TAU, 24, Color(0.08, 0.08, 0.1, 0.85), 1.5)
				var rfs: int = int(rrad * 1.15)
				canvas.draw_string(UITheme.serif(), rc + Vector2(-rrad, rfs * 0.36), cmd["initial"], HORIZONTAL_ALIGNMENT_CENTER, rrad * 2.0, rfs, UITheme.color("ink"))
			"speech_icon", "scene_mark":
				canvas.draw_texture_rect(cmd["tex"], cmd["rect"], false, Color.WHITE)
			"unseen_badge":
				var bc: Vector2 = cmd["center"]
				var br = maxf(9.0, 11.0 * _scale)
				canvas.draw_circle(bc, br, UITheme.color("red"))
				canvas.draw_arc(bc, br, 0, TAU, 20, UITheme.color("border"), 1.5)
				canvas.draw_string(font, Vector2(bc.x - br, bc.y + br * 0.4), "+%d" % cmd["count"], HORIZONTAL_ALIGNMENT_CENTER, br * 2.0, int(br * 1.1), UITheme.color("paper"))
			"zoom_dim":
				var Z: Rect2 = cmd["rect"]
				var dim = Color(0.04, 0.05, 0.08, float(cmd.get("alpha", 0.72)))
				canvas.draw_rect(Rect2(0, 0, size.x, Z.position.y), dim)
				canvas.draw_rect(Rect2(0, Z.end.y, size.x, size.y - Z.end.y), dim)
				canvas.draw_rect(Rect2(0, Z.position.y, Z.position.x, Z.size.y), dim)
				canvas.draw_rect(Rect2(Z.end.x, Z.position.y, size.x - Z.end.x, Z.size.y), dim)
			"hover_bar":
				var t2: String = cmd["text"]
				var tw = font.get_string_size(t2, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 24
				var tr = Rect2(Vector2(8, size.y - 32), Vector2(minf(size.x - 16, tw), 26))
				canvas.draw_style_box(UITheme.flat(UITheme.color("paper"), UITheme.color("border"), 1, 3, 4), tr)
				canvas.draw_string(font, tr.position + Vector2(9, 18), t2, HORIZONTAL_ALIGNMENT_LEFT, tr.size.x - 12, 16, UITheme.color("ink"))

## A building's action marker while it's open: tavern gossip in the evening, the Town Hall's
## records in the morning and afternoon while reads are left. "" when none.
func _action_marker(l: String) -> String:
	if g == null or g.state != "day" or g.w.game_over:
		return ""
	if l == "tavern" and g.w.phase == C.EVENING:
		return "ui/map_markers/tavern_gossip"
	if l == "town_hall" and g.w.phase in [C.MORNING, C.AFTERNOON] and g.w.town_hall_uses_left > 0:
		return "ui/map_markers/town_hall_records"
	return ""

## Where an action marker's foot stands, as a share of its building's height from the top. The Town
## Hall's sits lower, on the building, so it doesn't cover the cottage above (Michael, Dec 22).
const MARKER_DROP = 0.25
const TOWN_HALL_MARKER_DROP = 0.425

func _queue_action_marker(font, mk: Dictionary) -> void:
	var t = UITheme.tex(mk.art, 0.25)
	if t == null:
		return
	var h: float = maxf(40.0, 64.0 * _scale)
	var wdt: float = h * t.get_width() / t.get_height()
	var r := Rect2(mk.at - Vector2(wdt / 2.0, h), Vector2(wdt, h))
	var cmd := {"kind": "action_marker", "tex": t, "rect": r}
	var tip: String = "Tavern gossip: listen to the town's talk this evening" if mk.loc == "tavern" else "Town Hall records: %d of %d reads left" % [g.w.town_hall_uses_left, Tuning.Setup.TOWN_HALL_USES_PER_CASE]
	# Read today: still shown, greyed, with Michael's refusal line as its tooltip (Dec 7).
	if mk.loc == "town_hall" and not g.w.town_hall_open_today():
		tip = TOWN_HALL_READ_TODAY
		cmd["grey"] = true
	if zoom_block != "":
		_hits.push_front({"rect": r, "kind": "location", "id": mk.loc, "label": tip, "hint": "click to go there" if not g.moved else ""})
	if mk.loc == "town_hall":
		var txt: String = "%d/%d" % [g.w.town_hall_uses_left, Tuning.Setup.TOWN_HALL_USES_PER_CASE]
		var fs: int = maxi(13, _fs(15))
		var tw: float = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 10
		cmd["pill"] = Rect2(Vector2(r.end.x - tw * 0.4, r.position.y - 2), Vector2(tw, fs + 6))
		cmd["pill_fs"] = fs
		cmd["pill_txt"] = txt
	_ui_commands.append(cmd)

## The selected person's places: home and workplace in their colour, the haunts you've been
## told about in a fainter version of it.
func _queue_selection_marks() -> void:
	if selected_npc == "" or not g.w.by_id.has(selected_npc):
		return
	var n = g.w.by_id[selected_npc]
	var col: Color = C.npc_color(n.id)
	var w2 = maxf(2.0, 3.0 * _scale)
	_ui_commands.append({"kind": "rect_outline", "rect": _r(_home_rect(n)).grow(4), "color": col, "width": w2})
	if C.LOCATIONS.has(n.work):
		_ui_commands.append({"kind": "rect_outline", "rect": _r(_loc_rect(n.work)).grow(3), "color": col, "width": w2})
	for l in g.known_haunts.get(n.id, []):
		if C.LOCATIONS.has(l):
			_ui_commands.append({"kind": "rect_outline", "rect": _r(_loc_rect(l)).grow(3), "color": Color(col.r, col.g, col.b, 0.45), "width": maxf(1.5, 2.0 * _scale)})

## How far below the top of the standee's box each bubble is anchored, as a share of the
## standee's height (Michael, Dec 20: the free bubble floated too far above the head, as the
## art leaves room over it, and the busy bubble sat low enough to hide the talkers).
const FREE_DROP = 0.10
const BUSY_DROP = 0.08

## Where a speech bubble sits: the busy bubble centred on `anchor` (between the two
## talkers), the free bubble centred over `anchor` (the top of one person's standee).
## Sized from the standee height, capped so a zoomed-in map doesn't grow giant bubbles.
static func speech_icon_rect(anchor: Vector2, standee_h: float, busy: bool) -> Rect2:
	var w: float = clampf(standee_h * (0.62 if busy else 0.52), 26.0 if busy else 22.0, 58.0 if busy else 48.0)
	var h: float = w * (320.0 / 401.0 if busy else 320.0 / 415.0)
	if busy:
		return Rect2(anchor - Vector2(w, h) / 2.0, Vector2(w, h))
	return Rect2(Vector2(anchor.x - w / 2.0, anchor.y - h - 2.0), Vector2(w, h))

## The resident marker for `n`'s cottage drawn in `cottage`: their colour and initial, centred
## on the cottage's bottom edge, sized from the cottage (8 to 15 px radius), faded once they've
## died (Michael, Dec 21).
static func resident_marker(n, cottage: Rect2) -> Dictionary:
	var r: float = clampf(cottage.size.x * 0.15, 8.0, 15.0)
	var col: Color = C.npc_color(n.id)
	return {"kind": "resident", "center": Vector2(cottage.get_center().x, cottage.end.y - r * 0.6), "r": r,
		"color": col if n.alive else Color(col, 0.45), "initial": n.name.substr(0, 1)}

## A Demon victim's cottage carries a mark at its top left: a question mark while its trace is
## still to be found, a checkmark once the player has searched it (Michael, Dec 20).
static func scene_mark(scene: Dictionary) -> String:
	return "ui/map_markers/scene_searched" if bool(scene.get("searched", false)) else "ui/map_markers/scene_unsearched"

## The mark sits over the cottage art's top-left corner, sized from the cottage and capped
## so it stays a small badge at every zoom.
static func scene_mark_rect(cottage: Rect2) -> Rect2:
	var s: float = clampf(cottage.size.x * 0.3, 14.0, 34.0)
	return Rect2(cottage.position - Vector2(s, s) * 0.2, Vector2(s, s))

## Queue one busy/free speech bubble and its hover tooltip. The hit is tooltip-only
## (kind "speech"): clicking it changes nothing, so the whole-town view still exposes
## blocks only and a zoomed standee keeps its own profile click.
func _queue_speech_icon(busy: bool, id: String, partner: String, rect: Rect2, label: String, hint: String) -> void:
	var tex = UITheme.tex("ui/map_markers/speech_busy" if busy else "ui/map_markers/speech_free", 0.25)
	if tex == null:
		return
	_ui_commands.append({"kind": "speech_icon", "tex": tex, "rect": rect})
	_speech_icons.append({"busy": busy, "id": id, "partner": partner, "rect": rect, "label": label, "hint": hint})
	_hits.push_front({"rect": rect, "kind": "speech", "id": id, "label": label, "hint": hint})

## Rows of people at one spot, with each talking pair kept side by side in the same row.
## Other people keep their existing order; a pair that would straddle a row break moves
## together to the next row.
static func people_rows(members: Array, per_row: int) -> Array:
	var by_id: Dictionary = {}
	for n in members:
		by_id[n.id] = n
	var units: Array = []
	var placed: Dictionary = {}
	for n in members:
		if placed.has(n.id):
			continue
		var unit: Array = [n]
		placed[n.id] = true
		if n.busy_with != "" and by_id.has(n.busy_with) and not placed.has(n.busy_with):
			unit.append(by_id[n.busy_with])
			placed[n.busy_with] = true
		units.append(unit)
	var rows: Array = []
	var row: Array = []
	for unit in units:
		if not row.is_empty() and row.size() + unit.size() > maxi(1, per_row):
			rows.append(row)
			row = []
		row.append_array(unit)
	if not row.is_empty():
		rows.append(row)
	return rows

## Where each living person is drawn, following what the player can actually see: a paper
## standee of them at their building, in the street, or at their home.
func _draw_people(font) -> void:
	var w = g.w
	var night = g.state == "night"
	var groups = {}  # virtual rect key -> [npc]
	var rects = {}
	for n in w.living():
		if not g.can_see_ui(n):
			continue  # out of sight until the player is on their block
		var rect: Rect2
		if night or n.at_home():
			rect = _home_rect(n)
		elif C.LOCATIONS.has(n.loc):
			rect = _loc_rect(n.loc)
		else:
			rect = _street_rect(w.loc_block(n.loc))
		var key = str(rect)
		if not groups.has(key):
			groups[key] = []
			rects[key] = rect
		groups[key].append(n)
	var h = clampf(62.0 * _scale, 25.0, 138.0)   # 15% up on Nov 8
	var lf = mini(_fs(12), 19)
	for key in groups:
		var rect: Rect2 = rects[key]
		var members: Array = groups[key]
		var sr: Rect2 = _r(rect)
		# A crowd at one spot spreads a little wider than the building and shrinks to fit;
		# while the zoom animates it already takes the rows it will have when the zoom ends:
		# the standees' height is capped while the map scales freely, so working the rows out
		# each frame moved people between rows mid-zoom (Michael, Dec 20: standees "jitter").
		var fit: Dictionary = crowd_fit(rect.size.x, members.size(), _scale_at(_view_rect()) if _zooming() else _scale)
		var hh = h * fit.shrink
		var per_row: int = fit.per_row
		var step = hh * 0.78
		var placements: Array = []
		var rows: Array = people_rows(members, per_row)
		for row_index in range(rows.size()):
			for col in range(rows[row_index].size()):
				placements.append({"n": rows[row_index][col], "row": row_index, "col": col, "in_row": rows[row_index].size()})
		# At a building, stand on top of its name plaque (centred 4 px above the building's
		# foot, _fs(11) * 1.9 tall) rather than over it; at home, just below the cottage.
		var base_y = sr.end.y - (4.0 + _fs(11) * 0.95 - 2.0 if C.LOCATIONS.has(_loc_of_rect(rect)) else -hh * 0.15)
		var placed_people: Dictionary = {}
		for i in range(placements.size()):
			var n = placements[i].n
			var row: int = placements[i].row
			var in_row: int = placements[i].in_row
			var x0 = sr.get_center().x - (in_row - 1) * step / 2.0
			var foot = Vector2(x0 + placements[i].col * step, base_y - row * hh * 0.55)
			var t = _art("standees/" + n.id, 0.3)
			var rr = Rect2(foot - Vector2(hh * 0.4, hh), Vector2(hh * 0.8, hh))
			if not StandIn.needed():
				draw_circle(foot + Vector2(0, -2), hh * 0.3, Color(0, 0, 0, 0.35))
			if t != null:
				rr = _contain_rect(t, rr)
				_ui_standees.append({"tex": t, "rect": rr})   # above the grade, with a milder tint
			else:
				draw_circle(rr.get_center(), hh * 0.3, C.npc_color(n.id))
			placed_people[n.id] = {"n": n, "foot": foot, "rect": rr, "hh": hh}
			if n.id == selected_npc:
				_ui_commands.append({"kind": "rect_outline", "rect": rr.grow(3), "color": C.npc_color(n.id), "width": 3.0})
				_ui_commands.append({"kind": "rect_outline", "rect": rr.grow(1), "color": Color(1, 1, 1, 0.9), "width": 1.5})
			var person_block: String = n.home_block if night or n.at_home() else w.loc_block(n.loc)
			if zoom_block != "" and person_block == zoom_block:
				var lfs = lf if members.size() <= 2 else maxi(11, int(lf * 0.85))
				var width: float = font.get_string_size(n.name, HORIZONTAL_ALIGNMENT_LEFT, -1, lfs).x + 8
				var desired = Rect2(Vector2(foot.x - width / 2.0, foot.y + 2 + (lfs if (i % 2 == 1 and members.size() > 2) else 0)), Vector2(width, lfs + 5))
				var label_bounds = Rect2(Vector2(4, 4), size - Vector2(8, 40))
				if BLOCK_RECTS.has(zoom_block): label_bounds = label_bounds.intersection(_r(_block_rect(zoom_block)).grow(-4))
				var label = name_label_rect(desired, _label_obstacles, label_bounds)
				_label_obstacles.append(label)
				_name_labels.append({"id": n.id, "rect": label})
				_ui_commands.append({"kind": "name_label", "rect": label, "name": n.name, "fs": lfs, "color": C.npc_color(n.id)})
			var hint = ""
			if g.state in ["day", "talk", "approach"]:
				if n.busy_with != "":
					hint = "busy talking; click to inspect their profile"
				elif n.silenced:
					hint = "silenced; click to inspect their profile"
				elif n.available():
					hint = "free to talk; click to inspect their profile"
				else:
					hint = "click to inspect their profile"
			elif g.state == "night":
				hint = "click to choose them for your ward" if g.w.tools["ward"] > 0 else ""
			if zoom_block != "":
				if _hover.get("kind", "") == "npc" and _hover.get("id", "") == n.id:
					_ui_commands.append({"kind": "hover_box", "rect": rr.grow(3), "radius": 7, "bw": 2})
				_hits.push_front({"rect": rr, "kind": "npc", "id": n.id, "label": "%s the %s" % [n.name, n.occupation], "hint": hint})
		# Speech bubbles: one busy bubble between a talking pair, one free bubble over
		# each person who could talk. Nobody at home, silenced, or out at night gets one.
		if g.state in ["day", "talk", "approach"]:
			var bubbled: Dictionary = {}
			for placement in placements:
				var person = placement.n
				if bubbled.has(person.id):
					continue
				var here: Dictionary = placed_people[person.id]
				if person.busy_with != "" and placed_people.has(person.busy_with):
					var partner: Dictionary = placed_people[person.busy_with]
					var anchor := Vector2((here.foot.x + partner.foot.x) / 2.0,
						minf(here.rect.position.y, partner.rect.position.y) + BUSY_DROP * hh)
					_queue_speech_icon(true, person.id, person.busy_with,
						speech_icon_rect(anchor, hh, true),
						"%s and %s" % [person.name, partner.n.name],
						"busy talking with each other")
					bubbled[person.id] = true
					bubbled[person.busy_with] = true
				elif person.busy_with != "":
					_queue_speech_icon(true, person.id, person.busy_with,
						speech_icon_rect(Vector2(here.foot.x, here.rect.position.y + BUSY_DROP * hh), hh, true),
						person.name, "busy talking")
					bubbled[person.id] = true
				elif person.available() and not person.silenced:
					_queue_speech_icon(false, person.id, "",
						speech_icon_rect(Vector2(here.foot.x, here.rect.position.y + FREE_DROP * hh), hh, false),
						"%s the %s" % [person.name, person.occupation], "free to talk")
					bubbled[person.id] = true

## Search nearest rows first, then columns, keeping names off place signs and
## preceding names. This uses screen geometry only; portraits/hit targets stay put.
static func name_label_rect(desired: Rect2, obstacles: Array, bounds: Rect2) -> Rect2:
	var width = minf(desired.size.x, bounds.size.x)
	var start = Vector2(clampf(desired.position.x, bounds.position.x, bounds.end.x - width), clampf(desired.position.y, bounds.position.y, bounds.end.y - desired.size.y))
	var step = desired.size.y + 4.0
	var rows = int(ceil(bounds.size.y / step))
	var columns = int(ceil(bounds.size.x / (width + 4.0)))
	for distance in range(rows + columns + 1):
		for column in range(-mini(distance, columns), mini(distance, columns) + 1):
			var row = distance - absi(column)
			for direction in ([1] if row == 0 else [1, -1]):
				var candidate = Rect2(start + Vector2(column * (width + 4.0), row * direction * step), Vector2(width, desired.size.y))
				if bounds.encloses(candidate) and not obstacles.any(func(r): return r.grow(2).intersects(candidate)):
					return candidate
	return Rect2(start, Vector2(width, desired.size.y)) # Extremely crowded/tiny view: retain the name.

# ---------------------------------------------------------------- input

## The topmost hit under `pos`. A click passes through the speech bubbles, whose hit is for
## their hover tooltip only, to the block or standee underneath (review of #889).
func _hit_at(pos: Vector2, for_click: bool = false) -> Dictionary:
	for h in _hits:
		if for_click and h["kind"] == "speech":
			continue
		if h["rect"].has_point(pos):
			return h
	return {}

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseMotion:
		var h = _hit_at(ev.position)
		if h.get("rect", null) != _hover.get("rect", null) or h.get("id", "") != _hover.get("id", ""):
			_hover = h
			queue_redraw()
	elif ev is InputEventMouseButton and ev.pressed:
		if ev.button_index == MOUSE_BUTTON_RIGHT and zoom_block != "":
			zoom_to("")
			clicked.emit("back", "")
			return
		if ev.button_index != MOUSE_BUTTON_LEFT:
			return
		var h = _hit_at(ev.position, true)
		if h.is_empty():
			return
		match h["kind"]:
			"back":
				zoom_to("")
				clicked.emit("back", "")
			"block":
				if g.state == "night":
					selected_block = h["id"]
				zoom_to(h["id"])
				clicked.emit("block", h["id"])
			_:
				clicked.emit(h["kind"], h["id"])
				queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()
	elif what == NOTIFICATION_MOUSE_EXIT:
		_hover = {}
		queue_redraw()
