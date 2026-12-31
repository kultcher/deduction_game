extends SceneTree
## Telling the town, unprompted, of a night it saw someone it has since hanged, a person says so first ("I know they're already hanged, but…"), and only
## of them (playtest 90566; the words approved by Michael, Dec 31). It comes right before that sighting, apart from any others told with it.
## The deal is a real one, found by set-up alone: on day 3 somebody good holds untold sightings of two people at night. Who was hanged, and when, is
## placed, since that is what's under test, and so is how talkative the witness is.

const C = preload("res://sim/content.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const Dialogue = preload("res://sim/dialogue.gd")

var checks: int = 0
var fails: int = 0


func _check(ok: bool, what: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1


## Everyone `n` could tell the town it saw at night and hasn't, in order; `before`: seen only before that day.
func _untold(w, n, before: int = 99) -> Array:
	var who: Array = []
	for b in n.beliefs:
		if str(b.get("kind", "")) == "saw" and int(b.get("phase", -1)) == C.NIGHT and int(b.get("day", -1)) >= 0 and int(b.day) < mini(w.day, before) and w.by_id.has(str(b.get("who", ""))) \
				and w.by_id[b.who].alive and not str(b.who) in who and not n.told_to.has(MindMeeting._town_sighting_key(n, b)) and MindMeeting._public_sighting_allowed(w, n, b):
			who.append(str(b.who))
	return who


func _init() -> void:
	var f: Dictionary = FixtureSeeds.search(3, func(g):
		for n in g.w.living_good():
			# One seen before yesterday's hanging, and not since; and somebody else.
			var all: Array = _untold(g.w, n)
			var since: Array = n.beliefs.filter(func(b): return str(b.get("kind", "")) == "saw" and int(b.get("phase", -1)) == C.NIGHT and int(b.get("day", -1)) >= g.w.day - 1).map(func(b): return str(b.get("who", "")))
			var old: Array = _untold(g.w, n, g.w.day - 1).filter(func(id): return not id in since)
			if all.size() >= 2 and not old.is_empty() and not n.silenced:
				return {"n": n, "who": [old[0]] + all.filter(func(id): return id != old[0])}
		return {}, 10, FixtureSeeds.SEEDS_FROM, 40)
	_check(not f.is_empty(), "a deal where somebody good keeps back night sightings of two people")
	if not f.is_empty():
		_run(f.g.w, f.n, f.who)
	print("test_hanged_sighting_lead: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _run(w, n, who: Array) -> void:
	var gone = w.by_id[who[0]]
	var other = w.by_id[who[1]]
	n.traits["discretion"] = 0.0
	n.traits["confidence"] = 1.0
	var kept: Dictionary = n.told_to.duplicate(true)
	var tell := func(cause: String, day: int) -> Array:
		gone.alive = cause == ""
		gone.death_cause = cause
		gone.death_day = day
		n.told_to = kept.duplicate(true)
		var lines: Array = []
		MindMeeting._volunteer_night_sightings(w, n, lines, [], 5.0)
		return lines.map(func(l): return str(l.text))
	var lead: String = Dialogue.voice_line(n.id, "sighting_hanged_lead", "", {"subject": gone.name})
	_check(lead != "", "%s has words of its own for it" % n.id)
	var led := func(lines: Array) -> Array: return lines.filter(func(t): return lead in t)
	var said: Array = tell.call("executed", w.day - 1)
	_check(led.call(said).size() == 1, "%s, hanged yesterday, gets a lead: %s" % [gone.id, str(said)])
	if led.call(said).size() == 1:
		var line: String = led.call(said)[0]
		_check(line.trim_prefix(lead).contains(gone.name) or line.length() > lead.length() + 10, "with the sighting right after it")
		_check(not other.name in line, "and nobody else's in the same breath")
	_check(said.any(func(t): return other.name in t and not lead in t), "%s, living, is told of as ever" % other.id)
	_check(led.call(tell.call("", -1)).is_empty(), "nobody hanged, no lead")
	_check(led.call(tell.call("demon", w.day - 1)).is_empty(), "nor for someone the Demon killed")
	_check(led.call(tell.call("executed", w.day)).is_empty(), "nor for someone hanged today")
