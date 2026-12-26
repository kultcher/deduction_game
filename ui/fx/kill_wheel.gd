## The night's kill as a wheel of fortune (Michael, Nov 22).
##   - The wheel: a red rim with spokes and a hub, and a slice for each living person, in
##     their colour, with their portrait. A pitchfork (Michael's art, Dec 20)
##     sits on the right rim, pointing in. The rim is dark walnut, not red, so the red
##     pitchfork stands out against it (Michael, Dec 20).
##     The portraits turn with the wheel (Michael, Nov 22); the victim's lands upright, level
##     with the pitchfork.
##   - The spin: the wheel spins and slows until the victim's slice stops under the pitchfork.
##   - Isolating: everything else fades, and the victim's slice and the pitchfork glide to the
##     centre, a little larger.
##   - A kill: after a beat the pitchfork stabs in, the wheel shakes, the screen flashes red,
##     and the portrait is torn apart like paper, jagged and red at the tear, its strips flung
##     away (PaperTear, Michael, Dec 19-20; it was a red X).
##   - The player's ward held: the wheel lands on the warded door; the pitchfork bumps it,
##     bounces off and tumbles off screen.
##   - Any other night without a kill (`collapse`): the wheel lands on no one. As it slows to
##     half its top speed the pitchfork goes limp and falls away, and the wheel keeps turning,
##     slower and slower to a lazy idle, until the player moves on. A bounce off a face would
##     point at whoever a Warden saved, which the player mustn't learn from a save that isn't
##     theirs (Michael, Dec 21; playtest 73956).
##   - Reduced motion: no spin and no shake. The slice and pitchfork fade in at the centre,
##     then the tears appear and the strips fade (or the pitchfork fades away). A collapse
##     shows the still wheel, and the pitchfork fades.
## Every frame is a pure function of one clock (`t`), so a skip, a test or a capture can
## jump to any moment. Herald places it and owns the flow around it; it shakes only its own
## stage, and `struck` is the hook for a sound or a wider shake.
## Presentation only. Cost: ~3 small Controls a person drawn with draw_* calls, one circle
## shader a portrait; nothing per frame beyond transforms and a redraw of the frame.
extends Control

const PortraitFx = preload("res://ui/portrait_fx.gd")
const PaperTear = preload("res://ui/fx/paper_tear.gd")
const PITCHFORK = "res://assets/art/decor/pitchfork.png"
const UITheme = preload("res://ui/theme.gd")

## The wheel has stopped on its slice.
signal landed
## The pitchfork has struck (the stab, or the harmless bump).
signal struck
## The whole beat is over; the final picture holds.
signal finished

const RIM = Color(0.33, 0.21, 0.12)        # dark walnut (Michael, Dec 20: the red rim fought the pitchfork)
const GOLD = Color(0.82, 0.59, 0.24)
const BLOOD = Color(0.80, 0.07, 0.06)

## The wheel's radius as a share of the smaller side of the rect.
const RADIUS = 0.38
## How far the wheel sits left of centre, so the pitchfork's shaft fits on the right.
const SHIFT = 0.07
## Where a portrait sits along its slice, as a share of the radius.
const PORTRAIT_AT = 0.6
## How much larger the isolated slice grows.
const FOCUS_SCALE = 1.5
const TURNS = 3
## The collapse (Michael, Dec 21): the wheel starts at the kill spin's top speed, slows toward a
## lazy idle, and the pitchfork gives out as it passes half its top speed.
const COLLAPSE_IDLE = 0.9       # radians a second the wheel keeps turning at, at last
const COLLAPSE_EASE = 0.7       # how quickly it slows (per second)
const COLLAPSE_FALL = 1.0       # seconds the pitchfork takes to sag and fall away
## On the strike the victim's face pops forward to this size before it tears, so the rips
## read (the isolated face alone is only a few dozen pixels across).
const TEAR_POP = 2.2
## The torn face as a picture: about its size on a 4K screen (Michael, Dec 24: it looked low-res).
const DISC_PX = 576

