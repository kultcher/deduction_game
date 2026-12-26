## Weather and air on the town map (Limner; Michael, Dec 25): paper smoke from the chimneys, mist on the river at
## dawn, cloud shadows crossing by day, and rain on some days. Dressing only: it never says anything about the case.
## Everyone living has smoke, whoever's home, and a dead person's chimney goes cold, as their windows go dark.
## Drawn by MapView between the map and the time-of-day grade (ui/map_lighting.gd), so night darkens it too, and
## under the standees and signs. Reduced motion holds the smoke and mist still, and leaves out the cloud shadows
## and falling rain (a rainy day is still grey).
extends Control

const StandIn = preload("res://ui/stand_in.gd")
const C = preload("res://sim/content.gd")

## Where each building's chimneys are on its art: the middle of the top, and the width (shares of the art's box).
const CHIMNEYS = {
	"cottages_poc/agnes-cottage-papercraft-v1": [Vector3(0.348, 0.028, 0.118)],
	"cottages_poc/bartholomew-cottage-papercraft-v1": [Vector3(0.323, 0.100, 0.150)],
	"cottages_poc/constance-cottage-papercraft-v1": [Vector3(0.371, 0.037, 0.122)],
	"cottages_poc/dorian-cottage-papercraft-v1": [Vector3(0.352, 0.076, 0.139)],
	"cottages_poc/edda-cottage-papercraft-v1": [Vector3(0.334, 0.049, 0.124)],
	"cottages_poc/fenwick-cottage-papercraft-v1": [Vector3(0.317, 0.142, 0.150)],
	"cottages_poc/greta-cottage-papercraft-v1": [Vector3(0.360, 0.045, 0.130)],
	"cottages_poc/hollis-cottage-papercraft-v1": [Vector3(0.340, 0.062, 0.110)],
	"cottages_poc/isolde-cottage-papercraft-v1": [Vector3(0.348, 0.059, 0.140)],
	"cottages_poc/jory-cottage-papercraft-v1": [Vector3(0.312, 0.030, 0.135)],
	"cottages_poc/kiran-cottage-papercraft-v1": [Vector3(0.355, 0.037, 0.125)],
	"cottages_poc/lian-cottage-papercraft-v1": [Vector3(0.323, 0.097, 0.150)],
	"cottages_poc/merrin-cottage-papercraft-v1": [Vector3(0.345, 0.081, 0.132)],
	"cottages_poc/nisha-cottage-papercraft-v1": [Vector3(0.321, 0.098, 0.150)],
	"cottages_poc/odette-cottage-papercraft-v1": [Vector3(0.322, 0.054, 0.111)],
	"buildings_paper/bakery": [Vector3(0.697, 0.005, 0.173)],
	"buildings_paper/mill": [Vector3(0.665, 0.012, 0.130)],
	"buildings_paper/smithy": [Vector3(0.661, 0.005, 0.155)],
	"buildings_paper/tavern": [Vector3(0.743, 0.004, 0.162)],
	"buildings_paper/town_hall": [Vector3(0.256, 0.186, 0.109), Vector3(0.761, 0.219, 0.107)],
}
const PLUME = Vector2(5.2, 6.4)   # a plume's box, in chimney widths
const PLUME_MOUTH = 0.2           # how far along the box's bottom the chimney is; the wind blows to the right

## Banks of mist on the river: the middle (map px), the width, the cloud art, how strong.
const MIST = [
	[Vector2(70, 505), 300.0, "strip", 0.8], [Vector2(170, 560), 330.0, "wisp", 0.9], [Vector2(345, 545), 300.0, "strip", 0.7],
	[Vector2(455, 610), 300.0, "wisp", 1.0], [Vector2(755, 745), 270.0, "strip", 0.8], [Vector2(850, 850), 300.0, "wisp", 1.0],
	[Vector2(905, 925), 320.0, "strip", 0.8], [Vector2(1040, 1000), 300.0, "wisp", 0.9], [Vector2(110, 975), 330.0, "strip", 0.8],
	[Vector2(330, 1000), 300.0, "wisp", 0.9],
]

