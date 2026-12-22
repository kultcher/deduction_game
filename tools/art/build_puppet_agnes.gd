## Builds ui/puppets/agnes.tscn, Agnes's paper puppet (Limner, Dec 22), from Michael's Nano Banana
## layers as tools/art/puppet_agnes_prep.py leaves them in assets/art/puppets/agnes/. The same rig
## and the same slow, conservative pace as Constance's (Michael, Dec 6). Run it again after changing
## a layer or a number here:
##   godot --headless --path . --script res://tools/art/build_puppet_agnes.gd
extends SceneTree

const DIR = "res://assets/art/puppets/agnes/"
## Where the head turns (canvas px): the middle of the throat, under the jaw.
const HEAD_PIVOT = Vector2(545, 545)
const FEATURES = ["left_eye", "right_eye", "left_iris", "right_iris", "left_lid", "right_lid",
	"left_brow", "right_brow", "nose", "mouth_0"]
const NOD = {"bun": [0, -4], "hair_front": [0, -1]}
# [offset px, degrees, stretch]: pieces cut off by the bottom edge stretch up from it.
const SHRUG = {"left_arm": [[3, 0], 0.4, 0.012], "right_arm": [[-3, 0], -0.4, 0.012],
	"shawl": [[0, 0], 0.0, 0.0068], "pendant": [[0, -4], 0.0, 0.0], "necklace": [[0, -4], 0.0, 0.0],
	"shirt": [[0, 0], 0.0, 0.0068], "neck": [[0, -4], 0.0, 0.0], "neck_front": [[0, -4], 0.0, 0.0]}

# Back to front: name, group ("body" breathes; "head" also drifts with the head), the pivot it sways
# from (canvas px) or null, shadow depth, sway degrees, period seconds, phase.
const PIECES = [
	["right_arm", "body", [840, 1530], 1, 0.0, 0.0, 0.0],
	["shirt", "body", null, 1, 0.0, 0.0, 0.0],
	["neck", "body", null, 0, 0.0, 0.0, 0.0],
	["necklace", "body", null, 0, 0.0, 0.0, 0.0],
	["left_arm", "body", [170, 1530], 1, 0.0, 0.0, 0.0],
	["shawl", "body", null, 2, 0.0, 0.0, 0.0],
	["pendant", "body", [340, 866], 1, 0.8, 3.6, 0.6],
	["bun", "head", [318, 372], 2, 0.7, 3.8, 1.2],            # hangs from the gold rings
	["neck_front", "body", null, 0, 0.0, 0.0, 0.0],           # the bun swings behind the throat
	["left_eye", "head", null, 0, 0.0, 0.0, 0.0],
	["right_eye", "head", null, 0, 0.0, 0.0, 0.0],
	["left_iris", "head", null, 0, 0.0, 0.0, 0.0],
	["right_iris", "head", null, 0, 0.0, 0.0, 0.0],
	["face_base", "head", null, 1, 0.0, 0.0, 0.0],
	["left_lid", "head", null, 0, 0.0, 0.0, 0.0],
	["right_lid", "head", null, 0, 0.0, 0.0, 0.0],
	["left_brow", "head", null, 0, 0.0, 0.0, 0.0],
	["right_brow", "head", null, 0, 0.0, 0.0, 0.0],
	["nose", "head", null, 0, 0.0, 0.0, 0.0],
	["mouth_0", "head", null, 0, 0.0, 0.0, 0.0],
	["left_earring", "head", [474, 424], 1, 4.0, 1.8, 0.0],   # hangs from the lobe
	["hair_back", "head", null, 1, 0.0, 0.0, 0.0],
	["hair_front", "head", null, 1, 0.0, 0.0, 0.0],
	["curl", "head", [735, 140], 1, 1.3, 3.1, 0.0],           # the loose lock hangs from the parting
]

func _initialize() -> void:
	var root = Node2D.new()
	root.name = "Agnes"
	root.set_script(load("res://ui/paper_puppet.gd"))
	root.set("head_sway", 0.6)
	root.set("body_sway", 0.2)
	root.set("stepped", false)
	root.set("tempo", 0.75)
	# For now she only talks (with a slight bob), blinks, glances and idles: no nod, tilt or shrug
	# (Michael, Dec 22). Their settings stay below, so turning line_gestures on brings them back.
	root.set("line_gestures", false)
	root.set("talk_nod", 0.0)
	root.set("talk_bob", 4.0)
	root.set("mouth_rate", 7.0)
	root.set("blink_every", Vector2(3.0, 7.0))
	# She looks off to the viewer's right, so her glances come back toward you; no further right,
	# where the far eye meets the edge of her face.
	root.set("gaze_range", Vector2(-13.0, 1.5))
	root.set("gaze_back", 0.0)
	var body = Node2D.new()
	body.name = "Body"
	body.position = Vector2(512, 1536)
	root.add_child(body)
	var head = Node2D.new()
	head.name = "Head"
	head.position = HEAD_PIVOT - body.position
	body.add_child(head)
	var nodes = [body, head]
	var z = 0
	for p in PIECES:
		z += 2
		var nm: String = p[0]
		var s = Sprite2D.new()
		s.name = nm.to_pascal_case()
		s.texture = load(DIR + nm + ".png")
		s.centered = false
		var parent: Node2D = head if p[1] == "head" else body
		var parent_at: Vector2 = HEAD_PIVOT if p[1] == "head" else body.position
		var pivot = Vector2(p[2][0], p[2][1]) if p[2] != null else parent_at
		s.position = pivot - parent_at
		s.offset = -pivot
		s.z_index = z
		s.set_meta("depth", p[3])
		if p[4] > 0.0:
			s.set_meta("sway", p[4])
			s.set_meta("period", p[5])
			s.set_meta("phase", p[6])
		if nm in FEATURES:
			# The eyes slide less than the rest: they sit in openings in the face, which stay put,
			# and at 7 px a gap showed above the lashes.
			var in_eye: bool = nm.ends_with("_eye") or nm.ends_with("_iris") or nm.ends_with("_lid")
			s.set_meta("nod", Vector2(0, 2 if in_eye else 6))
		if NOD.has(nm):
			s.set_meta("nod", Vector2(NOD[nm][0], NOD[nm][1]))
		if SHRUG.has(nm):
			s.set_meta("shrug", [Vector2(SHRUG[nm][0][0], SHRUG[nm][0][1]), SHRUG[nm][1], SHRUG[nm][2]])
		if nm == "mouth_0":
			s.name = "Mouth"
			# Michael's mouth set (Dec 22): closed, two small openings, wide, and an "O", weighted
			# toward the small ones so the wide shapes are accents.
			var frames: Array[Texture2D] = []
			for i in range(5):
				frames.append(load(DIR + "mouth_%d.png" % i))
			s.set_meta("frames", frames)
			s.set_meta("frame_weights", [0.9, 2.0, 2.0, 0.6, 0.7])
			s.texture = frames[0]
		if nm.ends_with("_iris"):
			# The far eye is narrower, so it moves less.
			s.set_meta("gaze", Vector2(0.45, 1.0) if nm == "right_iris" else Vector2.ONE)
		if nm.ends_with("_lid"):
			s.set_meta("half", load(DIR + nm + "_half.png"))
			s.set_meta("shut", load(DIR + nm + "_shut.png"))
		parent.add_child(s)
		nodes.append(s)
	for n in nodes:
		n.owner = root
	var packed = PackedScene.new()
	print("pack ", packed.pack(root), " save ", ResourceSaver.save(packed, "res://ui/puppets/agnes.tscn"))
	quit()
