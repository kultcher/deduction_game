@tool
## Paper puppet (Limner; a test on Nov 18, live for Constance on Dec 6): a portrait cut from
## paper pieces that breathes, sways, blinks, glances, talks and gestures, each piece casting
## its own soft shadow. ui/puppet_portrait.gd shows one in the conversation view.
##
## A scene is a rig (ui/puppets/, built by tools/art/build_puppet_cut.gd).
## Every piece is a Sprite2D:
##   - its position is its pivot (what it sways or turns around). Move the pivot with the
##     editor's pivot tool (V), which shifts Offset so the art stays where it is;
##   - Z Index sets the stacking (higher is in front), across the Body and Head groups;
##   - metadata (Inspector, bottom): `depth` (how far it stands off what's beneath: its
##     shadow's offset and softness, 0 for none), `sway` (degrees it sways, 0 for none),
##     `phase` (where in the sway it starts), `period` (seconds a sway takes, 2.9 if unset;
##     Constance, Dec 6: her earrings swing quicker than her hair); for the mouth `frames` (its
##     shapes while talking, the first at rest) and `frame_weights`; `gaze`, `nod` and `shrug`
##     (see Glances and Gestures below);
##     for eyelids, which slide shut (Edda, Dec 23), `lid`: the settings of puppets/lid.gdshader;
##     for a beard or chin tuft, `jaw`: how far it drops (canvas px) when the mouth is wide open;
##     for an iris drawn narrow, looking aside, `gaze_round`: {width (how many times wider it is
##     when it faces you), at (how far it has slid by then, canvas px)};
##     and for a curl that bends from its root instead of swaying stiffly, `bend`: {root_px and
##     reach_px (as in puppets/bend.gdshader), amount (degrees per unit of breeze), stiffness}.
## Pieces under Head turn with the head around Head's position; everything under Body
## breathes with the body around Body's position.
## Shadows show in the editor too; the motion only runs in the game (F6 runs this scene:
## T talks, S switches stepped/smooth, R shows the reference).
## Presentation only: its own seeded RNG, no game state.
extends Node2D

const BEND_SHADER = preload("res://ui/puppets/bend.gdshader")
const LID_SHADER = preload("res://ui/puppets/lid.gdshader")
const SMILE_SHADER = preload("res://ui/puppets/smile.gdshader")
const SHADOW_SHADER = """shader_type canvas_item;
uniform float radius = 4.0;
uniform float strength = 0.35;
uniform vec3 tint = vec3(0.16, 0.09, 0.04);
void fragment() {
	vec2 r = TEXTURE_PIXEL_SIZE * radius;
	float a = texture(TEXTURE, UV).a * 0.2;
	a += (texture(TEXTURE, UV + vec2(r.x, 0.0)).a + texture(TEXTURE, UV - vec2(r.x, 0.0)).a
		+ texture(TEXTURE, UV + vec2(0.0, r.y)).a + texture(TEXTURE, UV - vec2(0.0, r.y)).a) * 0.125;
	a += (texture(TEXTURE, UV + r * 0.7).a + texture(TEXTURE, UV - r * 0.7).a
		+ texture(TEXTURE, UV + vec2(r.x, -r.y) * 0.7).a + texture(TEXTURE, UV + vec2(-r.x, r.y) * 0.7).a) * 0.075;
	COLOR = vec4(tint, a * strength);
}"""

