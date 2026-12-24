## The Workshop's shared UI helpers (labels, buttons, options): the base of
## ui/case_workshop_canvas.gd and so of the live Workshop (ui/live_case_workshop.gd). Its old
## standalone list-experiment scene was retired on Nov 20.
extends Control

const Solver = preload("res://workshop/solver.gd")
const C = preload("res://sim/content.gd")
const WorkshopSkin = preload("res://ui/theme.gd")

## What the Workshop is working on: the view its cards and people come from, and the case the
## board compiles to. The live Workshop fills both (ui/live_case_workshop.gd). It was a fixture
## Session (workshop/session.gd), built from seed 692 on every open and then overwritten.
class WorkshopState:
	var scenario: Dictionary = {"public_view": {"people": [], "cards": []}}
	var case_data: Dictionary = Solver.empty_case()

var session = WorkshopState.new()
var status: Label

func _label(parent: Node, text_value: String, size_value: int = 17, color: String = "text") -> Label:
	var label = Label.new()
	label.text = text_value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", size_value)
	label.add_theme_color_override("font_color", WorkshopSkin.color(color))
	parent.add_child(label)
	return label

func _button(parent: Node, title: String, action: Callable) -> Button:
	var button = Button.new()
	button.text = title
	button.pressed.connect(action)
	parent.add_child(button)
	return button

func _option(parent: Node, labels: Array) -> OptionButton:
	var option = OptionButton.new()
	option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	option.clip_text = true
	for label in labels:
		option.add_item(str(label))
	parent.add_child(option)
	return option

func _clear(parent: Node) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()

## Tell the player something: why a thing was refused ("refuse"), what was done ("done"), or what to
## do next ("guide"). The live Workshop shows it as a note over the cards.
func say(text_value: String, _kind: String = "refuse") -> void:
	if status != null:
		status.text = text_value

func _unique(values: Array) -> Array:
	var result: Array = []
	for value in values:
		if value not in result:
			result.append(value)
	return result

func _name(id: String) -> String:
	return Solver.person_name(session.scenario.public_view, id)

func _names(ids: Array) -> String:
	return ", ".join(PackedStringArray(ids.map(func(id): return _name(id)))) if not ids.is_empty() else "none"

func _report(id: String) -> Dictionary:
	return Solver.card_by_id(session.scenario.public_view, id)

# ---- Declared for the shared helpers above; the live Workshop's classes override them.

## Apply an edit and refresh (ui/live_case_workshop.gd).
func _edit() -> void:
	pass
