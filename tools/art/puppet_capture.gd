## Records a paper puppet (ui/paper_puppet.gd) in the conversation view, as PNG frames, for
## judging motion by eye (Limner). Not a test.
##   xvfb-run -a godot --path . --rendering-driver opengl3 --script res://tools/art/puppet_capture.gd -- \
##       <out_dir> [stepped|smooth|still] [seconds] [scene] [speaker id] [quiet]
## "quiet" leaves her silent throughout (a puppet with no mouth shapes yet); "gestures" has her
## talk in four bursts and play its gestures (ui/paper_puppet.gd play_gesture), named on
## screen as it plays.
## She talks from 1 s to 4 s and from 5.5 s to 7.5 s. Deterministic: 1/30 s a frame. No simulation.
extends SceneTree

const ConversationView = preload("res://ui/day_conversation_view.gd")
const DEFAULT_SCENE = "res://ui/puppets/constance.tscn"
const SIZE = Vector2i(1600, 900)
const FPS = 30.0
const RENDER_SCALE = 0.6
const LINE = "Thou wert at the mill the second night? Then thou saw'st what I saw, and said nothing of it."
const TALK = [[1.0, 4.0], [5.5, 7.5]]
const DEMO_TALK = [[0.6, 3.0], [4.2, 6.6], [8.2, 10.8], [12.4, 14.4]]
const DEMO_GESTURES = [[1.3, "nod"], [4.6, "brows"], [8.8, "nod"], [12.9, "brows"]]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out_dir: String = args[0] if args.size() > 0 else "user://paper_puppet_frames"
	var mode: String = args[1] if args.size() > 1 else "stepped"
	var seconds: float = float(args[2]) if args.size() > 2 else 9.0
	var scene: String = args[3] if args.size() > 3 else DEFAULT_SCENE
	var speaker: String = args[4] if args.size() > 4 else "constance"
	var quiet: bool = args.size() > 5 and args[5] == "quiet"
	var demo: bool = args.size() > 5 and args[5] == "gestures"
	var played = {}
	DirAccess.make_dir_recursive_absolute(out_dir)
	root.size = SIZE
	var view = ConversationView.new()
	root.add_child(view)
	view.set_process(false)
	view.set_location("mill")
	view.begin(speaker, speaker.capitalize())
	view.consume([{"k": "speech", "speaker": speaker, "text": LINE}])
	var puppet: Node2D
	if view.puppet_host != null and scene == DEFAULT_SCENE:
		puppet = view.puppet_host.puppet   # the view's own (ui/puppet_portrait.gd)
		puppet.gesture = ""                # the film plays its own gestures
	else:
		# Another rig: its own transparent viewport, shown where the portrait goes.
		var vp = SubViewport.new()
		vp.size = Vector2i(Vector2(1024, 1536) * RENDER_SCALE)
		vp.transparent_bg = true
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(vp)
		puppet = load(scene).instantiate()
		puppet.scale = Vector2.ONE * RENDER_SCALE
		vp.add_child(puppet)
		view.portrait.texture = vp.get_texture()
	# After adding it: Godot turns a node's processing back on when it enters the tree, and
	# then the puppet ran on the real clock as well as the film's (about 5x too fast; Dec 6).
	puppet.set_process(false)
	puppet.stepped = mode == "stepped"
	var label = Label.new()
	label.position = Vector2(16, 8)
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	root.add_child(label)
	for _i in range(3):
		await process_frame
	var frames = int(seconds * FPS)
	for f in range(frames):
		var t = f / FPS
		# The view first: it reveals the text, and sets the puppet talking and running on the
		# real clock, both of which the film then overrides.
		view._process(1.0 / FPS)
		puppet.set_process(false)
		var talk_windows: Array = DEMO_TALK if demo else TALK
		puppet.talking = not quiet and talk_windows.any(func(w): return t >= w[0] and t < w[1])
		if demo:
			for g in DEMO_GESTURES:
				if t >= g[0] and not played.has(g[0]):
					played[g[0]] = true
					puppet.play_gesture(g[1])
		if mode != "still":
			puppet.advance(1.0 / FPS)
		label.text = "paper puppet (%s)%s%s" % [mode, "   talking" if puppet.talking else "", ("   " + puppet.gesture) if demo and puppet.gesture != "" else ""]
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/f%04d.png" % [out_dir, f])
	print("saved %d frames (%s) to %s; puppet clock %.2f s for %.2f s of film" % [frames, mode, out_dir, puppet.t, frames / FPS])
	quit()
