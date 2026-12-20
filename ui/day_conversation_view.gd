## Daytime conversation presentation, layered over the live map.
extends Control

const C = preload("res://sim/content.gd")
const UITheme = preload("res://ui/theme.gd")
const Formatter = preload("res://ui/text_formatter.gd")
const Renderer = preload("res://ui/rich_text_renderer.gd")
const FormattedLabel = preload("res://ui/formatted_text_label.gd")
const VNPortraits = preload("res://ui/vn_portraits.gd")
const PuppetPortrait = preload("res://ui/puppet_portrait.gd")
const GameScript = preload("res://game/game.gd")
const EXPRESSIONS = VNPortraits.EXPRESSIONS
const FADE_SECONDS = 0.15
const PORTRAIT_FRAME = [0.01, 0.02, 0.48, 1.0]   # anchors: left, top, right, bottom
const ITEM_FRAME = [0.07, 0.12, 0.42, 0.72]      # an object sits level with the speech bubble
const REVEAL_PER_SECOND = 90.0
## The speaker's name: its size, as a serif size the headline face matches (UITheme.headline_size),
## and the rule under it (Michael, Dec 19).
const NAME_SIZE = 28
const NAME_RULE_SIZE = Vector2(180, 2)
const NAME_RULE_COLOR = Color("bd8748")
## A light blur (about 2 px at 1080p), dimmed and warmed, darker towards the edges.
const SCENERY_SHADER = """shader_type canvas_item;
uniform float blur = 1.6;
uniform float dim = 0.7;
void fragment() {
	vec3 sum = vec3(0.0);
	for (int x = -2; x <= 2; x++) {
		for (int y = -2; y <= 2; y++) {
			sum += texture(TEXTURE, UV + vec2(float(x), float(y)) * TEXTURE_PIXEL_SIZE * blur).rgb;
		}
	}
	vec2 d = UV - vec2(0.5);
	float vignette = 1.0 - smoothstep(0.35, 0.85, length(d * vec2(1.0, 1.3)));
	COLOR = vec4(sum / 25.0 * dim * (0.78 + 0.22 * vignette) * vec3(1.03, 0.98, 0.92), 1.0);
}"""

## The interior art for a location id, or "" where there's none (homes, crime scenes).
static func scenery_path(loc: String) -> String:
	if loc == "" or loc.begins_with("home_") or loc.begins_with("scene_"):
		return ""
	return "art/interiors_poc/%s-papercraft-v1" % loc.replace("_", "-")

var formatter = Formatter.new()
var renderer = Renderer.new()
var portrait: TextureRect
var previous_portrait: TextureRect
var portrait_tween: Tween
## A paper puppet in the portrait's place, for a character with a rig (ui/puppet_portrait.gd).
var puppet_host: Node
## Reduced motion, once main has told the view (null until then: the saved setting decides).
var reduced_motion = null
var speaker: Label
var name_rule: ColorRect   # the short gold rule under the speaker's name
var speech: FormattedLabel
var reveal_hint: Label
var reveal_position = 0.0
var reveal_total = 0
var controls: HFlowContainer
var action_hint: Label
var person_id = ""
var lines: Array = []
## The room the talk happens in (Nov 8): a papercraft interior behind the portrait for the
## town's buildings, softened and dimmed so the portrait reads first. Homes, crime scenes and
## anywhere without art keep the blurred map.
var scenery: TextureRect
var map_blur: ColorRect
var location = ""

var _built: bool = false
var _frame: Array = PORTRAIT_FRAME

func _ready() -> void:
	_build()

