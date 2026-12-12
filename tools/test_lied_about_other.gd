## Caught lying about someone else (BACKLOG Priority 4; Michael, Dec 11-12): a listener who saw Y
## somewhere else on a night hears Y placed out elsewhere. A full catch with no room for doubt; the
## face-aside roll with a Changeling's stolen face in play; none for a walker (a Lamplighter or
## Sexton). Lantern's SourceDoubt.sighting_false_share gives the split; this suite stands in for it
## (Social.other_share_override). The observer answers at the meeting with Herald's line.
##   godot --headless --path . --script res://tools/test_lied_about_other.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Social = preload("res://sim/social.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1

func _walker(n) -> bool:
	return n.role in ["lamplighter", "sexton"] or n.claimed_role in ["lamplighter", "sexton"]

func _init() -> void:
	var found: Dictionary = Seeds.search(2, func(g):
		var goods: Array = g.w.living_good().filter(func(x): return not _walker(x))
		return {"ok": true} if goods.size() >= 3 else {}, 10)
	check(not found.is_empty(), "a day-2 town with three good souls who walk no route")
	if found.is_empty():
		print("Lied about other: %d checks, %d failures" % [checks, fails])
		quit(1)
		return
	var w = found.g.w
	var goods: Array = w.living_good().filter(func(x): return not _walker(x))
	var l = goods[0]
	var t = goods[1]
	var y = goods[2]
	var blocks: Array = C.BLOCKS.keys()
	var seen_b: String = str(l.home_block)  # a window glimpse is from its own street
	# A block no walk from Y's home could pass on the way to or from the one it was seen on.
	var off_route: Array = blocks.filter(func(b): return str(b) != seen_b and not Social.route_fits(w, y.id, seen_b, str(b)))
	check(not off_route.is_empty(), "a block off any walk of Y's that passes where it was seen")
	var claim_b: String = str(off_route[0]) if not off_route.is_empty() else str(blocks[1])
	l.beliefs.append({"kind": "saw", "who": y.id, "loc": "", "block": seen_b, "day": 1, "phase": C.NIGHT, "how": "window", "detail": "street"})
	var sure: Dictionary = {"honest_share": 0.1, "face_share": 0.0, "walker_share": 0.0, "mistake_share": 0.1, "p_false": 0.9}
	Social.other_share_override = func(_w, _l, _t, _s, _nd, _b, _seen): return sure

	check(Social.other_lie_guilt(w, l, t.id, y.id, 1, seen_b).is_empty(), "the claim fits what it saw (the same block): nothing to catch")
	check(Social.other_lie_guilt(w, l, t.id, y.id, 2, claim_b).is_empty(), "nor on a night it saw nothing of them")
	var before: float = float(l.npc_trust.get(t.id, 0.5))
	var v: Dictionary = Social.caught_lying_about_other(w, l, t.id, y.id, 1, claim_b, true)
	var after: float = float(l.npc_trust.get(t.id, 0.5))
	var want: float = minf(before - Tuning.Social.TRUST_ACCUSED_ME, before * (1.0 - Tuning.Social.TRUST_LIED_ABOUT_ME_SHARE * 0.9))
	check(not v.is_empty() and is_equal_approx(float(v.guilt), 0.9) and str(v.seen_block) == seen_b, "seen elsewhere, no doubt: caught (guilt 0.9)")
	check(is_equal_approx(after, clampf(want, 0.0, 1.0)), "it costs what a lie about itself would (%.3f to %.3f)" % [before, after])
	check(l.dialogue_memory.get("lied_about_other", []).any(func(r): return str(r.liar) == t.id and str(r.subject) == y.id and int(r.night) == 1), "and it remembers it")
	Social.caught_lying_about_other(w, l, t.id, y.id, 1, claim_b, true)
	check(is_equal_approx(float(l.npc_trust.get(t.id, 0.5)), after), "once per teller, subject and night")

	# Both on one walk from Y's home (Codex on #981): no contradiction, no catch.
	var on_route: Array = blocks.filter(func(b): return str(b) != seen_b and Social.route_fits(w, y.id, seen_b, str(b)))
	if not on_route.is_empty():
		check(Social.other_lie_guilt(w, l, t.id, y.id, 1, str(on_route[0])).is_empty(), "a block on the same walk from Y's home: both can be true, no catch")
	# A walker: no catch at all (Michael, Dec 12).
	Social.other_share_override = func(_w, _l, _t, _s, _nd, _b, _seen): return {"honest_share": 0.6, "face_share": 0.0, "walker_share": 0.5, "mistake_share": 0.1}
	check(Social.other_lie_guilt(w, l, t.id, y.id, 1, claim_b).is_empty(), "a Lamplighter or Sexton could be both places: no catch")
	# A real walker the listener doesn't know of: the sim's truth, no catch either (Lantern, #982).
	Social.other_share_override = func(_w, _l, _t, _s, _nd, _b, _seen): return sure
	var role_was: String = y.role
	y.role = "lamplighter"
	check(Social.other_lie_guilt(w, l, t.id, y.id, 1, claim_b).is_empty(), "a real Lamplighter, unclaimed, could be both places too: no catch")
	y.role = role_was
	# A stolen face: the same roll as a lie about itself (LieGuilt.sets_face_aside).
	Social.other_share_override = func(_w, _l, _t, _s, _nd, _b, _seen): return {"honest_share": 0.7, "face_share": 0.6, "walker_share": 0.0, "mistake_share": 0.1}
	var t2 = w.living().filter(func(x): return x != l and x != y and x != t)[0]
	l.traits["confidence"] = 0.0
	check(Social.other_lie_guilt(w, l, t2.id, y.id, 1, claim_b).is_empty(), "a Changeling could have worn their face, and it doesn't set that aside (no confidence): no catch")
	l.traits["confidence"] = 1.0
	var t3 = w.living().filter(func(x): return x != l and x != y and x != t and x != t2)[0]
	l.npc_trust[t3.id] = 0.0
	var vf: Dictionary = Social.other_lie_guilt(w, l, t3.id, y.id, 1, claim_b)
	check(not vf.is_empty() and is_equal_approx(float(vf.guilt), 0.9), "a confident soul that doesn't trust the teller sets the face aside: caught on the rest (%s)" % str(vf))
	# Evil: never about or against a teammate.
	Social.other_share_override = func(_w, _l, _t, _s, _nd, _b, _seen): return sure
	var ev = w.evil_team().filter(func(m): return m.alive)[0]
	ev.beliefs.append({"kind": "saw", "who": y.id, "loc": "", "block": seen_b, "day": 1, "phase": C.NIGHT, "how": "window", "detail": "street"})
	var mate = w.evil_team().filter(func(m): return m.alive and m != ev)
	if not mate.is_empty():
		check(Social.other_lie_guilt(w, ev, mate[0].id, y.id, 1, claim_b).is_empty(), "evil never turns on a teammate for it")
	check(not Social.other_lie_guilt(w, ev, t.id, y.id, 1, claim_b).is_empty(), "but catches a good teller, as its good self would")
	# With no judge to ask (Lantern's entry point not there), nothing is caught.
	Social.other_share_override = null
	var sd = load("res://workshop/source_doubt.gd")
	if not sd.get_script_method_list().any(func(m): return str(m.get("name", "")) == "sighting_false_share"):
		check(Social.other_lie_guilt(w, l, goods[1].id, y.id, 1, claim_b).is_empty(), "without SourceDoubt.sighting_false_share, no catch")

	# The real judge (Lantern's #982), not the stand-in: good asks with its own plan, evil through
	# its cover mind's, never its real one (Codex on #981).
	var LG = load("res://sim/lie_guilt.gd")
	var entry: Dictionary = {"kind": "sighting", "day": 1, "block": claim_b, "who": y.id, "known": {"kind": "seen", "who": y.id, "block": seen_b}}
	var real_good: Dictionary = LG.reading_false(w, l, t.id, entry)
	var real_evil: Dictionary = LG.reading_false(w, ev, t.id, entry)
	var real_cover: Dictionary = LG.reading_false(w, ev.shadow, t.id, entry) if ev.shadow != null else {}
	check(real_good.has("honest_share") and real_good.has("face_share") and real_good.has("walker_share"), "the real judge weighs a good observer's catch (honest share %.2f)" % float(real_good.get("honest_share", -1.0)))
	check(real_evil.is_empty(), "never through evil's real mind")
	check(ev.shadow == null or real_cover.has("honest_share"), "evil asks through its cover mind, as its good self would (honest share %.2f)" % float(real_cover.get("honest_share", -1.0)))
	# The rebuttal before the town (Herald's line, approved Dec 12).
	Social.other_share_override = func(_w, _l, _t, _s, _nd, _b, _seen): return sure
	var lines: Array = []
	var facts: Array = []
	MindMeeting._rebut_lie_about_other(w, l, {"liar": t.id, "night": 1, "block": claim_b, "other": y.id, "seen_block": seen_b, "guilt": 0.9}, lines, facts)
	check(lines.size() == 1 and str(lines[0].get("speaker", "")) == l.id and y.name in str(lines[0].get("statement", "")) and t.name in str(lines[0].get("statement", "")), "it answers before the town (%s)" % str(lines[0].get("statement", "") if not lines.is_empty() else ""))
	check(facts.size() == 1 and str(facts[0].kind) == "sighting" and facts[0].subject == [y.id] and str(facts[0].block) == seen_b and str(facts[0].rebuts) == t.id, "its own sighting is heard as testimony")
	lines.clear()
	MindMeeting._rebut_lie_about_other(w, l, {"liar": t.id, "night": 1, "block": claim_b, "other": y.id, "seen_block": seen_b, "guilt": 0.9}, lines, facts)
	check(lines.is_empty(), "once per liar, subject and night")
	# Told at the meeting: the observer is queued to answer and moves up to speak (Codex on #981).
	var t4 = w.living().filter(func(x): return x != l and x != y and x != t and not x.is_evil() and not (x.id in l.dialogue_memory.get("lied_about_other", []).map(func(r): return str(r.liar))))
	if not t4.is_empty():
		var teller = t4[0]
		var fact: Dictionary = {"kind": "sighting", "subject": [y.id], "source": teller.id, "day": 1, "phase": C.NIGHT, "block": claim_b}
		var st: Dictionary = {"i": 0, "speakers": w.living().filter(func(x): return x != teller), "reactive": {}, "interjected": {}, "spoke_ids": {}}
		MindMeeting._queue_reactions(w, st, teller, [fact])
		check(st.get("rebut", {}).has(l.id) and st["reactive"].has(l.id) and st["speakers"].find(l) < st["reactive"].size(), "told at the meeting, the observer is queued to answer and moves up among those reacting (%d of %d)" % [st["speakers"].find(l), st["reactive"].size()])
		# Never against its own account: a street glimpse while its account says home (Codex on #981).
		l.beliefs.append({"kind": "saw", "who": y.id, "loc": "", "block": claim_b if claim_b != str(blocks[2]) else str(blocks[3]), "day": 3, "phase": C.NIGHT, "how": "street", "detail": "street"})
		var accts: Dictionary = l.dialogue_memory.get("night_accounts", {})
		accts["3"] = {"kind": "alibi", "home": true}
		l.dialogue_memory["night_accounts"] = accts
		var fact3: Dictionary = {"kind": "sighting", "subject": [y.id], "source": teller.id, "day": 3, "phase": C.NIGHT, "block": str(blocks[2]) if claim_b != str(blocks[2]) else str(blocks[4])}
		var st3: Dictionary = {"i": 0, "speakers": w.living().filter(func(x): return x != teller), "reactive": {}, "interjected": {}, "spoke_ids": {}}
		MindMeeting._queue_rebuttals(w, st3, teller, [fact3])
		check(not st3.get("rebut", {}).has(l.id), "a sighting its home alibi rules out stays unspoken")
	Social.other_share_override = null
	print("Lied about other: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
