## The town in mourning (Limner; Michael, Dec 25): with each death the town map loses more of its leaves, the grass
## dulls, the window boxes wilt and another crow comes to the gallows; the dead have black ribbon on their doors.
## It only ever follows who is known to be dead, like the headstones, so it's a mood and never a clue.
## Artisan's art: assets/art/map/bare/ and assets/art/mourning/.
## Drawn by ui/map_view.gd: this is the map picture itself, behind everything the view draws. `crows` goes over the
## gallows, under the time-of-day grade. Reduced motion: the change is made at once, and the crows keep still.
extends Control

const StandIn = preload("res://ui/stand_in.gd")
const BARE := "res://assets/art/map/bare/town_bare_%s"
const MOURNING := "res://assets/art/mourning/%s.png"
const FADE_SECONDS := 5.0
## The town is as bleak as it gets once this share of the townsfolk are dead: 4 of 7, or 6 of 10.
const BLEAKEST := 0.55

## Where each cottage's door is, on its art.
const DOORS = {
	"agnes": Vector2(0.707, 0.77), "bartholomew": Vector2(0.717, 0.76), "constance": Vector2(0.700, 0.74), "dorian": Vector2(0.693, 0.74),
	"edda": Vector2(0.703, 0.76), "fenwick": Vector2(0.770, 0.72), "greta": Vector2(0.670, 0.76), "hollis": Vector2(0.673, 0.753),
	"isolde": Vector2(0.680, 0.74), "jory": Vector2(0.700, 0.71), "kiran": Vector2(0.687, 0.76), "lian": Vector2(0.713, 0.75),
	"merrin": Vector2(0.687, 0.773), "nisha": Vector2(0.733, 0.733), "odette": Vector2(0.710, 0.70),
}
const RIBBON := 0.23              # its height, as a share of the cottage's

## The crows' places round the gallows (map px from its bottom centre), in the order they come: [feet, faces right, on
## the ground]. Those on the ground peck.
const CROWS = [[Vector2(33, -115.5), false, false], [Vector2(-66, 4), true, true], [Vector2(-26, -112), true, false],
	[Vector2(72, 14), false, true], [Vector2(22, -47), false, true], [Vector2(4, 24), true, true]]
const CROW_SCALE := 0.066         # of the crows' 480 x 400 pictures
const CROW_FEET := Vector2(250, 384)

## Each tree and bush by its value in town_bare_mask.png, and the values that turn before it: those it stands in front
## of. Copied from Artisan's town_bare_order.json (tools/test_map_mourning.gd checks they agree), because an exported
## game may leave .json files out.
const PLANTS = {
	3: [], 6: [3], 9: [3], 12: [9], 15: [3, 6], 18: [6, 15], 21: [18], 24: [21], 27: [24], 30: [27], 33: [], 36: [],
	39: [], 42: [39], 45: [], 48: [30, 33], 51: [33, 36, 48], 54: [45, 51], 57: [], 60: [], 63: [60], 66: [], 69:
	[], 72: [], 75: [], 78: [], 81: [], 84: [81], 87: [84], 90: [87], 93: [], 96: [90, 93], 99: [93], 102: [99],
	105: [102], 108: [], 111: [108], 114: [108, 111], 117: [], 120: [117], 123: [120], 126: [123], 129: [126], 132:
	[126, 129], 135: [], 138: [], 141: [138], 144: [129, 141], 147: [129, 132, 144], 150: [], 153: [12, 150], 156:
	[], 159: [], 162: [], 165: [153, 162], 168: [], 171: [], 174: [], 177: [], 180: [174, 177], 183: [], 186: [183],
	189: [], 192: [189], 195: [], 198: [], 201: [], 204: [], 207: [204], 210: [], 213: [], 216: [213], 219: [], 222:
	[138],
}

const SHADER = """shader_type canvas_item;
uniform sampler2D bare : filter_linear;
uniform sampler2D plants : filter_nearest;   // each tree's or bush's own grey value
uniform sampler2D grass : filter_linear;
uniform sampler2D turned : filter_nearest;   // by that value, how bare it is now
uniform float dull = 0.0;
void fragment() {
	float plant = texture(plants, UV).r;
	float gone = plant > 0.002 ? texture(turned, vec2((plant * 255.0 + 0.5) / 256.0, 0.5)).r : 1.0;
	vec3 c = mix(texture(TEXTURE, UV).rgb, texture(bare, UV).rgb, gone);
	// Under a plant that still has its leaves, only what shows as grass: the leaves are blue-green, the grass olive.
	float g = texture(grass, UV).r * dull * mix(smoothstep(0.06, 0.20, c.r - c.b), 1.0, gone);
	COLOR = vec4(c * mix(vec3(1.0), vec3(0.94, 0.83, 1.2), g), 1.0);
}"""

const MARGIN := Color(0.12, 0.16, 0.18)   # round the map's edge

var crows: Control
var _picture: Control             # the map itself, with the shader
var _map: Texture2D
var _map_rect := Rect2()
var _order: Array = []            # this case's order of turning
var _case := 0
var _levels := PackedFloat32Array()
var _aim := PackedFloat32Array()
var _lookup: Image
var _lookup_tex: ImageTexture
var _dead := -1
var dull := 0.0                   # how bleak it is now, easing to `bleak`
var bleak := 0.0
var held := false                 # the map is waiting behind a headline or a meeting
var reduced_motion := false
var _crow_art := {}
var _gallows := Vector2.ZERO
var _px := 1.0
var _poses: Array = []

