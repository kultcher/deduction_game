## A portrait torn apart like paper: the death effect in place of the X (Michael, Dec 19-20,
## from Limner's mock-up). KillWheel tears the victim's portrait; ExecutionMark tears the
## condemned's.
##   - Execution: three clean tears, top third left to right, bottom third right to left,
##     then the middle left to right a little bigger; the strips drop almost straight down.
##     Clean, clinical, a little somber.
##   - Demon kill: seven jagged, uneven, diagonal tears in quick succession, the torn layer
##     tinted red, a shudder, and the strips fly apart.
##   - The torn edge shows the paper's grainy white core (red for the Demon), widest on the
##     lower lip, with a soft shadow under it, like a real tear.
##   - What's left: a faint torn outline of where the portrait was (Michael: try the outline,
##     maybe empty later; `leave_outline`).
##   - Reduced motion: the tears appear one after another without running, and the strips
##     fade where they are; no shudder.
## Every frame is a pure function of one clock (`t`), as in KillWheel and ExecutionMark.
## Presentation only. Cost: one textured polygon and one small shader pass per strip.
extends Control

const FIBRE = Color(0.97, 0.95, 0.90)
const FIBRE_RED = Color(0.90, 0.50, 0.47)
const SHADOW = Color(0.22, 0.14, 0.10)
const STEPS = 72          # points along each tear
## The least room between two Demon tears, as a share of the portrait's height: well over
## the opened gap (3%), so neighbouring strips never cross when the tears open.
const SPACING = 0.06

const FIBRE_SHADER = """shader_type canvas_item;
uniform sampler2D grain : repeat_enable, filter_linear;
uniform vec2 grain_scale = vec2(7.0, 7.0);
uniform vec4 core : source_color = vec4(0.97, 0.95, 0.9, 1.0);
uniform vec4 shade : source_color = vec4(0.22, 0.14, 0.1, 1.0);
void fragment() {
	// Only the portrait's alpha is used: the core is its own colour, grained.
	float paper = texture(TEXTURE, UV).a;
	float vert = COLOR.a / max(paper, 0.001);      // the band's own alpha, from its vertices
	float is_core = step(0.45, vert);
	// Across the core: 1 at the torn edge, 0 at its inner, ragged side.
	float across = clamp((vert - 0.5) * 2.0, 0.0, 1.0);
	// Fibres run across the tear (stretched grain), with a fine tooth on top.
	float fib = texture(grain, UV * grain_scale * vec2(2.6, 0.35)).r;
	float tooth = texture(grain, UV * grain_scale * 2.3 + 0.37).r;
	float ragged = smoothstep(0.0, 0.35, across + (fib - 0.5) * 0.9 + (tooth - 0.5) * 0.35);
	vec3 c_core = core.rgb * (0.80 + 0.22 * across + 0.10 * (tooth - 0.5));
	vec3 c = mix(shade.rgb, c_core, is_core);
	float a = paper * mix(vert, ragged, is_core);
	COLOR = vec4(c, a);
}
"""

const OUTLINE_SHADER = """shader_type canvas_item;
uniform sampler2D grain : repeat_enable, filter_linear;
uniform vec4 tint : source_color = vec4(0.97, 0.95, 0.9, 0.5);
uniform float reach = 3.0;
void fragment() {
	vec2 d = TEXTURE_PIXEL_SIZE * reach;
	float a = texture(TEXTURE, UV).a;
	float lo = min(min(texture(TEXTURE, UV + vec2(d.x, 0.0)).a, texture(TEXTURE, UV - vec2(d.x, 0.0)).a),
		min(texture(TEXTURE, UV + vec2(0.0, d.y)).a, texture(TEXTURE, UV - vec2(0.0, d.y)).a));
	float hi = max(max(texture(TEXTURE, UV + vec2(d.x, 0.0)).a, texture(TEXTURE, UV - vec2(d.x, 0.0)).a),
		max(texture(TEXTURE, UV + vec2(0.0, d.y)).a, texture(TEXTURE, UV - vec2(0.0, d.y)).a));
	float edge = clamp(max(hi - a, a - lo) * 1.6, 0.0, 1.0);
	float g = texture(grain, UV * 9.0).r;
	COLOR = vec4(tint.rgb, tint.a * COLOR.a * edge * smoothstep(0.3, 0.7, g + 0.15));
}
"""

