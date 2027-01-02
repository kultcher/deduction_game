## The meeting's courtroom stage (meeting plan M3a, section 5.2): a VN overlay over the
## dimmed seat ring. Speakers come forward one at a time, with their portrait and
## expression, while the town meets: opening testimony, the nominator's case, the defence,
## the press, the supporters, the voters who explain themselves and the gallows' last words.
## Presentation only; it reads the speech events the game already emits.
##
## Each line reveals at REVEAL_PER_SECOND and waits for Continue (Nov 7, with Michael): a
## click on the speech finishes the line, a second click (or Continue) brings the next
## speaker on, and "Back to the circle" clears the stage. Consecutive lines from one speaker
## share a window when they fit. The "Auto-advance" toggle under the controls brings the
## next speaker on by itself after a hold (kept between sessions). `finished` fires when the
## stage empties.
##
## The log follows the stage: each entry carries the events that lead up to it, and
## `logged` fires with them as the entry comes forward (or, for entries with nothing to
## show, as soon as the stage reaches them). Clearing the stage logs what's left at once.
extends Control

signal finished
signal logged(events: Array)

const WorkerGuard = preload("res://ui/worker_guard.gd")
const C = preload("res://sim/content.gd")
const UITheme = preload("res://ui/theme.gd")
const VNPortraits = preload("res://ui/vn_portraits.gd")
const Formatter = preload("res://ui/text_formatter.gd")
const Renderer = preload("res://ui/rich_text_renderer.gd")
const FormattedLabel = preload("res://ui/formatted_text_label.gd")
const PortraitBadge = preload("res://ui/portrait_badge.gd")
const PuppetPortrait = preload("res://ui/puppet_portrait.gd")
const HintCaption = preload("res://ui/hint_caption.gd")
const DayView = preload("res://ui/day_conversation_view.gd")

const REVEAL_PER_SECOND = 90.0
const FADE_SECONDS = 0.15
const HOLD_BASE = 2.0          # auto-advance: seconds a fully shown line stays before the next speaker
const HOLD_PER_CHAR = 0.03
const HOLD_MAX = 9.0
const MERGE_MAX = 420          # one speaker's consecutive lines share a window up to this many characters
const MERGE_MAX_NARROW = 120    # in a narrow view, where the window holds five or six short rows
const GAP_CHARS = 45           # what the gap between two lines takes of that: about a row of words
const SETTINGS_PATH = "user://settings.cfg"

## The widest and narrowest a chime-in's column gets. Every column in a row is one width, so the
## portraits are evenly spaced (Michael, Dec 9): the longest line's, down to a floor for a row of
## short lines, and it gives way so the whole room fits.
const ROOM_TEXT_W := 128.0
const ROOM_TEXT_FLOOR := 96.0
const ROOM_TEXT_MIN_W := 72.0
const ROOM_TEXT_SIZE := 13
const ROOM_GRID_TEXT_SIZE := 12
const ROOM_GRID_FACE := 24.0
## Height kept for the controls between the speech and the room strip.
const ROOM_CONTROLS_H := 44.0
## Room left above the status line for the breadcrumbs that sit over its box (Michael, Dec 6).
const PILL_CRUMB_ROOM := 40.0
var formatter = Formatter.new()
var renderer = Renderer.new()
var portrait: TextureRect
var previous_portrait: TextureRect
var portrait_tween: Tween
## The speaker's paper puppet, in the portrait's place, as in the day's conversations (Michael, Dec 29: "NPCs VN portraits
## don't animate during the town meeting"). One at a time. Someone's rig takes up to a third of a second to read the first
## time, so it's loaded in the background from the moment they're queued, and the flat portrait stands in until it's ready:
## at rest they're the same picture. The rigs stay loaded until the meeting closes (rest_puppets), about 11 MB each.
var puppet_host: Node
var _rigs: Dictionary = {}         # person id -> their loaded scene
var _rigs_coming: Dictionary = {}  # person id -> whether it's still wanted, while theirs loads
var _puppet_frames: int = 0        # frames until the new puppet has drawn itself and can be shown
var _reduced = null                # as last told, or null for the saved setting
var speaker_label: Label
var name_rule: ColorRect   # the gold rule under the name
var speech: FormattedLabel
var muted_banner: Label
var status_pill: Label
var votes_line: Label          # what the vote needs, on its own line of the pill
var continue_button: Button
var clear_button: Button
var auto_toggle: CheckBox
## Summarised answers (Michael, Dec 9): where the rest of the room stands on the case, in a strip
## of its own along the bottom of the stage and not in the speaker's window, because sitting
## under a speaker read as agreeing with that speaker. A small portrait and a short line each.
var room_panel: PanelContainer
var room_heading: Label
var room_row: HBoxContainer
var room_grid: GridContainer   # the strip in a narrow view: two columns, each line beside its portrait
var room: Dictionary = {}      # what the strip is showing: {heading, people}
var bubble: PanelContainer
var controls: HFlowContainer

