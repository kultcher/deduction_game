## The Case Workshop's string (Limner; Michael, Dec 26: "make the case workshop evoke the 'red string case board' more
## ... textured like string or twine, maybe sags a little bit between resting connected cards ... a satisfying 'tack to
## the board' animation"). Draws ui/workshop_canvas_view.gd's links: twine pinned to the cards with tacks, a loose end
## that follows the cursor while a link is being made, and a tack pressed home when it lands.
## Everything is drawn in code, with no picture files.
##
## It draws on canvas items of its own, one behind the cards and one over them, so a swinging string never redraws the
## cards. At rest nothing runs: the canvas redraws only when it's panned, zoomed or changed, as before.
## Reduced motion: strings hang still, and a tack is simply there.
extends Node

## Dyed string on a cork board (Michael, Dec 26): gold supports, red contradicts, teal for the rest, as the links have
## always been coloured.
const DYES = {"supports": Color("d9a94a"), "contradicts": Color("c8392f"), "": Color("5fa9a8")}

const UNDYED = Color("d8c49a")   # the loose string in hand, before it's known what kind of link it makes

const THICK := 5.0                # the string's width on a board at full size
const PIN := 9.0                  # a tack's radius
const SLIDE := 0.30                # how far along the card's edge a tack may go: clear of its face and its day tag
const STEP := 26.0                # screen px of string to one stamp of the twine picture
const SETTLE := 0.75              # seconds from the tack landing until the string is still
const DROP := 0.13                # seconds for the tack to be pressed in
const LEAD := 0.10                # the tack's sound strikes this long after it starts, so it starts early

static var _twine: ImageTexture
static var _fine: ImageTexture    # the same, plainer, for a board that's zoomed out
static var _tacks: Dictionary = {}

var view: Control                 # the canvas
var back: RID                     # the board itself
var under: RID
var over: RID
var _loose := Vector2.ZERO        # the held string's belly: where it is and how fast it's going
var _speed := Vector2.ZERO
var _held_at := Vector2.ZERO
var _landing := {}                # "from>to" -> seconds since the tack was let go
var _from := {}                   # "from>to" -> where the cursor let go
var _was_linking := ""
var _last := [Vector2.ZERO, Vector2.ZERO]   # the string in hand, from its tack to the cursor
var _made := false                # it was tacked down, rather than let go
var _falling := -1.0              # seconds since it was let go, or -1
const FALL := 0.45
var _strung: Array = []           # [link, its points] as last drawn, to find the one under the cursor
var _over := ""                   # "from>to" of the string pointed at
var _cut: Array = []              # a cut string's two ends as they fall: [tack, loose end, colour, seconds]
var labels: Array = []            # where the canvas writes each link's words
var _on_land := {}                # "from>to" -> what to do as its tack goes in (the sound)
var _board                        # the board last drawn
var _model                        # whose links are landing: another tab's board starts at rest

func setup(canvas: Control) -> void:
	view = canvas
	back = RenderingServer.canvas_item_create()
	under = RenderingServer.canvas_item_create()
	for ci in [back, under]:
		RenderingServer.canvas_item_set_parent(ci, canvas.get_canvas_item())
		RenderingServer.canvas_item_set_draw_behind_parent(ci, true)
	RenderingServer.canvas_item_set_draw_index(back, -2)
	RenderingServer.canvas_item_set_draw_index(under, -1)
	over = RenderingServer.canvas_item_create()
	RenderingServer.canvas_item_set_parent(over, canvas.get_canvas_item())
	for ci in [back, under, over]:
		RenderingServer.canvas_item_set_default_texture_filter(ci, RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS)
		RenderingServer.canvas_item_set_default_texture_repeat(ci, RenderingServer.CANVAS_ITEM_TEXTURE_REPEAT_ENABLED)
	set_process(false)

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for ci in [back, under, over]:
			if ci.is_valid():
				RenderingServer.free_rid(ci)

## Reduced motion, read from the settings file once for each link, not on every movement of the mouse.
var _still := false
func _read_still() -> void:
	_still = preload("res://ui/game_settings.gd").reduced_motion()

static func dye(kind: String) -> Color:
	return DYES.get(kind, DYES[""])

