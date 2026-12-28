## The title screen (playtest release, Michael, Nov 29): the logo on black, then New case /
## How to play / Settings / Quit, with the build's version in the corner. Shown at launch;
## headless runs and --quick-start skip it and deal a Default case.
extends Control

signal new_case_requested
signal settings_requested
signal credits_requested
## Past Cases: the case archive (Michael, Dec 23).
signal archive_requested
signal quit_requested
## How to play: the main scene opens the Diabologue (ui/wiki).
signal how_to_play_requested
## The guided first case (Michael, Dec 6: a main-menu option, no longer the first New case).
signal tutorial_requested

const UITheme = preload("res://ui/theme.gd")
const GameSettings = preload("res://ui/game_settings.gd")
const Soundtrack = preload("res://ui/soundtrack.gd")
## Michael's round logo, its house shadows redrawn (Michael, Dec 26: "Use long shadows").
const LOGO := "res://assets/ui/title_logo.webp"
## The background: warm near-black at the edges, a touch of ember light behind the logo.
const BG_EDGE := Color(0.035, 0.02, 0.02)
const BG_CENTRE := Color(0.13, 0.065, 0.05)

## The tutorial is recommended until it's been played or skipped (labels approved by Michael, Dec 7).
const TUTORIAL_LABEL := "Tutorial"
const TUTORIAL_RECOMMENDED := "Tutorial (recommended)"
var tutorial_button: Button
var logo: TextureRect
var buttons: VBoxContainer
var version_label: Label


func _init() -> void:
	name = "TitleScreen"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	# A warm near-black, a little lighter behind the logo, so the maroon badge doesn't sink
	# into pure black (Michael, Nov 29, Limner's proposal). One gradient texture; nothing per frame.
	var bg := ColorRect.new()
	bg.color = BG_EDGE
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var glow := TextureRect.new()
	glow.name = "Vignette"
	glow.texture = vignette()
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(glow)

	var col := VBoxContainer.new()
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 18)
	add_child(col)
	logo = TextureRect.new()
	logo.name = "Logo"
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.size_flags_horizontal = Control.SIZE_FILL
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	logo.texture = logo_texture()
	col.add_child(logo)
	if logo.texture == null:   # a build without the art: the name in type
		var title := Label.new()
		title.name = "TitleText"
		title.text = "No Saints\nat Sundown"
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		title.add_theme_font_override("font", UITheme.headline_font())
		title.add_theme_font_size_override("font_size", 120)
		title.add_theme_color_override("font_color", Color(0.93, 0.86, 0.70))
		logo.add_child(title)

	var center := CenterContainer.new()
	col.add_child(center)
	buttons = VBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	center.add_child(buttons)
	_button("New case", func(): new_case_requested.emit())
	_button("How to play", func(): how_to_play_requested.emit())
	tutorial_button = _button(TUTORIAL_LABEL, func(): tutorial_requested.emit())
	tutorial_button.tooltip_text = preload("res://ui/term_defs.gd").TIPS.title_tutorial
	_button("Past cases", func(): archive_requested.emit()).tooltip_text = preload("res://ui/term_defs.gd").TIPS.title_archive
	_button("Settings", func(): settings_requested.emit())
	_button("Credits", func(): credits_requested.emit())   # release readiness (Dec 19)
	_button("Quit", func(): quit_requested.emit())

	version_label = Label.new()
	version_label.name = "Version"
	version_label.text = GameSettings.version_label()
	version_label.add_theme_color_override("font_color", UITheme.color("muted"))
	version_label.add_theme_font_size_override("font_size", 14)
	version_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	version_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	version_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	version_label.offset_right = -16
	version_label.offset_bottom = -12
	add_child(version_label)
	if load("res://ui/stand_in.gd").needed():
		var about := Label.new()
		about.name = "AboutThisVersion"
		about.text = load("res://ui/credits_panel.gd").NOTE
		about.add_theme_color_override("font_color", UITheme.color("muted"))
		about.add_theme_font_size_override("font_size", 16)
		about.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
		about.grow_vertical = Control.GROW_DIRECTION_BEGIN
		about.offset_left = 16
		about.offset_bottom = -12
		add_child(about)
	resized.connect(_fit)


## The logo with mipmaps, so the felt grain doesn't shimmer when it's drawn below its own size
## (Limner, Nov 29). Built here because .import settings aren't kept in the repository.
## A soft radial glow: ember at the centre, upper-middle where the logo sits, fading to the edge.
static func vignette() -> Texture2D:
	var grad := Gradient.new()
	grad.set_color(0, BG_CENTRE)
	grad.set_color(1, Color(BG_EDGE, 0.0))
	grad.add_point(0.55, Color(BG_CENTRE.lerp(BG_EDGE, 0.6), 0.7))
	var t := GradientTexture2D.new()
	t.gradient = grad
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.36)
	t.fill_to = Vector2(1.05, 0.95)
	t.width = 256
	t.height = 256
	return t


static func logo_texture() -> Texture2D:
	if not ResourceLoader.exists(LOGO):
		return null
	var tex: Texture2D = load(LOGO)
	var img: Image = tex.get_image()
	if img == null:
		return tex
	if img.is_compressed():
		img.decompress()
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _button(text: String, on: Callable) -> Button:
	var b := Button.new()
	b.name = text.replace(" ", "")
	b.text = text
	b.custom_minimum_size = Vector2(280, 0)
	b.add_theme_font_size_override("font_size", 25)   # fills the plaque in Berenika (Limner, Nov 29)
	b.pressed.connect(on)
	buttons.add_child(b)
	return b


## The logo takes about half the screen's height, whatever the window.
func _fit() -> void:
	logo.custom_minimum_size = Vector2(0, size.y * 0.5)


func open() -> void:
	if tutorial_button != null:
		tutorial_button.text = TUTORIAL_LABEL if GameSettings.tutorial_seen() else TUTORIAL_RECOMMENDED
	show()
	_fit()
	_wrap_focus()
	var first: Button = buttons.get_child(0)
	first.grab_focus()


## The title has its own music, and leaving it returns to the case's playlist (Michael, Dec 20).
func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and is_inside_tree():
		Soundtrack.mood(self, "title" if visible else "play")


## Tab and the arrow keys cycle through the title's own buttons, so focus never reaches the
## game screen behind it before a case exists (Codex on #624).
func _wrap_focus() -> void:
	var list: Array = buttons.get_children()
	for i in list.size():
		var b: Button = list[i]
		var nxt: Button = list[(i + 1) % list.size()]
		var prv: Button = list[(i - 1 + list.size()) % list.size()]
		b.focus_next = b.get_path_to(nxt)
		b.focus_previous = b.get_path_to(prv)
		b.focus_neighbor_bottom = b.get_path_to(nxt)
		b.focus_neighbor_top = b.get_path_to(prv)
		b.focus_neighbor_left = b.get_path_to(b)
		b.focus_neighbor_right = b.get_path_to(b)
