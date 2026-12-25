## The paper puppets (Limner, Dec 6): the rigs (ui/puppets/, run by ui/paper_puppet.gd) and how the
## conversation view shows one (ui/puppet_portrait.gd). The first checks use Agnes's rig:
##   - every piece has its art, stacked in order; same clock, same pose;
##   - in a blink the lids slide shut and open again; the mouth moves only while she talks, never the
##     same shape twice running;
##   - each gesture returns her exactly to where she'd be without it; they're small;
##   - reduced motion: she holds still but for blinks and the mouth, and gestures are ignored;
##   - the view: a rigged character gets their puppet, others their portraits; expression cues set its
##     mood (Dec 24); an item clears it; she talks while her line is revealed.
##   - Agnes (Dec 22): she uses her whole mouth set and bobs slightly while she talks, and returns
##     to rest after.
##   - Edda, Nisha, Constance, Dorian, Isolde and Agnes (Dec 23), cut from their portraits: the cropped layers sit where the manifest
##     says, lids slide shut, curls bend and hold still under reduced motion, irises round out as
##     they turn to face you, and two copies don't share a blink. Constance's
##     earrings swing.
##   - Kiran (Dec 23): his chin tuft follows his mouth.
##   - everyone with a rig: all the art loads, five mouth shapes, both eyes blink and glance the same
##     way, and no two pieces share a place in the stack; and each mood shows on them and goes again.
##   godot --headless --path . --script res://tools/test_paper_puppet.gd
extends SceneTree

const SCENE = "res://ui/puppets/agnes.tscn"
const PuppetPortrait = preload("res://ui/puppet_portrait.gd")
const ConversationView = preload("res://ui/day_conversation_view.gd")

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

func _run() -> void:
	await _test_rig()
	await _test_blink_and_mouth()
	await _test_gestures()
	await _test_reduced()
	await _test_view()
	await _test_agnes()
	await _test_cut("edda", "HairCurlR1")
	await _test_cut("nisha", "HairCurlR")
	await _test_cut("constance", "")
	await _test_cut("dorian", "HairCurl1")
	await _test_cut("isolde", "HairCurl1")
	await _test_cut("agnes", "HairCurl")
	await _test_earrings()
	await _test_beard()
	await _test_everyone()
	await _test_moods()
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)

func _puppet() -> Node2D:
	var p = load(SCENE).instantiate()
	root.add_child(p)
	p.set_process(false)   # the tests drive its clock (right after adding: ready turns it on)
	await process_frame
	return p

## Every piece's transform and texture, to compare two puppets.
func _pose(p: Node2D) -> Array:
	var out = []
	for e in p.pieces:
		var s: Sprite2D = e.sprite
		out.append([s.name, s.global_position.snapped(Vector2.ONE * 0.001), snappedf(s.global_rotation, 0.00001),
			s.global_scale.snapped(Vector2.ONE * 0.00001), s.texture.resource_path, _shade(s, "blink"), _shade(s, "bend")])
	return out

## A lid's or curl's shader value (0 for a piece without it).
func _shade(s: Sprite2D, what: String) -> float:
	return float(s.material.get_shader_parameter(what)) if s.has_meta("lid" if what == "blink" else "bend") else 0.0

func _sprite(p: Node2D, n: String) -> Sprite2D:
	return p.find_child(n, true, false)

func _test_rig() -> void:
	var p = await _puppet()
	_check(p.pieces.size() >= 18, "the rig has its pieces (%d)" % p.pieces.size())
	_check(p.pieces.all(func(e): return e.sprite.texture != null), "every piece has its art")
	var zs: Array = p.pieces.map(func(e): return e.sprite.z_index)
	var unique = {}
	for z in zs:
		unique[z] = true
	_check(unique.size() == zs.size() and _sprite(p, "FaceBase").z_index > _sprite(p, "LeftIris").z_index
		and _sprite(p, "HairBun").z_index < _sprite(p, "FaceBase").z_index and _sprite(p, "LeftLash").z_index > _sprite(p, "FaceBase").z_index,
		"stacked in order: the irises and the bun behind the face, the lashes in front")
	_check(not p.stepped and p.tempo < 1.0, "she moves smoothly and slower than the rig's default")
	var q = await _puppet()
	for i in range(90):
		p.advance(1.0 / 30.0)
		q.advance(1.0 / 30.0)
	_check(_pose(p) == _pose(q), "the same clock gives the same pose")
	p.queue_free()
	q.queue_free()

