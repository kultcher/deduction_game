## Veteran role definition and simulation hooks.
##
## Shape: NIGHT_EVENT (the first time the demon attacks the Veteran, they survive and
## learn the block the attacker came from: its home block).
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "veteran"
	display_name = "Veteran"
	align = "good"
	kind = "passive"
	tags = ["protection", "kill_protection"]
	desc = "The first time the Demon attacks the Veteran, they survive. If they still live, they learn which block the attacker came from."
	shape = "NIGHT_EVENT"
	produces_readings = true
	can_cause_quiet_night = true
	quiet_night_effect = Tuning.Roles.VETERAN.quiet_night_effect
	quiet_night_claim_weight = Tuning.Roles.VETERAN.quiet_night_claim_weight
	quiet_night_once = true
	hard_to_kill = true


func gift_live_tonight(_w, _n) -> bool:
	return false # only worth it as part of an attack (see poison_for_kill)


## A Veteran's "reading" is surviving the Demon's attack: nothing poisons or deludes it, so it never
## says its gift may have been turned (Michael, Dec 21; playtest 35941: Odette announced 38% doubt).
func doubt_means_turned(_n, _night: int) -> bool:
	return false


func short_text(d: Dictionary, _src: String, _nm: Callable) -> String:
	return "Attacked; came from %s" % content().block_name(d.get("block", ""))


func survives_demon_attack(v) -> bool:
	return not v.is_evil() and not v.gift_broken() and not v.vet_used


func on_survive_attack(w, v) -> void:
	v.vet_used = true
	# Where the attacker came from: its home block, where it set out (Michael, Dec 8). The same for
	# the Demon, a Brute hunting in its place, and a Hexer, which kills from where it sleeps.
	var killer = w.night_killer()
	var from: String = killer.home_block if killer != null else v.home_block
	w._add_info(v, {
		"data": {"attacked": w.day, "block": from},
		"true": true,
		"text": "the Demon came for me on night %d and I lived; it came from %s" % [w.day, content().block_name(from)],
	})
