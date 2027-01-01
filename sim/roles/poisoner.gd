## Poisoner role definition and metadata.
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "poisoner"
	display_name = "Poisoner"
	align = "evil"
	kind = "evil"
	tags = ["night_walker", "bell_stopped"]
	minion = true
	night_walk = true
	desc = "Each night, chooses a person and walks to their block. That person is Poisoned until the start of the next night."
	shape = "NONE"
