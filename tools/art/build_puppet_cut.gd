## Builds a paper puppet from layers cut straight out of a portrait (Limner, Dec 23): everyone in
## the cast. Claude-Artisan's papercraft cutter makes the layers (docs/art/papercraft_cutter.md); copy its
## puppet/ folder, PNGs and manifest.json, to assets/art/puppets/<id>/. The layers are cropped to their
## art, a fraction of the memory of full-canvas ones, and the manifest says where each goes, what it
## moves with, and how it bends, sways, blinks or glances. Then:
##   godot --headless --path . --script res://tools/art/build_puppet_cut.gd -- edda nisha
## writes ui/puppets/<id>.tscn. Everyone moves as Michael asked on Dec 22: talking with a slight bob,
## blinks, glances and a slow idle; and as of Dec 24, moods, a brow raise and a small nod.
extends SceneTree

const BODY_AT = Vector2(512, 1519)
## What each face is like at rest, so a mood can take it out first (see ui/paper_puppet.gd), and how strongly
## they show one: reserved people a little less, theatrical ones a little more (docs/cast_expression_guide.md).
const FACES = {
	"agnes": {"resting_smile": Vector2(20, 11), "resting_knit": -9.0},
	"bart": {"mood_scale": 0.9, "moustache": 1.0},
	"constance": {"resting_smile": Vector2(-7, 0)},
	"dorian": {"resting_knit": -11.0, "mood_scale": 1.1},
	"edda": {"resting_smile": Vector2(12, 14), "resting_knit": -6.0},
	"fenwick": {"resting_smile": Vector2(11, -9), "resting_knit": -12.0, "mood_scale": 1.1, "moustache": 1.6},
	"greta": {"resting_knit": -8.0},
	"hollis": {"resting_knit": -3.0, "mood_scale": 0.9, "moustache": 1.0},
	"isolde": {"resting_knit": -3.0},
	"jory": {"resting_smile": Vector2(9, 6), "resting_knit": -8.0, "mood_scale": 1.1},
	"kiran": {"resting_smile": Vector2(10, 8), "moustache": 1.0},
	"lian": {"resting_smile": Vector2(9, 6), "mood_scale": 0.9},
	"merrin": {"resting_smile": Vector2(3, 1), "resting_knit": -2.0, "mood_scale": 1.15},
	"nisha": {"mood_scale": 0.9},
	"odette": {"resting_smile": Vector2(11, 8)},
}
const SETTINGS = {"head_sway": 0.6, "body_sway": 0.2, "stepped": false, "tempo": 0.75, "mouth_rate": 7.0,
	"blink_every": Vector2(3.0, 7.0), "line_gestures": true, "talk_nod": 0.0, "talk_bob": 4.0, "breeze": 0.7,
	# A share of how far each iris may go (the manifest's `gaze`), always back toward the viewer.
	"gaze_range": Vector2(0.55, 0.3), "gaze_back": 0.0}
## Rest, small, open, wide, oh: weighted toward the small ones, so the wide shapes are accents.
## How round an iris is when it faces you: its width as a share of its height.
const NEAR_ROUND = 0.95
const FAR_ROUND = 0.8
const MOUTH_WEIGHTS = [0.9, 2.2, 1.6, 0.8, 0.7]

func _initialize() -> void:
	for id in OS.get_cmdline_user_args():
		_build(id)
	quit()

func _v(a: Array) -> Vector2:
	return Vector2(a[0], a[1])

func _build(id: String) -> void:
	var dir = "res://assets/art/puppets/%s/" % id
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir + "manifest.json"))
	var head_at = _v(m.head_pivot)
	var root = Node2D.new()
	root.name = id.capitalize()
	root.set_script(load("res://ui/paper_puppet.gd"))
	for k in SETTINGS:
		root.set(k, SETTINGS[k])
	for k in FACES.get(id, {}):
		if k != "moustache":
			root.set(k, FACES[id][k])
	var body = Node2D.new()
	body.name = "Body"
	body.position = BODY_AT
	root.add_child(body)
	var head = Node2D.new()
	head.name = "Head"
	head.position = head_at - BODY_AT
	body.add_child(head)
	var nodes = [body, head]
	var mouths: Array = m.layers.filter(func(l): return l.name.begins_with("mouth_"))
	# The nearer eye is the one with the wider opening.
	var open = {}
	for l in m.layers:
		if l.has("lid"):
			open[l.name.get_slice("_", 0)] = l.lid.corners[1] - l.lid.corners[0]
	var near: String = ("right" if open.right > open.left else "left") + "_iris"
	var z = 0
	for l in m.layers:
		var nm: String = l.name
		if nm.begins_with("mouth_") and nm != "mouth_0":
			continue                # the talking shapes are frames of the mouth
		z += 2
		var at = Vector2(l.x, l.y)
		var pivot = _v(l.pivot).floor()
		var in_head: bool = l.group == "head"
		var s = Sprite2D.new()
		s.name = nm.to_pascal_case()
		s.texture = load(dir + nm + ".png")
		s.centered = false
		s.position = pivot - (head_at if in_head else BODY_AT)
		s.offset = at - pivot
		s.z_index = z
		s.set_meta("depth", 0)      # the portrait's own shadows are in the layers
		if l.has("bend"):
			# The rig's breeze peaks at 2.25 times the amount.
			s.set_meta("bend", {"root_px": _v(l.bend.root) - at, "reach_px": l.bend.reach,
				"amount": l.bend.degrees / 2.25, "stiffness": 45.0})
		if l.name == "moustache":   # it curves with the mouth in a mood
			s.set_meta("smile", FACES[id].get("moustache", 1.0))
		if l.has("jaw"):            # a beard or tuft that drops as the mouth opens
			s.set_meta("jaw", l.jaw)
		if l.has("sway"):           # hangs and swings stiffly, like an earring
			s.set_meta("sway", l.sway.degrees)
			s.set_meta("period", l.sway.period)
		if l.has("lid"):
			var lid = {"left_px": l.lid.corners[0] - l.x, "right_px": l.lid.corners[1] - l.x, "skew": l.lid.skew, "drop_px": l.lid.drop}
			if l.lid.has("mask"):
				lid["mask"] = load(dir + l.lid.mask)
			s.set_meta("lid", lid)
		if l.has("gaze"):
			s.set_meta("gaze", _v(l.gaze))
			# Round by the end of a full glance. The far eye is foreshortened, so a little less so.
			var share: float = NEAR_ROUND if l.name == near else FAR_ROUND
			var wide: float = share * l.h / l.w
			if wide > 1.0:
				s.set_meta("gaze_round", {"width": wide, "at": absf(l.gaze[0]) * SETTINGS.gaze_range.x})
		if nm == "mouth_0":
			s.name = "Mouth"
			var frames: Array[Texture2D] = []
			var offsets: Array[Vector2] = []
			for q in mouths:
				frames.append(load(dir + q.name + ".png"))
				offsets.append(Vector2(q.x, q.y) - pivot)
			s.set_meta("frames", frames)
			s.set_meta("frame_offsets", offsets)
			s.set_meta("frame_weights", MOUTH_WEIGHTS)
		(head if in_head else body).add_child(s)
		nodes.append(s)
	for n in nodes:
		n.owner = root
	var packed = PackedScene.new()
	print(id, " pack ", packed.pack(root), " save ", ResourceSaver.save(packed, "res://ui/puppets/%s.tscn" % id))
	root.free()
