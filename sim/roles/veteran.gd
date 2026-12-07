## Veteran role definition and simulation hooks.
##
## Shape: NIGHT_EVENT (the first time the demon attacks the Veteran, they survive and
## learn the last block the attacker came through).
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "veteran"
	display_name = "Veteran"
	align = "good"
	kind = "passive"
	tags = ["protection", "kill_protection"]
	desc = "The first time the Demon attacks the Veteran, they survive it unless their gift has failed, and if they survive, they learn the last block the attacker came through."
	shape = "NIGHT_EVENT"
	produces_readings = true
	can_cause_quiet_night = true
	quiet_night_effect = Tuning.Roles.VETERAN.quiet_night_effect
	quiet_night_claim_weight = Tuning.Roles.VETERAN.quiet_night_claim_weight
	quiet_night_once = true
	hard_to_kill = true


func gift_live_tonight(_w, _n) -> bool:
	return false # only worth it as part of an attack (see poison_for_kill)


func short_text(d: Dictionary, _src: String, _nm: Callable) -> String:
	return "Attacked; came by %s" % content().block_name(d.get("block", ""))


func survives_demon_attack(v) -> bool:
	return not v.is_evil() and not v.gift_broken() and not v.vet_used


func on_survive_attack(w, v) -> void:
	v.vet_used = true
	var killer = w.night_killer()
	var path: Array = killer.night_path  # the Brute's path when it hunts
	var from: String = path[path.size() - 2] if path.size() >= 2 else v.home_block
	if content().is_day_demon(killer.role) and path.is_empty():
		from = killer.home_block  # a Hexer has no route: the hint points at where it sleeps
	w._add_info(v, {
		"data": {"attacked": w.day, "block": from},
		"true": true,
		"text": "the Demon came for me on night %d and I lived; it came by way of %s" % [w.day, content().block_name(from)],
	})
