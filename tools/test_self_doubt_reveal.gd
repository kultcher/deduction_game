## A good reader's "my gift may have been turned" on a reveal that shares nothing new (Michael
## approved, Dec 6: a hidden reader voices it when it reveals). Last words and a Martyr's
## declaration go public without the readings backlog: the doubt is still said, but only when
## the reading it doubts is one the town has already heard. A played game at the day-2 meeting,
## with a good reader that has told the town at least one reading.
##   godot --headless --path . --script res://tools/test_self_doubt_reveal.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const MM = preload("res://sim/mind_meeting.gd")
const C = preload("res://sim/content.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _said_doubt(w, n) -> bool:
	return w.public_log.any(func(e): return str(e.get("kind", "")) == "self_doubt" and n.id in e.get("subjects", []))


func _init() -> void:
	var found: Dictionary = Seeds.search(2, func(g):
		for n in g.w.living_good():
			if C.has_readings(n.role) and n.info_log.size() >= 2 and not n.silenced:
				return {"reader": n.id}
		return {}, 10)
	check(not found.is_empty(), "a played game with a good reader holding two readings")
	if found.is_empty():
		print("Self-doubt on reveal: %d checks, %d failures" % [checks, fails])
		quit(1)
		return
	var w = found.g.w
	var n = w.by_id[found.reader]
	var told: Dictionary = n.info_log[0]
	var untold: Dictionary = n.info_log[1]
	told["shared"] = true
	untold["shared"] = false
	print("seed %d: %s (%s), told night %d, untold night %d" % [int(found.seed), n.id, n.role, int(told.get("day", -1)), int(untold.get("day", -1))])
	# Outed already (as after its first claim), now going public with nothing shared: as last words do.
	n.claim_public = true
	n.claimed_role = n.role

	# Doubting the untold reading: nothing the town heard to doubt, so nothing said.
	n.gift_doubt = {"day": w.day, "role": n.role, "why": "test", "night": int(untold.get("day", -1))}
	var lines: Array = []
	MM._go_public(w, n, lines, [], false, false)
	check(not n.gift_doubt.has("said") and not _said_doubt(w, n), "doubting a reading the town never heard: not said on a reveal that shares nothing")

	# Doubting the reading it told: said, once.
	n.gift_doubt = {"day": w.day, "role": n.role, "why": "test", "night": int(told.get("day", -1))}
	lines = []
	MM._go_public(w, n, lines, [], false, false)
	check(int(n.gift_doubt.get("said", -1)) == w.day and _said_doubt(w, n), "doubting a reading the town heard: said on a reveal that shares nothing")
	check(lines.size() == 1, "one line, the doubt (%d lines)" % lines.size())
	lines = []
	MM._go_public(w, n, lines, [], false, false)
	check(lines.is_empty(), "and only once")

	# Last words go the same way.
	var m = null
	for x in w.living_good():
		if x != n and C.has_readings(x.role) and not x.info_log.is_empty() and not x.silenced:
			m = x
			break
	if m != null:
		m.info_log[0]["shared"] = true
		m.claim_public = true
		m.claimed_role = m.role
		m.gift_doubt = {"day": w.day, "role": m.role, "why": "test", "night": int(m.info_log[0].get("day", -1))}
		var lw: Dictionary = MM.last_words(w, m)
		check(int(m.gift_doubt.get("said", -1)) == w.day, "last words voice the doubt about a told reading (%s)" % str(lw.lines))
	print("Self-doubt on reveal: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
