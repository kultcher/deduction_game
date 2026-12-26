## Script Select, the first page of a new case (Michael, Dec 26): each script as a large card, on a dark ground. Picking one opens its setup page
## (ui/new_case_screen.gd).
extends Control

signal picked(script_id: String)
signal back_pressed

const UITheme = preload("res://ui/theme.gd")
const ScriptCard = preload("res://ui/script_card.gd")
const ScriptDef = preload("res://sim/script_def.gd")

## In Michael's order. The words are DRAFTS for him (Dec 26), and the first script's name is a placeholder until he picks one. The first is the one
## to play after the tutorial: "try your hand at a real game without being thrown into the deep end".
const SCRIPTS = [
	{"id": "starter", "title": ScriptDef.STARTER_NAME, "words": "A real case in a small town of seven, with fewer roles to keep track of. The place to go after the tutorial.", "glow": Color("e0a83a")},
	{"id": "usual", "title": ScriptDef.DEFAULT_NAME, "words": "The classic case: a fixed script of fifteen gifts, four minions and one Demon.", "glow": Color("e0452f")},
	{"id": "dynamic", "title": "Dynamic", "words": "A new script for every case, drawn from all the roles. You'll never know quite what to expect.", "glow": Color("2fb39c")},
	{"id": "custom", "title": "Custom", "words": "Choose every role yourself, or load a script you've saved.", "glow": Color("8a63e0")},
]

const GROUND := Color(0.03, 0.035, 0.055)

var cards := {}
var _row: HBoxContainer
var back_btn: Button

func _init() -> void:
	name = "ScriptSelect"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var ground := ColorRect.new()
	ground.color = GROUND
	ground.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ground)
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 48)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(v)
	var head := Label.new()
	head.text = "Choose a Script"
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_theme_font_override("font", UITheme.headline_font())
	head.add_theme_font_size_override("font_size", 52)
	head.add_theme_color_override("font_color", UITheme.color("accent"))
	head.z_index = 2   # clear of a lifted card's light, as is Back
	v.add_child(head)
	var row := HBoxContainer.new()
	_row = row
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 36)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(row)
	for s in SCRIPTS:
		var card := ScriptCard.new()
		card.setup(s.title, s.words, s.glow)
		var id: String = s.id
		cards[id] = card
		card.pressed.connect(func(): picked.emit(id))
		row.add_child(card)
	var foot := CenterContainer.new()
	foot.z_index = 2
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(foot)
	back_btn = Button.new()
	back_btn.custom_minimum_size.x = 180
	back_btn.pressed.connect(func(): back_pressed.emit())
	foot.add_child(back_btn)
	resized.connect(_fit)

## Large, whatever the window: up to 330 wide, with room round the lifted one.
func _fit() -> void:
	var gap: float = clampf(size.x * 0.035, 28.0, 60.0)   # room for the lifted card's light (Limner)
	var sides: float = 140.0 if size.x > 1100.0 else 56.0
	_row.add_theme_constant_override("separation", int(gap))
	var wide: float = clampf((size.x - sides - gap * (_row.get_child_count() - 1)) / _row.get_child_count(), 160.0, 330.0)
	for card in _row.get_children():
		card.custom_minimum_size = Vector2(wide, minf(wide * 1.5, size.y * 0.56))

## Shows the cards, with the keyboard on the script played last. `recommend`: the first script carries a "Recommended" tag, until the player has won
## a real case (Michael, Dec 26).
func open(last: String, can_go_back: bool, back_text: String, recommend: bool = false) -> void:
	cards.starter.badge = "Recommended" if recommend else ""
	back_btn.visible = can_go_back
	back_btn.text = back_text
	show()
	if cards.has(last):
		cards[last].grab_focus.call_deferred()
