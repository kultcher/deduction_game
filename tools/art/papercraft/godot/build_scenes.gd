extends SceneTree
## Rebuilds both test scenes from their source files:
##   godot --headless --path . --script res://tools/build_scenes.gd

# Pivot for each movable layer, in image pixels (hair at its root, eyes at centre).
const BODY := ["coat", "neck", "shirt", "bib", "coat_2", "hand", "coat_3"]
const HEAD_PIVOT := Vector2(585, 560)

const PIVOTS := {
	"hair_curl_l4_2": Vector2(300, 250), "hair_curl_r1": Vector2(805, 230), "hair_curl_r2": Vector2(810, 338), "hair_curl_r3": Vector2(745, 195),
	"hair_curl_l1": Vector2(262, 260), "hair_curl_l2": Vector2(270, 432), "hair_curl_l3": Vector2(310, 450),
	"hair_front_l": Vector2(390, 188), "hair_bang_2": Vector2(402, 190), "hair_bang": Vector2(470, 190),
	"eye_l": Vector2(350.5, 370), "eye_r": Vector2(462, 337), "mouth": Vector2(448, 478),
}

func _init() -> void:
	build_cutout()
	build_model()
	build_puppet()
	quit()

func save(root: Node, path: String) -> void:
	for n in root.find_children("*", "", true, false):
		n.owner = root
	var ps := PackedScene.new()
	ps.pack(root)
	print(path, " ", error_string(ResourceSaver.save(ps, path)))

func build_cutout() -> void:
	var root := Node2D.new()
	root.name = "Cutout"
	for l in JSON.parse_string(FileAccess.get_file_as_string("res://cutout/layers.json")):
		var s := Sprite2D.new()
		s.name = l.name
		s.texture = load("res://cutout/%s.png" % l.name)
		s.centered = false
		var o := Vector2(l.x, l.y)
		var p: Vector2 = PIVOTS.get(l.name, o + Vector2(l.w, l.h) / 2.0)
		s.position = p
		s.offset = o - p
		root.add_child(s)
	save(root, "res://cutout/cutout.tscn")

func build_model() -> void:
	var root := Node3D.new()
	root.name = "PaperModel"
	var pieces := {}
	for p in JSON.parse_string(FileAccess.get_file_as_string("res://model/pieces.json")):
		pieces[p.name] = Color8(int(p.src[0]), int(p.src[1]), int(p.src[2]))
	var fig := Node3D.new()
	fig.name = "Pieces"
	fig.rotation_degrees.x = 90
	root.add_child(fig)
	var mats := {}
	var glb: Node = load("res://model/papercraft.glb").instantiate()
	for m: MeshInstance3D in glb.find_children("*", "MeshInstance3D", true, false):
		var n := MeshInstance3D.new()
		n.name = m.name
		n.mesh = m.mesh
		n.transform = m.transform
		var key := String(m.name)
		var c: Color = pieces.get(key, Color8(222, 128, 72))
		if key.begins_with("freckle"): key = "freckle"
		if not mats.has(key): mats[key] = paper(c, key == "face")
		n.material_override = mats[key]
		fig.add_child(n)
	glb.free()
	var tilt := deg_to_rad(9)
	var cam := Camera3D.new()
	cam.name = "Camera"
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 15.36
	cam.near = 1
	cam.far = 40
	cam.rotation.x = tilt
	cam.position = Vector3(5.12, 7.68 - 20 * sin(tilt), 20 * cos(tilt))
	root.add_child(cam)
	sun(root, "Key", -36, -13, 0.85, Color(1, .984, .958), 1.2)
	sun(root, "Rim", -76, -10, 0.53, Color(1, .978, .945), 1.5)
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.94, 0.94, 0.925)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(1, .968, .934)
	e.ambient_light_energy = 0.38
	e.ssao_enabled = true
	e.ssao_radius = 0.22
	e.ssao_intensity = 3.0
	e.ssao_light_affect = 0.25
	var we := WorldEnvironment.new()
	we.name = "Environment"
	we.environment = e
	root.add_child(we)
	save(root, "res://model/model.scn")