var texture: Texture2D
var mode: String = "execution"     # or "demon"
var tear_seed: int = 7
var leave_outline: bool = true
var reduced_motion: bool = false
## How grey the portrait is (0 colour, 1 grey), for an execution's greyed portrait.
var grey: float = 0.0
## How far "one portrait" of motion is when the strips fall, in pixels (0: the portrait's own
## size). A small portrait on a big stage sets it larger so its strips leave the stage.
var fall_px: float = 0.0
var t: float = 0.0

var _img: Rect2                    # where the portrait is drawn
var _built_size := Vector2(-1, -1)   # the size the geometry was built at
var _tears: Array = []             # {pts: PackedVector2Array (normalised), from, to, dir}
var _pieces: Array = []            # {node, fibre, centroid, ...}
var _plan: Dictionary = {}
var _outline: TextureRect
var _grain: Texture2D
static var _fibre_shader: Shader
static var _outline_shader: Shader
static var _piece_shader: Shader

const PIECE_SHADER = """shader_type canvas_item;
uniform float grey = 0.0;
void fragment() {
	vec4 c = COLOR;   // the texture times the vertex colour already
	float l = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	c.rgb = mix(c.rgb, vec3(l) * 0.85, grey);
	COLOR = c;
}
"""


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func build() -> void:
	for ch in get_children():
		remove_child(ch)
		ch.free()
	_pieces.clear()
	_built_size = size
	var ts: Vector2 = texture.get_size()
	var k: float = minf(size.x / ts.x, size.y / ts.y)
	_img = Rect2((size - ts * k) / 2.0, ts * k)
	_grain = _make_grain()
	if _fibre_shader == null:
		_fibre_shader = Shader.new()
		_fibre_shader.code = FIBRE_SHADER
		_outline_shader = Shader.new()
		_outline_shader.code = OUTLINE_SHADER
		_piece_shader = Shader.new()
		_piece_shader.code = PIECE_SHADER
	var rng := RandomNumberGenerator.new()
	rng.seed = tear_seed
	_tears = _make_tears(rng)
	_plan = _make_plan()
	_outline = TextureRect.new()
	_outline.texture = texture
	_outline.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_outline.position = _img.position
	_outline.size = _img.size
	var om := ShaderMaterial.new()
	om.shader = _outline_shader
	om.set_shader_parameter("grain", _grain)
	om.set_shader_parameter("tint", Color(FIBRE_RED if mode == "demon" else FIBRE, 0.55))
	_outline.material = om
	_outline.modulate.a = 0.0
	_outline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_outline)
	# Strips between the tears, top to bottom.
	for k2 in range(_tears.size() + 1):
		var piece := Node2D.new()
		var pm := ShaderMaterial.new()
		pm.shader = _piece_shader
		pm.set_shader_parameter("grey", grey)
		piece.material = pm
		add_child(piece)
		var fibre := Node2D.new()
		var fm := ShaderMaterial.new()
		fm.shader = _fibre_shader
		fm.set_shader_parameter("grain", _grain)
		fm.set_shader_parameter("grain_scale", Vector2(_img.size.x, _img.size.y) / 48.0)
		fm.set_shader_parameter("core", FIBRE_RED if mode == "demon" else FIBRE)
		fm.set_shader_parameter("shade", SHADOW)
		fibre.material = fm
		piece.add_child(fibre)
		var p := {"node": piece, "fibre": fibre, "index": k2}
		p.merge(_motion(k2, rng))
		_pieces.append(p)
		piece.draw.connect(_draw_piece.bind(p))
		fibre.draw.connect(_draw_fibre.bind(p))
	_apply()


## The strips and outline are laid out in pixels: a new size (anchors following a resized
## window, say) rebuilds them, at the same moment of the tear (Codex on #1131).
func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and texture != null and _built_size.x >= 0.0 and size != _built_size:
		build()


func ends_at() -> float:
	return _plan.get("end", 0.0)

## When the strips start to fall (or fade), from the start of the tear.
func collapse_at() -> float:
	return _plan.get("collapse", 0.0)