const ASIDE = "aside"   # the speaker of a window nobody speaks in: a line of narration, with no portrait or name

## Card number -> card, and the case's script, for the caption under a reading (ui/hint_caption.gd).
var card_info: Callable
var case_script: Callable

func _caption_for(log: Array) -> String:
	return HintCaption.for_numbers(log.filter(func(e): return e.get("k", "") == "card").map(func(e): return int(e.get("n", 0))), card_info, case_script.call() if case_script.is_valid() else null)

var queue: Array = []          # {speaker, name, text, expression, log}; log-only entries have speaker ""
var current: Dictionary = {}
var auto_advance: bool = false
var status_for: Callable       # speaker id -> the status pill's text
var votes_for: Callable        # -> what the vote needs, or ""
var _reveal_position: float = 0.0
var _reveal_total: int = 0
var _hold: float = 0.0
var _delay: float = 0.0        # a beat before the first speaker (the dusk arrival)
const BlockPanel = preload("res://ui/block_panel.gd")
var _built: bool = false


func _ready() -> void:
	_build()


func _build() -> void:
	if _built:
		return
	_built = true
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	var backdrop = ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader = Shader.new()
	# The day view's blur, a little lighter and warmer: the circle stays perceptible behind.
	shader.code = """shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
void fragment() {
	vec3 sum = vec3(0.0);
	for (int x = -3; x <= 3; x++) {
		for (int y = -3; y <= 3; y++) {
			sum += texture(screen_tex, SCREEN_UV + vec2(float(x), float(y)) * SCREEN_PIXEL_SIZE * 3.0).rgb;
		}
	}
	COLOR = vec4(sum / 49.0 * 0.68 * vec3(1.06, 0.95, 0.82), 1.0);
}"""
	var material = ShaderMaterial.new()
	material.shader = shader
	backdrop.material = material
	add_child(backdrop)
	portrait = _portrait_rect()
	add_child(portrait)
	previous_portrait = _portrait_rect()
	previous_portrait.hide()
	add_child(previous_portrait)
	muted_banner = Label.new()
	muted_banner.text = "Their voice has been stolen"
	muted_banner.anchor_left = 0.05
	muted_banner.anchor_right = 0.42
	muted_banner.anchor_top = 0.86
	muted_banner.anchor_bottom = 0.93
	muted_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	muted_banner.add_theme_font_size_override("font_size", 18)
	muted_banner.add_theme_color_override("font_color", Color("f3e4c2"))
	var banner_style = StyleBoxFlat.new()
	banner_style.bg_color = Color(0.25, 0.08, 0.1, 0.85)
	banner_style.set_corner_radius_all(8)
	banner_style.set_content_margin_all(6)
	muted_banner.add_theme_stylebox_override("normal", banner_style)
	muted_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	muted_banner.hide()
	add_child(muted_banner)
	status_pill = Label.new()
	status_pill.anchor_left = 0.46
	status_pill.anchor_right = 0.98
	status_pill.anchor_top = 0.02
	status_pill.anchor_bottom = 0.12
	status_pill.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	# Sits low in its box: the breadcrumbs (Town ▸ Meeting ▸ name) take the top right corner
	# (Michael, Dec 6).
	status_pill.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	status_pill.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_pill.add_theme_font_size_override("font_size", 16)
	status_pill.add_theme_color_override("font_color", Color("f3e4c2"))
	var pill_style = StyleBoxFlat.new()
	pill_style.bg_color = Color(0.07, 0.09, 0.14, 0.85)
	pill_style.border_color = Color("bd8748")
	pill_style.set_border_width_all(1)
	pill_style.set_corner_radius_all(14)
	pill_style.set_content_margin_all(8)
	pill_style.content_margin_top = PILL_CRUMB_ROOM
	status_pill.add_theme_stylebox_override("normal", pill_style)
	status_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(status_pill)
	votes_line = Label.new()
	votes_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	votes_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	votes_line.add_theme_font_size_override("font_size", 14)
	votes_line.add_theme_color_override("font_color", Color("f3e4c2"))
	votes_line.add_theme_constant_override("line_spacing", 0)   # as _fit_pill measures it
	votes_line.clip_text = true   # its height is _fit_pill's, not what a width of nothing once asked for
	votes_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(votes_line)
	resized.connect(_on_resized)
	bubble = PanelContainer.new()
	bubble.anchor_left = 0.46
	bubble.anchor_top = 0.14
	bubble.anchor_right = 0.98
	bubble.anchor_bottom = 0.68
	var style = StyleBoxFlat.new()
	style.bg_color = Color("f3e4c2")
	style.border_color = Color("bd8748")
	style.set_border_width_all(3)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(14)
	bubble.add_theme_stylebox_override("panel", style)
	bubble.gui_input.connect(_on_input)
	add_child(bubble)
	var content = VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	bubble.add_child(content)
	# The name and its rule as the daytime window has them (Michael, Dec 31).
	var plate: Array = DayView.name_plate()
	speaker_label = plate[0]
	name_rule = plate[1]
	content.add_child(speaker_label)
	content.add_child(name_rule)
	speech = FormattedLabel.new()
	speech.size_flags_vertical = Control.SIZE_EXPAND_FILL
	speech.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speech.scroll_active = true
	speech.gui_input.connect(_on_input)
	bubble.tooltip_text = preload("res://ui/term_defs.gd").TIPS.speech_next
	speech.tooltip_text = bubble.tooltip_text
	content.add_child(speech)
	controls = HFlowContainer.new()
	controls.anchor_left = 0.46
	controls.anchor_top = 0.70
	controls.anchor_right = 0.98
	controls.anchor_bottom = 0.98
	controls.add_theme_constant_override("h_separation", 6)
	add_child(controls)
	continue_button = Button.new()
	continue_button.text = "Continue"
	continue_button.pressed.connect(advance)
	controls.add_child(continue_button)
	clear_button = Button.new()
	clear_button.text = "Back to the circle"
	clear_button.tooltip_text = "Skip the rest of what's being said (it's all in the log)."
	clear_button.pressed.connect(clear)
	controls.add_child(clear_button)
	auto_toggle = CheckBox.new()
	auto_toggle.text = "Auto-advance"
	auto_toggle.tooltip_text = "Bring the next speaker on by itself after a pause."
	auto_advance = _load_auto()
	auto_toggle.button_pressed = auto_advance
	auto_toggle.toggled.connect(set_auto_advance)
	controls.add_child(auto_toggle)
	room_panel = PanelContainer.new()
	# Centred on the stage and only as wide as the heading and the people in it (Michael, Dec 9).
	room_panel.anchor_left = 0.5
	room_panel.anchor_right = 0.5
	room_panel.anchor_top = 1.0
	room_panel.anchor_bottom = 1.0
	room_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	room_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var room_style: StyleBoxFlat = style.duplicate()
	room_style.set_content_margin_all(8)
	room_panel.add_theme_stylebox_override("panel", room_style)
	room_panel.gui_input.connect(_on_input)
	room_panel.hide()
	add_child(room_panel)
	var room_box = VBoxContainer.new()
	room_box.add_theme_constant_override("separation", 4)
	room_panel.add_child(room_box)
	room_heading = Label.new()
	room_heading.add_theme_font_size_override("font_size", 15)
	room_heading.add_theme_color_override("font_color", Color("5a4c38"))
	room_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	room_box.add_child(room_heading)
	room_row = HBoxContainer.new()
	room_row.alignment = BoxContainer.ALIGNMENT_CENTER
	room_row.add_theme_constant_override("separation", 8)
	room_box.add_child(room_row)
	room_grid = GridContainer.new()
	room_grid.columns = 2
	room_grid.add_theme_constant_override("h_separation", 8)
	room_grid.add_theme_constant_override("v_separation", 2)
	room_box.add_child(room_grid)
	gui_input.connect(_on_input)
	hide()