## How much of each there is by phase (morning, afternoon, evening, night), dry and wet.
const SMOKE_LEVELS = [1.0, 0.75, 1.0, 0.9]
const MIST_LEVELS = [1.0, 0.0, 0.0, 0.35]
const SHADOW_LEVELS = [0.55, 1.0, 0.35, 0.0]
const GLOOM_LEVELS = [0.28, 0.30, 0.18, 0.08]   # wet days; night is dark enough already
const EASE_SECONDS = 4.0

const SMOKE_SHADER = """shader_type canvas_item;
uniform float level = 1.0;
uniform float still = 0.0;
const vec2 BOX = vec2(5.2, 6.4);
varying flat float seed;
void vertex() { seed = COLOR.r; }
// A cut-paper puff: three lobes, a lit upper edge and a shaded lower one.
void fragment() {
	vec2 p = UV * BOX;
	vec4 sum = vec4(0.0);
	float t = mix(TIME, 11.0, still) * 0.085 + seed * 7.0;
	for (int i = 0; i < 6; i++) {
		// Oldest first, so the newer puffs lie over it.
		float k = floor(t * 6.0) - 5.0 + float(i);
		float age = t - k / 6.0;
		float h = fract(sin(k * 12.9898 + seed * 78.233) * 43758.5453);
		vec2 at = vec2(BOX.x * 0.2 + 2.6 * pow(age, 1.5) + 0.28 * sin(age * 7.0 + h * 6.28) * age, BOX.y + 0.05 - 5.4 * age);
		float r = mix(0.34, 0.95 + 0.25 * h, age);
		vec2 q = p - at;
		float a = h * 6.28 + age;
		vec2 u = vec2(cos(a), sin(a));
		float d = min(length(q) - r * 0.82, min(length(q - u * r * 0.55) - r * 0.6, length(q + u * r * 0.5 + vec2(u.y, -u.x) * r * 0.25) - r * 0.58));
		float edge = fwidth(p.x) * 1.2;
		float in_puff = 1.0 - smoothstep(-edge, edge, d);
		float rim = smoothstep(-0.16, -0.02, d);
		vec3 c = mix(vec3(0.93, 0.90, 0.86), vec3(0.80, 0.79, 0.80), age);
		c *= 1.0 + rim * mix(-0.20, 0.07, smoothstep(-0.3, 0.3, -(q.y + q.x * 0.4) / r));
		float alpha = in_puff * smoothstep(0.0, 0.04, age) * (1.0 - smoothstep(0.35, 0.98, age)) * 0.8;
		sum = vec4(mix(sum.rgb, c, alpha / max(alpha + sum.a * (1.0 - alpha), 0.0001)), alpha + sum.a * (1.0 - alpha));
	}
	COLOR = vec4(sum.rgb, sum.a * level);
}"""

const MIST_SHADER = """shader_type canvas_item;
uniform float level = 1.0;
uniform float still = 0.0;
uniform float px = 1.0;           // one map px on screen
void vertex() {
	float t = mix(TIME, 0.0, still);
	VERTEX.x += sin(t * 0.11 + COLOR.r * 40.0) * 34.0 * px;
	VERTEX.y += sin(t * 0.17 + COLOR.r * 23.0) * 3.0 * px;
}
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	c.rgb = mix(c.rgb, vec3(0.88, 0.90, 0.95), 0.65);
	COLOR = vec4(c.rgb, c.a * COLOR.a * level * 0.62);
}"""

