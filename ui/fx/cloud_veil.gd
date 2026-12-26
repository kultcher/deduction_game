## Paper clouds around a headline (Michael, Dec 20; his cloud art in assets/art/decor/clouds).
##   - They fade in quickly, clustered round the headline, each layer drifting very slowly.
##   - When the headline goes they part: each layer speeds outward along its own way and
##     fades before it has gone far.
##   - Back layers are larger and slower than front ones, so the parting has depth.
## HeadlineOverlay drives it: `layout(centre, width)` places the cluster, and `set_t(t, part_at)`
## poses it at time `t`, with the parting starting at `part_at`. Every pose is a pure function
## of those, so a skip or a test can jump to any moment.
## Reduced motion: no drift; the clouds fade in and out where they are.
## Presentation only. Cost: five textured rects and their transforms, while a headline shows.
extends Control

## [file, centre offset from the headline as a share of the width, width as a share,
##  the way it parts, depth (0 back, 1 front)]
## Packed close and overlapping so they read as one mass, not separate clouds (Michael,
## Dec 20: "more like one mass rather than 4 distinct pieces").
const StandIn = preload("res://ui/stand_in.gd")
const LAYERS = [
	["wisp", Vector2(-0.02, -0.15), 0.62, Vector2(-1.0, -0.25), 0.0],
	["layered", Vector2(0.11, -0.06), 0.42, Vector2(1.0, -0.15), 0.25],
	["cluster", Vector2(-0.12, -0.05), 0.38, Vector2(-1.0, -0.05), 0.45],
	["billow", Vector2(0.08, 0.06), 0.44, Vector2(1.0, 0.18), 0.75],
	["strip", Vector2(-0.06, 0.09), 0.56, Vector2(-1.0, 0.22), 1.0],
]
const FADE_IN = 0.25        # seconds to appear
const DRIFT = 0.012         # the slow drift while the headline shows, widths a second
const PART_ACCEL = 1.1      # how hard they speed apart, widths a second squared
const FADE_OUT = 0.7        # seconds to fade once they part, before they've gone far

var reduced_motion: bool = false
var _clouds: Array = []     # {rect, offset, width, dir, depth}
var _centre := Vector2.ZERO
var _width := 800.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for l in LAYERS:
		var r := TextureRect.new()
		r.texture = StandIn.or_clear("res://assets/art/decor/clouds/%s.png" % l[0], Vector2i(64, 32))
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_SCALE
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(r)
		_clouds.append({"rect": r, "offset": l[1], "width": l[2], "dir": (l[3] as Vector2).normalized(), "depth": l[4]})


## Places the cluster round `centre`, sized to `width` (the headline's room, the map's width).
func layout(centre: Vector2, width: float) -> void:
	_centre = centre
	_width = width
	for c in _clouds:
		var r: TextureRect = c.rect
		var w: float = width * c.width
		r.size = Vector2(w, w * r.texture.get_height() / r.texture.get_width())
		r.pivot_offset = r.size / 2.0


## Poses the clouds at time `t` (from the headline's start), parting from `part_at`.
func set_t(t: float, part_at: float) -> void:
	var appear: float = clampf(t / FADE_IN, 0.0, 1.0)
	appear = appear * appear * (3.0 - 2.0 * appear)
	var gone: float = clampf((t - part_at) / FADE_OUT, 0.0, 1.0)
	for c in _clouds:
		var r: TextureRect = c.rect
		var speed: float = 0.6 + 0.8 * c.depth          # front layers move faster
		var travel: float = 0.0
		if not reduced_motion:
			travel = DRIFT * speed * t
			var tp: float = maxf(0.0, t - part_at)
			travel += 0.5 * PART_ACCEL * speed * tp * tp
		var at: Vector2 = _centre + (c.offset + c.dir * travel) * _width
		r.position = at - r.size / 2.0
		r.scale = Vector2.ONE * lerpf(0.94, 1.0, appear)
		r.modulate.a = appear * (1.0 - gone * gone * (3.0 - 2.0 * gone))
	visible = appear > 0.0 and gone < 1.0
