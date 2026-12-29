## Answering a pair reading proven false (BACKLOG Priority 4; Michael, Dec 11-12; Herald's lines):
## a reading told the town that one of two is evil, when the other has since died to the Demon or
## been proven innocent, is answered by the one left at its next turn. A pair only; evil answers
## as its good self would, never a teammate's reading; once per reading; nothing on the case board.
##   godot --headless --path . --script res://tools/test_pair_reading_rebuttal.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var found: Dictionary = Seeds.search(2, func(g): return {"ok": true} if g.w.living_good().size() >= 5 else {}, 10)
	check(not found.is_empty(), "a day-2 town with five good souls")
	if found.is_empty():
		print("Pair reading rebuttal: %d checks, %d failures" % [checks, fails])
		quit(1)
		return
	var w = found.g.w
	var goods: Array = w.living_good()
	var t = goods[0]
	var l = goods[1]
	var p = goods[2]
	var q = goods[3]
	var plog_was: Array = w.public_log.duplicate(true)
	w.public_log = w.public_log.filter(func(e): return str(e.get("kind", "")) != "reading")   # injected: the town's own readings may name these people too
	w.public_event("reading", [l.id, p.id], t.id, {"reading": {"role": "seer", "src": t.id, "made": 1, "against": [l.id, p.id]}})
	var st: Dictionary = {}
	MindMeeting._queue_pair_rebuttals(w, st)
	check(not st.get("rebut", {}).has(l.id), "with no proof against the other, nothing to answer")
	p.alive = false
	w.public_event("demon_death", [p.id], "town")
	MindMeeting._queue_pair_rebuttals(w, st)
	var mine: Array = st.get("rebut", {}).get(l.id, [])
	check(mine.size() == 1 and str(mine[0].proof) == "demon_death" and str(mine[0].liar) == t.id and str(mine[0].other) == p.id, "the other died to the Demon: the one left will answer")
	MindMeeting._queue_pair_rebuttals(w, st)
	check(st.rebut[l.id].size() == 1, "queued once")
	var lines: Array = []
	MindMeeting._rebut_pair_reading(w, l, mine[0], lines)
	check(lines.size() == 1 and t.name in str(lines[0].get("statement", "")) and p.name in str(lines[0].get("statement", "")), "it answers before the town (%s)" % (str(lines[0].get("statement", "")) if not lines.is_empty() else ""))
	var st2: Dictionary = {}
	MindMeeting._queue_pair_rebuttals(w, st2)
	check(not st2.get("rebut", {}).has(l.id), "once, at later meetings too")
	# The same reader naming the same pair again: still one answer (playtest 58715, note 3: Isolde
	# answered each of Merrin's three identical pairs).
	w.public_event("reading", [l.id, p.id], t.id, {"reading": {"role": "seer", "src": t.id, "made": 2, "against": [l.id, p.id]}})
	var st_again: Dictionary = {}
	MindMeeting._queue_pair_rebuttals(w, st_again)
	check(not st_again.get("rebut", {}).has(l.id), "a second reading of the same pair draws no second answer")
	# Proven innocent: a stopped attack announced.
	w.public_event("reading", [q.id, goods[4].id], t.id, {"reading": {"role": "seer", "src": t.id, "made": 2, "against": [q.id, goods[4].id]}})
	w.public_event("ward_announced", [goods[4].id], goods[4].id)
	var st3: Dictionary = {}
	MindMeeting._queue_pair_rebuttals(w, st3)
	var qs: Array = st3.get("rebut", {}).get(q.id, [])
	check(qs.size() == 1 and str(qs[0].proof) == "cleared", "the other proven innocent: answered too")
	# A group of three gets no automatic denial.
	var g3 = w.living_good().filter(func(x): return x != t and x != l)
	w.public_event("reading", [g3[0].id, g3[1].id, p.id], t.id, {"reading": {"role": "dowser", "src": t.id, "made": 3, "against": [g3[0].id, g3[1].id, p.id]}})
	var st4: Dictionary = {}
	MindMeeting._queue_pair_rebuttals(w, st4)
	check(not st4.get("rebut", {}).has(g3[0].id) or st4.rebut[g3[0].id].all(func(r): return str(r.other) != p.id), "a group of three: no automatic denial")
	# Evil never answers a teammate's reading.
	var evils: Array = w.evil_team().filter(func(m): return m.alive)
	if evils.size() >= 2:
		w.public_event("reading", [evils[0].id, p.id], evils[1].id, {"reading": {"role": "seer", "src": evils[1].id, "made": 4, "against": [evils[0].id, p.id]}})
		var st5: Dictionary = {}
		MindMeeting._queue_pair_rebuttals(w, st5)
		check(not st5.get("rebut", {}).has(evils[0].id), "evil doesn't answer a teammate's reading")
	if not evils.is_empty():
		w.public_event("reading", [evils[0].id, p.id], q.id, {"reading": {"role": "seer", "src": q.id, "made": 5, "against": [evils[0].id, p.id]}})
		var st6: Dictionary = {}
		MindMeeting._queue_pair_rebuttals(w, st6)
		check(st6.get("rebut", {}).has(evils[0].id), "but answers a good soul's, as its good self would")
	# Only a reading that calls one of them evil: not a "no", and not a Night Watch's list of who
	# passed by (Codex on #986).
	var s1: Array = w.living_good().filter(func(x): return x != t)
	w.public_event("reading", [s1[0].id, p.id], t.id, {"reading": {"role": "seer", "src": t.id, "made": 6, "against": []}})
	w.public_event("reading", [s1[1].id, p.id], t.id, {"reading": {"role": "nightwatch", "src": t.id, "made": 7, "against": [s1[1].id, p.id]}})
	var st7: Dictionary = {}
	MindMeeting._queue_pair_rebuttals(w, st7)
	var none_wrong: bool = true
	for id in st7.get("rebut", {}):
		for r in st7.rebut[id]:
			none_wrong = none_wrong and not (str(r.key).ends_with(":6") or str(r.key).ends_with(":7"))
	check(none_wrong, "a reading saying neither is evil, or a Night Watch's list of passers-by: no answer")
	p.alive = true
	w.public_log = plog_was
	print("Pair reading rebuttal: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