const SKY_SHADER = """shader_type canvas_item;
uniform float shadows = 0.0;
uniform float rain = 0.0;
uniform float gloom = 0.0;       // how much a wet day dims the town
uniform float still = 0.0;
const vec2 MAP = vec2(1536.0, 1024.0);
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
// One cloud's shadow, a few round lobes along a line, crossing the map and coming round again.
float cloud(vec2 p, float n, float size, float t) {
	float lap = 2500.0 + n * 370.0;
	float run = t * (13.0 + n * 2.5) + n * 830.0;
	float turn = floor(run / lap);
	vec2 at = vec2(mod(run, lap) - 480.0, 130.0 + 760.0 * hash(vec2(n, turn)));
	vec2 q = (p - at) / size;
	float d = length(q * vec2(1.0, 1.25)) - 0.62;
	d = min(d, length((q - vec2(0.72, 0.14)) * vec2(1.0, 1.2)) - 0.42);
	d = min(d, length((q + vec2(0.70, -0.16)) * vec2(1.0, 1.2)) - 0.45);
	d = min(d, length((q - vec2(1.12, 0.24)) * vec2(1.0, 1.3)) - 0.24);
	return 1.0 - smoothstep(-0.03, 0.09, d);
}
float drops(vec2 p, vec2 cell, float speed, float n) {
	p.x += p.y * 0.17;              // the wind's slant
	float col = floor(p.x / cell.x);
	p.y -= TIME * speed * (0.85 + 0.3 * hash(vec2(col, n)));
	p.y += hash(vec2(col, n + 3.0)) * cell.y;
	float row = floor(p.y / cell.y);
	if (hash(vec2(col, row + n * 17.0)) > 0.62) { return 0.0; }
	vec2 q = vec2(mod(p.x, cell.x) - cell.x * (0.25 + 0.5 * hash(vec2(row, col))), mod(p.y, cell.y) - cell.y * 0.5);
	float len = cell.y * 0.2;
	q.y -= clamp(q.y, -len, len);
	return 1.0 - smoothstep(0.55, 1.45, length(q));
}
void fragment() {
	vec2 p = UV * MAP;
	float dark = 0.0;
	if (shadows > 0.0) {
		dark = max(cloud(p, 0.0, 190.0, TIME), max(cloud(p, 1.0, 150.0, TIME), cloud(p, 2.0, 230.0, TIME))) * 0.20 * shadows;
	}
	dark = max(dark, gloom);
	vec3 c = vec3(0.10, 0.14, 0.24);
	if (rain > 0.0 && still < 0.5) {
		float wet = max(drops(p, vec2(26.0, 120.0), 620.0, 1.0) * 0.55, drops(p, vec2(17.0, 78.0), 440.0, 2.0) * 0.32) * rain;
		c = mix(c, vec3(0.86, 0.91, 1.0), wet / max(wet + dark * (1.0 - wet), 0.0001));
		dark = wet + dark * (1.0 - wet);
	}
	COLOR = vec4(c, dark);
}"""

var _mist: Control
var _smoke: Control
var _sky: ColorRect
var _white: Texture2D
var _clouds := {}                 # the mist's art, held here because a draw doesn't keep its texture alive
var _px := 1.0
var _map := Rect2()
var _spots: Array = []            # [Rect2 on screen, seed]
var phase := -1                   # the phase it shows, or is easing to
var _now := {"smoke": 0.0, "mist": 0.0, "shadows": 0.0, "rain": 0.0, "gloom": 0.0}
var _aim := _now.duplicate()
var reduced_motion := false:
	set(v):
		reduced_motion = v
		if v:
			_now = _aim.duplicate()
			set_process(false)
		_apply()

## Some days are wet, fixed by the case's seed; never the first (a stranger's first look at the town is a dry one).
static func is_wet(case_seed: int, day: int) -> bool:
	return day > 1 and posmod(hash([case_seed, day, "rain"]), 4) == 0

static func levels(phase: int, wet: bool) -> Dictionary:
	var p: int = clampi(phase, 0, 3)
	return {"smoke": SMOKE_LEVELS[p], "mist": MIST_LEVELS[p] * (0.6 if wet else 1.0),
		"shadows": 0.0 if wet else SHADOW_LEVELS[p], "rain": 1.0 if wet else 0.0, "gloom": GLOOM_LEVELS[p] if wet else 0.0}

