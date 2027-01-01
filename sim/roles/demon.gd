## Demon role definition and metadata.
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "demon"
	display_name = "Demon"
	align = "evil"
	kind = "evil"
	desc = "Each night (not Night 0), chooses a person and walks to their block. That person dies."
	shape = "NONE"