## Build the child nodes once. Public entry points call this too, so the view works even
## before it enters a running tree (headless tests, or a caller that begins it early).
func _build() -> void:
	if _built:
		return
	_built = true
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clip_contents = true
	var backdrop = ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader = Shader.new()
	shader.code = """shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
void fragment() {
	vec3 sum = vec3(0.0);
	for (int x = -3; x <= 3; x++) {
		for (int y = -3; y <= 3; y++) {
			sum += texture(screen_tex, SCREEN_UV + vec2(float(x), float(y)) * SCREEN_PIXEL_SIZE * 3.0).rgb;
		}
	}
	COLOR = vec4(sum / 49.0 * 0.57, 1.0);
}"""
	var material = ShaderMaterial.new()
	material.shader = shader
	backdrop.material = material
	add_child(backdrop)
	map_blur = backdrop
	scenery = TextureRect.new()
	scenery.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scenery.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scenery.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	scenery.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var soft = Shader.new()
	soft.code = SCENERY_SHADER
	var soft_material = ShaderMaterial.new()
	soft_material.shader = soft
	scenery.material = soft_material
	scenery.hide()
	add_child(scenery)
	portrait = TextureRect.new()
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.anchor_left = 0.01
	portrait.anchor_top = 0.02
	portrait.anchor_right = 0.48
	portrait.anchor_bottom = 1.0
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(portrait)
	previous_portrait = TextureRect.new()
	previous_portrait.expand_mode = portrait.expand_mode
	previous_portrait.stretch_mode = portrait.stretch_mode
	previous_portrait.anchor_left = portrait.anchor_left
	previous_portrait.anchor_top = portrait.anchor_top
	previous_portrait.anchor_right = portrait.anchor_right
	previous_portrait.anchor_bottom = portrait.anchor_bottom
	previous_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	previous_portrait.hide()
	add_child(previous_portrait)
	resized.connect(_seat_portrait)
	var bubble = PanelContainer.new()
	bubble.anchor_left = 0.47
	bubble.anchor_top = 0.12
	bubble.anchor_right = 0.98
	bubble.anchor_bottom = 0.69
	var style = StyleBoxFlat.new()
	style.bg_color = Color("f3e4c2")
	style.border_color = Color("bd8748")
	style.set_border_width_all(3)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(14)
	bubble.add_theme_stylebox_override("panel", style)
	bubble.gui_input.connect(_on_dialogue_input)
	add_child(bubble)
	var content = VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	bubble.add_child(content)
	# The speaker's name centred in the header face, a step larger, over a short gold rule,
	# like a title on a card (Michael, Dec 19, option B of Limner's mock-up).
	speaker = Label.new()
	speaker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.set_headline(speaker, NAME_SIZE)
	content.add_child(speaker)
	name_rule = ColorRect.new()
	name_rule.color = NAME_RULE_COLOR
	name_rule.custom_minimum_size = NAME_RULE_SIZE
	name_rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	name_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(name_rule)
	speech = FormattedLabel.new()
	speech.size_flags_vertical = Control.SIZE_EXPAND_FILL
	speech.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speech.scroll_active = true
	speech.gui_input.connect(_on_dialogue_input)
	content.add_child(speech)
	reveal_hint = Label.new()
	reveal_hint.text = "Click dialogue to show all"
	reveal_hint.add_theme_font_size_override("font_size", 14)
	reveal_hint.add_theme_color_override("font_color", Color("795b42"))
	reveal_hint.mouse_filter = Control.MOUSE_FILTER_PASS
	content.add_child(reveal_hint)
	var control_scroll = ScrollContainer.new()
	control_scroll.anchor_left = 0.47
	control_scroll.anchor_top = 0.71
	control_scroll.anchor_right = 0.98
	control_scroll.anchor_bottom = 0.99
	control_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(control_scroll)
	var action_content = VBoxContainer.new()
	action_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	control_scroll.add_child(action_content)
	action_hint = Label.new()
	action_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	action_hint.add_theme_font_size_override("font_size", 15)
	action_hint.add_theme_color_override("font_color", Color(0.65, 0.65, 0.7))
	action_hint.hide()
	action_content.add_child(action_hint)
	controls = HFlowContainer.new()
	controls.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_theme_constant_override("h_separation", 6)
	controls.add_theme_constant_override("v_separation", 5)
	action_content.add_child(controls)

func set_action_hint(text: String) -> void:
	_build()
	action_hint.text = text
	action_hint.visible = not text.is_empty()

func begin(id: String, name: String) -> void:
	_build()
	person_id = id
	lines.clear()
	_stop_portrait_fade()
	_portrait_frame(PORTRAIT_FRAME)
	_set_puppet(id)
	portrait.texture = puppet_host.texture() if puppet_host != null else _expression_texture(id, "neutral")
	_seat_portrait()
	speaker.text = name
	name_rule.visible = name != ""
	speaker.add_theme_color_override("font_color", UITheme.ink_of(C.npc_color(id)))
	_render()

## Put the conversation in a room: the location's interior if there is art for it,
## otherwise the blurred map behind.
func set_location(loc: String) -> void:
	_build()
	location = loc
	var rel := scenery_path(loc)
	var tex = UITheme.tex(rel) if rel != "" else null
	scenery.texture = tex
	scenery.visible = tex != null
	map_blur.visible = tex == null

## Item mode: an object (a crime-scene trace) where the portrait goes, with its text in the
## speech bubble. No speaker, so expressions and speech events are ignored until `begin`.
## A null texture leaves the portrait slot empty (art not drawn yet).
func show_item(title: String, texture: Texture2D, text: String) -> void:
	_build()
	person_id = ""
	_stop_portrait_fade()
	_set_puppet("")
	_portrait_frame(ITEM_FRAME)
	portrait.texture = texture
	speaker.text = title
	name_rule.visible = title != ""
	speaker.add_theme_color_override("font_color", UITheme.color("ink"))
	lines = [text]
	_render()

func _portrait_frame(frame: Array) -> void:
	_frame = frame
	for r in [portrait, previous_portrait]:
		if r == null:
			continue
		r.anchor_left = frame[0]
		r.anchor_top = frame[1]
		r.anchor_right = frame[2]
		r.anchor_bottom = frame[3]
	_seat_portrait()