func _test_blink_and_mouth() -> void:
	var p = await _puppet()
	var lid = _sprite(p, "LeftLid")
	var blinks = 0
	var smooth = true
	var was = 0.0
	for i in range(60 * 8):
		p.advance(1.0 / 60.0)
		var now = _shade(lid, "blink")
		if now > 0.95 and was <= 0.95:
			blinks += 1
		smooth = smooth and absf(now - was) < 0.5
		was = now
	_check(blinks >= 2 and blinks <= 4, "she blinks every few seconds (%d in 8 s)" % blinks)
	_check(smooth, "her lids slide shut and open, rather than snapping")
	var mouth = _sprite(p, "Mouth")
	var rest = mouth.texture
	var shapes: Array = []
	p.talking = true
	for i in range(30 * 4):
		p.advance(1.0 / 30.0)
		var m = mouth.texture.resource_path
		if shapes.is_empty() or shapes[-1] != m:
			shapes.append(m)
	_check(shapes.size() >= 15, "talking, her mouth changes shape several times a second (%d in 4 s)" % shapes.size())
	var distinct = {}
	for m in shapes:
		distinct[m] = true
	_check(distinct.size() >= 4, "she uses most of her mouth shapes (%d)" % distinct.size())
	p.talking = false
	p.advance(1.0 / 30.0)
	_check(mouth.texture == rest, "silent, her mouth is at rest")
	p.queue_free()

func _test_gestures() -> void:
	var known: Array = load("res://ui/paper_puppet.gd").GESTURES.keys()
	_check(known.size() == 2 and "brows" in known and "nod" in known, "the only gestures are a brow raise and a small nod: no turn (Michael, Dec 6), tilt or shrug (Dec 22)")
	for g in known:
		var a = await _puppet()
		var b = await _puppet()
		for i in range(20):
			a.advance(1.0 / 30.0)
			b.advance(1.0 / 30.0)
		a.play_gesture(g)
		var moved = false
		var far = 0.0
		for i in range(30 * 4):
			a.advance(1.0 / 30.0)
			b.advance(1.0 / 30.0)
			if _pose(a) != _pose(b):
				moved = true
			far = maxf(far, a._head.position.distance_to(b._head.position))
		_check(moved and a.gesture == "", "%s: she moves, and it ends" % g)
		_check(far <= 8.0, "%s: her head barely moves (%.1f px at most)" % [g, far])
		# All but her loose curl's bend: it's on a spring, and may still be settling.
		var strip = func(r): return r.slice(0, 6)
		_check(_pose(a).map(strip) == _pose(b).map(strip), "%s: afterwards she's exactly where she'd be without it" % g)
		a.queue_free()
		b.queue_free()

func _test_reduced() -> void:
	var p = await _puppet()
	p.set_reduced_motion(true)
	p.advance(1.0 / 30.0)
	var still = _pose(p).map(func(r): return r.slice(0, 4))
	p.play_gesture("nod")
	p.talking = true   # the talking bob must hold still too (review of #1250)
	var held = true
	for i in range(30 * 6):
		p.advance(1.0 / 30.0)
		if _pose(p).map(func(r): return r.slice(0, 4)) != still:
			held = false
	_check(held, "reduced motion: nothing sways, drifts, glances, nods or bobs, even while she talks")
	_check(p.gesture == "", "reduced motion: gestures are ignored")
	var lid = _sprite(p, "LeftLid")
	var blinked = false
	for i in range(30 * 8):
		p.advance(1.0 / 30.0)
		blinked = blinked or _shade(lid, "blink") > 0.95
	_check(blinked, "reduced motion: she still blinks")
	p.queue_free()