var reduced_motion: bool = false
var playing: bool = false
var t: float = 0.0
var kill: bool = true
var collapse: bool = false   # no landing: the pitchfork gives out and the wheel spins on (see above)
var people: Array = []
var victim_index: int = 0
## The wheel's turn when the spin starts (NAN: a turn of its own choosing).
var start_angle: float = NAN

var stage: Control
var frame: Control
var slices: Array = []
var pitchfork: Control    # the pointer (Michael's pitchfork, Dec 20)
var tear: Control         # the victim's portrait torn apart (PaperTear), built on a kill
var flash: ColorRect

var _plan: Dictionary = {}
var _emitted: Dictionary = {}
var _geo: Dictionary = {}


func _init() -> void:
	clip_contents = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage = Control.new()
	stage.name = "Stage"
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)
	frame = WheelFrame.new()
	frame.name = "Frame"
	pitchfork = Pitchfork.new()
	pitchfork.name = "Pitchfork"
	flash = ColorRect.new()
	flash.name = "Flash"
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.color = Color(BLOOD, 0.0)
	flash.top_level = true   # the flash covers the whole screen, not just the wheel's rect


## Plays the night's beat. `step`: `people` (an array of {id, name, color, portrait, large}, the
## living in wheel order; portrait and color are optional, and so is large, a bigger portrait of
## the victim for the tear), `victim` (an id) and `kill`
## (false for the no-kill fakeout, which lands on `victim` harmlessly). Optional
## `start_angle`: the wheel's turn when the spin begins, so a second kill in one night can
## pick up where the first stopped (pass the first's `end_angle()`).
func play(step: Dictionary) -> void:
	people = step.get("people", [])
	kill = bool(step.get("kill", true))
	collapse = not kill and bool(step.get("collapse", false))
	start_angle = float(step.get("start_angle", NAN))
	victim_index = maxi(0, people.map(func(p): return str(p.get("id", ""))).find(str(step.get("victim", ""))))
	_build()
	_plan = _make_plan()
	_emitted = {}
	t = 0.0
	playing = true
	_apply()


func landed_at() -> float:
	return _plan.get("landed", 0.0)

func struck_at() -> float:
	return _plan.get("strike", 0.0)

func ends_at() -> float:
	return _plan.get("end", 0.0)


## Jumps to the end: the final picture, and any signals not yet sent, once each and in order.
func skip_to_end() -> void:
	if _plan.is_empty():
		return
	t = maxf(t, _plan.end)
	_apply()
	# Stopped before the signals go out: a `finished` handler may start the next one (Codex).
	# A collapse's wheel keeps turning past its end all the same (see advance()).
	playing = false
	_emit_due()


func advance(delta: float) -> void:
	if collapse and not _plan.is_empty():
		# The wheel never stops. Its beat ends as usual (`playing` goes false and `finished` goes
		# out, so the overlay moves on to the line below), but it keeps turning until the player
		# moves on and the overlay clears it.
		t += delta
		_apply()
		if playing and t >= _plan.end:
			playing = false
		_emit_due()
		return
	if not playing:
		return
	t = minf(t + delta, _plan.end)
	_apply()
	if t >= _plan.end:
		playing = false
	_emit_due()


func _process(delta: float) -> void:
	advance(delta)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and not _plan.is_empty():
		_layout()
		_apply()


func _emit_due() -> void:
	var plan: Dictionary = _plan
	for k in ["landed", "strike", "end"]:
		if _plan.has(k) and t >= _plan[k] and not _emitted.has(k):   # a collapse never lands
			_emitted[k] = true
			match k:
				"landed": landed.emit()
				"strike": struck.emit()
				"end": finished.emit()
			if not is_same(plan, _plan):
				return   # a handler started the next one; its signals are its own


# --- Building ---------------------------------------------------------------------------

