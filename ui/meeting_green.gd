## Where the town meets (Limner; Michael, Dec 25): the hanging green at dusk, with the gallows in the middle of the
## ring, where the nominee stands: "a solid visual of what the nomination implies". Artisan's paper art
## (assets/art/meeting/), lit here by four torches and the player's candle. The dark closes in as a vote is
## counted, and the torches flare when someone goes on the block.
## Drawn behind ui/meeting_view.gd's ring, which tells it where the ring is. Presentation only.
## Reduced motion holds the flames still and leaves out the flare.
extends Control

const StandIn = preload("res://ui/stand_in.gd")
const ART := "res://assets/art/meeting/%s.png"
## On green.png (2400 x 1600): the ring's middle, and how far down the townsfolk's feet should be on its dirt.
const RING_AT := Vector2(1200, 940)
const RING_FEET := 398.0
## On gallows.png, as shares of its height: the bottom of the noose, and the feet.
const NOOSE := 0.323
const FEET := 0.975
const TRAPDOOR := 0.648
## Its height and where its feet stand, in ring half-heights: well back from the near path (Michael, Dec 25).
const GALLOWS_TALL := 1.30
const GALLOWS_FEET := 0.46
## The torches' feet, in ring half-widths and half-heights from its middle; and their height in half-heights.
const TORCHES = [Vector2(-1.13, -0.66), Vector2(1.13, -0.66), Vector2(-1.12, 1.10), Vector2(1.12, 1.10)]
const TORCH_TALL := 0.80
const TORCH_BOWL := Vector2(0.5, 0.10)   # where the flame sits, on torch.png

const LIGHT_SHADER = """shader_type canvas_item;
uniform vec4 lights[6];          // x, y, reach, strength: the torches, the candle, and their light meeting on the gallows
uniform float dread = 0.0;       // 0 as they gather, 1 as the count ends
uniform float flare = 0.0;
uniform float still = 0.0;
uniform vec2 middle;
uniform vec2 ring = vec2(400.0, 220.0);
varying vec2 at;
void vertex() { at = VERTEX; }
float flicker(float n) {
	float t = TIME + n * 11.3;
	return 1.0 + (1.0 - still) * (0.06 * sin(t * 1.9) + 0.05 * sin(t * 3.7 + 1.3) + 0.035 * sin(t * 7.9 + 0.4) + 0.02 * sin(t * 13.1));
}
void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	float lit = 0.0;
	for (int i = 0; i < 6; i++) {
		float d = clamp(1.0 - length((at - lights[i].xy) * vec2(1.0, 1.25)) / lights[i].z, 0.0, 1.0);
		lit += lights[i].w * d * d * (3.0 - 2.0 * d) * flicker(float(i)) * (1.0 + 0.55 * flare);
	}
	lit = min(lit, 1.15) * (1.0 - 0.22 * dread);
	float far = smoothstep(0.75, 1.75, length((at - middle) / ring));
	vec3 dusk = c.rgb * mix(vec3(0.64, 0.66, 0.86), vec3(0.36, 0.39, 0.62), dread) * (1.0 - far * mix(0.12, 0.60, dread));
	vec3 warm = c.rgb * vec3(1.12, 1.00, 0.80);
	COLOR = vec4(mix(dusk, warm, min(lit, 0.95)) + vec3(1.0, 0.5, 0.16) * lit * lit * 0.03 * c.a, c.a);
}"""