func _init() -> void:
	name = "MapMourning"
	show_behind_parent = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_picture = Control.new()
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_picture.draw.connect(_draw_picture)
	add_child(_picture)
	_levels.resize(256)
	_aim.resize(256)
	_lookup = Image.create(256, 1, false, Image.FORMAT_R8)
	_lookup_tex = ImageTexture.create_from_image(_lookup)
	if ResourceLoader.exists(BARE % "green.png"):   # without the art, the map doesn't change with the deaths
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		m.shader.code = SHADER
		m.set_shader_parameter("bare", load(BARE % "green.png"))
		m.set_shader_parameter("plants", load(BARE % "mask.png"))
		m.set_shader_parameter("grass", load(BARE % "grass.png"))
		m.set_shader_parameter("turned", _lookup_tex)
		_picture.material = m
	for p in ["perched", "pecking", "wings"]:
		_crow_art[p] = StandIn.or_clear(MOURNING % ("crow_" + p), Vector2i(64, 64))
	crows = Control.new()
	crows.name = "MapCrows"
	crows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crows.draw.connect(_draw_crows)

## The order this case's trees and bushes turn in: scattered over the town, but never one before another it stands
## in front of, and fixed by the case's seed.
static func turning_order(case_seed: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([case_seed, "mourning"])
	var left: Array = PLANTS.keys()
	var out: Array = []
	while not left.is_empty():
		var ready: Array = left.filter(func(p): return PLANTS[p].all(func(v): return v in out))
		if ready.is_empty():
			ready = left   # a loop in the list: turn them anyway
		var pick: int = ready[rng.randi_range(0, ready.size() - 1)]
		out.append(pick)
		left.erase(pick)
	return out

## How bleak the town is, 0 to 1, with `dead` of `all` gone.
static func bleakness(dead: int, all: int) -> float:
	return clampf(float(dead) / maxf(1.0, ceilf(all * BLEAKEST)), 0.0, 1.0)

## How many of the townsfolk are dead now, in this case. A new case, or a step back, is shown at once; a death fades in.
func set_dead(case_seed: int, dead: int, all: int) -> void:
	var fresh: bool = _dead < 0 or case_seed != _case or dead < _dead
	if not fresh and dead == _dead:
		return
	if fresh:
		_case = case_seed
		_order = turning_order(case_seed)
	_dead = dead
	bleak = bleakness(dead, all)
	_aim.fill(0.0)
	for v in _order.slice(0, roundi(_order.size() * bleak)):
		_aim[v] = 1.0
	if fresh or reduced_motion:
		_levels = _aim.duplicate()
		dull = bleak
		_apply()
	set_process(true)
	crows.queue_redraw()

## The graveyard stands on a grass lot of its own, which dulls with the rest.
func grass_tint() -> Color:
	return Color.WHITE.lerp(Color(0.90, 0.80, 0.72), bleak)

func place(map: Texture2D, rect: Rect2, gallows: Vector2) -> void:
	if map == _map and rect == _map_rect and gallows == _gallows:
		return
	_map = map
	_map_rect = rect
	_gallows = gallows
	_px = rect.size.x / 1536.0
	_picture.queue_redraw()
	crows.queue_redraw()

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if not held and (dull != bleak or _levels != _aim):
		var step: float = 1.0 if reduced_motion else delta / FADE_SECONDS
		for i in range(256):
			_levels[i] = move_toward(_levels[i], _aim[i], step)
		dull = move_toward(dull, bleak, step)
		_apply()
	var now: Array = crow_poses(0.0 if reduced_motion else Time.get_ticks_msec() / 1000.0)
	if now != _poses:
		_poses = now
		crows.queue_redraw()

func _apply() -> void:
	for i in range(256):
		_lookup.set_pixel(i, 0, Color(_levels[i], 0, 0))
	_lookup_tex.update(_lookup)
	if _picture.material != null:
		_picture.material.set_shader_parameter("dull", dull)

## One crow for each of the dead, up to as many as there are places: what each is doing at time `t`.
func crow_poses(t: float) -> Array:
	var out: Array = []
	for i in range(clampi(_dead, 0, CROWS.size())):
		var beat: int = floori(t / (1.3 + 0.23 * i) + i * 3.7)
		var roll: int = posmod(hash([i, beat]), 100)
		if t == 0.0:
			out.append("perched")
		elif CROWS[i][2]:
			out.append("pecking" if roll < 45 else ("wings" if roll > 96 else "perched"))
		else:
			out.append("wings" if roll > 93 else "perched")
	return out

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), MARGIN)

func _draw_picture() -> void:
	if _map != null:
		_picture.draw_texture_rect(_map, _map_rect, false)

func _draw_crows() -> void:
	var poses: Array = _poses if _poses.size() == clampi(_dead, 0, CROWS.size()) else crow_poses(0.0)
	for i in range(poses.size()):
		var tex: Texture2D = _crow_art[poses[i]]
		var k: float = CROW_SCALE * _px
		var flip: float = -1.0 if CROWS[i][1] else 1.0
		crows.draw_set_transform(_gallows + CROWS[i][0] * _px, 0.0, Vector2(flip * k, k))
		crows.draw_texture(tex, -CROW_FEET)
	crows.draw_set_transform(Vector2.ZERO)

## The ribbon on a dead person's door: its box, for their cottage drawn in `box`.
static func ribbon_rect(npc_name: String, box: Rect2, ribbon: Texture2D) -> Rect2:
	var at: Vector2 = box.position + DOORS[npc_name.to_lower()] * box.size
	var tall: float = RIBBON * box.size.y
	var wide: float = tall * ribbon.get_width() / ribbon.get_height()
	return Rect2(at - Vector2(wide, tall) / 2.0, Vector2(wide, tall))