func _build() -> void:
	for c in stage.get_children():
		stage.remove_child(c)
		if not c in [frame, pitchfork, flash]:
			c.queue_free()
	slices = []
	var n: int = maxi(1, people.size())
	for i in range(people.size()):
		var p: Dictionary = people[i]
		var s = Slice.new()
		s.name = "Slice_" + str(p.get("id", i))
		s.color = p.get("color", Color(0.85, 0.85, 0.85))
		s.half = PI / n
		var face = TextureRect.new()
		face.name = "Face"
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tex = p.get("portrait", null)
		if tex == null:
			tex = UITheme.tex("art/portraits/" + str(p.get("id", "")), 0.25)
		face.texture = PortraitFx.square(tex)
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_SCALE
		face.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS   # small and turning: no shimmer
		face.material = PortraitFx.material(true)
		PortraitFx.set_ring(face, true, GOLD)
		s.add_child(face)
		s.face = face
		stage.add_child(s)
		slices.append(s)
	stage.add_child(frame)
	# The victim's slice draws above the frame, so it can leave the wheel cleanly.
	if not slices.is_empty() and not collapse:   # a collapse has no victim to lift
		stage.move_child(slices[victim_index], -1)
	stage.add_child(pitchfork)
	tear = null
	if kill and not slices.is_empty():
		tear = PaperTear.new()
		tear.name = "Tear"
		tear.mode = "demon"
		tear.reduced_motion = reduced_motion
		# Each person tears their own way, the same way every time (presentation only).
		tear.tear_seed = hash(str(people[victim_index].get("id", ""))) & 0x7fffffff
		stage.add_child(tear)
	stage.add_child(flash)
	frame.count = n
	_layout()


func _layout() -> void:
	var d: float = minf(size.x, size.y)
	var r: float = d * RADIUS
	_geo = {"d": d, "r": r, "centre": size / 2.0 - Vector2(d * SHIFT, 0.0), "mid": size / 2.0}
	stage.size = size
	if is_inside_tree():
		flash.position = Vector2.ZERO
		flash.size = get_viewport_rect().size
	frame.radius = r
	frame.queue_redraw()
	var n: int = maxi(1, people.size())
	var pr: float = minf(r * PORTRAIT_AT * sin(PI / n) * 0.86, r * 0.24)
	_geo["pr"] = pr
	for s in slices:
		s.radius = r
		s.face.size = Vector2.ONE * pr * 2.0
		s.face.pivot_offset = s.face.size / 2.0
		s.face.position = Vector2(r * PORTRAIT_AT, 0.0) - s.face.size / 2.0
		s.queue_redraw()
	pitchfork.length = r * 0.56
	pitchfork.queue_redraw()
	if tear != null:
		# The torn piece is the victim's face as the wheel draws it: their colour behind the
		# portrait, cut to the circle, with its gold ring.
		tear.size = Vector2.ONE * pr * 2.0 * FOCUS_SCALE
		tear.fall_px = d * 0.5 / TEAR_POP   # strips fly the width of the stage (in the popped face's scale)
		if tear.texture == null:
			var v = slices[victim_index]
			var large = people[victim_index].get("large", null)
			tear.texture = _face_disc(PortraitFx.square(large) if large != null else v.face.texture, v.color.lerp(RIM, 0.18), DISC_PX)
		tear.build()


