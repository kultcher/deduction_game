## Circumstantial quiet-night support, not an inferred attack or a role proof.
extends RefCounted
const Challenges = preload("res://workshop/reading_challenges.gd")
const Maniac = preload("res://workshop/maniac.gd")
const C = preload("res://sim/content.gd")

static func _causes_quiet(role: String) -> bool:
	var rdef = C.role_def(role)
	return rdef != null and rdef.can_cause_quiet_night

## The nights a protective report could have caused quiet night q: that night with an ordinary
## Demon; with a delayed Demon (the Breathstealer) the night before, since a quiet night means
## the visit the night before was turned away (Beadle, #874; A2). Both on a mixed script, or where
## a Maniac may hunt in the Demon's place: it kills that night (World.resolve_night; Codex on #875).
static func cause_nights(view: Dictionary, q: int) -> Array:
	var demons: Array = view.get("script_demons", [])
	var delayed: int = demons.filter(func(d): return C.is_delayed_demon(str(d))).size()
	if delayed == 0:
		return [q]
	if int(Maniac.hunted(view).maniac) & (1 << clampi(q - 1, 0, 31)) != 0:
		return [q]   # someone died that night, of the Maniac: no visit was turned away
	if delayed == demons.size() and not ("maniac" in view.get("script_minions", [])):
		return [q - 1]
	return [q - 1, q]

static func assess(view: Dictionary, cards: Array, listener: Dictionary) -> Dictionary:
	var result = {}
	if not view.get("live_activity", false):
		return result
	var quiets: Array = cards.filter(func(c): return c.kind == "quiet" and not c.get("quoted", false))
	var counted: Array = []
	for quiet in quiets:
		if quiet.night in counted:
			continue
		counted.append(quiet.night)
		var q_nights: Array = cause_nights(view, int(quiet.night))
		var claims: Array = cards.filter(func(c): return not c.get("quoted", false) and ((c.kind == "claim" and _causes_quiet(c.get("role", ""))) or (c.kind == "report" and _causes_quiet(c.get("role", "")) and int(c.night) in q_nights)))
		var people: Array = []
		for claim in claims:
			if claim.source not in people:
				people.append(claim.source)
		for person in people:
			var person_claims: Array = claims.filter(func(c): return c.source == person)
			var role: String = person_claims[0].role
			var rdef = C.role_def(role)
			var source_quality: float = Challenges.quality(listener, person)
			var weight: float = rdef.quiet_night_claim_weight * source_quality / maxf(people.size(), 1)
			if quiet.get("ward", "") != "":
				weight *= 0.5 # the player's ward is an explicit competing explanation
			if view.get("timeline", {}).get("events", []).any(func(e): return e.kind == "knell" and e.at.day == quiet.night):
				weight *= 0.4
			if not result.has(person):
				result[person] = {"weight": 0.0, "nights": [], "role": role, "cards": []}
			# Only the first failed attack can validate a Veteran's survival gift.
			if rdef.quiet_night_once and not result[person].nights.is_empty():
				continue
			result[person].weight = minf(result[person].weight + weight, 0.10)
			result[person].nights.append(quiet.night)
			result[person].cards.append(quiet.id)
			result[person].cards.append_array(person_claims.map(func(c): return c.id))
	return result

static func owns(entry: Dictionary, cards: Array, view: Dictionary = {}) -> bool:
	# Exact legacy mechanism, night and claimant. Never absorb other proof effects.
	var meta: Dictionary = entry.get("meta", {})
	if meta.get("kind") not in ["proof", "quiet_night"]:
		return false
	for quiet in cards.filter(func(c): return c.kind == "quiet"):
		var q_nights: Array = cause_nights(view, int(quiet.night))
		for claim in cards.filter(func(c): return c.kind == "claim" and _causes_quiet(c.get("role", "")) or c.kind == "report" and _causes_quiet(c.get("role", "")) and int(c.night) in q_nights):
			if entry.get("eid") != "quiet:%d>%s" % [quiet.night, claim.source] or entry.get("rel", []) != [claim.source, -1, "report"]:
				continue
			var expected: float = C.role_def(claim.role).quiet_night_effect
			var effects: Array = entry.get("effects", [])
			if effects.is_empty() or (effects.size() == 1 and effects[0][0] == claim.source and is_equal_approx(float(effects[0][1]), expected)):
				return true
	return false