const FLAME_SHADER = """shader_type canvas_item;
uniform float still = 0.0;
uniform float flare = 0.0;
varying flat float seed;
void vertex() { seed = COLOR.r * 9.0; }
// A cut-paper flame: three sheets, each a leaf shape swaying a little out of step.
float leaf(vec2 p, float tall, float wide, float sway) {
	float h = clamp(p.y / tall, 0.0, 1.0);
	float w = wide * sqrt(max(h * 2.2, 0.0)) * pow(1.0 - h, 0.85) * 1.35;
	float d = abs(p.x - sway * h * h) - w;
	return (p.y < 0.0 || p.y > tall) ? 1.0 : d;
}
void fragment() {
	vec2 p = vec2(UV.x - 0.5, 1.0 - UV.y) * vec2(0.8, 1.0);
	float t = mix(TIME, 1.0, still) + seed;
	float up = 1.0 + 0.10 * sin(t * 5.1) + 0.06 * sin(t * 9.7) + 0.25 * flare;
	vec2 px = vec2(dFdx(p.x), 0.0);
	float e = abs(px.x) * 1.2;
	vec4 c = vec4(1.0, 0.62, 0.25, 0.0);
	float a = 1.0 - smoothstep(-e, e, leaf(p, 0.74 * up, 0.155, 0.10 * sin(t * 2.3)));
	c = mix(c, vec4(0.90, 0.36, 0.13, 1.0), a);
	a = 1.0 - smoothstep(-e, e, leaf(p - vec2(0.0, 0.01), 0.53 * up, 0.112, 0.08 * sin(t * 2.9 + 1.0)));
	c = mix(c, vec4(0.99, 0.65, 0.20, 1.0), a);
	a = 1.0 - smoothstep(-e, e, leaf(p - vec2(0.0, 0.02), 0.32 * up, 0.066, 0.05 * sin(t * 3.7 + 2.0)));
	c = mix(c, vec4(1.0, 0.92, 0.62, 1.0), a);
	COLOR = c;
}"""

const PLAIN_GRASS := Color(0.36, 0.42, 0.27)
var _green: Texture2D = StandIn.or_clear(ART % "green", Vector2i(2400, 1600))
var _gallows: Texture2D = StandIn.or_clear(ART % "gallows", Vector2i(1240, 1120))
var _torch: Texture2D = StandIn.or_clear(ART % "torch", Vector2i(180, 520))
var _shade: GradientTexture2D      # a soft round shadow
var _blank: GradientTexture2D
var _flames: Control
var _centre := Vector2.ZERO
var _ring := Vector2.ONE
var _candle := Vector2.ZERO
var dread := 0.0                   # how far the dark has closed in, easing to `_dread_to`
var _dread_to := 0.0
var flare := 0.0
var reduced_motion := false:
	set(v):
		reduced_motion = v
		if v:
			flare = 0.0
		_apply()

func _init() -> void:
	name = "MeetingGreen"
	show_behind_parent = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shade = _disc(Color(0, 0, 0, 0.55), Color(0, 0, 0, 0))
	_blank = _disc(Color.WHITE, Color.WHITE)
	material = _shader(LIGHT_SHADER)
	_flames = Control.new()
	_flames.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flames.show_behind_parent = false
	_flames.material = _shader(FLAME_SHADER)
	_flames.draw.connect(_draw_flames)
	add_child(_flames)
	set_process(false)

