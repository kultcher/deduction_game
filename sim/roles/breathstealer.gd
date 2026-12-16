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
	desc = "Each night, walks to a person's home. That person is silenced the next day and dies the following night."
	shape = "NONE"


const PUBLIC: Array = ["tavern", "well", "chapel", "bakery", "wharf", "smithy", "mill", "graveyard"]


## Whom it most wants silenced: the biggest public threat it may silence today.
static func preferred_target(w, bs, evil):
	var best = null
	var best_s: float = -1.0
	for n in w.living_good():
		if n.id == bs.breath_last or n.silenced or n.silence_pending >= 0:
			continue
		var s: float = evil.intel_threat(bs, n.id) + evil.public_hostility(w, n)
		var parts: Dictionary = evil._public_threat(w, n)
		for k in parts:
			s += float(parts[k])
		if s > best_s:
			best_s = s
			best = n
	return best


## Deprecated daytime hook (the Breathstealer now kills by night with a one-day delay).
func free_location(_w, _bs, idle: String, _evil) -> String:
	return idle


## The Breathstealer picks whom to silence, among the good on its block (not the same
## person twice running). Likelier as the day goes on; the most dangerous voice first.
func breath_target(w, bs, evil) -> String:
	# Both the Breathstealer and their target must be out in a public place on the
	# same block (Case 22485: no stealing breath from or inside a private house).
	if bs.at_home():
		return ""
	var b: String = w.loc_block(bs.loc)
	var cands: Array = w.living_good().filter(func(m): return m.id != bs.breath_last and m.silence_pending < 0 and not m.silenced \
		and not m.at_home() and w.loc_block(m.loc) == b)
	if cands.is_empty():
		return ""
	var best = ""
	var best_s = -99.0
	var scores = {}
	var observed = {}
	for n in cands:
		var parts: Dictionary = evil._public_threat(w, n)
		var hostile: float = evil.public_hostility(w, n)
		if hostile > 0.0:
			parts["publicly_against_us"] = hostile
		var known: float = evil.intel_threat(bs, n.id)
		if known > 0.0:
			parts["known_threat"] = known
		var noise_draw: float = w.rng.randf()
		parts["noise"] = snappedf(noise_draw * Tuning.Roles.BREATHSTEALER.noise, 0.01)
		var total = 0.0
		for k in parts:
			total += parts[k]
		if w.dlog.live_feed != null and w.dlog.live_feed.enabled:
			observed[n.id] = {"score": total, "raw_draw": noise_draw, "noise": parts["noise"], "parts": parts.duplicate()}
		scores[n.id] = snappedf(total, 0.01)
		if total > best_s:
			best_s = total
			best = n.id
	w.observe_ranked(bs, "silence_ranking", observed, best, Tuning.Roles.BREATHSTEALER.noise)
	var p: float = Tuning.Roles.BREATHSTEALER.phase_probs_high[w.phase] if best_s > Tuning.Roles.BREATHSTEALER.high_score_threshold else Tuning.Roles.BREATHSTEALER.phase_probs_low[w.phase]
	# A crowd is cover: with enough others in the same place, anyone could have done it.
	var crowd: int = w.living().filter(func(m): return m.id != bs.id and m.loc == bs.loc).size()
	if crowd >= Tuning.Roles.BREATHSTEALER.crowd_size:
		p = minf(1.0, p + Tuning.Roles.BREATHSTEALER.crowd_bonus)
	if not w.decision_roll(bs, "silence_this_phase", p, {"best_target_score": best_s, "crowd": crowd}, best):
		w.dlog.think(bs.id, "breath_choice", "Breathstealer holds off this phase (best %s, %.2f)." % [best, best_s], {"scores": scores})
		return ""
	w.dlog.think(bs.id, "breath_choice", "Breathstealer silences %s (score %.2f)." % [best, best_s], {"scores": scores})
	return best


## Handled as a delayed-kill night Demon in World.resolve_night.
func run_day_gift(_w, _bs, _mind, _evil) -> void:
	pass