## A link's colour: paler when the case uses neither of its cards (view.outside).
func _dyed(edge: Dictionary) -> Color:
	var color: Color = dye(edge.kind)
	return Color(color.lerp(Color(0.62, 0.57, 0.5), 0.55), 0.75) if view.outside.has(edge.from) and view.outside.has(edge.to) else color

# ---------------------------------------------------------------- where a string hangs

## A link's two tacks: top to bottom between cards one above the other, side to side between neighbours.
func ends(a: Rect2, b: Rect2) -> Array:
	var z: float = view.zoom
	if a.end.y <= b.position.y or b.end.y <= a.position.y:
		var up: bool = a.get_center().y > b.get_center().y
		return [Vector2(_toward(a, b), a.position.y if up else a.end.y),
			Vector2(_toward(b, a), b.end.y if up else b.position.y)]
	var right: bool = a.get_center().x < b.get_center().x
	var y: float = maxf(minf(a.end.y, b.end.y) - 28.0 * z, maxf(a.position.y, b.position.y) + 12.0 * z)   # level, low on both: clear of the words and of any assumption tabs
	return [Vector2(a.end.x if right else a.position.x, y), Vector2(b.position.x if right else b.end.x, y)]

## Where along its top or bottom edge a card's tack goes: toward the other card, so strings meeting at one card spread
## out.
func _toward(card: Rect2, other: Rect2) -> float:
	var mid: float = card.get_center().x
	var aside: float = maxf(other.position.x - card.end.x, card.position.x - other.end.x)
	var apart: float = maxf(other.position.y - card.end.y, card.position.y - other.end.y)
	if aside > maxf(apart, 0.0) * 1.5:   # far off to one side: from the very corner, so it never crosses the header
		return card.end.x if other.position.x > mid else card.position.x
	return mid + clampf((other.get_center().x - mid) * 0.3, -card.size.x * SLIDE, card.size.x * SLIDE)

## How far a resting string's middle hangs below the straight line: more over a wider gap, but never so much that it
## dives behind the card it leaves.
func sag(from: Vector2, to: Vector2) -> float:
	var wide: float = absf(to.x - from.x)
	return minf(wide * 0.15 + 5.0 * view.zoom, absf(to.y - from.y) * 0.24 + (34.0 * view.zoom if absf(to.y - from.y) < 30.0 * view.zoom else 0.0))

## The string from one tack to the other with its middle pulled by `belly`, in even lengths.
func hang(from: Vector2, to: Vector2, belly: Vector2) -> PackedVector2Array:
	var raw := PackedVector2Array()
	var total := 0.0
	for i in range(33):
		var t: float = i / 32.0
		raw.append(from.lerp(to, t) + belly * 4.0 * t * (1.0 - t))
		if i > 0:
			total += raw[i].distance_to(raw[i - 1])
	var n: int = maxi(2, roundi(total / STEP))
	var out := PackedVector2Array([raw[0]])
	var walked := 0.0
	for i in range(1, 33):
		var piece: float = raw[i].distance_to(raw[i - 1])
		while out.size() < n and walked + piece >= total * out.size() / n:
			out.append(raw[i - 1].lerp(raw[i], (total * out.size() / n - walked) / maxf(piece, 0.001)))
		walked += piece
	out.append(to)
	return out

# ---------------------------------------------------------------- drawing

## The cork board behind everything.
func board() -> void:
	RenderingServer.canvas_item_clear(back)
	RenderingServer.canvas_item_add_rect(back, Rect2(Vector2.ZERO, view.size), CORK_BASE)
	if _cork == null:
		_cork = _cork_picture()
	if not _cork.changed.is_connected(view.queue_redraw):   # it's made off the main thread the first time
		_cork.changed.connect(view.queue_redraw)
	var tile: float = CORK_TILE * maxf(view.zoom, 0.7)
	var at := Vector2(fposmod(view.pan.x, tile) - tile, fposmod(view.pan.y, tile) - tile)
	RenderingServer.canvas_item_add_texture_rect(back, Rect2(at, (view.size / tile).ceil() * tile + Vector2(tile, tile)), _cork.get_rid(), true, Color.WHITE)