## The victim's face as one picture, for the tear: their colour, the portrait over it, cut
## to the circle with its gold ring, as PortraitFx draws it on the wheel. Made once a kill.
static func _face_disc(face: Texture2D, fill: Color, side: int) -> Texture2D:
	var img := Image.create(side, side, false, Image.FORMAT_RGBA8)
	img.fill(fill)
	if face != null:
		var src: Image = face.get_image()
		if src.is_compressed():
			src.decompress()
		src.convert(Image.FORMAT_RGBA8)
		src.clear_mipmaps()
		src.resize(side, side, Image.INTERPOLATE_LANCZOS)
		img.blend_rect(src, Rect2i(0, 0, side, side), Vector2i.ZERO)
	# Only the ring's own pixels are worked out one by one; outside it is cleared a row at a time.
	for y in range(side):
		var dy: float = (y + 0.5) / side - 0.5
		var reach: int = ceili(sqrt(maxf(0.25 - dy * dy, 0.0)) * side) + 1
		var clear_w: int = maxi(0, side / 2 - reach)
		img.fill_rect(Rect2i(0, y, clear_w, 1), Color(0, 0, 0, 0))
		img.fill_rect(Rect2i(side - clear_w, y, clear_w, 1), Color(0, 0, 0, 0))
		var plain: int = int(sqrt(maxf(0.43 * 0.43 - dy * dy, 0.0)) * side) - 1   # half the untouched middle
		var x: int = clear_w - 1
		while x < side - clear_w - 1:
			x += 1
			if plain > 0 and x == side / 2 - plain:
				x = side / 2 + plain
			var d: float = Vector2((x + 0.5) / side - 0.5, dy).length()
			var c: Color = img.get_pixel(x, y)
			var band: float = smoothstep(0.43, 0.445, d) * (1.0 - smoothstep(0.485, 0.5, d))
			c = c.lerp(GOLD, band)
			c.a *= 1.0 - smoothstep(0.48, 0.5, d)
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


# --- The timeline -----------------------------------------------------------------------

func _make_plan() -> Dictionary:
	var torn: float = tear.ends_at() if tear != null else 0.0
	var falls: float = tear.collapse_at() if tear != null else 0.0
	if collapse:
		if reduced_motion:
			return {"appear": [0.0, 0.4], "strike": 0.8, "fall": [0.8, 1.2], "end": 1.4}
		var gone: float = 0.3 + collapse_after()
		# `spin` is where the ratchet clicks while it slows; the wheel turns on past it.
		return {"appear": [0.0, 0.3], "spin": [0.3, gone + 0.9], "strike": gone,
			"fall": [gone, gone + COLLAPSE_FALL], "end": gone + COLLAPSE_FALL + 0.2}
	if reduced_motion:
		var rp = {"appear": [0.0, 0.4], "landed": 0.4, "strike": 1.1, "end": 2.0}
		if kill:
			rp["tear"] = [1.1, 1.1 + torn]
			rp["fade"] = [1.1 + falls, 1.1 + falls + 0.4]
			rp["end"] = 1.1 + torn
		return rp
	var p = {"appear": [0.0, 0.3], "spin": [0.3, 2.5], "landed": 2.5, "isolate": [2.75, 3.3],
		"windup": [3.55, 3.8]}
	if kill:
		p["stab"] = [3.8, 3.92]
		p["strike"] = 3.92
		p["tear"] = [3.92, 3.92 + torn]
		p["retract"] = [4.07, 4.37]                    # the pitchfork pulls out as the tears run
		p["pop"] = [3.92, 4.1]                          # the face pops forward off its slice
		p["fade"] = [3.92 + falls, 3.92 + falls + 0.3]  # the pitchfork goes as the strips fly
		p["shake"] = [3.92, 4.3]
		p["end"] = 3.92 + torn
	else:
		p["bump"] = [3.8, 4.08]
		p["strike"] = 4.08
		p["bounce"] = [4.08, 4.3]
		p["fall"] = [4.3, 5.1]
		p["end"] = 5.3
	return p


static func _u(t: float, span: Array) -> float:
	return clampf((t - span[0]) / maxf(span[1] - span[0], 0.0001), 0.0, 1.0)

static func _smooth(u: float) -> float:
	return u * u * (3.0 - 2.0 * u)


## The kill spin's top speed (radians a second), at its start: the collapse starts there too.
func top_speed() -> float:
	var n: int = maxi(1, people.size())
	return 4.0 * (TAU * TURNS + TAU / n * 0.5 + 0.7) / 2.2

## Seconds into a collapse's spin until it has slowed to half its top speed.
func collapse_after() -> float:
	var w0: float = top_speed()
	return log((w0 - COLLAPSE_IDLE) / (0.5 * w0 - COLLAPSE_IDLE)) / COLLAPSE_EASE

