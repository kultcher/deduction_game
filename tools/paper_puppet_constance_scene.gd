## One-off (mock branch): builds ui/paper_puppet/constance.tscn from Michael's Constance layers
## (Krita, Dec 6), copied to assets/art/paper_puppet_poc/constance/ by
## tools/paper_puppet_constance_prep.py, and her half-shut and shut lids, made from her own lid
## layers by tools/paper_puppet_constance_blink.py. Hair and earring sway, breathing and a slow
## head drift, at three quarters of Edda's pace (Michael, Dec 6: "keep it conservative, slow her
## down"; the first clip ran 5x fast through a capture bug, now fixed); blinks; and slow, occasional glances. No mouth shapes yet.
##   godot --headless --path . --script res://tools/paper_puppet_constance_scene.gd
extends SceneTree

const DIR = "res://assets/art/paper_puppet_poc/constance/"
## Where the head turns (canvas px): the top of the neck, under the jaw.
const HEAD_PIVOT = Vector2(530, 620)
# Back to front, Michael's Krita order. name, group ("body" breathes; "head" also drifts with
# the head), pivot it sways from (canvas px) or null, shadow depth, sway degrees, period
# seconds, phase.
## Gestures (ui/paper_puppet.gd GESTURES): how far each piece slides at a full nod or turn
## (canvas px), and lifts and turns at a full shrug. The face features slide further than the
## head, which is what reads as the face tipping or turning.
const FEATURES = ["right_eye", "right_iris", "left_eye", "left_iris", "right_lid", "left_lid",
	"right_brow", "left_brow", "nose", "mouth_0", "face_detail"]
const NOD = {"hair_back": [0, -4], "front_left_hair2": [0, -2], "front_hair_left1": [0, -1]}
const TURN = {"nose": [11, 0], "left_ear": [-6, 0], "back_hair": [-5, 0], "left_earring": [-6, 0],
	"front_hair_side": [-3, 0], "right_ear": [6, 0], "right_earring": [6, 0]}
# [offset px, degrees, stretch]: the pieces cut off by the bottom edge stretch up from it
# (pivots at the bottom), so the shoulders rise and nothing lifts off the frame.
const SHRUG = {"left_arm": [[3, 0], 0.6, 0.02], "right_arm": [[-3, 0], -0.6, 0.02],
	"jacket": [[0, 0], 0.0, 0.0068], "left_filigree": [[0, 0], 0.0, 0.0068],
	"right_filigree": [[0, 0], 0.0, 0.0068], "brooch": [[0, 0], 0.0, 0.0068],
	"shirt": [[0, 0], 0.0, 0.0068]}

const PIECES = [
	["right_eye", "head", null, 0, 0.0, 0.0, 0.0],
	["right_iris", "head", null, 0, 0.0, 0.0, 0.0],
	["left_eye", "head", null, 0, 0.0, 0.0, 0.0],
	["left_iris", "head", null, 0, 0.0, 0.0, 0.0],
	["back_hair", "head", [405, 415], 1, 1.4, 3.4, 2.2],      # behind the near ear, hangs down
	["neck", "body", null, 0, 0.0, 0.0, 0.0],
	["shirt", "body", null, 0, 0.0, 0.0, 0.0],
	["right_arm", "body", [890, 1530], 1, 0.0, 0.0, 0.0],   # pivots low, for the shrug
	["jacket", "body", null, 1, 0.0, 0.0, 0.0],
	["left_arm", "body", [185, 1530], 1, 0.0, 0.0, 0.0],
	["left_filigree", "body", null, 0, 0.0, 0.0, 0.0],
	["right_filigree", "body", null, 0, 0.0, 0.0, 0.0],
	["brooch", "body", null, 1, 0.0, 0.0, 0.0],
	["back_hair_right", "head", [680, 305], 1, 1.4, 3.7, 0.4],  # behind the far ear
	["right_ear", "head", null, 0, 0.0, 0.0, 0.0],
	["face_base", "head", null, 0, 0.0, 0.0, 0.0],
	["right_lid", "head", null, 0, 0.0, 0.0, 0.0],
	["left_lid", "head", null, 0, 0.0, 0.0, 0.0],
	["right_brow", "head", null, 0, 0.0, 0.0, 0.0],
	["left_brow", "head", null, 0, 0.0, 0.0, 0.0],
	["nose", "head", null, 0, 0.0, 0.0, 0.0],
	["mouth_0", "head", null, 0, 0.0, 0.0, 0.0],   # Michael's four mouths (Dec 6); the first at rest
	["face_detail", "head", null, 0, 0.0, 0.0, 0.0],
	["left_ear", "head", null, 1, 0.0, 0.0, 0.0],
	["left_earring", "head", [390, 529], 1, 4.0, 1.8, 0.0],   # hangs from the lobe
	["right_earring", "head", [669, 544], 1, 4.0, 1.9, 1.3],
	["hair_back", "head", null, 2, 0.0, 0.0, 0.0],            # the bun: nothing behind it, so it stays
	["front_hair_side", "head", [400, 366], 1, 3.0, 2.6, 1.0],
	["front_hair_left1", "head", [585, 222], 2, 0.9, 3.1, 0.0],  # all four front locks hang from the parting
	["front_left_hair2", "head", [605, 236], 2, 0.7, 3.3, 0.7],
	["front_hair_right1", "head", [612, 240], 2, 1.1, 3.0, 2.0],
	["front_hair_right2", "head", [618, 242], 2, 1.4, 2.8, 2.9],
]