## Draws every link. The canvas calls this from its own draw, once it knows where the cards are.
func render() -> void:
	RenderingServer.canvas_item_clear(under)
	RenderingServer.canvas_item_clear(over)
	RenderingServer.canvas_item_set_draw_index(over, 100)
	labels = []
	_strung = []
	if view.model == null:
		return
	var pins: Array = []
	var ready: Array = view.model.links.filter(func(e): return view.hit.has(e.from) and view.hit.has(e.to))
	var hung: Array = []
	for edge in ready:
		var a: Rect2 = view.hit[edge.from]
		var b: Rect2 = view.hit[edge.to]
		var e: Array = ends(a, b)
		var key: String = edge.from + ">" + edge.to
		var belly := Vector2(0, sag(e[0], e[1]))
		var press := 1.0
		if _landing.has(key):
			var t: float = _landing[key]
			press = clampf(t / DROP, 0.0, 1.0)
			var was: Vector2 = _from.get(key, e[1])
			e[_let_go_end(key)] = was.lerp(e[_let_go_end(key)], 1.0 - pow(1.0 - press, 3.0))
			if t > DROP:   # the pull runs back along the string, and it bounces until it's still
				var s: float = t - DROP
				belly.y *= 1.0 - 1.5 * exp(-6.5 * s) * cos(s * 24.0)
			else:
				belly *= 1.0 - 0.5 * press
		var pts := hang(e[0], e[1], belly)
		hung.append([edge, a, b, pts])
		_strung.append([edge, pts])
		_shadow(pts)
		pins.append([e[0], edge.kind, press if _let_go_end(key) == 0 else 1.0, key])
		pins.append([e[1], edge.kind, press if _let_go_end(key) == 1 else 1.0, key])
	for h in hung:
		if h[0].from + ">" + h[0].to == _over:   # pointed at: a soft light along it
			_strip(under, h[3], _width() * 3.4, Color(1.0, 0.93, 0.75, 0.75), _tacks["soft"].get_rid())   # wide enough to show on a short one (Herald on #1505)
		_string(under, h[3], _dyed(h[0]))
	for h in hung:
		var pts: PackedVector2Array = h[3]
		# Each end lies over its own card, up to the tack.
		_string(over, _within(pts, h[1]), _dyed(h[0]))
		var back := pts.duplicate()
		back.reverse()
		_string(over, _within(back, h[2]), _dyed(h[0]))
		match points(h[0]):
			"to": _arrow(pts, h[2], _dyed(h[0]))
			"from": _arrow(back, h[1], _dyed(h[0]))
		labels.append({"edge": h[0], "at": pts[int(pts.size() * (0.44 if view.zoom > 0.6 else 0.32))], "color": dye(h[0].kind).lightened(0.15)})
	if view.linking != "" and view.hit.has(view.linking):
		var from: Vector2 = _hold_from()
		var to: Vector2 = view.get_local_mouse_position() + Vector2(0, -2)
		_last = [from, to]
		var pts := hang(from, to, _loose)
		_shadow(pts, over, 1.6)
		_string(over, pts, UNDYED)
		pins.append([from, "held", 1.0, ""])
		pins.append([to, "held", 0.0, ""])
	for c in _cut:
		var t: float = c[3] / FALL
		var end: Vector2 = Vector2(c[1]).lerp(c[0] + Vector2(0, c[0].distance_to(c[1])), t * t)
		var fade: float = 1.0 - t * t
		_string(over, hang(c[0], end, Vector2(0, 14.0 * view.zoom)), Color(c[2], fade))
		_tack(c[0] + Vector2(0, 26.0 * view.zoom * t * t), Color(c[2], fade), 1.0, -1.0)
	if view.linking == "" and _falling >= 0.0:
		var t: float = _falling / FALL
		var end: Vector2 = Vector2(_last[1]).lerp(_last[0] + Vector2(0, _last[0].distance_to(_last[1])), t * t)
		_string(over, hang(_last[0], end, Vector2(0, 30.0 * view.zoom)), Color(UNDYED, 1.0 - t * t))
	for p in pins:
		_tack(p[0], UNDYED if p[1] == "held" else dye(p[1]), p[2], _landing.get(p[3], 9.0) - DROP if p[2] >= 1.0 else -1.0)

