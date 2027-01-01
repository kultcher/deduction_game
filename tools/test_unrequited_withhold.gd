## Under the spell, a good Unrequited holds back its sightings of the beloved and anything else
## that tells against them (Michael, Nov 29): at the meeting, in private gossip, answering the
## Demonologist, and overheard at the tavern. Its readings were already held (#627). Votes stay
## with suspicion and trust. Once the spell breaks, it shares as anyone does.
##   godot --headless --path . --script res://tools/test_unrequited_withhold.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const Burdens = preload("res://sim/burdens.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const MindAnswers = preload("res://sim/mind_answers.gd")
const Social = preload("res://sim/social.gd")
const SocialSeed = preload("res://sim/social_seed.gd")
const SocialApproaches = preload("res://sim/social_approaches.gd")
const MindCallOn = preload("res://sim/mind_call_on.gd")
const MindDialogue = preload("res://sim/mind_dialogue.gd")
const RecentSightings = preload("res://game/recent_sightings.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

## A deal with a good Unrequited `o` loving `b`, who saw `b` out on its own block on the first
## night, and saw `x` out there too.
func _setup(sd: int, broken: bool) -> Dictionary:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(sd, 10)
	var w = g.w
	w.day = 2
	var goods: Array = w.living_good()
	var o = goods[0]
	var b = goods[1]
	var x = goods[2]
	for m in w.npcs:
		m.secret_mod = "" if m.secret_mod in ["marked", "unrequited", "ill_omened"] else m.secret_mod
		m.secret = {}
		m.silenced = false
	o.secret_mod = "unrequited"
	o.beloved = b.id
	o.burden_self_known = true
	Burdens.setup_unrequited(w)
	if broken:
		o.dialogue_memory["unrequited_spell_broken"] = true
	o.history[w.time_key(1, C.NIGHT)] = "home:" + o.home_block
	o.beliefs = o.beliefs.filter(func(e): return not (e.get("kind", "") == "saw" and int(e.get("phase", -1)) == C.NIGHT))
	for who in [b, x]:
		o.beliefs.append({"kind": "saw", "who": who.id, "block": o.home_block, "day": 1, "phase": C.NIGHT, "how": "window"})
	w.open_meeting()
	return {"w": w, "o": o, "b": b, "x": x}

func _sight(w, o, who) -> Dictionary:
	for e in o.beliefs:
		if e.get("kind", "") == "saw" and str(e.get("who", "")) == who.id and int(e.get("phase", -1)) == C.NIGHT:
			return e
	return {}

func _init() -> void:
	# The town: the public sighting gate.
	var s: Dictionary = _setup(54875, false)
	_check(not MindMeeting._public_sighting_allowed(s.w, s.o, _sight(s.w, s.o, s.b)), "under the spell, it won't tell the town it saw its beloved out")
	_check(MindMeeting._public_sighting_allowed(s.w, s.o, _sight(s.w, s.o, s.x)), "it still tells the town of others it saw")
	var s2: Dictionary = _setup(54875, true)
	_check(MindMeeting._public_sighting_allowed(s2.w, s2.o, _sight(s2.w, s2.o, s2.b)), "once the spell is broken, it would tell of the beloved too")
	# Its own trial: it may tell it all.
	var s3: Dictionary = _setup(54875, false)
	s3.w.meeting["pending"] = {"nominee": s3.o.id}
	_check(MindMeeting._public_sighting_allowed(s3.w, s3.o, _sight(s3.w, s3.o, s3.b)), "on its own trial, the shield lifts, as with its readings")

	# Private gossip: across many draws, never a sighting of the beloved, nor suspicion of them.
	var told_beloved := 0
	var told_other := 0
	var broken_beloved := 0
	for sd in range(54800, 54830):
		for broken in [false, true]:
			var t: Dictionary = _setup(sd, broken)
			var l = t.w.living().filter(func(m): return m != t.o and m != t.b and m != t.x)[0]
			t.o.suspicion[t.b.id] = 0.8
			t.o.traits.discretion = 0.0
			for i in range(12):
				var item = Social._pick_item(t.w, t.o, l)
				if item == null:
					continue
				var about: String = str(item.get("about", ""))
				if about == t.b.id and str(item.get("kind", "")) in ["sighting", "opinion", "unease", "day_sighting"]:
					if broken:
						broken_beloved += 1
					else:
						told_beloved += 1
				elif about == t.x.id and str(item.get("kind", "")) == "sighting" and not broken:
					told_other += 1
	print("private gossip: against the beloved %d under the spell, %d once broken; sightings of others %d" % [told_beloved, broken_beloved, told_other])
	_check(told_beloved == 0, "in private, under the spell, nothing against the beloved")
	_check(told_other > 0 and broken_beloved > 0, "it still gossips of others, and of the beloved once the spell breaks")

	# A relayed reading: a strong implication (a pair) is held; a weak one (one evil among four)
	# still circulates (Codex on #654; docs/design/burdens.md §13).
	var s6: Dictionary = _setup(54875, false)
	var four: Array = s6.w.living().filter(func(m): return m != s6.o and m != s6.b).slice(0, 3).map(func(m): return m.id)
	four.append(s6.b.id)
	var weak: Dictionary = {"kind": "reading", "relay": true, "from": s6.x.id, "entry": {"role": "dowser", "day": 1, "data": {"group": four, "yes": true, "block": "market"}}}
	var strong: Dictionary = {"kind": "reading", "relay": true, "from": s6.x.id, "entry": {"role": "seer", "day": 1, "data": {"pair": [s6.b.id, s6.x.id], "yes": true}}}
	_check(not Burdens.gossip_against_beloved(s6.w, s6.o, weak) and Burdens.gossip_against_beloved(s6.w, s6.o, strong), "a relayed reading naming the beloved among four still circulates; one naming them in a pair is held")

	# A seeded reading against the beloved isn't passed on under the spell (Codex on #654).
	var passed := 0
	var passed_broken := 0
	for sd in range(54800, 54830):
		for broken in [false, true]:
			var t: Dictionary = _setup(sd, broken)
			t.o.hearsay.append({"kind": "reading", "seed": true, "from": t.x.id, "key": "reading:1:seer:%s" % t.x.id, "about": "", "entry": {"role": "seer", "day": 1, "data": {"pair": [t.b.id, t.x.id], "yes": true}, "text": "test reading"}})
			var mine: String = "reading:1:seer:%s" % t.x.id
			for m in t.w.living().filter(func(q): return q != t.o and q != t.x and q != t.b):
				SocialSeed.maybe_pass_seed(t.w, t.o, m)
				if m.hearsay.any(func(h): return str(h.get("key", "")).ends_with(mine)):
					if broken:
						passed_broken += 1
					else:
						passed += 1
	print("seeded reading against the beloved passed on: %d under the spell, %d once broken" % [passed, passed_broken])
	_check(passed == 0 and passed_broken > 0, "a seeded reading against the beloved isn't passed on under the spell; once broken, it is")

	# The newest day sighting is of the beloved: an older one of someone else still comes up
	# (Codex on #654).
	var older_told := 0
	for sd in range(54800, 54830):
		var t: Dictionary = _setup(sd, false)
		t.o.beliefs = t.o.beliefs.filter(func(e): return not (e.get("kind", "") == "saw" and int(e.get("phase", -1)) == C.NIGHT))
		t.o.traits.discretion = 0.0
		var l = t.w.living().filter(func(m): return m != t.o and m != t.b and m != t.x)[0]
		t.o.beliefs.append({"kind": "saw", "who": t.x.id, "day": t.w.day, "phase": 0, "loc": "tavern", "block": t.x.home_block, "with": ""})
		t.o.beliefs.append({"kind": "saw", "who": t.b.id, "day": t.w.day, "phase": 1, "loc": "tavern", "block": t.x.home_block, "with": ""})
		for i in range(12):
			var item = Social._pick_item(t.w, t.o, l)
			if item != null and str(item.get("kind", "")) == "day_sighting" and str(item.get("about", "")) == t.x.id:
				older_told += 1
				break
	_check(older_told > 0, "behind a held day sighting of the beloved, an older one of someone else still comes up (%d of 30)" % older_told)

	# A held night sighting of the beloved doesn't block day gossip of others, and its next suspect
	# stands in for the beloved (Codex on #654).
	var day_after := 0
	var next_op := 0
	for sd in range(54800, 54830):
		var t: Dictionary = _setup(sd, false)
		t.o.beliefs = t.o.beliefs.filter(func(e): return not (e.get("kind", "") == "saw" and int(e.get("phase", -1)) == C.NIGHT))
		t.o.beliefs.append({"kind": "saw", "who": t.b.id, "block": t.o.home_block, "day": t.w.day - 1, "phase": C.NIGHT, "how": "window"})
		t.o.beliefs.append({"kind": "saw", "who": t.x.id, "day": t.w.day, "phase": 0, "loc": "tavern", "block": t.x.home_block, "with": ""})
		t.o.traits.discretion = 0.0
		t.o.suspicion[t.b.id] = 0.95
		t.o.suspicion[t.x.id] = 0.8
		var l = t.w.living().filter(func(m): return m != t.o and m != t.b and m != t.x)[0]
		var saw_day := false
		var saw_op := false
		for i in range(16):
			var item = Social._pick_item(t.w, t.o, l)
			if item == null:
				continue
			saw_day = saw_day or (str(item.get("kind", "")) == "day_sighting" and str(item.get("about", "")) == t.x.id)
			saw_op = saw_op or (str(item.get("kind", "")) == "opinion" and str(item.get("about", "")) == t.x.id)
		day_after += int(saw_day)
		next_op += int(saw_op)
	_check(day_after > 0 and next_op > 0, "a held night sighting of the beloved doesn't block day gossip, and the next suspect stands in (day %d, opinion %d of 30)" % [day_after, next_op])

	# Busybody gossip to the Demonologist: a sighting of the beloved it heard isn't passed on
	# (Codex on #654).
	var gossip_beloved := [0, 0]
	for broken in [false, true]:
		var t: Dictionary = _setup(54875, broken)
		t.o.hearsay = [{"kind": "sighting", "about": t.b.id, "from": t.x.id, "block": t.b.home_block, "day": 1, "key": "sighting:%s:1" % t.b.id}]
		var g: Dictionary = SocialApproaches.gossip_item(t.w, t.o)
		for f in g.get("facts", []):
			if t.b.id in f.get("subject", []):
				gossip_beloved[int(broken)] += 1
	_check(gossip_beloved[0] == 0 and gossip_beloved[1] > 0, "it doesn't pass the Demonologist a sighting of the beloved it heard, until the spell breaks (%s)" % str(gossip_beloved))

	# Asked whom it saw today: not the beloved, nor them as someone's companion (Codex on #654).
	var today_beloved := [0, 0]
	for broken in [false, true]:
		var t: Dictionary = _setup(54875, broken)
		t.w.phase = C.EVENING
		var loc: String = str(t.x.work) if "work" in t.x and str(t.x.work) != "" else ""
		t.o.beliefs.append({"kind": "saw", "who": t.b.id, "day": t.w.day, "phase": 0, "loc": loc, "block": t.x.home_block, "with": ""})
		t.o.beliefs.append({"kind": "saw", "who": t.x.id, "day": t.w.day, "phase": 1, "loc": loc, "block": t.x.home_block, "with": t.b.id})
		var r: Dictionary = MindAnswers.answer_today(t.w, t.o, "")
		for f in r.get("facts", []):
			if t.b.id in f.get("subject", []):
				today_beloved[int(broken)] += 1
	_check(today_beloved[0] == 0 and today_beloved[1] > 0, "asked whom it saw today, it leaves the beloved out, alone or with company, until the spell breaks (%s)" % str(today_beloved))

	# A dead reader's private reading against the beloved isn't told to the town (the late
	# relay, Codex on #654), nor offered for a Call on.
	var late := [0, 0]
	for sd in range(54800, 54830):
		for broken in [false, true]:
			var t: Dictionary = _setup(sd, broken)
			var dead = t.x
			dead.alive = false
			var e: Dictionary = {"role": "seer", "day": 1, "data": {"pair": [t.b.id, t.o.id], "yes": true}, "text": "I sensed evil between them", "shared": false}
			t.o.known_claims[dead.id] = {"role": "seer", "readings": [e], "via": dead.id}
			t.o.npc_trust[dead.id] = 1.0
			t.o.traits["privacy"] = 0.0
			var ls: Array = []
			var fs: Array = []
			MindMeeting._late_relay(t.w, t.o, ls, fs)
			late[int(broken)] += fs.size()
	print("late relay of a reading against the beloved: %d under the spell, %d once broken (30 deals)" % late)
	_check(late[0] == 0 and late[1] > 0, "a dead reader's reading against the beloved isn't told to the town under the spell; once broken, it can be")

	# Called on with only that reading left to tell, it refuses: holding back isn't "nothing"
	# (Codex on #654).
	var outcomes: Array = []
	for sd in range(54800, 54810):
		var t: Dictionary = _setup(sd, false)
		t.o.info_log = []
		t.o.beliefs = t.o.beliefs.filter(func(e): return not (e.get("kind", "") == "saw" and int(e.get("phase", -1)) == C.NIGHT))
		t.x.alive = false
		t.o.known_claims[t.x.id] = {"role": "seer", "readings": [{"role": "seer", "day": 1, "data": {"pair": [t.b.id, t.o.id], "yes": true}, "text": "I sensed evil between them", "shared": false}], "via": t.x.id}
		var r: Dictionary = MindCallOn.respond(t.w, t.o, "player")
		outcomes.append(str(r.get("outcome", "")))
	_check(not ("nothing" in outcomes) and not ("shared" in outcomes), "called on with only a reading against the beloved left, it holds back rather than saying it has nothing (%s)" % str(outcomes))

	# A sighting of the beloved it couldn't tell anyway (seen on a secret walk it hasn't owned)
	# isn't counted as held back (Codex on #654); one it could tell is.
	var sv: Dictionary = _setup(54875, false)
	var sb: Dictionary = {"kind": "saw", "who": sv.b.id, "block": sv.o.home_block, "day": 1, "phase": C.NIGHT, "how": "street"}
	sv.o.history[sv.w.time_key(1, C.NIGHT)] = "night:" + sv.o.home_block
	sv.o.secret_known = false
	sv.o.claim_public = false
	sv.o.max_tier = 0
	sv.o.beliefs = sv.o.beliefs.filter(func(e): return not (e.get("kind", "") == "saw" and int(e.get("phase", -1)) == C.NIGHT))
	sv.o.beliefs.append(sb)
	var counted_blocked: bool = MindCallOn._untold_sightings(sv.w, sv.o).has(sb)
	var sw: Dictionary = _setup(54875, false)
	var counted_window: bool = MindCallOn._untold_sightings(sw.w, sw.o).has(_sight(sw.w, sw.o, sw.b))
	_check(not counted_blocked and counted_window, "a held sighting of the beloved counts for a Call on only if it could otherwise be told (secret walk: %s, window: %s)" % [counted_blocked, counted_window])

	# Asked its opinion of someone, it doesn't mention their meeting with the beloved (Codex on #654).
	# `after`: the meeting came after the player's choice, so it's one the player didn't see; any other is
	# left out whatever the spell (Michael, Dec 21; #1191).
	var op := [0, 0]
	for broken in [false, true]:
		var t: Dictionary = _setup(54875, broken)
		var loc: String = str(t.x.work) if "work" in t.x and str(t.x.work) != "" else ""
		t.o.beliefs.append({"kind": "saw", "who": t.x.id, "day": t.w.day, "phase": 0, "loc": loc if loc != "" else "tavern", "block": t.x.home_block, "with": t.b.id, "after": true})
		var ls: Array = []
		var fs: Array = []
		MindDialogue._meeting_note(t.w, t.o, t.x, ls, fs)
		for f in fs:
			if t.b.id in f.get("subject", []):
				op[int(broken)] += 1
	_check(op[0] == 0 and op[1] > 0, "asked about someone, it leaves out their meeting with the beloved, until the spell breaks (%s)" % str(op))

	# Asked its opinion of the beloved it strongly suspects, no word against them; once the spell
	# breaks, it says so (Codex on #654).
	# Over 30 deals, so the "something's off" roll gets its chances (Codex on #654).
	var against := [0, 0]
	var mild_against := 0
	for sd in range(54800, 54830):
		# A mild doubt (the "something's off" band) is held too (Codex on #654).
		var tm: Dictionary = _setup(sd, false)
		tm.o.suspicion[tm.b.id] = 0.38
		tm.o.traits["insight"] = 0.0
		var rm: Dictionary = MindDialogue.answer_opinion(tm.w, tm.o, tm.b)
		var txtm: String = " ".join(rm.get("lines", []).map(func(l): return str(l.get("text", l)) if l is Dictionary else str(l)))
		mild_against += int(rm.get("facts", []).any(func(f): return str(f.get("kind", "")) in ["opinion", "distrust", "accusation"] and tm.b.id in f.get("subject", [])) or "something's off" in txtm)
		for broken in [false, true]:
			var t: Dictionary = _setup(sd, broken)
			t.o.suspicion[t.b.id] = 0.9
			var r: Dictionary = MindDialogue.answer_opinion(t.w, t.o, t.b)
			var txt2: String = " ".join(r.get("lines", []).map(func(l): return str(l.get("text", l)) if l is Dictionary else str(l)))
			against[int(broken)] += int(r.get("facts", []).any(func(f): return str(f.get("kind", "")) in ["opinion", "distrust", "accusation"] and t.b.id in f.get("subject", [])) or "is the one" in txt2 or "doubts" in txt2 or "something's off" in txt2)
	_check(against[0] == 0 and against[1] > 0, "asked its opinion of the beloved it suspects, it says nothing against them, until the spell breaks (%s)" % str(against))
	_check(mild_against == 0, "a mild doubt of the beloved isn't voiced either (%d of 30)" % mild_against)

	# The sightings that follow an opinion: not where it saw the beloved (Codex on #654).
	var follow := [0, 0]
	for broken in [false, true]:
		var t: Dictionary = _setup(54875, broken)
		t.w.phase = C.EVENING
		t.o.traits.discretion = 0.0
		t.o.beliefs.append({"kind": "saw", "who": t.b.id, "day": t.w.day, "phase": 1, "loc": "tavern", "block": t.x.home_block, "with": ""})
		var reply: Dictionary = {"lines": [], "facts": []}
		RecentSightings.append_to(t.w, t.o, t.b, reply, [])
		follow[int(broken)] += reply.facts.filter(func(f): return t.b.id in f.get("subject", [])).size()
	_check(follow[0] == 0 and follow[1] > 0, "the sightings after an opinion leave out the beloved, until the spell breaks (%s)" % str(follow))

	# Answering the Demonologist where they were that night: the beloved is left out.
	var s4: Dictionary = _setup(54875, false)
	var res: Dictionary = MindAnswers.answer_night(s4.w, s4.o, 1)
	var txt: String = " ".join(res.get("lines", []).map(func(l): return str(l.get("text", l)) if l is Dictionary else str(l)))
	var subj: Array = []
	for f in res.get("facts", []):
		subj.append_array(f.get("subject", []))
	_check(not res.is_empty() and not (s4.b.id in subj) and not (s4.b.name in txt), "asked where it was that night, it leaves out seeing its beloved (%s)" % txt)
	var s5: Dictionary = _setup(54875, true)
	var res5: Dictionary = MindAnswers.answer_night(s5.w, s5.o, 1)
	var subj5: Array = []
	for f in res5.get("facts", []):
		subj5.append_array(f.get("subject", []))
	_check(s5.b.id in subj5, "once the spell is broken, it says it saw them")

	print("Unrequited holds back: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