func _test_view() -> void:
	_check(PuppetPortrait.has("constance") and not PuppetPortrait.has("stranger"), "Constance has a rig; someone unknown doesn't")
	var view = ConversationView.new()
	root.add_child(view)
	await process_frame
	view.begin("constance", "Constance")
	_check(view.puppet_host != null and view.portrait.texture is ViewportTexture, "talking to Constance, her portrait is her puppet")
	var host = view.puppet_host
	view.set_expression("harsh")
	_check(view.portrait.texture is ViewportTexture and host.puppet.mood == "harsh", "an expression cue puts her puppet in that mood")
	view.consume([{"k": "speech", "speaker": "constance", "text": "Thou wert at the mill the second night? Then thou saw'st what I saw, and said nothing of it."}])
	_check(host.puppet.mood == "neutral", "a line without a cue brings her back to neutral")
	view.consume([{"k": "speech", "speaker": "constance", "text": "I am sorry for it.", "expression": "sorrowful", "expression_strength": 2}])
	_check(host.puppet.mood == "sorrowful", "a line's own cue reaches her face")
	view._process(1.0 / 30.0)
	_check(host.puppet.talking, "she talks while her line is being revealed")
	view.reveal_all()
	view._process(1.0 / 30.0)
	_check(not host.puppet.talking, "and stops when it's all shown")
	view.begin("constance", "Constance")
	_check(view.puppet_host == host and host.puppet.mood == "neutral", "a new conversation with her keeps the same puppet, back at neutral")
	view.set_reduced_motion(true)
	_check(host.puppet.reduced, "turning on reduced motion mid-conversation reaches her puppet (Codex on #784)")
	view.set_reduced_motion(false)
	_check(not host.puppet.reduced, "and turning it off again")
	# The whole cast has rigs now (Dec 23), so an unknown id stands in for a character without one.
	view.begin("stranger", "A stranger")
	_check(view.puppet_host == null and not (view.portrait.texture is ViewportTexture), "someone without a rig gets no puppet, and Constance's is cleared")
	view.begin("constance", "Constance")
	view.show_item("A torn glove", null, "Found by the well.")
	_check(view.puppet_host == null, "an item clears the puppet")
	view.begin("constance", "Constance")
	view.hide()
	view._process(1.0 / 30.0)
	_check(view.puppet_host.viewport.render_target_update_mode == SubViewport.UPDATE_DISABLED and not view.puppet_host.puppet.is_processing(),
		"hidden, the puppet neither renders nor runs")
	# Line gestures come from the host's own RNG: the same lines give the same
	# gestures.
	var h1 = PuppetPortrait.make("constance", false)
	var h2 = PuppetPortrait.make("constance", false)
	root.add_child(h1)
	root.add_child(h2)
	await process_frame
	var g1 = []
	var g2 = []
	for i in range(40):
		h1.on_line()
		h2.on_line()
		g1.append(h1.puppet.gesture)
		g2.append(h2.puppet.gesture)
		h1.puppet.gesture = ""
		h2.puppet.gesture = ""
	_check(g1 == g2 and g1.count("") < 40 and g1.count("") > 20, "a new line now and then brings a gesture, from the puppet's own dice (%s)" % [g1])
	h1.set_mood("sorrowful")
	var stirred = false
	for i in range(40):
		h1.on_line()
		stirred = stirred or h1.puppet.gesture != ""
	_check(not stirred, "grieving, she never nods or raises her brows at a new line")
	view.queue_free()
	h1.queue_free()
	h2.queue_free()
	await process_frame