func sun(root: Node, n: String, rx: float, ry: float, energy: float, col: Color, size: float) -> void:
	var l := DirectionalLight3D.new()
	l.name = n
	l.basis = Basis(Vector3.UP, deg_to_rad(ry)) * Basis(Vector3.RIGHT, deg_to_rad(rx))
	l.light_energy = energy
	l.light_color = col
	l.light_angular_distance = size
	l.shadow_enabled = true
	l.shadow_bias = 0.01
	l.shadow_normal_bias = 0.3
	l.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	l.directional_shadow_max_distance = 40
	root.add_child(l)

func paper(c: Color, face: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.albedo_texture = load("res://model/paper_grain.png")
	m.roughness = 0.9
	m.metallic_specular = 0.2
	m.normal_enabled = true
	m.normal_texture = load("res://model/paper_normal.png")
	m.normal_scale = 0.6
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE / 2.56
	if face:
		m.detail_enabled = true
		m.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
		m.detail_albedo = load("res://model/face_paint.png")
		m.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
	return m

func sprite(tex: String, o: Vector2, p: Vector2, z: int, parent: Node2D, n: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.name = n
	s.texture = load(tex)
	s.centered = false
	s.position = p - (parent.position)
	s.offset = o - p
	s.z_index = z
	parent.add_child(s)
	return s

func build_puppet() -> void:
	var root := Node2D.new()
	root.name = "Puppet"
	root.set_script(load("res://puppet/puppet.gd"))
	var body := Node2D.new()
	body.name = "Body"
	body.position = Vector2(512, 1519)
	root.add_child(body)
	var head := Node2D.new()
	head.name = "Head"
	head.position = HEAD_PIVOT
	head.set_meta("home", HEAD_PIVOT)
	root.add_child(head)
	var parts: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://puppet/parts.json"))
	var z := 0
	for l in JSON.parse_string(FileAccess.get_file_as_string("res://cutout/layers.json")):
		z += 2
		var o := Vector2(l.x, l.y)
		var p: Vector2 = PIVOTS.get(l.name, o + Vector2(l.w, l.h) / 2.0)
		if String(l.name).begins_with("lash_"):
			lid(l.name, "lid_" + String(l.name).right(1), parts, z, head)
			continue
		var s := sprite("res://cutout/%s.png" % l.name, o, p, z, body if l.name in BODY else head, l.name)
		if String(l.name).begins_with("hair_curl") or l.name in ["hair_front_l", "hair_bang_2"]:
			var m := ShaderMaterial.new()
			m.shader = load("res://puppet/bend.gdshader")
			m.set_shader_parameter("root_px", p - o)
			var reach := 0.0
			for c in [Vector2(0, 0), Vector2(l.w, 0), Vector2(0, l.h), Vector2(l.w, l.h)]:
				reach = maxf(reach, (p - o).distance_to(c))
			m.set_shader_parameter("reach_px", reach * 0.8)
			s.material = m
		if l.name == "eye_r": # lids sit between the pupils and the face
			for n in ["lid_l", "lid_r"]:
				lid(n, n, parts, z + 1, head)
		if l.name == "mouth":
			var q: Dictionary = parts.mouths
			for n in ["small", "open", "wide", "oh"]:
				var o2 := Vector2(q.x, q.y)
				sprite("res://puppet/mouth_%s.png" % n, o2, o2 + Vector2(q.w, q.h) / 2.0, z, head, "mouth_" + n).visible = false
	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	root.add_child(ap)
	var lib := AnimationLibrary.new()
	lib.add_animation("demo", demo())
	ap.add_animation_library("", lib)
	ap.autoplay = "demo"
	save(root, "res://puppet/puppet.tscn")

func lid(n: String, canvas: String, parts: Dictionary, z: int, head: Node2D) -> void:
	var q: Dictionary = parts[canvas]
	var o := Vector2(q.x, q.y)
	var s := sprite("res://puppet/%s.png" % n, o, o + Vector2(q.w, q.h) / 2.0, z, head, n)
	var m := ShaderMaterial.new()
	m.shader = load("res://puppet/eyelid.gdshader")
	if n.begins_with("lid_"):
		m.set_shader_parameter("mask", load("res://puppet/%s_mask.png" % n))
	var right := canvas == "lid_r"
	m.set_shader_parameter("left_px", (440.0 if right else 327.0) - q.x)
	m.set_shader_parameter("right_px", (531.0 if right else 385.0) - q.x)
	m.set_shader_parameter("skew", 0.72 if right else 1.0)
	m.set_shader_parameter("drop_px", 47.0 if right else 42.0)
	s.material = m

func demo() -> Animation:
	var a := Animation.new()
	a.length = 10.0
	a.loop_mode = Animation.LOOP_LINEAR
	var ab := a.add_track(Animation.TYPE_VALUE) # the demo times its own blinks
	a.track_set_path(ab, ".:auto_blink")
	a.value_track_set_update_mode(ab, Animation.UPDATE_DISCRETE)
	a.track_insert_key(ab, 0.0, false)
	key(a, "gaze", [[0, Vector2.ZERO], [1.5, Vector2.ZERO], [1.75, Vector2(.62, .05)], [5.6, Vector2(.62, .05)], [5.85, Vector2(.85, -.55)], [7.0, Vector2(.85, -.55)], [7.2, Vector2(.62, .1)], [8.7, Vector2(.62, .1)], [9.0, Vector2.ZERO], [10, Vector2.ZERO]])
	key(a, "blink", [[0, 0.0], [1.42, 0.0], [1.52, 1.0], [1.6, 1.0], [1.78, 0.0], [3.6, 0.0], [3.68, 1.0], [3.73, 1.0], [3.88, 0.0], [5.6, 0.0], [5.68, 1.0], [5.74, 1.0], [5.9, 0.0], [7.3, 0.0], [7.5, 0.32], [8.55, 0.32], [8.68, 1.0], [8.78, 1.0], [8.98, 0.0], [10, 0.0]])
	key(a, "brow_right", [[0, 0.0], [1.6, 0.0], [1.85, 1.0], [2.8, .5], [4.0, .9], [5.0, .2], [5.9, .8], [7.0, .8], [7.4, .9], [8.6, .9], [9.0, 0.0], [10, 0.0]])
	key(a, "brow_left", [[0, 0.0], [1.6, 0.0], [1.85, 1.0], [2.8, .5], [4.0, .9], [5.0, .2], [5.9, .8], [7.0, .8], [7.4, -.2], [8.6, -.2], [9.0, 0.0], [10, 0.0]])
	key(a, "head_tilt", [[0, 0.0], [1.5, 0.0], [1.95, 2.2], [2.9, 1.0], [3.7, 2.4], [4.7, .8], [5.6, 1.0], [6.0, -1.6], [7.0, -1.6], [7.5, 2.8], [8.6, 2.8], [9.2, 0.0], [10, 0.0]])
	var t := a.add_track(Animation.TYPE_VALUE)
	a.track_set_path(t, ".:mouth")
	a.value_track_set_update_mode(t, Animation.UPDATE_DISCRETE)
	var time := 2.1
	a.track_insert_key(t, 0.0, 0)
	for m in [2, 1, 3, 1, 4, 0, 1, 2, 3, 1, 0, 0, 4, 1, 2, 1, 3, 3, 1, 4, 4, 1, 2, 3, 1, 0]:
		a.track_insert_key(t, time, m)
		time += 0.125
	a.track_insert_key(t, 6.1, 4)
	a.track_insert_key(t, 6.75, 0)
	a.track_insert_key(t, 7.45, 3)
	a.track_insert_key(t, 8.65, 0)
	return a

func key(a: Animation, prop: String, keys: Array) -> void:
	var t := a.add_track(Animation.TYPE_VALUE)
	a.track_set_path(t, ".:" + prop)
	a.track_set_interpolation_type(t, Animation.INTERPOLATION_LINEAR)
	for k in keys:
		a.track_insert_key(t, k[0], k[1], -1.8 if prop != "blink" else 1.0)