## Seat a speaker's portrait on the bottom edge, flush with the window below (Michael,
## Dec 19). The portrait box is wider than tall art fills, and the art centred in it hung a
## few pixels above the edge; the box's top comes down to the art's height instead, so it
## fills the box and stands on the bottom. An item keeps its centred frame.
func _seat_portrait() -> void:
	for r in [portrait, previous_portrait]:
		if r == null:
			continue
		r.offset_top = 0.0
		if _frame != PORTRAIT_FRAME or r.texture == null:
			continue
		var art: Vector2 = r.texture.get_size()
		var box := Vector2((_frame[2] - _frame[0]) * size.x, (_frame[3] - _frame[1]) * size.y)
		if art.x <= 0.0 or art.y <= 0.0 or box.x <= 0.0 or box.y <= 0.0:
			continue
		r.offset_top = box.y - art.y * minf(box.x / art.x, box.y / art.y)

## The speaker's puppet, made or kept; none for an item or a character without a rig.
func _set_puppet(id: String) -> void:
	if puppet_host != null and puppet_host.id == id:
		return
	if puppet_host != null:
		puppet_host.queue_free()
		puppet_host = null
	if id != "" and PuppetPortrait.has(id):
		puppet_host = PuppetPortrait.make(id, reduced_motion)
		add_child(puppet_host)

## Reduced motion changed (More or Settings): the puppet showing now, and any made later.
func set_reduced_motion(on: bool) -> void:
	reduced_motion = on
	if puppet_host != null:
		puppet_host.set_reduced_motion(on)

func _expression_texture(id: String, expression: String) -> Texture2D:
	return VNPortraits.texture(id, expression)

## Presentation only: callers supply a public expression cue, not hidden game state.
func set_expression(expression: String) -> void:
	_build()
	if puppet_host != null:
		return   # a puppet has no expressions yet
	var texture = _expression_texture(person_id, expression)
	if portrait.texture == texture:
		return
	_stop_portrait_fade()
	previous_portrait.texture = portrait.texture
	portrait.texture = texture
	_seat_portrait()
	if not is_visible_in_tree() or previous_portrait.texture == null:
		return
	previous_portrait.modulate.a = 1.0
	previous_portrait.show()
	portrait_tween = create_tween()
	portrait_tween.tween_property(previous_portrait, "modulate:a", 0.0, FADE_SECONDS)
	portrait_tween.tween_callback(previous_portrait.hide)

func _stop_portrait_fade() -> void:
	if portrait_tween != null and portrait_tween.is_valid():
		portrait_tween.kill()
	if previous_portrait != null:
		previous_portrait.hide()

func consume(events: Array) -> void:
	_build()
	var spoken: Array = []
	var expression = "neutral"
	var strength = 0
	for event in events:
		if event.get("k") == "speech" and event.get("speaker") == person_id:
			spoken.append(str(event.get("text", "")) + GameScript.burden_tag(event))
			var cue: String = event.get("expression", "")
			var cue_strength = int(event.get("expression_strength", 1))
			if cue in EXPRESSIONS and cue != "neutral" and cue_strength > 0 and cue_strength >= strength:
				expression = cue
				strength = cue_strength
	if not spoken.is_empty():
		lines = spoken
		set_expression(expression)
		_render()
		if puppet_host != null:
			puppet_host.on_line()

func _render() -> void:
	speech.reset_hover()
	speech.clear()
	var text = "\n\n".join(PackedStringArray(lines))
	renderer.append_to(speech, formatter.format_text(text, {
		"surface": "paper", "speaker_id": person_id, "font_size": 20, "icon_size": 20}))
	reveal_total = speech.get_total_character_count()
	reveal_position = 0.0
	if lines.is_empty():
		reveal_all()
	else:
		speech.visible_characters = 0
		reveal_hint.visible = reveal_total > 0

func _process(delta: float) -> void:
	if puppet_host != null:
		# She talks while her line is being revealed, and the puppet rests while the view is hidden.
		puppet_host.set_active(is_visible_in_tree())
		puppet_host.set_talking(speech != null and speech.visible_characters >= 0 and speech.visible_characters < reveal_total)
	if is_visible_in_tree() and speech != null and speech.visible_characters >= 0 and speech.visible_characters < reveal_total:
		reveal_position = minf(float(reveal_total), reveal_position + delta * REVEAL_PER_SECOND)
		speech.visible_characters = int(reveal_position)
		if speech.visible_characters >= reveal_total:
			reveal_hint.hide()

func reveal_all() -> void:
	_build()
	reveal_position = float(reveal_total)
	speech.visible_characters = -1
	reveal_hint.hide()

func _on_dialogue_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not speech.manual_under_pointer:
			reveal_all()