func _test_agnes() -> void:
	# p talks for 4 s, q stays silent; the same clock otherwise.
	var p = await _puppet()
	var q = await _puppet()
	var mouth = _sprite(p, "Mouth")
	var rest = mouth.texture
	var shapes = {}
	var bob = 0.0
	var jump = 0.0
	var last = 0.0
	p.talking = true
	for i in range(30 * 4):
		p.advance(1.0 / 30.0)
		q.advance(1.0 / 30.0)
		shapes[mouth.texture.resource_path] = true
		var dip: float = p._head.position.y - q._head.position.y
		bob = maxf(bob, absf(dip))
		jump = maxf(jump, absf(dip - last))
		last = dip
	_check(shapes.size() == 5, "Agnes: talking uses all five mouth shapes (%d)" % shapes.size())
	_check(bob > 1.5 and bob <= p.talk_bob and jump < 1.2, "Agnes: a slight, smooth bob while she talks (%.1f px, at most %.2f a frame)" % [bob, jump])
	p.talking = false
	for i in range(30 * 6):
		p.advance(1.0 / 30.0)
		q.advance(1.0 / 30.0)
	_check(mouth.texture == rest and p._head.position.is_equal_approx(q._head.position), "Agnes: silent, her mouth and head are back at rest")
	p.queue_free()
	q.queue_free()

## A puppet cut from a portrait: `curl` is one of its bending pieces.
func _test_cut(id: String, curl_name: String) -> void:
	var who = id.capitalize()
	_check(PuppetPortrait.has(id), who + " has a rig")
	var p = load("res://ui/puppets/%s.tscn" % id).instantiate()
	var q = load("res://ui/puppets/%s.tscn" % id).instantiate()
	for x in [p, q]:
		root.add_child(x)
		x.set_process(false)
	await process_frame
	var layers: Array = JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/puppets/%s/manifest.json" % id)).layers
	layers = layers.filter(func(l): return l.name == "mouth_0" or not l.name.begins_with("mouth_"))   # the rest are its frames
	var placed = p.pieces.size() == layers.size()
	for i in range(mini(p.pieces.size(), layers.size())):
		var s: Sprite2D = p.pieces.filter(func(e): return e.sprite.z_index == (i + 1) * 2)[0].sprite
		var at: Vector2 = p.global_transform.affine_inverse() * s.global_transform * s.offset
		placed = placed and at.distance_to(Vector2(layers[i].x, layers[i].y)) < 0.01 and s.texture.get_size() == Vector2(layers[i].w, layers[i].h)
	_check(placed, who + ": every cropped layer sits where her manifest says (%d)" % layers.size())
	var lid = _sprite(p, "LeftLid")
	var curl: Sprite2D = _sprite(p, curl_name) if curl_name != "" else null   # Constance's hair is pinned up
	var shut = 0.0
	var bent = 0.0
	var step = 0.0
	var last = 0.0
	p.next_blink = 1.0
	for i in range(30 * 6):
		p.advance(1.0 / 30.0)
		shut = maxf(shut, float(lid.material.get_shader_parameter("blink")))
		if curl == null:
			continue
		var b: float = rad_to_deg(float(curl.material.get_shader_parameter("bend")))
		bent = maxf(bent, absf(b))
		step = maxf(step, absf(b - last))
		last = b
	_check(shut > 0.95, who + ": her lids slide all the way shut in a blink (%.2f)" % shut)
	if curl != null:
		_check(bent > 0.5 and bent < 5.0 and step < 0.4, who + ": her curls bend gently (%.1f degrees, at most %.2f a frame)" % [bent, step])
	p._start_blink()
	p.advance(0.09)
	q.advance(0.01)
	_check(float(lid.material.get_shader_parameter("blink")) > 0.9 and float(_sprite(q, "LeftLid").material.get_shader_parameter("blink")) == 0.0,
		who + ": one copy blinking leaves another's eyes open")
	p.advance(1.0)
	_check(float(lid.material.get_shader_parameter("blink")) == 0.0, who + ": and her eyes open again")
	# Looking aside, her iris is as drawn; facing you it's round, not a cat's (Michael, Dec 23).
	# The nearer eye is the wider one; the far one stays a little narrow.
	var near = "LeftIris" if _sprite(q, "LeftEye").texture.get_width() > _sprite(q, "RightEye").texture.get_width() else "RightIris"
	if _sprite(q, near).has_meta("gaze_round"):   # Constance's are drawn round already
		var iris = _sprite(q, near)
		var round_at = func(k: float) -> float:
			q.next_gaze = 999.0
			q.gaze_from = q.gaze_range * Vector2(k, 0.0)
			q.gaze_to = q.gaze_from
			q.advance(0.01)
			return iris.scale.x * iris.texture.get_width() / iris.texture.get_height()
		var drawn: float = float(iris.texture.get_width()) / iris.texture.get_height()
		_check(is_equal_approx(round_at.call(0.0), drawn) and round_at.call(0.5) > drawn and absf(round_at.call(1.0) - 0.95) < 0.01,
			who + ": her iris is as drawn at rest, and rounds out as it turns to you (%.2f to %.2f)" % [drawn, round_at.call(1.0)])
	p.set_reduced_motion(true)
	p.talking = true
	var still = true
	var blinked = false
	for i in range(30 * 8):
		p.advance(1.0 / 30.0)
		still = still and (curl == null or float(curl.material.get_shader_parameter("bend")) == 0.0)
		blinked = blinked or float(lid.material.get_shader_parameter("blink")) > 0.9
	_check(still and blinked, who + ", reduced motion: no curl moves, and she still blinks")
	p.queue_free()
	q.queue_free()

