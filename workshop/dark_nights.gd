## Nights nobody could be seen on (the Vindictus, experimental; Michael, Dec 24): if a Minion was hanged that day,
## people out that night go unseen. It's never announced, so the judge weighs each night after a hanging both ways
## (LiveActivity._dark_mix): in worlds where the hanged soul was a Minion, "nobody was seen" says nothing, and a good soul
## can't have seen anyone. A Marked soul's hanging can bring it too, at the usual rate.
## It hides sightings and nothing else: the Lamplighter's count, the Confessor's call, the Monitor's night, traces, wards
## and what people say of themselves are read as ever.
extends RefCounted

const Tuning = preload("res://sim/tuning.gd")


## Diagnostics: off, every night is an ordinary one (tests and tools only).
static var enabled: bool = true


## The share of the script's Demons that bring such nights: 0 off the script, or where the script isn't known.
static func share(view: Dictionary) -> float:
	var demons: Array = view.get("script_demons", [])
	return float(demons.count("vindictus")) / float(demons.size()) if enabled and not demons.is_empty() else 0.0


## {night: [who was hanged that day]}: the nights that may have been dark.
static func nights(view: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	if share(view) <= 0.0:
		return out
	var hanged: Dictionary = view.get("timeline", {}).get("executions", {})
	for day in hanged:
		if not hanged[day].is_empty():
			out[int(day)] = hanged[day]
	return out


## What a card says of who could be seen: "seen" (its teller saw someone that night, so it wasn't dark, if they're
## honest), "nobody" (a watch that saw no one: what a dark night always brings), or "" (neither).
static func says(card: Dictionary) -> String:
	if bool(card.get("quoted", false)) or bool(card.get("known_self", false)):
		return ""
	var data: Dictionary = card.get("data", {}) if card.get("data") is Dictionary else {}
	match str(card.get("kind", "")):
		"sighting":
			var who: Array = card.get("subjects", [card.get("subject", "")])
			# What someone says of their own night, or of a guard they stood, is no glimpse; nor is an inferred outing.
			if bool(card.get("admitted", false)) or card.has("guard_claim") or str(card.get("source", "")) == "evidence" or who == [card.get("source", "")]:
				return ""
			return "seen"
		"own_face":
			return "seen"
		"alibi":
			# "I saw them go in and never come out": seen from a window. One's own word, and the dead's of themselves, aren't.
			return "" if str(card.get("subject", "")) == str(card.get("source", "")) else "seen"
		"coverage":
			return "nobody"
		"report":
			if bool(card.get("duty_only", false)):
				return ""
			if str(card.get("role", "")) == "nightwatch":
				return "nobody" if data.get("seen", []).is_empty() else "seen"
			if str(card.get("role", "")) == "wakeman":
				return "seen" if bool(data.get("out", false)) else "nobody"
	return ""


## `cards` as they read if `night` was dark: a watch that saw nobody says only that its watcher was there.
static func unseen(cards: Array, night: int) -> Array:
	var out: Array = []
	for c in cards:
		if int(c.get("night", -1)) != night or says(c) != "nobody":
			out.append(c)
		elif str(c.kind) == "report":
			var duty: Dictionary = c.duplicate(true)
			duty["duty_only"] = true
			for k in ["broken_chance", "report_error"]:
				duty.erase(k)
			out.append(duty)
		else:
			# The player's lookout: kept, saying nothing, so the night is still one the model reads.
			var blind: Dictionary = c.duplicate()
			blind["hearing_weight"] = 0.0
			out.append(blind)
	return out


## How likely a good teller is to say they saw someone on a dark night: as far as the word isn't theirs or isn't
## believed, or their gift was broken; never quite nothing.
static func wrong(card: Dictionary) -> float:
	var broken: float = 0.0
	if str(card.kind) == "report":
		broken = maxf(float(card.get("broken_chance", 0.0)), float(card.get("report_error", 0.0)))
	return clampf(maxf(1.0 - float(card.get("hearing_weight", 1.0)), broken), Tuning.Workshop.OWN_ERR, 1.0)


## Each night to weigh both ways, the latest first: [{night, hanged, nobody (some watch saw no one), seen: [cards]}].
## A night nobody told of either way isn't one.
static func to_weigh(view: Dictionary, cards: Array) -> Array:
	var maybe: Dictionary = nights(view)
	var out: Array = []
	for night in maybe:
		var told: Array = cards.filter(func(c): return int(c.get("night", -1)) == night)
		var seen: Array = told.filter(func(c): return says(c) == "seen")
		var nobody: bool = told.any(func(c): return says(c) == "nobody")
		if nobody or not seen.is_empty():
			out.append({"night": night, "hanged": maybe[night], "nobody": nobody, "seen": seen})
	out.sort_custom(func(a, b): return a.night > b.night)
	return out


## At most this many nights can have been dark in one world: a Minion hanged each time, and a Marked soul.
static func most(view: Dictionary) -> int:
	return maxi(0, int(view.get("evil_count", 1)) - 1) + int("marked" in view.get("world_options", {}).get("modifiers", []))