func _portrait_rect() -> TextureRect:
	var r = TextureRect.new()
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.anchor_left = 0.01
	r.anchor_top = 0.02
	r.anchor_right = 0.46
	r.anchor_bottom = 1.0
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


## Queue `events`: townsfolk speech comes forward, everything else rides along to the log.
## Returns how many speeches were queued.
func push(events: Array) -> int:
	_build()
	var added: int = 0
	var chunk: Array = []
	var last: Dictionary = {}     # the entry the next card events attach to
	for e in events:
		var k: String = str(e.get("k", ""))
		if k == "card" and not last.is_empty() and chunk.is_empty():
			last.log.append(e)
			if _caption_for([e]) != "":
				last.said += 2   # its caption needs the room
			continue
		# A bundled answer is said through its representative's row: the log keeps it, the
		# stage doesn't bring it forward.
		if k == "speech" and e.get("bundled", false) and not last.is_empty() and chunk.is_empty():
			last.log.append(e)
			continue
		chunk.append(e)
		last = {}
		if k == "narration" and e.get("aside", false):
			queue.append({"speaker": ASIDE, "name": "", "text": str(e.get("text", "")), "expression": "neutral", "log": chunk, "said": 1})
			added += 1
			chunk = []
			continue
		if k != "speech":
			continue
		var id: String = str(e.get("speaker", ""))
		if id == "" or id == "player":
			continue
		var expr: String = str(e.get("expression", "neutral")) if int(e.get("expression_strength", 1)) > 0 else "neutral"
		# The reports in one line are set apart like separate lines, over as many windows as they need; the log has the line once,
		# with the first of them. A line with the room's answers under it keeps to one window.
		var texts: Array = [DayView.spaced(e)] if e.has("room") else e.get("parts", [str(e.get("text", ""))])
		for text in texts:
			var tail: Dictionary = queue.back() if not queue.is_empty() else {}
			if not tail.is_empty() and tail.speaker == id and chunk.size() <= 1 and not _silent(tail.text) and not _silent(text) \
					and tail.text.length() + text.length() + GAP_CHARS * int(tail.said) <= (MERGE_MAX_NARROW if narrow() else MERGE_MAX) and not e.has("room") and tail.get("room", {}).is_empty():
				tail.text += DayView.LINE_GAP + text
				tail.said += 1
				tail.expression = expr
				tail.log.append_array(chunk)
				last = tail
			else:
				last = {"speaker": id, "name": str(e.get("name", id)), "text": text, "expression": expr, "log": chunk, "said": 1,
					"room": e.get("room", {}), "room_hold": e.get("room_hold", false)}
				queue.append(last)
				_load_rig(id)
				added += 1
			chunk = []
	if not chunk.is_empty():
		queue.append({"speaker": "", "log": chunk})
	if current.is_empty():
		_drain_log()
		if not queue.is_empty() and _delay <= 0.0:
			_next()
	elif continue_button != null:
		# The meeting works out the next speaker while this one is on stage: once someone is
		# waiting, the button says so (Steward, Nov 8).
		continue_button.text = "Continue" if waiting() > 0 else "Done"
	return added


