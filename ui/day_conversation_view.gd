## Daytime conversation presentation, layered over the live map.
extends Control

const C = preload("res://sim/content.gd")
const UITheme = preload("res://ui/theme.gd")
const Formatter = preload("res://ui/text_formatter.gd")
const Renderer = preload("res://ui/rich_text_renderer.gd")
const FormattedLabel = preload("res://ui/formatted_text_label.gd")
const VNPortraits = preload("res://ui/vn_portraits.gd")
const PuppetPortrait = preload("res://ui/puppet_portrait.gd")
const CardList = preload("res://ui/card_list.gd")
const CardFiling = preload("res://ui/fx/card_filing.gd")
const GameSettings = preload("res://ui/game_settings.gd")
const HintCaption = preload("res://ui/hint_caption.gd")
const OptionFit = preload("res://ui/option_fit.gd")
const Firelight = preload("res://ui/firelight.gd")
const EXPRESSIONS = VNPortraits.EXPRESSIONS
const FADE_SECONDS = 0.15
const PORTRAIT_FRAME = [0.01, 0.02, 0.48, 1.0]   # anchors: left, top, right, bottom
const ITEM_FRAME = [0.07, 0.12, 0.42, 0.72]      # an object sits level with the speech bubble
const REVEAL_PER_SECOND = 90.0
## The speaker's name: its size, as a serif size the headline face matches (UITheme.headline_size),
## and the rule under it (Michael, Dec 19).
const NAME_SIZE = 28
## Between the lines someone says in a row, here and in the town meeting: an empty line (Michael, Dec 31).
const LINE_GAP = "\n\n"
## How much of the panel's height the options have, and how much they may take from the paper above when they need more:
## on a small screen even the usual ones do.
const OPTIONS_SHARE = 0.28
const OPTIONS_SHARE_MOST = 0.42
const OPTIONS_GAP = 0.02
const NAME_RULE_SIZE = Vector2(180, 2)
const NAME_RULE_COLOR = Color("bd8748")
## The card a line files, shown on the dialogue paper's lower-right corner (Michael, Dec 20,
## option A of the mock-up): the board's card paper, a little turned, with its number and kind.
## Its size, its overhang past the paper's corner, its turn, and how many cards fan behind it.
const CARD_ROOM_SLACK := 10.0   # the paper's own margin clears this much, less the cards' tilt
const CARD_TAG_SIZE = Vector2(138, 92)
const CARD_TAG_OVERHANG = Vector2(13, 8)
const CARD_TAG_TURN = -7.0
const CARD_TAG_FAN = 3
const CARD_TAG_INK = Color("50204a")
## A light blur (about 2 px at 1080p), dimmed and warmed, darker towards the edges.
const SCENERY_SHADER = """shader_type canvas_item;
uniform float blur = 1.6;
uniform float dim = 0.7;
//FIRE
void fragment() {
	vec3 sum = vec3(0.0);
	for (int x = -2; x <= 2; x++) {
		for (int y = -2; y <= 2; y++) {
			sum += texture(TEXTURE, UV + vec2(float(x), float(y)) * TEXTURE_PIXEL_SIZE * blur).rgb;
		}
	}
	vec2 d = UV - vec2(0.5);
	float vignette = 1.0 - smoothstep(0.35, 0.85, length(d * vec2(1.0, 1.3)));
	vec3 base = sum / 25.0 * dim * (0.78 + 0.22 * vignette) * vec3(1.03, 0.98, 0.92);
	COLOR = vec4(lit(sum / 25.0, UV, base), 1.0);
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
var paper: PanelContainer             # the dialogue's own sheet, above the options
var options_scroll: ScrollContainer   # holds the options, in the column beside the portrait
var action_hint: Label
var person_id = ""
var lines: Array = []
## The cards the shown line filed, newest last, and how to look one up by number (set by main).
var line_cards: Array = []
var _card_lines: Array = []       # for each of line_cards, the line it was filed after
var card_info: Callable
var case_script: Callable   # -> the case's script, for the hint caption's gifts on it
## Where a filed card flies: returns the Case board button (or null to fade in place).
var file_target: Callable
var _flight_layer: CanvasLayer   # the filed card flies here, above the conversation
var card_tag: Control
var card_room: Control   # the space they take, while a line has cards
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

## What one speech event says, with a gap between the reports in it (Mind.say_all), as there is between two lines.
static func spaced(event: Dictionary) -> String:
	return LINE_GAP.join(PackedStringArray(event.get("parts", [event.get("text", "")])))

## The name over its gold rule, as [label, rule]: the town meeting's window has the same (Michael, Dec 31).
static func name_plate() -> Array:
	var name_label = Label.new()
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.set_headline(name_label, NAME_SIZE)
	var rule = ColorRect.new()
	rule.color = NAME_RULE_COLOR
	rule.custom_minimum_size = NAME_RULE_SIZE
	rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return [name_label, rule]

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
	soft.code = SCENERY_SHADER.replace("//FIRE", Firelight.ROOM_SHADER)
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
	resized.connect(func(): _share_height.call_deferred())
	var bubble = PanelContainer.new()
	paper = bubble
	bubble.anchor_left = 0.47
	bubble.anchor_top = 0.12
	bubble.anchor_right = 0.98
	bubble.anchor_bottom = 0.99 - OPTIONS_SHARE - OPTIONS_GAP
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
	var plate: Array = name_plate()
	speaker = plate[0]
	name_rule = plate[1]
	content.add_child(speaker)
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
	# Room at the paper's foot for the cards a line files, so a long speech scrolls above them
	# instead of running underneath (Michael, Dec 22; playtest 32927).
	card_room = Control.new()
	card_room.name = "CardRoom"
	card_room.custom_minimum_size.y = maxf(0.0, CARD_TAG_SIZE.y - CARD_TAG_OVERHANG.y - CARD_ROOM_SLACK)
	card_room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_room.hide()
	content.add_child(card_room)
	_build_card_tag()
	var control_scroll = ScrollContainer.new()
	control_scroll.anchor_left = 0.47
	control_scroll.anchor_top = 0.99 - OPTIONS_SHARE
	control_scroll.anchor_right = 0.98
	control_scroll.anchor_bottom = 0.99
	control_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	# The scrollbar's room is always kept: if it came and went, the options would wrap differently each time and need a
	# different height, which could go round for ever and crash (Claude-Bailiff on #1434).
	control_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE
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
	# Before each layout of the options, not after: a button's own width is what stretched it.
	control_scroll.resized.connect(_fit_controls)
	controls.child_entered_tree.connect(func(_b): _fit_controls.call_deferred())
	action_content.minimum_size_changed.connect(_share_height)
	options_scroll = control_scroll

## An option wider than its column wraps its words, so the longest one can't push the column, and every option after it,
## off the panel (Michael, Dec 24: the Steam Deck, at its default 125%).
func _fit_controls() -> void:
	var room: float = size.x * (options_scroll.anchor_right - options_scroll.anchor_left) - options_scroll.get_v_scroll_bar().get_combined_minimum_size().x
	if room <= 0.0:
		return
	for b in controls.get_children():
		if b is Button and not b.is_queued_for_deletion():
			OptionFit.fit(b, room)
	# A button wrapped in the middle of a layout can keep its old width, past the edge, until the row is laid out again.
	controls.queue_sort.call_deferred()


## The options take the height they need, up to a limit, and the paper has the rest. Where they fit, nothing moves.
func _share_height() -> void:
	if size.y <= 0.0:
		return
	var need: float = (options_scroll.get_child(0) as Control).get_combined_minimum_size().y
	# A pixel to spare, so rounding never leaves the options a hair short and brings up the scrollbar.
	var share: float = clampf((ceilf(need) + 1.0) / size.y, OPTIONS_SHARE, OPTIONS_SHARE_MOST)
	options_scroll.anchor_top = 0.99 - share
	paper.anchor_bottom = options_scroll.anchor_top - OPTIONS_GAP
	card_tag.anchor_top = paper.anchor_bottom
	card_tag.anchor_bottom = paper.anchor_bottom


## The card tag: hidden until a line files a card. Its corner sits just past the paper's, and up
## to CARD_TAG_FAN cards stack behind one another when a line files several.
func _build_card_tag() -> void:
	card_tag = Control.new()
	card_tag.name = "CardTag"
	card_tag.anchor_left = 0.98
	card_tag.anchor_right = 0.98
	card_tag.anchor_top = 0.69
	card_tag.anchor_bottom = 0.69
	card_tag.offset_left = CARD_TAG_OVERHANG.x - CARD_TAG_SIZE.x
	card_tag.offset_right = CARD_TAG_OVERHANG.x
	card_tag.offset_top = CARD_TAG_OVERHANG.y - CARD_TAG_SIZE.y
	card_tag.offset_bottom = CARD_TAG_OVERHANG.y
	card_tag.pivot_offset = CARD_TAG_SIZE / 2.0
	card_tag.rotation_degrees = CARD_TAG_TURN
	card_tag.mouse_filter = Control.MOUSE_FILTER_STOP   # for its tooltip: the card's own line
	card_tag.hide()
	add_child(card_tag)
	var paper = UITheme.tex("ui/cards/card_04")
	# A soft shadow under the stack, down and to the right, so the card sits on the paper rather
	# than printed on it (Limner). The paper's own shape, darkened: no shader.
	var shadow = TextureRect.new()
	shadow.name = "Shadow"
	shadow.texture = paper
	shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shadow.stretch_mode = TextureRect.STRETCH_SCALE
	shadow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shadow.position = Vector2(4.0, 6.0)
	shadow.modulate = Color(0.08, 0.05, 0.04, 0.38)
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_tag.add_child(shadow)
	for i in range(CARD_TAG_FAN - 1, -1, -1):
		var sheet = TextureRect.new()
		sheet.name = "Sheet%d" % i
		sheet.texture = paper
		sheet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sheet.stretch_mode = TextureRect.STRETCH_SCALE
		sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		sheet.position = Vector2(-6.0, -5.0) * i   # the ones behind peek out up and to the left
		sheet.rotation_degrees = 4.0 * i
		sheet.pivot_offset = CARD_TAG_SIZE / 2.0
		sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_tag.add_child(sheet)
	var face = VBoxContainer.new()
	face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	face.alignment = BoxContainer.ALIGNMENT_CENTER
	face.add_theme_constant_override("separation", 0)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_tag.add_child(face)
	for part in [["Number", 30], ["Kind", 17]]:
		var l = Label.new()
		l.name = part[0]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_override("font", UITheme.card_font())
		l.add_theme_font_size_override("font_size", part[1])
		l.add_theme_color_override("font_color", CARD_TAG_INK)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		face.add_child(l)


## Shows the newest card the line filed (the others fanned behind it), once the line is all shown.
func _show_card_tag() -> void:
	if card_tag == null:
		return
	if line_cards.is_empty():
		card_tag.hide()
		return
	var n: int = int(line_cards[-1])
	var c: Dictionary = card_info.call(n) if card_info.is_valid() else {}
	var kind: String = str(c.get("kind", ""))
	card_tag.find_child("Kind", true, false).text = CardList.KIND_LABELS.get(kind, kind.capitalize())
	card_tag.find_child("Number", true, false).text = "#%d" % n
	for i in CARD_TAG_FAN:
		card_tag.get_node("Sheet%d" % i).visible = i < line_cards.size()
	card_tag.tooltip_text = "\n".join(PackedStringArray(line_cards.map(func(k):
		var ck: Dictionary = card_info.call(int(k)) if card_info.is_valid() else {}
		return CardList.line_for(ck) if not ck.is_empty() else "#%d" % int(k))))
	var was_shown: bool = card_tag.visible
	card_tag.show()
	if not was_shown:
		CardFiling.land(card_tag, _reduced())


## The card goes to the case board as the line moves on, or the conversation closes (Michael,
## Dec 20; ui/fx/card_filing.gd): a copy flies to the Case board button, and the tag hides.
func _file_card_tag() -> void:
	if card_tag == null or not card_tag.visible:
		return
	if _flight_layer == null:
		_flight_layer = CanvasLayer.new()
		_flight_layer.name = "CardFlight"
		_flight_layer.layer = 25   # above the conversation and the sidebar, below the headlines (30)
		add_child(_flight_layer)
	var target = file_target.call() if file_target.is_valid() else null
	CardFiling.file(card_tag, target as Control, _flight_layer, _reduced())
	card_tag.hide()


## Reduced motion as set, or the saved setting before anything set it (as the puppet reads it).
func _reduced() -> bool:
	return GameSettings.reduced_motion() if reduced_motion == null else bool(reduced_motion)


func _notification(what: int) -> void:
	# The conversation closing files the card still showing.
	if what == NOTIFICATION_VISIBILITY_CHANGED and not visible:
		_file_card_tag()


func set_action_hint(text: String) -> void:
	_build()
	action_hint.text = text
	action_hint.visible = not text.is_empty()

func begin(id: String, name: String) -> void:
	_build()
	person_id = id
	lines.clear()
	line_cards.clear()
	_stop_portrait_fade()
	_portrait_frame(PORTRAIT_FRAME)
	_set_puppet(id)
	portrait.texture = puppet_host.texture() if puppet_host != null else _expression_texture(id, "neutral")
	if puppet_host != null:
		puppet_host.set_mood("neutral")   # the same puppet may still wear the last talk's mood
	_light_speaker()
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
	Firelight.light_room(scenery.material, loc)
	_light_speaker()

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
	_light_speaker()
	speaker.text = title
	name_rule.visible = title != ""
	speaker.add_theme_color_override("font_color", UITheme.color("ink"))
	lines = [text]
	line_cards.clear()   # an item page files no card; don't carry the last line's (Codex on #1160)
	_render()

## The speaker is warmed by a fire in the room (ui/firelight.gd); an object isn't.
var _fire_time := 0.0
var _fire_still := false   # reduced motion: a steady light
func _light_speaker() -> void:
	var on: bool = person_id != "" and scenery.visible and Firelight.has(location)
	if on and portrait.material == null:
		portrait.material = Firelight.speaker_material()
	elif not on:
		portrait.material = null
	_fire_still = _reduced()
	_flicker(0.0)

func _flicker(delta: float) -> void:
	if not scenery.visible or not Firelight.has(location):
		return
	_fire_time += delta
	var level: float = 1.0 if _fire_still else Firelight.flicker(_fire_time)
	scenery.material.set_shader_parameter("flicker", level)
	if portrait.material != null:
		portrait.material.set_shader_parameter("flicker", level)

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
	_fire_still = on
	if puppet_host != null:
		puppet_host.set_reduced_motion(on)

func _expression_texture(id: String, expression: String) -> Texture2D:
	return VNPortraits.texture(id, expression)

## Presentation only: callers supply a public expression cue, not hidden game state.
func set_expression(expression: String) -> void:
	_build()
	if puppet_host != null:
		puppet_host.set_mood(expression)
		return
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
	var cards: Array = []
	var owners: Array = []   # for each card, which of the lines it was filed after
	# A card belongs to the line just before it, as the log tags it (Game.render): only cards
	# filed right after this person spoke join their row. Cards from moving somewhere in the
	# same command (the sightings on arriving at the Tavern) aren't theirs (playtest 35941, U11).
	var after_mine: bool = false
	for event in events:
		var k: String = str(event.get("k", ""))
		if k == "card":
			if after_mine:
				cards.append(int(event.get("n", 0)))
				owners.append(spoken.size() - 1)
			continue
		if k == "headline":
			continue   # a side channel, never between a line and its cards
		after_mine = k == "speech" and event.get("speaker") == person_id
		if event.get("k") == "speech" and event.get("speaker") == person_id:
			spoken.append(spaced(event))
			var cue: String = event.get("expression", "")
			var cue_strength = int(event.get("expression_strength", 1))
			if cue in EXPRESSIONS and cue != "neutral" and cue_strength > 0 and cue_strength >= strength:
				expression = cue
				strength = cue_strength
	if not spoken.is_empty():
		lines = spoken
		line_cards = cards
		_card_lines = owners
		set_expression(expression)
		_render()
		if puppet_host != null:
			puppet_host.on_line()

## The cards filed after line `i`.
func _cards_of(i: int) -> Array:
	return range(line_cards.size()).filter(func(k): return k < _card_lines.size() and _card_lines[k] == i).map(func(k): return line_cards[k])

func _render() -> void:
	speech.reset_hover()
	speech.clear()
	card_room.visible = not line_cards.is_empty()
	# A role hint's family, as a small grey caption, unspoken (Michael, Dec 21; playtest 35941, U3;
	# ui/hint_caption.gd). It goes under the line that gave the hint, ahead of anything said after it
	# (Michael, Dec 26; playtest 70821).
	var said: Array = []
	for i in lines.size():
		said.append(lines[i])
		var cap: String = HintCaption.for_numbers(_cards_of(i), card_info, case_script.call() if case_script.is_valid() else null)
		if cap == "" and i < lines.size() - 1:
			continue
		renderer.append_to(speech, formatter.format_text(LINE_GAP.join(PackedStringArray(said)), {
			"surface": "paper", "speaker_id": person_id, "font_size": 20, "icon_size": 20}))
		said = []
		if cap != "":
			speech.add_text("\n")
			speech.push_italics()
			renderer.append_to(speech, formatter.format_text(cap, {"surface": "paper", "font_size": 15, "icon_size": 15, "base_color": Color("7d7468")}))
			speech.pop()
			if i < lines.size() - 1:
				speech.add_text(LINE_GAP)
	reveal_total = speech.get_total_character_count()
	reveal_position = 0.0
	_file_card_tag()   # the last line's card goes to the board; the new one lands once shown
	if lines.is_empty():
		reveal_all()
	else:
		speech.visible_characters = 0
		reveal_hint.visible = reveal_total > 0

func _process(delta: float) -> void:
	if is_visible_in_tree():
		_flicker(delta)
	if puppet_host != null:
		# She talks while her line is being revealed, and the puppet rests while the view is hidden.
		puppet_host.set_active(is_visible_in_tree())
		puppet_host.set_talking(speech != null and speech.visible_characters >= 0 and speech.visible_characters < reveal_total)
	if is_visible_in_tree() and speech != null and speech.visible_characters >= 0 and speech.visible_characters < reveal_total:
		reveal_position = minf(float(reveal_total), reveal_position + delta * REVEAL_PER_SECOND)
		speech.visible_characters = int(reveal_position)
		if speech.visible_characters >= reveal_total:
			reveal_hint.hide()
			_show_card_tag()

func reveal_all() -> void:
	_build()
	reveal_position = float(reveal_total)
	speech.visible_characters = -1
	reveal_hint.hide()
	_show_card_tag()

func _on_dialogue_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not speech.manual_under_pointer:
			reveal_all()