## When the first tear has run all the way across.
func first_tear_at() -> float:
	var first: float = INF
	for tr in _tears:
		first = minf(first, tr.to)
	return 0.0 if first == INF else first


func set_t(v: float) -> void:
	t = v
	_apply()


# ---------------------------------------------------------------- the plan

func _make_tears(rng: RandomNumberGenerator) -> Array:
	var out: Array = []
	if mode == "execution":
		# Top third L→R, bottom third R→L, then the middle L→R, a little bigger (Michael, Dec 19).
		var spec = [[0.33, 1, 0.014, 0.20, 0.55], [0.67, -1, 0.014, 0.95, 1.30], [0.50, 1, 0.022, 1.70, 2.15]]
		for s in spec:
			out.append({"pts": _tear_line(rng, s[0], 0.0, s[2], 0.7), "dir": s[1], "from": s[3], "to": s[4]})
	else:
		# Seven uneven, diagonal, jagged tears, fast and overlapping (Michael, Dec 19).
		# The tears lean every which way, like a hand ripping again and again: the angle swings
		# from tear to tear (fanning across the stack, with a wild one or two), and the gaps
		# between them are uneven (Michael, Dec 20: less uniform than the first mock-up).
		var n := 7
		var start := 0.15
		var lean := rng.randf_range(-0.3, 0.3)
		var fan := rng.randf_range(0.5, 0.9) * (-1.0 if rng.randf() < 0.5 else 1.0)
		var bases: Array = []
		var y := 0.0
		for i in range(n):
			y += rng.randf_range(0.6, 1.5)
			bases.append(y)
		y += rng.randf_range(0.6, 1.5)
		for i in range(n):
			var base: float = lerpf(0.08, 0.92, bases[i] / y)
			var slope := lean + fan * (float(i) / (n - 1) - 0.5) + rng.randf_range(-0.22, 0.22)
			if rng.randf() < 0.25:
				slope = -slope * rng.randf_range(0.8, 1.3)   # now and then one rips against the rest
			var dir := 1 if rng.randf() < 0.5 else -1
			var dur := rng.randf_range(0.09, 0.15)
			out.append({"pts": _tear_line(rng, base, slope, 0.03, 1.6), "dir": dir, "from": start, "to": start + dur})
			start += rng.randf_range(0.05, 0.1)
		# Top to bottom, never crossing, and inside the portrait, all together: a pass down
		# keeps each line at least SPACING below the one above (and below the top), then a
		# pass up keeps it at least SPACING above the one below (and above the bottom), so
		# clamping to the edges never squeezes two lines together (Codex on #1131).
		out.sort_custom(func(a, b): return a.pts[STEPS / 2].y < b.pts[STEPS / 2].y)
		var lines: Array = out.map(func(o): return o.pts)   # copies, written back below
		for j in range(STEPS):
			var ys: Array = lines.map(func(l): return l[j].y)
			var above := 0.02 - SPACING
			for i in range(ys.size()):
				ys[i] = maxf(ys[i], above + SPACING)
				above = ys[i]
			var below := 0.98 + SPACING
			for i in range(ys.size() - 1, -1, -1):
				ys[i] = minf(ys[i], below - SPACING)
				below = ys[i]
			for i in range(ys.size()):
				var l: PackedVector2Array = lines[i]
				l[j] = Vector2(l[j].x, ys[i])
				lines[i] = l
		for i in range(out.size()):
			out[i].pts = lines[i]
	# The strips lie between neighbouring tears, so keep them top to bottom (each keeps its
	# own timing and direction).
	out.sort_custom(func(a, b): return a.pts[STEPS / 2].y < b.pts[STEPS / 2].y)
	return out