## The wheel's turn speed at time `tt` (radians a second), for a collapse.
func collapse_speed(tt: float) -> float:
	var dt: float = maxf(0.0, tt - 0.3)
	return COLLAPSE_IDLE + (top_speed() - COLLAPSE_IDLE) * exp(-COLLAPSE_EASE * dt)

## The wheel's rotation at time `tt`: several turns, slowing to a stop with the victim's
## slice (its middle) under the pitchfork, on the right. A collapse slows toward its idle and
## never stops.
func wheel_rotation(tt: float) -> float:
	if collapse:
		var base: float = 0.0 if is_nan(start_angle) else start_angle
		if reduced_motion:
			return base
		var dt: float = maxf(0.0, tt - 0.3)
		var w0: float = top_speed()
		return base - (COLLAPSE_IDLE * dt + (w0 - COLLAPSE_IDLE) / COLLAPSE_EASE * (1.0 - exp(-COLLAPSE_EASE * dt)))
	var n: int = maxi(1, people.size())
	var step: float = TAU / n
	var rest: float = -victim_index * step
	if reduced_motion or not _plan.has("spin"):
		return rest
	var u: float = _u(tt, _plan.spin)
	var e: float = 1.0 - pow(1.0 - u, 4.0)
	var total: float = TAU * TURNS + step * 0.5 + 0.7
	if not is_nan(start_angle):
		total = TAU * TURNS + fposmod(rest - start_angle, TAU)
	return rest - (1.0 - e) * total


## The wheel's turn once it has stopped: pass it as the next spin's `start_angle`.
func end_angle() -> float:
	if collapse:
		return fposmod(wheel_rotation(t), TAU)
	var n: int = maxi(1, people.size())
	return fposmod(-victim_index * TAU / n, TAU)