## Events for the log only, in order with the stage.
func push_log(events: Array) -> void:
	if events.is_empty():
		return
	queue.append({"speaker": "", "log": events.duplicate()})
	if current.is_empty():
		_drain_log()


## Log-only entries at the head of the queue go out at once.
func _drain_log() -> void:
	while not queue.is_empty() and queue[0].speaker == "":
		logged.emit(queue.pop_front().log)


func _silent(text: String) -> bool:
	return text.strip_edges() in ["...", "…"]


func set_auto_advance(on: bool) -> void:
	auto_advance = on
	_hold = 0.0
	if auto_toggle != null and auto_toggle.button_pressed != on:
		auto_toggle.set_pressed_no_signal(on)
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	cfg.set_value("vn", "auto_advance", on)
	cfg.save(SETTINGS_PATH)


func _load_auto() -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return false
	return bool(cfg.get_value("vn", "auto_advance", false))


## Speeches still to come after the one on stage.
func waiting() -> int:
	return queue.filter(func(q): return q.speaker != "").size()


## The phase, the block and what the vote needs, top right ("" hides it).
func set_status(text: String) -> void:
	_build()
	status_pill.text = text
	status_pill.visible = text != ""
	votes_line.text = str(votes_for.call()) if text != "" and votes_for.is_valid() else ""
	_fit_pill()