## Stop-motion: move in steps, a few a second, with a small nudge to each piece every step.
@export var stepped = true
@export var step_fps = 10.0
## Shadow offset per unit of depth, in canvas pixels (where the light comes from).
@export var light = Vector2(3.0, 5.0)
## Candle flicker on the shadows (0 = steady).
@export var flicker = 1.0
@export var talking = false
@export var seed_value = 7
@export_group("Motion")
@export var breath = 0.006          ## how much the body swells (fraction of its height)
@export var body_sway = 0.35        ## degrees
@export var head_sway = 1.6         ## degrees
@export var talk_nod = 0.8          ## extra head movement while talking, degrees
## A soft bob while talking instead of talk_nod's steady sway: the head dips by up to this many
## canvas px, unevenly, and eases in and out as she starts and stops (Agnes, Dec 22; 0 = none).
@export var talk_bob = 0.0
@export var nudge_px = 0.8          ## stop-motion nudge, canvas pixels
@export var blink_every = Vector2(2.2, 5.5)   ## seconds between blinks, from..to
@export var mouth_rate = 8.0                  ## mouth shapes a second while talking
## How fast every sway, breath and drift runs (1 = as built; 0.5 = half as fast). Blinks,
## glances and talking keep their own pace (Constance, Dec 6).
@export var tempo = 1.0
## How strong the breeze is on pieces with `bend` metadata (0 = still).
@export var breeze = 1.0
@export_group("Glances")
## Pieces with `gaze` metadata (the irises) glance now and then: they ease to a new spot over
## `gaze_ease` seconds and hold it. Range in canvas px: x from -gaze_back..1 of gaze_range.x
## (positive x is the way she'd turn to face you), y within +-gaze_range.y.
@export var gaze_range = Vector2(0.0, 0.0)
@export var gaze_back = 0.3
@export var gaze_every = Vector2(4.0, 9.0)    ## seconds between glances, from..to
@export var gaze_ease = 0.9
@export var gaze_home = 0.55                  ## chance a glance away returns to rest next

var pieces: Array = []              # {sprite, shadow, rest_pos, rest_rot, index}
var t = 0.0
var rng = RandomNumberGenerator.new()
var next_blink = 2.0
var blink_until = -1.0
var blink_start = -1.0
# Gestures (Constance, Dec 6): play_gesture("nod" | "tilt" | "shrug"). A turn toward the
# viewer was tried and dropped (Michael, Dec 6: it looked janky without front-facing art).
## Each is a few channels keyed over time, [seconds, amount], eased between keys. Channels:
##   tilt: the head leans (gesture_tilt degrees at 1);
##   nod:  the head drops a little and pieces with `nod` metadata (canvas px at 1) slide: the
##         face features further than the hair, which reads as the face tipping down;
##   shrug: the head settles and pieces with `shrug` metadata ([offset px, degrees, stretch])
##          rise.
##   brow: the brows jump up (gesture_brow px at 1);
##   dip:  a small nod: the whole head dips and tips forward a touch.
const GESTURES = {
	"brows": {"brow": [[0.0, 0.0], [0.13, 1.0], [0.5, 1.0], [0.85, 0.0]]},
	"small_nod": {"dip": [[0.0, 0.0], [0.2, 1.0], [0.42, 0.15], [0.62, 0.7], [1.0, 0.0]]},
	"nod": {"nod": [[0.0, 0.0], [0.22, 1.0], [0.42, 0.25], [0.62, 0.8], [0.95, 0.0]]},
	"tilt": {"tilt": [[0.0, 0.0], [0.5, 1.0], [1.7, 1.0], [2.4, 0.0]]},
	"shrug": {"shrug": [[0.0, 0.0], [0.3, 1.0], [0.65, 1.0], [1.15, 0.0]], "tilt": [[0.0, 0.0], [0.35, 0.35], [0.7, 0.35], [1.15, 0.0]]},
}
# Moods (Limner, Dec 24, an experiment): set_mood("warm" | "harsh" | "concerned" | "sorrowful" |
# "neutral") eases the face into an expression and holds it. The same five cues as the old
# portraits (docs/cast_expression_guide.md), made from the pieces every rig already has.
##   lift:  the brows rise (canvas px);
##   knit:  the brows' inner ends drop (degrees); negative raises them, a worried look;
##   lids:  how far the lids rest shut, 0..1;
##   meet:  how far the eyes turn from the drawn gaze to the viewer, 0..1; down: they lower (px);
##   bow:   the head tips forward (degrees; negative pulls back); sink: it settles (px);
##   smile: the mouth's corners rise (px; negative falls).
const MOODS = {
	"neutral": {},
	"warm": {"lift": 6.0, "knit": -5.0, "lids": 0.05, "meet": 0.62, "bow": -0.8, "smile": 9.0},
	"harsh": {"lift": -6.0, "knit": 10.0, "lids": 0.14, "meet": 0.62, "bow": 1.6, "smile": -3.0},
	"concerned": {"lift": 5.0, "knit": -11.0, "meet": 0.5, "bow": -1.6, "smile": -4.0},
	"sorrowful": {"lift": 1.0, "knit": -10.0, "lids": 0.36, "down": 5.0, "bow": 3.2, "sink": 4.0, "smile": -4.0},
}
## How strongly this character shows a mood (1 = as above).
@export var mood_scale = 1.0
## The smile already in the drawn mouth: how far its corners sit up (negative for a frown), and how much
## further the one on the cheek side does, canvas px. A mood that goes against it takes it out first, or a
## character who smiles at rest looks smug when they grieve.
@export var resting_smile = Vector2.ZERO
## The same for brows drawn raised in the middle (negative degrees): harsh takes this out first.
@export var resting_knit = 0.0
var mood = "neutral"
var _mood = {"lift": 0.0, "knit": 0.0, "lids": 0.0, "meet": 0.0, "down": 0.0, "bow": 0.0, "sink": 0.0, "smile": 0.0, "slant": 0.0}
var _facing = 0.0                   # -1 looks left, 1 looks right (from the irises)

