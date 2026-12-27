## A card that comes up off the table when it's pointed at, with coloured light behind it (Limner; Michael, Dec 26, for
## the Script Select screen: "mouseover should make the script card pull up toward the screen, and give it a little
## 'colored light coming from behind this' type of glow").
##   LiftCard.attach(card, Color("d8472f"))        # any Control but a Container; keyboard focus lifts it as the mouse does
## The card itself is only moved, so its layout, clicks and focus stay its owner's. The light and shadow are drawn in
## code, behind it. Nothing runs unless a card is up or on its way.
## Reduced motion: the light comes on at once, still, and the card doesn't move.
extends Control

const RISE := 16.0                # px it comes up
const GROW := 0.065               # how much nearer it seems
const TILT := 0.012               # radians it leans, toward the side the cursor is on
const SPREAD := 120.0             # px the light reaches past the card
const UP_SECONDS := 0.20
const DOWN_SECONDS := 0.28

const SHADER = """shader_type canvas_item;
uniform vec4 tint : source_color = vec4(1.0, 0.6, 0.3, 1.0);
uniform float level = 0.0;
uniform float still = 0.0;
uniform vec2 box = vec2(300.0, 420.0);   // the card
uniform float spread = 120.0;
float card(vec2 p, vec2 half_size, float r) {
	vec2 q = abs(p) - half_size + r;
	return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - r;
}
void fragment() {
	vec2 p = (UV - 0.5) * (box + 2.0 * spread);
	float d = card(p, box * 0.5, 14.0);
	float t = TIME * (1.0 - still);
	// Soft beams, wandering slowly round the card. Placed by how far round the edge they are, not by angle, so a tall
	// card is lit as evenly down its sides as at its corners.
	vec2 e = clamp(p, -box * 0.5, box * 0.5);
	float round_it = box.x + box.y;
	float along = abs(p.x) * box.y > abs(p.y) * box.x ? (p.x > 0.0 ? box.x + (e.y + box.y * 0.5) : box.x * 2.0 + box.y + (box.y * 0.5 - e.y))
		: (p.y < 0.0 ? e.x + box.x * 0.5 : box.x + box.y + (box.x * 0.5 - e.x));
	float a = along / round_it * 3.14159265;
	float beams = 0.5 + 0.5 * sin(a * 9.0 + t * 0.55 + 1.3 * sin(a * 4.0 - t * 0.31));
	beams = mix(0.62, mix(beams, 0.5 + 0.5 * sin(a * 16.0 - t * 0.8 + 1.5 * sin(a * 3.0 + t * 0.2)), 0.4), 0.6);
	float far = clamp(1.0 - max(d, 0.0) / spread, 0.0, 1.0);
	float glow = pow(far, 2.6) * 0.42 + pow(far, 1.5) * 0.40 * beams;
	float rim = exp(-max(d, 0.0) / 7.0) * 0.42;      // brightest right at the edge, as if the lamp were just behind
	float shade = (1.0 - smoothstep(-30.0, 46.0, card(p - vec2(0.0, 26.0), box * 0.5, 14.0))) * 0.5;
	float light = clamp(glow + rim, 0.0, 1.0) * (0.96 + 0.04 * sin(t * 2.3));
	vec3 c = mix(tint.rgb, vec3(1.0, 0.96, 0.88), rim * 0.45);
	float alpha = light + shade * (1.0 - light);
	COLOR = vec4(c * light / max(alpha, 0.001), alpha * level * tint.a);
}"""

var card: Control
var level := 0.0                  # 0 on the table, 1 fully up
var _want := 0.0
var _lean := 0.0
var _hovered := false
var allowed := true:               # off: it stays down, unlit
	set(v):
		allowed = v
		if not v:
			drop()
var _still := false

static func attach(to: Control, light: Color) -> Control:
	var l = load("res://ui/fx/lift_card.gd").new()
	l.card = to
	l.name = "Lift"
	l.show_behind_parent = true
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = SHADER
	m.set_shader_parameter("tint", light)
	m.set_shader_parameter("spread", SPREAD)
	l.material = m
	to.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	to.offset_transform_visual_only = true   # the pointer meets the card where it lay, so its edge can't flicker
	l.visible = false
	l.set_process(false)
	to.add_child(l, false, Node.INTERNAL_MODE_BACK)
	to.mouse_entered.connect(func(): l._hovered = true; l._update())
	to.mouse_exited.connect(func(): l._hovered = false; l._update())
	to.focus_entered.connect(l._update)
	to.focus_exited.connect(l._update)
	to.visibility_changed.connect(func(): if not to.is_visible_in_tree(): l.drop())
	return l

func is_up() -> bool:
	return _want > 0.0

## Straight back to the table, as when its screen closes.
func drop() -> void:
	if card == null:
		return
	_hovered = false
	_want = 0.0
	level = 0.0
	_pose()
	set_process(false)

func _update() -> void:
	_still = preload("res://ui/game_settings.gd").reduced_motion()
	_want = 1.0 if allowed and (_hovered or card.has_focus()) else 0.0
	if _still:
		level = _want
		_pose()
	else:
		set_process(true)

func _process(delta: float) -> void:
	level = move_toward(level, _want, delta / (UP_SECONDS if _want > level else DOWN_SECONDS))
	var side: float = 0.0
	if _hovered and card.size.x > 0.0:
		side = clampf(card.get_local_mouse_position().x / card.size.x * 2.0 - 1.0, -1.0, 1.0)
	_lean = lerpf(_lean, side, 1.0 - exp(-delta * 9.0))
	_pose()
	if level == _want and _want == 0.0:
		_lean = 0.0
		set_process(false)

func _pose() -> void:
	visible = level > 0.0
	position = -Vector2(SPREAD, SPREAD)
	size = card.size + Vector2(SPREAD, SPREAD) * 2.0
	material.set_shader_parameter("level", level)
	material.set_shader_parameter("box", card.size)
	material.set_shader_parameter("still", 1.0 if _still else 0.0)
	card.z_index = 1 if level > 0.0 else 0   # over its neighbours while it's up
	queue_redraw()
	# A little past, and back: it pops up rather than slides.
	var up: float = 0.0 if _still else 1.0 + 2.4 * pow(level - 1.0, 3.0) + 1.4 * pow(level - 1.0, 2.0)
	if level == 0.0:
		up = 0.0
	card.offset_transform_enabled = level > 0.0 and not _still
	card.offset_transform_position = Vector2(0, -RISE * up)
	card.offset_transform_scale = Vector2.ONE * (1.0 + GROW * up)
	card.offset_transform_rotation = TILT * _lean * up

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color.WHITE)
