## Nights the Demon couldn't be seen on (the Vindictus, experimental; Michael, Dec 24): if a Minion was hanged that day, the
## Vindictus goes out unseen that night. Everyone else is seen as usual ("let's hide only the demon": Michael, Dec 29). It's never
## announced, so the judge weighs each night after a hanging both ways (LiveActivity._dark_mix): in worlds where the hanged soul was a
## Minion, whoever is the Demon can't have been seen out, so not seeing them says nothing and an honest glimpse of someone clears them of
## it. A Marked soul's hanging can bring it too, at the usual rate.
## It hides the Demon from eyes and nothing else: the Lamplighter's count, the Confessor's call, the Monitor's night, traces, wards
## and what people say of themselves are read as ever.
extends RefCounted

const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const WatchReports = preload("res://workshop/watch_reports.gd")
const LiveBase = preload("res://workshop/live_activity_base.gd")


## Diagnostics: off, every night is an ordinary one (tests and tools only).
static var enabled: bool = true


## The chance the Demon is one that brings such nights: its share of the script's, 0 off it or where the script isn't
## known. The town's word on the Demon's kind narrows it, as it does the Hexer's (LiveActivity.day_demon_share).
static func share(view: Dictionary) -> float:
	var demons: Array = C.demons_left(view, false)
	match str(view.get("declared_demon_type", "")):
		"hexer":
			return 0.0
		"walker":
			demons = demons.filter(func(d): return not C.is_day_demon(str(d)))
	return float(demons.count("vindictus")) / float(demons.size()) if enabled and not demons.is_empty() else 0.0


## {night: [who was hanged that day]}: the nights the Demon may have been hidden on. A Martyr hanged in another's place counts: it's
## the day's execution (Michael, playtest 73881, note 7), and a Marked one can bring the dark.
static func nights(view: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	if share(view) <= 0.0:
		return out
	var hanged: Dictionary = view.get("timeline", {}).get("executions", {})
	for day in hanged:
		if not hanged[day].is_empty():
			out[int(day)] = hanged[day].duplicate()
	for e in view.get("timeline", {}).get("events", []):
		if str(e.get("kind", "")) == "martyr" and str(e.get("by", "")) != "":
			var d: int = int(e.get("at", {}).get("day", -1))
			if d >= 0:
				if not out.has(d):
					out[d] = []
				if not str(e.by) in out[d]:
					out[d].append(str(e.by))
	return out


## Whether a card is somebody's word on who could be seen out that night: a glimpse, a watch's word on one person, or the player's lookout.
## "I saw them go in and stay in" isn't: that's seen only of someone who did.
static func watched(card: Dictionary) -> bool:
	if bool(card.get("quoted", false)) or bool(card.get("known_self", false)):
		return false
	match str(card.get("kind", "")):
		"sighting":
			# What someone says of their own night, or of a guard they stood, is no glimpse; nor is an inferred outing.
			return not (bool(card.get("admitted", false)) or card.has("guard_claim") or str(card.get("source", "")) == "evidence" or _whom(card) == [card.get("source", "")])
		"coverage":
			return true
		"report":
			return not bool(card.get("duty_only", false)) and WatchReports.is_watch(card)
	return false


static func _whom(card: Dictionary) -> Array:
	return card.get("subjects", [card.get("subject", "")])


## `cards` as they read if the Demon couldn't be seen on `night`: the same words, marked for the kernel (FlagDemonHidden), which then takes
## whoever is the Demon to have shown as little as somebody at home.
static func hidden(cards: Array, night: int) -> Array:
	return cards.map(func(c):
		if int(c.get("night", -1)) != night or not watched(c):
			return c
		var out: Dictionary = c.duplicate()
		out["demon_hidden"] = true
		return out)


## For whether every card could be true: `cards` had `who` been the Demon, and hidden on each night in `on`, so no watch that missed them says
## anything. A night they were surely seen on was an ordinary one, and is left as it is (Codex on #1660). `ids`: the town, where a Changeling
## could have worn their face, so somebody else's glimpse of them isn't sure (Codex on #1660); empty with none about.
static func missed(cards: Array, on: Array, who: String, ids: Array = []) -> Array:
	on = on.filter(func(night): return not cards.any(func(c): return int(c.get("night", -1)) == night and _surely_saw(c, who, ids)))
	var out: Array = []
	for c in cards:
		if not int(c.get("night", -1)) in on or not watched(c):
			out.append(c)
			continue
		var report: bool = str(c.kind) == "report"
		if who in _seen(c):
			out.append(c)
		elif report and WatchReports.only_about(c) == who:
			var duty: Dictionary = c.duplicate(true)
			duty["duty_only"] = true
			for k in ["broken_chance", "report_error"]:
				duty.erase(k)
			out.append(duty)
		elif str(c.kind) == "coverage" or bool(c.get("complete", false)):
			var blind: Dictionary = c.duplicate()
			blind["excluded"] = c.get("excluded", []) + [who]
			out.append(blind)
		else:
			out.append(c)
	return out


static func _seen(card: Dictionary) -> Array:
	return WatchReports.seen(card) if str(card.kind) == "report" else _whom(card) if str(card.kind) == "sighting" else []


## The player's lookout is never fooled by a stolen face (Michael, Dec 22).
static func _surely_saw(card: Dictionary, who: String, ids: Array) -> bool:
	if not watched(card) or not who in _seen(card) or float(card.get("hearing_weight", 1.0)) < 1.0:
		return false
	return ids.is_empty() or not (str(card.kind) == "report" or LiveBase.face_eligible(card, ids))


## Whether the Demon can have been hidden on a night after `hanged` were, as `knowledge` has it: one of them may have been a Minion, or Marked.
static func could_be(view: Dictionary, hanged: Array, knowledge: Dictionary) -> bool:
	return "marked" in view.get("world_options", {}).get("modifiers", []) or not hanged.all(func(h): return h in knowledge.get("good", []))


## Each night to weigh both ways, the latest first: [{night, hanged}]. A night nobody told of either way isn't one.
static func to_weigh(view: Dictionary, cards: Array) -> Array:
	var maybe: Dictionary = nights(view)
	var out: Array = []
	for night in maybe:
		if cards.any(func(c): return int(c.get("night", -1)) == night and watched(c)):
			out.append({"night": night, "hanged": maybe[night]})
	out.sort_custom(func(a, b): return a.night > b.night)
	return out


## At most this many nights can have been dark in one world: a Minion hanged each time, and a Marked soul.
static func most(view: Dictionary) -> int:
	return maxi(0, int(view.get("evil_count", 1)) - 1) + int("marked" in view.get("world_options", {}).get("modifiers", []))
