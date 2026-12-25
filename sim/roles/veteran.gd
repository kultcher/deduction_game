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
	return false # only worth it as part of an attack (see Evil._veteran_to_break)


## A Veteran's "reading" is surviving the Demon's attack: nothing poisons or deludes it, so it never
## says its gift may have been turned (Michael, Dec 21; playtest 35941: Odette announced 38% doubt).
func doubt_means_turned(_n, _night: int) -> bool:
	return false


func short_text(d: Dictionary, _src: String, _nm: Callable) -> String:
	return "Attacked; came from %s" % content().block_name(d.get("block", ""))


func survives_demon_attack(v) -> bool:
	return not v.is_evil() and not v.gift_broken() and not v.vet_used


## An evil bluffer's attack, on a night the Demon faked for it (Michael, Dec 22; smarter evil 3.4;
## Evil.fake_quiet_target): told as a real Veteran's, from the Demon frame's block. No other quiet night
## gives it one.
func generate_bluff_reading(w, n, plan: Dictionary, _s: String, _mate, _asked: Array) -> Dictionary:
	var fq: Dictionary = plan.get("fake_quiet", {})
	if str(fq.get("who", "")) != n.id or str(fq.get("role", "")) != id or int(fq.get("night", -1)) != w.day:
		return {}
	var from: String = load("res://sim/evil.gd")._fake_attack_block(w, n)
	if from == "":
		return {}
	return {"entry": {
		"data": {"attacked": w.day, "block": from},
		"text": "the Demon came for me on night %d and I lived; it came from %s" % [w.day, content().block_name(from)],
	}, "why": "the Demon faked a quiet night, so it could claim the attack, and pointed at the block of evil's frame"}


func on_survive_attack(w, v) -> void:
	v.vet_used = true
	# Where the attacker came from: its home block, where it set out (Michael, Dec 8). The same for
	# the Demon, a Maniac hunting in its place, and a Hexer, which kills from where it sleeps.
	var killer = w.night_killer()
	var from: String = killer.home_block if killer != null else v.home_block
	w._add_info(v, {
		"data": {"attacked": w.day, "block": from},
		"true": true,
		"text": "the Demon came for me on night %d and I lived; it came from %s" % [w.day, content().block_name(from)],
	})
