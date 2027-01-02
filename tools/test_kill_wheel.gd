## The night kill wheel (ui/fx/kill_wheel.gd) and the execution mark (ui/fx/execution_mark.gd),
## Limner Nov 22, from Michael's brief:
##   - the wheel stops with the victim's slice under the pitchfork, whatever the town's size;
##   - `landed`, `struck` and `finished` come once each, in order; skip_to_end() sends any
##     not yet sent, once;
##   - a kill tears the victim's portrait apart (Michael, Dec 20; it was a red X): the face
##     gives way to the torn paper, whose strips leave the stage, with no flash or shake left
##     over; the fakeout tears nothing and leaves the pitchfork gone off screen;
##   - a collapse (a quiet night that isn't the player's ward) lands on no one: the pitchfork
##     gives out at half speed and the wheel turns on (Michael, Dec 21);
##   - in the overlay, both scenes use the full-size portraits (Michael, Dec 24);
##   - the isolated portrait moves without jumps;
##   - reduced motion shows no wheel, no spin and no shake, and is quicker;
##   - the execution mark greys the portrait and tears it in three clean tears, hiding the
##     portrait (the torn copy takes its place) and showing it again if it's replaced.
## Headless: checks the timeline and the nodes, not pixels (tools/kill_wheel_capture.gd
## records the look).
##   godot --headless --path . --script res://tools/test_kill_wheel.gd
extends SceneTree

const KillWheel = preload("res://ui/fx/kill_wheel.gd")
const ExecutionMark = preload("res://ui/fx/execution_mark.gd")
const PortraitFx = preload("res://ui/portrait_fx.gd")
const PaperTear = preload("res://ui/fx/paper_tear.gd")
const PacingOverlay = preload("res://ui/pacing/pacing_overlay.gd")

const TOWN = ["agnes", "bart", "constance", "dorian", "edda", "fenwick", "greta", "kiran", "lian", "odette"]

var _checks: int = 0
var _fails: int = 0


func _check(ok: bool, label: String) -> void:
	_checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		_fails += 1
		push_error("FAIL: " + label)


func _initialize() -> void:
	call_deferred("_run")


func _people(n: int) -> Array:
	var out: Array = []
	for i in range(n):
		out.append({"id": TOWN[i], "name": TOWN[i].capitalize(), "color": Color(0.5 + 0.05 * i, 0.4, 0.6)})
	return out


## Plays to the end in 1/30 s ticks; returns when each signal fired.
func _run_step(w, step: Dictionary) -> Dictionary:
	var got = {"landed": [], "struck": [], "finished": []}
	var on_l = func(): got.landed.append(w.t)
	var on_s = func(): got.struck.append(w.t)
	var on_f = func(): got.finished.append(w.t)
	w.landed.connect(on_l)
	w.struck.connect(on_s)
	w.finished.connect(on_f)
	w.play(step)
	var guard = 0
	while w.playing and guard < 600:
		w.advance(1.0 / 30.0)
		guard += 1
	w.landed.disconnect(on_l)
	w.struck.disconnect(on_s)
	w.finished.disconnect(on_f)
	return got


static func _wrap(a: float) -> float:
	return fposmod(a + PI, TAU) - PI


