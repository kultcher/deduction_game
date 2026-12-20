## The execution mark (Michael, Nov 22): the condemned person's portrait greys out, then is
## torn like paper in three clean tears, top third, bottom third, then the middle, and its
## strips drop away almost straight down (PaperTear, Michael, Dec 19-20; it was a blue X
## smashing down). Clean, clinical, a little somber.
##   ExecutionMark.play(portrait)  # any Control showing the portrait; returns the mark
## The mark is a child laid over the portrait. The portrait greys through PortraitFx's shader
## when it has that material (or none, in which case it gets one); otherwise its modulate is
## dimmed instead. Once the tearing starts the portrait itself is hidden (its self_modulate,
## so the mark, its child, still shows) and the torn copy takes its place. `landed` comes
## when the first tear has run across.
## Reduced motion: the portrait greys, the tears appear in turn, and the strips fade.
## Every frame is a pure function of `t`, as in KillWheel.
## Presentation only. Cost: one Control drawn with draw_* calls.
extends Control

const PortraitFx = preload("res://ui/portrait_fx.gd")
const PaperTear = preload("res://ui/fx/paper_tear.gd")

signal landed
signal finished

## When the tearing starts, after the grey.
const TEAR_AT = 0.45

var reduced_motion: bool = false
var playing: bool = false
var t: float = 0.0
var target: Control
var tear: Control
var _plan: Dictionary = {}
var _emitted: Dictionary = {}
var _uses_shader: bool = false
var _base_modulate: Color = Color(1, 1, 1)
var _base_self_alpha: float = 1.0


## Marks `portrait`: adds the mark over it and starts. Replaces any mark already there.
static func play(portrait: Control, reduced: bool = false) -> Control:
	var old = portrait.get_node_or_null("ExecutionMark")
	if old != null:
		old.restore_portrait()   # the old tear hid the portrait: show it again first
		portrait.remove_child(old)
		old.queue_free()
	var m = load("res://ui/fx/execution_mark.gd").new()
	m.name = "ExecutionMark"
	m.reduced_motion = reduced
	portrait.add_child(m)
	m.start(portrait)
	return m


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func start(portrait: Control) -> void:
	target = portrait
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if target.material == null:
		target.material = PortraitFx.material(false)
	_uses_shader = target.material is ShaderMaterial and target.material.shader != null and "grey" in target.material.shader.code
	_base_modulate = target.modulate
	_base_self_alpha = target.self_modulate.a
	tear = PaperTear.new()
	tear.name = "Tear"
	tear.mode = "execution"
	tear.reduced_motion = reduced_motion
	tear.grey = 1.0
	tear.texture = target.texture if "texture" in target else null
	tear.tear_seed = hash(str(target.texture.resource_path if tear.texture != null else "")) & 0x7fffffff
	tear.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tear.visible = false
	add_child(tear)
	var at: float = 0.3 if reduced_motion else TEAR_AT
	var torn: float = 0.0
	var first: float = 0.0
	if tear.texture != null and target.size.x > 0.0 and target.size.y > 0.0:
		tear.size = target.size
		tear.build()
		torn = tear.ends_at()
		first = tear.first_tear_at()
	_plan = {"grey": [0.0, at - 0.1 if not reduced_motion else at], "tear": at, "landed": at + first, "end": at + torn}
	_emitted = {}
	t = 0.0
	playing = true
	_apply()


## Shows the portrait again: the tear hid it.
func restore_portrait() -> void:
	if target != null:
		target.self_modulate.a = _base_self_alpha


func ends_at() -> float:
	return _plan.get("end", 0.0)

func landed_at() -> float:
	return _plan.get("landed", 0.0)


func skip_to_end() -> void:
	if _plan.is_empty():
		return
	t = _plan.end
	_apply()
	# Stopped before the signals go out: a `finished` handler may start the next one (Codex).
	playing = false
	_emit_due()


func advance(delta: float) -> void:
	if not playing:
		return
	t = minf(t + delta, _plan.end)
	_apply()
	if t >= _plan.end:
		playing = false
	_emit_due()


func _process(delta: float) -> void:
	advance(delta)


func _emit_due() -> void:
	var plan: Dictionary = _plan
	for k in ["landed", "end"]:
		if t >= _plan[k] and not _emitted.has(k):
			_emitted[k] = true
			if k == "landed":
				landed.emit()
			else:
				finished.emit()
			if not is_same(plan, _plan):
				return   # a handler started the next one; its signals are its own


static func _u(tt: float, span: Array) -> float:
	return clampf((tt - span[0]) / maxf(span[1] - span[0], 0.0001), 0.0, 1.0)


func _apply() -> void:
	if target == null or _plan.is_empty():
		return
	var g: float = _u(t, _plan.grey)
	g = g * g * (3.0 - 2.0 * g)
	if _uses_shader:
		PortraitFx.set_grey_amount(target, g)
	else:
		target.modulate = _base_modulate.lerp(Color(0.55, 0.55, 0.58, _base_modulate.a), g)
	# The tear: the portrait hides and its torn copy takes over.
	var torn_now: bool = tear != null and tear.texture != null and t >= _plan.tear
	target.self_modulate.a = 0.0 if torn_now else _base_self_alpha
	if tear != null:
		tear.visible = torn_now
		if torn_now:
			if tear.size != target.size:
				tear.size = target.size
				tear.build()
			tear.set_t(t - _plan.tear)
