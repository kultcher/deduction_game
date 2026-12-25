## The Poisoner and the Demon working together (Michael, Dec 24).
##   - Evening meetings (approved by Michael, Dec 25): when there's something to plan, they go to the same place in the evening on purpose and talk.
##     With a Hexer, that's until the Poisoner has heard where today's hex was laid. With any other Demon, it's any evening someone good claims a gift
##     worth acting on, even if both know of it already: they talk again to plan the night (Michael, Dec 25). It goes through the ordinary conversations (World._pre_pair, _post_pair), so it's one the player can see, or one anyone
##     else there can report; and it's their one private talk of the day.
extends RefCounted

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")

static func _evil():
	return load("res://sim/evil.gd")

static func _pair(w) -> Array:
	var d = w.demon()
	var m = w.living_with_role("poisoner")
	if w.evil_plan.is_empty() or w.day < 1 or d == null or not d.alive or m == null or not m.is_evil() or load("res://sim/scripted_case.gd").on(w):
		return []
	return [d, m]


# ---------------------------------------------------------------- evening meetings

## What they have to plan tonight, in words, or "": where the Hexer's curse is, unless the Poisoner has heard; or someone's gift worth planning
## around, whether or not both know of it.
static func needs(w, d, m) -> String:
	var Evil = _evil()
	if C.is_day_demon(str(d.role)):
		return "where today's hex is" if Evil.laid_and_told(w, m) == "" else ""
	for n in w.living_good():
		if Evil.claim_threat(w, n, d) > 0.0 or Evil.claim_threat(w, n, m) > 0.0:
			return "whose gifts are worth acting on"
	return ""

## At the start of the evening, before anyone pairs off: they make for the same public place. Not when either is silenced, or has had
## its talk today. The Hexer keeps to the place it chose, so its curse isn't stopped; otherwise wherever one of them was going.
static func evening(w) -> void:
	w.evil_plan.erase("evening_meeting")
	var pr: Array = _pair(w)
	if pr.is_empty() or w.phase != C.EVENING:
		return
	var d = pr[0]
	var m = pr[1]
	for x in pr:
		if x.silenced or x.working or x.busy_with != "" or x.pair_day == w.day:
			return
	var why: String = needs(w, d, m)
	if why == "" or not w.decision_roll(d, "evil_evening_meeting", Tuning.Evil.EVENING_MEETING_CHANCE, {"why": why}, m.id):
		return
	var public: Array = C.role_def("daykiller").PUBLIC
	var place: String = "tavern"
	for x in pr:
		if str(x.loc) in public:
			place = str(x.loc)
			break
	if C.is_day_demon(str(d.role)) and place != str(d.loc):
		return
	d.loc = place
	m.loc = place
	w.evil_plan["evening_meeting"] = {"day": w.day, "place": place, "with": [d.id, m.id]}
	w.dlog.add("evil_evening_meeting", d.id, m.id, {"loc": place, "why": why}, "%s and %s make for %s to talk: %s." % [d.name, m.name, C.loc_name(place), why])

## The two still to meet this evening, or [].
static func waiting(w) -> Array:
	var mt: Dictionary = w.evil_plan.get("evening_meeting", {})
	if int(mt.get("day", -1)) != w.day or w.phase != C.EVENING:
		return []
	var out: Array = mt["with"].map(func(id): return w.by_id[id])
	return out if out.all(func(x): return x.available() and not x.silenced and x.pair_day != w.day) and out[0].loc == out[1].loc else []