func set_mood(name: String) -> void:
	mood = name if MOODS.has(name) else "neutral"

func _ease_mood(delta: float) -> void:
	for k in _mood:
		var to: float = MOODS[mood].get(k, 0.0) * (1.0 if k == "meet" else mood_scale)
		if k in ["smile", "slant"] and float(MOODS[mood].get("smile", 0.0)) * resting_smile.x < 0.0:
			to -= resting_smile.x if k == "smile" else resting_smile.y
		if k == "knit" and to > 0.0:
			to -= resting_knit
		_mood[k] = lerpf(_mood[k], to, 1.0 - exp(-delta * 7.0))

@export_group("Gestures")
## Whether a new line may bring a gesture (ui/puppet_portrait.gd on_line). Off for Agnes and
## Constance: Michael isn't sold on the larger head movements (Dec 22).
@export var line_gestures = true
@export var gesture_tilt = 6.0          ## degrees at a full tilt
@export var gesture_head_drop = Vector2(0.0, 8.0)   ## head offset at a full nod, canvas px
@export var gesture_head_shrug = Vector2(0.0, 6.0)  ## head settles this far at a full shrug
var gesture = ""
var gesture_at = -10.0
@export var gesture_brow = 9.0         ## brow lift at a full raise, canvas px
@export var gesture_dip = Vector2(7.0, 1.3)  ## a small nod: px down, degrees forward
var _ch = {"tilt": 0.0, "nod": 0.0, "shrug": 0.0, "brow": 0.0, "dip": 0.0}

## Reduced motion (the game's setting): no sway, drift, glances or gestures; she still blinks
## and her mouth still moves as she talks.
var reduced = false

func set_reduced_motion(on: bool) -> void:
	reduced = on

func play_gesture(name: String) -> void:
	if GESTURES.has(name) and not reduced:
		gesture = name
		gesture_at = t

func _channels() -> void:
	for k in _ch:
		_ch[k] = 0.0
	if gesture == "":
		return
	var g: Dictionary = GESTURES[gesture]
	var u = t - gesture_at
	var done = true
	for k in g:
		var keys: Array = g[k]
		if u < keys[-1][0]:
			done = false
		for i in range(keys.size() - 1):
			if u >= keys[i][0] and u < keys[i + 1][0]:
				var f = (u - keys[i][0]) / (keys[i + 1][0] - keys[i][0])
				_ch[k] = lerpf(keys[i][1], keys[i + 1][1], f * f * (3.0 - 2.0 * f))
	if done:
		gesture = ""

var gaze_from = Vector2.ZERO
var gaze_to = Vector2.ZERO
var gaze_at = -10.0
var next_gaze = 3.0
var _talk = 0.0                     # how far into talking the bob is, 0..1
var mouth_frame = 0
var mouth_step = -1
var _shadow_shader: Shader
var _body: Node2D
var _head: Node2D
var _rest = {}

func _ready() -> void:
	rng.seed = seed_value
	_shadow_shader = Shader.new()
	_shadow_shader.code = SHADOW_SHADER
	_body = get_node_or_null("Body")
	_head = get_node_or_null("Body/Head")
	for n in [_body, _head]:
		if n != null:
			_rest[n] = [n.position, n.rotation, n.scale]
	_collect(self)
	_place_shadows()
	if not Engine.is_editor_hint() and get_parent() == get_tree().root:
		_preview_setup()