func _run() -> void:
	var w = KillWheel.new()
	w.size = Vector2(900, 900)
	root.add_child(w)
	await process_frame
	w.set_process(false)

	# In the game's own overlay both death scenes show the full-size art, not the small portraits
	# stretched (Michael, Dec 24: "noticeably low-res").
	var host = Control.new()
	host.size = Vector2(1920, 1080)
	root.add_child(host)
	var o = PacingOverlay.open(host, null, [{"type": "beat", "secs": 99.0}])
	o.set_process(false)
	var sharp = true
	for id in TOWN:
		o._show_portrait(id)
		sharp = sharp and o._centre.texture.get_height() >= 850
	_check(sharp, "a hanging shows each person's portrait at full size")
	o._wheel({"people": _people(10), "victim": "greta", "kill": true})
	_check(o._busy.tear.texture.get_width() == KillWheel.DISC_PX and o._busy.people.filter(func(p): return p.has("large")).size() == 1
		and o._busy.people[o._busy.victim_index].large.get_height() >= 850, "a demon's kill tears a face cut from the full-size portrait, loaded for the victim alone")
	host.queue_free()

	# A kill.
	var got = _run_step(w, {"people": _people(10), "victim": "greta", "kill": true})
	_check(got.landed.size() == 1 and got.struck.size() == 1 and got.finished.size() == 1, "landed, struck and finished each fire once")
	_check(got.landed[0] < got.struck[0] and got.struck[0] <= got.finished[0], "in order: landed, struck, finished")
	_check(w.ends_at() >= 6.0 and w.ends_at() <= 8.5, "a kill takes about 7.7 s, with its tears starting slow (Michael, Jan 1) (%.2f s)" % w.ends_at())
	_check(w.landed_at() >= 2.0, "the spin comes first: it lands at %.2f s" % w.landed_at())
	_check(w.tear != null and w.tear.visible and w.tear.mode == "demon" and not w.slices[w.victim_index].face.visible, "a kill tears the victim's face: the torn paper takes its place")
	var stage_rect := Rect2(w.global_position, w.size)
	_check(w.tear._pieces.size() >= 7 and w.tear._pieces.all(func(p): return not stage_rect.grow(-4.0).has_point(p.node.global_position)), "and its strips have all flown off the stage")
	_check(w.slices[w.victim_index].modulate.a < 0.01 and not w.pitchfork.visible, "the slice and the pitchfork have gone too")
	_check(is_zero_approx(w.flash.color.a) and w.stage.position == Vector2.ZERO, "no flash or shake left over")
	_check(w.frame.modulate.a < 0.01, "the wheel has gone")
	var others_gone = true
	for i in range(w.slices.size()):
		if i != w.victim_index and w.slices[i].modulate.a > 0.01:
			others_gone = false
	_check(others_gone, "only the victim's slice is left")
	_check(w.slices[w.victim_index].name == "Slice_greta", "the slice left is the victim's")
	_check(w.slices.all(func(s): return s.face.rotation == 0.0), "the portraits turn with the wheel, not counter to it (Michael)")
	_check(is_zero_approx(w.slices[w.victim_index].rotation), "and the victim's ends upright")
	_check(w.focus_centre().distance_to(w.size / 2.0) < 2.0, "the victim ends in the middle")

	# The wheel stops with the victim under the pitchfork, for any town size and victim.
	var worst = 0.0
	for n in [3, 7, 10]:
		for vi in range(n):
			w.play({"people": _people(n), "victim": TOWN[vi], "kill": true})
			var a = _wrap(w.wheel_rotation(w.landed_at()) + vi * TAU / n)
			worst = maxf(worst, absf(a))
	_check(worst < 0.001, "the victim's slice stops under the pitchfork (worst %.4f rad, 3, 7 and 10 people)" % worst)
	w.play({"people": _people(10), "victim": "edda", "kill": true})
	_check(absf(w.wheel_rotation(0.3) - w.wheel_rotation(w.landed_at())) > TAU * 2.0, "it turns more than twice before stopping")
	# A second kill picks up where the first stopped (Herald's ask).
	var first_end: float = w.end_angle()
	w.play({"people": _people(9), "victim": "bart", "kill": true, "start_angle": first_end})
	_check(absf(_wrap(w.wheel_rotation(0.0) - first_end)) < 0.001, "a second spin starts where the first stopped")
	_check(absf(_wrap(w.wheel_rotation(w.landed_at()) + 1 * TAU / 9)) < 0.001 and absf(w.wheel_rotation(0.3) - w.wheel_rotation(w.landed_at())) > TAU * 2.0,
		"and still turns more than twice and lands on its victim")

	# The isolated portrait moves without jumps.
	w.play({"people": _people(10), "victim": "kiran", "kill": false})
	var prev = null
	var jump = 0.0
	var at = 0.0
	w.t = w.landed_at()
	while w.t < w.ends_at():
		w._apply()
		var c = w.focus_centre()
		if prev != null and c.distance_to(prev) > jump:
			jump = c.distance_to(prev)
			at = w.t
		prev = c
		w.t += 0.01
	_check(jump < 20.0, "after landing, the victim's portrait never jumps (biggest step %.1f px at %.2f s)" % [jump, at])

	# The fakeout.
	got = _run_step(w, {"people": _people(10), "victim": "kiran", "kill": false})
	_check(got.landed.size() == 1 and got.struck.size() == 1 and got.finished.size() == 1, "no kill: each signal fires once")
	_check(w.tear == null and w.slices[w.victim_index].face.visible, "no kill tears nothing")
	_check(is_zero_approx(w.flash.color.a), "no kill doesn't flash")
	_check(w.pitchfork.position.y > w.size.y, "the pitchfork has tumbled off screen")
	_check(w.focus_centre().distance_to(w.size / 2.0) < 2.0, "the harmless pick is left in the middle")

	# The collapse: a quiet night that isn't the player's ward (Michael, Dec 21; playtest 73956).
	# The wheel lands on no one; the pitchfork gives out as it passes half its top speed; the
	# wheel keeps turning after its beat ends, slower, never stopping.
	got = _run_step(w, {"people": _people(10), "victim": "", "kill": false, "collapse": true})
	_check(got.landed.is_empty() and got.struck.size() == 1 and got.finished.size() == 1, "collapse: it never lands; the give-out and the end each fire once")
	var gone_at: float = w.struck_at()
	var half: float = w.collapse_speed(gone_at) / w.top_speed()
	_check(absf(half - 0.5) < 0.01, "the pitchfork gives out at half the wheel's top speed (%.2f)" % half)
	_check(gone_at > 1.0 and gone_at < 2.5, "about a second into the spin (%.2f s)" % gone_at)
	_check(not w.pitchfork.visible and w.tear == null and is_zero_approx(w.flash.color.a), "it's gone by the end: no tear, no flash")
	_check(w.slices.all(func(sl): return sl.modulate.a > 0.99 and sl.face.visible), "every slice stays on the wheel: no one is singled out")
	var r_end: float = w.wheel_rotation(w.t)
	_check(not w.playing, "its beat is over, so the cutscene moves on")
	for i in 30:
		w.advance(1.0 / 30.0)
	var turned: float = absf(w.wheel_rotation(w.t) - r_end)
	_check(turned > 0.5, "but the wheel keeps turning after its beat (%.2f rad in 1 s)" % turned)
	_check(w.collapse_speed(w.t + 30.0) < w.collapse_speed(w.t) and w.collapse_speed(w.t + 600.0) > 0.5, "slower and slower to a lazy idle, never stopping")
	var r_before: float = w.wheel_rotation(w.t)
	w.skip_to_end()
	_check(absf(w.wheel_rotation(w.t) - r_before) < 0.001, "a click past the end doesn't snap the wheel")
	# Mid-fall, the pitchfork sags tines-down and drops.
	w.play({"people": _people(10), "victim": "", "kill": false, "collapse": true})
	w.t = 1.0
	w._apply()
	var rest_y: float = w.pitchfork.position.y
	w.t = w.struck_at() + 0.8
	w._apply()
	_check(w.pitchfork.rotation < -0.8 and w.pitchfork.modulate.a > 0.05 and w.pitchfork.modulate.a < 1.0, "mid-fall it hangs limp, fading (rot %.2f, alpha %.2f)" % [w.pitchfork.rotation, w.pitchfork.modulate.a])
	_check(w.pitchfork.position.y > rest_y + 20.0, "its tines have dropped below where it rested (%.0f px)" % (w.pitchfork.position.y - rest_y))
	w.skip_to_end()

	# Skipping.
	var counts = {"landed": 0, "struck": 0, "finished": 0}
	var on_l = func(): counts.landed += 1
	var on_s = func(): counts.struck += 1
	var on_f = func(): counts.finished += 1
	w.landed.connect(on_l)
	w.struck.connect(on_s)
	w.finished.connect(on_f)
	w.play({"people": _people(10), "victim": "lian", "kill": true})
	w.advance(1.0)
	w.skip_to_end()
	w.skip_to_end()
	w.advance(1.0)
	_check(counts.landed == 1 and counts.struck == 1 and counts.finished == 1, "skip_to_end sends each signal once")
	_check(not w.playing and w.tear.visible and is_equal_approx(w.tear.t, w.tear.ends_at()), "after a skip it has stopped, the tear at its end")
	w.landed.disconnect(on_l)
	w.struck.disconnect(on_s)
	w.finished.disconnect(on_f)

	# A `finished` handler that starts the next kill: the next one plays (Codex).
	var chained = {"started": false}
	var chain = func():
		if not chained.started:
			chained.started = true
			w.play({"people": _people(9), "victim": "bart", "kill": true, "start_angle": w.end_angle()})
	w.finished.connect(chain)
	w.play({"people": _people(10), "victim": "lian", "kill": true})
	w.skip_to_end()
	w.finished.disconnect(chain)
	_check(chained.started and w.playing and w.t == 0.0, "a finished handler that starts the next kill leaves it playing")
	w.advance(0.5)
	_check(w.t > 0.4, "and it runs")
	w.skip_to_end()

	# Reduced motion.
	w.reduced_motion = true
	w.play({"people": _people(10), "victim": "greta", "kill": true})
	var calm = true
	var wheel_seen = false
	while w.playing:
		w.advance(1.0 / 30.0)
		if w.stage.position != Vector2.ZERO:
			calm = false
		if w.frame.modulate.a > 0.0:
			wheel_seen = true
	_check(calm, "reduced motion: no shake")
	_check(not wheel_seen, "reduced motion: no wheel")
	_check(w.ends_at() < 3.5, "reduced motion is quicker (%.2f s)" % w.ends_at())
	_check(w.tear.visible and w.tear._pieces.all(func(p): return p.node.modulate.a < 0.01 and is_zero_approx(p.node.rotation)), "reduced motion: the torn strips fade where they are")
	got = _run_step(w, {"people": _people(10), "victim": "kiran", "kill": false})
	_check(got.finished.size() == 1 and w.tear == null and not w.pitchfork.visible, "reduced motion, no kill: no tear, and the pitchfork fades away")
	got = _run_step(w, {"people": _people(10), "victim": "", "kill": false, "collapse": true})
	var still_r: float = w.wheel_rotation(w.t)
	for i in 30:
		w.advance(1.0 / 30.0)
	_check(got.finished.size() == 1 and not w.pitchfork.visible and is_equal_approx(w.wheel_rotation(w.t), still_r) and w.frame.modulate.a > 0.99,
		"reduced motion, collapse: the wheel stands still and the pitchfork fades")
	w.reduced_motion = false

	# Resizing re-lays it out.
	w.play({"people": _people(10), "victim": "greta", "kill": true})
	w.skip_to_end()
	w.size = Vector2(500, 500)
	await process_frame
	_check(w.focus_centre().distance_to(w.size / 2.0) < 2.0, "it lays out again when resized")
	w.queue_free()

	# The portrait shader takes the texture once: in fragment(), COLOR already holds it, and
	# multiplying again gave every portrait a deep red cast (Michael, Nov 28).
	var code: String = PortraitFx.material(true).shader.code
	_check(not code.contains("texture(TEXTURE, UV) * COLOR") and code.contains("vec4 c = COLOR;"), "the portrait shader doesn't apply the texture twice")

	# The Demon's tears keep their spacing after they're kept inside the portrait, for many
	# seeds, so no strip folds over on itself when the tears open (Codex on #1131).
	var squeezed := 0
	for sd in range(40):
		var pt = PaperTear.new()
		pt.mode = "demon"
		pt.tear_seed = sd
		var rng := RandomNumberGenerator.new()
		rng.seed = sd
		var tears: Array = pt._make_tears(rng)
		for i in range(1, tears.size()):
			for j in range(PaperTear.STEPS):
				var y0: float = tears[i - 1].pts[j].y
				var y1: float = tears[i].pts[j].y
				if y1 - y0 < PaperTear.SPACING - 0.0001 or y1 > 0.98 + 0.0001 or tears[0].pts[j].y < 0.02 - 0.0001:
					squeezed += 1
		pt.free()
	_check(squeezed == 0, "Demon tears stay apart and inside the portrait (%d squeezed points, 40 seeds)" % squeezed)

	# The Demon's tears start slow and each comes faster, here and there over the face and never one beside the last
	# (Michael, Jan 1). With reduced motion they only change places.
	var orders := {}
	var unramped := 0
	var beside := 0
	var slowed := 0
	for sd in range(40):
		for still in [false, true]:
			var pt = PaperTear.new()
			pt.mode = "demon"
			pt.tear_seed = sd
			pt.reduced_motion = still
			var rng := RandomNumberGenerator.new()
			rng.seed = sd
			var tears: Array = pt._make_tears(rng)
			var turn: Array = range(tears.size())
			turn.sort_custom(func(a, b): return tears[a].from < tears[b].from)
			orders[str(turn)] = true
			for i in range(1, turn.size()):
				if absi(turn[i] - turn[i - 1]) < 2:
					beside += 1
				if not still:
					var wait: float = tears[turn[i]].from - tears[turn[i - 1]].from
					var next: float = tears[turn[i + 1]].from - tears[turn[i]].from if i + 1 < turn.size() else 0.0
					if next >= wait or tears[turn[i]].to - tears[turn[i]].from >= tears[turn[i - 1]].to - tears[turn[i - 1]].from:
						unramped += 1
			if still and tears[turn[-1]].from > 0.8:
				slowed += 1
			pt.free()
	_check(unramped == 0, "each of the Demon's tears comes sooner and runs faster than the last (%d don't, 40 seeds)" % unramped)
	_check(beside == 0 and orders.size() > 25, "in a scattered order (%d orders in 40 seeds, %d beside the last)" % [orders.size(), beside])
	_check(slowed == 0, "reduced motion keeps its quick, even tears (%d slowed)" % slowed)

	# A tear never runs straight: over any quarter of its width it leaves the straight line between its ends. And the torn
	# paper along it is square to it, the same width at a bend as on the level (Michael, Jan 1).
	var straight := 0
	var askew := 0
	for sd in range(40):
		var pt = PaperTear.new()
		pt.texture = load("res://assets/art/portraits/greta.png")
		pt.tear_seed = sd
		pt.size = Vector2(372, 440)
		pt.build()
		pt.set_t(pt.collapse_at())
		for i in range(pt._tears.size()):
			var pts: PackedVector2Array = pt._tears[i].pts
			var quarter: int = PaperTear.STEPS / 4
			for a in range(0, PaperTear.STEPS - quarter, 4):
				var off := 0.0
				for j in range(a, a + quarter):
					off = maxf(off, absf(pts[j].y - lerpf(pts[a].y, pts[a + quarter].y, float(j - a) / quarter)))
				if off < 0.003:
					straight += 1
			var band: Dictionary = pt._band(i, 1, 10.0, 0.0)
			var row: int = band.pts.size() / 2
			for j in range(6, row - 6):
				var run: Vector2 = (band.pts[j + 6] - band.pts[j - 6]).normalized()
				var across: Vector2 = band.pts[row + j] - band.pts[j]
				if absf(across.length() - 20.0) > 0.01 or absf(run.dot(across.normalized())) > 0.35:
					askew += 1
		pt.free()
	_check(straight == 0, "an execution's tears never run straight (%d straight stretches, 40 seeds)" % straight)
	_check(askew == 0, "and the torn paper follows them round their bends (%d points askew)" % askew)

	# The execution mark: grey, then three clean tears (Michael, Dec 20; it was a blue X).
	var face = TextureRect.new()
	face.texture = load("res://assets/art/portraits/greta.png")
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.size = Vector2(200, 240)
	root.add_child(face)
	await process_frame
	var m = ExecutionMark.play(face)
	m.set_process(false)
	var fired = {"landed": 0, "finished": 0}
	m.landed.connect(func(): fired.landed += 1)
	m.finished.connect(func(): fired.finished += 1)
	var hid_at = -1.0
	while m.playing:
		m.advance(1.0 / 30.0)
		if hid_at < 0.0 and face.self_modulate.a < 0.01:
			hid_at = m.t
	_check(fired.landed == 1 and fired.finished == 1, "the execution mark: landed and finished once each")
	_check(m.ends_at() >= 3.0 and m.ends_at() <= 6.0, "the execution takes a few somber seconds (%.2f s)" % m.ends_at())
	_check(m.tear.mode == "execution" and m.tear._tears.size() == 3 and is_equal_approx(m.tear.grey, 1.0), "three tears, on the greyed portrait")
	_check(hid_at >= m.TEAR_AT - 0.05 and m.tear.visible, "the portrait gives way to its torn copy once it's grey")
	_check(m.tear._pieces.all(func(p): return p.node.global_position.y > face.global_position.y + face.size.y), "and the strips have dropped away")
	_check(is_equal_approx(float(face.material.get_shader_parameter("grey")), 1.0), "the portrait is grey")
	# A resized portrait (anchors following the window) re-lays the torn strips (Codex on #1131).
	var mr = ExecutionMark.play(face)
	mr.set_process(false)
	mr.advance(mr.TEAR_AT + 0.5)
	face.size = Vector2(300, 360)
	await process_frame
	_check(mr.tear.size == face.size and mr.tear._img.size.y > 300.0, "resizing the portrait mid-tear re-lays the strips (%s)" % str(mr.tear._img))
	var m_after = ExecutionMark.play(face)
	m_after.set_process(false)
	_check(face.self_modulate.a > 0.99, "replacing a mark shows the portrait again")
	_check(face.get_children().filter(func(c): return c.name == "ExecutionMark" and not c.is_queued_for_deletion()).size() == 1, "marking again replaces the mark")
	m_after.skip_to_end()
	face.queue_free()

	var face2 = TextureRect.new()
	face2.texture = load("res://assets/art/portraits/edda.png")
	face2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face2.size = Vector2(200, 240)
	root.add_child(face2)
	await process_frame
	var m3 = ExecutionMark.play(face2, true)
	m3.set_process(false)
	while m3.playing:
		m3.advance(1.0 / 30.0)
	_check(m3.tear.reduced_motion and m3.tear._pieces.all(func(p): return p.node.modulate.a < 0.01 and is_zero_approx(p.node.rotation)), "reduced motion: the tears appear and the strips fade, no fall")
	face2.queue_free()

	await process_frame
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