func _initialize() -> void:
	var root = Node2D.new()
	root.name = "Constance"
	root.set_script(load("res://ui/paper_puppet.gd"))
	root.set("head_sway", 0.6)
	root.set("body_sway", 0.2)
	root.set("tempo", 0.75)
	root.set("mouth_rate", 7.0)
	root.set("blink_every", Vector2(3.0, 7.0))
	# She looks off to her right; a glance can come most of the way back toward you.
	root.set("gaze_range", Vector2(10.0, 2.0))
	var ref = Sprite2D.new()
	ref.name = "Reference"
	ref.texture = load("res://assets/art/paper_puppet_poc/constance/reference.jpg")
	ref.centered = false
	ref.modulate = Color(1, 1, 1, 0.45)
	ref.z_index = 200
	ref.visible = false
	root.add_child(ref)
	var body = Node2D.new()
	body.name = "Body"
	body.position = Vector2(512, 1536)
	root.add_child(body)
	var head = Node2D.new()
	head.name = "Head"
	head.position = HEAD_PIVOT - body.position
	body.add_child(head)
	var nodes = [ref, body, head]
	var z = 0
	for p in PIECES:
		z += 2
		var s = Sprite2D.new()
		s.name = String(p[0]).to_pascal_case()
		s.texture = load(DIR + p[0] + ".png")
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
		var nm: String = p[0]
		if nm in FEATURES:
			s.set_meta("nod", Vector2(0, 7))
			s.set_meta("turn", Vector2(7, 0))
		if NOD.has(nm):
			s.set_meta("nod", Vector2(NOD[nm][0], NOD[nm][1]))
		if TURN.has(nm):
			s.set_meta("turn", Vector2(TURN[nm][0], TURN[nm][1]))
		if SHRUG.has(nm):
			s.set_meta("shrug", [Vector2(SHRUG[nm][0][0], SHRUG[nm][0][1]), SHRUG[nm][1], SHRUG[nm][2]])
		if nm == "mouth_0":
			s.name = "Mouth"
			# Michael's second set (Dec 6): closed, two small openings, wide, and an "O". Weighted
			# toward the small ones so the wide shapes are accents, not the rhythm.
			var frames: Array[Texture2D] = []
			for i in range(5):
				frames.append(load(DIR + "mouth_v2_%d.png" % i))
			s.set_meta("frames", frames)
			s.set_meta("frame_weights", [0.8, 2.0, 2.0, 0.9, 0.7])
			s.texture = frames[0]
		if p[0].ends_with("_iris"):
			s.set_meta("gaze", Vector2.ONE)
		if p[0].ends_with("_lid"):
			s.set_meta("half", load(DIR + p[0] + "_half.png"))
			s.set_meta("shut", load(DIR + p[0] + "_shut.png"))
		parent.add_child(s)
		nodes.append(s)
	for n in nodes:
		n.owner = root
	var packed = PackedScene.new()
	print("pack ", packed.pack(root), " save ", ResourceSaver.save(packed, "res://ui/paper_puppet/constance.tscn"))
	quit()