## Wait `seconds` before the first speaker comes forward (the meeting's dusk arrival).
func hold_for(seconds: float) -> void:
	_build()
	_delay = maxf(_delay, seconds)


## Below this width the pill can't hold who's on the block beside the phase and the breadcrumbs.
const NARROW_PILL := 490.0
## The least height left for the speech before the votes needed go: the bar under the circle has them.
const SPEECH_ROOM := 150.0
## Below this, the bar over the speech gives up its phase line too.
const TIGHT_SPEECH := 110.0
const SHORT_VIEW := 450.0

var _block_shown: bool = true

## No room is kept for who's on the block while it's hidden (opening testimony).
func set_block_shown(on: bool) -> void:
	if on != _block_shown:
		_block_shown = on
		_fit_pill()

func narrow() -> bool:
	return size.x * 0.52 < NARROW_PILL

## Where MeetingView puts who's on the block: the pill's left, or a line of its own under the breadcrumbs.
func block_rect() -> Rect2:
	var at := Vector2(size.x * 0.46 + 2.0, size.y * 0.02)
	return Rect2(at + Vector2(0, PILL_CRUMB_ROOM - 4.0), Vector2(size.x * 0.52 - 4.0, BlockPanel.LINE_HEIGHT)) if narrow() else Rect2(at, BlockPanel.SIZE)

## The pill holds who's on the block and the phase, and under them what the vote needs. The speech
## starts under it all.
func _fit_pill() -> void:
	if not _built or size.y <= 0.0:
		return
	var style: StyleBoxFlat = status_pill.get_theme_stylebox("normal")
	style.content_margin_left = 8.0 if narrow() or not _block_shown else BlockPanel.SIZE.x + 8.0
	style.content_margin_top = PILL_CRUMB_ROOM + (BlockPanel.LINE_HEIGHT if narrow() and _block_shown else 0.0)
	var wide: float = size.x * 0.52
	var tall: float = maxf(size.y * 0.10, style.content_margin_top + 34.0)
	# Where the speech has to end: above the strip, when it's up.
	var foot: float = size.y * 0.68
	if room_panel.visible:
		foot = size.y - room_panel.get_combined_minimum_size().y - 6.0 - ROOM_CONTROLS_H
	# With little room left, the phase goes, and the speaker's name (the breadcrumbs say it).
	var tight: bool = narrow() and foot - size.y * 0.04 - tall < TIGHT_SPEECH
	if tight:
		tall -= 26.0
		style.content_margin_top -= 26.0
	status_pill.visible_ratio = 0.0 if tight else 1.0
	speaker_label.visible = not tight and str(current.get("speaker", "")) != ASIDE
	name_rule.visible = speaker_label.visible
	var votes_h: float = 0.0
	if votes_line.text != "":
		votes_h = votes_line.get_theme_font("font").get_multiline_string_size(votes_line.text, HORIZONTAL_ALIGNMENT_CENTER, wide - 24.0, 14).y + 8.0
	votes_line.visible = votes_h > 0.0 and foot - size.y * 0.04 - tall - votes_h >= SPEECH_ROOM
	if votes_line.visible:
		votes_line.position = Vector2(size.x * 0.46 + 12.0, size.y * 0.02 + tall - 1.0)
		votes_line.size = Vector2(wide - 24.0, votes_h - 6.0)
		tall += votes_h
	style.content_margin_bottom = 8.0 + (votes_h if votes_line.visible else 0.0)
	status_pill.offset_bottom = tall - size.y * 0.10
	bubble.offset_top = tall - size.y * 0.10

func busy() -> bool:
	return not current.is_empty() or not queue.is_empty()


## Finish the line, or (once it's shown) bring on the next speaker.
func advance() -> void:
	if current.is_empty():
		return
	if speech.visible_characters >= 0 and speech.visible_characters < _reveal_total:
		_reveal_all()
		return
	_next()