func _apply() -> void:
	if _plan.is_empty():
		return
	var r: float = _geo.r
	var c: Vector2 = _geo.centre
	var mid: Vector2 = _geo.mid
	var pr: float = _geo.pr
	var rot: float = wheel_rotation(t)
	var n: int = maxi(1, people.size())
	var step: float = TAU / n
	var appear: float = _smooth(_u(t, _plan.appear))
	if collapse:
		_apply_collapse(c, r, rot, step, appear)
		return
	var iso: float = 1.0 if reduced_motion else _smooth(_u(t, _plan.isolate))

	# The wheel and the other slices.
	frame.position = c
	frame.rotation = rot
	frame.scale = Vector2.ONE * lerpf(0.92, 1.0, appear)
	frame.modulate.a = 0.0 if reduced_motion else appear * (1.0 - iso)
	for i in range(slices.size()):
		var s = slices[i]
		if i == victim_index:
			continue
		s.position = c
		s.rotation = rot + i * step
		s.scale = frame.scale
		s.modulate.a = frame.modulate.a

	# The victim's slice: on the wheel, then gliding to the middle, upright, larger.
	var v = slices[victim_index] if not slices.is_empty() else null
	var focus_scale: float = lerpf(1.0, FOCUS_SCALE, iso)
	var on_wheel_pos: Vector2 = c
	var focus_pos: Vector2 = mid - Vector2(r * PORTRAIT_AT * FOCUS_SCALE, 0.0)
	if v != null:
		v.position = on_wheel_pos.lerp(focus_pos, iso)
		v.rotation = (rot + victim_index * step) * (1.0 - iso)
		v.scale = Vector2.ONE * focus_scale * (frame.scale.x if iso < 1.0 else 1.0)
		v.modulate.a = appear
	# Where the portrait's centre is, on screen, and its radius there.
	var face_c: Vector2 = (v.position + Vector2(r * PORTRAIT_AT, 0.0).rotated(v.rotation) * v.scale.x) if v != null else mid
	var face_r: float = pr * (v.scale.x if v != null else 1.0)

	# The pitchfork: resting on the rim, pointing in, then following the slice.
	var rest_tip: Vector2 = v.position + Vector2(r * 0.93, 0.0) * v.scale.x if v != null else c + Vector2(r * 0.93, 0)
	if reduced_motion:
		rest_tip = face_c + Vector2(face_r * 1.25, 0.0)
	var tip: Vector2 = rest_tip
	var d_rot: float = 0.0
	var d_alpha: float = appear
	var d_scale: float = v.scale.x if v != null else 1.0
	if not reduced_motion:
		var wind: float = _smooth(_u(t, _plan.windup))
		tip += Vector2(r * 0.08 * wind, 0.0)
		if kill:
			var stab: float = _u(t, _plan.stab)
			var into: Vector2 = face_c + Vector2(face_r * 0.15, 0.0)
			tip = tip.lerp(into, stab * stab)
			tip = tip.lerp(rest_tip, _smooth(_u(t, _plan.retract)))
			d_alpha *= 1.0 - _u(t, _plan.fade)
		else:
			var bump: float = _smooth(_u(t, _plan.bump))
			var touch: Vector2 = face_c + Vector2(face_r * 1.02, 0.0)
			tip = tip.lerp(touch, bump)
			var b: float = _u(t, _plan.bounce)
			if b > 0.0:
				var back: Vector2 = touch + Vector2(r * 0.42 * _smooth(b), -r * 0.32 * sin(PI * 0.5 * b))
				tip = back
				d_rot = -0.9 * b
			var f: float = t - _plan.fall[0]
			if f > 0.0:
				var start: Vector2 = touch + Vector2(r * 0.42, -r * 0.32)
				var vel: Vector2 = Vector2(r * 0.55, -r * 0.5)
				var grav: float = r * 5.0
				tip = start + vel * f + Vector2(0.0, 0.5 * grav * f * f)
				d_rot = -0.9 - 7.0 * f
	else:
		if not kill:
			d_alpha *= 1.0 - _smooth(_u(t, [_plan.strike, _plan.strike + 0.4]))
		else:
			d_alpha *= 1.0 - _u(t, _plan.fade)
	pitchfork.position = tip
	pitchfork.rotation = d_rot
	pitchfork.scale = Vector2.ONE * d_scale
	pitchfork.modulate.a = d_alpha
	pitchfork.visible = d_alpha > 0.001

	# The portrait's own jolt when the pitchfork bumps it.
	if v != null and not reduced_motion and not kill:
		var jolt: float = _u(t, [_plan.strike, _plan.strike + 0.2])
		if jolt > 0.0 and jolt < 1.0:
			v.position += Vector2(-r * 0.05 * sin(PI * jolt), 0.0)

	# The tear, the flash and the shake. From the strike the victim's face is the torn
	# paper; their slice fades as the strips fly.
	if kill:
		var torn_now: bool = t >= _plan.strike
		var pop: float = 1.0 if reduced_motion else _smooth(_u(t, _plan.pop))
		if v != null:
			v.face.visible = not torn_now
			if torn_now:
				v.modulate.a = appear * (1.0 - pop)   # the slice falls away as the face lifts off it
		if tear != null:
			tear.visible = torn_now
			tear.position = face_c - tear.size / 2.0
			tear.pivot_offset = tear.size / 2.0
			tear.scale = Vector2.ONE * lerpf(1.0, TEAR_POP, pop)
			tear.set_t(maxf(0.0, t - _plan.strike))
		var fl: float = _u(t, [_plan.strike, _plan.strike + (0.3 if reduced_motion else 0.35)])
		flash.color.a = (0.18 if reduced_motion else 0.45) * (1.0 - fl) if t >= _plan.strike else 0.0
	else:
		flash.color.a = 0.0
	var shake: Vector2 = Vector2.ZERO
	if kill and not reduced_motion:
		var sh: float = _u(t, _plan.shake)
		if sh > 0.0 and sh < 1.0:
			var amp: float = _geo.d * 0.022 * (1.0 - sh)
			shake = Vector2(sin(t * 97.0), cos(t * 83.0)) * amp
	stage.position = shake