## A tear across the portrait: a wandering line with fine ragged teeth. `jag` sharpens it.
func _tear_line(rng: RandomNumberGenerator, base: float, slope: float, amp: float, jag: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var drift := 0.0
	var vel := 0.0
	for i in range(STEPS):
		var x := float(i) / (STEPS - 1)
		vel = vel * 0.82 + rng.randf_range(-1.0, 1.0) * amp * 0.5
		drift = clampf(drift + vel, -amp * 2.5, amp * 2.5)
		var tooth := rng.randf_range(-1.0, 1.0) * amp * 0.12 * jag
		if jag > 1.0 and rng.randf() < 0.08:
			tooth *= 3.0
		pts.append(Vector2(x, base + slope * (x - 0.5) + drift + tooth))
	return pts


func _make_plan() -> Dictionary:
	if reduced_motion:
		# Quicker, and still: each tear appears in turn, then the strips fade out.
		for tr in _tears:
			tr.from *= 0.5
			tr.to = tr.from
	var last: float = 0.0
	for tr in _tears:
		last = maxf(last, tr.to)
	if reduced_motion:
		return {"collapse": last + 0.35, "outline": last + 0.35, "end": last + 1.15}   # the last strip has faded
	if mode == "execution":
		return {"collapse": last + 0.45, "outline": last + 0.9, "end": last + 2.4}
	return {"shudder": [0.1, last + 0.1], "collapse": last + 0.12, "outline": last + 0.6, "end": last + 1.7}


func _motion(k: int, rng: RandomNumberGenerator) -> Dictionary:
	var n := _tears.size() + 1
	if mode == "execution":
		# Almost straight down, bottom strip first, each with only a little sideways drift.
		return {"delay": (n - 1 - k) * 0.09, "vx": rng.randf_range(-0.04, 0.04) + (0.025 if k % 2 == 0 else -0.025),
			"vy": 0.0, "g": 2.4, "spin": rng.randf_range(-0.25, 0.25)}
	var side := -1.0 if rng.randf() < 0.5 else 1.0
	return {"delay": rng.randf_range(0.0, 0.06), "vx": side * rng.randf_range(0.5, 1.3),
		"vy": rng.randf_range(-1.1, -0.4), "g": 4.2, "spin": side * rng.randf_range(2.5, 7.0)}


# ---------------------------------------------------------------- geometry

func _to_px(n: Vector2) -> Vector2:
	return _img.position + n * _img.size

## How far tear `tr` has run at normalised x (1 = torn there), from its progress at time t.
func _torn_at(tr: Dictionary, x: float) -> float:
	if reduced_motion:
		return 1.0 if t >= tr.from else 0.0
	var p := clampf((t - tr.from) / maxf(0.001, tr.to - tr.from), 0.0, 1.0)
	var front: float = p * 1.15 - 0.05
	var along: float = x if tr.dir > 0 else 1.0 - x
	return clampf((front - along) / 0.08, 0.0, 1.0)

func _gap() -> float:
	return (0.022 if mode == "execution" else 0.03) * _img.size.y

## The strip's edge along tear `i`, opened where it's torn: `side` -1 lifts the upper strip's
## lower edge, +1 drops the lower strip's upper edge.
func _edge(i: int, side: int) -> PackedVector2Array:
	var tr: Dictionary = _tears[i]
	var out := PackedVector2Array()
	for p in tr.pts:
		var px := _to_px(p)
		px.y += side * 0.5 * _gap() * _torn_at(tr, p.x)
		out.append(px)
	return out

func _piece_poly(k: int) -> Dictionary:
	var top: PackedVector2Array
	var bottom: PackedVector2Array
	var top_uv: PackedVector2Array
	var bottom_uv: PackedVector2Array
	if k == 0:
		top = PackedVector2Array([_img.position, Vector2(_img.end.x, _img.position.y)])
		top_uv = PackedVector2Array([Vector2(0, 0), Vector2(1, 0)])
	else:
		top = _edge(k - 1, 1)
		top_uv = _tears[k - 1].pts
	if k == _tears.size():
		bottom = PackedVector2Array([_img.position + Vector2(0, _img.size.y), _img.end])
		bottom_uv = PackedVector2Array([Vector2(0, 1), Vector2(1, 1)])
	else:
		bottom = _edge(k, -1)
		bottom_uv = _tears[k].pts
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	pts.append_array(top)
	uvs.append_array(top_uv)
	for j in range(bottom.size() - 1, -1, -1):
		pts.append(bottom[j])
		uvs.append(bottom_uv[j])
	return {"pts": pts, "uvs": uvs}

## The band of exposed core along a torn edge: from the edge inward by a ragged width, only
## where the tear has run. `side` +1 for the lower lip (wide), -1 for the upper lip (thin).
func _band(i: int, side: int, width: float, rng_seed: int, a_out: float = 1.0, a_in: float = 0.5) -> Dictionary:
	var tr: Dictionary = _tears[i]
	var edge := _edge(i, side)
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	var uo := PackedVector2Array()
	var ui := PackedVector2Array()
	var w := 0.0
	for j in range(edge.size()):
		var torn := _torn_at(tr, tr.pts[j].x)
		w = w * 0.6 + rng.randf_range(0.35, 1.5) * 0.4
		if torn <= 0.0:
			continue
		var ww: float = width * w * torn
		var e := edge[j] - Vector2(0, side * 1.2)   # a hair past the cut, so it reads as raised
		var n := e + Vector2(0, side * ww)
		outer.append(e)
		inner.append(n)
		uo.append((e - _img.position) / _img.size)
		ui.append((n - _img.position) / _img.size)
	if outer.size() < 2:
		return {}
	var pts := outer.duplicate()
	var uvs := uo.duplicate()
	var cols := PackedColorArray()
	for j in range(outer.size()):
		cols.append(Color(1, 1, 1, a_out))
	for j in range(inner.size() - 1, -1, -1):
		pts.append(inner[j])
		uvs.append(ui[j])
		cols.append(Color(1, 1, 1, a_in))
	return {"pts": pts, "uvs": uvs, "cols": cols}


# ---------------------------------------------------------------- drawing

func _apply() -> void:
	if _pieces.is_empty():
		return
	var shake := Vector2.ZERO
	if not reduced_motion and _plan.has("shudder") and t >= _plan.shudder[0] and t <= _plan.shudder[1]:
		var s := 0.012 * _img.size.x
		shake = Vector2(sin(t * 91.0) * s, cos(t * 77.0) * s * 0.6)
	for p in _pieces:
		var poly := _piece_poly(p.index)
		var c := Vector2.ZERO
		for q in poly.pts:
			c += q
		c /= poly.pts.size()
		p.centroid = c
		var tt: float = maxf(0.0, t - _plan.collapse - p.delay)
		if reduced_motion:
			p.node.position = c
			p.node.rotation = 0.0
			p.node.modulate.a = 1.0 - clampf(tt / 0.45, 0.0, 1.0)
		else:
			var u: Vector2 = Vector2.ONE * fall_px if fall_px > 0.0 else _img.size
			var off := Vector2(p.vx * tt * u.x, (p.vy * tt + 0.5 * p.g * tt * tt) * u.y)
			p.node.position = c + off + shake
			p.node.rotation = p.spin * tt
		p.node.queue_redraw()
		p.fibre.queue_redraw()
	if leave_outline:
		_outline.modulate.a = clampf((t - _plan.outline) / 0.6, 0.0, 1.0)


func _draw_piece(p: Dictionary) -> void:
	var poly := _piece_poly(p.index)
	var pts := PackedVector2Array()
	for q in poly.pts:
		pts.append(q - p.centroid)
	var cols := PackedColorArray()
	cols.resize(pts.size())
	cols.fill(Color.WHITE)
	p.node.draw_polygon(pts, cols, poly.uvs, texture)


func _draw_fibre(p: Dictionary) -> void:
	var wide := (0.030 if mode == "execution" else 0.034) * _img.size.y
	var k: int = p.index
	var bands: Array = []
	if k > 0:   # this strip's upper lip: the lower side of tear k-1, the wide white ridge
		bands.append([_band(k - 1, 1, wide * 1.8, tear_seed * 31 + k, 0.32, 0.0)])
		bands.append([_band(k - 1, 1, wide, tear_seed * 17 + k)])
	if k < _tears.size():   # this strip's lower lip: a thin sliver of core
		bands.append([_band(k, -1, wide * 0.4, tear_seed * 13 + k)])
	for b in bands:
		var band: Dictionary = b[0]
		if band.is_empty():
			continue
		var pts := PackedVector2Array()
		for q in band.pts:
			pts.append(q - p.centroid)
		p.fibre.draw_polygon(pts, band.cols, band.uvs, texture)


static func _make_grain() -> Texture2D:
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = 0.09
	n.fractal_octaves = 3
	var img := n.get_seamless_image(128, 128)
	return ImageTexture.create_from_image(img)
