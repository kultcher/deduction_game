## Builds ui/puppets/edda.tscn, Edda's paper puppet (Limner, Dec 23). Her layers were cut straight from
## her portrait by Claude-Artisan's papercraft cutter (docs/art/papercraft_cutter.md) and renamed by
## tools/art/puppet_edda_convert.py. They're cropped to their art, so assets/art/puppets/edda/manifest.json
## says where each goes. Same calm movement as Agnes and Constance (Michael, Dec 22): talking with a
## slight bob, blinks, glances and a slow idle. Run it again after changing a layer or a number here:
##   godot --headless --path . --script res://tools/art/build_puppet_edda.gd
extends SceneTree

const DIR = "res://assets/art/puppets/edda/"
const HEAD_PIVOT = Vector2(585, 560)     # the throat, under the jaw
const BODY_AT = Vector2(512, 1519)
## Where a piece turns or bends from (canvas px); others use their own middle. Artisan's numbers.
const PIVOTS = {
	"hair_curl_l4_2": Vector2(300, 250), "hair_curl_r1": Vector2(805, 230), "hair_curl_r2": Vector2(810, 338),
	"hair_curl_r3": Vector2(745, 195), "hair_curl_l1": Vector2(262, 260), "hair_curl_l2": Vector2(270, 432),
	"hair_curl_l3": Vector2(310, 450), "hair_front_l": Vector2(390, 188), "hair_bang_2": Vector2(402, 190),
}
## Loose locks: [degrees per unit of breeze, stiffness].
const LOCKS = {
	"hair_curl_l1": [1.0, 42.0], "hair_curl_l2": [1.1, 50.0], "hair_curl_l3": [-1.0, 46.0], "hair_curl_l4_2": [0.35, 38.0],
	"hair_curl_r1": [-1.1, 55.0], "hair_curl_r2": [-1.2, 44.0], "hair_curl_r3": [-0.8, 50.0],
	"hair_front_l": [0.3, 40.0], "hair_bang_2": [-0.3, 40.0],
}
## Eye corners (canvas px), where the lid dips lowest, and how far it drops.
const LIDS = {"left": [327.0, 385.0, 1.0, 42.0], "right": [440.0, 531.0, 0.72, 47.0]}

func _initialize() -> void:
	var root = Node2D.new()
	root.name = "Edda"
	root.set_script(load("res://ui/paper_puppet.gd"))
	var settings = {"head_sway": 0.6, "body_sway": 0.2, "stepped": false, "tempo": 0.75, "mouth_rate": 7.0,
		"blink_every": Vector2(3.0, 7.0), "line_gestures": false, "talk_nod": 0.0, "talk_bob": 4.0, "breeze": 0.8,
		# She looks off to the viewer's left, so her glances come back to the right.
		"gaze_range": Vector2(9.0, 2.0), "gaze_back": 0.0}
	for k in settings:
		root.set(k, settings[k])
	var body = Node2D.new()
	body.name = "Body"
	body.position = BODY_AT
	root.add_child(body)
	var head = Node2D.new()
	head.name = "Head"
	head.position = HEAD_PIVOT - BODY_AT
	body.add_child(head)
	var nodes = [body, head]
	var z = 0
	for l in JSON.parse_string(FileAccess.get_file_as_string(DIR + "manifest.json")):
		z += 2
		var nm: String = l.name
		var at = Vector2(l.x, l.y)
		var pivot: Vector2 = PIVOTS.get(nm, at + (Vector2(l.w, l.h) / 2.0).floor())
		var in_head: bool = l.group == "head"
		var s = Sprite2D.new()
		s.name = nm.to_pascal_case()
		s.texture = load(DIR + nm + ".png")
		s.centered = false
		s.position = pivot - (HEAD_PIVOT if in_head else BODY_AT)
		s.offset = at - pivot
		s.z_index = z
		s.set_meta("depth", 0)      # her portrait's own shadows are in the layers
		if LOCKS.has(nm):
			var far = 0.0
			for c in [Vector2.ZERO, Vector2(l.w, 0), Vector2(0, l.h), Vector2(l.w, l.h)]:
				far = maxf(far, (pivot - at).distance_to(c))
			s.set_meta("bend", {"root_px": pivot - at, "reach_px": far * 0.8, "amount": LOCKS[nm][0], "stiffness": LOCKS[nm][1]})
		if nm.ends_with("_lid") or nm.ends_with("_lash"):
			var side = nm.get_slice("_", 0)
			var e: Array = LIDS[side]
			var lid = {"left_px": e[0] - l.x, "right_px": e[1] - l.x, "skew": e[2], "drop_px": e[3]}
			if nm.ends_with("_lid"):
				lid["mask"] = load(DIR + side + "_lid_mask.png")
			s.set_meta("lid", lid)
		if nm.ends_with("_iris"):
			# The nearer eye is wider, so it moves further.
			s.set_meta("gaze", Vector2(2.0, 1.0) if nm == "right_iris" else Vector2.ONE)
		if nm == "mouth_0":
			s.name = "Mouth"
			var frames: Array[Texture2D] = []
			for i in range(5):
				frames.append(load(DIR + "mouth_%d.png" % i))
			s.set_meta("frames", frames)
			s.set_meta("frame_weights", [0.9, 2.2, 1.6, 0.8, 0.7])   # rest, small, open, wide, oh
		(head if in_head else body).add_child(s)
		nodes.append(s)
	for n in nodes:
		n.owner = root
	var packed = PackedScene.new()
	print("pack ", packed.pack(root), " save ", ResourceSaver.save(packed, "res://ui/puppets/edda.tscn"))
	quit()