## Constance's earrings hang from her lobes and swing; reduced motion stills them.
func _test_earrings() -> void:
	var p = load("res://ui/puppets/constance.tscn").instantiate()
	root.add_child(p)
	p.set_process(false)
	await process_frame
	for side in ["LeftEarring", "RightEarring"]:
		var e: Sprite2D = _sprite(p, side)
		var low = 0.0
		var high = 0.0
		p.set_reduced_motion(false)
		for i in range(30 * 5):
			p.advance(1.0 / 30.0)
			low = minf(low, rad_to_deg(e.rotation))
			high = maxf(high, rad_to_deg(e.rotation))
		p.set_reduced_motion(true)
		p.advance(1.0 / 30.0)
		_check(low < -3.0 and high > 3.0 and low > -5.0 and high < 5.0 and is_zero_approx(e.rotation),
			"Constance: %s swings both ways, and hangs still under reduced motion (%.1f to %.1f degrees)" % [side, low, high])
	p.queue_free()

## Kiran's chin tuft drops as his mouth opens and comes back when it shuts; his moustache stays put.
func _test_beard() -> void:
	var p = load("res://ui/puppets/kiran.tscn").instantiate()
	var q = load("res://ui/puppets/kiran.tscn").instantiate()
	for x in [p, q]:
		root.add_child(x)
		x.set_process(false)
		x.set_reduced_motion(true)   # so only the mouth moves
	await process_frame
	var tuft = _sprite(p, "ChinTuft")
	var drop = 0.0
	var stray = 0.0
	p.talking = true
	for i in range(30 * 4):
		p.advance(1.0 / 30.0)
		q.advance(1.0 / 30.0)
		drop = maxf(drop, tuft.position.y - _sprite(q, "ChinTuft").position.y)
		stray = maxf(stray, _sprite(p, "Moustache").position.distance_to(_sprite(q, "Moustache").position))
	p.talking = false
	for i in range(30):
		p.advance(1.0 / 30.0)
		q.advance(1.0 / 30.0)
	_check(drop > 2.0 and drop <= float(tuft.get_meta("jaw")) and is_zero_approx(stray)
		and absf(tuft.position.y - _sprite(q, "ChinTuft").position.y) < 0.01,
		"Kiran: his chin tuft drops as his mouth opens and comes back (%.1f px); his moustache stays put" % drop)
	p.queue_free()
	q.queue_free()