static func _shader(code: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = code
	return m

static func _disc(inner: Color, outer: Color) -> GradientTexture2D:
	var t := GradientTexture2D.new()
	t.gradient = Gradient.new()
	t.gradient.set_color(0, inner)
	t.gradient.set_color(1, outer)
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	return t

## Where the ring is now: its middle, its half-width and half-height, the candle's flame.
func place(centre: Vector2, ring: Vector2, candle: Vector2) -> void:
	if centre == _centre and ring == _ring and candle == _candle:
		return
	_centre = centre
	_ring = ring
	_candle = candle
	var lights: Array = []
	for i in range(TORCHES.size()):
		var f: Vector2 = _flame_at(i)
		lights.append(Vector4(f.x, f.y + ring.y * 0.35, ring.y * 2.5, 0.82))
	lights.append(Vector4(candle.x, candle.y, ring.y * 0.95, 0.75))
	lights.append(Vector4(centre.x, centre.y - ring.y * 0.1, ring.y * 1.7, 0.45))
	material.set_shader_parameter("lights", lights)
	material.set_shader_parameter("middle", centre)
	material.set_shader_parameter("ring", ring)
	queue_redraw()
	_flames.queue_redraw()

## How far a count has gone (0 to 1): the dark closes in with it.
func set_dread(v: float) -> void:
	_dread_to = clampf(v, 0.0, 1.0)
	if reduced_motion:
		dread = _dread_to
		_apply()
	elif dread != _dread_to:
		set_process(true)

## Someone is on the block: the torches leap for a moment.
func leap() -> void:
	if not reduced_motion:
		flare = 1.0
		set_process(true)

func _process(delta: float) -> void:
	dread = move_toward(dread, _dread_to, delta * 0.8)
	flare = move_toward(flare, 0.0, delta * 0.7)
	if dread == _dread_to and flare == 0.0:
		set_process(false)
	_apply()

func _apply() -> void:
	if _flames == null:
		return
	material.set_shader_parameter("dread", dread)
	for m in [material, _flames.material]:
		m.set_shader_parameter("flare", flare * flare)
		m.set_shader_parameter("still", 1.0 if reduced_motion else 0.0)

func _torch_rect(i: int) -> Rect2:
	var tall: float = _ring.y * TORCH_TALL
	var wide: float = tall * _torch.get_width() / _torch.get_height()
	var foot: Vector2 = _centre + TORCHES[i] * _ring
	return Rect2(foot - Vector2(wide / 2.0, tall), Vector2(wide, tall))

func _flame_at(i: int) -> Vector2:
	var r := _torch_rect(i)
	return r.position + TORCH_BOWL * r.size

func gallows_rect() -> Rect2:
	var feet: float = _centre.y + _ring.y * GALLOWS_FEET
	var tall: float = _ring.y * GALLOWS_TALL
	var wide: float = tall * _gallows.get_width() / _gallows.get_height()
	return Rect2(_centre.x - wide / 2.0, feet - FEET * tall, wide, tall)

## The bottom of the noose, and the trapdoor under it.
func noose() -> Vector2:
	var r := gallows_rect()
	return r.position + Vector2(0.5, NOOSE) * r.size

func trapdoor() -> Vector2:
	var r := gallows_rect()
	return r.position + Vector2(0.5, TRAPDOOR) * r.size

func _draw() -> void:
	# The green covers the view, with its ring under the townsfolk's feet.
	var art := Vector2(_green.get_size())
	var k: float = _ring.y / RING_FEET
	for side in [_centre.x / RING_AT.x, (size.x - _centre.x) / (art.x - RING_AT.x), _centre.y / RING_AT.y, (size.y - _centre.y) / (art.y - RING_AT.y)]:
		k = maxf(k, side)
	if not ResourceLoader.exists(ART % "green"):   # a build without the art: plain grass
		draw_rect(Rect2(Vector2.ZERO, size), PLAIN_GRASS)
		return
	draw_texture_rect(_green, Rect2(_centre - RING_AT * k, art * k), false)
	for i in range(TORCHES.size()):
		var t := _torch_rect(i)
		_shadow(Vector2(t.get_center().x, t.end.y - 2.0), Vector2(t.size.x * 0.75, t.size.y * 0.07))
		draw_texture_rect(_torch, t, false)
	var g := gallows_rect()
	_shadow(Vector2(g.get_center().x, g.position.y + g.size.y * 0.965), Vector2(g.size.x * 0.52, g.size.y * 0.07))
	draw_texture_rect(_gallows, g, false)

func _shadow(at: Vector2, r: Vector2) -> void:
	draw_texture_rect(_shade, Rect2(at - r, r * 2.0), false)

func _draw_flames() -> void:
	if not ResourceLoader.exists(ART % "torch"):
		return
	for i in range(TORCHES.size()):
		var tall: float = _ring.y * TORCH_TALL * 0.36
		var f := _flame_at(i)
		_flames.draw_texture_rect(_blank, Rect2(f - Vector2(tall * 0.4, tall), Vector2(tall * 0.8, tall)), false, Color(0.13 + 0.21 * i, 1, 1))