## A collapse: the whole wheel turning, no slice isolated, and the pitchfork at the rim going limp
## as the wheel passes half speed: it sags tines-down, slips off the rim and fades as it falls.
## With reduced motion the wheel stands still and the pitchfork just fades.
func _apply_collapse(c: Vector2, r: float, rot: float, step: float, appear: float) -> void:
	var sc: float = lerpf(0.92, 1.0, appear)
	frame.position = c
	frame.rotation = rot
	frame.scale = Vector2.ONE * sc
	frame.modulate.a = appear
	for i in range(slices.size()):
		var s = slices[i]
		s.position = c
		s.rotation = rot + i * step
		s.scale = frame.scale
		s.modulate.a = appear
		s.face.visible = true
	var rest_tip: Vector2 = c + Vector2(r * 0.93, 0.0) * sc
	var tip: Vector2 = rest_tip
	var d_rot: float = 0.0
	var d_alpha: float = appear
	var f: float = _u(t, _plan.fall)
	if reduced_motion:
		d_alpha *= 1.0 - _smooth(f)
	elif f > 0.0:
		# Limp: it droops from near the end of its handle, as if the hand holding it went slack, so
		# the tines swing down, away from the wheel; then it drops and fades before it's gone far.
		var grip: Vector2 = rest_tip + Vector2((pitchfork as Pitchfork).length * sc * 0.85, 0.0)
		var sag: float = clampf(f / 0.5, 0.0, 1.0)
		sag = sag * sag * (3.0 - 2.0 * sag)
		d_rot = -1.2 * sag
		tip = grip + (rest_tip - grip).rotated(d_rot)
		var drop: float = maxf(0.0, f - 0.4) / 0.6
		tip += Vector2(r * 0.04 * drop, r * 0.6 * drop * drop)
		d_alpha *= 1.0 - _smooth(clampf((f - 0.55) / 0.45, 0.0, 1.0))
	pitchfork.position = tip
	pitchfork.rotation = d_rot
	pitchfork.scale = Vector2.ONE * sc
	pitchfork.modulate.a = d_alpha
	pitchfork.visible = d_alpha > 0.001
	flash.color.a = 0.0
	stage.position = Vector2.ZERO
	if tear != null:
		tear.visible = false


## The current isolated portrait's centre on screen (for Herald's captions).
func focus_centre() -> Vector2:
	if slices.is_empty():
		return size / 2.0
	var v = slices[victim_index]
	return stage.position + v.position + Vector2(_geo.r * PORTRAIT_AT, 0.0).rotated(v.rotation) * v.scale.x


# --- The pieces -------------------------------------------------------------------------

## One person's slice: a wedge in their colour (drawn about the wheel's centre, pointing
## right), with their portrait part-way out.
class Slice extends Control:
	var color: Color = Color.WHITE
	var half: float = 0.3
	var radius: float = 100.0
	var face: TextureRect

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r_in: float = radius * 0.9
		var r_hub: float = radius * 0.17
		var pts = PackedVector2Array()
		var steps: int = 18
		for k in range(steps + 1):
			var a: float = -half + 2.0 * half * k / steps
			pts.append(Vector2(cos(a), sin(a)) * r_in)
		for k in range(steps, -1, -1):
			var a: float = -half + 2.0 * half * k / steps
			pts.append(Vector2(cos(a), sin(a)) * r_hub)
		var fill: Color = color.lerp(Color(0.33, 0.21, 0.12), 0.18)   # toward the walnut rim
		draw_colored_polygon(pts, fill)
		# A soft darker band at the outer edge, so each slice has some depth.
		var band = PackedVector2Array()
		for k in range(steps + 1):
			var a: float = -half + 2.0 * half * k / steps
			band.append(Vector2(cos(a), sin(a)) * r_in)
		for k in range(steps, -1, -1):
			var a: float = -half + 2.0 * half * k / steps
			band.append(Vector2(cos(a), sin(a)) * r_in * 0.9)
		draw_colored_polygon(band, Color(fill.darkened(0.25), 0.9))
		pts.append(pts[0])
		draw_polyline(pts, Color(0.05, 0.08, 0.12, 0.85), 2.0, true)


