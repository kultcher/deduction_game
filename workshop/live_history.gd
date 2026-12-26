## Public event-time bookkeeping only. Never inspect referee roles or death causes.
extends RefCounted
const C = preload("res://sim/content.gd")

static func from_events(events: Array) -> Dictionary:
	var result = {"executions": {}, "deaths": {}, "death_ticks": {}, "events": events.duplicate(true)}
	for event in events:
		var day: int = event.get("at", {}).get("day", -1)
		if day < 0:
			continue
		if event.kind == "execution":
			result.executions[str(day)] = event.subjects.duplicate()
		for person in event.get("subjects", []):
			if event.kind in ["execution", "demon_death"] or (event.kind == "martyr" and person == event.get("by", "")):
				# A Demon victim was alive for that night's readings and movement.
				var before_night: int = day + 1 if event.kind == "demon_death" else day
				result.deaths[person] = mini(result.deaths.get(person, before_night), before_night)
				var tick: int = day * 4 + (3 if event.kind == "demon_death" else 2)
				result.death_ticks[person] = mini(result.death_ticks.get(person, tick), tick)
	return result

static func alive_at_night(view: Dictionary, person: String, night: int) -> bool:
	return night < view.get("timeline", {}).get("deaths", {}).get(person, 2147483647)

static func executed(view: Dictionary, person: String, night: int) -> bool:
	return person in view.get("timeline", {}).get("executions", {}).get(str(night), [])

## The tick (day * 4 + evening) of a hanging of `person` at a meeting while `witness` was
## still alive at it, or -1. Public executions and deaths only.
static func hanged_while_alive_tick(view: Dictionary, person: String, witness: String) -> int:
	if person == "" or witness == "" or person == witness:
		return -1
	var executions: Dictionary = view.get("timeline", {}).get("executions", {})
	var witness_death: int = int(view.get("timeline", {}).get("death_ticks", {}).get(witness, 2147483647))
	for day_key in executions:
		var hang_tick: int = int(day_key) * 4 + 2
		if person in executions[day_key] and witness_death > hang_tick:
			return hang_tick
	return -1

static func died_before_morning(view: Dictionary, person: String, morning_day: int) -> bool:
	var dt: int = int(view.get("timeline", {}).get("death_ticks", {}).get(person, 2147483647))
	return dt < 2147483647 and int(dt / 4) + 1 == morning_day

static func observer_alive(view: Dictionary, person: String, stamp: Dictionary) -> bool:
	var tick: int = int(stamp.get("day", -1)) * 4 + {"morning": 0, "afternoon": 1, "evening": 2, "night": 3}.get(stamp.get("phase"), 3)
	return tick <= view.get("timeline", {}).get("death_ticks", {}).get(person, 2147483647)

## When a reading was learned: its own time, or for a day gift learned at night (the Augur; role_def.gd
## learns_at_night) that night. So one hanged or turned that evening never learned it, and that night's
## poison or an omen from that evening's hanging breaks it (Michael, Dec 23).
static func learned_at(card: Dictionary) -> Dictionary:
	var at = card.get("observed_at", {})
	var rdef = C.role_def(str(card.get("role", ""))) if str(card.get("kind", "report")) == "report" else null
	if rdef != null and rdef.learns_at_night and at is Dictionary:
		return {"day": int(at.get("day", -1)), "phase": "night"}
	return at if at is Dictionary else {}

## The night whose poison breaks a reading of `day`: that night for one learned at night, or the night
## before, whose poison still holds by day.
static func poison_night(card: Dictionary, day: int) -> int:
	return day if str(learned_at(card).get("phase", "")) == "night" else day - 1

## One publicly activated Revenant curse. Eligibility is public voting/alive history,
## never the referee's chosen victim or the current (possibly later) alive roster.
static func chronology(events: Array, people: Array, now: Dictionary) -> Dictionary:
	var curses: Array = events.filter(func(e): return e.kind == "curse")
	if curses.is_empty():
		return {"value": {}, "issues": []}
	var unique = {}
	for event in curses:
		unique[str([event.at, event.get("by", ""), event.subjects])] = event
	if unique.size() != 1:
		return {"value": {}, "issues": ["Multiple curse boundaries need a separate history adapter."]}
	var event: Dictionary = unique.values()[0]
	var executed: String = event.get("by", "")
	var time = preload("res://workshop/chronology.gd")
	var start: int = time.tick(event.at)
	var ids: Array = people.map(func(p): return p.id)
	var votes: Array = events.filter(func(e): return e.kind == "vote" and e.at.day == event.at.day and e.get("data", {}).get("nominee") == executed and e.data.get("outcome") == "on_block")
	if executed not in ids or event.at.day < 1 or event.at.phase != "evening" or votes.is_empty() or not events.any(func(e): return e.kind == "execution" and e.at.day == event.at.day and executed in e.subjects):
		return {"value": {}, "issues": ["Curse history needs its public execution, dated activation and successful execution vote."]}
	var timeline = from_events(events)
	var alive: Array = ids.filter(func(id): return timeline.death_ticks.get(id, 2147483647) > start)
	var yes: Array = votes[-1].data.get("yes", []).filter(func(id): return id in alive and id != executed)
	if yes.is_empty():
		return {"value": {}, "issues": ["The public curse vote has no eligible living turnee."]}
	var finish = 2147483647
	for lifted in events.filter(func(e): return e.kind == "curse_lifted"):
		if lifted.at.get("phase", "unknown") == "unknown":
			return {"value": {}, "issues": ["Curse restoration needs its public observation time."]}
		if time.tick(lifted.at) >= start:
			finish = mini(finish, time.tick(lifted.at))
	var epochs = {"Original alignment": 0, "Current alignment": time.tick(now), "before curse": start - 1, "during curse": start}
	if finish < 2147483647:
		epochs["after restoration"] = finish
	return {"value": {"epochs": epochs, "curse": {"executed": executed, "yes_voters": yes, "alive": alive, "from": start, "until": finish}}, "issues": []}
