extends SceneTree
## Up for hanging, someone answers only a sighting its accuser has told them of, matched by the night and the place, not just by whom it names (Michael,
## Dec 27; found on #1570: Edda had told one sighting of Jory, and Jory answered another that Edda had kept back). It counts when it was told before
## the town, told to them in private, or put to them by the player, for good people as for evil.
## The deals are real ones, found by set-up alone: an accuser at its day-3 meeting who holds a sighting of someone at night and has told nobody. The telling
## is injected, since each way of telling is what's under test.

const C = preload("res://sim/content.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const MindDefence = preload("res://sim/mind_defence.gd")
const MindNomination = preload("res://sim/mind_nomination.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const CaughtOut = preload("res://sim/caught_out.gd")

var checks: int = 0
var fails: int = 0


func _check(ok: bool, what: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1


func _init() -> void:
	for evil in [false, true]:
		var f: Dictionary = FixtureSeeds.search(3, func(g):
			var w = g.w
			for d in w.living().filter(func(x): return x.is_evil() == evil):
				for a in w.living_good():
					if a == d:
						continue
					for it in MindNomination.case_against(w, a, d.id, 6):
						var p: PackedStringArray = str(it.eid).split(":")
						if it.get("own_sighting", false) and not it.get("own_sighting_disclosed", false) and not it.get("cards", []).is_empty() and int(p[3]) >= 1 \
								and not (d.shadow if evil and d.shadow != null else d).ledger.has("heard:" + str(it.cards[0])):
							return {"a": a, "d": d, "it": it}
			return {}, 10, FixtureSeeds.SEEDS_FROM, 40)
		var who: String = "evil" if evil else "good"
		_check(not f.is_empty(), "%s: a deal with someone whose accuser keeps back a sighting of them" % who)
		if not f.is_empty():
			_run(f.g.w, f.a, f.d, f.it, who)
	print("test_told_sightings: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## A card for a sighting of `d` by `a`.
func _seen(a, d, night: int, block: String, phase: int = C.NIGHT) -> Dictionary:
	return {"kind": "sighting", "source": a.id, "subject": [d.id], "block": block, "day": night, "phase": phase, "text": "Seen out."}


func _run(w, a, d, it: Dictionary, who: String) -> void:
	var p: PackedStringArray = str(it.eid).split(":")
	var night: int = int(p[3])
	var answers := func(facts: Array) -> bool: return MindDefence._disclosed_items_against(w, d, a, facts).any(func(x): return str(x.eid) == str(it.eid))
	var tag: String = "%s: %s of %s, night %d on the %s" % [who, a.id, d.id, night, p[4]]
	_check(not answers.call([]), "%s: nothing told, nothing to answer" % tag)
	_check(not answers.call([_seen(a, d, night - 1, p[4])]), "%s: having told another night's, this one's still kept back" % tag)
	var elsewhere: String = C.BLOCKS.keys().filter(func(b): return b != p[4])[0]
	_check(not answers.call([_seen(a, d, night, elsewhere)]), "%s: nor by one of that night somewhere else" % tag)
	_check(not answers.call([_seen(a, d, night, p[4], 1)]), "%s: nor by one by day" % tag)
	_check(answers.call([_seen(a, d, night, p[4])]), "%s: told just now, it's answered" % tag)
	# Put to them by the player, on its own or in a case; not when the witness is unnamed.
	d.dialogue_memory.erase("sightings_shown")
	CaughtOut.note_shown(w, d, _seen(a, d, night, p[4]).merged({"anonymous": true}))
	_check(not answers.call([]), "%s: shown it without a name, they can't know who saw" % tag)
	CaughtOut.note_shown(w, d, _seen(a, d, night, p[4]))
	_check(answers.call([]), "%s: shown it by the player, it's answered" % tag)
	d.dialogue_memory.erase("sightings_shown")
	CaughtOut.note_shown(w, d, {"kind": "deduction", "conclusion": {"type": "evil", "a": d.id}, "support_cards": [_seen(a, d, night, p[4])]})
	_check(answers.call([]), "%s: so it is, shown in a case" % tag)
	d.dialogue_memory.erase("sightings_shown")
	# Told to them alone.
	var mind = d.shadow if d.is_evil() and d.shadow != null else d
	var key: String = "heard:" + str(it.cards[0])
	mind.ledger[key] = {"meta": {}}
	_check(answers.call([]), "%s: told it in private, it's answered" % tag)
	mind.ledger.erase(key)
	# Told the town at an earlier meeting.
	for b in a.beliefs:
		if str(b.get("kind", "")) == "saw" and str(b.get("who", "")) == d.id and int(b.get("day", -1)) == night and int(b.get("phase", -1)) == C.NIGHT:
			a.told_to[MindMeeting._town_sighting_key(a, b)] = true
	_check(answers.call([]), "%s: told the town before now, it's answered" % tag)
