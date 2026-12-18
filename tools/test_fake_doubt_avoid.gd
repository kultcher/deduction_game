## Evil's fake self-doubt, avoid only (Michael, Dec 18; docs/design/smarter_evil.md): a liar keeps its
## "my gift may have been turned" to itself while a teammate walked to its block on a night it read,
## since the town looks there for a Poisoner (ReadingChallenges.self_doubt_floors). It says it as
## before otherwise. Each silence is logged with its reason.
##   godot --headless --path . --script res://tools/test_fake_doubt_avoid.gd
## The deal is a 10-NPC game at its day-2 meeting with two living evil souls, found with
## FixtureSeeds (setup only). The liar's claim, its made-up reading and the planned doubt are placed
## directly, as Evil._boxed_in_gift_doubt would leave them: the point is the telling rule, not the
## path that boxes a liar in. The teammate's walk is set in its history, as World records a night walk.
extends SceneTree

const C = preload("res://sim/content.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const Evil = preload("res://sim/evil.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var fails = 0
var checks = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var found: Dictionary = FixtureSeeds.search(2, func(g):
		return {"ok": true} if g.w.living().filter(func(x): return x.is_evil()).size() >= 2 else {}, 10)
	_check(not found.is_empty(), "a 10-NPC deal with two living evil souls at its day-2 meeting")
	if found.is_empty():
		_done()
		return
	var w = found["g"].w
	var evil: Array = w.living().filter(func(x): return x.is_evil())
	var liar = evil[0]
	var mate = evil[1]
	var role: String = "seer"
	liar.claim_public = true
	liar.claimed_role = role
	liar.info_log.append({"day": 1, "role": role, "data": {"pair": [], "yes": false}, "text": "a made-up reading", "fake": true, "shared": true})
	var plan := func(): liar.gift_doubt = {"day": w.day, "role": role, "why": "test: boxed in", "first": true}
	# The teammate walked to the liar's block on the night it read.
	plan.call()
	mate.history[w.time_key(1, C.NIGHT)] = "night:" + liar.home_block
	var lines: Array = []
	MindMeeting._say_gift_doubt(w, liar, lines, [])
	_check(lines.is_empty() and not liar.gift_doubt.has("said"), "%s keeps its fake doubt to itself while %s walked to its block that night" % [liar.name, mate.name])
	var logged: bool = w.dlog.entries.slice(-10).any(func(e): return str(e).contains("doubt_held_for_team"))
	_check(logged, "and logs why")
	# The teammate stayed home that night: the liar says it as before (the control).
	mate.history[w.time_key(1, C.NIGHT)] = "home:" + mate.home_block
	plan.call()
	lines = []
	MindMeeting._say_gift_doubt(w, liar, lines, [])
	_check(not lines.is_empty() and liar.gift_doubt.has("said"), "with no teammate on its block, it says its gift may have been turned (%s)" % str(lines.map(func(l): return l.get("statement", ""))))
	_done()

func _done() -> void:
	print("Fake doubt avoid: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
