## The partial reply that says the vote hasn't moved (Michael, Dec 15; Herald's 24% finding:
## a listener the case moved only partway said "partial" yet would still vote no). A listener
## still short of voting to hang the case's one subject says so, by how far short it is:
## present_partial_near (within PARTIAL_NEAR_GAP of the yes line), present_partial_short
## (between), present_partial_far (beyond PARTIAL_FAR_GAP). One who would vote yes, a case for
## innocence, or a case about two people keeps the plain present_partial.
## WorkshopPresentation._partial_vote_gap reads the gap from MindVote.dry_vote, which must leave
## the game as it found it.
extends SceneTree
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Presentations = preload("res://sim/dialogue_presentations.gd")
const Dialogue = preload("res://sim/dialogue.gd")
const Voices = preload("res://sim/dialogue_voices.gd")
const WP = preload("res://game/workshop_presentation.gd")
var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	# The bands, from the gap alone.
	var near: float = -Presentations.PARTIAL_NEAR_GAP * 0.5
	var mid: float = -(Presentations.PARTIAL_NEAR_GAP + Presentations.PARTIAL_FAR_GAP) * 0.5
	var far: float = -Presentations.PARTIAL_FAR_GAP * 1.5
	check(Presentations._partial_key("evil", ["x"], null) == "present_partial", "no gap: the plain partial reply")
	check(Presentations._partial_key("evil", ["x"], 0.02) == "present_partial", "would vote yes: the plain partial reply")
	check(Presentations._partial_key("evil", ["x"], near) == "present_partial_near", "just short of the yes line: near")
	check(Presentations._partial_key("demon", ["x"], mid) == "present_partial_short", "between: the base line")
	check(Presentations._partial_key("suspicious", ["x"], far) == "present_partial_far", "a long way short: far")
	check(Presentations._partial_key("good", ["x"], far) == "present_partial", "a case for innocence: the plain partial reply")
	check(Presentations._partial_key("evil", ["x", "y"], far) == "present_partial", "a case about two people: the plain partial reply")
	check(Presentations._partial_key("evil", [], far) == "present_partial_far", "a filed case (no targets; its subject is the conclusion's): far")

	# A real deal: a voiced good listener and someone else alive to accuse (setup-only search).
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		for n in g.w.living_good():
			if Dialogue.has_voice(n.id):
				for t in g.w.living():
					if t.id != n.id:
						return {"listener": n, "target": t}
		return {}, 10)
	check(not found.is_empty(), "found a deal with a voiced good listener")
	if found.is_empty():
		_finish()
		return
	var g = found.g
	var w = g.w
	var listener = found.listener
	var target = found.target
	var v: Dictionary = Voices.VOICES[listener.id]
	# The default reply path (the case fits, nothing clashes), voiced partial.
	var assessment: Dictionary = {"agreement": 0.4, "stance": "partial", "path_kind": "reading", "assessment": {"status": "ok"},
		"case_eval": {"consistent": true, "impossible": false, "posterior": 0.5, "movement": [], "rivals": []},
		"reasoning": {"status": "provisional", "considered": ["c1"], "ignored": [], "ignored_lines": [],
			"private_checks": {"fatal": false, "objections": [], "rejected": []}}}
	var conc: Dictionary = {"type": "evil", "a": target.id, "at": "Original alignment"}
	for case in [[null, "present_partial"], [near, "present_partial_near"], [mid, "present_partial_short"], [far, "present_partial_far"]]:
		var r: Dictionary = Presentations.render_workshop_reply(w, listener, conc, [target.id], assessment, {"people": [], "listener": {}},
			{"selected": ["c1"]}, "partial", false, false, "canonical", {}, case[0])
		var want: String = str(v.get(case[1], "")).replace("{target}", target.name)
		check(str(r.get("reply_key", "")) == case[1] and want != "" and want in str(r.get("text", "")),
			"%s, gap %s: %s (%s)" % [listener.id, str(case[0]), case[1], str(r.get("text", ""))])
	# Every voice has the three lines, with the subject's name in each.
	for id in Voices.VOICES:
		for key in ["present_partial_short", "present_partial_near", "present_partial_far"]:
			check(str(Voices.VOICES[id].get(key, "")).contains("{target}"), "%s has %s naming {target}" % [id, key])

	# The gap comes from the dry vote and changes nothing else.
	var rng_before = w.rng.state
	var susp_before: Dictionary = listener.suspicion.duplicate(true)
	var log_before: int = w.dlog.entries.size()
	var gap = WP._partial_vote_gap(g, listener, conc, [target.id], "partial")
	check(gap == null or float(gap) < 0.0, "the gap is null (would vote yes) or below zero: %s" % str(gap))
	check(w.rng.state == rng_before and listener.suspicion == susp_before and w.dlog.entries.size() == log_before,
		"reading the gap leaves the random stream, the listener's suspicions and the log unchanged")
	check(WP._partial_vote_gap(g, listener, conc, [], "partial") == gap, "a filed case (no targets) reads the conclusion's subject: %s" % str(WP._partial_vote_gap(g, listener, conc, [], "partial")))
	check(WP._partial_vote_gap(g, listener, conc, [target.id], "accept") == null, "only a partial stance reads the vote")
	check(WP._partial_vote_gap(g, listener, {"type": "good", "a": target.id}, [target.id], "partial") == null, "a case for innocence reads no vote")
	_finish()

func _finish() -> void:
	print("\n%d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
