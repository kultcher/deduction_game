## Whether evil tells a sighting it made up (Michael, Dec 29, after playtest 90566, where Howell claimed to have seen Agnes out just after Greta,
## whom everyone was nearly sure of, had said the same: Agnes had been home, and went from 21 to 78 on Howell at once). Asked each time one could
## be told, not only when it's planned. Four questions:
##   1. Would anyone believe me? Not once the town is nearly sure of the liar.
##   2. What does it cost? Whoever is named knows it's false and is as good as a vote to hang the liar, so the chance of telling it falls by that
##      vote's share of a hanging: a fifth where five votes hang, half where two do. Nothing where they're nearly sure of the liar already.
##   3. Is a teammate's story worth joining? Not where one the town is nearly sure of has already named that person that night.
##   4. Cornered (the town nearly sure of it, and badly exposed), a liar may still try it, whatever the cost.
## A liar thinks of this as it does of a reading that would give it away (FabricationCheck: BASE + INSIGHT x Insight), so careless ones slip.
## Not asked of a bluffed Night Watch's report, nor a sighting that repeats one (Michael: "Leave the Night Watch part out for now"), nor one the
## town has already heard. Asked again about a night by the Demonologist, or at the podium in front of them, a liar stands by what it told them
## (told_player, in Evil.fake_night_sighting). The draws are its own, seeded by who is lying about whom and which night, so asking again gives the same answer.
extends RefCounted

const Tuning = preload("res://sim/tuning.gd")

## Diagnostics: off, evil tells what it made up without a thought (tools only).
static var enabled: bool = true


## How sure `m` is that `id` is evil: the chance it gives it, as of its last look at the evidence. That's the number a playtest review quotes, and what
## Michael set the mark on (0.82 or more on Greta in 90566). Not Mind.susp, which stood at 0.6 for the same people. Mind.susp only for a mind that has
## weighed nothing yet.
static func sure(m, id: String) -> float:
	var Doubt = load("res://workshop/own_gift_doubt.gd")
	var chances: Dictionary = m.get_meta(Doubt.META).get("posterior", {}) if m.has_meta(Doubt.META) else {}
	return float(chances[id]) if chances.has(id) else load("res://sim/mind.gd").susp(m, id)


## How sure the good people left are of `id`, on average: the room as evil reads it.
static func town_on(w, id: String) -> float:
	var minds: Array = w.living_good().filter(func(m): return m.id != id)
	return minds.reduce(func(t, m): return t + sure(m, id), 0.0) / maxi(1, minds.size())


static func nearly_sure(w, id: String) -> bool:
	return town_on(w, id) >= Tuning.Evil.TOWN_NEARLY_SURE


## Nearly caught, with the talk, the player and the block on it.
static func cornered(w, n) -> bool:
	return nearly_sure(w, n.id) and load("res://sim/evil.gd").badly_exposed(w, n)


## A teammate the town is nearly sure of who has already told it of seeing `who` out that night, or "".
static func lost_story(w, n, who: String, night: int) -> String:
	for m in w.npcs:
		if m != n and m.is_evil() and told_town(m, who, night) and nearly_sure(w, m.id):
			return m.id
	return ""


static func told_town(n, who: String, night: int) -> bool:
	return n.told_to.keys().any(func(k): return str(k).begins_with("town|sighting:%s:%s:%d:" % [n.id, who, night]))


## Whether `n` has told the Demonologist it saw `who` out that night (Mind's answer about a night, or about a person).
static func told_player(n, who: String, night: int) -> bool:
	return n.told_to.has("player|saw:%s:%d" % [who, night])


## Whether the day's planter could be `n`: someone the town would still believe, or who's cornered.
static func could_plant(w, n) -> bool:
	return not enabled or not nearly_sure(w, n.id) or cornered(w, n)


## Whether evil soul `n` tells its made-up sighting `s` ({who, day, ...}).
static func tells(w, n, s: Dictionary) -> bool:
	var who: String = str(s.get("who", ""))
	var night: int = int(s.get("day", -1))
	if not enabled or not w.by_id.has(who) or not w.scripted.is_empty() or told_town(n, who, night) or not load("res://sim/evil.gd")._own_fake_watch(n, night).is_empty():
		return true
	if cornered(w, n):
		return true
	var why: String = ""
	var mate: String = lost_story(w, n, who, night)
	var share: float = 1.0 / float(maxi(1, w.vote_threshold()))
	if nearly_sure(w, n.id):
		why = "the town is nearly sure of it, so nobody would believe it"
	elif mate != "":
		why = "%s has said the same, and the town is nearly sure of them" % w.by_id[mate].name
	elif sure(w.by_id[who], n.id) < Tuning.Evil.TOWN_NEARLY_SURE and _draw(w, n, "sighting_cost", who, night) < share:
		why = "%s would know it for a lie, and be a vote to hang it" % w.by_id[who].name
	if why == "":
		return true
	var p: float = Tuning.Evil.FABRICATION_NOTICE_BASE + Tuning.Evil.FABRICATION_NOTICE_INSIGHT * float(n.traits.get("insight", 0.5))
	var noticed: bool = _draw(w, n, "sighting_notice", who, night) < p
	var key: String = "sighting_weighed:%s:%s:%d:%s" % [n.id, who, night, why]
	if not w.evil_plan.has(key):
		w.evil_plan[key] = true
		w.dlog.think(n.id, "lie", ("Keeps its made-up sighting of %s on night %d to itself: %s." if noticed else "Doesn't stop to think, of its made-up sighting of %s on night %d, that %s.") % [w.by_id[who].name, night, why],
			{"use": "sighting_weighed", "held": noticed, "target": who, "night": night, "why": why})
	return not noticed


static func _draw(w, n, topic: String, who: String, night: int) -> float:
	var r := RandomNumberGenerator.new()
	r.seed = hash([w.seed_value, topic, n.id, who, night])
	var draw: float = r.randf()
	return w.decision_draw_override.call(w.day, w.phase, n.id, topic, who, "", draw, 0) if w.decision_draw_override.is_valid() else draw