## A new case: drop everything, logging nothing.
func reset() -> void:
	queue = []
	current = {}
	room = {}
	_delay = 0.0
	_hold = 0.0
	_drop_puppet()
	hide()


## Everything still to be said is skipped; the log gets it at once.
func clear() -> void:
	var was_busy: bool = busy()
	var rest: Array = queue
	queue = []
	_delay = 0.0
	for q in rest:
		logged.emit(q.log)
	_finish(was_busy)


func _next() -> void:
	var prev_speaker: String = str(current.get("speaker", ""))
	var was_busy: bool = not current.is_empty()
	current = {}
	_drain_log()
	if queue.is_empty():
		_finish(was_busy)
		return
	current = queue.pop_front()
	logged.emit(current.log)
	_hold = 0.0
	var id: String = current.speaker
	var silent: bool = _silent(current.text)
	var expr: String = current.expression
	if silent and expr == "neutral":
		expr = "concerned"
	if puppet_host != null and puppet_host.id != id:
		_drop_puppet()
	if puppet_host != null:
		puppet_host.set_mood(expr)
		puppet_host.on_line()
	elif id == ASIDE:
		_set_portrait(null, true)
	else:
		_set_portrait(VNPortraits.texture(id, expr), prev_speaker != id)
		_bring_puppet()
	muted_banner.visible = silent
	speaker_label.text = current.name
	if status_for.is_valid():
		set_status(status_for.call(id))
	_fit_pill()
	speaker_label.add_theme_color_override("font_color", UITheme.ink_of(C.npc_color(id)))
	speech.reset_hover()
	speech.clear()
	if id == ASIDE:
		speech.push_paragraph(HORIZONTAL_ALIGNMENT_CENTER)
		speech.push_italics()
	renderer.append_to(speech, formatter.format_text(current.text, {"surface": "paper", "speaker_id": id, "font_size": 20, "icon_size": 20}))
	var cap: String = _caption_for(current.log)
	if cap != "":
		speech.add_text("\n")
		speech.push_italics()
		renderer.append_to(speech, formatter.format_text(cap, {"surface": "paper", "font_size": 15, "icon_size": 15, "base_color": Color("7d7468")}))
		speech.pop()
	if id == ASIDE:
		speech.pop()
		speech.pop()
	_reveal_total = speech.get_total_character_count()
	_reveal_position = 0.0
	speech.visible_characters = 0
	if not current.get("room", {}).is_empty():
		room = current.room
	elif not current.get("room_hold", false):
		room = {}
	_fill_room()
	continue_button.text = "Continue" if waiting() > 0 else "Done"
	show()


