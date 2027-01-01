## Breathstealer role definition and simulation hooks.
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "breathstealer"
	display_name = "Breathstealer"
	align = "evil"
	kind = "evil"
	minion = false
	day = false
	status = "experimental"
	desc = "Each night, chooses a person and walks to their block. That person is Silenced the next day and dies on the following night."
	shape = "NONE"


## Deprecated daytime hook (the Breathstealer now kills by night with a one-day delay).
func free_location(_w, _bs, idle: String, _evil) -> String:
	return idle


## Handled as a delayed-kill night Demon in World.resolve_night.
func run_day_gift(_w, _bs, _mind, _evil) -> void:
	pass
