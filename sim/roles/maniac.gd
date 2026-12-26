## Maniac role definition and simulation hooks.
##
## A violent minion who hunts in place of the Demon while alive. The Demon stays
## home and leaves no traces while the Maniac hunts. The Maniac drops two physical traces
## per hunt. Identifies strictly as a Minion (not a Demon). When executed or suppressed
## by the Sexton, the Demon hunts as normal.
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "maniac"
	display_name = "Maniac"
	align = "evil"
	kind = "evil"
	tags = ["minion", "night_walker", "bell_stopped"]
	minion = true
	night_walk = true
	desc = "While you are alive, you hunt and kill in place of the Demon (dropping two traces); the Demon stays home. You register as a minion, not the Demon."
	shape = "NONE"
	# Experimental: offered in the script editor and by playtest marks, never drawn on the Default or a
	# dynamic script. The judge models it beside the ordinary Demon, the Breathstealer or the Vindictus, one to a script (workshop/maniac.gd).
	status = "experimental"


func is_active_hunter(w, maniac) -> bool:
	return maniac != null and maniac.alive and not maniac.gift_broken() and not w.is_minion_suppressed()