func _collect(node: Node) -> void:
	for c in node.get_children():
		if c is Sprite2D:
			if c.name == "Reference":
				continue
			var shadow = Sprite2D.new()
			var m = ShaderMaterial.new()
			m.shader = _shadow_shader
			shadow.material = m
			shadow.show_behind_parent = true
			# Internal: never saved into the scene, so the rig stays just the pieces.
			c.add_child(shadow, false, Node.INTERNAL_MODE_FRONT)
			pieces.append({"sprite": c, "shadow": shadow, "rest_pos": c.position,
				"rest_rot": c.rotation, "rest_scale": c.scale, "index": pieces.size() + 1,
				"swing": 0.0, "swing_v": 0.0})
			_add_material(c)
		_collect(c)

## The shader for a bending curl or a sliding eyelid. Made here, not saved in the scene, so two
## copies of a puppet never share one.
func _add_material(s: Sprite2D) -> void:
	if s.has_meta("gaze") and _facing == 0.0:
		_facing = -signf(Vector2(s.get_meta("gaze")).x)
	if s.has_meta("frames"):
		s.material = ShaderMaterial.new()
		s.material.shader = SMILE_SHADER
		return
	var settings: Dictionary = s.get_meta("bend", s.get_meta("lid", {}))
	if settings.is_empty():
		return
	var m = ShaderMaterial.new()
	m.shader = BEND_SHADER if s.has_meta("bend") else LID_SHADER
	for k in settings:
		if not k in ["amount", "stiffness"]:
			m.set_shader_parameter(k, settings[k])
	s.material = m

func _depth(s: Sprite2D) -> float:
	return float(s.get_meta("depth", 2))

func _place_shadows(lit: float = 1.0) -> void:
	for p in pieces:
		var s: Sprite2D = p.sprite
		var d = _depth(s)
		var sh: Sprite2D = p.shadow
		sh.visible = d > 0.0
		sh.texture = s.texture
		sh.centered = s.centered
		sh.flip_h = s.flip_h
		sh.flip_v = s.flip_v
		sh.offset = s.offset
		# The shadow is a child of the piece: undo the piece's turn and scale so the light
		# keeps coming from one direction whatever the piece does.
		var gs: Vector2 = s.global_scale
		sh.position = (light * d * lit).rotated(-s.global_rotation) / gs
		sh.material.set_shader_parameter("radius", 2.0 + d * 1.5)
		sh.material.set_shader_parameter("strength", 0.32 * (2.0 - lit))

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		_place_shadows()
		return
	advance(delta)

func advance(delta: float) -> void:
	t += delta
	_talk = move_toward(_talk, 1.0 if talking else 0.0, delta / 0.35)
	_ease_mood(delta)
	_pose(floor(t * step_fps) / step_fps if stepped else t)
	_swing(delta)

## Curls with `bend` metadata: a light spring in the breeze. They lag a little behind the head.
var _last_head_rot = NAN
func _swing(delta: float) -> void:
	var turn = 0.0
	if _head != null:
		if not is_nan(_last_head_rot):      # the first frame isn't a turn: it would flick her curls
			turn = rad_to_deg(_head.rotation - _last_head_rot) / maxf(delta, 0.001)
		_last_head_rot = _head.rotation
	var i = 0
	for p in pieces:
		var s: Sprite2D = p.sprite
		if not s.has_meta("bend"):
			continue
		i += 1
		if reduced:
			p.swing = 0.0
			p.swing_v = 0.0
		else:
			var b: Dictionary = s.get_meta("bend")
			var ts = t * tempo
			var wind = breeze * (sin(ts * 1.5 + i * 0.7) + 0.5 * sin(ts * 2.7 + i * 1.9)) * 1.5 * b.amount
			var drag = -turn * 0.35 * absf(b.amount)
			var left = minf(delta, 0.25)
			while left > 0.0:       # small steps, so a slow frame can't make the spring blow up
				var h = minf(left, 1.0 / 60.0)
				p.swing_v += ((wind + drag - p.swing) * b.stiffness - p.swing_v * 5.0) * h
				p.swing += p.swing_v * h
				left -= h
		s.material.set_shader_parameter("bend", deg_to_rad(clampf(p.swing, -8.0, 8.0)))

func _hash(n: float) -> float:
	return fposmod(sin(n * 127.1 + 311.7) * 43758.5453, 1.0)

