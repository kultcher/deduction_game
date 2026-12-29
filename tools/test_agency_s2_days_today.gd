## Agency scenario 2 under today's judge, with the acting layer off: the same case presented on days 1 to 5 moves people no more on a later
## day than on the first, while it's still the same case. Its rules, and the other half, are in test_agency_s2_days.gd, which this was part of until
## Dec 29 (split for time: Bailiff).
##   godot --headless --path . --script res://tools/test_agency_s2_days_today.gd
extends "res://tools/test_agency_s2_days.gd"


func _lift() -> bool:
	return false