## Which end the player let go of: the link may be stored the other way round from how it was drawn.
func _let_go_end(key: String) -> int:
	return int(_from.get(key + "#end", 1))

func _hold_from() -> Vector2:
	var r: Rect2 = view.hit[view.linking]
	var to: Vector2 = view.get_local_mouse_position()
	if to.y < r.position.y:
		return Vector2(_toward(r, Rect2(to, Vector2.ZERO)), r.position.y)
	if to.y > r.end.y:
		return Vector2(_toward(r, Rect2(to, Vector2.ZERO)), r.end.y)
	return Vector2(r.end.x if to.x > r.get_center().x else r.position.x, clampf(to.y, r.position.y, r.end.y))

func _within(pts: PackedVector2Array, card: Rect2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(pts.size()):
		if i > 0 and not card.has_point(pts[i]):
			# Stop where it crosses the card's edge.
			var lo: Vector2 = pts[i - 1]
			var hi: Vector2 = pts[i]
			for k in range(7):
				var mid: Vector2 = (lo + hi) / 2.0
				if card.has_point(mid):
					lo = mid
				else:
					hi = mid
			out.append(lo)
			break
		out.append(pts[i])
	return out

func _width() -> float:
	return maxf(2.4, THICK * view.zoom)

func _strip(ci: RID, pts: PackedVector2Array, half: float, color: Color, tex: RID, offset := Vector2.ZERO) -> void:
	if pts.size() < 2:
		return
	var verts := PackedVector2Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	var u := 0.0
	for i in range(pts.size()):
		var along: Vector2 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		if i > 0:
			u += pts[i].distance_to(pts[i - 1]) / (THICK * 4.0 * maxf(view.zoom, 0.48))
		for s in [-1.0, 1.0]:
			verts.append(pts[i] + along.orthogonal() * half * s + offset)
			uvs.append(Vector2(u, 0.5 + 0.5 * s))
		if i > 0:
			var k: int = i * 2
			idx.append_array([k - 2, k - 1, k, k - 1, k + 1, k])
	RenderingServer.canvas_item_add_triangle_array(ci, idx, verts, PackedColorArray([color]), uvs, PackedInt32Array(), PackedFloat32Array(), tex)

func _string(ci: RID, pts: PackedVector2Array, color: Color) -> void:
	_make()
	# A thin dark edge, so gold reads on cork; then the string. Its picture has a clear margin for stray fibres.
	_strip(ci, pts, _width() * 1.08, Color(0.06, 0.04, 0.03, 0.8 * color.a), _fine.get_rid())
	_strip(ci, pts, _width() * 0.8, color, (_twine if view.zoom > 0.55 else _fine).get_rid())

func _shadow(pts: PackedVector2Array, ci: RID = under, lift := 1.0) -> void:
	_make()
	_strip(ci, pts, _width() * 0.95, Color(0, 0, 0, 0.42), _tacks["soft"].get_rid(), Vector2(2.0, 5.0) * view.zoom * lift)

## Which end of a link its arrow is by: "to", "from", or "" for none. Two cards joined together count whichever way they were drawn, so they have
## none (Michael, Jan 1; playtest 54238), and a card joined to a challenge always points into it. One card that contradicts another still points at it.
func points(edge: Dictionary) -> String:
	if edge.kind == "contradicts":
		return "to"
	var a: String = str(view.model.nodes[edge.from].kind)
	var b: String = str(view.model.nodes[edge.to].kind)
	var cards: Array = view.model.CARD_KINDS   # a profile, a trace chain and a whereabouts card join as any other does
	if a in cards and b in cards:
		return ""
	return "from" if a == "modifier" and b in cards else "to"

## A small folded-paper arrow threaded on the string, near the card it leads to.
func _arrow(pts: PackedVector2Array, card: Rect2, color: Color) -> void:
	var i: int = pts.size() - 1
	while i > 1 and card.grow(10.0 * view.zoom).has_point(pts[i]):
		i -= 1
	var at: Vector2 = pts[i]
	var dir: Vector2 = (pts[i] - pts[i - 1]).normalized()
	var s: float = maxf(6.5, 13.0 * view.zoom)
	var side: Vector2 = dir.orthogonal() * s * 0.62
	var tip: Vector2 = at + dir * s * 0.7
	var tail: Vector2 = at - dir * s * 0.7
	var notch: Vector2 = tail + dir * s * 0.35
	var dark := Color(0.07, 0.09, 0.12, 0.9)
	var g: float = maxf(1.0, 1.6 * view.zoom)
	RenderingServer.canvas_item_add_polyline(over, PackedVector2Array([tip, tail + side, notch, tail - side, tip]), PackedColorArray([dark]), g * 2.2, true)
	RenderingServer.canvas_item_add_polygon(over, PackedVector2Array([tip, tail + side, notch]), PackedColorArray([color.lightened(0.18)]))
	RenderingServer.canvas_item_add_polygon(over, PackedVector2Array([tip, notch, tail - side]), PackedColorArray([color.darkened(0.12)]))

## A tack: `press` 0 is held above the board, 1 is pushed home; `since` is the time since it was.
func _tack(at: Vector2, color: Color, press: float, since: float) -> void:
	_make()
	var r: float = maxf(3.2, PIN * view.zoom)
	var lift: float = 1.0 - press
	if since >= 0.0 and since < 0.22:   # a small ring where it went in, and the head squashes
		var k: float = since / 0.22
		RenderingServer.canvas_item_add_polyline(over, _ring(at, r * (1.3 + 1.7 * k)), PackedColorArray([Color(1, 0.95, 0.8, 0.65 * (1.0 - k))]), maxf(1.0, 2.5 * view.zoom * (1.0 - k)), true)
		r *= 1.0 + 0.22 * sin(k * PI) * (1.0 - k)
	r *= 1.0 + 0.55 * lift
	var shade: Vector2 = Vector2(2.0, 3.5) * view.zoom + Vector2(9.0, 15.0) * view.zoom * lift
	_stamp(_tacks["disc"], at + shade, r * (1.15 + 0.3 * lift), Color(0, 0, 0, 0.5 - 0.22 * lift))
	var top: Vector2 = at - Vector2(0, 6.0 * view.zoom * lift)
	_stamp(_tacks["head"], top, r, color)
	_stamp(_tacks["disc"], top - Vector2(0.27, 0.33) * r, r * 0.34, Color(1, 1, 1, 0.75))

func _ring(at: Vector2, r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(29):
		out.append(at + Vector2.from_angle(i * TAU / 28.0) * r)
	return out

func _stamp(tex: Texture2D, at: Vector2, r: float, color: Color) -> void:
	RenderingServer.canvas_item_add_texture_rect(over, Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0), tex.get_rid(), false, color)

# ---------------------------------------------------------------- cutting (Michael, Dec 26: "right clicking a string to cut it")

## The link whose string passes under `at`, or {}. The one drawn last is on top.
func string_at(at: Vector2) -> Dictionary:
	var near: float = maxf(8.0, _width() * 1.6)
	for i in range(_strung.size() - 1, -1, -1):
		var pts: PackedVector2Array = _strung[i][1]
		for k in range(1, pts.size()):
			if Geometry2D.get_closest_point_to_segment(at, pts[k - 1], pts[k]).distance_to(at) <= near:
				return _strung[i][0]
	return {}

## The string under the cursor brightens, to say it can be cut. True if that changed.
func point_at(at) -> bool:
	var edge: Dictionary = string_at(at) if at != null else {}
	var key: String = "" if edge.is_empty() else edge.from + ">" + edge.to
	if key == _over:
		return false
	_over = key
	return true

## The two ends of a string that's about to go drop from their tacks, from where it was cut.
func cut(edge: Dictionary, at: Vector2) -> void:
	_read_still()
	_over = ""
	if _still:
		return
	for s in _strung:
		if s[0] == edge:
			for tack_at in [s[1][0], s[1][-1]]:
				_cut.append([tack_at, at, dye(edge.kind), 0.0])
			set_process(true)
			return

# ---------------------------------------------------------------- motion

## The canvas says a link is being drawn, or has stopped being.
func refresh() -> void:
	if view.model != _board:
		_board = view.model
		_cut.clear()
		_over = ""
	if not _landing.is_empty() and _model != view.model:   # another tab, or an undo: its strings are at rest
		_landing.clear()
		_from.clear()
		_on_land.clear()
	if view.linking != "" and view.model != null and not view.model.nodes.has(view.linking):
		view.linking = ""   # its card was removed with the string still in hand: let go of it (Codex on #1505)
		view.link_cancelled.emit.call_deferred()
	if view.linking != _was_linking:
		if _was_linking != "" and view.linking == "" and not _made and not _still:
			_falling = 0.0   # refused, or cancelled: the loose end drops
		_made = false
		_was_linking = view.linking
		_read_still()
		if view.linking != "" and view.hit.has(view.linking):
			_held_at = view.get_local_mouse_position()
			_speed = Vector2.ZERO
			_loose = _rest()
	if view.linking != "" and _still and view.hit.has(view.linking):
		_loose = _rest()
	set_process(not _landing.is_empty() or _falling >= 0.0 or not _cut.is_empty() or (view.linking != "" and not _still))

## The held string has some slack: it hangs lower the nearer the cursor is.
func _rest() -> Vector2:
	var gap: float = _hold_from().distance_to(view.get_local_mouse_position())
	return Vector2(0, (16.0 + 62.0 * exp(-gap / (300.0 * view.zoom))) * view.zoom + gap * 0.07)

## The link just made between two cards, let go at the cursor: its tack flies home and the string settles.
## `on_land` starts the sound, so that it strikes as the tack goes in; it's called at once when there's nothing to wait for.
func tack(first: String, second: String, on_land := Callable()) -> void:
	_read_still()
	_made = true
	for edge in view.model.links:
		if [edge.from, edge.to] == [first, second] or [edge.from, edge.to] == [second, first]:
			if _still:
				break
			var key: String = edge.from + ">" + edge.to
			_landing[key] = 0.0
			_on_land[key] = on_land
			_model = view.model
			_from[key] = view.get_local_mouse_position()
			_from[key + "#end"] = 1 if edge.to == second else 0
			set_process(true)
			return
	if on_land.is_valid():   # reduced motion, or two cards merged into one with no string to pin
		on_land.call()

func _process(delta: float) -> void:
	if preload("res://ui/worker_guard.gd").running():
		return   # a string landing draws the canvas again
	if not view.is_visible_in_tree():   # the Workshop is folded away: the canvas draws again when it's back, and refresh() goes on from here
		set_process(false)         # (Codex on #1505)
		return
	if view.linking != "" and view.hit.has(view.linking):
		var now: Vector2 = view.get_local_mouse_position()
		# A spring: the belly lags behind the cursor and swings to rest.
		var moved: Vector2 = now - _held_at
		_held_at = now
		_loose -= moved * 0.38
		for i in range(2):
			_speed += ((_rest() - _loose) * 150.0 - _speed * 9.0) * delta / 2.0
			_loose += _speed * delta / 2.0
		_loose = _loose.limit_length(220.0)
	for key in _landing.keys():
		var before: float = _landing[key]
		_landing[key] = before + delta
		if before < DROP - LEAD and _landing[key] >= DROP - LEAD:
			if _on_land.get(key, Callable()).is_valid():
				_on_land[key].call()
			_on_land.erase(key)
		if _landing[key] > DROP + SETTLE:
			_landing.erase(key)
			_from.erase(key)
			_from.erase(key + "#end")
	for c in _cut:
		c[3] += delta
	_cut = _cut.filter(func(c): return c[3] < FALL)
	if _falling >= 0.0:
		_falling = _falling + delta if _falling + delta < FALL else -1.0
	render()
	if _landing.is_empty() and _cut.is_empty() and _falling < 0.0 and view.linking == "":
		set_process(false)
		view.queue_redraw()   # the words sit back on their strings

# ---------------------------------------------------------------- the pictures, made once

const CORK_BASE := Color("45311f")
const CORK_TILE := 512.0
static var _cork: NoiseTexture2D
static func _cork_picture() -> NoiseTexture2D:
	var grain := FastNoiseLite.new()
	grain.noise_type = FastNoiseLite.TYPE_CELLULAR
	grain.cellular_return_type = FastNoiseLite.RETURN_CELL_VALUE
	grain.frequency = 0.17
	grain.domain_warp_enabled = true
	grain.domain_warp_amplitude = 5.0
	var ramp := Gradient.new()   # a few dark flecks, then muted browns: dark enough for gold string to stand out
	ramp.offsets = PackedFloat32Array([0.0, 0.05, 0.10, 0.55, 1.0])
	ramp.colors = PackedColorArray([Color("23170f"), Color("2d1e14"), Color("3e2b1e"), Color("483323"), Color("573e2b")])
	var t := NoiseTexture2D.new()
	t.width = int(CORK_TILE)
	t.height = int(CORK_TILE)
	t.seamless = true
	t.generate_mipmaps = true
	t.color_ramp = ramp
	t.noise = grain
	return t

static func _make() -> void:
	if _twine != null:
		return
	_twine = _twine_picture(0.55, true)
	_fine = _twine_picture(0.22, false)
	_tacks["soft"] = _picture(4, 16, func(_u, v): return Color(1, 1, 1, pow(maxf(0.0, 1.0 - absf(v * 2.0 - 1.0)), 1.3)))
	_tacks["disc"] = _picture(48, 48, func(u, v): return Color(1, 1, 1, smoothstep(1.0, 0.45, Vector2(u * 2.0 - 1.0, v * 2.0 - 1.0).length())))
	_tacks["head"] = _picture(64, 64, _head)

static func _picture(w: int, h: int, at: Callable) -> ImageTexture:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in range(h):
		for x in range(w):
			img.set_pixel(x, y, at.call((x + 0.5) / w, (y + 0.5) / h))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

## One twist of two-ply twine: slanting strands, rounded across, with fibres along them.
static func _twine_picture(depth: float, stray: bool) -> ImageTexture:
	var noise := FastNoiseLite.new()
	noise.frequency = 0.09
	return _picture(64, 24, func(u, v):
		var across: float = (v * 2.0 - 1.0) * 1.35          # past 1 is the clear margin
		var bump: float = 0.10 * absf(sin((u * 2.0 + across * 0.32) * PI))
		var edge: float = 1.0 - smoothstep(0.80 + bump, 0.98 + bump, absf(across))
		var strand: float = absf(sin((u * 2.0 + across * 0.32) * PI))
		var fibre: float = noise.get_noise_2d(cos(u * TAU) * 30.0 + across * 24.0, sin(u * TAU) * 30.0) * 0.5
		var light: float = 1.0 - depth * pow(1.0 - strand, 1.6) + fibre * depth * 0.5
		light *= 1.12 - 0.42 * across * absf(across) - 0.10 * absf(across)   # lit from above
		var hair := 0.0
		if stray:
			for k in [[0.18, -1.0, 0.14], [0.55, 1.0, 0.11], [0.80, -1.0, 0.09]]:
				var du: float = (u - k[0]) / k[2]
				if du > 0.0 and du < 1.0:
					hair = maxf(hair, 0.55 * (1.0 - smoothstep(0.0, 0.09, absf(across - k[1] * (0.9 + 0.36 * du)))))
		return Color(light, light, light, maxf(edge, hair)).clamp())

## A tack's round head, seen from above: a dome with a rim and a glint.
static func _head(u: float, v: float) -> Color:
	var p := Vector2(u * 2.0 - 1.0, v * 2.0 - 1.0)
	var d: float = p.length()
	var a: float = 1.0 - smoothstep(0.93, 1.0, d)
	var light: float = 0.92 - 0.34 * p.dot(Vector2(0.5, 0.8))
	light *= 1.0 - 0.45 * smoothstep(0.78, 0.98, d)
	var knob: float = (p - Vector2(-0.05, -0.08)).length()
	light *= 1.0 - 0.22 * smoothstep(0.42, 0.50, knob) * (1.0 - smoothstep(0.50, 0.62, knob))
	light = clampf(light, 0.0, 1.0)
	return Color(light, light, light, a)