func _pose(ts_real: float) -> void:
	var ts = 0.0 if reduced else ts_real * tempo
	var step_n = floor(t * step_fps)
	_channels()
	if _body != null:
		_body.rotation = _rest[_body][1] + deg_to_rad(body_sway * sin(TAU * ts / 6.3))
		_body.scale = _rest[_body][2] * Vector2(1.0, 1.0 + breath * sin(TAU * ts / 4.2))
	if _head != null:
		var nod = talk_nod * sin(TAU * ts * 1.7) if talking else 0.0
		_head.rotation = _rest[_head][1] + deg_to_rad(head_sway * sin(TAU * ts / 5.1 + 1.0) + nod + gesture_tilt * _ch.tilt + _facing * (_mood.bow + gesture_dip.y * _ch.dip))
		_head.position = _rest[_head][0] + gesture_head_drop * _ch.nod + gesture_head_shrug * _ch.shrug + Vector2(0.0, _mood.sink + gesture_dip.x * _ch.dip)
		if talk_bob > 0.0 and not reduced:
			# Two rhythms that don't line up, so it reads as speech and not a metronome.
			var beat = 0.6 * (0.5 - 0.5 * cos(TAU * t * 1.15)) + 0.4 * (0.5 - 0.5 * cos(TAU * t * 1.9))
			_head.position.y += talk_bob * beat * smoothstep(0.0, 1.0, _talk)
		_head.scale = _rest[_head][2] * Vector2(1.0, 1.0 - 0.015 * _ch.nod)
	for p in pieces:
		var s: Sprite2D = p.sprite
		var rot = float(s.get_meta("sway", 0.0)) * sin(TAU * ts / float(s.get_meta("period", 2.9)) + float(s.get_meta("phase", 0.0)))
		var nudge = Vector2.ZERO
		if stepped and _depth(s) >= 2.0:
			var k = step_n * 13.0 + p.index * 7.0
			nudge = Vector2(_hash(k) - 0.5, _hash(k + 3.0) - 0.5) * 2.0 * nudge_px
			rot += (_hash(k + 5.0) - 0.5) * 0.5
		s.rotation = p.rest_rot + deg_to_rad(rot)
		if s.has_meta("gaze"):
			# A mood holds her eyes on something, so her glances shrink around it.
			var aim: Vector2 = Vector2(_mood.meet, 0.0) + _gaze() * (1.0 - 0.8 * maxf(_mood.meet, minf(_mood.down / 5.0, 1.0)))
			var look: Vector2 = aim.clamp(-Vector2.ONE, Vector2.ONE) * Vector2(s.get_meta("gaze")) + Vector2(0.0, _mood.down)
			nudge += look
			if s.has_meta("gaze_round"):
				# An iris at the side of the eye is turned away, so it's drawn narrow; looking at you
				# it's round. It widens as it slides, or she looks like a cat (Michael, Dec 23).
				var r: Dictionary = s.get_meta("gaze_round")
				s.scale.x = p.rest_scale.x * lerpf(1.0, r.width, smoothstep(0.0, 1.0, absf(look.x) / r.at))
		if s.name == "LeftBrow" or s.name == "RightBrow":
			nudge.y -= _mood.lift + gesture_brow * _ch.brow
			s.rotation += deg_to_rad(_mood.knit * (1.0 if s.name == "LeftBrow" else -1.0))
		if s.has_meta("nod"):
			nudge += Vector2(s.get_meta("nod")) * _ch.nod
		if s.has_meta("shrug"):
			# [offset px, degrees, stretch]: stretch grows it upward from its pivot, so a
			# piece cut off by the frame's bottom edge rises without lifting off it.
			var sh: Array = s.get_meta("shrug")
			nudge += Vector2(sh[0]) * _ch.shrug
			s.rotation += deg_to_rad(float(sh[1]) * _ch.shrug)
			s.scale = p.rest_scale * Vector2(1.0, 1.0 + float(sh[2]) * _ch.shrug)
		s.position = p.rest_pos + nudge
	_blink()
	_mouth()
	_place_shadows(1.0 + flicker * 0.12 * (sin(ts * 7.3) * 0.6 + sin(ts * 11.9 + 1.0) * 0.4))

## Where the eyes are looking now (canvas px from rest), easing between glances.
func _gaze() -> Vector2:
	if gaze_range == Vector2.ZERO or reduced:
		return Vector2.ZERO
	if t >= next_gaze:
		gaze_from = _gaze_now()
		if gaze_to != Vector2.ZERO and rng.randf() < gaze_home:
			gaze_to = Vector2.ZERO
		else:
			gaze_to = Vector2(rng.randf_range(-gaze_back, 1.0) * gaze_range.x, rng.randf_range(-1.0, 1.0) * gaze_range.y)
		gaze_at = t
		next_gaze = t + rng.randf_range(gaze_every.x, gaze_every.y)
		if rng.randf() < 0.4 and t > blink_until + 0.5:   # a glance often comes with a blink
			_start_blink()
	return _gaze_now()

