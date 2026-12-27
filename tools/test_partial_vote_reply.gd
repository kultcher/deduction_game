## The partial reply that says the vote hasn't moved (Michael, Dec 15; Herald's 24% finding:
## a listener the case moved only partway said "partial" yet would still vote no). A listener
## still short of voting to hang the case's one subject says so, by how far short it is:
## present_partial_near (within PARTIAL_NEAR_GAP of the yes line), present_partial_short
## (between), present_partial_far (beyond PARTIAL_FAR_GAP). One who would vote yes, a case for
## innocence takes present_defend_partial; a case about two people keeps the plain present_partial.
## WorkshopPresentation._partial_vote_gap reads the gap from MindVote.dry_vote, which must leave
## the game as it found it.
extends SceneTree
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Presentations = preload("res://sim/dialogue_presentations.gd")
const Dialogue = preload("res://sim/dialogue.gd")
const Voices = preload("res://sim/dialogue_voices.gd")
const WP = preload("res://game/workshop_presentation.gd")
const Mind = preload("res://sim/mind.gd")
const MindVote = preload("res://sim/mind_vote.gd")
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
	check(Presentations._partial_key("good", ["x"], far) == "present_defend_partial", "a case for innocence: its own partial reply")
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
	_cover_check()
	_finish()

## An evil listener speaking through its cover (its shadow, its good self) uses the same lines,
## from its good self's vote, so cover stays seamless (Michael, Dec 16: evil speaking through
## cover uses the same partial-move replies). Where evil means to vote to hang them itself, it doesn't say how far it is
## from that: it gives the plain partial reply (Michael, Dec 27). A real deal with a voiced evil NPC (setup-only search).
func _cover_check() -> void:
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		for n in g.w.living():
			if n.is_evil() and Dialogue.has_voice(n.id):
				return {"evil": n}
		return {}, 10)
	check(not found.is_empty(), "found a deal with a voiced evil NPC")
	if found.is_empty():
		return
	var g = found.g
	var w = g.w
	var ev = found.evil
	var gaps: Array = []
	var hangs: Array = [0]
	var bare_none: bool = true
	for t in w.living():
		if t.id == ev.id:
			continue
		var conc: Dictionary = {"type": "evil", "a": t.id, "at": "Original alignment"}
		bare_none = bare_none and WP._partial_vote_gap(g, ev, conc, [t.id], "partial") == null
		Mind.shadow_eval(w, ev, func(sh):
			var rng_before = w.rng.state
			var susp_before: Dictionary = sh.suspicion.duplicate(true)
			var gap = WP._partial_vote_gap(g, sh, conc, [t.id], "partial")
			var dv: Dictionary = MindVote.dry_vote(w, sh, t.id)
			var means: bool = MindVote.evil_means_to_hang(w, ev, t.id, false)
			hangs[0] += 1 if means else 0
			var want = null if (dv.is_empty() or bool(dv.get("yes", false)) or dv.get("margin") == null or means) else float(dv.margin)
			gaps.append({"t": t.id, "gap": gap, "want": want, "still": w.rng.state == rng_before and sh.suspicion == susp_before}))
	check(bare_none, "the bare evil mind (not speaking through cover) reads no gap")
	check(not gaps.is_empty() and gaps.all(func(x): return x.gap == x.want), "through cover, the gap is the good self's dry-vote margin, as for a good listener, or none where evil means to hang them: %s" % str(gaps))
	check(hangs[0] > 0 and hangs[0] < gaps.size(), "it means to hang some of them (%d) and not others" % hangs[0])
	check(gaps.any(func(x): return x.gap != null), "at least one subject the good self wouldn't vote to hang, so a cover line can be chosen")
	check(gaps.all(func(x): return x.still), "reading the gap through cover leaves the random stream and the good self's suspicions unchanged")
	# The line the cover speaks is the same one a good listener with that gap would speak.
	var one: Dictionary = gaps.filter(func(x): return x.gap != null)[0] if gaps.any(func(x): return x.gap != null) else {}
	if not one.is_empty():
		var key: String = Presentations._partial_key("evil", [], one.gap)
		check(key in ["present_partial_near", "present_partial_short", "present_partial_far"], "the cover's line is a partial-move line: %s" % key)

func _finish() -> void:
	print("\n%d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