func _init() -> void:
	name = "MapAir"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true   # smoke stops at the map's edge
	for m in MIST:
		_clouds[m[2]] = StandIn.or_clear("res://assets/art/decor/clouds/%s.png" % m[2], Vector2i(64, 32))
	var img := Image.create(1, 1, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	_white = ImageTexture.create_from_image(img)
	_mist = _layer(Control.new(), MIST_SHADER)
	_mist.draw.connect(_draw_mist)
	_smoke = _layer(Control.new(), SMOKE_SHADER)
	_smoke.draw.connect(_draw_smoke)
	_sky = _layer(ColorRect.new(), SKY_SHADER)
	set_process(false)
	_apply()

func _layer(c: Control, code: String) -> Control:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = code
	c.material = m
	add_child(c)
	return c

## Where the map is on screen now, and the smoking chimneys: [art, the box it's drawn in, seed].
func place(map_rect: Rect2, smoking: Array) -> void:
	var spots: Array = []
	for s in smoking:
		for ch in CHIMNEYS.get(s[0], []):
			var r: Rect2 = s[1]
			var w: float = ch.z * r.size.x
			if String(s[0]).begins_with("buildings_paper"):
				w *= 0.8   # a big chimney's smoke would cover the houses behind it
			var box := PLUME * w
			var mouth: Vector2 = r.position - map_rect.position + Vector2(ch.x, ch.y) * r.size
			spots.append([Rect2(mouth - Vector2(box.x * PLUME_MOUTH, box.y), box), fposmod(float(hash([s[2], ch.x])) * 0.00137, 1.0)])
	if map_rect == _map and spots == _spots:
		return
	_map = map_rect
	_spots = spots
	_px = map_rect.size.x / 1536.0
	_mist.material.set_shader_parameter("px", _px)
	position = map_rect.position
	size = map_rect.size
	_sky.size = map_rect.size
	_mist.queue_redraw()
	_smoke.queue_redraw()

## The phase the map now shows. Eases there, or jumps when `animate` is off.
func set_air(new_phase: int, wet: bool, animate: bool) -> void:
	if new_phase == phase and animate:
		return
	phase = new_phase
	_aim = levels(phase, wet)
	if animate and is_inside_tree():
		set_process(true)
	else:
		_now = _aim.duplicate()
		set_process(false)
		_apply()

func _process(delta: float) -> void:
	for k in _now:
		_now[k] = move_toward(_now[k], _aim[k], delta / EASE_SECONDS)
	if _now == _aim:
		set_process(false)
	_apply()

func _apply() -> void:
	if _sky == null:
		return
	var still: float = 1.0 if reduced_motion else 0.0
	_smoke.material.set_shader_parameter("level", _now["smoke"])
	_mist.material.set_shader_parameter("level", _now["mist"])
	_sky.material.set_shader_parameter("rain", _now["rain"])
	_sky.material.set_shader_parameter("gloom", _now["gloom"])
	_sky.material.set_shader_parameter("shadows", 0.0 if reduced_motion else _now["shadows"])
	for l in [_smoke, _mist, _sky]:
		l.material.set_shader_parameter("still", still)
	_smoke.visible = _now["smoke"] > 0.0
	_mist.visible = _now["mist"] > 0.0
	_sky.visible = _now["rain"] > 0.0 or (_now["shadows"] > 0.0 and not reduced_motion)

func _draw_smoke() -> void:
	for s in _spots:
		_smoke.draw_texture_rect(_white, s[0], false, Color(s[1], 0, 0))

func _draw_mist() -> void:
	for i in range(MIST.size()):
		var m: Array = MIST[i]
		var tex: Texture2D = _clouds[m[2]]
		var sz := Vector2(m[1], m[1] * tex.get_height() / tex.get_width() * 0.75) * _px
		_mist.draw_texture_rect(tex, Rect2(m[0] * _px - sz / 2.0, sz), false, Color(fposmod(i * 0.618, 1.0), 1, 1, m[3]))
