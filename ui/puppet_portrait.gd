## Paper puppets in the conversation view (Limner, Dec 6; Michael: "move the rig into the real
## game so I can see how it looks live"), and on the meeting's stage (ui/courtroom_stage.gd; Michael, Dec 29). For a character with a rig, the view shows the
## puppet's own viewport where the flat portrait goes:
##   PuppetPortrait.has(id)                 # a rig exists for this character
##   var host = PuppetPortrait.make(id)     # add it as a child, then show host.texture()
##   host.set_talking(on)                   # while a line is being revealed
##   host.set_mood(name)                    # the line's expression cue: the face eases into it
##   host.on_line()                         # a new line: sometimes a brow raise or a small nod
##   host.set_active(on)                    # off while the view is hidden: no rendering
##   host.set_reduced_motion(on)            # the setting changed mid-conversation
## Characters without a rig keep their flat portraits.
## Presentation only: the gestures draw from the host's own RNG, seeded by the character id,
## never the game's. Reduced motion (the game's setting) keeps only blinks, the mouth
## and the face's moods.
## Cost: one SubViewport of 768x1152 while a conversation with a rigged character is open; about
## 40 sprites, half of them casting a soft shadow (a 9-tap blur each).
extends Node

const GameSettings = preload("res://ui/game_settings.gd")

const SCENES = {"constance": "res://ui/puppets/constance.tscn", "agnes": "res://ui/puppets/agnes.tscn",
	"edda": "res://ui/puppets/edda.tscn", "nisha": "res://ui/puppets/nisha.tscn",
	"jory": "res://ui/puppets/jory.tscn", "merrin": "res://ui/puppets/merrin.tscn", "lian": "res://ui/puppets/lian.tscn",
	"dorian": "res://ui/puppets/dorian.tscn", "isolde": "res://ui/puppets/isolde.tscn",
	"greta": "res://ui/puppets/greta.tscn", "odette": "res://ui/puppets/odette.tscn", "kiran": "res://ui/puppets/kiran.tscn",
	"bart": "res://ui/puppets/bart.tscn", "fenwick": "res://ui/puppets/fenwick.tscn", "hollis": "res://ui/puppets/hollis.tscn"}
const CANVAS = Vector2(1024, 1536)
const RENDER_SCALE = 0.75
## How often a new line comes with a gesture, and which suit each mood: [name, weight]. Sparingly, so
## they don't turn into a tic; someone grieving keeps still (Michael, Dec 24).
const GESTURE_CHANCE = 0.25
const GESTURE_WEIGHTS = {"neutral": [["nod", 0.5], ["brows", 0.5]], "warm": [["nod", 0.6], ["brows", 0.4]],
	"harsh": [["nod", 1.0]], "concerned": [["brows", 1.0]], "sorrowful": []}

var id = ""
var viewport: SubViewport
var puppet: Node2D
var rng = RandomNumberGenerator.new()


static func has(person_id: String) -> bool:
	return SCENES.has(person_id) and ResourceLoader.exists(SCENES[person_id])


static func make(person_id: String, reduced = null) -> Node:
	var host = load("res://ui/puppet_portrait.gd").new()
	host.name = "Puppet_" + person_id
	host._build(person_id, GameSettings.reduced_motion() if reduced == null else bool(reduced))
	return host


func _build(person_id: String, reduced: bool) -> void:
	id = person_id
	rng.seed = hash("puppet:" + person_id)
	viewport = SubViewport.new()
	viewport.size = Vector2i(CANVAS * RENDER_SCALE)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	puppet = load(SCENES[person_id]).instantiate()
	puppet.scale = Vector2.ONE * RENDER_SCALE
	viewport.add_child(puppet)
	puppet.set_reduced_motion(reduced)


func set_reduced_motion(on: bool) -> void:
	if puppet != null:
		puppet.set_reduced_motion(on)
		if on:
			puppet.gesture = ""   # one already playing stops

func texture() -> Texture2D:
	return viewport.get_texture()


func set_talking(on: bool) -> void:
	if puppet != null:
		puppet.talking = on


func set_mood(mood: String) -> void:
	if puppet != null:
		puppet.set_mood(mood)


func on_line() -> void:
	if puppet == null or not puppet.line_gestures or rng.randf() >= GESTURE_CHANCE:
		return
	var fitting: Array = GESTURE_WEIGHTS[puppet.mood]
	if fitting.is_empty():
		return
	var w := PackedFloat32Array(fitting.map(func(g): return g[1]))
	puppet.play_gesture(fitting[rng.rand_weighted(w)][0])


func set_active(on: bool) -> void:
	if viewport == null:
		return
	var mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	if viewport.render_target_update_mode != mode:
		viewport.render_target_update_mode = mode
	if puppet != null and puppet.is_processing() != on:
		puppet.set_process(on)