func _fill_room() -> void:
	for row in [room_row, room_grid]:
		for ch in row.get_children():
			row.remove_child(ch)
			ch.queue_free()
	var people: Array = room.get("people", [])
	room_panel.visible = not people.is_empty()
	room_heading.text = str(room.get("heading", ""))
	room_row.visible = not narrow()
	room_grid.visible = narrow()
	# The shortest view (150%) gives the heading's line to the speech, which names who it's about.
	room_heading.visible = not (narrow() and size.y < SHORT_VIEW)
	# There the rows touch as well: eight long answers ("I don't see it, but I'd hang them") need it.
	room_grid.add_theme_constant_override("v_separation", 0 if size.y < SHORT_VIEW else 2)
	if narrow():
		_fill_room_grid(people)
		_lay_out_room()
		return
	var widest: float = ROOM_TEXT_W
	if size.x > 0.0 and not people.is_empty():
		widest = clampf((size.x * 0.97 - 16.0 - 8.0 * (people.size() - 1)) / people.size(), ROOM_TEXT_MIN_W, ROOM_TEXT_W)
	var column: float = ROOM_TEXT_FLOOR
	var font: Font = room_heading.get_theme_font("font")
	for a in people:
		column = maxf(column, ceilf(font.get_string_size(str(a.get("text", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, ROOM_TEXT_SIZE).x) + 2.0)
	column = minf(column, widest)
	for a in people:
		var box = VBoxContainer.new()
		box.alignment = BoxContainer.ALIGNMENT_BEGIN
		box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		box.mouse_filter = Control.MOUSE_FILTER_STOP
		box.tooltip_text = "%s: %s" % [str(a.get("name", "")), str(a.get("own", ""))]
		var face = PortraitBadge.new()
		face.custom_minimum_size = Vector2(48, 48)
		face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		face.show_person(str(a.get("speaker", "")), true)
		box.add_child(face)
		var said = Label.new()
		said.text = str(a.get("text", ""))
		said.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		said.add_theme_font_size_override("font_size", ROOM_TEXT_SIZE)
		said.custom_minimum_size = Vector2(column, 0)
		said.add_theme_color_override("font_color", UITheme.ink_of(C.npc_color(str(a.get("speaker", "")))))
		said.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(said)
		room_row.add_child(box)
	_lay_out_room()


## In a narrow view (a larger UI scale, the Steam Deck's default among them) a row of columns ran off
## both edges and rose over the speech. Two columns, each line beside a small portrait, hold ten people.
func _fill_room_grid(people: Array) -> void:
	var font: Font = room_heading.get_theme_font("font")
	var wide: float = floorf((size.x * 0.97 - 16.0 - 8.0) / 2.0) - ROOM_GRID_FACE - 6.0
	for a in people:
		var box = HBoxContainer.new()
		box.add_theme_constant_override("separation", 6)
		box.mouse_filter = Control.MOUSE_FILTER_STOP
		box.tooltip_text = "%s: %s" % [str(a.get("name", "")), str(a.get("own", ""))]
		var face = PortraitBadge.new()
		face.custom_minimum_size = Vector2(ROOM_GRID_FACE, ROOM_GRID_FACE)
		face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		face.show_person(str(a.get("speaker", "")), true)
		box.add_child(face)
		var said = Label.new()
		said.text = str(a.get("text", ""))
		said.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		said.clip_text = true   # its height is measured here, not by a label with no width yet
		said.add_theme_constant_override("line_spacing", 0)
		said.add_theme_font_size_override("font_size", ROOM_GRID_TEXT_SIZE)
		said.custom_minimum_size = Vector2(wide, font.get_multiline_string_size(said.text, HORIZONTAL_ALIGNMENT_LEFT, wide, ROOM_GRID_TEXT_SIZE).y + 2.0)
		said.add_theme_color_override("font_color", UITheme.ink_of(C.npc_color(str(a.get("speaker", "")))))
		said.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(said)
		room_grid.add_child(box)

func _on_resized() -> void:
	if not _built:
		return
	if not room.is_empty():
		_fill_room()   # it may have become narrow, or stopped being
	_fit_pill()

## With the strip up, the speech and the controls make way above it; without, they keep their
## usual place.
func _lay_out_room() -> void:
	if not room_panel.visible:
		bubble.anchor_bottom = 0.68
		bubble.offset_bottom = 0.0
		controls.anchor_top = 0.70
		controls.anchor_bottom = 0.98
		controls.offset_top = 0.0
		controls.offset_bottom = 0.0
		controls.anchor_left = 0.46
		controls.alignment = FlowContainer.ALIGNMENT_BEGIN
		_fit_pill()
		return
	var h: float = room_panel.get_combined_minimum_size().y + 6.0
	room_panel.offset_bottom = -6.0
	bubble.anchor_bottom = 1.0
	bubble.offset_bottom = -(h + ROOM_CONTROLS_H)
	controls.anchor_top = 1.0
	controls.anchor_bottom = 1.0
	controls.offset_top = -(h + ROOM_CONTROLS_H - 4.0)
	controls.offset_bottom = -h
	# One line of buttons, however narrow: they may start over the portrait.
	controls.anchor_left = 0.03 if narrow() else 0.46
	controls.alignment = FlowContainer.ALIGNMENT_END if narrow() else FlowContainer.ALIGNMENT_BEGIN
	_fit_pill()


func _finish(was_busy: bool) -> void:
	current = {}
	room = {}
	_hold = 0.0
	_drop_puppet()
	hide()
	if was_busy:
		finished.emit()


func _load_rig(id: String) -> void:
	if _rigs_coming.has(id):
		_rigs_coming[id] = true
		return
	if _rigs.has(id) or not PuppetPortrait.has(id):
		return
	if ResourceLoader.load_threaded_request(PuppetPortrait.SCENES[id]) == OK:
		_rigs_coming[id] = true


## The speaker's puppet, once their rig is loaded.
func _bring_puppet() -> void:
	var id: String = str(current.get("speaker", ""))
	if puppet_host != null or not _rigs.has(id):
		return
	puppet_host = PuppetPortrait.make(id, _reduced)
	add_child(puppet_host)
	puppet_host.set_mood("concerned" if _silent(current.text) and current.expression == "neutral" else current.expression)
	_puppet_frames = 2


func _drop_puppet() -> void:
	if puppet_host == null:
		return
	if portrait.texture == puppet_host.texture():
		portrait.texture = VNPortraits.texture(puppet_host.id)
	puppet_host.queue_free()
	puppet_host = null


## The meeting is over or out of sight for the day: the rigs are let go, and any still loading are dropped when they
## arrive (Codex on #1700).
func rest_puppets() -> void:
	_drop_puppet()
	_rigs = {}
	for id in _rigs_coming:
		_rigs_coming[id] = false


## Reduced motion changed (More or Settings): the puppet showing now, and any made later.
func set_reduced_motion(on: bool) -> void:
	_reduced = on
	if puppet_host != null:
		puppet_host.set_reduced_motion(on)


## Each frame: rigs that have finished loading, and the speaker's puppet kept in step with their line.
func _tend_puppet() -> void:
	for id in _rigs_coming.keys():
		var path: String = PuppetPortrait.SCENES[id]
		var state: int = ResourceLoader.load_threaded_get_status(path)
		if state == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			continue
		var wanted: bool = _rigs_coming[id]
		_rigs_coming.erase(id)
		if state == ResourceLoader.THREAD_LOAD_LOADED:
			var rig = ResourceLoader.load_threaded_get(path)   # taken either way, or the loader keeps it
			if wanted:
				_rigs[id] = rig
	var seen: bool = is_visible_in_tree()
	if puppet_host == null and seen and not current.is_empty():
		_load_rig(current.speaker)   # let go while the player looked at the map, say
		_bring_puppet()
	if puppet_host == null:
		return
	puppet_host.set_active(seen)
	puppet_host.set_talking(seen and speech.visible_characters >= 0 and speech.visible_characters < _reveal_total and not muted_banner.visible)
	if seen and _puppet_frames > 0:
		_puppet_frames -= 1
		if _puppet_frames == 0:
			_set_portrait(puppet_host.texture(), true)


func _set_portrait(tex: Texture2D, new_speaker: bool) -> void:
	if portrait_tween != null and portrait_tween.is_valid():
		portrait_tween.kill()
	previous_portrait.hide()
	if portrait.texture == tex:
		return
	previous_portrait.texture = portrait.texture
	portrait.texture = tex
	if new_speaker or previous_portrait.texture == null or not is_visible_in_tree():
		return
	# Same speaker, new expression: crossfade.
	previous_portrait.modulate.a = 1.0
	previous_portrait.show()
	portrait_tween = create_tween()
	portrait_tween.tween_property(previous_portrait, "modulate:a", 0.0, FADE_SECONDS)
	portrait_tween.tween_callback(previous_portrait.hide)


func _reveal_all() -> void:
	_reveal_position = float(_reveal_total)
	speech.visible_characters = -1


func _process(delta: float) -> void:
	_tend_puppet()
	# Nothing moves on while the stage can't be seen (the day's last conversation still up).
	if get_parent() is CanvasItem and not get_parent().is_visible_in_tree():
		return
	if _delay > 0.0:
		_delay -= delta
		if _delay <= 0.0 and WorkerGuard.running():
			_delay = delta   # the next speaker's line reads the game: the frame after
			return
		if _delay <= 0.0 and current.is_empty() and not queue.is_empty():
			_next()
		return
	if current.is_empty() or speech == null:
		return
	if speech.visible_characters >= 0 and speech.visible_characters < _reveal_total:
		_reveal_position = minf(float(_reveal_total), _reveal_position + delta * REVEAL_PER_SECOND)
		speech.visible_characters = int(_reveal_position)
		return
	if auto_advance:
		_hold += delta
		if _hold >= minf(HOLD_MAX, HOLD_BASE + HOLD_PER_CHAR * float(_reveal_total)) and not WorkerGuard.running():
			_next()


func _on_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not speech.manual_under_pointer:
			advance()
			accept_event()
