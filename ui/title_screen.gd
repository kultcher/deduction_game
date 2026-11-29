## The title screen (playtest release, Michael, Nov 29): the logo on black, then New case /
## How to play / Settings / Quit, with the build's version in the corner. Shown at launch;
## headless runs and --quick-start skip it and deal a Default case.
extends Control

signal new_case_requested
signal settings_requested
signal quit_requested

const UITheme = preload("res://ui/theme.gd")
const GameSettings = preload("res://ui/game_settings.gd")
const LOGO := "res://assets/ui/title_logo.webp"
## The background: warm near-black at the edges, a touch of ember light behind the logo.
const BG_EDGE := Color(0.035, 0.02, 0.02)
const BG_CENTRE := Color(0.13, 0.065, 0.05)
## A stub until the tutorial (Vicar) lands.
const HOW_TO_PLAY_STUB := "A guided first case is on its way. Until then, Help in the top bar lists what you can do, and the script shows which gifts may be in play."

var logo: TextureRect
var buttons: VBoxContainer
var version_label: Label


func _init() -> void:
	name = "TitleScreen"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	# A warm near-black, a little lighter behind the logo, so the maroon badge doesn't sink
	# into pure black (Limner, Nov 29). One gradient texture; nothing per frame.
	var bg := ColorRect.new()
	bg.color = BG_EDGE
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var glow := TextureRect.new()
	glow.name = "Vignette"
	glow.texture = _vignette()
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
	if ResourceLoader.exists(LOGO):
		logo.texture = _mipmapped(load(LOGO))
	# Mipmapped linear filtering: the logo is drawn below its 1536 px, and without mipmaps the
	# felt grain shimmers and aliases (Limner, Nov 29).
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	col.add_child(logo)

	var center := CenterContainer.new()
	col.add_child(center)
	buttons = VBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	center.add_child(buttons)
	_button("New case", func(): new_case_requested.emit())
	_button("How to play", _how_to_play)
	_button("Settings", func(): settings_requested.emit())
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
	resized.connect(_fit)


## The logo with mipmaps. Import settings aren't kept in the repo (*.import is ignored), so the
## mipmaps are made here, once, when the title is built. Lossless is already the 2D default.
static func _mipmapped(tex: Texture2D) -> Texture2D:
	if tex == null:
		return null
	var img: Image = tex.get_image()
	if img == null or img.is_empty():
		return tex
	if img.is_compressed():
		img.decompress()
	if not img.has_mipmaps():
		img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## A soft radial glow: ember at the centre, upper-middle where the logo sits, to near-black.
static func _vignette() -> Texture2D:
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


func _button(text: String, on: Callable) -> Button:
	var b := Button.new()
	b.name = text.replace(" ", "")
	b.text = text
	b.custom_minimum_size = Vector2(280, 0)
	b.add_theme_font_size_override("font_size", 22)
	b.pressed.connect(on)
	buttons.add_child(b)
	return b


## The logo takes about half the screen's height, whatever the window.
func _fit() -> void:
	logo.custom_minimum_size = Vector2(0, size.y * 0.5)


func open() -> void:
	show()
	_fit()
	var first: Button = buttons.get_child(0)
	first.grab_focus()


func _how_to_play() -> void:
	var popup := PopupPanel.new()
	popup.name = "HowToPlay"
	popup.theme = theme if theme != null else get_parent().theme if get_parent() is Control else null
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.custom_minimum_size.x = 520
	popup.add_child(box)
	var text := Label.new()
	text.text = HOW_TO_PLAY_STUB
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = 520   # a set width, or the wrapped label measures one word per line
	text.add_theme_font_size_override("font_size", 22)
	box.add_child(text)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	box.add_child(row)
	var back := Button.new()
	back.text = "Back"
	back.add_theme_font_size_override("font_size", 20)
	back.pressed.connect(func(): popup.hide())
	row.add_child(back)
	add_child(popup)
	popup.popup_hide.connect(popup.queue_free, CONNECT_ONE_SHOT)
	popup.popup_centered()
	back.grab_focus()