## Moods (Michael, Dec 24): every face changes into each one and comes back exactly; harsh brows come down
## in the middle and worried ones go up; nobody smiles through a dark mood; reduced motion keeps the head still.
func _test_moods() -> void:
	for id in PuppetPortrait.SCENES:
		var p = load(PuppetPortrait.SCENES[id]).instantiate()
		var q = load(PuppetPortrait.SCENES[id]).instantiate()
		for x in [p, q]:
			root.add_child(x)
			x.set_process(false)
			x.set_reduced_motion(true)   # so only the mood moves
		await process_frame
		var brow = _sprite(p, "LeftBrow")
		var settle = func() -> void:
			for i in range(60):
				p.advance(1.0 / 30.0)
				q.advance(1.0 / 30.0)
			for x in [p, q]:      # eyes open, whatever the blink clock says
				x.next_blink = x.t + 99.0
				x.blink_start = -1.0
				x.advance(0.0)
		settle.call()
		var rest = _pose(q)
		var turn = {}
		var curve = {}
		var still = true
		var changed = true
		for m in ["warm", "harsh", "concerned", "sorrowful"]:
			p.set_mood(m)
			settle.call()
			turn[m] = rad_to_deg(brow.rotation - _sprite(q, "LeftBrow").rotation)
			curve[m] = float(_sprite(p, "Mouth").material.get_shader_parameter("curve_px"))
			still = still and p._head.position.is_equal_approx(q._head.position) and is_equal_approx(p._head.rotation, q._head.rotation)
			changed = changed and _pose(p) != rest
		p.set_mood("neutral")
		settle.call()
		settle.call()
		_check(changed and still and turn.harsh > 5.0 and turn.concerned < -5.0 and turn.sorrowful < -5.0 and curve.warm > 0.0
			and maxf(curve.harsh, maxf(curve.concerned, curve.sorrowful)) + maxf(p.resting_smile.x, 0.0) < 0.0,
			"%s: warm, harsh, concerned and sorrowful each show, with the head still under reduced motion" % id.capitalize())
		_check(_pose(p) == _pose(q) and absf(float(_sprite(p, "Mouth").material.get_shader_parameter("curve_px"))) < 0.01, "%s: back at neutral, it's the drawn face again" % id.capitalize())
		p.queue_free()
		q.queue_free()

## A quick check of every registered rig, so a new character can't go in half-built.
func _test_everyone() -> void:
	var cast = Array(DirAccess.get_files_at("res://assets/art/portraits_paper")).filter(func(f): return f.ends_with(".webp")).map(func(f): return f.get_basename())
	_check(cast.size() >= 15 and cast.all(func(c): return PuppetPortrait.has(c)), "everyone with a paper portrait has a rig (%s)" % [cast.filter(func(c): return not PuppetPortrait.has(c))])
	for id in PuppetPortrait.SCENES:
		var p = load(PuppetPortrait.SCENES[id]).instantiate()
		root.add_child(p)
		p.set_process(false)
		await process_frame
		var stack = {}
		var art = true
		for e in p.pieces:
			art = art and e.sprite.texture != null
			stack[e.sprite.z_index] = true
		var frames: Array = _sprite(p, "Mouth").get_meta("frames")
		var left: Vector2 = _sprite(p, "LeftIris").get_meta("gaze")
		var right: Vector2 = _sprite(p, "RightIris").get_meta("gaze")
		p._start_blink()
		p.advance(0.09)
		var shut = true
		for side in ["LeftLid", "RightLid"]:
			var lid = _sprite(p, side)
			shut = shut and _shade(lid, "blink") > 0.9
		_check(art and stack.size() == p.pieces.size() and frames.size() == 5 and frames.all(func(f): return f != null)
			and left.x * right.x > 0.0 and shut, "%s: the rig is complete" % id.capitalize())
		p.queue_free()