func _gaze_now() -> Vector2:
	var u = clampf((t - gaze_at) / gaze_ease, 0.0, 1.0)
	return gaze_from.lerp(gaze_to, u * u * (3.0 - 2.0 * u))

func _start_blink() -> void:
	blink_start = t
	blink_until = t + 0.19
	next_blink = t + rng.randf_range(blink_every.x, blink_every.y)

## A blink: the lids slide down in 0.07 s, hold a moment, and come up a little slower.
func _blink() -> void:
	if t >= next_blink:
		_start_blink()
	var into = t - blink_start
	var slide = clampf(into / 0.07, 0.0, 1.0) * (1.0 - smoothstep(0.11, 0.25, into)) if blink_start >= 0.0 else 0.0
	for p in pieces:
		var s: Sprite2D = p.sprite
		if s.has_meta("lid"):
			s.material.set_shader_parameter("blink", lerpf(_mood.lids, 1.0, slide))

## How open each mouth shape is (rest, small, open, wide, oh), for pieces with `jaw` metadata.
const JAW = [0.0, 0.3, 0.8, 1.0, 0.9]
var _jaw = 0.0

func _mouth() -> void:
	for p in pieces:
		var s: Sprite2D = p.sprite
		if not s.has_meta("frames"):
			continue
		var frames: Array = s.get_meta("frames")
		var ms = int(floor(t * mouth_rate))
		if talking:
			if ms != mouth_step:
				mouth_step = ms
				# `frame_weights` (optional): how often each shape comes up; never the same twice running.
				var w: Array = s.get_meta("frame_weights", [])
				var f = mouth_frame
				while f == mouth_frame:
					f = rng.rand_weighted(PackedFloat32Array(w)) if w.size() == frames.size() else rng.randi_range(0, frames.size() - 1)
				mouth_frame = f
		else:
			mouth_frame = 0
		s.texture = frames[mouth_frame]
		s.material.set_shader_parameter("curve_px", _mood.smile)
		s.material.set_shader_parameter("slant_px", -_facing * _mood.slant)
		# Cropped shapes (Edda, Dec 23) each sit at their own spot.
		if s.has_meta("frame_offsets"):
			s.offset = s.get_meta("frame_offsets")[mouth_frame]
	# A beard follows the lower lip, a touch behind it (Kiran, Dec 23).
	_jaw = lerpf(_jaw, JAW[mouth_frame] if mouth_frame < JAW.size() else 0.0, 0.5)
	for p in pieces:
		if p.sprite.has_meta("jaw"):
			p.sprite.position.y += float(p.sprite.get_meta("jaw")) * _jaw

# --- Running the scene by itself (F6) ---------------------------------------------------

var _label: Label

func _preview_setup() -> void:
	var win = get_viewport().get_visible_rect().size
	var canvas = Vector2(1024, 1536)
	var k = minf(win.x / canvas.x, win.y / canvas.y) * 0.95
	scale = Vector2.ONE * k
	position = (win - canvas * k) / 2.0
	RenderingServer.set_default_clear_color(Color(0.42, 0.33, 0.26))
	var layer = CanvasLayer.new()
	add_child(layer, false, Node.INTERNAL_MODE_BACK)
	_label = Label.new()
	_label.position = Vector2(12, 8)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 5)
	layer.add_child(_label)
	_update_label()

func _update_label() -> void:
	if _label != null:
		_label.text = "T talk (%s)   S %s   R reference   1 nod  2 tilt  3 shrug" % ["on" if talking else "off", "stepped" if stepped else "smooth"]

func _unhandled_key_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or _label == null or not (event is InputEventKey and event.pressed and not event.echo):
		return
	match event.keycode:
		KEY_T: talking = not talking
		KEY_1: play_gesture("nod")
		KEY_2: play_gesture("tilt")
		KEY_3: play_gesture("shrug")
		KEY_S: stepped = not stepped
		KEY_R:
			var r = get_node_or_null("Reference")
			if r != null:
				r.visible = not r.visible
	_update_label()
