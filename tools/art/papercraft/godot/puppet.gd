@tool
class_name PaperPuppet
extends Node2D
## Paper puppet. Set these properties from code, or keyframe them in an AnimationPlayer.

enum Mouth { REST, SMALL, OPEN, WIDE, OH }

## Where the eyes look. (0, 0) is the original sideways glance, x = 1 is far right.
@export var gaze := Vector2.ZERO
## 0 = open, 1 = closed. Values near 0.3 read as sleepy or smug.
@export_range(0, 1) var blink := 0.0
@export var mouth := Mouth.REST
@export_range(-1, 1) var brow_left := 0.0
@export_range(-1, 1) var brow_right := 0.0
@export_range(-4, 4) var head_tilt := 0.0
@export_group("Automatic")
@export var auto_blink := true
@export var breathing := true
@export_range(0, 3) var breeze := 1.0

const BROW_LIFT := 8.0
# name: [bend in degrees per unit of force, stiffness]
const LOCKS := {
	"hair_curl_l1": [1.0, 42.0], "hair_curl_l2": [1.1, 50.0], "hair_curl_l3": [-1.0, 46.0], "hair_curl_l4_2": [0.35, 38.0],
	"hair_curl_r1": [-1.1, 55.0], "hair_curl_r2": [-1.2, 44.0], "hair_curl_r3": [-0.8, 50.0],
	"hair_front_l": [0.3, 40.0], "hair_bang_2": [-0.3, 40.0],
}

@onready var head: Node2D = $Head
@onready var body: Node2D = $Body
var _rest := {}
var _pos := {}
var _vel := {}
var _t := 0.0
var _next_blink := 2.5
var _auto := 0.0
var _last_tilt := 0.0
var _mouths: Array[Node]

func _ready() -> void:
	for n in head.get_children():
		_rest[n.name] = n.position
	_mouths = [$Head/mouth, $Head/mouth_small, $Head/mouth_open, $Head/mouth_wide, $Head/mouth_oh]
	_last_tilt = head_tilt

func _process(delta: float) -> void:
	delta = minf(delta, 1.0 / 20.0)
	_t += delta
	var live := not Engine.is_editor_hint()
	_update_blink(delta, live)
	_place("eye_l", Vector2(gaze.x * 17.0, gaze.y * 7.0))
	_place("eye_r", Vector2(gaze.x * 36.0, gaze.y * 7.0))
	_place("brow_l", Vector2(0, -brow_left * BROW_LIFT))
	_place("brow_r", Vector2(0, -brow_right * BROW_LIFT))
	for i in _mouths.size():
		_mouths[i].visible = i == mouth
	var breath := sin(_t * TAU / 4.2) if live and breathing else 0.0
	body.scale = Vector2(1.0 + breath * 0.0012, 1.0 + breath * 0.0028)
	head.position.y = head.get_meta("home").y - breath * 2.6
	head.rotation_degrees = head_tilt + breath * 0.15
	_swing_hair(delta, live)

func _place(n: String, offset: Vector2) -> void:
	head.get_node(n).position = _rest[n] + offset

func _update_blink(delta: float, live: bool) -> void:
	if live and auto_blink:
		_next_blink -= delta
		if _next_blink < 0.0:
			_next_blink = randf_range(2.2, 5.0)
			var tw := create_tween()
			tw.tween_property(self, "_auto", 1.0, 0.07)
			tw.tween_interval(0.04)
			tw.tween_property(self, "_auto", 0.0, 0.13).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	var b := maxf(blink, _auto if live else 0.0)
	for n in ["lid_l", "lid_r", "lash_l", "lash_r"]:
		(head.get_node(n).material as ShaderMaterial).set_shader_parameter("blink", b)

func _swing_hair(delta: float, live: bool) -> void:
	var tilt_speed := (head_tilt - _last_tilt) / maxf(delta, 0.001)
	_last_tilt = head_tilt
	var i := 0
	for n: String in LOCKS:
		var k: Array = LOCKS[n]
		i += 1
		var x: float = _pos.get(n, 0.0)
		var v: float = _vel.get(n, 0.0)
		if live:
			var wind: float = breeze * (sin(_t * 1.5 + i * 0.7) + 0.5 * sin(_t * 2.7 + i * 1.9)) * 1.5 * k[0]
			var drag: float = -tilt_speed * 0.35 * absf(k[0])
			v += ((wind + drag - x) * k[1] - v * 5.0) * delta
			x += v * delta
		else:
			x = 0.0
			v = 0.0
		_pos[n] = x
		_vel[n] = v
		(head.get_node(n).material as ShaderMaterial).set_shader_parameter("bend", deg_to_rad(clampf(x, -8.0, 8.0)))
