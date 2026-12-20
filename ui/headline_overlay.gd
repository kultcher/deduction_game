## Nonmodal presentation only. Settings overrides: [headline.dawn], size=44,
## colour=Color(1, .8, .3, 1), duration=2.6 (and the same keys for every kind).
## A time transition (dawn, afternoon, evening, the town meeting, nightfall) comes in on paper
## clouds (Michael, Dec 20; ui/fx/cloud_veil.gd): the clouds fade in clustered and drifting
## slowly, the text fades in, holds about a second and fades, then the clouds part and fade as
## they go. About 2.6 s in all (Michael: "2-3 seconds"); a click fast-forwards to the parting,
## and a second click moves on.
## Every other headline (a death, a nomination, someone on the block, ...) is the plain one: its
## text at once, for its own time, and a click moves on (Michael, Dec 20, from his playtest:
## clouds for time transitions only, for now).
## The clouds hold back while anything else covers the map, an NPC approaching say: see
## `clouds_allowed` (Michael, Dec 20, from his playtest). The text still shows.
extends Control
const Sfx = preload("res://ui/sfx.gd")
const CloudVeil = preload("res://ui/fx/cloud_veil.gd")
const TEXT_IN = [0.1, 0.35]   # the text fades in, just after the clouds start
const TEXT_OUT = 0.25         # the text fades out over this, just before the clouds part
const PART = 0.9              # the clouds part and fade over the headline's last stretch
## The headlines that come in on clouds: the time transitions. "phase" heads the afternoon, the
## evening and the town meeting (game.gd, game_meeting.gd).
const CLOUDED = ["dawn", "nightfall", "phase"]
const DEFAULT_STYLES = {
	# The time transitions run 2.6 s, the cloud animation's length (Michael, Dec 20). The rest are
	# back to their plain 5 s (Michael, Dec 20, from his playtest); the ending keeps its 7 s hold.
	"dawn": {"size": 44, "colour": Color("e9bc55"), "duration": 2.6},
	"nightfall": {"size": 44, "colour": Color("8dbaf1"), "duration": 2.6},
	"phase": {"size": 26, "colour": Color("e9bc55"), "duration": 2.6},
	"death": {"size": 36, "colour": Color("ec7373"), "duration": 5.0},
	"quiet": {"size": 36, "colour": Color("91cfa4"), "duration": 5.0},
	"nomination": {"size": 32, "colour": Color("eeb55d"), "duration": 5.0},
	"block": {"size": 32, "colour": Color("eeb55d"), "duration": 5.0},
	"execution": {"size": 40, "colour": Color("e65065"), "duration": 5.0},
	"martyr": {"size": 40, "colour": Color("e9bc55"), "duration": 5.0},
	"curse": {"size": 40, "colour": Color("c493eb"), "duration": 5.0},
	"totem": {"size": 36, "colour": Color("91cfa4"), "duration": 5.0},
	"ward": {"size": 36, "colour": Color("91cfa4"), "duration": 5.0},
	"ending": {"size": 44, "colour": Color("e9bc55"), "duration": 7.0}}
var styles: Dictionary = DEFAULT_STYLES.duplicate(true)
var pending: Array = []
var current: Dictionary = {}
var remaining = 0.0
var elapsed: float = 0.0      # how far into the current headline (its animation's clock)
var reduced_motion: bool = false:
	set(on):
		reduced_motion = on
		if veil != null:
			veil.reduced_motion = on
var veil: Control             # the paper clouds behind the text
var _rect := Rect2()          # the room the headline centres in
var title: Label
var subtitle: Label
var box: VBoxContainer
## Headlines centre on this rect (the map) when the provider returns one; with no rect
## (the map is not showing) they stay centred on the screen.
var center_rect_provider: Callable
## Returns false while another layer covers the map (an NPC approaching, a conversation, the case
## board, a cutscene): the clouds hold back then, and only the text shows. Unset: always allowed.
var clouds_allowed: Callable

## Whether this headline comes in on clouds: a time transition (Michael, Dec 20).
static func clouded(event: Dictionary) -> bool:
	return str(event.get("kind", "")) in CLOUDED

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	load_styles()
	veil = CloudVeil.new()
	veil.reduced_motion = reduced_motion
	veil.visible = false
	add_child(veil)
	box = VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	_layout_box()
	title = Label.new()
	subtitle = Label.new()
	for label in [title, subtitle]:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
		label.add_theme_constant_override("shadow_offset_x", 2)
		label.add_theme_constant_override("shadow_offset_y", 2)
		# A dark edge so the light text reads over the pale clouds.
		label.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.05, 0.9))
		label.add_theme_constant_override("outline_size", 8)
		box.add_child(label)
	subtitle.add_theme_font_size_override("font_size", 22)
	visible = false

func load_styles(path: String = "user://settings.cfg") -> void:
	styles = DEFAULT_STYLES.duplicate(true)
	var cfg = ConfigFile.new()
	if cfg.load(path) != OK:
		return
	for kind in styles:
		var section: String = "headline." + kind
		var font_size = cfg.get_value(section, "size", styles[kind].size)
		var seconds = cfg.get_value(section, "duration", styles[kind].duration)
		var colour = cfg.get_value(section, "colour", styles[kind].colour)
		if font_size is int or font_size is float:
			styles[kind].size = clampi(int(font_size), 8, 100)
		if seconds is int or seconds is float:
			styles[kind].duration = clampf(float(seconds), 0.05, 60.0)
		if colour is Color:
			styles[kind].colour = colour
		elif colour is String:
			styles[kind].colour = Color.from_string(colour, styles[kind].colour)

