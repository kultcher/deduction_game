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
	desc = "The first time the Veteran would be killed by an attacker, they survive. If they still live, they learn which block the attacker came from."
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
## Evil.fake_quiet_target): told as a real Veteran's, from the Demon frame's block. The only other quiet night
## that gives it one is one a Warden made (claim_stopped_attack).
func generate_bluff_reading(w, n, plan: Dictionary, _s: String, _mate, _asked: Array) -> Dictionary:
	var fq: Dictionary = plan.get("fake_quiet", {})
	if str(fq.get("who", "")) != n.id or str(fq.get("role", "")) != id or int(fq.get("night", -1)) != w.day or has_attack_story(n):
		return {}
	return _attack_story(w, n, w.day, "the Demon faked a quiet night, so it could claim the attack, and pointed at the block of evil's frame")


## An attack on evil `n` on `night`, as a real Veteran tells it; {} when no block suits it.
func _attack_story(w, n, night: int, why: String) -> Dictionary:
	var from: String = load("res://sim/evil.gd")._fake_attack_block(w, n)
	if from == "":
		return {}
	return {"entry": {
		"data": {"attacked": night, "block": from},
		"text": "the Demon came for me on night %d and I lived; it came from %s" % [night, content().block_name(from)],
	}, "why": why}


## Whether evil `n` already has an attack to tell of, from a faked night or a stopped one: a real Veteran survives only one.
static func has_attack_story(n) -> bool:
	return n.info_log.any(func(e): return e.get("role", "") == "veteran" and not e.get("disowned", false))


## At its turn in the meeting, evil's Veteran may claim the attack a Warden turned away last night (Michael, Dec 31): the
## town only sees that nobody died. True when it does; it then comes out with it, as a real Veteran would.
##   - Evil knows the Demon's attack failed, and that no ward was on the door. With the Veteran among the gifts evil knows
##     aren't in play, it was a Warden.
##   - Not once the player's ward is known to have stopped the Demon that night, nor against a good soul's Veteran claim.
##   - 2 times in 5, and one attack a game, a faked night's included: a real Veteran survives only one.
##   - Not on a night the town has heard it was out, or it has owned to being out.
##   - Not when someone claiming the Warden is less suspected than it is, as the town's talk goes.
func claim_stopped_attack(w, n) -> bool:
	var plan: Dictionary = w.evil_plan
	var night: int = _quiet_attack_night(w)
	if not n.is_evil() or str(plan.get("bluffs", {}).get(n.id, "")) != id or not str(n.claimed_role) in ["", id] or not id in w.bluffs \
			or int(plan.get("stopped_attack", {}).get("night", -1)) == night or has_attack_story(n):
		return false
	# The town has heard it was out, or it knows it was caught out or has said so itself: nobody came to its door (Beadle on #1772).
	if load("res://sim/take_back.gd").seen_out(w, n).has(night) or night in load("res://sim/caught_out.gd").nights(w, n):
		return false
	if night < 0 or not _warden_stopped(w, night) or _ward_known(w, n, night):
		return false
	var Evil = load("res://sim/evil.gd")
	for pc in w.standing_claims():
		var c = w.by_id.get(str(pc["who"]))
		if c == null or c == n:
			continue
		if str(pc["role"]) == id and not c.is_evil():
			return false
		if str(pc["role"]) == "warden" and c.alive and Evil.public_heat(w, c) < Evil.public_heat(w, n):
			return false
	var story: Dictionary = _attack_story(w, n, night, "a Warden turned the Demon away, so it claimed the attack for itself, and pointed at the block of evil's frame")
	if story.is_empty():
		return false
	plan["stopped_attack"] = {"night": night, "who": n.id, "told": w.decision_roll(n, "veteran_stopped_attack", float(Tuning.Roles.VETERAN.bluff_stopped_attack))}
	if not plan.stopped_attack.told:
		return false
	Evil.add_late_story(w, n, id, story, night)
	return true


## The night whose attack last night's quiet speaks to, or -1 when somebody died: the night before, for a Breathstealer,
## whose kill comes a night late (Codex on #1772; Warden.told_saves goes by the same record).
static func _quiet_attack_night(w) -> int:
	for e in w.dlog.entries:
		if e["type"] == "quiet_night" and int(e["data"].get("night", -1)) == w.day - 1:
			return int(e["data"].get("credits", w.day - 1))
	return -1


## Whether the Demon's own attack on `night` failed at a door with no ward of the player's on it.
static func _warden_stopped(w, night: int) -> bool:
	return w.dlog.entries.any(func(e): return e["type"] == "kill_failed" and e["data"].has("why") and int(e.get("day", -1)) == night and str(e["data"]["why"]) != "protected_player")


## Whether evil `n` has heard that a ward of the player's leaves it no attack to claim on `night`: one scorched, or one on its own
## door, which would have stopped the Demon (Codex on #1772; Warden._ward_rules_out goes by the same record).
static func _ward_known(w, n, night: int) -> bool:
	return w.dlog.entries.any(func(e): return e["type"] == "player_ward_context" and int(e["data"].get("night", -1)) == night \
		and (e["data"].get("public", false) or n.id in e["data"].get("listeners", [])) \
		and (str(e.get("target", "")) == n.id or str(e["data"].get("kind", "")) == "scorched_sigil"))


## Having survived an attack, it always tells the town at the next meeting: "100%, should always come out the night after surviving an attack"
## (Michael, Dec 31). Promising the Demonologist to tell them first doesn't hold it back; silenced, it tells at the first meeting it can. Evil's
## made-up attack comes out as promptly. One already out tells it with its turn, as any new reading.
func must_come_out(w, n) -> String:
	# Caught out on a night this gift can't explain, evil weighs another gift first (CaughtOut.before_claim).
	if n.is_evil() and not load("res://sim/caught_out.gd").unexplained(w, n).is_empty():
		return ""
	return "the Demon came for it and it lived" if n.info_log.any(func(e): return e.get("role", "") == id and not e.get("shared", false) \
		and not e.get("disowned", false) and not e.get("quiet", false)) else ""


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