## The wheel's rim, spokes and hub, drawn about its centre.
class WheelFrame extends Control:
	var radius: float = 100.0
	var count: int = 10

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r: float = radius
		var rim_w: float = r * 0.1
		var gold := Color(0.82, 0.59, 0.24)
		var rim := Color(0.33, 0.21, 0.12)   # dark walnut (Michael, Dec 20)
		var ink := Color(0.05, 0.08, 0.12)
		# A shadow, offset down and right whatever the wheel's turn.
		var off: Vector2 = Vector2(r * 0.025, r * 0.04).rotated(-rotation)
		draw_arc(off, r - rim_w / 2.0, 0.0, TAU, 96, Color(0, 0, 0, 0.35), rim_w * 1.3, true)
		draw_arc(Vector2.ZERO, r - rim_w / 2.0, 0.0, TAU, 96, rim, rim_w, true)
		draw_arc(Vector2.ZERO, r, 0.0, TAU, 96, gold, maxf(2.0, r * 0.012), true)
		draw_arc(Vector2.ZERO, r - rim_w, 0.0, TAU, 96, gold, maxf(2.0, r * 0.012), true)
		var step: float = TAU / maxi(1, count)
		for k in range(count):
			var a: float = step * (k + 0.5)
			var dir := Vector2(cos(a), sin(a))
			draw_line(dir * r * 0.17, dir * (r - rim_w), ink, maxf(3.0, r * 0.022), true)
			draw_line(dir * r * 0.17, dir * (r - rim_w), gold, maxf(1.5, r * 0.009), true)
			draw_circle(dir * (r - rim_w / 2.0), r * 0.022, gold)
			draw_circle(dir * (r - rim_w / 2.0), r * 0.011, rim.darkened(0.4))
		# The hub.
		draw_circle(Vector2.ZERO, r * 0.17, ink)
		draw_circle(Vector2.ZERO, r * 0.15, rim)
		draw_arc(Vector2.ZERO, r * 0.15, 0.0, TAU, 48, gold, maxf(2.0, r * 0.014), true)
		draw_circle(Vector2.ZERO, r * 0.06, gold)
		draw_circle(Vector2.ZERO, r * 0.03, rim.darkened(0.3))


## The pitchfork (Michael's art, Dec 20), its middle prong's tip at the origin, pointing
## left (into the wheel), with a soft shadow. `length` is tip to butt.
class Pitchfork extends Control:
	var length: float = 60.0
	## Held here: a texture only _draw knows of is freed before the frame shows, and draws as a white box (Bailiff on #1494).
	var art: Texture2D = load(PITCHFORK) if ResourceLoader.exists(PITCHFORK) else null
	const TIP_Y = 0.513   # the middle prong's tip, as a share of the art's height from the top

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var tex: Texture2D = art
		var L: float = length
		if tex == null:   # a build without the art: a plain fork, its middle tip at the origin
			var wood := Color(0.45, 0.31, 0.17)
			var iron := Color(0.62, 0.62, 0.66)
			draw_line(Vector2(L * 0.3, 0.0), Vector2(L, 0.0), wood, L * 0.04, true)
			draw_line(Vector2(L * 0.28, -L * 0.1), Vector2(L * 0.28, L * 0.1), iron, L * 0.035, true)
			for y in [-0.1, 0.0, 0.1]:
				draw_line(Vector2(L * (0.0 if y == 0.0 else 0.03), L * y), Vector2(L * 0.29, L * y), iron, L * 0.03, true)
			return
		var h: float = L * tex.get_height() / tex.get_width()
		var r := Rect2(Vector2(0.0, -h * TIP_Y), Vector2(L, h))
		draw_texture_rect(tex, Rect2(r.position + Vector2(L * 0.02, L * 0.035), r.size), false, Color(0, 0, 0, 0.3))
		draw_texture_rect(tex, r, false)