func _layout_box() -> void:
	if box == null:
		return
	var rect := Rect2(Vector2.ZERO, size)
	if center_rect_provider.is_valid():
		var provided = center_rect_provider.call()
		if provided is Rect2 and provided.size.x > 0.0 and provided.size.y > 0.0:
			rect = provided
	_rect = rect
	box.offset_left = rect.position.x + 35.0
	box.offset_right = rect.end.x - size.x - 35.0
	box.offset_top = rect.position.y
	box.offset_bottom = rect.end.y - size.y

func enqueue(event: Dictionary) -> void:
	pending.append(event.duplicate(true))
	if current.is_empty():
		skip()

func clear() -> void:
	pending.clear()
	current = {}
	remaining = 0.0
	elapsed = 0.0
	visible = false

func skip() -> void:
	if pending.is_empty():
		clear()
		return
	current = pending.pop_front()
	_layout_box()
	var style: Dictionary = styles.get(current.get("kind", "phase"), styles.phase)
	remaining = style.duration
	elapsed = 0.0
	title.text = current.text
	title.add_theme_font_size_override("font_size", style.size)
	title.add_theme_color_override("font_color", style.colour)
	subtitle.text = current.get("subtitle", "")
	subtitle.visible = not subtitle.text.is_empty()
	subtitle.add_theme_color_override("font_color", style.colour)
	visible = true
	_pose()
	var bell: String = bell_for(current)
	if bell != "":
		Sfx.cue(self, bell)

## The bell or ambience a headline plays as it appears (sfx catalog §5; Michael, Dec 19): Dawn,
## Afternoon, Evening, Nightfall, and the town meeting being called (game_meeting.gd heads it "Day N: the town meeting").
static func bell_for(event: Dictionary) -> String:
	var kind: String = str(event.get("kind", ""))
	if kind in ["dawn", "nightfall"]:
		return kind
	# The meeting's staff (catalog §6; Michael, Dec 20): one strike for a nomination, two quick
	# ones for someone going on the block.
	if kind == "ending":   # "Victory" or "Defeat" (game_screens.gd)
		return "won" if str(event.get("text", "")) == "Victory" else "lost"
	if kind == "nomination":
		return "nominate"
	if kind == "block":
		return "block"
	if kind == "phase" and str(event.get("text", "")).ends_with("the town meeting"):
		return "meeting"
	# The day's other phases are headed "Day N, Afternoon" / "Day N, Evening" (game_conversation.gd):
	# birdsong and crickets mark them (Michael, Dec 19).
	if kind == "phase" and str(event.get("text", "")).ends_with(", Afternoon"):
		return "afternoon"
	if kind == "phase" and str(event.get("text", "")).ends_with(", Evening"):
		return "evening"
	return ""

func _process(delta: float) -> void:
	if current.is_empty():
		return
	_layout_box()
	var duration: float = styles.get(current.get("kind", "phase"), styles.phase).duration
	# Keep the queue moving, but give a default notice at least three real seconds.
	# Shorter explicit settings overrides remain shorter.
	var speed = minf(2.0, maxf(1.0, duration / 3.0)) if pending.size() > 2 else 1.0
	elapsed += delta * speed
	remaining = duration - elapsed
	if remaining <= 0.0:
		skip()
	else:
		_pose()

## When the clouds start to part, for the current headline.
func part_at() -> float:
	var duration: float = styles.get(current.get("kind", "phase"), styles.phase).duration
	return maxf(TEXT_IN[1] + TEXT_OUT, duration - PART)

## The text and the clouds at this moment of the headline.
func _pose() -> void:
	if current.is_empty():
		return
	if not clouded(current):
		# The plain headline: its text at once, no clouds.
		box.modulate.a = 1.0
		veil.visible = false
		return
	var parting: float = part_at()
	var t_in: float = clampf((elapsed - TEXT_IN[0]) / (TEXT_IN[1] - TEXT_IN[0]), 0.0, 1.0)
	var t_out: float = clampf((elapsed - (parting - TEXT_OUT)) / TEXT_OUT, 0.0, 1.0)
	box.modulate.a = t_in * (1.0 - t_out)
	if clouds_allowed.is_valid() and not clouds_allowed.call():
		veil.visible = false
		return
	veil.layout(_rect.get_center(), minf(_rect.size.x, 1100.0) * 0.9)
	veil.set_t(elapsed, parting)

func _input(event: InputEvent) -> void:
	if not current.is_empty() and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		# A click fast-forwards: to the text fading and the clouds parting, then, if they are
		# already parting, on to the next headline (Michael, Dec 20). Never accept the event:
		# its ordinary target still receives the click.
		# A plain headline just moves on, as it always did.
		var fade_from: float = part_at() - TEXT_OUT
		if clouded(current) and elapsed < fade_from:
			var duration: float = styles.get(current.get("kind", "phase"), styles.phase).duration
			elapsed = fade_from
			remaining = duration - elapsed
			_pose()
		else:
			skip()
